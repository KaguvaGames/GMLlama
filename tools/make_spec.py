# Writes spec.gmidl from a short description, so that the long property lines stay right
import re
out=[]
def o(s=""): out.append(s)
def cls(name, about, fields):
    o(); o("// "+about.replace("\n","\n// ")); o("[global]"); o("class `[[%s]]` prototype Object"%name); o("{")
    for f in fields:
        t,n,*c=f
        if c: o("    // "+c[0].replace("\n","\n    // "))
        if t.endswith("]") or t[0].isupper() or t.endswith("?"):
            o("    [field, type_hint = `%s`]"%t); o("    property %s : gmval { get; set; }"%n)
        else: o("    [field] property %s : %s { get; set; }"%(n,t))
    o("}")
def fn(sig, about, hint=None):
    o(); o("// "+about.replace("\n","\n// ")); o("[global, bind = typed_gml%s]"%(", type_hint = `%s`"%hint if hint else "")); o("function "+sig+";")
def enum(name, about, items):
    o(); o("// "+about); o("[global, bind = typed_gml]"); o("enum %s : int32"%name); o("{")
    for i,(n,v,*c) in enumerate(items): o("    %s = %d%s%s"%(n,v,"," if i<len(items)-1 else "", "    // "+c[0] if c else ""))
    o("}")
def head(s): o(); o("// "+"-"*115); o("// "+s); o("// "+"-"*115)
o("[gml_api]"); o("module GMLlama;"); o()
o("""// GMLlama: runs a language model on the player's device, offline, with llama.cpp: NPC dialogue, hints, generated text.
//
// 1. Load a GGUF model with llama_model_load. It loads on a thread of its own.
// 2. llama_chat_create makes a conversation with a personality (the system text). llama_chat_say adds what the player says and writes
//    the answer with the model's own chat template; llama_job_on_token shows it word by word.
// 3. llama_complete continues a text without a chat. llama_embed turns texts into vectors to compare them.
// 4. A grammar, a JSON schema or json = true in LlamaSettings makes the answer follow a shape, for answers that code reads.
//
// Everything that takes time runs outside the game's thread and answers through a callback, exactly once. Models, chats and jobs are
// numbers > 0. Functions that create one return the number or a negative LlamaStatus; the others return a LlamaStatus (Ok = 0).
// llama_last_error() says in words what went wrong. The script GMLlama_Tools has helpers (similarity, JSON answers).""")
head("Enums")
enum("LlamaStatus","What a function or a callback answers",[("Ok",0),("InvalidHandle",-1,"not a model, chat or job, or it is gone"),("InvalidArgument",-2),("FileNotFound",-3),
 ("LoadFailed",-4,"damaged, cut short, or not a GGUF model that this llama.cpp knows"),("OutOfMemory",-5),("NotSupported",-6,"this processor or platform can't do it"),("Cancelled",-7),("Failed",-8,"the model stopped with an error"),
 ("BadGrammar",-9,"the grammar or the JSON schema has a mistake"),("ContextFull",-10,"the text doesn't fit into the context: use a larger context_size"),("Busy",-11,"too many jobs wait for this model")])
enum("LlamaFinish","Why an answer ended",[("End",0,"the model finished it"),("Length",1,"max_tokens was reached"),("StopText",2,"one of the stop texts came"),("Cancelled",3),("ContextFull",4,"the context is full"),("Error",5)])
enum("LlamaRole","Who wrote a message of a chat",[("System",0,"the instructions: personality, rules, what the character knows"),("User",1,"the player"),("Assistant",2,"the model")])
enum("LlamaDevice","What runs the model",[("Processor",0),("Graphics",1,"Apple's Metal: the layers that gpu_layers asks for")])
head("Options. Every field may be left out")
cls("LlamaModelOptions","For loading a model",[("int32?","gpu_layers","Layers on the graphics chip (Metal on Apple; elsewhere ignored). -1: all. Default 0: the processor does everything"),
 ("int32?","threads","Processor cores to use. Default 0: half of them, 1 to 4"),
 ("bool?","use_mmap","Reads the model straight from its file as it is needed: loads faster, shares memory with the system. Default true")])
