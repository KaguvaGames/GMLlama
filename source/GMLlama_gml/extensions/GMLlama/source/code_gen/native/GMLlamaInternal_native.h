// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class LlamaStatus : std::int32_t
    {
        Ok = 0,
        InvalidHandle = -1,
        InvalidArgument = -2,
        FileNotFound = -3,
        LoadFailed = -4,
        OutOfMemory = -5,
        NotSupported = -6,
        Cancelled = -7,
        Failed = -8,
        BadGrammar = -9,
        ContextFull = -10,
        Busy = -11
    };

    enum class LlamaFinish : std::int32_t
    {
        End = 0,
        Length = 1,
        StopText = 2,
        Cancelled = 3,
        ContextFull = 4,
        Error = 5
    };

    enum class LlamaRole : std::int32_t
    {
        System = 0,
        User = 1,
        Assistant = 2
    };

    enum class LlamaDevice : std::int32_t
    {
        Processor = 0,
        Graphics = 1
    };

}


namespace gm_structs
{
    struct LlamaModelOptions;
    struct LlamaChatOptions;
    struct LlamaSettings;
    struct LlamaModelInfo;
    struct LlamaResult;
    struct LlamaToken;
    struct LlamaMessage;
    struct LlamaVector;
    struct LlamaStats;
    struct LlamaChatInfo;
    struct LlamaEmbedResult;

    struct LlamaModelOptions
    {
        std::optional<std::int32_t> gpu_layers;
        std::optional<std::int32_t> threads;
        std::optional<bool> use_mmap;
    };

    struct LlamaChatOptions
    {
        std::optional<std::string> system;
        std::optional<std::int32_t> context_size;
        std::optional<std::int32_t> batch_size;
        std::optional<std::string> chat_template;
    };

    struct LlamaSettings
    {
        std::optional<std::int32_t> max_tokens;
        std::optional<double> temperature;
        std::optional<double> top_p;
        std::optional<std::int32_t> top_k;
        std::optional<double> min_p;
        std::optional<double> repeat_penalty;
        std::optional<std::int32_t> repeat_last_n;
        std::optional<double> seed;
        std::optional<std::vector<std::string>> stop;
        std::optional<std::string> grammar;
        std::optional<std::string> json_schema;
        std::optional<bool> json;
        std::optional<bool> stream;
        std::optional<bool> keep_thinking;
        std::optional<std::int32_t> context_size;
    };

    struct LlamaModelInfo
    {
        std::int32_t model;
        bool ready;
        std::int32_t status;
        std::string error_message;
        std::string name;
        std::string architecture;
        std::string description;
        std::string chat_template;
        bool has_chat_template;
        double parameters;
        double memory_bytes;
        std::int32_t context_train;
        std::int32_t embedding_size;
        std::int32_t layers;
        std::int32_t vocabulary;
        bool embedding_model;
        std::int32_t device;
        std::string device_name;
        std::int32_t gpu_layers;
        std::string fallback_reason;
        std::int32_t threads;
        double load_ms;
    };

    struct LlamaResult
    {
        std::int32_t job;
        std::int32_t status;
        std::string error_message;
        std::string text;
        std::string thinking;
        std::int32_t finish;
        std::int32_t prompt_tokens;
        std::int32_t cached_tokens;
        std::int32_t tokens;
        double prompt_ms;
        double generate_ms;
        double tokens_per_second;
        double prompt_tokens_per_second;
        std::int32_t context_used;
        std::int32_t context_size;
        std::int32_t dropped_messages;
        bool json;
        bool json_valid;
    };

    struct LlamaToken
    {
        std::int32_t job;
        std::int32_t index;
        std::string text;
    };

    struct LlamaMessage
    {
        std::int32_t role;
        std::string text;
    };

    struct LlamaVector
    {
        std::vector<double> values;
    };

    struct LlamaStats
    {
        std::int32_t models;
        std::int32_t chats;
        std::int32_t jobs;
        double memory_mb;
    };

    struct LlamaChatInfo
    {
        std::int32_t chat;
        std::int32_t model;
        std::int32_t status;
        std::string error_message;
        std::string chat_template;
        std::int32_t context_used;
        std::int32_t context_size;
        double context_bytes;
        std::int32_t jobs;
        std::vector<gm_structs::LlamaMessage> history;
    };

