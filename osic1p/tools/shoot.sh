#!/usr/bin/env bash
# shoot.sh BOOKDIR [NAME...] -- capture a book's C1P screens from the MAME c1pfn rig.
#
# Runs each BOOKDIR/screens/NAME.steps (all of them when no NAME is given) through
# fujinet-firmware's pico/osic1p/run.sh, with c1pshots.lua in place of c1ptext.lua, and
# keeps every `shot X` step as BOOKDIR/screens/X.bin: video RAM $D000-$D3FF and the last
# byte written to $D800, which common/osi.typ's osiscreen() typesets cell for cell.
#
# A steps file may carry `; env KEY=VALUE` lines, exported for its run only (FN_SHOT_WIFI=1
# shows CONFIG's WiFi screens, FN_SHOT_NET=1 a home network's name and addresses: build
# fujinet-pc with tools/fn-shot.patch, which fakes nothing unless they are set), and
# `; ini SECTION KEY VALUE` lines, set in FNPC's fnconfig.ini for its run only.
#
#   FW     a fujinet-firmware tree whose pico/osic1p has build/client (./build.sh, with
#          autorun.65d) and build/disks (tools/fetch-disks.sh): osic1p-dev or later
#   FNPC   a fujinet-pc RS232 dist from that tree; its fnconfig.ini [BOIP] port is FUJINET_TCP's
#   FUJINET_TCP (127.0.0.1:1970), FNPC_WEB (127.0.0.1:8070), MAME (~/Workspace/mame-osi)
set -euo pipefail
TOOLS=$(cd "$(dirname "$0")" && pwd)
BOOK=$(cd "${1:?usage: shoot.sh BOOKDIR [NAME...]}" && pwd)
shift
FW=${FW:?set FW to a fujinet-firmware tree}
FNPC=${FNPC:?set FNPC to a fujinet-pc RS232 dist}
export FNPC
export FUJINET_TCP=${FUJINET_TCP:-127.0.0.1:1970}
export FNPC_WEB=${FNPC_WEB:-127.0.0.1:8070}
# The card boots CONFIG from its own Fuji device's image, as at power-on.
export FN_SHOT_CONFIG_IMAGE=${FN_SHOT_CONFIG_IMAGE:-/autorun.65d}
# The version CONFIG's WiFi screen shows: the firmware the screens come from.
export FN_SHOT_VERSION=${FN_SHOT_VERSION:-v1.6-ee1087604}

WORK=$(mktemp -d "${TMPDIR:-/tmp}/c1pshoot.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/pico"
cp -r "$FW/pico/common" "$WORK/pico/"
rsync -a --exclude build/run "$FW/pico/osic1p" "$WORK/pico/"
C1P=$WORK/pico/osic1p
cp "$TOOLS/c1pshots.lua" "$C1P/emu/c1ptext.lua"
# run.sh copies each mount into SD/run, which CONFIG would list at the SD's root;
# a dot directory keeps the screens clean.
sed -i -e 's|"\$FNPC/SD/run"|"$FNPC/SD/.run"|' -e 's|"\$FNPC/SD/run/|"$FNPC/SD/.run/|' \
    -e 's|=/run/\$copy|=/.run/$copy|' "$C1P/run.sh"
# With no mounts, leave the slots alone: the FujiNet booted CONFIG itself
# (FN_SHOT_CONFIG_IMAGE), as the card's own firmware does at power-on.
python3 -I - "$C1P/run.sh" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
old = 'if [ -z "$NATIVE" ]; then\n    python3 -I "$HERE/../common/tools/fnmount.py"'
new = 'if [ -z "$NATIVE" ] && [ ${#MARGS[@]} -gt 0 ]; then\n    python3 -I "$HERE/../common/tools/fnmount.py"'
assert old in text, "shoot.sh: run.sh's fnmount line moved"
text = text.replace(old, new)
# the shots go where shoot.sh collects them
text = text.replace('C1P_STEPS=$STEPS C1P_TRACE=${TRACE:+$OUT/fdc.trace} timeout',
                    'C1P_SHOTS=${C1P_SHOTS:-$OUT} C1P_STEPS=$STEPS C1P_TRACE=${TRACE:+$OUT/fdc.trace} timeout')
open(path, "w").write(text)
PY

# The SD the screens browse, made fresh for each scenario: the DOS images under osi/, an
# empty work/, and whatever its `; sd DEST DISK` lines put there (DISK from build/disks).
fresh_sd() {
    find "$FNPC/SD" -mindepth 1 -maxdepth 1 ! -name .run -exec rm -rf {} +
    mkdir -p "$FNPC/SD/osi" "$FNPC/SD/work"
    for disk in os65d33 os65d32 os65d31 picodos cpm65a tutor5; do
        cp "$C1P/build/disks/$disk.65d" "$FNPC/SD/osi/"
    done
    while read -r semi key dest src; do
        [ "$semi" = ";" ] && [ "$key" = sd ] || continue
        mkdir -p "$(dirname "$FNPC/SD/$dest")"
        cp "$C1P/build/disks/$src" "$FNPC/SD/$dest"
    done < "$1"
}

if [ $# -eq 0 ]; then
    set -- $(cd "$BOOK/screens" && command ls ./*.steps | sed 's|^\./||; s|\.steps$||')
fi
mkdir -p "$BOOK/screens"
status=0
for name in "$@"; do
    cp "$BOOK/screens/$name.steps" "$C1P/emu/scenarios/$name.steps"
    fresh_sd "$BOOK/screens/$name.steps"
    shots=$WORK/shots-$name
    mkdir -p "$shots"
    envs=()
    inis=()
    while read -r semi key pair; do
        [ "$semi" = ";" ] && [ "$key" = env ] && envs+=("$pair")
        [ "$semi" = ";" ] && [ "$key" = ini ] && inis+=("$pair")
    done < "$BOOK/screens/$name.steps"
    cp "$FNPC/fnconfig.ini" "$WORK/fnconfig.ini.keep"
    for pair in ${inis[@]+"${inis[@]}"}; do
        python3 -I - "$FNPC/fnconfig.ini" $pair <<'PY'
import re, sys
path, section, key = sys.argv[1:4]
value = " ".join(sys.argv[4:])
text = open(path).read()
head = re.search(r"^\[%s\]\n" % re.escape(section), text, re.M)
if not head:
    sys.exit("shoot.sh: no [%s] in %s" % (section, path))
body = re.compile(r"^%s=.*$" % re.escape(key), re.M)
end = text.find("\n[", head.end())
end = len(text) if end < 0 else end + 1
part = text[head.end():end]
part = body.sub("%s=%s" % (key, value), part) if body.search(part) else part + "%s=%s\n" % (key, value)
open(path, "w").write(text[:head.end()] + part + text[end:])
PY
    done
    if env ${envs[@]+"${envs[@]}"} C1P_SHOTS="$shots" "$C1P/run.sh" "$name"; then
        cp "$shots"/*.bin "$BOOK/screens/" 2>/dev/null || true
        # KEEPLOG=1 keeps the run's log, with its dump steps, as screens/NAME.log
        [ -n "${KEEPLOG:-}" ] && cp "$C1P/build/run/$name/mame.log" "$BOOK/screens/$name.log"
        command ls "$shots" | sed "s|^|  $name: |"
    else
        status=1
        cp "$C1P/build/run/$name/mame.log" "$BOOK/screens/$name.fail.log" 2>/dev/null || true
        echo "  $name: log kept as $BOOK/screens/$name.fail.log" >&2
    fi
    cp "$WORK/fnconfig.ini.keep" "$FNPC/fnconfig.ini"
done
exit $status
