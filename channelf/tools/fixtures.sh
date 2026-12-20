#!/usr/bin/env bash
# fixtures.sh OUT -- a stand-in for apps.irata.online, for the rig's private TNFS server.
#
# Every name in tools/irata-tree.txt (the real server's listing on 2026-12-19) becomes a
# folder or a file. The files the books boot or copy are the real ones, from the cache
# (FIXCACHE, default ~/Workspace/fnpc-chf-manuals/cache/apps.irata.online), which is never
# committed; every other file is an empty placeholder, there only to be listed.
set -euo pipefail
OUT="$1"
CH="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="${FIXCACHE:-$HOME/Workspace/fnpc-chf-manuals/cache/apps.irata.online}"
rm -rf "$OUT"; mkdir -p "$OUT"
while IFS= read -r p; do
    case "$p" in "#"*|"") continue ;; esac
    if [[ "$p" == */ ]]; then
        mkdir -p "$OUT/$p"
    else
        mkdir -p "$OUT/$(dirname "$p")"
        if [ -f "$CACHE/$p" ]; then cp "$CACHE/$p" "$OUT/$p"; else : > "$OUT/$p"; fi
    fi
done < "$CH/tools/irata-tree.txt"
