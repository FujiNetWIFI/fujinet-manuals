#!/usr/bin/env python3
"""screen2txt.py SHOT.bin [ROWS] -- a Model I screen shot as plain text, for the wiki.

SHOT.bin is 1024 bytes of video RAM (tools/m1shots.lua). Characters print as a stock
Model I shows them: capitals only, 00h-1Fh as 40h-5Fh. The 2x3 graphics cells print as
'-' when only their middle row is lit (CONFIG's rules) and '#' otherwise. ROWS is
FIRST:LAST (0:16 by default). Trailing blanks are trimmed.
"""
import sys


def cell(byte):
    if byte < 0x20:
        byte += 0x40
    elif 0x60 <= byte < 0x80:
        byte -= 0x20
    if byte < 0x80:
        return chr(byte)
    bits = byte & 0x3F
    if bits == 0:
        return " "
    return "-" if bits == 0x0C else "#"


def main():
    data = open(sys.argv[1], "rb").read()
    first, last = (0, 16)
    if len(sys.argv) > 2:
        first, last = (int(v) for v in sys.argv[2].split(":"))
    lines = ["".join(cell(b) for b in data[r * 64:r * 64 + 64]).rstrip()
             for r in range(first, last)]
    while lines and not lines[-1]:
        lines.pop()
    print("\n".join(lines))


if __name__ == "__main__":
    main()
