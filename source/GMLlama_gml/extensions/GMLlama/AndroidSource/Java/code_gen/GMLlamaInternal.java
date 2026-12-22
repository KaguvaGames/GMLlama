package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMLlamaBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMLlamaInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMLlama_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMLlama_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMLlama_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMLlama_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__llama_get_version()
    {
        return __EXT_JNI__llama_get_version();
    }
    public String __EXT_NATIVE__llama_get_library_version()
    {
        return __EXT_JNI__llama_get_library_version();
    }
    public double __EXT_NATIVE__llama_get_support()
    {
        return __EXT_JNI__llama_get_support();
    }
    public String __EXT_NATIVE__llama_get_support_reason()
    {
        return __EXT_JNI__llama_get_support_reason();
    }
    public String __EXT_NATIVE__llama_get_system_info()
    {
        return __EXT_JNI__llama_get_system_info();
    }
    public String __EXT_NATIVE__llama_last_error()
    {
        return __EXT_JNI__llama_last_error();
    }
    public double __EXT_NATIVE__llama_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__llama_get_stats(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__llama_shutdown()
    {
        return __EXT_JNI__llama_shutdown();
    }
    public double __EXT_NATIVE__llama_model_load(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_model_load(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_model_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_model_load_buffer(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_model_unload(double model)
    {
        return __EXT_JNI__llama_model_unload(model);
    }
    public double __EXT_NATIVE__llama_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__llama_model_get_info(model, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__llama_model_is_ready(double model)
    {
        return __EXT_JNI__llama_model_is_ready(model);
    }
    public double __EXT_NATIVE__llama_chat_create(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_chat_create(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_chat_destroy(double chat)
    {
        return __EXT_JNI__llama_chat_destroy(chat);
    }
    public double __EXT_NATIVE__llama_chat_say(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_chat_say(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_chat_add(double chat, double role, String text)
    {
        return __EXT_JNI__llama_chat_add(chat, role, text);
    }
    public double __EXT_NATIVE__llama_chat_reset(double chat)
    {
        return __EXT_JNI__llama_chat_reset(chat);
    }
    public double __EXT_NATIVE__llama_chat_set_system(double chat, String text)
    {
        return __EXT_JNI__llama_chat_set_system(chat, text);
    }
    public double __EXT_NATIVE__llama_chat_get_info(double chat, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__llama_chat_get_info(chat, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__llama_complete(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_complete(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_embed(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_embed(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_job_on_token(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__llama_job_on_token(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__llama_job_cancel(double job)
    {
        return __EXT_JNI__llama_job_cancel(job);
    }
    public double __EXT_NATIVE__llama_job_is_active(double job)
    {
        return __EXT_JNI__llama_job_is_active(job);
    }
}