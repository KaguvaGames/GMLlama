// GMLlama: the GML functions of spec.gmidl on top of core/ll_front. The same file on every platform, HTML5 included.
#include "GMLlama_native.h"

#include "core/ll_front.h"
#include "core/ll_text.h"

#include <cmath>
#include <cstdio>
#if defined(_WIN32)
#  define WIN32_LEAN_AND_MEAN
#  define NOMINMAX
#  include <windows.h>
#  include <psapi.h>
#elif defined(__APPLE__)
#  include <mach/mach.h>
#elif !defined(__EMSCRIPTEN__)
#  include <unistd.h>
#endif

using gm::wire::GMBuffer;
using gm::wire::GMFunction;
using namespace gll;

namespace
{
    constexpr const char* kVersion = "1.0.0";

    // A part of a buffer, copied: the game may change or delete it right after the call
    bool copy(const GMBuffer& b, std::int32_t offset, std::int32_t size, std::string& out)
    {
        if (b.data() && offset >= 0 && size > 0 && static_cast<std::uint64_t>(offset) + static_cast<std::uint64_t>(size) <= b.length())
        {
            out.assign(reinterpret_cast<const char*>(b.data()) + offset, static_cast<std::size_t>(size));
            return true;
        }
        (void)front::fail(InvalidArgument, std::to_string(size) + " bytes at offset " + std::to_string(offset) + " are not inside the buffer of " + std::to_string(b.data() ? b.length() : 0));
        return false;
    }

    gm_structs::LlamaModelInfo describe(const ModelState& s)
    {
        gm_structs::LlamaModelInfo o{};
        const ModelFacts& f = s.facts;
        o.model = s.model;
        o.ready = s.ready;
        o.status = s.status;
        o.error_message = s.error;
        o.name = f.name;
        o.architecture = f.architecture;
        o.description = f.description;
        o.chat_template = f.chat_template;
        o.has_chat_template = f.has_template;
        o.parameters = f.parameters;
        o.memory_bytes = f.bytes;
        o.context_train = f.context_train;
        o.embedding_size = f.embedding_size;
        o.layers = f.layers;
        o.vocabulary = f.vocabulary;
        o.embedding_model = f.embedding_model;
        o.device = f.device;
        o.device_name = f.device_name.substr(0, 200);
        o.gpu_layers = f.gpu_layers;
        o.fallback_reason = f.fallback;
        o.threads = f.threads;
        o.load_ms = f.load_ms;
        return o;
    }

    double per_second(std::int32_t n, double ms) { return n > 0 && ms > 0 ? n * 1000.0 / ms : 0; }

    gm_structs::LlamaResult describe(std::int32_t job, const Result& r)
    {
        gm_structs::LlamaResult o{};
        o.job = job;
        o.status = r.status;
        o.error_message = r.error;
        o.text = r.text;
        o.thinking = r.thinking;
        o.finish = r.finish;
        o.prompt_tokens = r.prompt_tokens;
        o.cached_tokens = r.cached_tokens;
        o.tokens = r.tokens;
        o.prompt_ms = r.prompt_ms;
        o.generate_ms = r.generate_ms;
        o.tokens_per_second = per_second(r.tokens, r.generate_ms);
        o.prompt_tokens_per_second = per_second(r.prompt_tokens - r.cached_tokens, r.prompt_ms);
        o.context_used = r.context_used;
        o.context_size = r.context_size;
        o.dropped_messages = r.dropped;
        o.json = r.json;
        o.json_valid = r.json_valid;
        return o;
    }

    gm_structs::LlamaEmbedResult describe_embed(std::int32_t job, const Result& r)
    {
        gm_structs::LlamaEmbedResult o{};
        o.job = job;
        o.status = r.status;
        o.error_message = r.error;
        for (const auto& v : r.vectors)
        {
            gm_structs::LlamaVector x{};
            x.values.assign(v.begin(), v.end());
            o.vectors.push_back(std::move(x));
        }
        o.dimensions = r.vectors.empty() ? 0 : static_cast<std::int32_t>(r.vectors[0].size());
        o.tokens = r.prompt_tokens;
        o.process_ms = r.prompt_ms;
        return o;
    }

    ModelOptions read(const std::optional<gm_structs::LlamaModelOptions>& in)
    {
        ModelOptions o;
        if (!in) return o;
        o.gpu_layers = in->gpu_layers.value_or(0);
        o.threads = in->threads.value_or(0);
        o.mmap = in->use_mmap.value_or(true);
        return o;
    }

