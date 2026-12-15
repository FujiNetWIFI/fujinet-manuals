#!/usr/bin/env python3
"""scr2svg.py IN.scr OUT.svg [--border N] [--flash 0|1] [--rows A:B] [--mono]

A Spectrum screen, as tools/shoot.sh's `shot` step keeps it (the 6912 bytes of SCREEN$,
then the border colour), as an SVG: every dot a square in the Spectrum's colours, so the
books print the screen the Spectrum drew.

- --border N: N dots of border round the 256 x 192 picture (default 16).
- --flash 1 (the default) draws FLASH cells the other way round, as the ROM's flashing
  cursor shows half the time; --flash 0 as they start.
- --rows A:B keeps character rows A to B-1 only, with no border: a part of a screen.
- --mono: black ink on white paper whatever the attributes, as the 1982 books printed
  their screens.

Dots of one colour are joined into rectangles, rows then columns, and each colour is one
path, so a screen of text stays small.
"""
import argparse

# Normal and BRIGHT, black to white, as MAME's spectrum palette (C0h and FFh). White paper
# is printed as the page: the 1982 books' screens were black on white.
NORMAL = 0xC0
WHITE = "#ffffff"


def colour(index, bright):
    if index == 7:
        return WHITE
    level = 0xFF if bright else NORMAL
    red = level if index & 2 else 0
    green = level if index & 4 else 0
    blue = level if index & 1 else 0
    return "#%02x%02x%02x" % (red, green, blue)


def pixel_row_address(ypos):
    return ((ypos & 0xC0) << 5) | ((ypos & 0x07) << 8) | ((ypos & 0x38) << 2)


def dots(scr, flash, mono, row0, row1):
    """(colour of every dot) as rows of 256, for character rows row0..row1-1."""
    grid = []
    for ypos in range(row0 * 8, row1 * 8):
        line = []
        base = pixel_row_address(ypos)
        for col in range(32):
            attr = scr[6144 + (ypos // 8) * 32 + col]
            ink, paper = attr & 7, (attr >> 3) & 7
            bright = bool(attr & 0x40)
            if attr & 0x80 and flash:
                ink, paper = paper, ink
            if mono:
                inked, papered = "#000000", WHITE
                if attr & 0x80 and flash:
                    inked, papered = papered, inked
            else:
                inked, papered = colour(ink, bright), colour(paper, bright)
            byte = scr[base + col]
            for bit in range(8):
                line.append(inked if byte & (0x80 >> bit) else papered)
        grid.append(line)
    return grid


def rectangles(grid, offset_x, offset_y):
    """{colour: [(x, y, w, h)]}: runs along each row, stacked where they repeat."""
    open_runs = {}      # (x, w, colour) -> [x, y, w, h]
    done = {}
    for ypos, line in enumerate(grid):
        runs = []
        start = 0
        for xpos in range(1, len(line) + 1):
            if xpos == len(line) or line[xpos] != line[start]:
                runs.append((start, xpos - start, line[start]))
                start = xpos
        now = {}
        for run in runs:
            rect = open_runs.pop(run, None)
            if rect is None:
                rect = [run[0] + offset_x, ypos + offset_y, run[1], 0]
            rect[3] += 1
            now[run] = rect
        for run, rect in open_runs.items():
            done.setdefault(run[2], []).append(rect)
        open_runs = now
    for run, rect in open_runs.items():
        done.setdefault(run[2], []).append(rect)
    return done


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("scr")
    parser.add_argument("svg")
    parser.add_argument("--border", type=int, default=16)
    parser.add_argument("--flash", type=int, default=1)
    parser.add_argument("--rows", default=None)
    parser.add_argument("--mono", action="store_true")
    args = parser.parse_args()
    scr = open(args.scr, "rb").read()
    assert len(scr) in (6912, 6913), "%s: not a screen" % args.scr
    border_index = scr[6912] if len(scr) > 6912 else 7
    row0, row1 = 0, 24
    border = args.border
    if args.rows:
        row0, row1 = (int(part) for part in args.rows.split(":"))
        border = 0
    width, height = 256 + 2 * border, (row1 - row0) * 8 + 2 * border
    grid = dots(scr, args.flash, args.mono, row0, row1)
    parts = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%d" height="%d" '
             'shape-rendering="crispEdges">' % (width, height, width, height)]
    if border:
        fill = WHITE if args.mono else colour(border_index, False)
        parts.append('<rect width="%d" height="%d" fill="%s"/>' % (width, height, fill))
    for fill, rects in sorted(rectangles(grid, border, border).items()):
        path = "".join("M%d %dh%dv%dh-%dz" % (x, y, w, h, w) for x, y, w, h in rects)
        parts.append('<path fill="%s" d="%s"/>' % (fill, path))
    parts.append("</svg>")
    with open(args.svg, "w") as out:
        out.write("\n".join(parts) + "\n")


if __name__ == "__main__":
    main()
