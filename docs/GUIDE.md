# GMLlama guide

GMLlama runs a language model inside a GameMaker game with [llama.cpp](https://github.com/ggml-org/llama.cpp): on the
player's device, offline, with no account or server. Characters that answer the player, hints, quest text, and answers
your code can read (a choice, JSON).

Everything that takes time (loading, writing an answer, vectors) runs on a thread of the model's own, or in a Web Worker
in a browser: the game never waits. Each such call returns a number at once and answers later through its callback,
**exactly once**, also when it fails or is cancelled.

## The parts

| | Made by | Number |
|---|---|---|
| **Model** | `llama_model_load(path, options, callback)` | `model` |
| **Chat**: a conversation with a personality, kept in the model's context | `llama_chat_create(model, options)` | `chat` |
| **Job**: an answer being written, or vectors being made | `llama_chat_say`, `llama_complete`, `llama_embed` | `job` |

Numbers are > 0. A function that makes one returns the number, or a negative `LlamaStatus` when the call itself is wrong;
then `llama_last_error()` says why in words, and no callback comes. Other functions return a `LlamaStatus` (`Ok` = 0).

A model does one job at a time; the others wait in line (at most 64). A chat, its model and its jobs can be used again at
once: what you call before the model is ready waits for it.

## Loading

```gml
var _o = new LlamaModelOptions();   // all optional
_o.threads = 0;       // 0: half the processor's cores, 1 to 4
_o.gpu_layers = -1;   // Apple devices: -1 puts all layers on the graphics chip (Metal). 0: the processor (default)
model = llama_model_load("llama/models/smollm-135m-instruct-q8_0.gguf", _o, function(_info)
{
    if (!_info.ready) show_debug_message("no model: " + _info.error_message);
});
```

`LlamaModelInfo` says what loaded: name, architecture, parameters, layers, `chat_template`, `context_train`,
`embedding_model`, `device` (`LlamaDevice.Processor` or `Graphics`), `device_name`, and `fallback_reason` when graphics
were asked for but the processor is used (iOS simulator, an Intel Mac, too little memory).

`llama_model_unload(model)` ends it: its chats go with it, and its waiting and running jobs get their callback with
`LlamaStatus.Cancelled`.

## Characters: chats

```gml
var _c = new LlamaChatOptions();
_c.system = "You are Mara, the cheerful innkeeper of the Rusty Kettle. Answer in one to three short sentences.";
_c.context_size = 2048;     // tokens the conversation may fill; older lines are dropped when it is full
chat = llama_chat_create(model, _c);

var _s = new LlamaSettings();
_s.max_tokens = 80;
job = llama_chat_say(chat, "Any rumours lately?", _s, function(_r)
{
    if (_r.status == LlamaStatus.Ok) show_debug_message("Mara: " + _r.text);
});
llama_job_on_token(job, function(_t) { line += _t.text; });   // the answer word by word, as it is written
```

- The model's own chat template turns the history into the text the model reads (Llama 3, ChatML, Gemma, Mistral, Phi...).
  `_c.chat_template` can name another of llama.cpp's built-in templates.
- What stays the same between turns is not read again: answering the tenth line costs about as much as the first.
- When the context is full, the oldest lines after the system message are dropped (`LlamaResult.dropped_messages`).
- `llama_chat_add(chat, LlamaRole.User/Assistant, text)` adds lines the game wrote (a greeting, what happened earlier).
  `llama_chat_set_system(chat, text)` changes the personality, `llama_chat_reset(chat)` forgets all but the system message,
  `llama_chat_get_info(chat)` gives the history and how full the context is.
- `LlamaCharacter` (script GMLlama_Tools) wraps a chat for a character: `npc.say(text)`, and `npc.text` grows while it speaks.

## Settings: `LlamaSettings`

| Field | Default | |
|---|---|---|
| `max_tokens` | 256 | The answer's length at most (`LlamaFinish.Length` when it was cut there). |
| `temperature` | 0.8 | 0: always the most likely word (same answer every time). Higher: more varied. |
| `top_p`, `top_k`, `min_p` | 0.95, 40, 0.05 | Which words may be picked at all. |
| `repeat_penalty`, `repeat_last_n` | 1.1, 64 | Against repeating itself. |
| `seed` | -1 | -1: random. A number: the same answer for the same input, on the same machine and build. |
| `stop` | none | An array of texts: the answer ends before any of them (`LlamaFinish.StopText`). |
| `grammar`, `json_schema`, `json` | none | Make the answer follow a shape (below). One of the three. |
| `stream` | true | false: no tokens, only the callback. |
| `keep_thinking` | false | true: a thinking model's `<think>` part stays in the text. |
| `context_size` | 0 | Only `llama_complete`: 0 is enough for the prompt and `max_tokens`. |

## Answers your code reads

A **grammar** (GBNF, llama.cpp's grammar format) lets the model write nothing but what it allows. It can't fail to
fit; at worst the answer is cut by `max_tokens`.

```gml
_s.grammar = llama_grammar_choice([" friendly", " suspicious", " angry"]);   // one of these, nothing else
_s.json = true;               // any JSON object
_s.json_schema = @'{"type":"object","properties":{"gold":{"type":"integer","minimum":0,"maximum":99}},"required":["gold"]}';
```

The space in front of each choice matters after `llama_complete`: models read and write " angry" as one piece. End the
prompt with `is:`, without a space, start the choices with one, and `string_trim` the answer. With the space at the end
of the prompt instead, Qwen2.5 1.5B answered "angry" to everything, "Good evening" included.

`LlamaResult.json_valid` says the text parsed as JSON; `llama_result_json(result)` gives the struct. A schema that
llama.cpp can't turn into a grammar answers `LlamaStatus.BadGrammar`.

## Continuing a text, and vectors

- `llama_complete(model, prompt, settings, callback)` continues a text without a chat template (base models, or a prompt
  you built yourself).
- `llama_embed(model, [texts], callback)` gives one `LlamaVector` per text, of length 1. `llama_vector_similarity(a, b)`
  says how alike two meanings are (1 the same, about 0 unrelated); `llama_vector_nearest(q, list)` finds the closest.
  Use an embedding model (bge-small, 37 MB) for this; a chat model works too, less well.

## Stopping

`llama_job_cancel(job)`: a waiting job doesn't start, a running one stops at the next token. Its callback comes with
`LlamaStatus.Cancelled` and `LlamaFinish.Cancelled`, and the text written so far. `llama_job_is_active(job)` says if it
hasn't ended. `llama_shutdown()` ends everything (the extension calls it when the game ends).

## Speed and memory

- Tokens are about three quarters of a word. `LlamaResult.tokens_per_second` is the writing speed,
  `prompt_tokens_per_second` the reading speed (reading is many times faster).
- Memory: the model file's size, plus the context (`LlamaChatInfo.context_bytes`; a few MB per 1,000 tokens for small
  models). `llama_get_stats().memory_mb` is what the whole game uses now, as the system counts it (0 in a browser).
  Systems count differently: iOS leaves out the model file's pages (they are the file's, and can be dropped), Linux and
  Android count them, so the same game shows less on an iPhone. Each chat has its own context: share one chat between minor characters with `llama_chat_set_system`, or keep
  the contexts small.
- Apple devices: `gpu_layers = -1` uses Metal. Elsewhere the processor is used: ggml uses AVX2 on PCs, NEON and dot
  products on ARM phones. A model loaded with `use_mmap` (default) shares its file with the system's file cache.
- HTML5: one thread on a normal page; with the COOP and COEP headers (`crossOriginIsolated`), several. In our tests a
  browser wrote about a tenth as fast as a desktop build (see the README's table): fine for a short line now and then,
  slow for long answers. Take the smallest model there.

## Platforms

Windows (x64, AVX2), macOS (Apple chips with Metal; Intel Macs built but not tried), Linux (x64), Android (arm64, armeabi-v7a, x86_64 emulator),
iOS (device and simulator), HTML5 (WebAssembly in a Web Worker). Consoles: not built.
`llama_get_support()` is `LlamaStatus.NotSupported` on a PC without AVX2 (before 2013), with the reason in
`llama_get_support_reason()`.
