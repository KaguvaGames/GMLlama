package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMLlamaBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMLlama");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMLlama_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMLlama_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__llama_get_version();
    public static native String __EXT_JNI__llama_get_library_version();
    public static native double __EXT_JNI__llama_get_support();
    public static native String __EXT_JNI__llama_get_support_reason();
    public static native String __EXT_JNI__llama_get_system_info();
    public static native String __EXT_JNI__llama_last_error();
    public static native double __EXT_JNI__llama_get_stats(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__llama_shutdown();
    public static native double __EXT_JNI__llama_model_load(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_model_load_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_model_unload(double model);
    public static native double __EXT_JNI__llama_model_get_info(double model, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__llama_model_is_ready(double model);
    public static native double __EXT_JNI__llama_chat_create(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_chat_destroy(double chat);
    public static native double __EXT_JNI__llama_chat_say(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_chat_add(double chat, double role, String text);
    public static native double __EXT_JNI__llama_chat_reset(double chat);
    public static native double __EXT_JNI__llama_chat_set_system(double chat, String text);
    public static native double __EXT_JNI__llama_chat_get_info(double chat, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__llama_complete(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_embed(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_job_on_token(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__llama_job_cancel(double job);
    public static native double __EXT_JNI__llama_job_is_active(double job);
}