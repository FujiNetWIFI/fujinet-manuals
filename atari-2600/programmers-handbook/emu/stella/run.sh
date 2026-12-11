#!/usr/bin/env bash
# run.sh -- run one image in the Stella bench, in a private network namespace.
#
#   emu/stella/run.sh OUTDIR [image.bin|-] token...
#
# "-" boots the baked CONFIG instead of loading an image. Needs:
#   RUNTIME   the Go 2600 desktop's unpacked release usr/ directory (it holds
#             lib/.../libfujinet.so and share/fujinet-go-atari2600/fujinet)
#   SERVE     optional "port:dir" pairs: an HTTP server per pair, on 127.0.0.1
#   EXTRA     optional command run inside the namespace first (a game server)
# The SD card is build/stella/sd, filled by sd.sh. Output: OUTDIR/*.ppm and
# the probe's log on stdout.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$HERE/../.." && pwd)
OUT=$(realpath -m "${1:?usage: run.sh OUTDIR image|- token...}"); shift
IMG=${1:?}; shift
RUNTIME=${RUNTIME:?set RUNTIME to the desktop release usr/ directory}
LIB=$(dirname "$(find "$RUNTIME/lib" -name libfujinet.so | head -1)")
RT=$ROOT/build/stella/rt
mkdir -p "$OUT" "$RT"
rm -rf "$RT"/*
cp -r "$RUNTIME/share/fujinet-go-atari2600/fujinet/." "$RT/"
rm -rf "$RT/SD" && cp -r "$ROOT/build/stella/sd" "$RT/SD"
rm -rf "$OUT/cfg" "$OUT/data"
[ "$IMG" = - ] && CARTENV=() || CARTENV=(CART="$(realpath "$IMG")")
exec unshare -rn bash -c '
    ip link set lo up
    for p in ${SERVE:-}; do
        python3 -m http.server "${p%%:*}" --bind 127.0.0.1 --directory "${p#*:}" >/dev/null 2>&1 &
    done
    [ -n "${EXTRA:-}" ] && { eval "$EXTRA" & sleep 2; }
    sleep 0.5
    export FUJINET_LIB_DIR="$1" SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy
    shift
    env "$@"
    rc=$?
    for job in $(jobs -p); do pkill -P "$job" 2>/dev/null; kill "$job" 2>/dev/null; done
    wait 2>/dev/null
    exit $rc
' run "$LIB" "${CARTENV[@]}" stdbuf -oL "$HERE/build/vcsprobe" "$OUT" "$LIB/libfujinet.so" "$RT" "$@" 2>&1 \
    | grep -a -v '^\[fujinet\] [0-9]' | sed 's/^\[fujinet\] //'
