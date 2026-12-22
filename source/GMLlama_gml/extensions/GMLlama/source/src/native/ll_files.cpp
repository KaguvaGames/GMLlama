#include "ll_files.h"

#include <cstdio>
#include <memory>
#include <vector>

#ifdef _WIN32
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#else
#include <dlfcn.h>
#include <sys/stat.h>
#endif
#ifdef __ANDROID__
#include <android/asset_manager.h>
#include <android/asset_manager_jni.h>
#include <jni.h>
#endif

namespace gll::files
{
#ifdef _WIN32
    static std::wstring wide(const std::string& s)
    {
        const int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), nullptr, 0);
        std::wstring w(static_cast<std::size_t>(n > 0 ? n : 0), L'\0');
        if (n > 0) MultiByteToWideChar(CP_UTF8, 0, s.data(), static_cast<int>(s.size()), &w[0], n);
        return w;
    }
#endif

    namespace
    {
        bool is_file(const std::string& path)
        {
#ifdef _WIN32
            const DWORD a = GetFileAttributesW(wide(path).c_str());
            return a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY);
#else
            struct stat s{};
            return stat(path.c_str(), &s) == 0 && S_ISREG(s.st_mode);
#endif
        }

        std::string lower(std::string s)
        {
            for (char& c : s)
                if (c >= 'A' && c <= 'Z') c = static_cast<char>(c + 32);
            return s;
        }

#if !defined(__ANDROID__) && !defined(_WIN32)
        std::string game_folder() // ends with a slash
        {
            Dl_info info{};
            if (!dladdr(reinterpret_cast<void*>(&is_file), &info) || !info.dli_fname) return "";
            const std::string p = info.dli_fname;
            const std::size_t i = p.rfind('/');
            return i == std::string::npos ? std::string("./") : p.substr(0, i + 1);
        }
#endif

#ifdef __ANDROID__
        AAssetManager* g_assets = nullptr;
        std::string g_save; // the app's own folder

        struct Asset
        {
            AAsset* a;
            explicit Asset(AAsset* x) : a(x) {}
            ~Asset() { AAsset_close(a); }
            std::size_t read(void* to, std::size_t n)
            {
                std::size_t done = 0;
                while (done < n)
                {
                    const int k = AAsset_read(a, static_cast<char*>(to) + done, n - done);
                    if (k <= 0) break;
                    done += static_cast<std::size_t>(k);
                }
                return done;
            }
        };
        std::unique_ptr<Asset> asset(const std::string& name)
        {
            AAsset* a = g_assets ? AAssetManager_open(g_assets, name.c_str(), AASSET_MODE_STREAMING) : nullptr;
            return a ? std::make_unique<Asset>(a) : nullptr;
        }
#endif

        bool find(const std::string& path, std::string& real)
        {
            if (path.empty()) return false;
            real = path;
#if defined(_WIN32)
            return is_file(real); // the game's folder is the current one
#elif defined(__ANDROID__)
            if (path[0] != '/') real = g_save + path;
            return is_file(real);
#else
            if (is_file(real)) return true;
            // Igor makes the names of included files lower-case everywhere but on Windows
            const std::string low = lower(path);
            if (path[0] != '/')
            {
                const std::string dir = game_folder();
                for (const char* sub : {"", "games/", "../Resources/", "assets/", "../"}) // games/: iOS
                    for (const std::string& p : {path, low})
                        if (is_file(real = dir + sub + p)) return true;
                return false;
            }
            // A full path: the folders above the game keep their capitals, so the names are made lower-case one by one
            for (std::size_t i = path.rfind('/'); i != 0 && i != std::string::npos; i = path.rfind('/', i - 1))
                if (is_file(real = path.substr(0, i) + low.substr(i))) return true;
            return false;
#endif
        }
    }

    bool locate(const std::string& path, std::string& real, std::string& why)
    {
        if (find(path, real)) return true;
#ifdef __ANDROID__
        // An included file is inside the APK, where llama.cpp can't open it: it is copied once into the app's own folder
        const std::string low = lower(path);
        std::unique_ptr<Asset> a;
        std::string name = path;
        if (!path.empty() && path[0] != '/') { a = asset(path); if (!a) a = asset(name = low); }
        else // working_directory + "models/x.gguf"
            for (std::size_t i = path.find('/'); !a && i != std::string::npos; i = path.find('/', i + 1))
                if ((a = asset(low.substr(i + 1)))) name = low.substr(i + 1);
        if (!a) return false;
        std::string flat = name;
        for (char& c : flat)
            if (c == '/') c = '_';
        const std::string dir = g_save + "gmllama_models";
        mkdir(dir.c_str(), 0700);
        real = dir + "/" + flat;
        struct stat st{};
        if (stat(real.c_str(), &st) == 0 && static_cast<long long>(st.st_size) == static_cast<long long>(AAsset_getLength64(a->a))) return true;
        const std::string part = real + ".part";
        std::FILE* f = std::fopen(part.c_str(), "wb");
        if (!f) { why = "could not write " + part; return false; }
        std::vector<char> buf(1 << 20);
        bool good = true;
        for (std::size_t n; good && (n = a->read(buf.data(), buf.size())) > 0;) good = std::fwrite(buf.data(), 1, n, f) == n;
        good = std::fclose(f) == 0 && good;
        if (!good || std::rename(part.c_str(), real.c_str()) != 0) { std::remove(part.c_str()); why = "could not copy " + name + " out of the APK: is the device full?"; return false; }
        return true;
#else
        (void)why;
        return false;
#endif
    }
}

#ifdef __ANDROID__
// AndroidSource/Java/GMLlamaEngine.java calls this when the game starts
extern "C" JNIEXPORT void JNICALL Java_com_gamemaker_llama_GMLlamaEngine_nativeAttach(JNIEnv* env, jclass, jobject assets, jstring folder)
{
    using namespace gll::files;
    if (g_assets) return;
    if (const char* c = env->GetStringUTFChars(folder, nullptr))
    {
        g_save = std::string(c) + "/";
        env->ReleaseStringUTFChars(folder, c);
    }
    g_assets = AAssetManager_fromJava(env, env->NewGlobalRef(assets)); // the reference keeps it alive
}
#endif
