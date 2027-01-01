#!/bin/bash
# Films the promo clips of the inn on the Mac, after ll_run_mac.sh has built the demo (BUILD_ONLY=1 is enough):
# 1920 x 1080, 60 pictures a second, H.264 crf 16, one clip a run, pictures deleted after each clip.
#     GMLLAMA_MODEL=/path/model.gguf FFMPEG=/path/ffmpeg OUT=/path/clips bash tools/mac/ll_promo_mac.sh 01-inn:1 02-temper:3 ...
# Each argument is clip:seed. TALK=1: no pictures, only the answers (to pick the best seed); they are printed.
# SAY="first line|second line": other things to type in the clip, to try them without building again.
# Without FFMPEG (or one without libx264) the pictures are kept in $OUT/frames/<clip>/ to be encoded elsewhere.
D=/tmp/gmx_gmllama/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/gmllama_promo"
OUT="${OUT:-/tmp/gmx_gmllama/clips}"; FF="${FFMPEG:-}"; mkdir -p "$OUT"
for a in "$@"; do
  clip=${a%%:*}; seed=${a##*:}; [ "$seed" = "$a" ] && seed=1
  rm -rf "$S"; LOG="$OUT/$clip.$seed.log"; rm -f "$LOG"
  open -n -a "$RT/mac/YoYo Runner.app" --env GMLLAMA_SHOW=promo --env "GMLLAMA_CLIP=$clip" --env "GMLLAMA_SEED=$seed" --env "GMLLAMA_TALK=${TALK:-}" \
      --env "GMLLAMA_MODEL=${GMLLAMA_MODEL:-}" --env "GMLLAMA_SAY=${SAY:-}" --stdout "$LOG" --stderr "$LOG" --args -game "$D"
  sleep 5; for i in $(seq 900); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
  pkill -f "game $D"
  grep "film:\|speaker:\|ERROR" "$LOG"
  if [ -z "${TALK:-}" ] && [ -f "$S/0000.png" ] && [ -z "$FF" ]; then
    rm -rf "$OUT/frames/$clip"; mkdir -p "$OUT/frames"; mv "$S" "$OUT/frames/$clip"; echo "$(ls "$OUT/frames/$clip" | wc -l) pictures kept in $OUT/frames/$clip"
  elif [ -z "${TALK:-}" ] && [ -f "$S/0000.png" ]; then
    "$FF" -hide_banner -loglevel error -y -framerate 60 -pattern_type glob -i "$S/*.png" -c:v libx264 -crf 16 -preset slow -pix_fmt yuv420p -movflags +faststart "$OUT/$clip.mp4"
    echo "$(ls "$S" | wc -l) pictures, last $(ls "$S" | tail -1)"
    rm -rf "$S"; ls -la "$OUT/$clip.mp4"
  fi
done
echo "promo done"
