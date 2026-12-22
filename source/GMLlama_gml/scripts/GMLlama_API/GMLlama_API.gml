// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum LlamaStatus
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
}

enum LlamaFinish
{
    End = 0,
    Length = 1,
    StopText = 2,
    Cancelled = 3,
    ContextFull = 4,
    Error = 5
}

enum LlamaRole
{
    System = 0,
    User = 1,
    Assistant = 2
}

enum LlamaDevice
{
    Processor = 0,
    Graphics = 1
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.LlamaModelOptions}
 */
function LlamaModelOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 4235259671;

    self.gpu_layers = undefined;
    self.threads = undefined;
    self.use_mmap = undefined;

}

/**
 * @returns {Struct.LlamaChatOptions}
 */
function LlamaChatOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2870733174;

    self.system = undefined;
    self.context_size = undefined;
    self.batch_size = undefined;
    self.chat_template = undefined;

}

/**
 * @returns {Struct.LlamaSettings}
 */
function LlamaSettings() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1323312131;

    self.max_tokens = undefined;
    self.temperature = undefined;
    self.top_p = undefined;
    self.top_k = undefined;
    self.min_p = undefined;
    self.repeat_penalty = undefined;
    self.repeat_last_n = undefined;
    self.seed = undefined;
    self.stop = undefined;
    self.grammar = undefined;
    self.json_schema = undefined;
    self.json = undefined;
    self.stream = undefined;
    self.keep_thinking = undefined;
    self.context_size = undefined;

}

/**
 * @returns {Struct.LlamaModelInfo}
 */
function LlamaModelInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3202170775;

    self.model = undefined;
    self.ready = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.name = undefined;
    self.architecture = undefined;
    self.description = undefined;
    self.chat_template = undefined;
    self.has_chat_template = undefined;
    self.parameters = undefined;
    self.memory_bytes = undefined;
    self.context_train = undefined;
    self.embedding_size = undefined;
    self.layers = undefined;
    self.vocabulary = undefined;
    self.embedding_model = undefined;
    self.device = undefined;
    self.device_name = undefined;
    self.gpu_layers = undefined;
    self.fallback_reason = undefined;
    self.threads = undefined;
    self.load_ms = undefined;

}

/**
 * @returns {Struct.LlamaResult}
 */
function LlamaResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2831322655;

    self.job = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.text = undefined;
    self.thinking = undefined;
    self.finish = undefined;
    self.prompt_tokens = undefined;
    self.cached_tokens = undefined;
    self.tokens = undefined;
    self.prompt_ms = undefined;
    self.generate_ms = undefined;
    self.tokens_per_second = undefined;
    self.prompt_tokens_per_second = undefined;
    self.context_used = undefined;
    self.context_size = undefined;
    self.dropped_messages = undefined;
    self.json = undefined;
    self.json_valid = undefined;

}

/**
 * @returns {Struct.LlamaToken}
 */
function LlamaToken() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2709612515;

    self.job = undefined;
    self.index = undefined;
    self.text = undefined;

}

/**
 * @returns {Struct.LlamaMessage}
 */
function LlamaMessage() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1767001365;

    self.role = undefined;
    self.text = undefined;

}

/**
 * @returns {Struct.LlamaVector}
 */
function LlamaVector() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2618264861;

    self.values = undefined;

}

/**
 * @returns {Struct.LlamaStats}
 */
function LlamaStats() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2475338445;

    self.models = undefined;
    self.chats = undefined;
    self.jobs = undefined;
    self.memory_mb = undefined;

}

/**
 * @returns {Struct.LlamaChatInfo}
 */
function LlamaChatInfo() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 3373390292;

    self.chat = undefined;
    self.model = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.chat_template = undefined;
    self.context_used = undefined;
    self.context_size = undefined;
    self.context_bytes = undefined;
    self.jobs = undefined;
    self.history = undefined;

}

/**
 * @returns {Struct.LlamaEmbedResult}
 */
function LlamaEmbedResult() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1658367762;

    self.job = undefined;
    self.status = undefined;
    self.error_message = undefined;
    self.vectors = undefined;
    self.dimensions = undefined;
    self.tokens = undefined;
    self.process_ms = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __LlamaModelOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaModelOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaModelOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: gpu_layers, type: optional<Int32>
        if (is_undefined(self.gpu_layers))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.gpu_layers)) show_error($"{_where} :: self.gpu_layers expected number", true);
            buffer_write(_buffer, buffer_s32, self.gpu_layers);
        }

        // field: threads, type: optional<Int32>
        if (is_undefined(self.threads))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
            buffer_write(_buffer, buffer_s32, self.threads);
        }

        // field: use_mmap, type: optional<Bool>
        if (is_undefined(self.use_mmap))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.use_mmap)) show_error($"{_where} :: self.use_mmap expected bool", true);
            buffer_write(_buffer, buffer_bool, self.use_mmap);
        }

    }
}

/**
 * @func __LlamaModelOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaModelOptions}
 * @ignore
 */
