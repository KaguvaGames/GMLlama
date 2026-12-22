# Hand-over notes

## How it is built

- `src/core`: commands, events and results (`ll_types.h`, the same bytes in a browser), text helpers, and `ll_front`, the game's side: it knows
  all models, chats and jobs, checks every call, keeps each chat's history as the game sees it, and makes sure each job gets its callback
  exactly once. No llama.cpp here, so the browser's page module stays small (108 KB).
- `src/engine/ll_host`: the working side, one per model. It loads the model, keeps one llama.cpp context per chat, renders the history with the
  model's chat template, reuses the tokens that are already in the context, samples, streams, handles stop texts and `<think>` parts, and
  makes vectors. It never sees extgen's headers: both name their functions `llama_*`.
- `src/native`: the GML functions (`GMLlama_native.cpp`), a thread per model (`ll_thread.cpp`, 8 MB stack), files (`ll_files.cpp`; Android copies
  an included model out of the APK once, because llama.cpp reads a real file).
- `src/web`: the same two halves on the two sides of a Web Worker. `tools/web/bridge.js` and `worker.js` carry the bytes; the worker fetches the
  model and llama.cpp loads it from memory.
- `third_party/CMakeLists.txt` builds ggml with llama.cpp's own CMake, and llama.cpp's `src/` plus five files of `common/` (JSON schema to
  grammar, its JSON reader, trie, unicode) as one static library. `third_party/shim/common.h` stands in for `common/common.h`, which would pull in
  all of `common/`.
- `scripts/GMLlama_API`, `code_gen` and the function list come from extgen: edit `spec.gmidl` (made by `tools/make_spec.py`), then
  `bash tools/extgen.sh`, which also runs the patches after extgen. Never edit the generated files.
- `tools/gen_project.py` writes the demo project's `.yy` files from what is on disk.

## Building

| | |
|---|---|
| First | `bash tools/fetch_llama.sh` (llama.cpp 1.2.0, pinned, with its checksum), `bash tools/fetch_models.sh` (the test models) |
| Windows | `tools/windows/ll_build.ps1` |
| Mac | `tools/mac/ll_dylib.sh`: two builds and `lipo`, because ggml chooses its files for one processor |
| iOS | `tools/mac/ll_ios_lib.sh` |
| Linux | `tools/linux_run.sh build` (an Ubuntu 22.04 area, so that it also loads there) |
| Android | `tools/mac/ll_android_libs.sh` on a Mac (minutes), or `tools/windows/ll_android_libs.ps1` (hours on a slow disk) |
| HTML5 | `tools/web/build_wasm.sh` (emscripten 4.0.15 on a Mac) |

## Decisions

- **llama.cpp 1.2.0** with its new batch API (`llama_batch_ext_*`, `llama_process`). The old `llama_batch` / `llama_decode` are deprecated there.
- **No Vulkan, no CUDA.** Small models are fast enough on a processor (100-270 tokens/s for 135M, see the README), the library would grow by tens of
  MB, and drivers are one more thing that fails on players' machines. Metal costs little, so it is there on Apple devices, off until the game asks
  (`gpu_layers`).
- **Built-in chat templates only.** llama.cpp's Jinja engine is in `common/` and big; `llama_chat_apply_template` knows the templates of nearly every
  small model. A model with an unknown template gets ChatML, which most small models understand; `LlamaChatOptions.chat_template` can name another.
- **Each turn renders the whole chat again** and keeps the tokens that match what is already in the context. Simple and right for every template;
  the cost is one tokenizing pass, which is small next to the model.
- **Full context: the oldest lines go**, never the system message and the newest line. The tokens after the first changed one are computed again.
- **Empty text in `llama_chat_say`**: the character speaks without a new line from the player (a greeting).
- **JSON answers end when the value is complete.** The grammars allow whitespace after it, and small models go on writing it up to `max_tokens`.
- **Failed models keep their number** until `llama_model_unload`, so `llama_model_get_info` can say why.

## Threads: normal priority, on purpose

As in GMWhisper (measured there): ggml's threads wait for each other at every step, so one at low priority stops all of them. A game that
needs more room asks for fewer `threads`. Default: half the cores, 1 to 4.

The threaded browser build changes one thing in a copy of `ggml-cpu.c` (`tools/web/build_wasm.sh`): ggml starts and ends its threads for every
token, which in a browser means messages between workers; this build keeps one set of threads.

## Two copies of ggml in one game

GMWhisper and GMStableDiffusion have a ggml too, other versions. Nothing of ours is visible outside:

- Windows: a DLL shows only its exports. Linux and Android: hidden names, `--exclude-libs,ALL`, `-Bsymbolic`.
- Mac: hidden names, and the Metal class is called `GMLlamaMetalClass` (Objective-C classes can't be hidden).
- iOS: `ll_ios_lib.sh` links each processor's half into one object (`ld -r`) with a list of the names that may be seen.

A game with GMLlama and GMWhisper together was not run.

## Traps that cost time

- Android builds for API 21: `posix_madvise` and `fmemopen` came with API 23. `third_party/shim/gmll_android_compat.h` maps the first to
  `madvise`; `ll_host.cpp` uses `funopen` for models from buffers.
- `third_party/shim/common.h` must only be seen by llama.cpp's `common/` files and `ll_host.cpp`: ggml's CPU folder has a `common.h` of its own.
- The browser worker needs `ggml-opt.cpp` and `ggml-backend-dl.cpp` too: llama-context and the backend registry refer to them.
- GML: `self` inside a struct literal is the new struct, not the one around it. Keep it in a variable first (`var _me = self;`).
- GML: `screen_save` in a Step event saves the frame drawn before it. The autotest takes its pictures a few frames after the state it wants.
- The browser's worker can't hear a message while it computes without threads. Cancelling works by a small `blob:` address that the page takes
  away; the worker asks for it now and then.
- Threads in the browser: `emscripten_runtime_keepalive_push()` before the first thread, or the runtime ends after the first event.

## Open

See "Not tried" in the [README](../README.md). A new llama.cpp: change `VERSION` and `SHA` in `tools/fetch_llama.sh` and the version in
`third_party/CMakeLists.txt` and `tools/web/build_wasm.sh`, run the self-test everywhere, and compare its fingerprints line.
