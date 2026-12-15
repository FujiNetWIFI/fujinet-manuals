#!/usr/bin/env bash
# rig.sh STEPS [run.sh options] -- prove one listing in the MAME c1pfn rig.
#
# fujinet-firmware's pico/osic1p/run.sh does the work: MAME's c1pfn (a Challenger 1P
# with the FujiNet card on J1) against a fujinet-pc built for RS232. This script keeps a
# private copy of the firmware's pico/osic1p and pico/common in $WORK, puts c1pprog.lua in
# as the rig's step driver, copies STEPS in as book-DIR-NAME.steps (asm/netcat.steps:
# book-asm-netcat) and runs it with every %DIR% in it replaced by STEPS's directory, so a
# scenario can `typefile %DIR%/probe.bas` or `; mount 0 %DIR%/build/netcat.65d`.
#
#   FW          a fujinet-firmware tree with pico/osic1p   (~/Workspace/fn-osic1p)
#   WORK        the private copy                           (listings/.rig)
#   FNPC        a fujinet-pc RS232 dist directory          (see README.md)
#   FUJINET_TCP, FNPC_WEB                                  (127.0.0.1:1975, 127.0.0.1:8075)
#   PORT_HTTP   the web server a scenario's `; http` starts      (8076)
#   PORT_ECHO   the echo server a scenario's `; echo` starts     (8077)
#   HTTP_FILES  a directory served beside FNTEST.TXT             (listings/www)
#   C1P_SHOTS   where a scenario's `shot NAME` puts NAME.bin     (programmers-manual/screens)
#
# A scenario's `; env KEY=VALUE` lines are exported for its run (FN_SHOT_NET=1 and
# FN_SHOT_VERSION=... give a screenshot build of fujinet-pc a home network's name and
# addresses: osic1p/tools/fn-shot.patch). Images a scenario mounts keep their own names
# in the FujiNet's slots. The pipe accesses of a scenario that says `tap` land in
# $WORK/taps/DIR-NAME.tap; frames.py decodes them.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
STEPS=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
shift
NAME=$(basename "$(dirname "$STEPS")")-$(basename "$STEPS" .steps)
FW=${FW:-$HOME/Workspace/fn-osic1p}
WORK=${WORK:-$HERE/.rig}
export FNPC=${FNPC:?set FNPC to a fujinet-pc RS232 dist, its BOIP port FUJINET_TCP}
export FUJINET_TCP=${FUJINET_TCP:-127.0.0.1:1975}
export FNPC_WEB=${FNPC_WEB:-127.0.0.1:8075}
PORT_HTTP=${PORT_HTTP:-8076}
PORT_ECHO=${PORT_ECHO:-8077}
HTTP_FILES=${HTTP_FILES:-$HERE/www}
export C1P_SHOTS=${C1P_SHOTS:-$(dirname "$HERE")/screens}
mkdir -p "$C1P_SHOTS"
ECHO=
while read -r semi key pair; do
    [ "$semi" = ";" ] || continue
    [ "$key" = env ] && export "${pair?}"
    [ "$key" = echo ] && ECHO=1
done < "$STEPS"

mkdir -p "$WORK/pico" "$WORK/taps"
for part in osic1p common; do
    rsync -a --delete --exclude build/ "$FW/pico/$part/" "$WORK/pico/$part/"
done
C1P=$WORK/pico/osic1p
cp "$HERE/c1pprog.lua" "$C1P/emu/c1ptext.lua"
# Our own web port, and our own files beside FNTEST.TXT.
sed -i -e "s/8061/$PORT_HTTP/g" \
    -e "s|printf 'FUJINET C1P FNTEST OK\\\\r\\\\n' > \"\$OUT/http/FNTEST.TXT\"|&\n    cp -r \"$HTTP_FILES\"/. \"\$OUT/http/\"|" \
    "$C1P/run.sh"
grep -q "$HTTP_FILES" "$C1P/run.sh" || { echo "rig.sh: couldn't patch run.sh's web server" >&2; exit 2; }
# run.sh's cleanup dies under set -e on the 143 that `wait` returns for a killed web
# server, before it stops fujinet-pc; carry on past it.
sed -i 's|kill "$pid" 2>/dev/null \&\& wait "$pid" 2>/dev/null$|& \|\| true|' "$C1P/run.sh"
grep -q 'wait "$pid" 2>/dev/null || true' "$C1P/run.sh" || { echo "rig.sh: couldn't patch run.sh's cleanup" >&2; exit 2; }
# Mounted copies named after their images, so the FujiNet's drive slots read well.
sed -i 's|    copy=$TAG-$slot.65d|    copy=$(basename "$src")|' "$C1P/run.sh"
grep -q 'copy=$(basename "$src")' "$C1P/run.sh" || { echo "rig.sh: couldn't patch run.sh's mount names" >&2; exit 2; }
# run.sh copies each mount into SD/run, which a directory listing would show at the SD's
# root; a dot directory keeps MOUNTER's listing to what a reader's SD would hold.
sed -i -e 's|"\$FNPC/SD/run"|"$FNPC/SD/.run"|' -e 's|"\$FNPC/SD/run/|"$FNPC/SD/.run/|' \
    -e 's|=/run/\$copy|=/.run/$copy|' "$C1P/run.sh"
grep -q '=/.run/$copy' "$C1P/run.sh" || { echo "rig.sh: couldn't patch run.sh's SD folder" >&2; exit 2; }
mkdir -p "$C1P/build/disks"
cp -n "$FW/pico/osic1p/build/disks/"*.65d "$C1P/build/disks/" 2>/dev/null || true
# The SD MOUNTER browses, made the same every run: three DOS disks under osi/ and
# nothing else at the root. fujinet-pc's dist ships an empty placeholder file in SD/,
# which a real FujiNet's microSD doesn't have.
rm -f "$FNPC/SD/--- FujiNet SD Card ---"
mkdir -p "$FNPC/SD/osi"
rm -f "$FNPC/SD/osi/"*.65d
for disk in cpm65a os65d33 picodos; do
    cp "$FW/pico/osic1p/build/disks/$disk.65d" "$FNPC/SD/osi/"
done
sed "s|%DIR%|$(dirname "$STEPS")|g" "$STEPS" > "$C1P/emu/scenarios/book-$NAME.steps"
export C1P_TAP=$WORK/taps/$NAME.tap
rm -f "$C1P_TAP"

ECHOPID=
if [ -n "$ECHO" ]; then
    python3 -I "$HERE/echo.py" "$PORT_ECHO" > "$WORK/echo-$NAME.log" 2>&1 &
    ECHOPID=$!
    for _ in $(seq 50); do ss -ltn | grep -q "127.0.0.1:$PORT_ECHO " && break; sleep 0.1; done
fi
status=0
"$C1P/run.sh" "book-$NAME" "$@" || status=$?
if [ -n "$ECHOPID" ]; then
    kill "$ECHOPID" 2>/dev/null || true
    wait "$ECHOPID" 2>/dev/null || true
fi
exit $status