function __LlamaModelOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaModelOptions();
    with (_inst)
    {
        // field: gpu_layers, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.gpu_layers = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.gpu_layers = undefined;
        }

        // field: threads, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.threads = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.threads = undefined;
        }

        // field: use_mmap, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.use_mmap = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.use_mmap = undefined;
        }

    }

    return _inst;
}

/**
 * @func __LlamaChatOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaChatOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaChatOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: system, type: optional<String>
        if (is_undefined(self.system))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.system)) show_error($"{_where} :: self.system expected string", true);
            __llama_put_text(_buffer, self.system);
        }

        // field: context_size, type: optional<Int32>
        if (is_undefined(self.context_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.context_size)) show_error($"{_where} :: self.context_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.context_size);
        }

        // field: batch_size, type: optional<Int32>
        if (is_undefined(self.batch_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.batch_size)) show_error($"{_where} :: self.batch_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.batch_size);
        }

        // field: chat_template, type: optional<String>
        if (is_undefined(self.chat_template))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.chat_template)) show_error($"{_where} :: self.chat_template expected string", true);
            __llama_put_text(_buffer, self.chat_template);
        }

    }
}

/**
 * @func __LlamaChatOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaChatOptions}
 * @ignore
 */
function __LlamaChatOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaChatOptions();
    with (_inst)
    {
        // field: system, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.system = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.system = undefined;
        }

        // field: context_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.context_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.context_size = undefined;
        }

        // field: batch_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.batch_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.batch_size = undefined;
        }

        // field: chat_template, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.chat_template = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.chat_template = undefined;
        }

    }

    return _inst;
}

/**
 * @func __LlamaSettings_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaSettings} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaSettings_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: max_tokens, type: optional<Int32>
        if (is_undefined(self.max_tokens))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.max_tokens)) show_error($"{_where} :: self.max_tokens expected number", true);
            buffer_write(_buffer, buffer_s32, self.max_tokens);
        }

        // field: temperature, type: optional<Float64>
        if (is_undefined(self.temperature))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.temperature)) show_error($"{_where} :: self.temperature expected number", true);
            buffer_write(_buffer, buffer_f64, self.temperature);
        }

        // field: top_p, type: optional<Float64>
        if (is_undefined(self.top_p))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.top_p)) show_error($"{_where} :: self.top_p expected number", true);
            buffer_write(_buffer, buffer_f64, self.top_p);
        }

        // field: top_k, type: optional<Int32>
        if (is_undefined(self.top_k))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.top_k)) show_error($"{_where} :: self.top_k expected number", true);
            buffer_write(_buffer, buffer_s32, self.top_k);
        }

        // field: min_p, type: optional<Float64>
        if (is_undefined(self.min_p))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.min_p)) show_error($"{_where} :: self.min_p expected number", true);
            buffer_write(_buffer, buffer_f64, self.min_p);
        }

        // field: repeat_penalty, type: optional<Float64>
        if (is_undefined(self.repeat_penalty))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.repeat_penalty)) show_error($"{_where} :: self.repeat_penalty expected number", true);
            buffer_write(_buffer, buffer_f64, self.repeat_penalty);
        }

        // field: repeat_last_n, type: optional<Int32>
        if (is_undefined(self.repeat_last_n))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.repeat_last_n)) show_error($"{_where} :: self.repeat_last_n expected number", true);
            buffer_write(_buffer, buffer_s32, self.repeat_last_n);
        }

        // field: seed, type: optional<Float64>
        if (is_undefined(self.seed))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.seed)) show_error($"{_where} :: self.seed expected number", true);
            buffer_write(_buffer, buffer_f64, self.seed);
        }

        // field: stop, type: optional<String[]>
        if (is_undefined(self.stop))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_array(self.stop)) show_error($"{_where} :: self.stop expected array", true);
            var __length__ = array_length(self.stop);
            buffer_write(_buffer, buffer_u32, __length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                if (!is_string(self.stop[_i])) show_error($"{_where} :: self.stop[_i] expected string", true);
                __llama_put_text(_buffer, self.stop[_i]);
            }
        }

        // field: grammar, type: optional<String>
        if (is_undefined(self.grammar))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.grammar)) show_error($"{_where} :: self.grammar expected string", true);
            __llama_put_text(_buffer, self.grammar);
        }

        // field: json_schema, type: optional<String>
        if (is_undefined(self.json_schema))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.json_schema)) show_error($"{_where} :: self.json_schema expected string", true);
            __llama_put_text(_buffer, self.json_schema);
        }

        // field: json, type: optional<Bool>
        if (is_undefined(self.json))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.json)) show_error($"{_where} :: self.json expected bool", true);
            buffer_write(_buffer, buffer_bool, self.json);
        }

        // field: stream, type: optional<Bool>
        if (is_undefined(self.stream))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.stream)) show_error($"{_where} :: self.stream expected bool", true);
            buffer_write(_buffer, buffer_bool, self.stream);
        }

        // field: keep_thinking, type: optional<Bool>
        if (is_undefined(self.keep_thinking))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_bool(self.keep_thinking)) show_error($"{_where} :: self.keep_thinking expected bool", true);
            buffer_write(_buffer, buffer_bool, self.keep_thinking);
        }

        // field: context_size, type: optional<Int32>
        if (is_undefined(self.context_size))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.context_size)) show_error($"{_where} :: self.context_size expected number", true);
            buffer_write(_buffer, buffer_s32, self.context_size);
        }

    }
}

/**
 * @func __LlamaSettings_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaSettings}
 * @ignore
 */
