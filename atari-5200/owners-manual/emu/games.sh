#!/usr/bin/env bash
# games.sh -- the FujiNet games' screens, each game walked by emu/walk.lua
# (waiting for the game's own words before each key) against the book's local
# server for it (emu/bench.sh up games). The images are bench copies of the
# published ones with the server address pointed at localhost
# (tools/patchurl.py); nothing else differs. Snapshots are scaled 3x into
# images/screens/<name>.png.
#
#   emu/games.sh             all
#   emu/games.sh fcs-table ...
set -uo pipefail
cd "$(dirname "$0")/.."
. emu/ports.env
HB=../programmers-handbook
W=$HOME/Workspace
KEYS=$FNPC_DIR/SD/FujiNet
mkdir -p build/games build/tour images/screens

patch() {   # name, source image, public address, local address [all]
    [ build/games/$1.a52 -nt "$2" ] || python3 tools/patchurl.py "$2" build/games/$1.a52 "$3" "$4" ${5:-}
}
# the published images (emu/pub.sh fetches them from apps.irata.online)
P=build/pub
patch fcs $P/fcs.a52 https://5card.carr-designs.com/ http://127.0.0.1:$FCS_PORT/
patch th $P/th.a52 https://th.carr-designs.com/ http://127.0.0.1:$TH_PORT/
patch bs $P/bs.a52 https://battleship.carr-designs.com/ http://127.0.0.1:$BS_PORT/
patch fz $P/fz.a52 https://fujitzee.carr-designs.com/ http://127.0.0.1:$FZ_PORT/
# Fujirkle is not published: the port's own build
patch fk $W/fk-5200/r2r/atari5200/fujirkle.bin https://fujirkle.carr-designs.com/ http://127.0.0.1:$FK_PORT/
patch lobby $P/lobby.a52 N:https://lobby.fujinet.online/games N:http://127.0.0.1:$LOBBY_PORT/games
patch fb $P/fujiblst.a52 fujinet.online:9910 127.0.0.1:$FB_PORT
patch bar $P/barrage.a52 fujinet.online:9913 127.0.0.1:$BAR_PORT all
patch mule $P/mule.a52 http://fujinet.online:9900/ http://127.0.0.1:$MULE_PORT/

# the player's name, kept by FujiNet for every game (none: the game asks);
# no saved table, so each game starts at its own table list
setname() {
    rm -f "$KEYS"/0001010?.key "$KEYS"/0001010a.key "$KEYS"/00010100.key
    if [ -n "$1" ]; then printf '%s' "$1" > "$KEYS/00010100.key"; fi
}

