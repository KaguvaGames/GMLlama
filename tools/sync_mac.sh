#!/bin/bash
# Copies the repo (without build outputs) to the Mac mini (~/Github/GMLlama) and optionally runs a command there.
# llama.cpp (tools/fetch_llama.sh) and the models (tools/fetch_models.sh) are sent only when the Mac doesn't have them.
# Usage: tools/sync_mac.sh [command to run in ~/Github/GMLlama, e.g. "bash tools/mac/ll_run_mac.sh"]
set -e
cd "$(dirname "$0")/../.."
TP=GMLlama/source/GMLlama_gml/extensions/GMLlama/source/third_party/llama
M=GMLlama/source/GMLlama_gml/datafiles/llama/models
S="ssh -n -o BatchMode=yes macmini"
tar cf - --exclude=out --exclude=_dl --exclude=.git --exclude='*.dll' --exclude='*.so' --exclude='*.dylib' --exclude=extra --exclude=iOSSourceFromMac --exclude='*.gguf' --exclude="$TP" GMLlama \
  | ssh -o BatchMode=yes macmini 'mkdir -p ~/Github && cd ~/Github && tar xf - 2>/dev/null' 2>/dev/null
if [ "$($S "cat ~/Github/$TP/.ref" 2>/dev/null)" != "$(cat "$TP/.ref")" ]; then
  tar cf - "$TP" | ssh -o BatchMode=yes macmini 'cd ~/Github && rm -rf '"$TP"' && tar xf - 2>/dev/null' 2>/dev/null
fi
have=$($S "ls ~/Github/$M" 2>/dev/null)
for f in "$M"/*.gguf; do
  [ -f "$f" ] || continue
  echo "$have" | grep -qx "$(basename "$f")" || scp -q -o BatchMode=yes "$f" "macmini:Github/$f"
done
[ -n "${1:-}" ] && $S "cd ~/Github/GMLlama && $1" 2>&1 | grep -v '^\*\* '
exit 0