function __LlamaSettings_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaSettings();
    with (_inst)
    {
        // field: max_tokens, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.max_tokens = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.max_tokens = undefined;
        }

        // field: temperature, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.temperature = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.temperature = undefined;
        }

        // field: top_p, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.top_p = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.top_p = undefined;
        }

        // field: top_k, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.top_k = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.top_k = undefined;
        }

        // field: min_p, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.min_p = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.min_p = undefined;
        }

        // field: repeat_penalty, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.repeat_penalty = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.repeat_penalty = undefined;
        }

        // field: repeat_last_n, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.repeat_last_n = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.repeat_last_n = undefined;
        }

        // field: seed, type: optional<Float64>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.seed = buffer_read(_buffer, buffer_f64);
        }
        else
        {
            self.seed = undefined;
        }

        // field: stop, type: optional<String[]>
        if (buffer_read(_buffer, buffer_bool))
        {
            var __length__ = buffer_read(_buffer, buffer_u32);
            self.stop = array_create(__length__);
            for (var _i = 0; _i < __length__; ++_i)
            {
                buffer_read(_buffer, buffer_u32);
                self.stop[_i] = buffer_read(_buffer, buffer_string);
            }
        }
        else
        {
            self.stop = undefined;
        }

        // field: grammar, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.grammar = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.grammar = undefined;
        }

        // field: json_schema, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.json_schema = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.json_schema = undefined;
        }

        // field: json, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.json = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.json = undefined;
        }

        // field: stream, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.stream = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.stream = undefined;
        }

        // field: keep_thinking, type: optional<Bool>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.keep_thinking = bool(buffer_read(_buffer, buffer_bool));
        }
        else
        {
            self.keep_thinking = undefined;
        }

        // field: context_size, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.context_size = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.context_size = undefined;
        }

    }

    return _inst;
}

/**
 * @func __LlamaModelInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaModelInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaModelInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: model, type: Int32
        if (!is_numeric(self.model)) show_error($"{_where} :: self.model expected number", true);
        buffer_write(_buffer, buffer_s32, self.model);

        // field: ready, type: Bool
        if (!is_bool(self.ready)) show_error($"{_where} :: self.ready expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ready);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        __llama_put_text(_buffer, self.error_message);

        // field: name, type: String
        if (!is_string(self.name)) show_error($"{_where} :: self.name expected string", true);
        __llama_put_text(_buffer, self.name);

        // field: architecture, type: String
        if (!is_string(self.architecture)) show_error($"{_where} :: self.architecture expected string", true);
        __llama_put_text(_buffer, self.architecture);

        // field: description, type: String
        if (!is_string(self.description)) show_error($"{_where} :: self.description expected string", true);
        __llama_put_text(_buffer, self.description);

        // field: chat_template, type: String
        if (!is_string(self.chat_template)) show_error($"{_where} :: self.chat_template expected string", true);
        __llama_put_text(_buffer, self.chat_template);

        // field: has_chat_template, type: Bool
        if (!is_bool(self.has_chat_template)) show_error($"{_where} :: self.has_chat_template expected bool", true);
        buffer_write(_buffer, buffer_bool, self.has_chat_template);

        // field: parameters, type: Float64
        if (!is_numeric(self.parameters)) show_error($"{_where} :: self.parameters expected number", true);
        buffer_write(_buffer, buffer_f64, self.parameters);

        // field: memory_bytes, type: Float64
        if (!is_numeric(self.memory_bytes)) show_error($"{_where} :: self.memory_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory_bytes);

        // field: context_train, type: Int32
        if (!is_numeric(self.context_train)) show_error($"{_where} :: self.context_train expected number", true);
        buffer_write(_buffer, buffer_s32, self.context_train);

        // field: embedding_size, type: Int32
        if (!is_numeric(self.embedding_size)) show_error($"{_where} :: self.embedding_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.embedding_size);

        // field: layers, type: Int32
        if (!is_numeric(self.layers)) show_error($"{_where} :: self.layers expected number", true);
        buffer_write(_buffer, buffer_s32, self.layers);

        // field: vocabulary, type: Int32
        if (!is_numeric(self.vocabulary)) show_error($"{_where} :: self.vocabulary expected number", true);
        buffer_write(_buffer, buffer_s32, self.vocabulary);

        // field: embedding_model, type: Bool
        if (!is_bool(self.embedding_model)) show_error($"{_where} :: self.embedding_model expected bool", true);
        buffer_write(_buffer, buffer_bool, self.embedding_model);

        // field: device, type: Int32
        if (!is_numeric(self.device)) show_error($"{_where} :: self.device expected number", true);
        buffer_write(_buffer, buffer_s32, self.device);

        // field: device_name, type: String
        if (!is_string(self.device_name)) show_error($"{_where} :: self.device_name expected string", true);
        __llama_put_text(_buffer, self.device_name);

        // field: gpu_layers, type: Int32
        if (!is_numeric(self.gpu_layers)) show_error($"{_where} :: self.gpu_layers expected number", true);
        buffer_write(_buffer, buffer_s32, self.gpu_layers);

        // field: fallback_reason, type: String
        if (!is_string(self.fallback_reason)) show_error($"{_where} :: self.fallback_reason expected string", true);
        __llama_put_text(_buffer, self.fallback_reason);

        // field: threads, type: Int32
        if (!is_numeric(self.threads)) show_error($"{_where} :: self.threads expected number", true);
        buffer_write(_buffer, buffer_s32, self.threads);

        // field: load_ms, type: Float64
        if (!is_numeric(self.load_ms)) show_error($"{_where} :: self.load_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.load_ms);

    }
}

/**
 * @func __LlamaModelInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaModelInfo}
 * @ignore
 */
