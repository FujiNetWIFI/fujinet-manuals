#!/usr/bin/env bash
# rig.sh RUN -- one of the book's runs (runs/RUN.steps): OS-65D with FujiNet BASIC
# booted from the card in MAME's Challenger 1P (c1pfn), on a private fujinet-pc, with
# every server the book's examples name standing in on 127.0.0.1, in a network and
# mount namespace of its own: icanhazip.com, ip-api.com and httpbin.org (tools/bookd.py
# on port 80), and MYHOST, the reader's own (TNFS on 16384, FTP on 21, from tnfs/).
# Nothing outside is reachable, so nothing the book shows came from a live service.
#
# The steps are fujinet-osi's tests/c1pbasic.lua's (wait, cmd, line, must, shot...),
# plus, read here first:
#   include FILE        runs/FILE's steps
#   program NAME        type programs/NAME.bas, a line at a time
#   typecase TEXT       type TEXT (\r is RETURN) with its lower case kept
#   shot NAME           screens/NAME.bin: video RAM and $D800, for osiscreen()
# Header lines:
#   ; timeout SECS      wall clock for the run (default 300)
#   ; tcp PORT TEXT     call 127.0.0.1:PORT until it answers, send TEXT, keep the answer
#   ; paper NAME        keep what the printer printed as screens/NAME.txt
#   ; after COMMAND     a shell check in the run's folder once MAME is done
#   ; prefs N           the card's saved screen settings (CONFIG's): 1 = 48x12
#   ; drivea DISK       what drive A holds (default fujinet), read-write:
#   ; driveb DISK       ... and drive B (default none). DISK is fujinet (the FujiNet
#                       BASIC disk), stock (OS-65D V3.3's tutorial disk five, from
#                       FNOSI's refs/), or RUN/FILE, a disk a run before left
#
#   FNOSI   fujinet-osi's osi-65d-with-fujinet-basic, built (make)
#   OSIC1P  fujinet-firmware's pico/osic1p (fnmount.py)
#   MAME, ROMS, FNPC as for FNOSI's tests/rig.sh
set -euo pipefail
BOOK=$(cd "$(dirname "$0")/.." && pwd)
NAME=${1:?usage: rig.sh RUN}
FNOSI=${FNOSI:-$HOME/Workspace/fujinet-osi/osi-65d-with-fujinet-basic}
OSIC1P=${OSIC1P:-$HOME/Workspace/fn-osic1p/pico/osic1p}
MAME=${MAME:-$HOME/Workspace/mame-osi}
ROMS=${ROMS:-$HOME/Workspace/mame/roms}
FNPC=${FNPC:-$HOME/Workspace/fnpc-osic1p}
DISK=$FNOSI/build/os65d33-fujinet.65d
SCEN=$BOOK/runs/$NAME.steps
[ -f "$SCEN" ] || { echo "rig.sh: no $SCEN" >&2; exit 2; }
[ -f "$DISK" ] || { echo "rig.sh: no $DISK (make in $FNOSI)" >&2; exit 2; }

TIMEOUT=300; TCPPORT=; TCPTEXT=; PAPER=; PREFS=; AFTER=(); DRIVEA=fujinet; DRIVEB=
while read -r semi key rest; do
    [ "$semi" = ";" ] || continue
    case $key in
    timeout) TIMEOUT=$rest ;;
    tcp) TCPPORT=${rest%% *}; TCPTEXT=${rest#* } ;;
    paper) PAPER=$rest ;;
    after) AFTER+=("$rest") ;;
    prefs) PREFS=$rest ;;
    drivea) DRIVEA=$rest ;;
    driveb) DRIVEB=$rest ;;
    esac
done < "$SCEN"

OUT=$BOOK/build/runs/$NAME
rm -rf "$OUT"
mkdir -p "$OUT/fn/SD/run" "$OUT/tnfs" "$OUT/cfg" "$OUT/nvram" "$BOOK/screens"
cp "$FNPC/fnconfig.ini" "$OUT/fn/"
ln -s "$FNPC/data" "$OUT/fn/data"
disk_of() {
    case $1 in
    fujinet) echo "$DISK" ;;
    stock) echo "$FNOSI/refs/c1-os65d.65d" ;;
    *) echo "$BOOK/build/runs/$1" ;;
    esac
}
MOUNTS="0=/run/a.65d:rw"
SRC_A=$(disk_of "$DRIVEA"); [ -f "$SRC_A" ] || { echo "rig.sh: no $SRC_A" >&2; exit 2; }
if [ -n "$DRIVEB" ]; then
    SRC_B=$(disk_of "$DRIVEB"); [ -f "$SRC_B" ] || { echo "rig.sh: no $SRC_B" >&2; exit 2; }
    MOUNTS="$MOUNTS 1=/run/b.65d:rw"
fi
cp "$SRC_A" "$OUT/fn/SD/run/a.65d"
if [ -n "$DRIVEB" ]; then cp "$SRC_B" "$OUT/fn/SD/run/b.65d"; fi
cp -r "$BOOK/tnfs/." "$OUT/tnfs/"
if [ -n "$PREFS" ]; then       # the card's settings, as MAME keeps them in nvram
    mkdir -p "$OUT/nvram/c1pfn"
    printf "$(printf '\\x0f\\x%02x' "$PREFS")" > "$OUT/nvram/c1pfn/fujinet"
