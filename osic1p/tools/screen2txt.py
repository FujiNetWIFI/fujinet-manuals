#!/usr/bin/env python3
"""screen2txt.py SHOT.bin [--whole] [--rows A:B] -- a C1P screen capture as text.

A shot is 1025 bytes from tools/c1pshots.lua: video RAM $D000-$D3FF, then the last byte
written to $D800 (bit 0: the 64-column 48x12 mode). Prints the part of the screen a TV
shows: 24x24 from row 4, column 5 of 32, or 48x12 from row 2, column 11 of 64; --whole
prints all of video RAM. The ROM's graphics print as the nearest Unicode block or line,
or a middle dot when there is none; the wiki edition uses this.
"""
import sys

# The few graphics the screens use, nearest Unicode; the rest print as a middle dot.
GRAPHICS = {
    0x80: "▁", 0x81: "▂", 0x82: "▃", 0x83: "▄", 0x84: "▅", 0x85: "▆", 0x86: "▇",
    0x87: "▏", 0x88: "▕", 0x8F: "▔", 0x9F: "▐", 0xA1: "█", 0xBB: "▒",
    0xCF: "┐", 0xD0: "┘", 0xD1: "└", 0xD2: "┌",
    0xE5: "♥", 0xE6: "♣", 0xE7: "♠", 0xE8: "♦",
}


def layout(shot):
    wide = len(shot) > 1024 and shot[1024] & 1
    return (64, 2, 11, 48, 12) if wide else (32, 4, 5, 24, 24)


def char(byte):
    if 0x20 <= byte < 0x7F:
        return chr(byte)
    return GRAPHICS.get(byte, "·")


def lines(shot, whole=False, rows=None):
    stride, row0, col0, width, height = layout(shot)
    if whole:
        row0, col0, width, height = 0, 0, stride, 1024 // stride
    out = []
    for r in range(row0, row0 + height):
        out.append("".join(char(shot[r * stride + c]) for c in range(col0, col0 + width)))
    if rows:
        out = out[rows[0]:rows[1]]
    return out


def main():
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    whole = "--whole" in args
    rows = None
    if "--rows" in args:
        a, b = args[args.index("--rows") + 1].split(":")
        rows = (int(a or 0), int(b) if b else None)
    path = [a for a in args if a.endswith(".bin")][0]
    shot = open(path, "rb").read()
    print("\n".join(l.rstrip() for l in lines(shot, whole, rows)))


if __name__ == "__main__":
    main()
