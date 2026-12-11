#!/usr/bin/env bash
# shots.sh -- a screenshot of every example program, from Stella in FujiNet Go 2600.
#
#   RUNTIME=<desktop release>/usr tools/shots.sh [name ...]
#                                   default: every program in the table below
#
# Each program runs headless on the bench (emu/stella/run.sh) long enough for
# its transactions to finish; the frame -- or, for the 36-column kernel, the
# two frames that draw every glyph -- becomes images/screens/<name>.png at the
# television's shape (tools/stellashot.py). Battleship's and CONFIG's screens
# need a server and joystick input, and are captured by hand (README).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p images/screens build/stella/out
emu/stella/sd.sh >/dev/null
FIX="8765:$PWD/listings/fixtures"
# name : image : ms before the shot : frames (1, or 2 for the 36-column kernel)
TABLE="
asm-hello    listings/asm/build/hello.bin         2000 1
asm-netget   listings/asm/build/netget.bin        3000 1
asm-dir      listings/asm/build/fujidir.bin       4000 1
asm-clock    listings/asm/build/clock.bin         2000 1
bas-hello    listings/bas/build/hello.bin         2000 1
bas-text     listings/bas/build/text.bin          4000 1
bas-netget   listings/bas/build/netget.bin        7000 1
bas-dir      listings/bas/build/dir.bin          10000 1
bas-boot     listings/bas/build/boot.bin          1500 1
bas-appkey   listings/bas/build/appkey.bin        7000 1
bas-hybrid   listings/bas/build/hybrid.bin        3000 1
hyb-f6sc     listings/asm/build/fujihyb-f6sc.bin  3000 1
k36-hello    listings/asm/build/hello36.bin       3000 2
k36-cards    listings/asm/build/cards36.bin       3000 2
k36-netget   listings/asm/build/netget36.bin      4000 2
"
want=("$@")
while read -r name img ms frames; do
    [ -z "$name" ] && continue
    if [ ${#want[@]} -gt 0 ]; then
        case " ${want[*]} " in *" $name "*) ;; *) continue;; esac
    fi
    [ -f "$img" ] || { echo "shots: $img missing, skipped"; continue; }
    out=build/stella/out/$name
    rm -rf "$out"
    if [ "$frames" = 2 ]; then cap=Vs; else cap=vs; fi
    SERVE="$FIX" emu/stella/run.sh "$out" "$img" "w$ms" "$cap" >/dev/null 2>&1 || true
    if [ "$frames" = 2 ]; then ppm=("$out/s_a.ppm" "$out/s_b.ppm"); else ppm=("$out/s.ppm"); fi
    [ -f "${ppm[0]}" ] || { echo "shots: $name: no frame"; continue; }
    python3 tools/stellashot.py "images/screens/$name.png" "${ppm[@]}" >/dev/null
    echo "shots: images/screens/$name.png"
done <<< "$TABLE"