# g NAME GAME STEPS WANT
g() {
    local name=$1 game=$2 base rows=26 srv=${2}server
    case $game in
        fcs|fz|fk) base=0x3000 ;;
        th|bs) base=0x3400 ;;
        lobby) base=0x3C00; rows=24; srv=lobbyserver ;;
        fb) base=0x1800; rows=25; srv=fujiblastd ;;
        bar) base=${STAT:-0x1010}; rows=$([ -n "${STAT:-}" ] && echo 3 || echo 24); srv=barraged ;;
        mule) base=0x3400; rows=24; srv=muleserver ;;
    esac
    want "$name" || return 0
    echo "== $name"
    rm -f "$KEYS"/0001010[1-9a-f].key "$KEYS"/000101[1-9]?.key  # no saved table: start at the list
    emu/bench.sh restart $srv >/dev/null   # and fresh tables
    [ $game = lobby ] && emu/rooms.sh >/dev/null
    env SNAP="$name" SCRIPT=walk IMG="build/games/$game.a52" A52_SCREEN=$base A52_ROWS=$rows \
        A52_GLYPHS=$([ $game = bs ] && echo bs) \
        STEPS="$3" WANT="$4" THROTTLE=1 SECS=300 emu/run.sh > "build/tour/$name.log" 2>&1
    grep -v '^$' "build/tour/$name.log" | grep -v '^fujinet:\|^Average' | tail -28
    if ! grep -q 'VERDICT PASS' "build/tour/$name.log"; then
        echo "games: $name FAILED" >&2; FAIL=1; return
    fi
    python3 $HB/tools/pngscale.py "$(ls build/snap/$name/a5200/*.png | sort | tail -1)" \
        "images/screens/$name.png" 3 >/dev/null
}
want() { [ ${#ONLY[@]} -eq 0 ] || [[ " ${ONLY[*]} " == *" $1 "* ]]; }
ONLY=("$@")
FAIL=0

anyof() { for n in "$@"; do want "$n" && return 0; done; return 1; }

# 5 Card Stud: the name screen, the tables, a hand, the table menu
if anyof fcs-name; then setname ""; g fcs-name fcs "wait=ENTER YOUR NAME;pause=0.5;shot" "ENTER YOUR NAME"; fi
setname ALEX
g fcs-tables fcs "wait=CHOOSE A TABLE;pause=0.5;shot" "CHOOSE A TABLE TO JOIN|THE BASEMENT"
T5="wait=CHOOSE A TABLE;pause=0.5;down;down;fire;wait=FOLD"
g fcs-table fcs "$T5;pause=0.4;shot" "FOLD|YOU"
g fcs-menu fcs "$T5;pause=1;top;wait=QUIT TABLE;pause=0.4;shot" "QUIT TABLE|HOW TO PLAY"

# Texas Hold'em: the tables, a hand after the flop ("-" draws as "}" here)
g th-tables th "wait=CHOOSE A TABLE;pause=0.5;shot" "CHOOSE A TABLE TO JOIN|THE BASEMENT"
g th-table th "wait=CHOOSE A TABLE;pause=0.5;down;down;fire;wait=FOLD;pause=1;fire;gone=FOLD;wait=FOLD;pause=0.6;shot" "FOLD|YOU"

# Battleship: the games, placing ships, the battle
g bs-tables bs "wait=CHOOSE A GAME TO JOIN;pause=0.5;shot" "CHOOSE A GAME TO JOIN|AI"
BJ="wait=CHOOSE A GAME TO JOIN;pause=0.8;down;down;down;down;fire;wait=WHEN READY;pause=0.5;fire;wait=PLACE YOUR"
g bs-place bs "$BJ;pause=1;fire;pause=2;fire;pause=2;shot" "PLACE YOUR"
g bs-battle bs "$BJ;pause=1;fire;pause=2;fire;pause=2;fire;pause=2;fire;pause=2;fire;gone=PLACE YOUR;pause=6;fire;pause=8;shot" ""

# Fujitzee: the games, the ready room, a turn
g fz-tables fz "wait=choose a game;pause=0.5;shot" "choose a game to join|ai room - 2 bots"
FZJ="wait=choose a game;pause=0.5;down;fire;wait=press fire to toggle"
g fz-ready fz "$FZJ;pause=0.5;shot" "ready up"
g fz-play fz "$FZJ;pause=0.5;fire;wait=your turn;pause=1;fire;pause=3;shot" "your turn"

# Fujirkle: the games, a turn
g fk-tables fk "wait=choose a game;pause=0.5;shot" "choose a game to join"
g fk-play fk "wait=choose a game;pause=0.5;down;fire;wait=press fire to toggle;pause=0.5;fire;wait=your turn;pause=1;fire;pause=3;shot" "your turn"
# The Game Lobby: the bench's rooms (emu/rooms.sh) list the bench copies,
# which it finds on the memory card in atari5200/ while these run
if anyof lobby-name lobby-games lobby-tables lobby-joined; then
    mkdir -p "$FNPC_DIR/SD/atari5200"
    cp build/games/{fcs,th,bs,fz,fb,bar,mule}.a52 "$FNPC_DIR/SD/atari5200/"
    setname ""
    g lobby-name lobby "wait=Enter your username;pause=0.4;fire;pause=0.2;down;down;down;down;down;down;down;down;down;down;down;pause=0.3;shot" "Enter your username:|[AL"
    setname ALEX
    g lobby-games lobby "wait=PLAYERS ONLINE;pause=0.6;shot" "PLAYERS ONLINE|FujiBlast|START refresh"
    LT="wait=PLAYERS ONLINE;pause=0.6;down;down;down;pause=0.3;fire;wait=back to games"
    g lobby-tables lobby "$LT;pause=0.6;shot" "FujiBlast|3 BOTS|back to games"
    # the hand-over (too quick from the bench's card to catch the Loading
    # line): the game's screen is elsewhere, so only the time
    g lobby-joined lobby "$LT;pause=0.6;down;down;pause=0.3;fire;pause=20;shot" ""
    rm -rf "$FNPC_DIR/SD/atari5200"
fi

# FujiBlast: the rooms, a waiting room, the maze, the end of a round
setname ALEX
g fb-rooms fb "wait=PRESS FIRE;pause=0.5;fire;wait=PICK A ROOM;pause=0.5;shot" "PICK A ROOM"
FB="wait=PRESS FIRE;pause=0.5;fire;wait=PICK A ROOM;pause=0.5;down;down;pause=0.3;fire;wait=ROUNDS"
g fb-room fb "$FB;pause=1;shot" "ROUNDS"
g fb-arena fb "$FB;pause=1;fire;gone=ROUNDS;pause=22;shot" ""
WAIT_MAX=240 g fb-results fb "$FB;pause=1;fire;gone=ROUNDS;wait=NEXT ROUND IN;pause=0.5;shot" "NEXT ROUND IN"

# FujiBarrage: the rooms, the waiting room, the shop, the field
BR="wait=PRESS FIRE;pause=0.5;fire;wait=PICK A ROOM;pause=0.5;fire;wait=FIRE STARTS"
g bar-rooms bar "wait=PRESS FIRE;pause=0.5;fire;wait=PICK A ROOM;pause=0.5;shot" "PICK A ROOM|OPEN RANGE"
g bar-wait bar "$BR;pause=1;shot" "FIRE STARTS"
g bar-shop bar "$BR;pause=1;fire;wait=FIRE BUYS;pause=1;down;down;pause=0.5;shot" "FIRE BUYS"
g bar-aims bar "$BR;pause=1;fire;wait=FIRE BUYS;pause=1;start;gone=FIRE BUYS;pause=14;shot" ""
# the field's text: three status rows at $2A50 (so the menus are walked by
# the clock): your turn
BT="pause=4;fire;pause=5;fire;pause=5;fire;pause=5;start"
STAT=0x2A50 WAIT_MAX=240 g bar-field bar "$BT;wait=YOUR TURN;pause=1.5;shot" "YOUR TURN"
exit $FAIL
