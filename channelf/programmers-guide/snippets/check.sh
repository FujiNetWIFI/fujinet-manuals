#!/usr/bin/env bash
# check.sh -- assemble every snippet the guide's chapters print, each inside a
# skeleton program with the book's library, as listings/build.sh assembles a
# program. A snippet may use the labels SHOWIT, BELOW, NOTBELOW, R1BIG, FAR:
# the skeleton gives them a place to go.
set -euo pipefail
cd "$(dirname "$0")"
ASL="${ASL:-$HOME/asl/asl}"
mkdir -p ../build/snippets
n=0
for s in *.asm; do
    t="../build/snippets/${s%.asm}"
    {
        printf '\tCPU F3850\n\tINCLUDE "bookdefs.inc"\n\tORG FN_ROM_BASE\n\tDB 055H\n\tDB 000H\n'
        printf 'START:\n\tINCLUDE "%s"\n' "$PWD/$s"
        printf 'HALT:\tBR HALT\nSHOWIT:\tLR A,0\n\tPOP\nBELOW:\nNOTBELOW:\nR1BIG:\nFAR:\tBR HALT\n'
        printf '\tINCLUDE "booklib.inc"\n\tINCLUDE "font.inc"\n'
        printf '\tORG FN_ROM_BASE+FN_ROM_CLAIM\n\tDB "FUJI"\n\tEND\n'
    } > "$t.asm"
    (cd ../listings && "$ASL" "$PWD/$t.asm" -i . -o "$PWD/$t.p" -q) || { echo "snippets: $s FAILED"; exit 1; }
    n=$((n + 1))
done
echo "snippets: $n assembled"