    struct LlamaEmbedResult
    {
        std::int32_t job;
        std::int32_t status;
        std::string error_message;
        std::vector<gm_structs::LlamaVector> vectors;
        std::int32_t dimensions;
        std::int32_t tokens;
        double process_ms;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::LlamaModelOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaModelOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.gpu_layers);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.use_mmap);
    }

    template<>
    inline gm_structs::LlamaModelOptions readValue<gm_structs::LlamaModelOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaModelOptions obj;
        obj.gpu_layers = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.threads = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.use_mmap = gm::wire::codec::readOptional<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaChatOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaChatOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.system);
        gm::wire::codec::writeValue(_buf, obj.context_size);
        gm::wire::codec::writeValue(_buf, obj.batch_size);
        gm::wire::codec::writeValue(_buf, obj.chat_template);
    }

    template<>
    inline gm_structs::LlamaChatOptions readValue<gm_structs::LlamaChatOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaChatOptions obj;
        obj.system = gm::wire::codec::readOptional<std::string>(_buf);
        obj.context_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.batch_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.chat_template = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaSettings>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaSettings& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.max_tokens);
        gm::wire::codec::writeValue(_buf, obj.temperature);
        gm::wire::codec::writeValue(_buf, obj.top_p);
        gm::wire::codec::writeValue(_buf, obj.top_k);
        gm::wire::codec::writeValue(_buf, obj.min_p);
        gm::wire::codec::writeValue(_buf, obj.repeat_penalty);
        gm::wire::codec::writeValue(_buf, obj.repeat_last_n);
        gm::wire::codec::writeValue(_buf, obj.seed);
        gm::wire::codec::writeValue(_buf, obj.stop);
        gm::wire::codec::writeValue(_buf, obj.grammar);
        gm::wire::codec::writeValue(_buf, obj.json_schema);
        gm::wire::codec::writeValue(_buf, obj.json);
        gm::wire::codec::writeValue(_buf, obj.stream);
        gm::wire::codec::writeValue(_buf, obj.keep_thinking);
        gm::wire::codec::writeValue(_buf, obj.context_size);
    }

    template<>
    inline gm_structs::LlamaSettings readValue<gm_structs::LlamaSettings>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaSettings obj;
        obj.max_tokens = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.temperature = gm::wire::codec::readOptional<double>(_buf);
        obj.top_p = gm::wire::codec::readOptional<double>(_buf);
        obj.top_k = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.min_p = gm::wire::codec::readOptional<double>(_buf);
        obj.repeat_penalty = gm::wire::codec::readOptional<double>(_buf);
        obj.repeat_last_n = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.seed = gm::wire::codec::readOptional<double>(_buf);
        obj.stop = gm::wire::codec::readOptional<std::vector<std::string>>(_buf);
        obj.grammar = gm::wire::codec::readOptional<std::string>(_buf);
        obj.json_schema = gm::wire::codec::readOptional<std::string>(_buf);
        obj.json = gm::wire::codec::readOptional<bool>(_buf);
        obj.stream = gm::wire::codec::readOptional<bool>(_buf);
        obj.keep_thinking = gm::wire::codec::readOptional<bool>(_buf);
        obj.context_size = gm::wire::codec::readOptional<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaModelInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaModelInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.model);
        gm::wire::codec::writeValue(_buf, obj.ready);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.name);
        gm::wire::codec::writeValue(_buf, obj.architecture);
        gm::wire::codec::writeValue(_buf, obj.description);
        gm::wire::codec::writeValue(_buf, obj.chat_template);
        gm::wire::codec::writeValue(_buf, obj.has_chat_template);
        gm::wire::codec::writeValue(_buf, obj.parameters);
        gm::wire::codec::writeValue(_buf, obj.memory_bytes);
        gm::wire::codec::writeValue(_buf, obj.context_train);
        gm::wire::codec::writeValue(_buf, obj.embedding_size);
        gm::wire::codec::writeValue(_buf, obj.layers);
        gm::wire::codec::writeValue(_buf, obj.vocabulary);
        gm::wire::codec::writeValue(_buf, obj.embedding_model);
        gm::wire::codec::writeValue(_buf, obj.device);
        gm::wire::codec::writeValue(_buf, obj.device_name);
        gm::wire::codec::writeValue(_buf, obj.gpu_layers);
        gm::wire::codec::writeValue(_buf, obj.fallback_reason);
        gm::wire::codec::writeValue(_buf, obj.threads);
        gm::wire::codec::writeValue(_buf, obj.load_ms);
    }

    template<>
    inline gm_structs::LlamaModelInfo readValue<gm_structs::LlamaModelInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaModelInfo obj;
        obj.model = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.ready = gm::wire::codec::readValue<bool>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.name = gm::wire::codec::readValue<std::string>(_buf);
        obj.architecture = gm::wire::codec::readValue<std::string>(_buf);
        obj.description = gm::wire::codec::readValue<std::string>(_buf);
        obj.chat_template = gm::wire::codec::readValue<std::string>(_buf);
        obj.has_chat_template = gm::wire::codec::readValue<bool>(_buf);
        obj.parameters = gm::wire::codec::readValue<double>(_buf);
        obj.memory_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.context_train = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.embedding_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.layers = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.vocabulary = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.embedding_model = gm::wire::codec::readValue<bool>(_buf);
        obj.device = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.device_name = gm::wire::codec::readValue<std::string>(_buf);
        obj.gpu_layers = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.fallback_reason = gm::wire::codec::readValue<std::string>(_buf);
        obj.threads = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.load_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaResult>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.thinking);
        gm::wire::codec::writeValue(_buf, obj.finish);
        gm::wire::codec::writeValue(_buf, obj.prompt_tokens);
        gm::wire::codec::writeValue(_buf, obj.cached_tokens);
        gm::wire::codec::writeValue(_buf, obj.tokens);
        gm::wire::codec::writeValue(_buf, obj.prompt_ms);
        gm::wire::codec::writeValue(_buf, obj.generate_ms);
        gm::wire::codec::writeValue(_buf, obj.tokens_per_second);
        gm::wire::codec::writeValue(_buf, obj.prompt_tokens_per_second);
        gm::wire::codec::writeValue(_buf, obj.context_used);
        gm::wire::codec::writeValue(_buf, obj.context_size);
        gm::wire::codec::writeValue(_buf, obj.dropped_messages);
        gm::wire::codec::writeValue(_buf, obj.json);
        gm::wire::codec::writeValue(_buf, obj.json_valid);
    }

    template<>
    inline gm_structs::LlamaResult readValue<gm_structs::LlamaResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaResult obj;
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.thinking = gm::wire::codec::readValue<std::string>(_buf);
        obj.finish = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.prompt_tokens = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.cached_tokens = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tokens = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.prompt_ms = gm::wire::codec::readValue<double>(_buf);
        obj.generate_ms = gm::wire::codec::readValue<double>(_buf);
        obj.tokens_per_second = gm::wire::codec::readValue<double>(_buf);
        obj.prompt_tokens_per_second = gm::wire::codec::readValue<double>(_buf);
        obj.context_used = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.context_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.dropped_messages = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.json = gm::wire::codec::readValue<bool>(_buf);
        obj.json_valid = gm::wire::codec::readValue<bool>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaToken>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaToken& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.index);
        gm::wire::codec::writeValue(_buf, obj.text);
    }

    template<>
    inline gm_structs::LlamaToken readValue<gm_structs::LlamaToken>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaToken obj;
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.index = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaMessage>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaMessage& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.role);
        gm::wire::codec::writeValue(_buf, obj.text);
    }

    template<>
    inline gm_structs::LlamaMessage readValue<gm_structs::LlamaMessage>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaMessage obj;
        obj.role = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaVector>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaVector& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.values);
    }

    template<>
    inline gm_structs::LlamaVector readValue<gm_structs::LlamaVector>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaVector obj;
        obj.values = gm::wire::codec::readVector<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaStats>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaStats& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.models);
        gm::wire::codec::writeValue(_buf, obj.chats);
        gm::wire::codec::writeValue(_buf, obj.jobs);
        gm::wire::codec::writeValue(_buf, obj.memory_mb);
    }

    template<>
    inline gm_structs::LlamaStats readValue<gm_structs::LlamaStats>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaStats obj;
        obj.models = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.chats = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.jobs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.memory_mb = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaChatInfo>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaChatInfo& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.chat);
        gm::wire::codec::writeValue(_buf, obj.model);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.chat_template);
        gm::wire::codec::writeValue(_buf, obj.context_used);
        gm::wire::codec::writeValue(_buf, obj.context_size);
        gm::wire::codec::writeValue(_buf, obj.context_bytes);
        gm::wire::codec::writeValue(_buf, obj.jobs);
        gm::wire::codec::writeValue(_buf, obj.history);
    }

    template<>
    inline gm_structs::LlamaChatInfo readValue<gm_structs::LlamaChatInfo>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaChatInfo obj;
        obj.chat = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.model = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.chat_template = gm::wire::codec::readValue<std::string>(_buf);
        obj.context_used = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.context_size = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.context_bytes = gm::wire::codec::readValue<double>(_buf);
        obj.jobs = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.history = gm::wire::codec::readVector<gm_structs::LlamaMessage>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::LlamaEmbedResult>(gm::byteio::IByteWriter& _buf, const gm_structs::LlamaEmbedResult& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.job);
        gm::wire::codec::writeValue(_buf, obj.status);
        gm::wire::codec::writeValue(_buf, obj.error_message);
        gm::wire::codec::writeValue(_buf, obj.vectors);
        gm::wire::codec::writeValue(_buf, obj.dimensions);
        gm::wire::codec::writeValue(_buf, obj.tokens);
        gm::wire::codec::writeValue(_buf, obj.process_ms);
    }

    template<>
    inline gm_structs::LlamaEmbedResult readValue<gm_structs::LlamaEmbedResult>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::LlamaEmbedResult obj;
        obj.job = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.status = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.error_message = gm::wire::codec::readValue<std::string>(_buf);
        obj.vectors = gm::wire::codec::readVector<gm_structs::LlamaVector>(_buf);
        obj.dimensions = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.tokens = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.process_ms = gm::wire::codec::readValue<double>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::LlamaModelOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaChatOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaSettings>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaModelInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 4;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaToken>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 5;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaMessage>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 6;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaVector>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 7;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaStats>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 8;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaChatInfo>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 9;
    };

    template<>
    struct gm_struct_traits<gm_structs::LlamaEmbedResult>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 10;
    };

}

