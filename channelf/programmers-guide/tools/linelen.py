#!/usr/bin/env python3
"""linelen.py [FILE ...] -- every printed line of F8 source fits the page.

Checks listings/*.asm, listings/*.inc (not font.inc's generated tables) and
ref/*.asm by default: no line wider than 66 columns with tabs at every 8th,
as AS reads them and the book sets them. Exit 1 on any over.
"""
import glob
import sys
from pathlib import Path

PG = Path(__file__).resolve().parent.parent
WIDTH = 66
files = sys.argv[1:] or sorted(
    [f for f in glob.glob(str(PG / "listings" / "*.asm"))] +
    [f for f in glob.glob(str(PG / "listings" / "*.inc")) if not f.endswith("font.inc")] +
    glob.glob(str(PG / "ref" / "*.asm")))
over = 0
for f in files:
    for n, line in enumerate(Path(f).read_text().split("\n"), 1):
        w = len(line.expandtabs(8))
        if w > WIDTH:
            over += 1
            print("linelen: %s:%d is %d columns" % (Path(f).relative_to(PG), n, w))
print("linelen: %d files, %d lines over %d columns" % (len(files), over, WIDTH))
sys.exit(1 if over else 0)
