#!/usr/bin/env bash
# pgshoot.sh SCENARIO.steps OUTDIR -- the Programmer's Guide's copy of channelf/tools/
# shoot.sh: the same rig, driven by tools/pgdrive.lua, with the cart's transaction
# trace (FUJINET_DEBUG) always on in mame.log.
#
# Everything runs inside its own user, network and mount namespaces (unshare -rnm): a
# loopback no other program shares, an /etc/hosts of the scenario's own, a fresh copy of
# fujinet-pc with an empty SD card, and MAME with the FujiNet Videocart. Nothing can reach
# the real network, and nothing here can disturb another rig.
#
# The scenario's ';' lines set it up (paths are under channelf/ unless absolute):
#   ; cart FILE           the image the cart serves at power-on (default: CONFIG)
#   ; sd SRC [DEST]       copy a file or folder onto the SD card
#   ; ini SECTION KEY VALUE  a line of fnconfig.ini
#   ; tnfs DIR            serve DIR over TNFS on 16384
#   ; host NAME           NAME resolves to this loopback
#   ; server CMD...       a background server, started from channelf/ before MAME
#   ; env NAME=VALUE      for fujinet-pc, the servers and MAME
#   ; secs N              how long MAME may run (default 180)
# The other lines are tools/pgdrive.lua's steps.
#
# Leaves OUTDIR/drive.log, the shots' .vram and .txt, fujinet.log and mame.log.
# Exit 0 if the steps ran to DONE, 1 otherwise.
#
# Env: MAME (a tree with the FujiNet Videocart grafted and `chf` built; default
# ~/Workspace/mame-chf-manuals), FNPC (a fujinet-pc RS232 dist; default
# ~/Workspace/fnpc-chf-manuals/dist), CHF_CONFIG (the CONFIG image).
set -euo pipefail

PG="$(cd "$(dirname "$0")/.." && pwd)"
CH="$(cd "$PG/.." && pwd)"
MAME="${MAME:-$HOME/Workspace/mame-chf-manuals}"
FNPC="${FNPC:-$HOME/Workspace/fnpc-chf-manuals/dist}"
CHF_CONFIG="${CHF_CONFIG:-$HOME/Workspace/fnpc-chf-manuals/config.bin}"
TNFSD="${TNFSD:-/usr/local/sbin/tnfsd}"

