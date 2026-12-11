#!/usr/bin/env python3
"""mkglyphs.py -- the board's glyphs for the cartridge's 36-column kernel.

    python3 tools/mkglyphs.py > src/boardglyph.inc
    python3 tools/mkglyphs.py --png out.png      # a picture of every glyph

A glyph is twelve bytes, one a scanline, and the cartridge draws each one in a
layer over a column PAIR: bit 6 is the leftmost pixel, bits 6-4 the even column's
cell, bit 3 the pixel between the two, bits 2-0 the odd column's cell
(FN_BLIT_K36GLYPH in fuji_mailbox.h). A pair shows the XOR of its two
columns, so a glyph that only draws in its own column's three pixels sits
beside anything at all in the other one.

Three families, in code order (the equates are in src/bsdefs.inc):

  $80-$9F  SMALL CELLS: two board rows in one character, 3 pixels by 5 lines
           each, the upper on lines 0-4 and the lower on lines 7-11, so the
           rows are seven lines apart all the way down a board (the kernel's
           two changeover lines finish the pitch). Code = $80 + side*16 +
           top*4 + bottom, side 0 for an even column and 1 for an odd one.
  $A0-$AF  THE SMALL CURSOR: a crosshair in one half, the other half
           unchanged. Code = $A0 + side*8 + half*4 + other.
  $B0-$B3  FLEET PIPS: a ship afloat (an outline, like your own hulls) or
           sunk (a cross). Code = $B0 + side*2 + sunk.
  $B4-$C5  BIG CELLS: one board cell a whole pair, for the two-seat target
           board and the placement board: water, miss, hit, the same three
           under the cursor's corners, and the hulls as ship segments --
           bow, middle and stern, across and down -- whole, then hit.

The small states are 0 water, 1 miss, 2 hull, 3 hit: a row has ONE ink, so
what a cell is has to be its shape.
"""
import sys

# ---- the small cell: 3 x 5 ------------------------------------------------
SMALL = {
    0: ["...",
        "...",
        ".#.",
        "...",
        "..."],             # water: a dot, so an empty board still shows
    1: ["...",
        "#.#",
        ".#.",
        "#.#",
        "..."],             # miss: a small cross
    2: ["###",
        "#.#",
        "#.#",
        "#.#",
        "###"],             # your hull: an outline
    3: ["###",
        "###",
        "###",
        "###",
        "###"],             # hit: solid
}
CURSOR = [".#.",
          ".#.",
          "###",
          ".#.",
          ".#."]            # the crosshair
PIP = {
    0: ["###",
        "#.#",
        "#.#",
        "#.#",
        "###"],             # afloat
    1: ["#.#",
        "#.#",
        ".#.",
        "#.#",
        "#.#"],             # sunk
}

# ---- the big cell: 6 x 11 on a 7 x 12 pair ----------------------------------
# The seventh pixel and the twelfth line stay dark: the pairs do not sit on an
# even pitch (vcs_k36.c: pairs 1, 3, 5, 13, 15 and 17 are a pixel right), and
# a cell that used all seven would touch its neighbour where the gap is zero.
# Hull segments are the exception on purpose: a ship should read as one
# piece, so its middle runs the full width and height.
BIGW, BIGH = 7, 12

def pad(rows, width=BIGW, height=BIGH):
    rows = [row.ljust(width, '.') for row in rows]
    return rows + ['.' * width] * (height - len(rows))

B_WATER = pad(["",
               "",
               "",
               "",
               "",
               "..##",
               "",
               "",
               "",
               "",
               ""])
B_MISS = pad(["",
              "",
              "..##",
              ".#..#",
              "#....#",
              "#....#",
              "#....#",
              ".#..#",
              "..##",
              "",
              ""])
B_HIT = pad(["",
             "#....#",
             "##..##",
             ".####",
             "######",
             "######",
             "######",
             ".####",
             "##..##",
             "#....#",
             ""])
B_CORNERS = pad(["##..##",
                 "#....#",
                 "",
                 "",
                 "",
                 "",
                 "",
                 "",
                 "",
                 "#....#",
                 "##..##"])

# Hulls across: a band on lines 3-8, pointed at the bow (left), square at the
# stern. Hulls down: a band in pixels 1-4, pointed at the bow (top).
H_ACROSS = {
    'bow':   pad(["", "", "",
                  "...####",
                  "..#####",
                  ".######",
                  ".######",
                  "..#####",
                  "...####"]),
    'mid':   pad(["", "", "",
                  "#######",
                  "#######",
                  "#######",
                  "#######",
                  "#######",
                  "#######"]),
    'stern': pad(["", "", "",
                  "#####",
                  "#####",
                  "#####",
                  "#####",
                  "#####",
                  "#####"]),
}
H_DOWN = {
    'bow':   pad(["",
                  "",
                  "..##",
                  ".####",
                  ".####",
                  "######",
                  "######",
                  "######",
                  "######",
                  "######",
                  "######",
                  "######"]),
    'mid':   pad(["######"] * 12),
    'stern': pad(["######"] * 10),
}
HIT_X = pad(["", "", "",
             "",
             ".#...#",
             "..#.#",
             "...#",
             "..#.#",
             ".#...#"])


