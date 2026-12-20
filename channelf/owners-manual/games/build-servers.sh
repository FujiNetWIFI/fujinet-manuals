#!/usr/bin/env bash
# build-servers.sh -- the games' servers, built from their sources at the pins below, into
# ~/Workspace/fnpc-chf-manuals/servers/bin (SRV). Nothing here reaches a live server.
#
#   FujiNetWIFI/servers            3d20393  fujinet-game-system/{5cardstud/server, battleship,
#                                           fujitzee/server, texasholdem/server}
#   FujiNetWIFI/fujinet-fujibarrage a2dfd95 server/cmd/barraged
#   FujiNetWIFI/fujinet-fujiblast   d24a653 server/cmd/fujiblastd
#   FujiNetWIFI/fujinet-multiplayer-mule 0afd3fa cmd/muleserver
set -euo pipefail
SRV="${SRV:-$HOME/Workspace/fnpc-chf-manuals/servers}"
WS="${WS:-$HOME/Workspace}"
mkdir -p "$SRV/src" "$SRV/bin"
cd "$SRV/src"
if [ ! -d fujinet-game-system ]; then
    git -C "$WS/servers" archive 3d20393 fujinet-game-system | tar -x
fi
[ -d barrage ] || { mkdir barrage; git -C "$WS/fujinet-fujibarrage" archive a2dfd95 server | tar -x -C barrage; }
[ -d blast ] || { mkdir blast; git -C "$WS/fujinet-fujiblast" archive d24a653 server | tar -x -C blast; }
[ -d mule ] || { mkdir mule; git -C "$WS/fujinet-multiplayer-mule" archive 0afd3fa | tar -x -C mule; }
b() { [ -x "$SRV/bin/$1" ] || (cd "$2" && go build -o "$SRV/bin/$1" "$3"); echo "$1"; }
b fcs fujinet-game-system/5cardstud/server .
b bs fujinet-game-system/battleship .
b fz fujinet-game-system/fujitzee/server .
b th fujinet-game-system/texasholdem/server .
b barraged barrage/server ./cmd/barraged
b fujiblastd blast/server ./cmd/fujiblastd
b muleserver mule ./cmd/muleserver
