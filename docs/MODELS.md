# Models for GMLlama

GMLlama reads models in the **GGUF** format, the format of llama.cpp. Nearly every open model on Hugging Face has a GGUF
version, often from its own makers. This repository has no model in it: `tools/fetch_models.sh` downloads the test models
from their official pages and checks each against the SHA-256 that the page publishes.

**A model has its own licence, apart from GMLlama's.** Before you ship one in a game, read its licence and its use policy,
and give the credit it asks for. Licences change between versions of a model: read the one of the file you ship.

## The models the demo and the self-test use

| File | Size | What for | Made by, page | Licence |
|---|---|---|---|---|
| `smollm-135m-instruct-q8_0.gguf` | 145 MB | The self-test, and the demo's characters when nothing bigger is there. Fast on every device, answers simply. | Hugging Face (SmolLM team): [HuggingFaceTB/smollm-135M-instruct-v0.2-Q8_0-GGUF](https://huggingface.co/HuggingFaceTB/smollm-135M-instruct-v0.2-Q8_0-GGUF) (file `smollm-135m-instruct-add-basics-q8_0.gguf`, saved under a shorter name) | Apache-2.0 |
| `bge-small-en-v1.5-q8_0.gguf` | 37 MB | Sentence vectors (`llama_embed`): what the player meant, nearest answers. English. | BAAI's [bge-small-en-v1.5](https://huggingface.co/BAAI/bge-small-en-v1.5), converted by ggml-org (llama.cpp's makers): [ggml-org/bge-small-en-v1.5-Q8_0-GGUF](https://huggingface.co/ggml-org/bge-small-en-v1.5-Q8_0-GGUF) | MIT |
| `qwen2.5-0.5b-instruct-q4_k_m.gguf` (only with `tools/fetch_models.sh demo`, and in builds made with `GMLL_BIG=1 python tools/gen_project.py`) | 491 MB | The demo's characters: much better conversation than SmolLM 135M, still fast. | Alibaba's Qwen team: [Qwen/Qwen2.5-0.5B-Instruct-GGUF](https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct-GGUF) | Apache-2.0 |

Apache-2.0 and MIT allow use in sold games. Apache-2.0 asks you to ship its licence text and keep the model's notices:
put them with your game's other licences. None of the three has a separate use policy.

## Choosing a model for a game

- **Small first.** A character's line is 20-60 tokens. A 0.5B model wrote that in about a second on an iPhone 13 and in one to four on a Pixel 9; a 3B model
  has six times the work (not tried). Measure on the slowest device you support (the self-test prints `SPEED` lines; README has a table).
- **Q4_K_M or Q8_0.** Q4_K_M is about a third of the size of the original weights and loses little; Q8_0 is twice that and
  loses almost nothing. Smaller than Q4 hurts small models a lot.
- **Instruct or chat models** for characters (`llama_chat_*`). Base models only continue text (`llama_complete`).
- **The chat template** is read from the model. `llama_model_get_info(model).chat_template` names it; a model without one
  gets ChatML, which most small models understand. GMLlama knows llama.cpp's built-in templates (ChatML, Llama 2/3,
  Mistral, Gemma, Phi, Qwen, Granite, DeepSeek and more), not arbitrary Jinja templates.
- **Thinking models** (Qwen3, DeepSeek-R1 and others) write `<think>...</think>` first: GMLlama hides it from the text and
  the tokens (`LlamaResult.thinking` has it). It costs time; for characters prefer models that don't think.

Models whose licences suit games (Apache-2.0 or MIT, checked on 2026-12-21 on their Hugging Face pages):

| Model | Licence | Notes |
|---|---|---|
| Qwen2.5 Instruct 0.5B, 1.5B, 7B (Qwen team) | Apache-2.0 | Official GGUF files. Many languages. The 3B model has the Qwen Research licence: not for sold games. |
| Qwen3 0.6B, 1.7B, 4B, 8B (Qwen team) | Apache-2.0 | Official GGUF files. Thinks unless the message ends with `/no_think`. |
| SmolLM2 Instruct 360M, 1.7B (Hugging Face) | Apache-2.0 | Official GGUF files. English. |
| Granite 4.0, small sizes (IBM) | Apache-2.0 | Official GGUF files. |
| bge-small / bge-base English v1.5 (BAAI) | MIT | Sentence vectors. |

Avoid for sold games unless you have read and accepted their terms: Llama (Meta's community licence and acceptable use
policy, a user limit and a "Built with Llama" credit), Gemma (Google's Gemma terms and prohibited use policy, files behind
a sign-in), and any model marked "research only" or "non-commercial".

## Where the file lives

- **Included files** (every platform): put it under `datafiles/` and load it by its path, as the demo does:
  `llama_model_load("llama/models/smollm-135m-instruct-q8_0.gguf", ...)`. Keep the name lower-case (Linux and iPhones see
  included files as written; GameMaker writes them lower-case). On Android the file is copied once out of the APK into the
  app's own folder (`gmllama_models/`), because llama.cpp reads a model from a real file.
- **Downloaded on first start**: download it with `http_get_file` into the game's save area and load that path. This keeps
  the game's own download small; show a progress bar, the file is hundreds of MB.
- **A buffer**: `llama_model_load_buffer(buffer, offset, size, ...)` copies the bytes and loads from memory. It uses twice
  the memory while it loads; prefer a file.
- **HTML5**: the model is fetched by the model's Web Worker and loaded from memory. A browser tab has at most 4 GB, and the
  download is the player's: SmolLM 135M (145 MB) is a sensible size for the web; models up to about 1 GB work.