function __LlamaModelInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaModelInfo();
    with (_inst)
    {
        // field: model, type: Int32
        self.model = buffer_read(_buffer, buffer_s32);

        // field: ready, type: Bool
        self.ready = bool(buffer_read(_buffer, buffer_bool));

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: name, type: String
        buffer_read(_buffer, buffer_u32);
        self.name = buffer_read(_buffer, buffer_string);

        // field: architecture, type: String
        buffer_read(_buffer, buffer_u32);
        self.architecture = buffer_read(_buffer, buffer_string);

        // field: description, type: String
        buffer_read(_buffer, buffer_u32);
        self.description = buffer_read(_buffer, buffer_string);

        // field: chat_template, type: String
        buffer_read(_buffer, buffer_u32);
        self.chat_template = buffer_read(_buffer, buffer_string);

        // field: has_chat_template, type: Bool
        self.has_chat_template = bool(buffer_read(_buffer, buffer_bool));

        // field: parameters, type: Float64
        self.parameters = buffer_read(_buffer, buffer_f64);

        // field: memory_bytes, type: Float64
        self.memory_bytes = buffer_read(_buffer, buffer_f64);

        // field: context_train, type: Int32
        self.context_train = buffer_read(_buffer, buffer_s32);

        // field: embedding_size, type: Int32
        self.embedding_size = buffer_read(_buffer, buffer_s32);

        // field: layers, type: Int32
        self.layers = buffer_read(_buffer, buffer_s32);

        // field: vocabulary, type: Int32
        self.vocabulary = buffer_read(_buffer, buffer_s32);

        // field: embedding_model, type: Bool
        self.embedding_model = bool(buffer_read(_buffer, buffer_bool));

        // field: device, type: Int32
        self.device = buffer_read(_buffer, buffer_s32);

        // field: device_name, type: String
        buffer_read(_buffer, buffer_u32);
        self.device_name = buffer_read(_buffer, buffer_string);

        // field: gpu_layers, type: Int32
        self.gpu_layers = buffer_read(_buffer, buffer_s32);

        // field: fallback_reason, type: String
        buffer_read(_buffer, buffer_u32);
        self.fallback_reason = buffer_read(_buffer, buffer_string);

        // field: threads, type: Int32
        self.threads = buffer_read(_buffer, buffer_s32);

        // field: load_ms, type: Float64
        self.load_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __LlamaResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        __llama_put_text(_buffer, self.error_message);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __llama_put_text(_buffer, self.text);

        // field: thinking, type: String
        if (!is_string(self.thinking)) show_error($"{_where} :: self.thinking expected string", true);
        __llama_put_text(_buffer, self.thinking);

        // field: finish, type: Int32
        if (!is_numeric(self.finish)) show_error($"{_where} :: self.finish expected number", true);
        buffer_write(_buffer, buffer_s32, self.finish);

        // field: prompt_tokens, type: Int32
        if (!is_numeric(self.prompt_tokens)) show_error($"{_where} :: self.prompt_tokens expected number", true);
        buffer_write(_buffer, buffer_s32, self.prompt_tokens);

        // field: cached_tokens, type: Int32
        if (!is_numeric(self.cached_tokens)) show_error($"{_where} :: self.cached_tokens expected number", true);
        buffer_write(_buffer, buffer_s32, self.cached_tokens);

        // field: tokens, type: Int32
        if (!is_numeric(self.tokens)) show_error($"{_where} :: self.tokens expected number", true);
        buffer_write(_buffer, buffer_s32, self.tokens);

        // field: prompt_ms, type: Float64
        if (!is_numeric(self.prompt_ms)) show_error($"{_where} :: self.prompt_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.prompt_ms);

        // field: generate_ms, type: Float64
        if (!is_numeric(self.generate_ms)) show_error($"{_where} :: self.generate_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.generate_ms);

        // field: tokens_per_second, type: Float64
        if (!is_numeric(self.tokens_per_second)) show_error($"{_where} :: self.tokens_per_second expected number", true);
        buffer_write(_buffer, buffer_f64, self.tokens_per_second);

        // field: prompt_tokens_per_second, type: Float64
        if (!is_numeric(self.prompt_tokens_per_second)) show_error($"{_where} :: self.prompt_tokens_per_second expected number", true);
        buffer_write(_buffer, buffer_f64, self.prompt_tokens_per_second);

        // field: context_used, type: Int32
        if (!is_numeric(self.context_used)) show_error($"{_where} :: self.context_used expected number", true);
        buffer_write(_buffer, buffer_s32, self.context_used);

        // field: context_size, type: Int32
        if (!is_numeric(self.context_size)) show_error($"{_where} :: self.context_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.context_size);

        // field: dropped_messages, type: Int32
        if (!is_numeric(self.dropped_messages)) show_error($"{_where} :: self.dropped_messages expected number", true);
        buffer_write(_buffer, buffer_s32, self.dropped_messages);

        // field: json, type: Bool
        if (!is_bool(self.json)) show_error($"{_where} :: self.json expected bool", true);
        buffer_write(_buffer, buffer_bool, self.json);

        // field: json_valid, type: Bool
        if (!is_bool(self.json_valid)) show_error($"{_where} :: self.json_valid expected bool", true);
        buffer_write(_buffer, buffer_bool, self.json_valid);

    }
}

/**
 * @func __LlamaResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaResult}
 * @ignore
 */
function __LlamaResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaResult();
    with (_inst)
    {
        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: thinking, type: String
        buffer_read(_buffer, buffer_u32);
        self.thinking = buffer_read(_buffer, buffer_string);

        // field: finish, type: Int32
        self.finish = buffer_read(_buffer, buffer_s32);

        // field: prompt_tokens, type: Int32
        self.prompt_tokens = buffer_read(_buffer, buffer_s32);

        // field: cached_tokens, type: Int32
        self.cached_tokens = buffer_read(_buffer, buffer_s32);

        // field: tokens, type: Int32
        self.tokens = buffer_read(_buffer, buffer_s32);

        // field: prompt_ms, type: Float64
        self.prompt_ms = buffer_read(_buffer, buffer_f64);

        // field: generate_ms, type: Float64
        self.generate_ms = buffer_read(_buffer, buffer_f64);

        // field: tokens_per_second, type: Float64
        self.tokens_per_second = buffer_read(_buffer, buffer_f64);

        // field: prompt_tokens_per_second, type: Float64
        self.prompt_tokens_per_second = buffer_read(_buffer, buffer_f64);

        // field: context_used, type: Int32
        self.context_used = buffer_read(_buffer, buffer_s32);

        // field: context_size, type: Int32
        self.context_size = buffer_read(_buffer, buffer_s32);

        // field: dropped_messages, type: Int32
        self.dropped_messages = buffer_read(_buffer, buffer_s32);

        // field: json, type: Bool
        self.json = bool(buffer_read(_buffer, buffer_bool));

        // field: json_valid, type: Bool
        self.json_valid = bool(buffer_read(_buffer, buffer_bool));

    }

    return _inst;
}

/**
 * @func __LlamaToken_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaToken} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaToken_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: index, type: Int32
        if (!is_numeric(self.index)) show_error($"{_where} :: self.index expected number", true);
        buffer_write(_buffer, buffer_s32, self.index);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __llama_put_text(_buffer, self.text);

    }
}

/**
 * @func __LlamaToken_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaToken}
 * @ignore
 */
function __LlamaToken_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaToken();
    with (_inst)
    {
        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: index, type: Int32
        self.index = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LlamaMessage_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaMessage} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaMessage_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: role, type: Int32
        if (!is_numeric(self.role)) show_error($"{_where} :: self.role expected number", true);
        buffer_write(_buffer, buffer_s32, self.role);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        __llama_put_text(_buffer, self.text);

    }
}

