// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMLlamaInternal : NSObject
- (char*)__EXT_NATIVE__llama_get_version;
- (char*)__EXT_NATIVE__llama_get_library_version;
- (double)__EXT_NATIVE__llama_get_support;
- (char*)__EXT_NATIVE__llama_get_support_reason;
- (char*)__EXT_NATIVE__llama_get_system_info;
- (char*)__EXT_NATIVE__llama_last_error;
- (double)__EXT_NATIVE__llama_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__llama_shutdown;
- (double)__EXT_NATIVE__llama_model_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_model_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_model_unload:(double)model;
- (double)__EXT_NATIVE__llama_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__llama_model_is_ready:(double)model;
- (double)__EXT_NATIVE__llama_chat_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_chat_destroy:(double)chat;
- (double)__EXT_NATIVE__llama_chat_say:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_chat_add:(double)chat arg1:(double)role arg2:(char*)text;
- (double)__EXT_NATIVE__llama_chat_reset:(double)chat;
- (double)__EXT_NATIVE__llama_chat_set_system:(double)chat arg1:(char*)text;
- (double)__EXT_NATIVE__llama_chat_get_info:(double)chat arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__llama_complete:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_embed:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_job_on_token:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__llama_job_cancel:(double)job;
- (double)__EXT_NATIVE__llama_job_is_active:(double)job;
- (double)__EXT_NATIVE__GMLlama_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMLlama_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

