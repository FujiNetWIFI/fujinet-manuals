#!/usr/bin/env bash
# build.sh -- build vcsprobe against a Go 2600 desktop tree.
#
#   DESK=~/src/fujinet-go-atari2600-desktop emu/stella/build.sh
#
# DESK is a checkout of fujinet-go-atari2600-desktop configured and built with
#   cmake -B build -DFRONTEND=none -DWITH_FUJINET=OFF [-DSTELLA_SRC=<stella>]
#   cmake --build build
# which leaves build/core/liba2600_session.a and libstella_core.a. The FujiNet
# runtime (libfujinet.so and its SD) comes from the desktop's release package.
set -euo pipefail
cd "$(dirname "$0")"
DESK=${DESK:?set DESK to a built fujinet-go-atari2600-desktop tree}
mkdir -p build
gcc -O2 -o build/vcsprobe vcsprobe.c -I"$DESK/core/include" \
    -L"$DESK/build/core" -la2600_session -lstella_core -lstdc++ \
    $(pkg-config --libs sdl3) -lz -lpthread -ldl -lm
echo "build/vcsprobe"
