// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMLlamaInternal_ios.h"
#import "native/GMLlamaInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMLlamaInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMLlamaInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__llama_get_version
{
    return __EXT_NATIVE__llama_get_version();
}
- (char*)__EXT_NATIVE__llama_get_library_version
{
    return __EXT_NATIVE__llama_get_library_version();
}
- (double)__EXT_NATIVE__llama_get_support
{
    return __EXT_NATIVE__llama_get_support();
}
- (char*)__EXT_NATIVE__llama_get_support_reason
{
    return __EXT_NATIVE__llama_get_support_reason();
}
- (char*)__EXT_NATIVE__llama_get_system_info
{
    return __EXT_NATIVE__llama_get_system_info();
}
- (char*)__EXT_NATIVE__llama_last_error
{
    return __EXT_NATIVE__llama_last_error();
}
- (double)__EXT_NATIVE__llama_get_stats:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__llama_get_stats(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__llama_shutdown
{
    return __EXT_NATIVE__llama_shutdown();
}
- (double)__EXT_NATIVE__llama_model_load:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_model_load(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_model_load_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_model_load_buffer(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_model_unload:(double)model
{
    return __EXT_NATIVE__llama_model_unload(model);
}
- (double)__EXT_NATIVE__llama_model_get_info:(double)model arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__llama_model_get_info(model, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__llama_model_is_ready:(double)model
{
    return __EXT_NATIVE__llama_model_is_ready(model);
}
- (double)__EXT_NATIVE__llama_chat_create:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_chat_create(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_chat_destroy:(double)chat
{
    return __EXT_NATIVE__llama_chat_destroy(chat);
}
- (double)__EXT_NATIVE__llama_chat_say:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_chat_say(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_chat_add:(double)chat arg1:(double)role arg2:(char*)text
{
    return __EXT_NATIVE__llama_chat_add(chat, role, text);
}
- (double)__EXT_NATIVE__llama_chat_reset:(double)chat
{
    return __EXT_NATIVE__llama_chat_reset(chat);
}
- (double)__EXT_NATIVE__llama_chat_set_system:(double)chat arg1:(char*)text
{
    return __EXT_NATIVE__llama_chat_set_system(chat, text);
}
- (double)__EXT_NATIVE__llama_chat_get_info:(double)chat arg1:(char*)__ret_buffer arg2:(double)__ret_buffer_length
{
    return __EXT_NATIVE__llama_chat_get_info(chat, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__llama_complete:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_complete(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_embed:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_embed(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_job_on_token:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__llama_job_on_token(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__llama_job_cancel:(double)job
{
    return __EXT_NATIVE__llama_job_cancel(job);
}
- (double)__EXT_NATIVE__llama_job_is_active:(double)job
{
    return __EXT_NATIVE__llama_job_is_active(job);
}
- (double)__EXT_NATIVE__GMLlama_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMLlama_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMLlama_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMLlama_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