/**
 * @func __LlamaMessage_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaMessage}
 * @ignore
 */
function __LlamaMessage_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaMessage();
    with (_inst)
    {
        // field: role, type: Int32
        self.role = buffer_read(_buffer, buffer_s32);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

/**
 * @func __LlamaVector_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaVector} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaVector_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: values, type: Float64[]
        if (!is_array(self.values)) show_error($"{_where} :: self.values expected array", true);
        var __length__ = array_length(self.values);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (!is_numeric(self.values[_i])) show_error($"{_where} :: self.values[_i] expected number", true);
            buffer_write(_buffer, buffer_f64, self.values[_i]);
        }

    }
}

/**
 * @func __LlamaVector_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaVector}
 * @ignore
 */
function __LlamaVector_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaVector();
    with (_inst)
    {
        // field: values, type: Float64[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.values = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.values[_i] = buffer_read(_buffer, buffer_f64);
        }

    }

    return _inst;
}

/**
 * @func __LlamaStats_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaStats} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaStats_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: models, type: Int32
        if (!is_numeric(self.models)) show_error($"{_where} :: self.models expected number", true);
        buffer_write(_buffer, buffer_s32, self.models);

        // field: chats, type: Int32
        if (!is_numeric(self.chats)) show_error($"{_where} :: self.chats expected number", true);
        buffer_write(_buffer, buffer_s32, self.chats);

        // field: jobs, type: Int32
        if (!is_numeric(self.jobs)) show_error($"{_where} :: self.jobs expected number", true);
        buffer_write(_buffer, buffer_s32, self.jobs);

        // field: memory_mb, type: Float64
        if (!is_numeric(self.memory_mb)) show_error($"{_where} :: self.memory_mb expected number", true);
        buffer_write(_buffer, buffer_f64, self.memory_mb);

    }
}

/**
 * @func __LlamaStats_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaStats}
 * @ignore
 */