cls("LlamaChatOptions","For a new chat",[("string?","system","The instructions: who the character is, how it speaks, what it knows"),
 ("int32?","context_size","Tokens the chat can remember (a token is about 3/4 of an English word). Default 2048. More needs more memory"),
 ("int32?","batch_size","Tokens of the prompt computed at once. Default 512"),
 ("string?","chat_template","A template name of llama.cpp (\"chatml\", \"llama3\", \"gemma\"...) instead of the model's own")])
cls("LlamaSettings","How to write an answer",[("int32?","max_tokens","Longest answer, in tokens. Default 256"),
 ("real?","temperature","0: always the most likely word (repeatable). Higher: more varied. Default 0.8"),
 ("real?","top_p","Only the most likely words that together make this share. Default 0.95"),("int32?","top_k","Only this many most likely words. 0: all. Default 40"),
 ("real?","min_p","Leaves out words less likely than this share of the best one. Default 0.05"),
 ("real?","repeat_penalty","More than 1: less repetition. Default 1.1"),("int32?","repeat_last_n","How many last tokens count for repetition. Default 64"),
 ("real?","seed","0 to 4294967294: the same seed, settings and text give the same answer (on the same device and build). Default -1: different every time"),
 ("string[]?","stop","Texts that end the answer, without them. At most 16"),
 ("string?","grammar","A GBNF grammar (llama.cpp's format, rule root): the answer can only be text it allows"),
 ("string?","json_schema","A JSON schema: the answer is JSON that follows it. Use either this, grammar or json"),
 ("bool?","json","The answer is a JSON object. Default false"),
 ("bool?","stream","Sends the answer token by token to llama_job_on_token. Default true"),
 ("bool?","keep_thinking","Models that think first (<think>...</think>): keep it in text. Default false: it goes to `thinking`"),
 ("int32?","context_size","llama_complete only: the context for the prompt and the answer. Default 0: just enough")])
head("Answers")
cls("LlamaModelInfo","A model",[("int32","model"),("bool","ready"),("int32","status","LlamaStatus"),("string","error_message"),("string","name","From the file, e.g. \"Qwen2.5 0.5B Instruct\""),
 ("string","architecture","\"qwen2\", \"llama\"..."),("string","description","Size, kind and precision, e.g. \"qwen2 1B Q4_K - Medium\""),
 ("string","chat_template","The name of its chat template, \"\" if llama.cpp doesn't know it (chats then use ChatML)"),("bool","has_chat_template"),
 ("real","parameters"),("real","memory_bytes","The weights"),("int32","context_train","The longest context it was trained for"),("int32","embedding_size"),("int32","layers"),("int32","vocabulary"),
 ("bool","embedding_model","Made for llama_embed (BERT and similar): it can't write"),
 ("int32","device","LlamaDevice: what really runs it"),("string","device_name"),("int32","gpu_layers","Layers on the graphics chip"),("string","fallback_reason","Why the graphics chip is not used although it was asked for"),
 ("int32","threads"),("real","load_ms")])
cls("LlamaResult","The answer of llama_chat_say or llama_complete",[("int32","job"),("int32","status","LlamaStatus"),("string","error_message"),("string","text","The answer"),
 ("string","thinking","What a thinking model wrote before the answer"),("int32","finish","LlamaFinish"),
 ("int32","prompt_tokens","Tokens the model read"),("int32","cached_tokens","Of them, those that were still in the context from before (no work)"),("int32","tokens","Tokens it wrote"),
 ("real","prompt_ms"),("real","generate_ms"),("real","tokens_per_second","Writing speed"),("real","prompt_tokens_per_second","Reading speed, for the tokens that were computed"),
 ("int32","context_used"),("int32","context_size"),("int32","dropped_messages","The oldest messages that were left out because the chat was too long"),
 ("bool","json","A grammar for JSON was used"),("bool","json_valid","The text is valid JSON (always, unless it was cut short by max_tokens)")])
cls("LlamaToken","What the callback of llama_job_on_token gets",[("int32","job"),("int32","index","Tokens so far"),("string","text","The new text: whole letters, never half of one")])
cls("LlamaMessage","A message of a chat",[("int32","role","LlamaRole"),("string","text")])
cls("LlamaChatInfo","A chat",[("int32","chat"),("int32","model"),("int32","status","LlamaStatus: not Ok when the chat could not be made"),("string","error_message"),
 ("string","chat_template","The template it uses"),("int32","context_used","Tokens in its context now"),("int32","context_size"),("real","context_bytes","Memory of its context"),
 ("int32","jobs","Answers that are being written or wait"),("LlamaMessage[]","history")])