    Settings read(const std::optional<gm_structs::LlamaSettings>& in, std::int32_t& context)
    {
        Settings s;
        context = 0;
        if (!in) return s;
        s.max_tokens = in->max_tokens.value_or(s.max_tokens);
        s.temperature = in->temperature.value_or(s.temperature);
        s.top_p = in->top_p.value_or(s.top_p);
        s.top_k = in->top_k.value_or(s.top_k);
        s.min_p = in->min_p.value_or(s.min_p);
        s.repeat_penalty = in->repeat_penalty.value_or(s.repeat_penalty);
        s.repeat_last_n = in->repeat_last_n.value_or(s.repeat_last_n);
        const double seed = in->seed.value_or(-1);
        // a fraction or a number out of range is caught by front::check
        s.seed = std::isfinite(seed) && seed == std::floor(seed) && seed >= -2 && seed <= 4294967295.0 ? static_cast<std::int64_t>(seed) : -2;
        if (in->stop) s.stop = *in->stop;
        s.grammar = in->grammar.value_or("");
        s.json_schema = in->json_schema.value_or("");
        s.json = in->json.value_or(false);
        s.stream = in->stream.value_or(true);
        s.keep_thinking = in->keep_thinking.value_or(false);
        context = in->context_size.value_or(0);
        return s;
    }

    ModelCallback model_callback(const GMFunction& f)
    {
        if (!f) return nullptr;
        return [f](const ModelState& s) { f.call(describe(s)); };
    }
    ResultCallback result_callback(const GMFunction& f)
    {
        if (!f) return nullptr;
        return [f](std::int32_t job, const Result& r) { f.call(describe(job, r)); };
    }
    std::string text_of(std::string_view s) { return joined_halves(std::string(s)); }
}

// ---- library ------------------------------------------------------------------------------------------------------------

std::string llama_get_version() { return kVersion; }
std::string llama_get_library_version() { return backend::library_version(); }
std::int32_t llama_get_support() { return backend::support_problem().empty() ? Ok : NotSupported; }
std::string llama_get_support_reason() { return backend::support_problem(); }
std::string llama_get_system_info() { return backend::system_info(); }
std::string llama_last_error() { return front::last_error(); }

namespace
{
    // The memory of the whole process as the system counts it: on iOS the "footprint" that decides when an app is stopped,
    // elsewhere what is in memory now. 0 when it can't be known (a browser)
    double memory_mb()
    {
#if defined(_WIN32)
        PROCESS_MEMORY_COUNTERS c{};
        if (K32GetProcessMemoryInfo(GetCurrentProcess(), &c, sizeof c)) return static_cast<double>(c.WorkingSetSize) / 1048576.0;
#elif defined(__APPLE__)
        task_vm_info_data_t v{};
        mach_msg_type_number_t n = TASK_VM_INFO_COUNT;
        if (task_info(mach_task_self(), TASK_VM_INFO, reinterpret_cast<task_info_t>(&v), &n) == KERN_SUCCESS)
            return static_cast<double>(v.phys_footprint) / 1048576.0;
#elif !defined(__EMSCRIPTEN__)
        if (FILE* f = std::fopen("/proc/self/statm", "r"))
        {
            long size = 0, resident = 0;
            const int got = std::fscanf(f, "%ld %ld", &size, &resident);
            std::fclose(f);
            if (got == 2) return static_cast<double>(resident) * static_cast<double>(sysconf(_SC_PAGESIZE)) / 1048576.0;
        }
#endif
        return 0;
    }
}

gm_structs::LlamaStats llama_get_stats()
{
    gm_structs::LlamaStats o{};
    front::counts(o.models, o.chats, o.jobs);
    o.memory_mb = memory_mb();
    return o;
}

std::int32_t llama_shutdown()
{
    front::shutdown();
    return Ok;
}

// ---- models -------------------------------------------------------------------------------------------------------------

std::int32_t llama_model_load(std::string_view path, const std::optional<gm_structs::LlamaModelOptions>& options, const GMFunction& callback)
{
    if (path.empty()) return front::fail(InvalidArgument, "the file name is empty");
    return front::load(text_of(path), "", read(options), model_callback(callback));
}