function __LlamaStats_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaStats();
    with (_inst)
    {
        // field: models, type: Int32
        self.models = buffer_read(_buffer, buffer_s32);

        // field: chats, type: Int32
        self.chats = buffer_read(_buffer, buffer_s32);

        // field: jobs, type: Int32
        self.jobs = buffer_read(_buffer, buffer_s32);

        // field: memory_mb, type: Float64
        self.memory_mb = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

/**
 * @func __LlamaChatInfo_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaChatInfo} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaChatInfo_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: chat, type: Int32
        if (!is_numeric(self.chat)) show_error($"{_where} :: self.chat expected number", true);
        buffer_write(_buffer, buffer_s32, self.chat);

        // field: model, type: Int32
        if (!is_numeric(self.model)) show_error($"{_where} :: self.model expected number", true);
        buffer_write(_buffer, buffer_s32, self.model);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        __llama_put_text(_buffer, self.error_message);

        // field: chat_template, type: String
        if (!is_string(self.chat_template)) show_error($"{_where} :: self.chat_template expected string", true);
        __llama_put_text(_buffer, self.chat_template);

        // field: context_used, type: Int32
        if (!is_numeric(self.context_used)) show_error($"{_where} :: self.context_used expected number", true);
        buffer_write(_buffer, buffer_s32, self.context_used);

        // field: context_size, type: Int32
        if (!is_numeric(self.context_size)) show_error($"{_where} :: self.context_size expected number", true);
        buffer_write(_buffer, buffer_s32, self.context_size);

        // field: context_bytes, type: Float64
        if (!is_numeric(self.context_bytes)) show_error($"{_where} :: self.context_bytes expected number", true);
        buffer_write(_buffer, buffer_f64, self.context_bytes);

        // field: jobs, type: Int32
        if (!is_numeric(self.jobs)) show_error($"{_where} :: self.jobs expected number", true);
        buffer_write(_buffer, buffer_s32, self.jobs);

        // field: history, type: struct LlamaMessage[]
        if (!is_array(self.history)) show_error($"{_where} :: self.history expected array", true);
        var __length__ = array_length(self.history);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.history[_i].__uid != 1767001365) show_error($"{_where} :: self.history[_i] expected LlamaMessage", true);
            __LlamaMessage_encode(self.history[_i], _buffer, buffer_tell(_buffer), _where);
        }

    }
}

/**
 * @func __LlamaChatInfo_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaChatInfo}
 * @ignore
 */
function __LlamaChatInfo_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaChatInfo();
    with (_inst)
    {
        // field: chat, type: Int32
        self.chat = buffer_read(_buffer, buffer_s32);

        // field: model, type: Int32
        self.model = buffer_read(_buffer, buffer_s32);

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: chat_template, type: String
        buffer_read(_buffer, buffer_u32);
        self.chat_template = buffer_read(_buffer, buffer_string);

        // field: context_used, type: Int32
        self.context_used = buffer_read(_buffer, buffer_s32);

        // field: context_size, type: Int32
        self.context_size = buffer_read(_buffer, buffer_s32);

        // field: context_bytes, type: Float64
        self.context_bytes = buffer_read(_buffer, buffer_f64);

        // field: jobs, type: Int32
        self.jobs = buffer_read(_buffer, buffer_s32);

        // field: history, type: struct LlamaMessage[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.history = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.history[_i] = __LlamaMessage_decode(_buffer, buffer_tell(_buffer));
        }

    }

    return _inst;
}

