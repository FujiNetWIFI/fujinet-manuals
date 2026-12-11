#!/usr/bin/env bash
# sd.sh -- the bench's SD card, build/stella/sd: what the programs list, boot
# and read. hello.bin and vcsgame.bin are the assembly hello with its claim
# zeroed, so they boot as a game; FujiNet/00010100.key is the shared name.
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
SD=$ROOT/build/stella/sd
rm -rf "$SD" && mkdir -p "$SD/FujiNet" "$SD/VCS"
game() {
    cp "$ROOT/listings/asm/build/hello.bin" "$1"
    printf '\0\0\0\0' | dd of="$1" bs=1 seek=$((0x0F10)) conv=notrunc status=none
}
game "$SD/hello.bin"
game "$SD/vcsgame.bin"
game "$SD/VCS/deep.bin"
printf 'FUJINET' > "$SD/FujiNet/00010100.key"
for f in "$@"; do cp "$f" "$SD/"; done
echo "sd.sh: $SD"
