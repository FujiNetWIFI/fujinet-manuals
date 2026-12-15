#!/usr/bin/env bash
# rig.sh STEPS [--model DRIVER] [--async] -- run one listing's scenario on a MAME Spectrum
# with the FujiNet card, against a fujinet-pc of its own.
#
# A copy of fujinet-firmware's pico/zxspectrum (run.sh, the card in MAME, the FujiNet ROM)
# runs STEPS, a run.sh scenario (its README lists the header lines). Changed in the copy:
#   - every run is in a network namespace of its own, so its ports clash with nothing;
#   - the echo server (`; echo`, port 8097) is echod.py here: it answers in capitals, so
#     what comes back can't be mistaken for what was typed;
#   - the web server (`; http`, port 8096) serves www/ as well;
#   - %BUILD% in STEPS is this directory's build/.
# The verdict is run.sh's: exit 0 on PASS. A failed run's MAME log is kept in build/logs/.
#
#   FW     fujinet-firmware tree with pico/zxspectrum built (default ~/Workspace/fn-zx)
#   FNPC   fujinet-pc RS232 dist built with FUJI_EOL "\r" (~/Workspace/fnpc-zx-manuals/dist)
#   MAME   MAME tree with the card (~/Workspace/mame-zx-manuals: a copy of mame-zx with FW
#          grafted by its emu/apply.sh)
#   RIG_SHOW=1 prints the run's last screen even when it passes
#   RIG_SHOTS=DIR gives the scenario `shot NAME` steps (../../tools/zxshot.py), kept in DIR
#   RIG_INI=FILE runs with FILE as the FujiNet's fnconfig.ini (the books' host slots)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
STEPS=$(realpath "${1:?usage: rig.sh STEPS [--model DRIVER] [--async]}")
shift
export FW=${FW:-$HOME/Workspace/fn-zx}
export FNPC=${FNPC:-$HOME/Workspace/fnpc-zx-manuals/dist}
# a MAME of the manuals' own, grafted from FW: the shared mame-zx follows whatever tree is
# being worked on
export MAME=${MAME:-$HOME/Workspace/mame-zx-manuals}
export FUJINET_TCP=127.0.0.1:1995 FNPC_WEB=127.0.0.1:8095
export LISTINGS_WWW=$HERE/www

NAME=$(basename "$(dirname "$STEPS")")-$(basename "$STEPS" .steps)
WORK=$(mktemp -d "${TMPDIR:-/tmp}/zxlist.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/pico" "$HERE/build/logs"
cp -r "$FW/pico/common" "$WORK/pico/"
rsync -a --exclude build/run "$FW/pico/zxspectrum" "$WORK/pico/"
ZX=$WORK/pico/zxspectrum
cp "$HERE/echod.py" "$ZX/tools/echod.py"

python3 -I - "$ZX/run.sh" <<'PY'
import sys
run = sys.argv[1]
text = open(run).read()
edits = [
    ("HTTP_PORT=8071", "HTTP_PORT=8096"),
    ("ECHO_PORT=8072", "ECHO_PORT=8097"),
    ('if [ -n "$TNFS$CLIENT" ] && [ -z "${RUN_NETNS:-}" ]; then',
     'if [ -z "${RUN_NETNS:-}" ]; then'),
    ("""    printf 'FUJINET ZX SPECTRUM FNTEST OK\\r\\n' > "$OUT/http/FNTEST.TXT"\n""",
     """    printf 'FUJINET ZX SPECTRUM FNTEST OK\\r\\n' > "$OUT/http/FNTEST.TXT"\n"""
     """    cp -r "$LISTINGS_WWW"/. "$OUT/http/"\n"""),
]
for old, new in edits:
    assert old in text, "rig.sh: run.sh no longer has: " + old
    text = text.replace(old, new)
open(run, "w").write(text)
PY

if [ -n "${RIG_SHOTS:-}" ]; then
    python3 -I "$HERE/../../tools/zxshot.py" "$ZX/emu/zxtext.lua"
    mkdir -p "$RIG_SHOTS"
    export ZX_SHOTS=$(realpath "$RIG_SHOTS")
fi
[ -z "${RIG_INI:-}" ] || cp "$RIG_INI" "$ZX/emu/fnconfig.ini"
cp "$STEPS" "$ZX/emu/scenarios/$NAME.steps"
tag=$NAME
for arg in "$@"; do
    case $arg in --async) tag=$tag-async ;; --model) ;; *) tag=$tag-$arg ;; esac
done
if "$ZX/run.sh" "$NAME" --set "BUILD=$HERE/build" "$@" > "$WORK/run.out" 2>&1; then
    rm -f "$HERE/build/logs/$tag.log"
    [ -z "${RIG_SHOW:-}" ] || cat "$WORK/run.out"
    exit 0
fi
{ cat "$WORK/run.out"; echo "---- mame.log"; cat "$ZX/build/run/mame.log" 2>/dev/null
  echo "---- fujinet.log"; tail -n 60 "$ZX/build/run/fujinet.log" 2>/dev/null; } \
    > "$HERE/build/logs/$tag.log"
tail -n 5 "$WORK/run.out" >&2
exit 1
