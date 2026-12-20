#!/usr/bin/env bash
# build.sh [program ...] -- assemble the book's programs into cartridge images.
#
# Macro Assembler AS (CPU F3850) and its p2bin, as fujinet-config builds
# CONFIG. A FujiNet program is exactly 16K, $0800-$47FF, with "FUJI" at $47FC
# so the cart keeps its mailbox when it boots it; fujibank is 16K plus two 8K
# pages. tools/checkrom.py checks every image. With no names, builds them all.
set -euo pipefail
cd "$(dirname "$0")"
ASL="${ASL:-$HOME/asl/asl}"
P2BIN="${P2BIN:-$HOME/asl/p2bin}"
PROGRAMS=(hello adapter controls netget json netcat fujidir fujiboot appkey
          clock fujibank)
[ $# -gt 0 ] && PROGRAMS=("$@")
mkdir -p build
for p in "${PROGRAMS[@]}"; do
    case "$p" in
        fujibank) end=0x87ff; check=--banked ;;   # 16K + 2 pages
        *)        end=0x47ff; check=--claim ;;
    esac
    "$ASL" "$p.asm" -L -i . -olist "build/$p.lst" -o "build/$p.p" -q
    "$P2BIN" "build/$p.p" "build/$p.bin" -r "0x800-$end" -l 0xff -q
    rm -f "build/$p.p"
    python3 ../tools/checkrom.py "build/$p.bin" $check
done
