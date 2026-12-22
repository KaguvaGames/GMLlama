/**
 * @function_partial llama_get_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial llama_get_library_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial llama_get_support
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_get_support_reason
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial llama_get_system_info
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial llama_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial llama_get_stats
 * @returns {Struct.LlamaStats}
 * @function_end
 */

/**
 * @function_partial llama_shutdown
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_model_load
 * @param {String} path
 * @param {Struct.LlamaModelOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_model_load_buffer
 * @param {Buffer} model_data
 * @param {Real} offset
 * @param {Real} size
 * @param {Struct.LlamaModelOptions} [options]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_model_unload
 * @param {Real} model
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_model_get_info
 * @param {Real} model
 * @returns {Struct.LlamaModelInfo}
 * @function_end
 */

/**
 * @function_partial llama_model_is_ready
 * @param {Real} model
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial llama_chat_create
 * @param {Real} model
 * @param {Struct.LlamaChatOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_chat_destroy
 * @param {Real} chat
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_chat_say
 * @param {Real} chat
 * @param {String} text
 * @param {Struct.LlamaSettings} [settings]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_chat_add
 * @param {Real} chat
 * @param {Real} role
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_chat_reset
 * @param {Real} chat
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_chat_set_system
 * @param {Real} chat
 * @param {String} text
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_chat_get_info
 * @param {Real} chat
 * @returns {Struct.LlamaChatInfo}
 * @function_end
 */

/**
 * @function_partial llama_complete
 * @param {Real} model
 * @param {String} prompt
 * @param {Struct.LlamaSettings} [settings]
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_embed
 * @param {Real} model
 * @param {Array[String]} texts
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_job_on_token
 * @param {Real} job
 * @param {Function} callback
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_job_cancel
 * @param {Real} job
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial llama_job_is_active
 * @param {Real} job
 * @returns {Bool}
 * @function_end
 */

/**
 * @struct_partial LlamaModelOptions
 * @member {Real} [gpu_layers]
 * @member {Real} [threads]
 * @member {Bool} [use_mmap]
 * @struct_end
 */

/**
 * @struct_partial LlamaChatOptions
 * @member {String} [system]
 * @member {Real} [context_size]
 * @member {Real} [batch_size]
 * @member {String} [chat_template]
 * @struct_end
 */

/**
 * @struct_partial LlamaSettings
 * @member {Real} [max_tokens]
 * @member {Real} [temperature]
 * @member {Real} [top_p]
 * @member {Real} [top_k]
 * @member {Real} [min_p]
 * @member {Real} [repeat_penalty]
 * @member {Real} [repeat_last_n]
 * @member {Real} [seed]
 * @member {Array[String]} [stop]
 * @member {String} [grammar]
 * @member {String} [json_schema]
 * @member {Bool} [json]
 * @member {Bool} [stream]
 * @member {Bool} [keep_thinking]
 * @member {Real} [context_size]
 * @struct_end
 */

/**
 * @struct_partial LlamaModelInfo
 * @member {Real} model
 * @member {Bool} ready
 * @member {Real} status
 * @member {String} error_message
 * @member {String} name
 * @member {String} architecture
 * @member {String} description
 * @member {String} chat_template
 * @member {Bool} has_chat_template
 * @member {Real} parameters
 * @member {Real} memory_bytes
 * @member {Real} context_train
 * @member {Real} embedding_size
 * @member {Real} layers
 * @member {Real} vocabulary
 * @member {Bool} embedding_model
 * @member {Real} device
 * @member {String} device_name
 * @member {Real} gpu_layers
 * @member {String} fallback_reason
 * @member {Real} threads
 * @member {Real} load_ms
 * @struct_end
 */

/**
 * @struct_partial LlamaResult
 * @member {Real} job
 * @member {Real} status
 * @member {String} error_message
 * @member {String} text
 * @member {String} thinking
 * @member {Real} finish
 * @member {Real} prompt_tokens
 * @member {Real} cached_tokens
 * @member {Real} tokens
 * @member {Real} prompt_ms
 * @member {Real} generate_ms
 * @member {Real} tokens_per_second
 * @member {Real} prompt_tokens_per_second
 * @member {Real} context_used
 * @member {Real} context_size
 * @member {Real} dropped_messages
 * @member {Bool} json
 * @member {Bool} json_valid
 * @struct_end
 */

/**
 * @struct_partial LlamaToken
 * @member {Real} job
 * @member {Real} index
 * @member {String} text
 * @struct_end
 */

/**
 * @struct_partial LlamaMessage
 * @member {Real} role
 * @member {String} text
 * @struct_end
 */

/**
 * @struct_partial LlamaVector
 * @member {Array[Real]} values
 * @struct_end
 */

/**
 * @struct_partial LlamaStats
 * @member {Real} models
 * @member {Real} chats
 * @member {Real} jobs
 * @member {Real} memory_mb
 * @struct_end
 */

/**
 * @struct_partial LlamaChatInfo
 * @member {Real} chat
 * @member {Real} model
 * @member {Real} status
 * @member {String} error_message
 * @member {String} chat_template
 * @member {Real} context_used
 * @member {Real} context_size
 * @member {Real} context_bytes
 * @member {Real} jobs
 * @member {Array[Struct.LlamaMessage]} history
 * @struct_end
 */

/**
 * @struct_partial LlamaEmbedResult
 * @member {Real} job
 * @member {Real} status
 * @member {String} error_message
 * @member {Array[Struct.LlamaVector]} vectors
 * @member {Real} dimensions
 * @member {Real} tokens
 * @member {Real} process_ms
 * @struct_end
 */

/**
 * @enum_partial LlamaStatus
 * @member Ok
 * @member InvalidHandle
 * @member InvalidArgument
 * @member FileNotFound
 * @member LoadFailed
 * @member OutOfMemory
 * @member NotSupported
 * @member Cancelled
 * @member Failed
 * @member BadGrammar
 * @member ContextFull
 * @member Busy
 * @enum_end
 */

/**
 * @enum_partial LlamaFinish
 * @member End
 * @member Length
 * @member StopText
 * @member Cancelled
 * @member ContextFull
 * @member Error
 * @enum_end
 */

/**
 * @enum_partial LlamaRole
 * @member System
 * @member User
 * @member Assistant
 * @enum_end
 */

/**
 * @enum_partial LlamaDevice
 * @member Processor
 * @member Graphics
 * @enum_end
 */