std::int32_t llama_model_load_buffer(GMBuffer model_data, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::LlamaModelOptions>& options, const GMFunction& callback)
{
    std::string bytes;
    if (!copy(model_data, offset, size, bytes)) return InvalidArgument;
    return front::load("", std::move(bytes), read(options), model_callback(callback));
}

std::int32_t llama_model_unload(std::int32_t model) { return front::release(model); }

gm_structs::LlamaModelInfo llama_model_get_info(std::int32_t model)
{
    ModelState s;
    (void)front::state(model, s);
    return describe(s);
}

bool llama_model_is_ready(std::int32_t model)
{
    ModelState s;
    return front::state(model, s) && s.ready;
}

// ---- chats --------------------------------------------------------------------------------------------------------------

std::int32_t llama_chat_create(std::int32_t model, const std::optional<gm_structs::LlamaChatOptions>& options)
{
    ChatOptions o;
    if (options)
    {
        o.system = options->system.value_or("");
        o.chat_template = options->chat_template.value_or("");
        o.context = options->context_size.value_or(o.context);
        o.batch = options->batch_size.value_or(o.batch);
    }
    return front::chat_create(model, std::move(o));
}

std::int32_t llama_chat_destroy(std::int32_t chat) { return front::chat_destroy(chat); }

std::int32_t llama_chat_say(std::int32_t chat, std::string_view text, const std::optional<gm_structs::LlamaSettings>& settings, const GMFunction& callback)
{
    std::int32_t context;
    Settings s = read(settings, context);
    return front::say(chat, text_of(text), std::move(s), result_callback(callback));
}

std::int32_t llama_chat_add(std::int32_t chat, std::int32_t role, std::string_view text)
{
    Message m;
    m.role = role;
    m.text = text_of(text);
    return front::chat_add(chat, std::move(m));
}

std::int32_t llama_chat_reset(std::int32_t chat) { return front::chat_reset(chat); }
std::int32_t llama_chat_set_system(std::int32_t chat, std::string_view text) { return front::chat_system(chat, text_of(text)); }

gm_structs::LlamaChatInfo llama_chat_get_info(std::int32_t chat)
{
    ChatView v;
    (void)front::chat_view(chat, v);
    gm_structs::LlamaChatInfo o{};
    o.chat = chat;
    o.model = v.model;
    o.status = v.state.status;
    o.error_message = v.state.error;
    o.chat_template = v.state.chat_template;
    o.context_used = v.state.context_used;
    o.context_size = v.state.context_size;
    o.context_bytes = v.state.context_bytes;
    o.jobs = v.jobs;
    // extgen counts an array's items in 16 bits: the newest messages when there are more
    const std::size_t from = v.state.history.size() > 65535 ? v.state.history.size() - 65535 : 0;
    for (std::size_t i = from; i < v.state.history.size(); ++i)
    {
        gm_structs::LlamaMessage m{};
        m.role = v.state.history[i].role;
        m.text = v.state.history[i].text;
        o.history.push_back(std::move(m));
    }
    return o;
}

// ---- text ---------------------------------------------------------------------------------------------------------------

std::int32_t llama_complete(std::int32_t model, std::string_view prompt, const std::optional<gm_structs::LlamaSettings>& settings, const GMFunction& callback)
{
    std::int32_t context;
    Settings s = read(settings, context);
    return front::complete(model, text_of(prompt), std::move(s), context, result_callback(callback));
}

std::int32_t llama_embed(std::int32_t model, const std::vector<std::string_view>& texts, const GMFunction& callback)
{
    std::vector<std::string> list;
    for (std::string_view t : texts) list.push_back(text_of(t));
    ResultCallback done;
    if (callback) done = [callback](std::int32_t job, const Result& r) { callback.call(describe_embed(job, r)); };
    return front::embed(model, std::move(list), std::move(done));
}

// ---- jobs ---------------------------------------------------------------------------------------------------------------

std::int32_t llama_job_on_token(std::int32_t job, const GMFunction& callback)
{
    if (!callback) return front::fail(InvalidArgument, "no callback");
    return front::follow(job, [callback](std::int32_t id, std::int32_t index, const std::string& text) {
        gm_structs::LlamaToken o{};
        o.job = id;
        o.index = index;
        o.text = text;
        callback.call(o);
    });
}

std::int32_t llama_job_cancel(std::int32_t job) { return front::cancel(job); }
bool llama_job_is_active(std::int32_t job) { return front::active_job(job); }