/**
 * @func __LlamaEmbedResult_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.LlamaEmbedResult} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __LlamaEmbedResult_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: job, type: Int32
        if (!is_numeric(self.job)) show_error($"{_where} :: self.job expected number", true);
        buffer_write(_buffer, buffer_s32, self.job);

        // field: status, type: Int32
        if (!is_numeric(self.status)) show_error($"{_where} :: self.status expected number", true);
        buffer_write(_buffer, buffer_s32, self.status);

        // field: error_message, type: String
        if (!is_string(self.error_message)) show_error($"{_where} :: self.error_message expected string", true);
        __llama_put_text(_buffer, self.error_message);

        // field: vectors, type: struct LlamaVector[]
        if (!is_array(self.vectors)) show_error($"{_where} :: self.vectors expected array", true);
        var __length__ = array_length(self.vectors);
        buffer_write(_buffer, buffer_u32, __length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            if (self.vectors[_i].__uid != 2618264861) show_error($"{_where} :: self.vectors[_i] expected LlamaVector", true);
            __LlamaVector_encode(self.vectors[_i], _buffer, buffer_tell(_buffer), _where);
        }

        // field: dimensions, type: Int32
        if (!is_numeric(self.dimensions)) show_error($"{_where} :: self.dimensions expected number", true);
        buffer_write(_buffer, buffer_s32, self.dimensions);

        // field: tokens, type: Int32
        if (!is_numeric(self.tokens)) show_error($"{_where} :: self.tokens expected number", true);
        buffer_write(_buffer, buffer_s32, self.tokens);

        // field: process_ms, type: Float64
        if (!is_numeric(self.process_ms)) show_error($"{_where} :: self.process_ms expected number", true);
        buffer_write(_buffer, buffer_f64, self.process_ms);

    }
}

/**
 * @func __LlamaEmbedResult_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.LlamaEmbedResult}
 * @ignore
 */
