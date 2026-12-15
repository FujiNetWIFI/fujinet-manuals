#!/usr/bin/env python3
"""mkfont.py ROMZIP OUT.ttf -- the Challenger 1P's character generator as a TrueType font.

Reads chgsup2.u41 (2048 bytes: 256 characters of 8 rows, bit 7 the leftmost dot, as MAME's
sb2m600 draws them) out of MAME's sb2m600b.zip and outlines every dot as a square, so a
screen typeset in it is the screen the C1P draws, dot for dot.

- Character n is at U+E000+n. U+0020-U+007E also name the ROM's own ASCII cells, so plain
  text sets in it too.
- The cell is one em square (8 x 128 units). The C1P's dots are not square on a TV: the
  books stretch each row (common/osi.typ's osiscreen()), the font stays square.
"""
import sys
import zipfile

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

DOT = 128
EM = 8 * DOT
SEAM = 2  # rows overlap by this many units, so no hairline shows between them


def rom_bytes(path):
    with zipfile.ZipFile(path) as zf:
        return zf.read("chgsup2.u41")


def glyph(rows):
    pen = TTGlyphPen(None)
    for r, bits in enumerate(rows):
        top = EM - r * DOT
        bottom = top - DOT - (SEAM if r < 7 else 0)
        c = 0
        while c < 8:
            if bits & (0x80 >> c):
                start = c
                while c < 8 and bits & (0x80 >> c):
                    c += 1
                x0, x1 = start * DOT, c * DOT
                pen.moveTo((x0, bottom))
                pen.lineTo((x0, top))
                pen.lineTo((x1, top))
                pen.lineTo((x1, bottom))
                pen.closePath()
            else:
                c += 1
    return pen.glyph()


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    rom = rom_bytes(sys.argv[1])
    assert len(rom) == 2048, "chgsup2.u41 should be 2048 bytes"
    names = [".notdef"] + ["c%02X" % n for n in range(256)]
    glyphs = {".notdef": TTGlyphPen(None).glyph()}
    cmap = {}
    for n in range(256):
        glyphs["c%02X" % n] = glyph(rom[n * 8:n * 8 + 8])
        cmap[0xE000 + n] = "c%02X" % n
    for n in range(0x20, 0x7F):
        cmap[n] = "c%02X" % n

    fb = FontBuilder(EM, isTTF=True)
    fb.setupGlyphOrder(names)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics({name: (EM, 0) for name in names})
    fb.setupHorizontalHeader(ascent=EM, descent=0)
    fb.setupOS2(sTypoAscender=EM, sTypoDescender=0, sTypoLineGap=0, usWinAscent=EM,
                usWinDescent=0, sxHeight=6 * DOT, sCapHeight=7 * DOT)
    fb.setupNameTable({
        "familyName": "OSI C1P Screen",
        "styleName": "Regular",
        "uniqueFontIdentifier": "OSIC1PScreen-chgsup2",
        "fullName": "OSI C1P Screen",
        "psName": "OSIC1PScreen-Regular",
        "version": "Version 1.0",
        "description": "Dot outlines of the Challenger 1P character generator ROM chgsup2.u41, "
                       "made by fujinet-manuals osic1p/tools/mkfont.py for the FujiNet books' "
                       "screens. Character n is at U+E000+n.",
    })
    fb.setupPost(isFixedPitch=1)
    fb.save(sys.argv[2])


if __name__ == "__main__":
    main()
