#!/usr/bin/env bash
# mule.sh -- M.U.L.E.'s month screens: the game's own offline test-mode
# scenes (fujinet-multiplayer-mule screenshots/scenes/*.scen, a 5200 version
# where there is one) run on the published image by the game's a52sim in
# MAME, with no network. Snapshots are scaled 3x into images/screens/mule-*.
set -euo pipefail
cd "$(dirname "$0")/.."
BOOK=$PWD
M=$HOME/Workspace/fujinet-multiplayer-mule
OUT=$BOOK/build/mule-scenes
mkdir -p "$OUT"
cmp -s build/pub/mule.a52 "$M/clients/mekkogx/r2r/atari5200/mule.a52" ||
    { echo "mule.sh: the local build is not the published image (emu/pub.sh, then make atari5200 there)" >&2; exit 1; }
S=$M/screenshots/scenes
for pair in 02-lobby:lobby 05-land-grant:land-grant 08-develop-town:develop-town \
            09-develop-map:develop-map 15-trading:trading; do
    n=${pair%%:*}
    s=$S/$n.scen
    [ -f "$S/atari5200/$n.scen" ] && s=$S/atari5200/$n.scen
    mkdir -p "$OUT/$n"
    (cd "$M/clients/mekkogx" && timeout 300 python3 tools/a52sim/a52sim.py \
        r2r/atari5200/mule.a52 build/mule-a52.map "$s" "$OUT/$n" > "$OUT/$n/log" 2>&1)
    python3 tools/pngscale.py "$OUT/$n/$n.png" "images/screens/mule-${pair#*:}.png" 3 >/dev/null
    echo "mule-${pair#*:}"
done
