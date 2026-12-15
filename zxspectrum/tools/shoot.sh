#!/usr/bin/env bash
# shoot.sh BOOKDIR [NAME...] -- capture a book's Spectrum screens from the MAME rig.
#
# Runs each BOOKDIR/screens/NAME.steps (all of them when no NAME is given) through
# fujinet-firmware's pico/zxspectrum/run.sh, on a copy of the tree whose emu/zxtext.lua
# gains one step:
#   shot NAME   BOOKDIR/screens/NAME.scr: the 6912 bytes of the screen (bitmap and
#               attributes, as the Spectrum's SCREEN$), then the border colour from BORDCR;
#               and NAME.txt, the screen as text, read the way the rig reads it.
# common/sinclair.typ's zxscreen() sets a .scr through tools/scr2svg.py (make screens).
#
# A steps file may carry, beside run.sh's own header lines:
#   ; env KEY=VALUE            exported for its run only: FN_SHOT_WIFI=1 shows CONFIG's WiFi
#                              screens, FN_SHOT_NET=1 a home network's name and addresses
#                              (the fujinet-pc carries tools/fn-shot.patch)
#   ; ini SECTION KEY VALUE    set in the run's fnconfig.ini
#   ; printpdf NAME            what the FujiNet printed, as BOOKDIR/screens/NAME.pdf (with
#                              run.sh's own `; printer MODEL`)
#   ; seed DEST SRC            SRC (BOOKDIR/screens/sd/ or the rig's build/client) on the
#                              run's SD at DEST
#
#   FW     a fujinet-firmware tree whose pico/zxspectrum is built (./build.sh, build/config.bin)
#   FNPC   a fujinet-pc RS232 dist built from it with FUJI_EOL "\r" and tools/fn-shot.patch
#   FUJINET_TCP (127.0.0.1:1990), FNPC_WEB (127.0.0.1:8090), MAME (~/Workspace/mame-zx-manuals:
#          a copy of mame-zx with FW grafted by its emu/apply.sh)
set -euo pipefail
TOOLS=$(cd "$(dirname "$0")" && pwd)
BOOK=$(cd "${1:?usage: shoot.sh BOOKDIR [NAME...]}" && pwd)
shift
export FW=${FW:-$HOME/Workspace/fn-zx}
export FNPC=${FNPC:-$HOME/Workspace/fnpc-zx-manuals/dist}
# a MAME of the manuals' own, grafted from FW: the shared mame-zx follows whatever tree is
# being worked on
export MAME=${MAME:-$HOME/Workspace/mame-zx-manuals}
export FUJINET_TCP=${FUJINET_TCP:-127.0.0.1:1990}
export FNPC_WEB=${FNPC_WEB:-127.0.0.1:8090}
# The version CONFIG's screens show: the firmware the screens come from.
export FN_SHOT_VERSION=${FN_SHOT_VERSION:-v1.6-zx-dev}
# A home network's name and addresses in place of the dummy WiFi's and the loopback.
export FN_SHOT_NET=${FN_SHOT_NET-1}

