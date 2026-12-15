#!/usr/bin/env python3
"""mkfont.py ROMZIP OUT.ttf -- the ZX Spectrum's character set as a TrueType font.

Reads spectrum.rom (16K) out of MAME's spectrum.zip and outlines every dot of the 96
characters at 3D00h (codes 20h-7Fh, bit 7 the leftmost dot) as a square, so text set in it
is the text the Spectrum draws, dot for dot.

- Codes 20h-7Eh are also at their ASCII points, with two Spectrum differences: 5Eh is an
  up arrow and 60h is the pound sign. U+00A3 is the pound and U+00A9 the copyright (7Fh).
- Character n is at U+E000+n, its inverse (paper dots for ink) at U+E100+n: the flashing
  cursor letters the books print as the ROM shows them half the time.
- The block graphics 80h-8Fh (quarters of the cell) are at U+E080-U+E08F.
- The cell is one em square (8 x 128 units).
"""
import sys
import zipfile

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

DOT = 128
EM = 8 * DOT
SEAM = 2  # rows overlap by this many units, so no hairline shows between them
FONT = 0x3D00


def rom_font(path):
    with zipfile.ZipFile(path) as zf:
        rom = zf.read("spectrum.rom")
    assert len(rom) == 16384, "spectrum.rom should be 16K"
    font = rom[FONT:FONT + 96 * 8]
    assert font[9] == 0x10 and font[0x80] == 0x00, "no character set at 3D00h"
    return font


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


def block(code):
    """80h-8Fh: bit 0 top right, 1 top left, 2 bottom right, 3 bottom left."""
    q = code & 0x0F
    rows = []
    for r in range(8):
        left = q & (2 if r < 4 else 8)
        right = q & (1 if r < 4 else 4)
        rows.append((0xF0 if left else 0) | (0x0F if right else 0))
    return rows


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    font = rom_font(sys.argv[1])
    names = [".notdef"]
    glyphs = {".notdef": TTGlyphPen(None).glyph()}
    cmap = {}
    for code in range(0x20, 0x80):
        rows = list(font[(code - 0x20) * 8:(code - 0x20) * 8 + 8])
        name, inv = "c%02X" % code, "i%02X" % code
        names += [name, inv]
        glyphs[name] = glyph(rows)
        glyphs[inv] = glyph([b ^ 0xFF for b in rows])
        cmap[0xE000 + code] = name
        cmap[0xE100 + code] = inv
        if code < 0x7F:
            cmap[code] = name
    cmap[0xA3] = "c60"
    cmap[0xA9] = "c7F"
    cmap[0x2191] = "c5E"
    for code in range(0x80, 0x90):
        name = "c%02X" % code
        names.append(name)
        glyphs[name] = glyph(block(code))
        cmap[0xE000 + code] = name

    fb = FontBuilder(EM, isTTF=True)
    fb.setupGlyphOrder(names)
    fb.setupCharacterMap(cmap)
    fb.setupGlyf(glyphs)
    fb.setupHorizontalMetrics({name: (EM, 0) for name in names})
    fb.setupHorizontalHeader(ascent=EM, descent=0)
    fb.setupOS2(sTypoAscender=EM, sTypoDescender=0, sTypoLineGap=0, usWinAscent=EM,
                usWinDescent=0, sxHeight=5 * DOT, sCapHeight=6 * DOT)
    fb.setupNameTable({
        "familyName": "ZX Spectrum ROM",
        "styleName": "Regular",
        "uniqueFontIdentifier": "ZXSpectrumROM-3D00",
        "fullName": "ZX Spectrum ROM",
        "psName": "ZXSpectrumROM-Regular",
        "version": "Version 1.0",
        "description": "Dot outlines of the ZX Spectrum ROM's character set at 3D00h, made by "
                       "fujinet-manuals zxspectrum/tools/mkfont.py for the FujiNet books. "
                       "Character n is at U+E000+n, its inverse at U+E100+n.",
    })
    fb.setupPost(isFixedPitch=1)
    fb.save(sys.argv[2])


if __name__ == "__main__":
    main()
