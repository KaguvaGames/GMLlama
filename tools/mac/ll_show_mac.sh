#!/bin/bash
# (GMLLAMA_SHOW=talk: no pictures, only the conversation in the log.) Renders the film of the inn on the Mac, after ll_run_mac.sh has built the demo: pictures in the runner's save folder, show/0000.png...
#     GMLLAMA_MODEL=/path/to/model.gguf GMLLAMA_SEED=1 bash tools/mac/ll_show_mac.sh
D=/tmp/gmx_gmllama/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/show"; rm -rf "$S"; rm -f /tmp/gmx_gmllama/show.log
open -n -a "$RT/mac/YoYo Runner.app" --env "GMLLAMA_SHOW=${GMLLAMA_SHOW:-1}" --env "GMLLAMA_MODEL=${GMLLAMA_MODEL:-}" --env "GMLLAMA_SEED=${GMLLAMA_SEED:-1}" \
    --stdout /tmp/gmx_gmllama/show.log --stderr /tmp/gmx_gmllama/show.log --args -game "$D"
sleep 5; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; sleep 1; done
pkill -f "game $D"; grep "film:\|speaker:\|ERROR" /tmp/gmx_gmllama/show.log; echo "film done"
