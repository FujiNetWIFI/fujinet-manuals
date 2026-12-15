#!/usr/bin/env bash
# shoot.sh BOOKDIR [NAME...] -- capture a book's Model I screens from the MAME trs80fn rig.
#
# Runs each BOOKDIR/screens/NAME.steps (all of them when no NAME is given) through
# fujinet-firmware's pico/trs80m1/run.sh, with m1shots.lua in place of m1text.lua, and
# keeps every `shot X` step as BOOKDIR/screens/X.bin: the 1024 bytes of video RAM,
# which common/lien.typ's m1screen() typesets cell for cell.
#
# A steps file may carry `; env KEY=VALUE` lines, exported for its run only (FN_SHOT_WIFI=1
# shows CONFIG's WiFi screens, FN_SHOT_NET=1 a home network's name and addresses: build
# fujinet-pc with tools/fn-shot.patch: it fakes nothing unless they are set), and
# `; ini SECTION KEY VALUE` lines, set in FNPC's fnconfig.ini for its run only.
#
#   FW     a fujinet-firmware tree whose pico/trs80m1 has build/client (./build.sh,
#          plus autorun.jv1) and build/disks (tools/fetch-disks.sh)
#   FNPC   a fujinet-pc RS232 dist; its fnconfig.ini [BOIP] port is FUJINET_TCP's
#   FUJINET_TCP (127.0.0.1:1990), FNPC_WEB (127.0.0.1:8055), MAME (~/Workspace/mame-trs80)
set -euo pipefail
TOOLS=$(cd "$(dirname "$0")" && pwd)
BOOK=$(cd "${1:?usage: shoot.sh BOOKDIR [NAME...]}" && pwd)
shift
FW=${FW:?set FW to a fujinet-firmware tree}
FNPC=${FNPC:?set FNPC to a fujinet-pc RS232 dist}
export FNPC
export FUJINET_TCP=${FUJINET_TCP:-127.0.0.1:1990}
export FNPC_WEB=${FNPC_WEB:-127.0.0.1:8055}

WORK=$(mktemp -d "${TMPDIR:-/tmp}/m1shoot.XXXXXX")
trap 'rm -rf "$WORK"' EXIT
mkdir -p "$WORK/pico"
cp -r "$FW/pico/common" "$WORK/pico/"
rsync -a --exclude build/run "$FW/pico/trs80m1" "$WORK/pico/"
M1=$WORK/pico/trs80m1
cp "$TOOLS/m1shots.lua" "$M1/emu/m1text.lua"
# run.sh copies each mount into SD/run, which CONFIG would list at the SD's root;
# a dot directory keeps the screens clean.
sed -i -e 's|"\$FNPC/SD/run"|"$FNPC/SD/.run"|' -e 's|"\$FNPC/SD/run/|"$FNPC/SD/.run/|' \
    -e 's|=/run/\$copy|=/.run/$copy|' "$M1/run.sh"
# With no mounts, leave the slots alone: the FujiNet booted CONFIG itself
# (FN_SHOT_CONFIG_IMAGE), as the card's own firmware does at power-on.
python3 -I - "$M1/run.sh" <<'PY'
import sys
path = sys.argv[1]
text = open(path).read()
old = 'if [ -z "$NATIVE" ]; then\n    python3 -I "$HERE/../common/tools/fnmount.py"'
new = 'if [ -z "$NATIVE" ] && [ ${#MARGS[@]} -gt 0 ]; then\n    python3 -I "$HERE/../common/tools/fnmount.py"'
assert old in text, "shoot.sh: run.sh's fnmount line moved"
open(path, "w").write(text.replace(old, new))
PY

# The SD the screens browse: the DOS images, nothing else at the root.
mkdir -p "$FNPC/SD/trs80"
for disk in ldos531 newdos80 trsdos23; do
    cp "$M1/build/disks/$disk.dsk" "$FNPC/SD/trs80/"
done

if [ $# -eq 0 ]; then
    set -- $(cd "$BOOK/screens" && ls ./*.steps | sed 's|^\./||; s|\.steps$||')
fi
mkdir -p "$BOOK/screens"
status=0
for name in "$@"; do
    cp "$BOOK/screens/$name.steps" "$M1/emu/scenarios/$name.steps"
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
    if env ${envs[@]+"${envs[@]}"} M1_SHOTS="$shots" "$M1/run.sh" "$name"; then
        cp "$shots"/*.bin "$BOOK/screens/" 2>/dev/null || true
        ls "$shots" | sed "s|^|  $name: |"
    else
        status=1
        cp "$M1/build/run/$name/mame.log" "$BOOK/screens/$name.fail.log" 2>/dev/null || true
        echo "  $name: log kept as $BOOK/screens/$name.fail.log" >&2
    fi
    cp "$WORK/fnconfig.ini.keep" "$FNPC/fnconfig.ini"
done
exit $status
