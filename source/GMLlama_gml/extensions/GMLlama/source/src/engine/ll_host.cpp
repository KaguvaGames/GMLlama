// GMLlama: the working side, on llama.cpp. It never sees GameMaker: commands come in, events go out (core/ll_types.h)
#include "ll_host.h"
#include "core/ll_text.h"

#include "llama.h"
#include "llama-chat.h" // llama.cpp's own names of its built-in templates (src/, compiled into this library)
#include "ggml-backend.h"
#include "json-schema-to-grammar.h"
#include "json.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cctype>
#include <cerrno>
#include <cstring>
#include <cmath>
#include <cstdio>
#include <mutex>
#include <thread>

#if defined(GMLL_NEEDS_AVX2)
#ifdef _MSC_VER
#include <intrin.h>
#else
#include <cpuid.h>
#endif
#elif defined(__aarch64__) && defined(__linux__)
#include <sys/auxv.h>
#endif
#ifdef __APPLE__
#include <TargetConditionals.h>
#endif
#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

namespace gll
{
    namespace
    {
        // llama.cpp's own JSON grammar (grammars/json.gbnf, MIT): any JSON object
        const char* const kJsonGrammar = R"(root   ::= object
value  ::= object | array | string | number | ("true" | "false" | "null") ws
object ::= "{" ws ( string ":" ws value ("," ws string ":" ws value)* )? "}" ws
array  ::= "[" ws ( value ("," ws value)* )? "]" ws
string ::= "\"" ( [^"\\\x7F\x00-\x1F] | "\\" (["\\bfnrt] | "u" [0-9a-fA-F]{4}) )* "\"" ws
number ::= ("-"? ([0-9] | [1-9] [0-9]{0,15})) ("." [0-9]+)? ([eE] [-+]? [0-9] [1-9]{0,15})? ws
ws ::= | " " | "\n" [ \t]{0,20}
)";

        // llama.cpp writes a lot about what it does. Only the last error is kept, for the game's error message
        std::mutex g_log_lock;
        std::string g_last_log;
        void on_log(ggml_log_level level, const char* text, void*)
        {
            if (level != GGML_LOG_LEVEL_ERROR || !text) return;
            std::lock_guard<std::mutex> g(g_log_lock);
            g_last_log = trim(text);
        }
        std::string last_log()
        {
            std::lock_guard<std::mutex> g(g_log_lock);
            std::string s;
            s.swap(g_last_log);
            return s;
        }
        void start_library()
        {
            static std::once_flag once;
            std::call_once(once, [] {
                llama_log_set(on_log, nullptr);
                llama_backend_init();
            });
        }

        const char* role_name(std::int32_t r) { return r == RoleSystem ? "system" : r == RoleAssistant ? "assistant" : "user"; }

        std::int32_t default_threads()
        {
            const unsigned n = std::thread::hardware_concurrency();
            return static_cast<std::int32_t>(std::clamp(n / 2, 1u, 4u));
        }

        std::string meta(const llama_model* m, const char* key)
        {
            char buf[512];
            const int n = llama_model_meta_val_str(m, key, buf, sizeof buf);
            return n > 0 ? std::string(buf, std::min<std::size_t>(static_cast<std::size_t>(n), sizeof buf - 1)) : std::string();
        }

        // The name llama.cpp gives a template, "chatml", "llama3"... or "" when it doesn't know it
        std::string template_name(const std::string& tmpl)
        {
            const llm_chat_template t = llm_chat_detect_template(tmpl);
            const char* names[128];
            const int n = llama_chat_builtin_templates(names, 128);
            for (int i = 0; i < n && i < 128; ++i)
                if (llm_chat_template_from_str(names[i]) == t) return names[i];
            return "";
        }

        double ms_since(double start) { return clock_ms() - start; }

        bool valid_json(const std::string& s)
        {
            try
            {
                (void)common_json::parse(s);
                return true;
            }
            catch (...) { return false; }
        }

        // Writes the bytes of a model where llama.cpp can read them: an in-memory file where the C library has one, else a file
        // in the system's temporary folder that is deleted again
        struct MemoryFile
        {
            std::FILE* f = nullptr;
            std::string temp;
            bool open(const std::string& bytes)
            {
#ifdef _WIN32
                wchar_t dir[MAX_PATH], name[MAX_PATH];
                if (!GetTempPathW(MAX_PATH, dir) || !GetTempFileNameW(dir, L"gml", 0, name)) return false;
                if (_wfopen_s(&f, name, L"w+bD") != 0) { f = nullptr; DeleteFileW(name); return false; } // D: deleted when closed
                if (std::fwrite(bytes.data(), 1, bytes.size(), f) != bytes.size()) return false;
                std::rewind(f);
                return true;
#elif defined(__ANDROID__) && __ANDROID_API__ < 23
                // fmemopen came with Android 6 (API 23): funopen, which bionic always had, reads the bytes the same way
                src = &bytes;
                f = funopen(this, read_part, nullptr, seek_to, nullptr);
                return f != nullptr;
#else
                f = fmemopen(const_cast<char*>(bytes.data()), bytes.size(), "rb");
                return f != nullptr;
#endif
            }
#if defined(__ANDROID__) && __ANDROID_API__ < 23
            const std::string* src = nullptr;
            std::size_t at = 0;
            static int read_part(void* me, char* to, int n)
            {
                auto* m = static_cast<MemoryFile*>(me);
                const std::size_t k = std::min(static_cast<std::size_t>(n < 0 ? 0 : n), m->src->size() - m->at);
                std::memcpy(to, m->src->data() + m->at, k);
                m->at += k;
                return static_cast<int>(k);
            }
            static fpos_t seek_to(void* me, fpos_t off, int whence)
            {
                auto* m = static_cast<MemoryFile*>(me);
                const long long base = whence == SEEK_SET ? 0 : whence == SEEK_CUR ? static_cast<long long>(m->at) : static_cast<long long>(m->src->size());
                const long long to = base + static_cast<long long>(off);
                if (to < 0 || to > static_cast<long long>(m->src->size())) { errno = EINVAL; return -1; }
                m->at = static_cast<std::size_t>(to);
                return static_cast<fpos_t>(to);
            }
#endif
            ~MemoryFile()
            {
                if (f) std::fclose(f);
            }
        };
    }

    double clock_ms() { return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now().time_since_epoch()).count(); }
    std::string library_version() { return LLAMA_CPP_VERSION; }
    std::string system_info()
    {
        start_library();
        return trim(llama_print_system_info());
    }

    std::string support_problem()
    {
#if defined(GMLL_NEEDS_AVX2)
        unsigned c = 0, b7 = 0, x = 0;
#ifdef _MSC_VER
        int r[4];
        __cpuid(r, 0);
        const int most = r[0];
        __cpuid(r, 1);
        c = static_cast<unsigned>(r[2]);
        if (most >= 7)
        {
            __cpuidex(r, 7, 0);
            b7 = static_cast<unsigned>(r[1]);
        }
        if (c & 1u << 27) x = static_cast<unsigned>(_xgetbv(0));
#else
        unsigned a = 0, b = 0, d = 0, hi = 0;
        __get_cpuid(1, &a, &b, &c, &d);
        unsigned a7 = 0, c7 = 0, d7 = 0;
        __get_cpuid_count(7, 0, &a7, &b7, &c7, &d7);
        if (c & 1u << 27) __asm__("xgetbv" : "=a"(x), "=d"(hi) : "c"(0));
#endif
        // FMA, AVX, F16C, AVX2, and the system saves their registers
        const bool good = (c & 1u << 12) && (c & 1u << 28) && (c & 1u << 29) && (b7 & 1u << 5) && (x & 6) == 6;
        return good ? "" : "this processor has no AVX2 (Intel before 2013, AMD before 2015)";
#elif defined(__aarch64__) && defined(__linux__)
        const unsigned long h = getauxval(AT_HWCAP); // dot product, half precision (vectors and numbers)
        return (h & 1ul << 20) && (h & 1ul << 10) && (h & 1ul << 9) ? "" : "this processor has no dot product or half precision instructions (many phones before 2019)";
#else
        return "";
#endif
    }

    Host::~Host()
    {
        for (auto& c : chats_)
            if (c.second.ctx) llama_free(c.second.ctx);
        if (scratch_) llama_free(scratch_);
        if (embed_) llama_free(embed_);
        if (model_) llama_model_free(model_);
    }

    bool Host::stop_now(void* self)
    {
        const Host& h = *static_cast<Host*>(self);
        return h.p_.stop(h.busy_);
    }

    void Host::execute(Command& c)
    {
        busy_ = c.id;
        switch (c.kind)
        {
        case Command::Load: load(c); break;
        case Command::ChatCreate: chat_create(c); break;
        case Command::ChatDestroy:
        case Command::ChatAdd:
        case Command::ChatReset:
        case Command::ChatSystem: chat_edit(c); break;
        case Command::Say: say(c); break;
        case Command::Complete: complete(c); break;
        case Command::Embed: embed(c); break;
        default: break;
        }
        busy_ = 0;
    }

    // ---- loading ------------------------------------------------------------------------------------------------------------

    void Host::load(Command& c)
    {
        start_library();
        Event e;
        e.kind = Event::Loaded;
        const double start = clock_ms();
        const auto fail = [&](std::int32_t status, const std::string& why) {
            if (model_) llama_model_free(model_);
            model_ = nullptr;
            e.status = status;
            e.error = why;
            p_.emit(e);
        };
        if (model_) return fail(InvalidArgument, "a model is already loaded");
        const std::string problem = support_problem();
        if (!problem.empty()) return fail(NotSupported, problem);

        llama_model_params mp = llama_model_default_params();
        const std::int32_t threads = c.model.threads > 0 ? c.model.threads : default_threads();
        std::string fallback;
        std::int32_t gpu = c.model.gpu_layers;
#if !defined(GMLL_METAL)
        if (gpu != 0) fallback = "this build has no graphics chip support: Metal on Apple only";
        gpu = 0;
#elif TARGET_OS_SIMULATOR
        if (gpu != 0) fallback = "the iOS simulator's Metal can't run ggml's shaders";
        gpu = 0;
#endif
        mp.n_gpu_layers = gpu < 0 ? 999 : gpu;
        mp.load_mode = c.model.mmap ? LLAMA_LOAD_MODE_MMAP : LLAMA_LOAD_MODE_NONE;
        mp.progress_callback = [](float, void* self) { return !static_cast<Host*>(self)->p_.stop(0); };
        mp.progress_callback_user_data = this;
        (void)last_log();

        if (!c.bytes.empty())
        {
            MemoryFile file;
            if (!file.open(c.bytes)) return fail(OutOfMemory, "could not keep the model's bytes for reading");
            mp.load_mode = LLAMA_LOAD_MODE_NONE;
            model_ = llama_model_load_from_file_ptr(file.f, mp);
            c.bytes.clear();
            c.bytes.shrink_to_fit();
        }
        else
        {
            std::string real, why;
            if (!p_.locate(c.path, real, why)) return fail(FileNotFound, why.empty() ? "there is no file \"" + c.path + "\"" : why);
            model_ = llama_model_load_from_file(real.c_str(), mp);
        }
        if (p_.stop(0)) return fail(Cancelled, "the model was unloaded while it loaded");
        if (!model_)
        {
            const std::string log = last_log();
            return fail(LoadFailed, "not a GGUF model that this llama.cpp knows" + (log.empty() ? std::string() : " (" + log + ")"));
        }

        ModelFacts& f = facts_;
        char buf[256];
        f.name = meta(model_, "general.name");
        f.architecture = meta(model_, "general.architecture");
        if (llama_model_desc(model_, buf, sizeof buf) > 0) f.description = buf;
        f.parameters = static_cast<double>(llama_model_n_params(model_));
        f.bytes = static_cast<double>(llama_model_size(model_));
        f.context_train = llama_model_n_ctx_train(model_);
        f.embedding_size = llama_model_n_embd(model_);
        f.layers = llama_model_n_layer(model_);
        f.vocabulary = llama_vocab_n_tokens(llama_model_get_vocab(model_));
        f.threads = threads;
        f.embedding_model = !meta(model_, (f.architecture + ".pooling_type").c_str()).empty();
        if (const char* t = llama_model_chat_template(model_, nullptr))
        {
            f.has_template = true;
            f.chat_template = template_name(t);
        }
        f.gpu_layers = gpu == 0 ? 0 : std::min(gpu < 0 ? f.layers + 1 : gpu, f.layers + 1);
        f.fallback = fallback;
        f.device = 0;
        if (gpu != 0)
            for (std::size_t i = 0; i < ggml_backend_dev_count(); ++i)
            {
                ggml_backend_dev_t d = ggml_backend_dev_get(i);
                const auto type = ggml_backend_dev_type(d);
                if (type == GGML_BACKEND_DEVICE_TYPE_GPU || type == GGML_BACKEND_DEVICE_TYPE_IGPU)
                {
                    f.device = 1;
                    f.device_name = ggml_backend_dev_description(d);
                    break;
                }
            }
        if (gpu != 0 && f.device == 0)
        {
            f.gpu_layers = 0;
            if (f.fallback.empty()) f.fallback = "no graphics chip was found";
        }
        if (f.device == 0) f.device_name = "processor";
        f.load_ms = ms_since(start);
        e.facts = f;
        p_.emit(e);
    }

    llama_context* Host::new_context(std::int32_t n_ctx, std::int32_t batch, bool embeddings, std::string& why) const
    {
        llama_context_params cp = llama_context_default_params();
        cp.n_ctx = static_cast<std::uint32_t>(n_ctx);
        cp.n_batch = static_cast<std::uint32_t>(batch);
        cp.n_ubatch = static_cast<std::uint32_t>(std::min(batch, embeddings ? batch : 512));
        cp.n_seq_max = 1;
        cp.n_threads = cp.n_threads_batch = facts_.threads;
        cp.embeddings = embeddings;
        cp.offload_kqv = facts_.gpu_layers > 0;
        cp.op_offload = facts_.gpu_layers > 0;
        cp.abort_callback = [](void* self) { return stop_now(self); };
        cp.abort_callback_data = const_cast<Host*>(this);
        if (embeddings && !facts_.embedding_model) cp.pooling_type = LLAMA_POOLING_TYPE_MEAN;
        (void)last_log();
        llama_context* ctx = llama_init_from_model(model_, cp);
        if (!ctx)
        {
            const std::string log = last_log();
            why = "not enough memory for a context of " + std::to_string(n_ctx) + " tokens" + (log.empty() ? std::string() : " (" + log + ")");
        }
        return ctx;
    }

    // ---- chats --------------------------------------------------------------------------------------------------------------

    void Host::tell_chat(std::int32_t id, const Chat& ch)
    {
        Event e;
        e.kind = Event::Chat;
        e.id = id;
        e.chat.status = ch.status;
        e.chat.error = ch.error;
        e.chat.chat_template = ch.chat_template;
        e.chat.history = ch.history;
        e.chat.context_used = static_cast<std::int32_t>(ch.cached.size());
        e.chat.context_size = ch.ctx ? static_cast<std::int32_t>(llama_n_ctx(ch.ctx)) : 0;
        e.chat.context_bytes = ch.ctx ? static_cast<double>(llama_state_get_size(ch.ctx)) : 0;
        p_.emit(e);
    }

    std::string Host::render(const Chat& ch, bool add_assistant, std::string& why) const
    {
        std::vector<llama_chat_message> m;
        for (const Message& x : ch.history) m.push_back({role_name(x.role), x.text.c_str()});
        std::size_t size = 1024;
        for (const Message& x : ch.history) size += x.text.size() * 2 + 64;
        std::string out(size, '\0');
        int n = llama_chat_apply_template(ch.chat_template.c_str(), m.data(), m.size(), add_assistant, &out[0], static_cast<std::int32_t>(out.size()));
        if (n > static_cast<int>(out.size()))
        {
            out.resize(static_cast<std::size_t>(n));
            n = llama_chat_apply_template(ch.chat_template.c_str(), m.data(), m.size(), add_assistant, &out[0], static_cast<std::int32_t>(out.size()));
        }
        if (n < 0) { why = "the chat template \"" + ch.chat_template.substr(0, 60) + "\" is not one that llama.cpp knows"; return ""; }
        out.resize(static_cast<std::size_t>(n));
        return out;
    }

    bool Host::tokenize(const std::string& text, std::vector<std::int32_t>& out) const
    {
        const llama_vocab* v = llama_model_get_vocab(model_);
        out.resize(text.size() + 16);
        int n = llama_tokenize(v, text.data(), static_cast<std::int32_t>(text.size()), out.data(), static_cast<std::int32_t>(out.size()), true, true);
        if (n < 0)
        {
            out.resize(static_cast<std::size_t>(-n));
            n = llama_tokenize(v, text.data(), static_cast<std::int32_t>(text.size()), out.data(), static_cast<std::int32_t>(out.size()), true, true);
        }
        if (n < 0) return false;
        out.resize(static_cast<std::size_t>(n));
        // a template that writes its own start token, and the tokenizer that adds one too
        if (out.size() >= 2 && out[0] == out[1] && out[0] == llama_vocab_bos(v)) out.erase(out.begin());
        return true;
    }

    void Host::chat_create(Command& c)
    {
        Chat& ch = chats_[c.chat];
        if (!c.chat_options.system.empty()) ch.history.push_back({RoleSystem, c.chat_options.system});
        if (!model_) { ch.status = LoadFailed; ch.error = "the model did not load"; return tell_chat(c.chat, ch); }
        // the model's own template, unless the game names another; llama.cpp only knows its built-in ones, so the rest falls back to ChatML
        std::string why;
        if (!c.chat_options.chat_template.empty()) ch.chat_template = c.chat_options.chat_template;
        else if (const char* t = llama_model_chat_template(model_, nullptr)) ch.chat_template = t;
        else ch.chat_template = "chatml";
        Chat probe;
        probe.chat_template = ch.chat_template;
        probe.history = {{RoleSystem, "a"}, {RoleUser, "b"}};
        if (render(probe, true, why).empty())
        {
            if (!c.chat_options.chat_template.empty()) { ch.status = InvalidArgument; ch.error = why; return tell_chat(c.chat, ch); }
            ch.chat_template = "chatml";
        }
        const std::string name = template_name(ch.chat_template);
        if (!name.empty()) ch.chat_template = name;
        std::int32_t n = c.chat_options.context;
        if (facts_.context_train > 0) n = std::min(n, facts_.context_train);
        ch.ctx = new_context(n, std::min(c.chat_options.batch, n), false, why);
        if (!ch.ctx) { ch.status = OutOfMemory; ch.error = why; }
        tell_chat(c.chat, ch);
    }

    void Host::chat_edit(Command& c)
    {
        const auto i = chats_.find(c.chat);
        if (i == chats_.end()) return;
        Chat& ch = i->second;
        auto& h = ch.history;
        switch (c.kind)
        {
        case Command::ChatDestroy:
            if (ch.ctx) llama_free(ch.ctx);
            chats_.erase(i);
            return;
        case Command::ChatAdd: h.push_back(c.message); break;
        case Command::ChatReset:
            h.erase(std::remove_if(h.begin(), h.end(), [](const Message& m) { return m.role != RoleSystem; }), h.end());
            break;
        case Command::ChatSystem:
            h.erase(std::remove_if(h.begin(), h.end(), [](const Message& m) { return m.role == RoleSystem; }), h.end());
            if (!c.text.empty()) h.insert(h.begin(), Message{RoleSystem, c.text});
            break;
        default: break;
        }
        tell_chat(c.chat, ch);
    }

    // ---- writing ------------------------------------------------------------------------------------------------------------

    llama_sampler* Host::sampler(const Settings& s, std::string& why) const
    {
        const llama_vocab* v = llama_model_get_vocab(model_);
        std::string grammar = s.grammar;
        if (s.json) grammar = kJsonGrammar;
        if (!s.json_schema.empty())
        {
            try
            {
                grammar = json_schema_to_grammar(common_json::parse(s.json_schema));
            }
            catch (const std::exception& x)
            {
                why = std::string("the JSON schema can't be used: ") + x.what();
                return nullptr;
            }
            catch (...)
            {
                why = "the JSON schema can't be used";
                return nullptr;
            }
        }
        llama_sampler* chain = llama_sampler_chain_init(llama_sampler_chain_default_params());
        if (!grammar.empty())
        {
            (void)last_log();
            llama_sampler* g = llama_sampler_init_grammar(v, grammar.c_str(), "root");
            if (!g)
            {
                llama_sampler_free(chain);
                const std::string log = last_log();
                why = "the grammar has a mistake" + (log.empty() ? std::string() : ": " + log);
                return nullptr;
            }
            llama_sampler_chain_add(chain, g);
        }
        if (s.repeat_penalty != 1 && s.repeat_last_n > 0) llama_sampler_chain_add(chain, llama_sampler_init_penalties(llama_vocab_n_tokens(v), s.repeat_last_n, static_cast<float>(s.repeat_penalty), 0, 0));
        if (s.temperature <= 0) llama_sampler_chain_add(chain, llama_sampler_init_greedy());
        else
        {
            if (s.top_k > 0) llama_sampler_chain_add(chain, llama_sampler_init_top_k(s.top_k));
            if (s.top_p < 1) llama_sampler_chain_add(chain, llama_sampler_init_top_p(static_cast<float>(s.top_p), 1));
            if (s.min_p > 0) llama_sampler_chain_add(chain, llama_sampler_init_min_p(static_cast<float>(s.min_p), 1));
            llama_sampler_chain_add(chain, llama_sampler_init_temp(static_cast<float>(s.temperature)));
            llama_sampler_chain_add(chain, llama_sampler_init_dist(s.seed < 0 ? LLAMA_DEFAULT_SEED : static_cast<std::uint32_t>(s.seed)));
        }
        return chain;
    }

    std::int32_t Host::feed(llama_context* ctx, std::vector<std::int32_t>& cached, const std::vector<std::int32_t>& tokens, std::string& why)
    {
        // what is the same in front can stay; at least the last token is computed again, for its next-token numbers
        std::size_t keep = 0;
        while (keep < cached.size() && keep < tokens.size() && cached[keep] == tokens[keep]) ++keep;
        if (keep == tokens.size() && keep > 0) --keep;
        llama_memory_t mem = llama_get_memory(ctx);
        if (keep < cached.size() && !llama_memory_seq_rm(mem, 0, static_cast<llama_pos>(keep), -1))
        {
            llama_memory_clear(mem, true); // models with a running state can't go back part of the way
            keep = 0;
        }
        cached.resize(keep);
        llama_batch_ext* batch = llama_batch_ext_init(ctx);
        const std::size_t step = std::max<std::size_t>(1, llama_n_batch(ctx));
        std::int32_t status = Ok;
        for (std::size_t i = keep; i < tokens.size() && status == Ok;)
        {
            llama_batch_ext_clear(batch);
            const std::size_t end = std::min(tokens.size(), i + step);
            for (std::size_t k = i; k < end; ++k)
            {
                const int32_t at = llama_batch_ext_add_token(batch, 0, tokens[k]);
                if (at < 0) { status = Failed; why = "a token did not fit into the batch"; break; }
                const llama_pos pos = static_cast<llama_pos>(k);
                llama_batch_ext_set_pos(batch, at, &pos);
                llama_batch_ext_set_output_logits(batch, at, k + 1 == tokens.size());
            }
            if (status != Ok) break;
            const int32_t r = llama_process(ctx, LLAMA_PROCESS_TYPE_DECODE, batch);
            if (r == 0)
            {
                cached.insert(cached.end(), tokens.begin() + static_cast<std::ptrdiff_t>(i), tokens.begin() + static_cast<std::ptrdiff_t>(end));
                i = end;
            }
            else if (r == 2 || p_.stop(busy_)) { status = Cancelled; why = "cancelled"; }
            else if (r == 1) { status = ContextFull; why = "the context is full"; }
            else { status = Failed; why = "llama.cpp could not compute the prompt (" + std::to_string(r) + ")"; }
        }
        llama_batch_ext_free(batch);
        if (status != Ok)
        {
            llama_memory_clear(mem, true); // the half that was computed is not known exactly
            cached.clear();
        }
        return status;
    }

    std::int32_t Host::generate(std::int32_t job, llama_context* ctx, std::vector<std::int32_t>& cached, const Settings& s, std::int32_t most, Output& out, std::string& why)
    {
        llama_sampler* chain = sampler(s, why);
        if (!chain) return BadGrammar;
        const llama_vocab* v = llama_model_get_vocab(model_);
        llama_batch_ext* batch = llama_batch_ext_init(ctx);
        std::string all;        // everything the model wrote
        std::size_t shown = 0;  // bytes of `all` that were sent to the game
        std::size_t answer = 0; // where the answer starts: after a thinking part
        bool thinking = false;
        const bool json = s.json || !s.json_schema.empty();
        std::int32_t status = Ok;
        out.finish = FinishLength;
        const std::int32_t n_ctx = static_cast<std::int32_t>(llama_n_ctx(ctx));
        const auto send = [&](std::size_t upto) {
            if (!s.stream || upto <= shown) return;
            Event e;
            e.kind = Event::Token;
            e.id = job;
            e.index = out.tokens;
            e.text = all.substr(shown, upto - shown);
            shown = upto;
            p_.emit(e);
        };
        for (; out.tokens < most; )
        {
            if (p_.stop(busy_)) { status = Cancelled; out.finish = FinishCancelled; why = "cancelled"; break; }
            const llama_token t = llama_sampler_sample(chain, ctx, -1);
            if (llama_vocab_is_eog(v, t)) { out.finish = FinishEnd; break; }
            char piece[256];
            int n = llama_token_to_piece(v, t, piece, sizeof piece, 0, false);
            if (n > 0) all.append(piece, static_cast<std::size_t>(n));
            ++out.tokens;

            // a thinking part (Qwen3 and others write <think>...</think> first) is kept apart unless the game wants it
            if (!s.keep_thinking)
            {
                if (!thinking && answer == 0 && all.size() >= 7 && trim(all).rfind("<think>", 0) == 0) thinking = true;
                if (thinking)
                {
                    const std::size_t close = all.find("</think>");
                    if (close != std::string::npos)
                    {
                        thinking = false;
                        answer = close + 8;
                        while (answer < all.size() && (all[answer] == '\n' || all[answer] == ' ')) ++answer;
                        shown = answer;
                    }
                }
            }
            // a stop text ends the answer; text that could still become one is held back
            std::size_t hold = all.size();
            if (!thinking)
            {
                bool stopped = false;
                for (const std::string& st : s.stop)
                {
                    const std::size_t at = all.find(st, answer);
                    if (at != std::string::npos) { all.resize(at); out.finish = FinishStopText; stopped = true; break; }
                    for (std::size_t k = std::min(st.size() - 1, all.size() - answer); k > 0; --k)
                        if (all.compare(all.size() - k, k, st, 0, k) == 0) { hold = std::min(hold, all.size() - k); break; }
                }
                if (stopped) break;
                // the start of "<think>" is held back too, until it is clear
                const std::string t = answer == 0 && !s.keep_thinking ? trim(all) : std::string("x");
                if (t.size() < 7 && std::string("<think>").compare(0, t.size(), t) == 0) hold = 0;
                send(std::min(hold, complete_utf8(all)));
                // JSON: done when the value is complete. The grammars allow whitespace after it, and small models go on writing it
                if (json)
                {
                    std::size_t end = all.size();
                    while (end > answer && std::isspace(static_cast<unsigned char>(all[end - 1]))) --end;
                    if (end > answer && (all[end - 1] == '}' || all[end - 1] == ']') && valid_json(all.substr(answer, end - answer)))
                    {
                        all.resize(end);
                        out.finish = FinishEnd;
                        break;
                    }
                }
            }

            // the next token goes into the context
            if (static_cast<std::int32_t>(cached.size()) >= n_ctx) { out.finish = FinishContextFull; break; }
            llama_batch_ext_clear(batch);
            const int32_t at = llama_batch_ext_add_token(batch, 0, t);
            const llama_pos pos = static_cast<llama_pos>(cached.size());
            llama_batch_ext_set_pos(batch, at, &pos);
            llama_batch_ext_set_output_logits(batch, at, true);
            const int32_t r = llama_process(ctx, LLAMA_PROCESS_TYPE_DECODE, batch);
            if (r == 0) { cached.push_back(t); continue; }
            if (r == 2 || p_.stop(busy_)) { status = Cancelled; out.finish = FinishCancelled; why = "cancelled"; }
            else if (r == 1) out.finish = FinishContextFull;
            else { status = Failed; out.finish = FinishError; why = "llama.cpp could not compute the next token (" + std::to_string(r) + ")"; }
            break;
        }
        llama_batch_ext_free(batch);
        llama_sampler_free(chain);
        if (thinking) { answer = all.size(); } // it never finished thinking
        if (status == Ok) send(complete_utf8(all));
        out.thinking = answer > 0 ? trim(all.substr(0, answer)) : std::string();
        if (out.thinking.rfind("<think>", 0) == 0) out.thinking = trim(out.thinking.substr(7));
        if (out.thinking.size() >= 8 && out.thinking.compare(out.thinking.size() - 8, 8, "</think>") == 0) out.thinking = trim(out.thinking.substr(0, out.thinking.size() - 8));
        out.text = valid_utf8(all.substr(std::min(answer, all.size())));
        return status;
    }

    void Host::say(Command& c)
    {
        Event e;
        e.kind = Event::Finished;
        e.id = c.id;
        Result& r = e.result;
        const auto i = chats_.find(c.chat);
        const auto finish = [&](std::int32_t status, const std::string& why) {
            r.status = status;
            r.error = why;
            if (status == Cancelled) r.finish = FinishCancelled;
            p_.emit(e);
        };
        if (i == chats_.end()) return finish(Cancelled, "the chat was destroyed");
        Chat& ch = i->second;
        const auto done = [&](std::int32_t status, const std::string& why) {
            finish(status, why);
            tell_chat(c.chat, ch);
        };
        if (!c.text.empty()) ch.history.push_back({RoleUser, c.text});
        if (p_.stop(c.id)) return done(Cancelled, "cancelled");
        if (!ch.ctx) return done(ch.status != Ok ? ch.status : Failed, ch.error.empty() ? "the chat has no context" : ch.error);

        const double start = clock_ms();
        const std::int32_t n_ctx = static_cast<std::int32_t>(llama_n_ctx(ch.ctx));
        std::string why;
        std::vector<std::int32_t> tokens;
        // too long for the context: the oldest messages go, the system text and the last message stay
        for (;;)
        {
            const std::string prompt = render(ch, true, why);
            if (prompt.empty()) return done(Failed, why);
            if (!tokenize(prompt, tokens)) return done(Failed, "the text could not be made into tokens");
            if (static_cast<std::int32_t>(tokens.size()) + std::min(c.settings.max_tokens, 64) <= n_ctx) break;
            auto first = std::find_if(ch.history.begin(), ch.history.end(), [](const Message& m) { return m.role != RoleSystem; });
            if (first == ch.history.end() || first + 1 == ch.history.end())
                return done(ContextFull, "the system text and the last message need " + std::to_string(tokens.size()) + " tokens, the context has " + std::to_string(n_ctx) + ": use a larger context_size");
            ch.history.erase(first);
            ++r.dropped;
        }
        r.prompt_tokens = static_cast<std::int32_t>(tokens.size());
        std::size_t same = 0;
        while (same < ch.cached.size() && same < tokens.size() && ch.cached[same] == tokens[same]) ++same;
        std::int32_t status = feed(ch.ctx, ch.cached, tokens, why);
        r.cached_tokens = static_cast<std::int32_t>(std::min(same, tokens.size() - 1));
        r.prompt_ms = ms_since(start);
        if (status != Ok) return done(status, why);

        const double gen = clock_ms();
        Output out;
        status = generate(c.id, ch.ctx, ch.cached, c.settings, std::min(c.settings.max_tokens, n_ctx - r.prompt_tokens), out, why);
        r.generate_ms = ms_since(gen);
        r.tokens = out.tokens;
        r.finish = out.finish;
        r.text = out.text;
        r.thinking = out.thinking;
        r.context_used = static_cast<std::int32_t>(ch.cached.size());
        r.context_size = n_ctx;
        r.json = c.settings.json || !c.settings.json_schema.empty();
        r.json_valid = r.json && valid_json(out.text);
        // the answer is part of the conversation, unless it was cancelled or failed
        if (status == Ok) ch.history.push_back({RoleAssistant, out.text});
        done(status, status == Ok ? std::string() : why);
    }

    void Host::complete(Command& c)
    {
        Event e;
        e.kind = Event::Finished;
        e.id = c.id;
        Result& r = e.result;
        const auto done = [&](std::int32_t status, const std::string& why) {
            r.status = status;
            r.error = why;
            if (status == Cancelled) r.finish = FinishCancelled;
            p_.emit(e);
        };
        if (p_.stop(c.id)) return done(Cancelled, "cancelled");
        if (!model_) return done(LoadFailed, "the model did not load");
        const double start = clock_ms();
        std::vector<std::int32_t> tokens;
        if (!tokenize(c.text, tokens) || tokens.empty()) return done(Failed, "the text could not be made into tokens");
        std::int32_t want = c.chat_options.context;
        if (want == 0) want = std::max(512, (static_cast<std::int32_t>(tokens.size()) + c.settings.max_tokens + 255) / 256 * 256);
        if (facts_.context_train > 0) want = std::min(want, facts_.context_train);
        if (static_cast<std::int32_t>(tokens.size()) + 1 > want) return done(ContextFull, "the prompt has " + std::to_string(tokens.size()) + " tokens, the context " + std::to_string(want));
        std::string why;
        // one context is kept for these jobs, while it is big enough
        if (scratch_ && static_cast<std::int32_t>(llama_n_ctx(scratch_)) < want) { llama_free(scratch_); scratch_ = nullptr; }
        if (!scratch_ && !(scratch_ = new_context(want, std::min(512, want), false, why))) return done(OutOfMemory, why);
        llama_memory_clear(llama_get_memory(scratch_), true);
        std::vector<std::int32_t> cached;
        r.prompt_tokens = static_cast<std::int32_t>(tokens.size());
        r.load_ms = ms_since(start);
        std::int32_t status = feed(scratch_, cached, tokens, why);
        r.prompt_ms = ms_since(start);
        if (status != Ok) return done(status, why);
        const double gen = clock_ms();
        Output out;
        status = generate(c.id, scratch_, cached, c.settings, std::min(c.settings.max_tokens, want - r.prompt_tokens), out, why);
        r.generate_ms = ms_since(gen);
        r.tokens = out.tokens;
        r.finish = out.finish;
        r.text = out.text;
        r.thinking = out.thinking;
        r.context_used = static_cast<std::int32_t>(cached.size());
        r.context_size = static_cast<std::int32_t>(llama_n_ctx(scratch_));
        r.json = c.settings.json || !c.settings.json_schema.empty();
        r.json_valid = r.json && valid_json(out.text);
        done(status, status == Ok ? std::string() : why);
    }

    // ---- embeddings ---------------------------------------------------------------------------------------------------------

    void Host::embed(Command& c)
    {
        Event e;
        e.kind = Event::Finished;
        e.id = c.id;
        Result& r = e.result;
        r.finish = FinishEnd;
        const auto done = [&](std::int32_t status, const std::string& why) {
            r.status = status;
            r.error = why;
            if (status != Ok) { r.vectors.clear(); r.finish = status == Cancelled ? FinishCancelled : FinishError; }
            p_.emit(e);
        };
        if (p_.stop(c.id)) return done(Cancelled, "cancelled");
        if (!model_) return done(LoadFailed, "the model did not load");
        const double start = clock_ms();
        std::vector<std::vector<std::int32_t>> all(c.texts.size());
        std::int32_t longest = 1;
        for (std::size_t i = 0; i < c.texts.size(); ++i)
        {
            if (!tokenize(c.texts[i], all[i])) return done(Failed, "a text could not be made into tokens");
            if (all[i].empty()) all[i].push_back(llama_vocab_bos(llama_model_get_vocab(model_)));
            longest = std::max(longest, static_cast<std::int32_t>(all[i].size()));
        }
        const std::int32_t limit = facts_.context_train > 0 ? facts_.context_train : 8192;
        if (longest > limit) return done(ContextFull, "a text has " + std::to_string(longest) + " tokens, the model reads at most " + std::to_string(limit));
        // the whole text must be computed in one go: the context grows when a longer one comes
        const std::int32_t want = std::min(limit, std::max(512, (longest + 255) / 256 * 256));
        std::string why;
        if (embed_ && static_cast<std::int32_t>(llama_n_ctx(embed_)) < want) { llama_free(embed_); embed_ = nullptr; }
        if (!embed_ && !(embed_ = new_context(want, want, true, why))) return done(OutOfMemory, why);
        const std::int32_t dims = llama_model_n_embd(model_);
        const llama_process_type kind = llama_model_has_encoder(model_) && !llama_model_has_decoder(model_) ? LLAMA_PROCESS_TYPE_ENCODE : LLAMA_PROCESS_TYPE_DECODE;
        llama_batch_ext* batch = llama_batch_ext_init(embed_);
        std::int32_t status = Ok;
        for (std::size_t i = 0; i < all.size() && status == Ok; ++i)
        {
            if (p_.stop(c.id)) { status = Cancelled; why = "cancelled"; break; }
            llama_memory_clear(llama_get_memory(embed_), true);
            llama_batch_ext_clear(batch);
            for (std::size_t k = 0; k < all[i].size(); ++k)
            {
                const int32_t at = llama_batch_ext_add_token(batch, 0, all[i][k]);
                const llama_pos pos = static_cast<llama_pos>(k);
                llama_batch_ext_set_pos(batch, at, &pos);
                llama_batch_ext_set_output_embd(batch, at, true);
            }
            const int32_t res = llama_process(embed_, kind, batch);
            if (res != 0) { status = res == 2 ? Cancelled : Failed; why = res == 2 ? "cancelled" : "llama.cpp could not compute the text (" + std::to_string(res) + ")"; break; }
            const float* v = llama_get_embeddings_seq(embed_, 0);
            if (!v) { status = Failed; why = "this model gives no embeddings"; break; }
            // made one long, so that the dot product of two is how alike they are (cosine similarity)
            double sum = 0;
            for (std::int32_t k = 0; k < dims; ++k) sum += static_cast<double>(v[k]) * v[k];
            const double scale = sum > 0 ? 1 / std::sqrt(sum) : 0;
            std::vector<float> out(static_cast<std::size_t>(dims));
            for (std::int32_t k = 0; k < dims; ++k) out[static_cast<std::size_t>(k)] = static_cast<float>(v[k] * scale);
            r.vectors.push_back(std::move(out));
            r.prompt_tokens += static_cast<std::int32_t>(all[i].size());
        }
        llama_batch_ext_free(batch);
        r.prompt_ms = ms_since(start);
        done(status, why);
    }
}
