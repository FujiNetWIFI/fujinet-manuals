#!/usr/bin/env bash
# pub.sh -- the published 5200 images the book shows, fetched read-only from
# apps.irata.online over TNFS into build/pub (emu/games.sh makes the bench
# copies from them).
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/pub
get() { python3 tools/tnfsls.py --get "apps.irata.online:$1" "build/pub/$2.a52"; }
get "/ATARI-5200/FUJINET/Five Card Stud.a52" fcs
get "/ATARI-5200/FUJINET/Texas Hold'em.a52" th
get "/ATARI-5200/FUJINET/Battleship.a52" bs
get "/ATARI-5200/FUJINET/Fujitzee.a52" fz
get "/ATARI-5200/FUJINET/lobby.a52" lobby
get "/mule/atari5200/mule.a52" mule
get "/fujiblast/atari-5200/fujiblst.a52" fujiblst
get "/fujibarrage/atari5200/barrage.a52" barrage
md5sum build/pub/*.a52