if [ "${1:-}" != "--inside" ]; then
    [ $# -eq 2 ] || { echo "usage: shoot.sh SCENARIO.steps OUTDIR" >&2; exit 2; }
    STEPS="$(realpath "$1")"
    OUTDIR="$(realpath -m "$2")"
    rm -rf "$OUTDIR"; mkdir -p "$OUTDIR"
    WORK="$(mktemp -d "${TMPDIR:-/tmp}/chfshoot.XXXXXX")"
    trap 'rm -rf "$WORK"' EXIT
    export PG CH MAME FNPC CHF_CONFIG TNFSD STEPS OUTDIR WORK
    unshare --map-root-user --net --mount "$0" --inside
    exit $?
fi

# ---- inside the namespaces ----
ip link set lo up
mount --make-rprivate /

abs() { case "$1" in /*) echo "$1" ;; *) echo "$CH/$1" ;; esac; }

CART="$CHF_CONFIG"
SECS=180
HOSTS="127.0.0.1 localhost"
declare -a SERVERS=() INIS=() ENVS=()
TNFSDIR=""

cp -a --reflink=auto "$FNPC" "$WORK/fn"
rm -rf "$WORK/fn/SD"; mkdir -p "$WORK/fn/SD"

while IFS= read -r line; do
    case "$line" in
        ";"*) ;;
        *) continue ;;
    esac
    read -r -a w <<< "${line#;}"
    [ ${#w[@]} -gt 0 ] || continue
    case "${w[0]}" in
        cart)   CART="$(abs "${w[1]}")" ;;
        sd)     src="$(abs "${w[1]}")"
                dest="$WORK/fn/SD/${w[2]:-$(basename "$src")}"
                mkdir -p "$(dirname "$dest")"
                cp -a "$src" "$dest" ;;
        ini)    INIS+=("${w[1]}" "${w[2]}" "${w[*]:3}") ;;
        tnfs)   TNFSDIR="$(abs "${w[*]:1}")" ;;
        host)   HOSTS="$HOSTS ${w[*]:1}" ;;
        server) SERVERS+=("${w[*]:1}") ;;
        env)    ENVS+=("${w[1]}") ;;
        secs)   SECS="${w[1]}" ;;
    esac
done < "$STEPS"

echo "$HOSTS" > "$WORK/hosts"
mount --bind "$WORK/hosts" /etc/hosts

for e in "${ENVS[@]}"; do export "$e"; done

# fnconfig.ini: the BoIP port the cart dials, and the scenario's own lines
python3 -I - "$WORK/fn/fnconfig.ini" "${INIS[@]}" <<'EOF'
import sys
path, rest = sys.argv[1], sys.argv[2:]
lines = open(path, newline="").read().replace("\r\n", "\n").split("\n")
def put(section, key, value):
    global lines
    head = "[%s]" % section
    if head not in lines:
        lines += ["", head]
    i = lines.index(head) + 1
    while i < len(lines) and not lines[i].startswith("["):
        if lines[i].split("=", 1)[0] == key:
            lines[i] = "%s=%s" % (key, value)
            return
        i += 1
    lines.insert(i, "%s=%s" % (key, value))
put("BOIP", "enabled", "1"); put("BOIP", "host", "localhost"); put("BOIP", "port", "9995")
for k in range(0, len(rest), 3):
    put(rest[k], rest[k + 1], rest[k + 2])
open(path, "w").write("\n".join(lines))
EOF

pids=()
# kill each process's children first (run-fujinet's fujinet, a server's python),
# so nothing outlives the run
cleanup() {
    for p in "${pids[@]}"; do
        for c in $(cat "/proc/$p/task/$p/children" 2>/dev/null); do kill "$c" 2>/dev/null || true; done
        kill "$p" 2>/dev/null || true
    done
    wait 2>/dev/null || true
}
trap cleanup EXIT

( cd "$WORK/fn" && exec ./run-fujinet ) > "$OUTDIR/fujinet.log" 2>&1 &   # restarts after RESET
pids+=($!)
if [ -n "$TNFSDIR" ]; then
    cp -a "$TNFSDIR" "$WORK/tnfs"      # a copy: examples write to it
    "$TNFSD" -p 16384 "$WORK/tnfs" > "$OUTDIR/tnfsd.log" 2>&1 &
    pids+=($!)
fi
for s in "${SERVERS[@]}"; do
    ( cd "$CH" && exec bash -c "$s" ) >> "$OUTDIR/servers.log" 2>&1 &
    pids+=($!)
done

# fujinet-pc takes one BoIP client; wait until it listens
for _ in $(seq 100); do
    ss -ltn 2>/dev/null | grep -q ":9995 " && break
    sleep 0.1
done
sleep 0.5

mkdir -p "$PG/build"
[ -f "$PG/build/font.lua" ] || python3 "$CH/tools/mkfontlua.py" \
    "$PG/listings/font.inc" "$PG/build/font.lua" > /dev/null

set +e
( cd "$MAME" && STEPS="$STEPS" OUT="$OUTDIR" CHF_FONT="$PG/build/font.lua" FUJINET_DEBUG=1 \
    FUJINET_TCP=127.0.0.1:9995 ./chf channelf -bios sl31253 -cartslot fujinet \
    -cart "$CART" -video none -sound none -nothrottle -skip_gameinfo \
    -seconds_to_run "$SECS" -autoboot_script "$PG/tools/pgdrive.lua" ) \
    > "$OUTDIR/mame.log" 2>&1
set -e
# what the run left behind, for side-effect checks (tools/refrun.py)
cp -a "$WORK/fn/SD" "$OUTDIR/sd" 2>/dev/null || true
[ -d "$WORK/tnfs" ] && cp -a "$WORK/tnfs" "$OUTDIR/tnfs"
cp "$WORK/fn/fnconfig.ini" "$OUTDIR/fnconfig.ini" 2>/dev/null || true
grep -q "^DONE$" "$OUTDIR/drive.log" 2>/dev/null
