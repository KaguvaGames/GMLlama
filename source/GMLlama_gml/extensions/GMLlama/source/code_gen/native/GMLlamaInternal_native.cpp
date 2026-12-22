// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMLlamaInternal_native.h"
#include "GMLlamaInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMLlama_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMLlama_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__llama_get_version()
{
    static std::string __result;
    __result = llama_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__llama_get_library_version()
{
    static std::string __result;
    __result = llama_get_library_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__llama_get_support()
{
    auto&& __result = llama_get_support();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__llama_get_support_reason()
{
    static std::string __result;
    __result = llama_get_support_reason();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__llama_get_system_info()
{
    static std::string __result;
    __result = llama_get_system_info();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__llama_last_error()
{
    static std::string __result;
    __result = llama_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__llama_get_stats(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = llama_get_stats();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LlamaStats
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__llama_shutdown()
{
    auto&& __result = llama_shutdown();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_model_load(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: path, type: String
    std::string_view path = gm::wire::codec::readValue<std::string_view>(__br);

    // field: options, type: optional<struct LlamaModelOptions>
    std::optional<gm_structs::LlamaModelOptions> options = gm::wire::codec::readOptional<gm_structs::LlamaModelOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = llama_model_load(path, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_model_load_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model_data, type: Buffer
    gm::wire::GMBuffer model_data = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: size, type: Int32
    std::int32_t size = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct LlamaModelOptions>
    std::optional<gm_structs::LlamaModelOptions> options = gm::wire::codec::readOptional<gm_structs::LlamaModelOptions>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = llama_model_load_buffer(model_data, offset, size, options, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_model_unload(double model)
{
    auto&& __result = llama_model_unload(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = llama_model_get_info(static_cast<std::int32_t>(model));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LlamaModelInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__llama_model_is_ready(double model)
{
    auto&& __result = llama_model_is_ready(static_cast<std::int32_t>(model));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_create(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: options, type: optional<struct LlamaChatOptions>
    std::optional<gm_structs::LlamaChatOptions> options = gm::wire::codec::readOptional<gm_structs::LlamaChatOptions>(__br);

    auto&& __result = llama_chat_create(model, options);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_destroy(double chat)
{
    auto&& __result = llama_chat_destroy(static_cast<std::int32_t>(chat));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_say(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: chat, type: Int32
    std::int32_t chat = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: text, type: String
    std::string_view text = gm::wire::codec::readValue<std::string_view>(__br);

    // field: settings, type: optional<struct LlamaSettings>
    std::optional<gm_structs::LlamaSettings> settings = gm::wire::codec::readOptional<gm_structs::LlamaSettings>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = llama_chat_say(chat, text, settings, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_add(double chat, double role, char* text)
{
    auto&& __result = llama_chat_add(static_cast<std::int32_t>(chat), static_cast<std::int32_t>(role), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_reset(double chat)
{
    auto&& __result = llama_chat_reset(static_cast<std::int32_t>(chat));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_set_system(double chat, char* text)
{
    auto&& __result = llama_chat_set_system(static_cast<std::int32_t>(chat), text);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_chat_get_info(double chat, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = llama_chat_get_info(static_cast<std::int32_t>(chat));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct LlamaChatInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__llama_complete(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: prompt, type: String
    std::string_view prompt = gm::wire::codec::readValue<std::string_view>(__br);

    // field: settings, type: optional<struct LlamaSettings>
    std::optional<gm_structs::LlamaSettings> settings = gm::wire::codec::readOptional<gm_structs::LlamaSettings>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = llama_complete(model, prompt, settings, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_embed(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: model, type: Int32
    std::int32_t model = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: texts, type: String[]
    std::vector<std::string_view> texts = gm::wire::codec::readVector<std::string_view>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = llama_embed(model, texts, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_job_on_token(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: job, type: Int32
    std::int32_t job = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = llama_job_on_token(job, callback);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_job_cancel(double job)
{
    auto&& __result = llama_job_cancel(static_cast<std::int32_t>(job));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__llama_job_is_active(double job)
{
    auto&& __result = llama_job_is_active(static_cast<std::int32_t>(job));
    return static_cast<double>(__result);
}

