#!/bin/bash
# Renders the showcase's film on the Mac, after rc_run_mac.sh has built it: pictures in the runner's save folder, gmrecast_show/0000.png...
# (QUICK=1, the default) or 0000.raw... (QUICK=)
#     bash tools/mac/rc_show_mac.sh bridge|mesh|crates|shapes|sheep|chase|town
D=/tmp/gmx_gmrecast/bin/game.ios; RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1); L=/tmp/gmx_gmrecast/show.log
S="$HOME/Library/Application Support/com.yoyogames.macyoyorunner/gmrecast_show"; rm -rf "$S"; rm -f "$L"
open -n -a "$RT/mac/YoYo Runner.app" --stdout "$L" --stderr "$L" --env GMRECAST_SHOW=${1:-bridge} --env GMRECAST_QUICK=${QUICK-1} --args -game "$D"
sleep 4; for i in $(seq 1500); do pgrep -f "game $D" >/dev/null || break; grep -q "ERROR in action" "$L" && break; sleep 1; done
grep -A9 "ERROR in action" "$L" | head -12; pkill -f "game $D"; echo "film done"
