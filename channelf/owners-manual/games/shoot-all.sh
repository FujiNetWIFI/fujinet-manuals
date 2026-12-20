#!/usr/bin/env bash
# shoot-all.sh [GAME...] -- play every Channel F game in the rig, and make its screens.
#
# Each GAME.steps here boots the PUBLISHED image from CONFIG (apps.irata.online is the rig's
# stand-in, channelf/build/fixtures/irata, made by tools/fixtures.sh) against a private
# server built by build-servers.sh, then plays through its screens. Every `shot NAME`
# becomes ../screens/g-GAME-NAME.svg. Exit 1 if any game failed; its drive.log says where.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
CH="$(cd "$HERE/../.." && pwd)"
OUT="$HERE/build"
games=("$@")
[ ${#games[@]} -gt 0 ] || games=(battleship 5cardstud fujitzee texasholdem fujibarrage fujiblast mule)
[ -d "$CH/build/fixtures/irata" ] || "$CH/tools/fixtures.sh" "$CH/build/fixtures/irata"
"$HERE/build-servers.sh" > /dev/null || { echo "shoot-all: servers did not build" >&2; exit 1; }
# The games run side by side: each has its own namespaces, server port and fujinet-pc, and
# the TLS certificate is made once for all four card servers.
"$HERE/tools/mkcerts.sh" "$HERE/build/tls" 5card.carr-designs.com battleship.carr-designs.com \
    fujitzee.carr-designs.com th.carr-designs.com > /dev/null
one() {
    local g="$1" r n=0
    if "$HERE/tools/shoot.sh" "$HERE/$g.steps" "$OUT/$g" > /dev/null 2>&1; then r=PASS; else r=FAIL; fi
    rm -f "$HERE/../screens/g-$g-"*.svg
    for v in "$OUT/$g"/*.vram; do
        [ -e "$v" ] || continue
        python3 "$CH/tools/chf2svg.py" "$v" "$HERE/../screens/g-$g-$(basename "$v" .vram).svg"
        n=$((n + 1))
    done
    echo "$g: $r, $n screens" > "$OUT/$g.result"
}
mkdir -p "$OUT"
for g in "${games[@]}"; do rm -f "$OUT/$g.result"; one "$g" & sleep 3; done
wait
bad=0
for g in "${games[@]}"; do
    cat "$OUT/$g.result"
    grep -q ": PASS," "$OUT/$g.result" || bad=1
done
exit $bad
