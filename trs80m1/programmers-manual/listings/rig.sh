#!/usr/bin/env bash
# rig.sh STEPS [run.sh options] -- prove one listing in the MAME trs80fn rig.
#
# fujinet-firmware's pico/trs80m1/run.sh does the work: MAME's trs80fn (a Model I
# with the FujiNet card) against a fujinet-pc built for RS232. This script keeps a
# private copy of the firmware's pico/trs80m1 and pico/common in $WORK, puts
# m1prog.lua in as the rig's step driver, copies STEPS in as book-DIR-NAME.steps
# (asm/netcat.steps: book-asm-netcat) and
# runs it with every %DIR% in it replaced by STEPS's directory, so a scenario can `typefile
# %DIR%/term.bas` or `; mount 0 %DIR%/netcat.dsk`.
#
#   FW          a fujinet-firmware checkout          (~/Workspace/fujinet-firmware)
#   WORK        the private copy                     (listings/.rig)
#   DISKS       DOS images: ldos531.dsk ...          ($FW/pico/trs80m1/build/disks)
#   FNPC        a fujinet-pc RS232 dist directory    (run.sh's default)
#   FUJINET_TCP, FNPC_WEB                            as for run.sh
#   PORT_HTTP   the web server a scenario's `; http` starts (8146)
#   PORT_ECHO   the echo server `; echo` starts      (8147)
#   HTTP_FILES  a directory served beside FNTEST.TXT (listings/www)
#   M1_SHOTS    where a scenario's `shot NAME` puts NAME.bin   (programmers-manual/screens)
#
# A scenario's `; env KEY=VALUE` lines are exported for its run (FN_SHOT_NET=1 and
# FN_SHOT_VERSION=... give a screenshot build of fujinet-pc a home network's name and
# addresses: trs80m1/tools/fn-shot.patch). Images a scenario mounts keep their own
# names in the FujiNet's slots (ldos531.dsk, not book-asm-fujiinfo-1.dsk).
#
# The pipe and RS-232 bytes of a scenario that says `tap` land in $WORK/taps/DIR-NAME.tap;
# frames.py decodes them.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
STEPS=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
shift
NAME=$(basename "$(dirname "$STEPS")")-$(basename "$STEPS" .steps)
FW=${FW:-$HOME/Workspace/fujinet-firmware}
WORK=${WORK:-$HERE/.rig}
DISKS=${DISKS:-$FW/pico/trs80m1/build/disks}
PORT_HTTP=${PORT_HTTP:-8146}
PORT_ECHO=${PORT_ECHO:-8147}
HTTP_FILES=${HTTP_FILES:-$HERE/www}
export M1_SHOTS=${M1_SHOTS:-$(dirname "$HERE")/screens}
mkdir -p "$M1_SHOTS"
while read -r semi key pair; do
    [ "$semi" = ";" ] && [ "$key" = env ] && export "${pair?}"
done < "$STEPS"

mkdir -p "$WORK/pico" "$WORK/taps"
for part in trs80m1 common; do
    rsync -a --delete --exclude build/ "$FW/pico/$part/" "$WORK/pico/$part/"
done
M1=$WORK/pico/trs80m1
cp "$HERE/m1prog.lua" "$M1/emu/m1text.lua"
# Our own ports, and our own files beside FNTEST.TXT.
sed -i -e "s/8046/$PORT_HTTP/g" -e "s/8047/$PORT_ECHO/g" \
    -e "s|printf 'FUJINET MODEL I FNTEST OK\\\\r\\\\n' > \"\$OUT/http/FNTEST.TXT\"|&\n    cp -r \"$HTTP_FILES\"/. \"\$OUT/http/\"|" \
    "$M1/run.sh"
# run.sh's cleanup dies under set -e on the 143 that `wait` returns for a killed web or
# echo server, before it stops fujinet-pc; carry on past it.
sed -i 's|kill "$pid" 2>/dev/null \&\& wait "$pid" 2>/dev/null$|& \|\| true|' "$M1/run.sh"
grep -q 'wait "$pid" 2>/dev/null || true' "$M1/run.sh" || { echo "rig.sh: couldn't patch run.sh's cleanup" >&2; exit 2; }
# Mounted copies named after their images, so the FujiNet's drive slots read well.
sed -i 's|    copy=$TAG-$slot.${src##\*.}|    copy=$(basename "$src")|' "$M1/run.sh"
grep -q 'copy=$(basename "$src")' "$M1/run.sh" || { echo "rig.sh: couldn't patch run.sh's mount names" >&2; exit 2; }
grep -q "$HTTP_FILES" "$M1/run.sh" || { echo "rig.sh: couldn't patch run.sh's web server" >&2; exit 2; }
if [ ! -f "$M1/build/client/boot.bin" ]; then
    "$M1/build.sh" > "$WORK/client-build.log"
fi
mkdir -p "$M1/build/disks"
[ -d "$DISKS" ] && cp -n "$DISKS"/*.dsk "$M1/build/disks/" 2>/dev/null || true
sed "s|%DIR%|$(dirname "$STEPS")|g" "$STEPS" > "$M1/emu/scenarios/book-$NAME.steps"
export M1_TAP=$WORK/taps/$NAME.tap
rm -f "$M1_TAP"
exec "$M1/run.sh" "book-$NAME" "$@"
