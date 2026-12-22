#!/bin/bash
# Copies the repo (without build outputs) to the Windows PC (C:\gmx\gmllama\GMLlama). llama.cpp (third_party/llama, from
# tools/fetch_llama.sh) is sent only when the PC doesn't have this version yet.
# Usage: tools/sync_win.sh [script under tools/windows to run there, e.g. ll_build.ps1 or ll_task.ps1]
set -e
cd "$(dirname "$0")/../.."
TP=GMLlama/source/GMLlama_gml/extensions/GMLlama/source/third_party/llama
TAR="$(cygpath -u "${TMP:-/tmp}")/gmllama_sync.tar"
tar cf "$TAR" --exclude=out --exclude=_dl --exclude='*.zip' --exclude='*.dylib' --exclude='*.so' --exclude=extra --exclude='*.dll' --exclude='*.gguf' --exclude=iOSSourceFromMac --exclude="$TP" GMLlama
ssh windowspc 'if not exist C:\gmx\gmllama mkdir C:\gmx\gmllama' >/dev/null 2>&1
scp -q "$TAR" windowspc:C:/gmx/gmllama/gmllama.tar
ssh windowspc 'cd C:\gmx\gmllama && tar xf gmllama.tar' 2>/dev/null
REF=$(cat "$TP/.ref")
if [ "$(ssh windowspc "type C:\\gmx\\gmllama\\$(echo $TP | tr / '\\\\')\\.ref" 2>/dev/null | tr -d '\r\n ')" != "$REF" ]; then
  tar cf "$TAR" "$TP"
  scp -q "$TAR" windowspc:C:/gmx/gmllama/gmllama_tp.tar
  ssh windowspc 'cd C:\gmx\gmllama && tar xf gmllama_tp.tar && del gmllama_tp.tar' 2>/dev/null
fi
rm -f "$TAR"
# the models (tools/fetch_models.sh), once
M=GMLlama/source/GMLlama_gml/datafiles/llama/models
have=$(ssh windowspc "dir /b C:\\gmx\\gmllama\\$(echo $M | tr / '\\\\')" 2>/dev/null | tr -d '\r')
for f in "$M"/*.gguf; do
  [ -f "$f" ] || continue
  echo "$have" | grep -qx "$(basename "$f")" || scp -q "$f" "windowspc:C:/gmx/gmllama/$f"
done
[ -n "${1:-}" ] && ssh windowspc "powershell -NoProfile -ExecutionPolicy Bypass -File C:\gmx\gmllama\GMLlama\tools\windows\\$1" 2>/dev/null \
  | grep -v '^\*\*\*\*\|^Windows PowerShell\|^Start time\|^Username\|^RunAs\|^Configuration\|^Machine\|^Host Application\|^Process ID\|^PS\|^BuildVersion\|^CLRVersion\|^WSManStack\|^SerializationVersion\|^Transcript\|^End time'
exit 0