cls("LlamaVector","An embedding",[("real[]","values","Length 1: the dot product of two is how alike they are, -1 to 1")])
cls("LlamaEmbedResult","The answer of llama_embed",[("int32","job"),("int32","status","LlamaStatus"),("string","error_message"),("LlamaVector[]","vectors","One for each text, in order"),
 ("int32","dimensions"),("int32","tokens"),("real","process_ms")])
cls("LlamaStats","How much is in use. memory_mb: the memory the whole game uses now, as the system counts it (the figure iOS and Android stop apps by); 0 in a browser",[("int32","models"),("int32","chats"),("int32","jobs"),("real","memory_mb")])
head("Library")
fn("llama_get_version() : string","Version of GMLlama")
fn("llama_get_library_version() : string","Version of llama.cpp")
fn("llama_get_support() : int32","Ok, or NotSupported when this processor is too old (x86 without AVX2, 64-bit ARM phones without dotprod and fp16)")
fn("llama_get_support_reason() : string","\"\", or in words why not")
fn("llama_get_system_info() : string","What llama.cpp uses on this device (instructions, threads)")
fn("llama_last_error() : string","What went wrong last, in words")
fn("llama_get_stats() : gmval","How much is in use","LlamaStats")
fn("llama_shutdown() : int32","Cancels everything and frees everything. GameMaker calls it when the game ends; after it, everything can be used again")
head("Models")
fn("llama_model_load(path : string, [type_hint = `LlamaModelOptions?`] options : gmval, callback : func) : int32","Loads a GGUF model on another thread: an included file, or a full path. callback(info) gets a LlamaModelInfo when it is ready or failed.\nChats and jobs can be started at once: they wait for the model")
fn("llama_model_load_buffer([type_hint = buffer] model_data, offset : int32, size : int32, [type_hint = `LlamaModelOptions?`] options : gmval, callback : func) : int32","The same from a buffer, for a model that was downloaded. The buffer can be deleted right after the call")
fn("llama_model_unload(model : int32) : int32","Frees a model and its chats. Its jobs end: each gets its callback, with Cancelled")
fn("llama_model_get_info(model : int32) : gmval","What is known about a model","LlamaModelInfo")
fn("llama_model_is_ready(model : int32) : bool","true when the model is loaded")
head("Chats")
fn("llama_chat_create(model : int32, [type_hint = `LlamaChatOptions?`] options : gmval) : int32","Makes a conversation. Returns the chat")
fn("llama_chat_destroy(chat : int32) : int32","Frees a chat. Its jobs end with Cancelled")
fn("llama_chat_say(chat : int32, text : string, [type_hint = `LlamaSettings?`] settings : gmval, callback : func) : int32","Adds the player's text and writes the answer, which is added too. callback(result) gets a LlamaResult,\nexactly once. text \"\": the model just answers what is there. Jobs of one model run one after the other. Returns the job")
fn("llama_chat_add(chat : int32, role : int32, text : string) : int32","Adds a message without an answer: earlier lines, or examples of how the character speaks")
fn("llama_chat_reset(chat : int32) : int32","Forgets everything but the system text")
fn("llama_chat_set_system(chat : int32, text : string) : int32","Changes the instructions. \"\": none")
fn("llama_chat_get_info(chat : int32) : gmval","The chat and its messages","LlamaChatInfo")
head("Text")
fn("llama_complete(model : int32, prompt : string, [type_hint = `LlamaSettings?`] settings : gmval, callback : func) : int32","Continues a text as it is, without a chat template. callback(result) gets a LlamaResult. Returns the job")
fn("llama_embed(model : int32, [type_hint = `string[]`] texts : gmval, callback : func) : int32","Turns texts into vectors that say what they mean. callback(result) gets a LlamaEmbedResult. Returns the job")
head("Jobs")
fn("llama_job_on_token(job : int32, callback : func) : int32","To show an answer while it is written: callback(token) gets a LlamaToken for every piece. Call it right after starting\nthe job; pieces that came before are sent at once")
fn("llama_job_cancel(job : int32) : int32","Stops a job. Its callback comes with Cancelled")
fn("llama_job_is_active(job : int32) : bool","true until the job's callback was sent")
open("spec.gmidl","w",newline="\n",encoding="utf-8").write("\n".join(out)+"\n")
