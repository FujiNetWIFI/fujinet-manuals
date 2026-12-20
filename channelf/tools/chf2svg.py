#!/usr/bin/env python3
"""chf2svg.py IN.vram OUT.svg [--png OUT.png] -- a Channel F screen, dot for dot.

IN.vram is the console's video RAM as tools/chfdrive.lua's `shot` saves it: 64 rows of 128
pixels, a byte each, the low two bits the pixel's value. Each row's palette is chosen by the
values in its columns 125 and 126 (only bit 1 of each counts); the colours are MAME's
(src/mame/fairchild/channelf_v.cpp), which decodes them the same way.

The picture is the part a TV shows, columns 4-105 and rows 4-61 (102 x 58, MAME's visible
area), drawn at 4:3 as a TV shows it: a dot is about three quarters as wide as it is tall.
"""
import subprocess
import sys

PENS = ["#101010", "#fdfdfd", "#ff3153", "#02cc5d", "#4b3ff3", "#e0e0e0", "#91ffa6", "#ced0ff"]
BLACK, WHITE, RED, GREEN, BLUE, LTGRAY, LTGREEN, LTBLUE = range(8)
COLORMAP = [BLACK, WHITE, WHITE, WHITE,
            LTBLUE, BLUE, RED, GREEN,
            LTGRAY, BLUE, RED, GREEN,
            LTGREEN, BLUE, RED, GREEN]
X0, X1, Y0, Y1 = 4, 106, 4, 62          # visible columns [X0, X1), rows [Y0, Y1)
W = X1 - X0
H = W * 3 / 4                           # 4:3
DY = H / (Y1 - Y0)


def palette_offset(row):
    r1, r2 = row[125] & 3, row[126] & 3
    return ((r2 & 2) | (r1 >> 1)) << 2


def main():
    args = sys.argv[1:]
    png = None
    if "--png" in args:
        i = args.index("--png")
        png = args[i + 1]
        del args[i:i + 2]
    src, out = args
    data = open(src, "rb").read()
    if len(data) != 128 * 64:
        sys.exit("chf2svg: %s is %d bytes, not 8192" % (src, len(data)))
    rows = [data[y * 128:(y + 1) * 128] for y in range(64)]
    # the commonest colour is the ground; every run of another colour is a rectangle
    counts = {}
    cells = []
    for y in range(Y0, Y1):
        off = palette_offset(rows[y])
        line = [PENS[COLORMAP[off + (rows[y][x] & 3)]] for x in range(X0, X1)]
        cells.append(line)
        for c in line:
            counts[c] = counts.get(c, 0) + 1
    ground = max(counts, key=counts.get)
    # a margin in the ground colour all round, as a TV's picture runs past what the console
    # draws: the books' rounded screens then never clip a dot (4:3 kept)
    mx, my = 4, 3
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="%d %d %d %.4f" '
             'width="%dpt" height="%.2fpt" shape-rendering="crispEdges">'
             % (-mx, -my, W + 2 * mx, H + 2 * my, (W + 2 * mx) * 4, (H + 2 * my) * 4),
             '<rect x="%d" y="%d" width="%d" height="%.4f" fill="%s"/>'
             % (-mx, -my, W + 2 * mx, H + 2 * my, ground)]
    for j, line in enumerate(cells):
        x = 0
        while x < W:
            c = line[x]
            n = 1
            while x + n < W and line[x + n] == c:
                n += 1
            if c != ground:
                # a hair of overlap so no seam shows between abutting runs
                parts.append('<rect x="%d" y="%.4f" width="%.3f" height="%.4f" fill="%s"/>'
                             % (x, j * DY, n + 0.02, DY + 0.02, c))
            x += n
    parts.append("</svg>")
    open(out, "w").write("\n".join(parts) + "\n")
    if png:
        subprocess.run(["rsvg-convert", "-w", str((W + 8) * 6), "-o", png, out], check=True)


main()