fi
printf '127.0.0.1 localhost\n127.0.0.1 icanhazip.com ip-api.com httpbin.org myhost\n' \
    > "$OUT/hosts"
printf 'hosts: files\n' > "$OUT/nsswitch.conf"

# The steps: the card's switches, then the run's, with include, program and shot read
STEPS=$OUT/steps
{
    echo 'config :fujinet:SWITCHES "FujiNet 24K RAM" 1'
    echo 'config :fujinet:SWITCHES "FujiNet floppy" 2'
    echo 'config :CLOCK "CPU clock" 0'
    python3 -I - "$SCEN" "$BOOK" <<'PY'
import os
import sys
scen, book = sys.argv[1], sys.argv[2]


def quoted(run):
    """A type step whose spaces at either end survive (c1pbasic trims bare text)."""
    return 'type "' + run.replace("\r", "\\r") + '"'


def typed(text):
    """Type steps for text, SHIFT LOCK up for each run of lower case (the C1P types
    capitals with it down), the keys all in before each press of it."""
    caps = True
    run = ""
    for char in text:
        want = not char.islower() if char.isalpha() else caps
        if want != caps:
            if run:
                yield quoted(run)
                run = ""
            yield "drain"
            yield 'key "SHIFT LOCK"'
            caps = want
        run += char
    if run:
        yield quoted(run)
    if not caps:
        yield "drain"
        yield 'key "SHIFT LOCK"'


def expand(path):
    for line in open(path).read().split("\n"):
        words = line.split(None, 1)
        if words and words[0] == "include":
            yield from expand(os.path.join(book, "runs", words[1].strip()))
        elif words and words[0] == "program":
            for text in open(os.path.join(book, "programs", words[1].strip() + ".bas")):
                if text.strip():
                    yield from typed(text.rstrip("\n") + "\r")
                    yield "drain"           # a line at a time: a long queue loses keys
        elif words and words[0] == "typecase":
            yield from typed(words[1].replace("\\r", "\r"))
        elif words and words[0] == "shot":
            yield "shot " + os.path.join(book, "screens", words[1].strip() + ".bin")
        else:
            yield line


print("\n".join(expand(scen)))
PY
} > "$STEPS"

export OUT OSIC1P MAME ROMS FNPC STEPS TIMEOUT TCPPORT TCPTEXT FNOSI BOOK MOUNTS
unshare -rnm bash -c '
    set -u
    ip link set lo up
    mount --bind "$OUT/hosts" /etc/hosts
    mount --bind "$OUT/nsswitch.conf" /etc/nsswitch.conf
    trap "kill -9 \$(jobs -p) 2>/dev/null; true" EXIT
    /usr/local/sbin/tnfsd -p 16384 "$OUT/tnfs" > "$OUT/tnfsd.log" 2>&1 &
    python3 -I "$BOOK/tools/bookd.py" 80 > "$OUT/bookd.log" 2>&1 &
    python3 -I "$FNOSI/tests/ftpd.py" 21 "$OUT/tnfs" > "$OUT/ftp.log" 2>&1 &
    (cd "$OUT/fn" && exec "$FNPC/fujinet" -u http://127.0.0.1:8060 -c fnconfig.ini -s SD) \
        > "$OUT/fujinet.log" 2>&1 &
    for i in $(seq 100); do ss -ltn | grep -q "127.0.0.1:1960 " && break; sleep 0.2; done
    FUJINET_TCP=127.0.0.1:1960 python3 -I "$OSIC1P/../common/tools/fnmount.py" --clear \
        $MOUNTS > "$OUT/mount.log" 2>&1
    if [ -n "$TCPPORT" ]; then
        python3 -I "$FNOSI/tests/tcpcall.py" "$TCPPORT" "$TCPTEXT" "$OUT/tcp.txt" \
            > "$OUT/tcpcall.log" 2>&1 &
    fi
    FUJINET_TCP=127.0.0.1:1960 C1P_STEPS="$STEPS" C1P_OUT="$OUT" timeout -s KILL "$TIMEOUT" \
        "$MAME/osi" c1pfn -rompath "$ROMS" -skip_gameinfo -video none -sound none -ram 8k \
        -nothrottle -autoboot_script "$FNOSI/tests/c1pbasic.lua" -cfg_directory "$OUT/cfg" \
        -nvram_directory "$OUT/nvram" > "$OUT/mame.log" 2>&1 || true
'
if [ -n "$PAPER" ] && [ -f "$OUT/fn/SD/paper" ]; then
    tr -d '\r' < "$OUT/fn/SD/paper" > "$BOOK/screens/$PAPER.txt"
fi
if grep -q "^VERDICT PASS" "$OUT/mame.log"; then
    for check in "${AFTER[@]}"; do
        if ! (cd "$OUT" && bash -c "$check") > "$OUT/after.log" 2>&1; then
            echo "$NAME: FAIL (after: $check)"
            exit 1
        fi
    done
    echo "$NAME: PASS"
    exit 0
fi
echo "$NAME: FAIL ($(grep '^VERDICT' "$OUT/mame.log" || echo 'no verdict'); see $OUT/mame.log)"
exit 1
