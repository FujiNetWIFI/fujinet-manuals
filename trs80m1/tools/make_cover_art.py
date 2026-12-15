#!/usr/bin/env python3
"""make_cover_art.py IN.png OUT.png -- line art for the black cover.

Turns a black-on-white render into the cover's gray-on-black: ink becomes the
cover gray, white becomes transparent, the shading in between a fainter gray.
"""
import sys

from PIL import Image

GRAY = (0x9C, 0x9C, 0x9A)


def main():
    src, dst = sys.argv[1:3]
    img = Image.open(src).convert("RGBA")
    lum = img.convert("L")
    alpha = img.getchannel("A")
    # ink (dark) -> opaque gray; paper (light) -> clear
    ink = lum.point(lambda v: 255 - v)
    ink = Image.composite(ink, Image.new("L", img.size, 0), alpha)
    out = Image.new("RGBA", img.size, GRAY + (0,))
    out.putalpha(ink)
    out.save(dst, optimize=True)


if __name__ == "__main__":
    main()
