#!/usr/bin/env bash
# bench.sh up|down [games] -- the owner's manual's own fujinet-pc (emu/ports.env)
# and, with "games", the five FujiNet game servers built from
# FujiNetWIFI/servers (origin/main of ~/Workspace/servers, archived into
# build/servers, so the checkout itself is never touched), the Game Lobby's
# server (fujinet-lobby), FujiBlast's, FujiBarrage's and M.U.L.E.'s, each
# from its repo's origin/main the same way, all on localhost.
# Never the public servers. Pidfiles and logs go in build/run.
set -euo pipefail
cd "$(dirname "$0")/.."
BOOK=$PWD
. emu/ports.env
RUN=$BOOK/build/run
SRV=$HOME/Workspace/servers
GS=$BOOK/build/servers/fujinet-game-system
if [ ! -d "$GS" ]; then
    mkdir -p "$BOOK/build/servers"
    git -C "$SRV" archive origin/main fujinet-game-system | tar -x -C "$BOOK/build/servers"
    git -C "$SRV" rev-parse --short origin/main > "$BOOK/build/servers/REV"
fi
mkdir -p "$RUN/bin"

# a repo's origin/main, archived into build/<dir> once
arch() {    # dir, repo, paths...
    local d=$BOOK/build/$1 repo=$HOME/Workspace/$2; shift 2
    [ -d "$d" ] && return
    mkdir -p "$d"
    git -C "$repo" archive origin/main "$@" | tar -x -C "$d"
    git -C "$repo" rev-parse --short origin/main > "$d/REV"
}
alive() { [ -f "$RUN/$1.pid" ] && kill -0 "$(cat "$RUN/$1.pid")" 2>/dev/null; }
start() {   # name, dir, command...
    local name=$1 dir=$2; shift 2
    if alive "$name"; then echo "bench: $name already running"; return; fi
    (cd "$dir" && exec setsid "$@" > "$RUN/$name.log" 2>&1 < /dev/null) &
    echo $! > "$RUN/$name.pid"
    echo "bench: $name pid $(cat "$RUN/$name.pid")"
}
free() {    # refuse a port someone else holds
    for p in "$@"; do
        if [ -n "$(ss -ltnH "sport = :$p")" ]; then
            echo "bench: port $p is taken" >&2; exit 1
        fi
    done
}
server() {  # name, source dir, port
    local name=$1 src=$2 port=$3
    [ -x "$RUN/bin/$name" ] || (cd "$src" && go build -o "$RUN/bin/$name" .)
    alive "$name" || free "$port"
    start "$name" "$src" env -u GO_PROD PORT="$port" "$RUN/bin/$name"
}

lobby() {
    arch lobby fujinet-lobby server
    local src=$BOOK/build/lobby/server
    [ -x "$RUN/bin/lobbyserver" ] || (cd "$src" && go build -o "$RUN/bin/lobbyserver" .)
    alive lobbyserver && return
    free "$LOBBY_PORT"
    mkdir -p "$RUN/lobbydb/db"
    rm -f "$RUN/lobbydb/db/lobby.sqlite3"
    sqlite3 "$RUN/lobbydb/db/lobby.sqlite3" < "$src/lobby_schema.sql"
    start lobbyserver "$RUN/lobbydb" "$RUN/bin/lobbyserver" -srvaddr "127.0.0.1:$LOBBY_PORT"
}
fujiblast() {
    arch fujiblast fujinet-fujiblast server
    local src=$BOOK/build/fujiblast/server
    [ -x "$RUN/bin/fujiblastd" ] || (cd "$src" && go build -o "$RUN/bin/fujiblastd" ./cmd/fujiblastd)
    alive fujiblastd && return
    free "$FB_PORT"
    start fujiblastd "$src" env -u FUJIBLAST_LOBBY "$RUN/bin/fujiblastd" -stream "127.0.0.1:$FB_PORT"
}
barrage() {
    arch fujibarrage fujinet-fujibarrage server
    local src=$BOOK/build/fujibarrage/server
    [ -x "$RUN/bin/barraged" ] || (cd "$src" && go build -o "$RUN/bin/barraged" ./cmd/barraged)
    alive barraged && return
    free "$BAR_PORT"
    start barraged "$src" env -u BARRAGE_LOBBY "$RUN/bin/barraged" -stream "127.0.0.1:$BAR_PORT"
}
mule() {
    arch mule fujinet-multiplayer-mule go.mod go.sum cmd internal web
    local src=$BOOK/build/mule
    [ -x "$RUN/bin/muleserver" ] || (cd "$src" && go build -o "$RUN/bin/muleserver" ./cmd/muleserver)
    alive muleserver && return
    free "$MULE_PORT" "$MULE_STREAM"
    start muleserver "$src" env -u GO_PROD -u MULE_LOBBY PORT="$MULE_PORT" \
        MULE_STREAM_ADDR="127.0.0.1:$MULE_STREAM" "$RUN/bin/muleserver" -web "$src/web"
}