std::string llama_get_version();
std::string llama_get_library_version();
std::int32_t llama_get_support();
std::string llama_get_support_reason();
std::string llama_get_system_info();
std::string llama_last_error();
gm_structs::LlamaStats llama_get_stats();
std::int32_t llama_shutdown();
std::int32_t llama_model_load(std::string_view path, const std::optional<gm_structs::LlamaModelOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t llama_model_load_buffer(gm::wire::GMBuffer model_data, std::int32_t offset, std::int32_t size, const std::optional<gm_structs::LlamaModelOptions>& options, const gm::wire::GMFunction& callback);
std::int32_t llama_model_unload(std::int32_t model);
gm_structs::LlamaModelInfo llama_model_get_info(std::int32_t model);
bool llama_model_is_ready(std::int32_t model);
std::int32_t llama_chat_create(std::int32_t model, const std::optional<gm_structs::LlamaChatOptions>& options);
std::int32_t llama_chat_destroy(std::int32_t chat);
std::int32_t llama_chat_say(std::int32_t chat, std::string_view text, const std::optional<gm_structs::LlamaSettings>& settings, const gm::wire::GMFunction& callback);
std::int32_t llama_chat_add(std::int32_t chat, std::int32_t role, std::string_view text);
std::int32_t llama_chat_reset(std::int32_t chat);
std::int32_t llama_chat_set_system(std::int32_t chat, std::string_view text);
gm_structs::LlamaChatInfo llama_chat_get_info(std::int32_t chat);
std::int32_t llama_complete(std::int32_t model, std::string_view prompt, const std::optional<gm_structs::LlamaSettings>& settings, const gm::wire::GMFunction& callback);
std::int32_t llama_embed(std::int32_t model, const std::vector<std::string_view>& texts, const gm::wire::GMFunction& callback);
std::int32_t llama_job_on_token(std::int32_t job, const gm::wire::GMFunction& callback);
std::int32_t llama_job_cancel(std::int32_t job);
bool llama_job_is_active(std::int32_t job);
