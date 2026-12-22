#!/bin/bash
# Downloads the pinned llama.cpp (MIT, with its ggml, MIT) into the extension's third_party folder and keeps only what GMLlama builds:
# include/ src/ ggml/ (processor + Metal), the JSON-schema-to-grammar files of common/ and nlohmann's JSON reader (MIT).
#     bash tools/fetch_llama.sh            (Git Bash, macOS, Linux; needs curl, tar)
# Nothing it downloads is committed: third_party/CMakeLists.txt says so when it is missing.
set -euf
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TP="$ROOT/source/GMLlama_gml/extensions/GMLlama/source/third_party"
VERSION=1.2.0
SHA=37b7738ab4410424bc0534720c39b9cfd0157f2ee99f971b2428f512c386f895
L="$TP/llama"
[ -f "$L/.ref" ] && [ "$(cat "$L/.ref")" = "$VERSION+3" ] && { echo "llama.cpp $VERSION: already there"; exit 0; }
rm -rf "$L" "$TP/dl"; mkdir -p "$L" "$TP/dl"
T="${LLAMA_TGZ:-}"     # a copy that was downloaded before
[ -n "$T" ] || { T="$TP/dl/llama.tgz"; curl -sSfL --retry 3 -o "$T" "https://codeload.github.com/ggml-org/llama.cpp/tar.gz/refs/tags/v$VERSION"; }
if command -v sha256sum > /dev/null; then S=$(sha256sum < "$T"); else S=$(shasum -a 256 < "$T"); fi
[ "${S%% *}" = $SHA ] || { echo "the download is not the expected file: ${S%% *}"; exit 1; }
# the other backends are most of the files: not unpacked at all
NO=""; for b in blas cann cuda et hexagon hip hrx musa opencl openvino rpc sycl virtgpu vulkan webgpu zdnn zendnn; do NO="$NO --exclude=*/ggml/src/ggml-$b"; done
P="llama.cpp-$VERSION"
tar xzf "$T" -C "$TP/dl" $NO "$P/LICENSE" "$P/include" "$P/src" "$P/ggml" \
    "$P/common/json-schema-to-grammar.cpp" "$P/common/json-schema-to-grammar.h" "$P/common/json-schema.cpp" "$P/common/json-schema.h" \
    "$P/common/json.cpp" "$P/common/json.h" "$P/common/trie.h" "$P/common/unicode.cpp" "$P/common/unicode.h" "$P/common/trie.cpp" "$P/vendor/nlohmann"
set +f; mv "$TP/dl/$P"/* "$L/"; rm -rf "$TP/dl"
echo "$VERSION+3" > "$L/.ref"
echo "llama.cpp $VERSION: $(du -sh "$L" | cut -f1)"
