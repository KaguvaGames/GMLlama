#!/bin/bash
# Builds GMLlama.dll on the Windows PC, brings it here, then runs the demo's autotest there and its screenshots back to _dl/.
cd "$(dirname "$0")/.."
bash tools/sync_win.sh ll_build.ps1 | grep -iE "error|warning|FAILED|GMLlama.dll "
scp -q windowspc:C:/gmx/gmllama/GMLlama/source/GMLlama_gml/extensions/GMLlama/GMLlama.dll source/GMLlama_gml/extensions/GMLlama/ 2>/dev/null
bash tools/sync_win.sh ll_task.ps1 > _dl/win.log 2>&1
timeout 60 scp -q 'windowspc:C:/gmx/gmllama/work/out/gmllama_autotest_*' _dl/ 2>/dev/null
grep -v "^PASS\|^SUM" _dl/win.log