WORK=$(mktemp -d "${TMPDIR:-/tmp}/zxshoot.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/pico"
cp -r "$FW/pico/common" "$WORK/pico/"
rsync -a --exclude build/run "$FW/pico/zxspectrum" "$WORK/pico/"
ZX=$WORK/pico/zxspectrum

python3 -I "$TOOLS/zxshot.py" "$ZX/emu/zxtext.lua"
python3 -I - "$ZX/run.sh" <<'PY'
import sys
run = sys.argv[1]
text = open(run).read()
# the shots and the seeds, by the environment
old = 'export ZX_STEPS=$STEPS'
assert old in text, "shoot.sh: run.sh's ZX_STEPS line moved"
text = text.replace(old, 'export ZX_SHOTS=${ZX_SHOTS:-$OUT} ZX_STEPS=$STEPS')
old = '    mkdir -p "$RUN/SD/zx/run"\n'
assert old in text, "shoot.sh: run.sh's SD line moved"
text = text.replace(old, old + '    [ -z "${ZX_SEED:-}" ] || rsync -a "$ZX_SEED/" "$RUN/SD/"\n')
# the rig's own copies of the mounted images go in a dot directory, which CONFIG doesn't list
text = text.replace('"$RUN/SD/zx/run"', '"$RUN/SD/.run"').replace('"$RUN/SD/zx/run/', '"$RUN/SD/.run/')
text = text.replace('=/zx/run/$(basename', '=/.run/$(basename')
assert '/zx/run' not in text.replace('SD:///zx/run', ''), "shoot.sh: run.sh has another zx/run"
# what the FujiNet printed, kept as its PDF ($ZX_PRINTOUT), before fujinet-pc goes
old = 'grep -q "VERDICT PASS" "$OUT/mame.log"\n'
assert old in text, "shoot.sh: run.sh's verdict line moved"
text = text.replace(old, old + 'if [ -n "${ZX_PRINTOUT:-}" ]; then\n    sleep 2.5\n'
    '    curl -s -o "$ZX_PRINTOUT" "http://$FNPC_WEB/print"\nfi\n')
# out of the way of a firmware rig running beside this one
text = text.replace("HTTP_PORT=8071", "HTTP_PORT=${HTTP_PORT:-8091}")
text = text.replace("ECHO_PORT=8072", "ECHO_PORT=${ECHO_PORT:-8092}")
open(run, "w").write(text)
PY
grep -q 'local function readable' "$ZX/emu/zxtext.lua" || { echo "shoot.sh: no readable() in zxtext.lua" >&2; exit 1; }

if [ $# -eq 0 ]; then
    set -- $(cd "$BOOK/screens" && command ls ./*.steps | sed 's|^\./||; s|\.steps$||')
fi
status=0
for name in "$@"; do
    steps=$BOOK/screens/$name.steps
    cp "$steps" "$ZX/emu/scenarios/$name.steps"
    shots=$WORK/shots-$name
    seed=$WORK/seed-$name
    rm -rf "$shots" "$seed"
    mkdir -p "$shots" "$seed"
    envs=()
    cp "$ZX/emu/fnconfig.ini" "$WORK/fnconfig.ini.keep"
    # the book's own host list and settings, if it has them (keep @HOST@ and @PORT@)
    [ ! -f "$BOOK/screens/fnconfig.ini" ] || cp "$BOOK/screens/fnconfig.ini" "$ZX/emu/fnconfig.ini"
    while read -r semi key a b rest; do
        [ "$semi" = ";" ] || continue
        case $key in
        env) envs+=("$a") ;;
        ini) python3 -I "$TOOLS/setini.py" "$ZX/emu/fnconfig.ini" "$a" "$b" "$rest" ;;
        printpdf) envs+=("ZX_PRINTOUT=$shots/$a.pdf") ;;
        seed)
            src=$BOOK/screens/sd/$b
            [ -e "$src" ] || src=$ZX/build/client/$b
            [ -e "$src" ] || { echo "shoot.sh: $name: no seed $b" >&2; exit 2; }
            mkdir -p "$(dirname "$seed/$a")"
            cp -r "$src" "$seed/$a" ;;
        esac
    done < "$steps"
    if env ${envs[@]+"${envs[@]}"} ZX_SHOTS="$shots" ZX_SEED="$seed" "$ZX/run.sh" "$name" \
            > "$WORK/$name.out" 2>&1; then
        for file in "$shots"/*; do
            [ -e "$file" ] && cp "$file" "$BOOK/screens/"
        done
        [ -n "${KEEPLOG:-}" ] && cp "$ZX/build/run/mame.log" "$BOOK/screens/$name.log"
        echo "  $name: $(cd "$shots" && command ls ./*.scr 2>/dev/null | sed 's|^\./||; s|\.scr$||' | tr '\n' ' ')"
    else
        status=1
        cp "$ZX/build/run/mame.log" "$BOOK/screens/$name.fail.log" 2>/dev/null || true
        cat "$WORK/$name.out" >> "$BOOK/screens/$name.fail.log"
        { echo "==== fujinet.log"; tail -n 200 "$ZX/build/run/fujinet.log"; } >> "$BOOK/screens/$name.fail.log" 2>/dev/null || true
        echo "  $name: FAILED, log kept as $BOOK/screens/$name.fail.log" >&2
    fi
    cp "$WORK/fnconfig.ini.keep" "$ZX/emu/fnconfig.ini"
done
exit $status