def xor(first, second):
    return [''.join('#' if (left == '#') != (right == '#') else '.'
                    for left, right in zip(row1, row2))
            for row1, row2 in zip(first, second)]


def hitx(shape, down):
    """A hull that has been hit: the segment with a cross cut through it."""
    cut = HIT_X if not down else pad(["", "", "",
                                    ".#..#",
                                    "..##",
                                    "..##",
                                    ".#..#",
                                    "",
                                    ""])
    return xor(shape, cut)


def overlay(first, second):
    return [''.join('#' if '#' in (left, right) else '.'
                    for left, right in zip(row1, row2))
            for row1, row2 in zip(first, second)]


# ---- packing ---------------------------------------------------------------
def small(top, bottom, side):
    """A 7x12 layer from two 3x5 cells, in the even (0) or odd (1) column."""
    lines = top + ['...', '...'] + bottom
    assert len(lines) == 12
    out = []
    for row in lines:
        bits = int(row.replace('#', '1').replace('.', '0'), 2)
        out.append(bits << 4 if side == 0 else bits)
    return out


def pipglyph(pic, side):
    """A 3x5 pip on lines 3-7, centred on the row, in one column."""
    lines = ['...'] * 3 + pic + ['...'] * 4
    return [int(row.replace('#', '1').replace('.', '0'), 2) << (4 if side == 0 else 0)
            for row in lines]


def big(pic):
    assert len(pic) == BIGH and all(len(row) == BIGW for row in pic), pic
    return [int(row.replace('#', '1').replace('.', '0'), 2) for row in pic]


def glyphs():
    out = []
    for side in (0, 1):
        for upper in range(4):
            for lower in range(4):
                out.append((f"small {'LR'[side]} {upper}/{lower}",
                            small(SMALL[upper], SMALL[lower], side)))
    for side in (0, 1):
        for half in (0, 1):
            for other in range(4):
                top, bot = (CURSOR, SMALL[other]) if half == 0 else (SMALL[other], CURSOR)
                out.append((f"cursor {'LR'[side]} {'top' if half == 0 else 'bottom'} other {other}",
                            small(top, bot, side)))
    for side in (0, 1):
        for sunk in (0, 1):
            out.append((f"pip {'LR'[side]} {'sunk' if sunk else 'afloat'}",
                      pipglyph(PIP[sunk], side)))
    out.append(("big water", big(B_WATER)))
    out.append(("big miss", big(B_MISS)))
    out.append(("big hit", big(B_HIT)))
    out.append(("big cursor water", big(overlay(B_WATER, B_CORNERS))))
    out.append(("big cursor miss", big(overlay(B_MISS, B_CORNERS))))
    out.append(("big cursor hit", big(overlay(B_HIT, B_CORNERS))))
    for hit in (0, 1):
        for down, tab in ((0, H_ACROSS), (1, H_DOWN)):
            for part in ('bow', 'mid', 'stern'):
                pic = tab[part]
                if hit:
                    pic = hitx(pic, down)
                out.append((f"hull {'down' if down else 'across'} {part}"
                          + (" hit" if hit else ""), big(pic)))
    return out


def emit():
    table = glyphs()
    print("; boardglyph.inc -- GENERATED by tools/mkglyphs.py. Do not edit.")
    print(";")
    print("; The board, for the cartridge's 36-column kernel: loaded once by the")
    print("; cold start (bslobby.asm LGLYPH). '#' is lit in the row's ink.")
    print()
    print("GLYTAB:")
    for index, (name, rows) in enumerate(table):
        print(f"; ${0x80 + index:02X}  {name}")
        for bits in rows:
            pic = ''.join('#' if bits & (1 << (6 - col)) else '.' for col in range(7))
            print(f"        DB      %{bits:08b}       ; {pic}")
    print("GLYEND:")


def png(path):
    from PIL import Image
    table = glyphs()
    cols = 16
    scale = 4
    cellw, cellh = 9, 15
    img = Image.new('RGB', (cols * cellw * scale,
                            ((len(table) + cols - 1) // cols) * cellh * scale), (20, 40, 120))
    pixels = img.load()
    for index, (name, rows) in enumerate(table):
        left, top = (index % cols) * cellw, (index // cols) * cellh
        for line, bits in enumerate(rows):
            for col in range(7):
                if bits & (1 << (6 - col)):
                    for down in range(scale):
                        for across in range(scale):
                            pixels[(left + col) * scale + across,
                                   (top + line) * scale + down] = (255, 255, 255)
    img.save(path)


if __name__ == '__main__':
    if len(sys.argv) > 2 and sys.argv[1] == '--png':
        png(sys.argv[2])
    else:
        emit()
