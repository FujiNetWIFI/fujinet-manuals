#!/usr/bin/env bash
# rooms.sh -- the book's Lobby rooms, POSTed to the bench's Lobby server
# (emu/bench.sh up games). Names, keys and seats as the real Lobby lists them
# for the 5200 (lobby.fujinet.online/view?platform=atari5200, 2026-12-01); the
# clients are the bench copies on the memory card (SD/atari5200/), which talk
# to the bench's own game servers.
set -euo pipefail
cd "$(dirname "$0")/.."
. emu/ports.env
room() {    # game appkey room maxplayers curplayers serverurl file
    curl -sf -X POST "http://127.0.0.1:$LOBBY_PORT/server" -H 'Content-Type: application/json' -d "{
      \"game\": \"$1\", \"appkey\": $2, \"server\": \"$3\", \"region\": \"us\",
      \"serverurl\": \"$6\", \"status\": \"online\", \"maxplayers\": $4, \"curplayers\": $5,
      \"clients\": [{\"platform\": \"atari5200\", \"url\": \"tnfs://SD/atari5200/$7\"},
                    {\"platform\": \"atari\", \"url\": \"tnfs://example/atari\"}]}" > /dev/null
}
H=http://127.0.0.1
room "5 Card Stud" 1 "AI Room - 2 bots" 6 0 "$H:$FCS_PORT/?table=ai2" fcs.a52
room "5 Card Stud" 1 "AI Room - 4 bots" 4 0 "$H:$FCS_PORT/?table=ai4" fcs.a52
room "5 Card Stud" 1 "AI Room - 6 bots" 2 0 "$H:$FCS_PORT/?table=ai6" fcs.a52
room "5 Card Stud" 1 "The Basement" 8 2 "$H:$FCS_PORT/?table=basement" fcs.a52
room "5 Card Stud" 1 "The Den" 8 0 "$H:$FCS_PORT/?table=den" fcs.a52
room "Battleship" 5 "AI - 1 on 1" 4 0 "$H:$BS_PORT/?table=ai1" bs.a52
room "Battleship" 5 "Cape Fuji" 4 1 "$H:$BS_PORT/?table=r1" bs.a52
room "Battleship" 5 "High Seas" 4 0 "$H:$BS_PORT/?table=r2" bs.a52
room "FujiBarrage" 19 "OPEN RANGE" 10 0 "tcp://127.0.0.1:$BAR_PORT/?table=room1" bar.a52
room "FujiBarrage" 19 "BOUNCE HOUSE" 10 0 "tcp://127.0.0.1:$BAR_PORT/?table=room2" bar.a52
room "FujiBarrage" 19 "MAYHEM" 10 3 "tcp://127.0.0.1:$BAR_PORT/?table=room4" bar.a52
room "FujiBlast" 16 "3 BOTS" 4 3 "tcp://127.0.0.1:$FB_PORT/?table=blast3" fb.a52
room "FujiBlast" 16 "1 BOT" 4 1 "tcp://127.0.0.1:$FB_PORT/?table=blast1" fb.a52
room "FujiBlast" 16 "HUMANS ONLY" 4 0 "tcp://127.0.0.1:$FB_PORT/?table=blast4" fb.a52
room "Fujitzee" 3 "AI Room - 2 bots" 6 0 "$H:$FZ_PORT/?table=ai2" fz.a52
room "Fujitzee" 3 "Kitchen Table" 6 2 "$H:$FZ_PORT/?table=kit" fz.a52
room "M.U.L.E." 17 "Planet IRATA" 4 1 "$H:$MULE_PORT/?table=irata" mule.a52
room "RS Football" 42 "RealSports Football Netplay" 2 1 "tcp://127.0.0.1:9/" none.a52
room "Texas Hold'em" 8 "AI Room - 4 bots" 4 0 "$H:$TH_PORT/?table=ai4" th.a52
room "Texas Hold'em" 8 "The Den" 8 3 "$H:$TH_PORT/?table=den" th.a52
curl -sf "http://127.0.0.1:$LOBBY_PORT/view?platform=atari5200" | head -c 300; echo
