#!/bin/bash
# Downloads the test models from their official Hugging Face pages into the demo's included files
# (source/GMLlama_gml/datafiles/llama/models, not in git). Each file is checked against the hash its page publishes.
#   tools/fetch_models.sh          the two small models the autotest needs (182 MB)
#   tools/fetch_models.sh demo     also Qwen2.5-0.5B-Instruct (491 MB), the demo's better speaker
# Licences: docs/MODELS.md.
set -e
cd "$(dirname "$0")/.."
OUT=source/GMLlama_gml/datafiles/llama/models
mkdir -p "$OUT"
get() { # repo file sha256 [save as]
  local dst="$OUT/${4:-$2}"
  if [ -f "$dst" ] && [ "$(sha256sum "$dst" | cut -c1-64)" = "$3" ]; then echo "ok   $dst"; return; fi
  echo "get  https://huggingface.co/$1 $2"
  curl -fL --retry 3 -o "$dst.part" "https://huggingface.co/$1/resolve/main/$2"
  [ "$(sha256sum "$dst.part" | cut -c1-64)" = "$3" ] || { echo "wrong sha256: $dst.part"; exit 1; }
  mv "$dst.part" "$dst"
  echo "ok   $dst"
}
# SmolLM 135M instruct (Apache-2.0), file names in lower case: Linux and iPhones see included files as written
get HuggingFaceTB/smollm-135M-instruct-v0.2-Q8_0-GGUF smollm-135m-instruct-add-basics-q8_0.gguf a98d3857b95b96c156d954780d28f39dcb35b642e72892ee08ddff70719e6220 smollm-135m-instruct-q8_0.gguf
# BGE small English v1.5, sentence vectors (MIT)
get ggml-org/bge-small-en-v1.5-Q8_0-GGUF bge-small-en-v1.5-q8_0.gguf f046db1dc724cf4f6f0a0c5917e922823b73eb1d27b8f9a9c2797f7866974804
if [ "${1:-}" = demo ]; then
  # Qwen2.5 0.5B instruct (Apache-2.0)
  get Qwen/Qwen2.5-0.5B-Instruct-GGUF qwen2.5-0.5b-instruct-q4_k_m.gguf 74a4da8c9fdbcd15bd1f6d01d621410d31c6fc00986f5eb687824e7b93d7a9db
fi