case "${1:-}" in
up)
    if ! alive fnpc; then
        free "$BOIP_PORT" "$WEB_PORT"
        # every tour starts from the book's own settings: the three stock
        # hosts, a clean memory card
        cp "$FNPC_DIR/fnconfig.book.ini" "$FNPC_DIR/fnconfig.ini"
        find "$FNPC_DIR/SD" -maxdepth 1 -type f -delete
    fi
    start fnpc "$FNPC_DIR" ./run-fujinet -u "http://127.0.0.1:$WEB_PORT" -c fnconfig.ini -s SD
    if [ "${2:-}" = games ]; then
        server fcsserver "$GS/5cardstud/server" "$FCS_PORT"
        server thserver "$GS/texasholdem/server" "$TH_PORT"
        server bsserver "$GS/battleship" "$BS_PORT"
        server fzserver "$GS/fujitzee/server" "$FZ_PORT"
        server fkserver "$GS/fujirkle/server" "$FK_PORT"
        lobby; fujiblast; barrage; mule
    fi
    for _ in $(seq 50); do
        [ -n "$(ss -ltnH "sport = :$BOIP_PORT")" ] && break
        sleep 0.2
    done
    [ -n "$(ss -ltnH "sport = :$BOIP_PORT")" ] || { echo "bench: fujinet-pc never listened on $BOIP_PORT" >&2; exit 1; }
    echo "bench: up (BoIP $BOIP_PORT, web $WEB_PORT)" ;;
down)
    for f in "$RUN"/*.pid; do
        [ -e "$f" ] || continue
        kill -- -"$(cat "$f")" 2>/dev/null || kill "$(cat "$f")" 2>/dev/null || true
        rm -f "$f"
    done
    echo "bench: down" ;;
restart)    # one game server, with fresh tables
    f="$RUN/$2.pid"
    [ -f "$f" ] && { kill -- -"$(cat "$f")" 2>/dev/null || kill "$(cat "$f")" 2>/dev/null; rm -f "$f"; sleep 1; }
    case $2 in
        fcsserver) server fcsserver "$GS/5cardstud/server" "$FCS_PORT" ;;
        thserver) server thserver "$GS/texasholdem/server" "$TH_PORT" ;;
        bsserver) server bsserver "$GS/battleship" "$BS_PORT" ;;
        fzserver) server fzserver "$GS/fujitzee/server" "$FZ_PORT" ;;
        fkserver) server fkserver "$GS/fujirkle/server" "$FK_PORT" ;;
        lobbyserver) lobby ;;
        fujiblastd) fujiblast ;;
        barraged) barrage ;;
        muleserver) mule ;;
    esac
    sleep 1 ;;
*)  echo "usage: emu/bench.sh up|down [games] | restart <server>" >&2; exit 2 ;;
esac
