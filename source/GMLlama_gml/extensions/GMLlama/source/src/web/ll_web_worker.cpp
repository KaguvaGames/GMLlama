// GMLlama in a browser, the Web Worker's side: one model with llama.cpp. tools/web/worker.js carries the bytes.
// Built twice: with one thread, for every page, and with threads, for pages that send the COOP and COEP headers
#include "engine/ll_host.h"

#include <emscripten.h>
#include <cstdlib>
#include <cstring>
#ifdef __EMSCRIPTEN_PTHREADS__
#include <emscripten/eventloop.h>
#include <condition_variable>
#include <deque>
#include <mutex>
#include <set>
#include <thread>
#endif

using namespace gll;

extern "C" void gll_worker_emit(char* bytes, std::int32_t size); // worker.js; frees them
extern "C" std::int32_t gll_worker_stop(std::int32_t id);

namespace
{
    struct Work
    {
        char *command = nullptr, *file = nullptr;
        std::size_t size = 0, file_size = 0;
    };

    void emit(Event& e)
    {
        const std::string b = pack(e);
        char* p = static_cast<char*>(std::malloc(b.size()));
        std::memcpy(p, b.data(), b.size());
#ifdef __EMSCRIPTEN_PTHREADS__
        MAIN_THREAD_ASYNC_EM_ASM({ Module.emit($0, $1); }, p, static_cast<int>(b.size()));
#else
        gll_worker_emit(p, static_cast<std::int32_t>(b.size()));
#endif
    }
    // A browser has no files: worker.js fetched the model, and llama.cpp reads it from memory (Command::bytes)
    bool locate(const std::string& path, std::string&, std::string& why)
    {
        why = "the model " + path + " did not arrive";
        return false;
    }
    void work(Host& h, Work& w)
    {
        Command c;
        const bool good = unpack(w.command, w.size, c);
        std::free(w.command);
        w.command = nullptr;
        if (w.file && c.kind == Command::Load)
        {
            c.bytes.assign(w.file, w.file_size);
            c.path.clear();
        }
        std::free(w.file); // before the model is made from the copy: less memory at the peak
        w.file = nullptr;
        if (good) h.execute(c);
    }

#ifdef __EMSCRIPTEN_PTHREADS__
    // The worker itself stays free: it starts and cleans up the threads, and takes cancels
    std::mutex g_lock;
    std::condition_variable g_news;
    std::deque<Work> g_work;
    std::set<std::int32_t> g_cancelled;

    void loop()
    {
        Host host({emit, [](std::int32_t id) { std::lock_guard<std::mutex> g(g_lock); return g_cancelled.count(id) != 0; }, locate});
        for (;;)
        {
            Work w;
            {
                std::unique_lock<std::mutex> g(g_lock);
                g_news.wait(g, [] { return !g_work.empty(); });
                w = g_work.front();
                g_work.pop_front();
            }
            work(host, w);
        }
    }
#else
    Host& host()
    {
        static Host* h = new Host({emit, [](std::int32_t id) { return gll_worker_stop(id) != 0; }, locate});
        return *h;
    }
#endif
}

// Both are from malloc and freed here. No file: `file` is 0
extern "C" EMSCRIPTEN_KEEPALIVE void gll_worker_do(char* command, std::int32_t size, char* file, std::int32_t file_size)
{
    Work w{command, file, static_cast<std::size_t>(size), static_cast<std::size_t>(file_size)};
#ifdef __EMSCRIPTEN_PTHREADS__
    static bool started = false;
    if (!started)
    {
        // Without this the runtime ends, and all its threads with it, after the first event that a thread sends through it
        emscripten_runtime_keepalive_push();
        std::thread(loop).detach();
    }
    started = true;
    {
        std::lock_guard<std::mutex> g(g_lock);
        g_work.push_back(w);
    }
    g_news.notify_one();
#else
    work(host(), w);
#endif
}
extern "C" EMSCRIPTEN_KEEPALIVE void gll_worker_cancel(std::int32_t id)
{
#ifdef __EMSCRIPTEN_PTHREADS__
    std::lock_guard<std::mutex> g(g_lock);
    g_cancelled.insert(id);
#else
    (void)id;
#endif
}
