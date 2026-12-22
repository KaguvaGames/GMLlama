// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMLlama_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMLlama_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__llama_get_version();
GMEXPORT char* __EXT_NATIVE__llama_get_library_version();
GMEXPORT double __EXT_NATIVE__llama_get_support();
GMEXPORT char* __EXT_NATIVE__llama_get_support_reason();
GMEXPORT char* __EXT_NATIVE__llama_get_system_info();
GMEXPORT char* __EXT_NATIVE__llama_last_error();
GMEXPORT double __EXT_NATIVE__llama_get_stats(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_shutdown();
GMEXPORT double __EXT_NATIVE__llama_model_load(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_model_load_buffer(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_model_unload(double model);
GMEXPORT double __EXT_NATIVE__llama_model_get_info(double model, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_model_is_ready(double model);
GMEXPORT double __EXT_NATIVE__llama_chat_create(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_chat_destroy(double chat);
GMEXPORT double __EXT_NATIVE__llama_chat_say(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_chat_add(double chat, double role, char* text);
GMEXPORT double __EXT_NATIVE__llama_chat_reset(double chat);
GMEXPORT double __EXT_NATIVE__llama_chat_set_system(double chat, char* text);
GMEXPORT double __EXT_NATIVE__llama_chat_get_info(double chat, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_complete(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_embed(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_job_on_token(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__llama_job_cancel(double job);
GMEXPORT double __EXT_NATIVE__llama_job_is_active(double job);