function __LlamaEmbedResult_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new LlamaEmbedResult();
    with (_inst)
    {
        // field: job, type: Int32
        self.job = buffer_read(_buffer, buffer_s32);

        // field: status, type: Int32
        self.status = buffer_read(_buffer, buffer_s32);

        // field: error_message, type: String
        buffer_read(_buffer, buffer_u32);
        self.error_message = buffer_read(_buffer, buffer_string);

        // field: vectors, type: struct LlamaVector[]
        var __length__ = buffer_read(_buffer, buffer_u32);
        self.vectors = array_create(__length__);
        for (var _i = 0; _i < __length__; ++_i)
        {
            self.vectors[_i] = __LlamaVector_decode(_buffer, buffer_tell(_buffer));
        }

        // field: dimensions, type: Int32
        self.dimensions = buffer_read(_buffer, buffer_s32);

        // field: tokens, type: Int32
        self.tokens = buffer_read(_buffer, buffer_s32);

        // field: process_ms, type: Float64
        self.process_ms = buffer_read(_buffer, buffer_f64);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function llama_get_version (no wrapper is required)


// Skipping function llama_get_library_version (no wrapper is required)


// Skipping function llama_get_support (no wrapper is required)


// Skipping function llama_get_support_reason (no wrapper is required)


// Skipping function llama_get_system_info (no wrapper is required)


// Skipping function llama_last_error (no wrapper is required)


/**
 * @returns {Struct.LlamaStats}
 */
function llama_get_stats()
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __llama_get_stats(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __LlamaStats_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function llama_shutdown (no wrapper is required)


/**
 * @param {String} _path
 * @param {Struct.LlamaModelOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function llama_model_load(_path, _options, _callback)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLlama_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _path, type: String
    if (!is_string(_path)) show_error($"{_GMFUNCTION_} :: _path expected string", true);
    __llama_put_text(__args_buffer__, _path);

    // param: _options, type: optional<struct LlamaModelOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 4235259671) show_error($"{_GMFUNCTION_} :: _options expected LlamaModelOptions", true);
        __LlamaModelOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __llama_model_load(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Id.Buffer} _model_data
 * @param {Real} _offset
 * @param {Real} _size
 * @param {Struct.LlamaModelOptions} _options
 * @param {Function} _callback
 * @returns {Real}
 */
function llama_model_load_buffer(_model_data, _offset, _size, _options, _callback)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLlama_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model_data, type: Buffer
    if (!buffer_exists(_model_data)) show_error($"{_GMFUNCTION_} :: _model_data expected Id.Buffer", true);

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    // param: _size, type: Int32
    if (!is_numeric(_size)) show_error($"{_GMFUNCTION_} :: _size expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _size);

    // param: _options, type: optional<struct LlamaModelOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 4235259671) show_error($"{_GMFUNCTION_} :: _options expected LlamaModelOptions", true);
        __LlamaModelOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    __GMLlama_queue_buffer(buffer_get_address(_model_data), buffer_get_size(_model_data));
    var __return_value__ = __llama_model_load_buffer(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function llama_model_unload (no wrapper is required)


/**
 * @param {Real} _model
 * @returns {Struct.LlamaModelInfo}
 */
function llama_model_get_info(_model)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __llama_model_get_info(_model, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __LlamaModelInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

// Skipping function llama_model_is_ready (no wrapper is required)


/**
 * @param {Real} _model
 * @param {Struct.LlamaChatOptions} _options
 * @returns {Real}
 */
function llama_chat_create(_model, _options)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _options, type: optional<struct LlamaChatOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 2870733174) show_error($"{_GMFUNCTION_} :: _options expected LlamaChatOptions", true);
        __LlamaChatOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __return_value__ = __llama_chat_create(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function llama_chat_destroy (no wrapper is required)


/**
 * @param {Real} _chat
 * @param {String} _text
 * @param {Struct.LlamaSettings} _settings
 * @param {Function} _callback
 * @returns {Real}
 */
function llama_chat_say(_chat, _text, _settings, _callback)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLlama_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _chat, type: Int32
    if (!is_numeric(_chat)) show_error($"{_GMFUNCTION_} :: _chat expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _chat);

    // param: _text, type: String
    if (!is_string(_text)) show_error($"{_GMFUNCTION_} :: _text expected string", true);
    __llama_put_text(__args_buffer__, _text);

    // param: _settings, type: optional<struct LlamaSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 1323312131) show_error($"{_GMFUNCTION_} :: _settings expected LlamaSettings", true);
        __LlamaSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __llama_chat_say(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function llama_chat_add (no wrapper is required)


// Skipping function llama_chat_reset (no wrapper is required)


// Skipping function llama_chat_set_system (no wrapper is required)


/**
 * @param {Real} _chat
 * @returns {Struct.LlamaChatInfo}
 */
function llama_chat_get_info(_chat)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __llama_chat_get_info(_chat, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));
    if (os_browser != browser_not_a_browser) buffer_set_used_size(__ret_buffer__, buffer_get_size(__ret_buffer__));   // patch_callbacks_web.py

    var __result__ = undefined;
    __result__ = __LlamaChatInfo_decode(__ret_buffer__, buffer_tell(__ret_buffer__));
    return __result__;
}

/**
 * @param {Real} _model
 * @param {String} _prompt
 * @param {Struct.LlamaSettings} _settings
 * @param {Function} _callback
 * @returns {Real}
 */
function llama_complete(_model, _prompt, _settings, _callback)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLlama_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _prompt, type: String
    if (!is_string(_prompt)) show_error($"{_GMFUNCTION_} :: _prompt expected string", true);
    __llama_put_text(__args_buffer__, _prompt);

    // param: _settings, type: optional<struct LlamaSettings>
    if (is_undefined(_settings))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_settings.__uid != 1323312131) show_error($"{_GMFUNCTION_} :: _settings expected LlamaSettings", true);
        __LlamaSettings_encode(_settings, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __llama_complete(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _model
 * @param {Array[String]} _texts
 * @param {Function} _callback
 * @returns {Real}
 */
function llama_embed(_model, _texts, _callback)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLlama_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _model, type: Int32
    if (!is_numeric(_model)) show_error($"{_GMFUNCTION_} :: _model expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _model);

    // param: _texts, type: String[]
    if (!is_array(_texts)) show_error($"{_GMFUNCTION_} :: _texts expected array", true);
    var __length__ = array_length(_texts);
    buffer_write(__args_buffer__, buffer_u32, __length__);
    for (var _i = 0; _i < __length__; ++_i)
    {
        if (!is_string(_texts[_i])) show_error($"{_GMFUNCTION_} :: _texts[_i] expected string", true);
        __llama_put_text(__args_buffer__, _texts[_i]);
    }

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __llama_embed(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _job
 * @param {Function} _callback
 * @returns {Real}
 */
function llama_job_on_token(_job, _callback)
{
    var __available__ = __GMLlama_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMLlama_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _job, type: Int32
    if (!is_numeric(_job)) show_error($"{_GMFUNCTION_} :: _job expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _job);

    // param: _callback, type: Function
    if (!is_callable(_callback)) show_error($"{_GMFUNCTION_} :: _callback expected callable type", true);
    var _callback_handle = __ext_core_function_register(_callback, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _callback_handle);

    var __return_value__ = __llama_job_on_token(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function llama_job_cancel (no wrapper is required)


// Skipping function llama_job_is_active (no wrapper is required)


/// @ignore
function __GMLlama_get_decoders()
{
    static __decoders__ = [
        __LlamaModelOptions_decode,
        __LlamaChatOptions_decode,
        __LlamaSettings_decode,
        __LlamaModelInfo_decode,
        __LlamaResult_decode,
        __LlamaToken_decode,
        __LlamaMessage_decode,
        __LlamaVector_decode,
        __LlamaStats_decode,
        __LlamaChatInfo_decode,
        __LlamaEmbedResult_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMLlama_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(function(_buffer, _size) {
        // tools/patch_callbacks_web.py
        var _n = __GMLlama_invocation_handler(_buffer, _size);
        if (_n > 0 && os_browser != browser_not_a_browser)
        {
            var _b = __ext_core_get_async_buffer(); // writes "undefined" over the first byte
            buffer_set_used_size(_b, _n);
            buffer_poke(_b, 0, buffer_u8, EXT_CORE_GM_TYPE_ARRAY);
        }
        return _n;
    }, __GMLlama_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMLlama_is_available()
{
    static __available__ = extension_exists("GMLlama");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export LlamaStatus, LlamaFinish, LlamaRole, LlamaDevice, LlamaModelOptions, LlamaChatOptions, LlamaSettings, LlamaModelInfo, LlamaResult, LlamaToken, LlamaMessage, LlamaVector, LlamaStats, LlamaChatInfo, LlamaEmbedResult, llama_get_stats, llama_model_load, llama_model_load_buffer, llama_model_get_info, llama_chat_create, llama_chat_say, llama_chat_get_info, llama_complete, llama_embed, llama_job_on_token
