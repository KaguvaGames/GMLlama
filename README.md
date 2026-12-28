# GMLlama

A language model inside your GameMaker game, on the player's own device. GMLlama runs GGUF models with
[llama.cpp](https://github.com/ggml-org/llama.cpp): no internet, no server, no account, no cost per word. Every function starts with `llama_`.

- **Characters that answer:** a chat with a personality, in the model's own chat template, word by word as it is written.
- **Answers your code reads:** a grammar, a JSON schema, or plain JSON: the model can't write anything else.
- **Text without a chat:** hints, item descriptions, quest text from a prompt.
- **Meaning:** sentence vectors (`llama_embed`) to find what the player meant, or the nearest of your answers.
- **The game keeps drawing.** Every model works on a thread of its own (a Web Worker in a browser); cancel any job.
- **Private:** nothing leaves the device.

![Mara, the innkeeper of the demo](docs/pictures/innkeeper.jpg)

Mara the innkeeper answers whatever you type, her mood follows what you said, and she gives you a quest as fields your code can read. The
picture was made with Qwen2.5 1.5B Instruct (Apache-2.0, a file of 1.1 GB that isn't included) on the processor of a Mac mini M1: mood and words took
1.5 to 5.4 seconds each time. The model that comes with the demo, SmolLM 135M, is only big enough to show that everything works: it talks
nonsense. See [docs/MODELS.md](docs/MODELS.md) for better ones. The inn is worked out by a shader; it has no pictures or models. The new tavern was tried on
macOS and Windows (2026-12-28), not yet on the other platforms.

## When to use it

**A good choice for:**

- Characters that answer what the player types, without internet, an account or a cost per word.
- Short texts such as hints and item descriptions, or answers in a fixed form that your code can read.

**Better with something else:**

- Stories, clues and facts that must be right: small models make things up, so write the lines yourself or use GMInk.
- Small downloads and browser games: a good small model is a file of 491 MB, and a browser wrote only 9 word pieces a second.
- Finding a word or a command in what the player typed: string_pos or GMRegex is instant and always gives the same answer.

## Quick start

```gml
// Create
model = llama_model_load("llama/models/smollm-135m-instruct-q8_0.gguf", undefined, function(_info)
{
    if (!_info.ready) show_debug_message(_info.error_message);
});
npc = new LlamaCharacter(model, "You are Brom, a grumpy blacksmith. Answer in one or two short sentences.");
npc.say("Can you fix my sword?");

// Draw GUI: npc.text grows while Brom speaks
draw_text(20, 20, npc.text);

// Clean Up
npc.destroy();
llama_model_unload(model);
```

An answer your code reads:

```gml
var _s = new LlamaSettings();
_s.json_schema = @'{"type":"object","properties":{"mood":{"enum":["friendly","suspicious","angry"]},
                   "gold":{"type":"integer","minimum":0,"maximum":99}},"required":["mood","gold"]}';
llama_chat_say(chat, "The stranger shows you a bloody sword.", _s, function(_r)
{
    var _v = llama_result_json(_r);    // a struct that fits the schema
    if (_v != undefined) guard_reacts(_v.mood, _v.gold);
});
```

[docs/GUIDE.md](docs/GUIDE.md) has every function and advice. [docs/MODELS.md](docs/MODELS.md) says which model to take, and what its licence allows.

## Adding it to a game

1. Copy the extensions `GMLlama` and `ExtensionCore`, and the scripts `GMLlama_API`, `GMLlama_Tools`, `ExtensionCore_api` and `ExtensionCore_exports`.
2. Put a GGUF model into the included files (or download it on first start), with a lower-case name. `bash tools/fetch_models.sh` gets the demo's.
3. HTML5 only: include the four files in `llama/web` too.
4. Credits: "Uses GMLlama by Kaguva Games" ([LICENSE](LICENSE)), the text of [LICENSE-THIRD-PARTY.txt](LICENSE-THIRD-PARTY.txt), and what your model's licence asks.

## Status

Tested on 2026-12-21 and 2026-12-22 with GameMaker runtime 2024.14.4.268 and the demo's self-test (`done RESULT` and about 95 checks:
[docs/TESTING.md](docs/TESTING.md)). Speed: 64 tokens written greedily, in the self-test, while the game runs; SmolLM 135M Q8_0 and
Qwen2.5 0.5B Q4_K_M (the size [docs/MODELS.md](docs/MODELS.md) suggests for phones). Memory: `llama_get_stats().memory_mb` with Qwen loaded.

| Platform | Tested on | Self-test | SmolLM 135M writing / reading (tokens/s) | Qwen2.5 0.5B writing / reading | Memory with Qwen |
|---|---|---|---|---|---|
| **iPhone 13** (real phone) | A15, 3 threads | 97 / 0 | 154 / 377 | 50 / 83 | 356 MB |
| iPhone 13, Metal (`gpu_layers = -1`) | A15 GPU | (same run) | 48 / 85 | 36 / 14 | 342 MB |
| **Pixel 9** (real phone, Android 17) | Tensor G4, 4 threads | 95 / 0 | 68 / 246 | 15 / 55 | 1169 MB (PSS 875 MB) |
| Windows | desktop PC, AVX2, 4 threads | 95 / 0 | 99 / 258 | 38 / 47 | 796 MB |
| macOS | Mac mini M1, 4 threads | 97 / 0 | 267 / 1259 | 92 / 165 | 762 MB |
| macOS, Metal | Mac mini M1 | (same run) | 193 / 797 | 102 / 25 | 561 MB |
| Linux | Ubuntu 22.04 virtual machine, 2 threads | 95 / 0 | 66 / 145 | 8 / 13 (shared machine) | 943 MB |
| iOS simulator | on the Mac mini M1 (the simulator's Metal can't run ggml) | 93 / 0 | 38 / 59 | | |
| Android emulator, arm64 | on the Mac mini M1, 2 threads | 93 / 0 | 70 / 278 | | |
| HTML5, one thread | Edge on a laptop | 90 / 0 | 9 / 20 | | 0 (not known) |
| HTML5, threads (COOP/COEP headers) | Edge on the same laptop | 89 / 0 | 10 / 23 | | |

Phones: a character's line of 20-60 tokens took under a second or about one with Qwen2.5 0.5B on the iPhone 13, and one to four seconds on the
Pixel 9. Neither app was stopped for memory. On the Pixel, the default 4 threads include its small cores, which ggml's threads then wait
for; whether `threads = 2` or `3` is faster there was not tried. Memory is counted differently: iOS leaves out the model file's pages,
Linux and Android count them.

Speeds vary by up to half when other programs run at the same time (the Linux machine gave 15 tokens/s while shared). On the iPhone Metal was slower than the processor for both models; on the M1 it wrote Qwen a little faster and read prompts slower.
On Android the first load of a model inside the APK took 15 s: it is copied out once (`llama_model_load` keeps the copy). Put big models
in the save folder, or download them, to skip that.

The same seed gives the same answer on the same machine. Windows and Linux (both AVX2) gave the same answers as each other for the same seed;
greedy answers (temperature 0) of SmolLM were the same on Windows, Linux, macOS, the iOS simulator, the iPhone 13 and the Pixel 9, and
different in the browser.

**Needs:** Windows, Linux and Intel Macs a processor with AVX2 (from about 2013); Android 5 or newer (arm64 with dot product from about 2018 runs
fastest, older 32-bit phones run the 32-bit library); iOS 15. `llama_get_support()` tells at run time, and nothing crashes on an older one.

**The graphics chip** is used only when you ask for it (`gpu_layers = -1`), and only on Apple devices (Metal). Everywhere else the processor does
the work; for models up to about 1B that is fast enough.

## Not tried

- Other phones and tablets than the iPhone 13 and the Pixel 9; heat and battery over many answers; a phone switching apps while a
  character speaks; fewer threads on phones with small cores.
- Intel Macs; Windows on ARM; 32-bit Android (built, not run).
- Safari and Firefox (only Edge ran); a browser on a phone.
- Models other than the three in [docs/MODELS.md](docs/MODELS.md); models over 1B; contexts over 4,096 tokens.
- A game with GMLlama and another ggml extension (GMWhisper, GMStableDiffusion) in it together.
- Hours of use: the longest run was a few minutes.

## Good to know

- **Small models make things up** and forget instructions. Keep the personality short, ask for short answers, and use a grammar or schema where
  the game must rely on the answer. Show what the model writes as a character's words, not as facts.
- **A model's licence is not GMLlama's.** Read it before you ship ([docs/MODELS.md](docs/MODELS.md)).
- One model does one thing at a time; the rest wait in line. Two models need twice the memory and share the processor.
- Building from the sources: [docs/HANDOFF.md](docs/HANDOFF.md). Tests: [docs/TESTING.md](docs/TESTING.md).

## Support

GMLlama is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.
