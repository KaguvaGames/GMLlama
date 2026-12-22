# Testing

The demo tests itself: start it with the environment variable `GMLLAMA_AUTOTEST=1`, with the configuration `Autotest` (phones), or with
`?autotest=1` (browser). It runs the self-test (about 95 checks), then shows the innkeeper, the game tools and the menu with a picture of each,
writes `gmllama_autotest_log.txt` and the pictures into its save folder, and closes. The last line is `done RESULT=PASS` or `done RESULT=FAIL`.

Models first: `bash tools/fetch_models.sh` (182 MB). With `tools/fetch_models.sh demo` and a project made with
`GMLL_BIG=1 python tools/gen_project.py`, desktop builds also measure Qwen2.5 0.5B and the characters speak with it.

| Group | Checks |
|---|---|
| Before anything loads | versions, system info, counters; every function with a number that doesn't exist; options out of range. A refused call never has a callback |
| Wrong models | a missing file, a file that is not a model; both keep their number with the reason until unloaded |
| Chats | the answer, its tokens adding up to the text, counts, the history, reset, a greeting without a player line, lines the game adds, a new system message |
| Repeatable | the same seed gives the same answer; greedy (temperature 0) ignores the seed |
| Shapes | a grammar of three choices (6 answers, all a choice), `json` (5 answers, all parse), a JSON schema with an enum and an integer range (5 answers, all fit), a broken grammar and a broken schema |
| Stop and cancel | a stop text, a job cancelled after its first token, one cancelled while it waits, the next job still runs |
| Small context | 8 turns in 256 tokens: old lines go, the system message stays |
| Vectors | 384 numbers of length 1, alike meanings nearer than unalike, the same text twice, vectors from a chat model, a model from a buffer |
| Speed and memory | 64 tokens written greedily: `SPEED` lines in the log, `MEMORY` lines from `llama_get_stats().memory_mb`; with Qwen2.5 0.5B in the build, it too, and on Apple devices both models again on Metal |
| Wrong order | a model unloaded while it writes: its job ends, its chat is gone; at the end nothing is left |
| Pages | the innkeeper answers; a quest is JSON with every field; the guard's mood is one of three; "Can I buy that shiny shield from you?" means buying |

The log's `fingerprints` line has short hashes of the seeded and the greedy answers and one number of a vector. Builds with the same
instructions give the same fingerprints (Windows and Linux, both AVX2, do); other processors may differ in the last digits, which can change
a word.

| Platform | Command (from the repository, Git Bash) |
|---|---|
| Once | `bash tools/fetch_llama.sh`, `bash tools/fetch_models.sh` |
| Windows | `tools/windows/ll_build.ps1`, then `tools/windows/ll_run.ps1` in the desktop session (`ll_task.ps1` does that over SSH) |
| macOS | `bash tools/mac/ll_run_mac.sh` on a Mac |
| Linux | `GM_LINUX=<your script> bash tools/linux_run.sh` |
| HTML5 | `bash tools/web/build_wasm.sh`, then `bash tools/web/run_web.sh` (headless Edge). `SERVE=threads` serves it with the COOP and COEP headers |
| Android | `tools/mac/ll_android_libs.sh` (or `tools/windows/ll_android_libs.ps1`), then `tools/windows/ll_android.ps1 -Autotest`; `tools/mac/ll_android_run.sh` runs the APK on an emulator |
| iOS | `bash tools/mac/ll_ios_sim.sh` on a Mac: the simulator. `bash tools/mac/ll_ios_build.sh <work folder> iphoneos Autotest` builds the app for a real iPhone, unsigned: sign it with your development profile, install it, and read `gmllama_autotest_log.txt` from its Documents |

## For a person to try

1. The innkeeper: press the three questions, then type your own (Type...). Mara should stay in character and answer in a few sentences. Press
   Stop while she speaks; Start over; Back to menu while she speaks.
2. Game tools: New quest a few times (each different, always complete), the guard's mood, and "What did I mean?" with your own sentences.
3. On a phone: how long the first answer takes, how warm the phone gets after ten answers, and whether the game keeps its frame rate while
   Mara speaks. Switch to another app while she speaks, and come back.
4. With `gpu_layers = -1` on an iPhone or Apple-chip Mac: faster or not, for a 135M and a 0.5B model.
