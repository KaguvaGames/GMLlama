#!/bin/bash
# Builds the GMLlama demo for macOS with Igor (VM) and runs its autotest in the logged-in desktop session.
#     bash tools/mac/ll_run_mac.sh [work folder]
# Builds libGMLlama.dylib first (ll_dylib.sh), unless SKIP_DYLIB is set. BUILD_ONLY=1: no autotest run.
# Igor then makes and signs the .app, which fails over SSH (the keychain is locked), but the game data
# (assets/game.ios + the extension and included files) is done by then and the runner only needs that.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmx_gmllama}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
YYP="$ROOT/source/GMLlama_gml/GMLlama.yyp"
EXT="$ROOT/source/GMLlama_gml/extensions/GMLlama/source"
BIN="$WORK/bin"; OUT="$WORK/out"
mkdir -p "$WORK" "$OUT"; rm -rf "$BIN" "$WORK/cache" "$WORK/temp"; rm -f "$OUT"/*; mkdir -p "$BIN"

if [ "${SKIP_DYLIB:-}" = "" ]; then echo "== dylib"; bash "$ROOT/tools/mac/ll_dylib.sh" || exit 1; fi

echo "== igor ($(basename "$RT"))"
(cd "$WORK" && "$IGOR" -j=8 "--project=$YYP" --config=Default "--rp=$RT" "--uf=$UF" "--cache=$WORK/cache" "--temp=$WORK/temp" \
    "--of=$BIN/game.ios" "--tf=$BIN/game.zip" -r=VM -- mac PackageZip > "$OUT/igor.log" 2>&1)
DATA="$BIN/assets/game.ios"
if [ ! -f "$DATA" ]; then echo "COMPILE FAILED"; grep -E "Error|error" "$OUT/igor.log" | head -20; tail -15 "$OUT/igor.log"; exit 1; fi
# Igor goes on after a compile error and leaves out what it didn't understand
if grep -q "Error : gml" "$OUT/igor.log"; then echo "COMPILE ERRORS"; grep "Error : gml" "$OUT/igor.log" | sort -u | head -20; exit 1; fi
echo "build ok"
# the runner looks for the extension and the included files beside its data file (Igor puts them in bin/, lower-case)
cp "$BIN/assets/game.ios" "$BIN/game.ios"; DATA="$BIN/game.ios"
ls "$BIN" | grep -E "dylib|gguf" | tr '\n' ' '; echo

if [ "${BUILD_ONLY:-}" != "" ]; then exit 0; fi
echo "== run"
SAVE="$HOME/Library/Application Support/com.yoyogames.macyoyorunner"
rm -f "$SAVE"/gmllama_autotest_*
open -n -a "$RT/mac/YoYo Runner.app" --stdout "$OUT/runner.log" --stderr "$OUT/runner.log" --args -game "$DATA" -autotest
sleep 3
SECS=0
while pgrep -f "game $DATA" > /dev/null && [ $SECS -lt 1200 ]; do sleep 1; SECS=$((SECS + 1)); done
if pgrep -f "game $DATA" > /dev/null; then pkill -f "game $DATA"; echo "TIMED OUT"; fi
cp "$SAVE"/gmllama_autotest_* "$OUT"/ 2>/dev/null
if [ -f "$OUT/gmllama_autotest_log.txt" ]; then cat "$OUT/gmllama_autotest_log.txt"; else echo "NO gmllama_autotest_log.txt (is someone logged in at the Mac?)"; fi
echo "output: $OUT"
