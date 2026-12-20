#!/usr/bin/env python3
"""Render a saved screen (screens/NAME.bin, 512 bytes from $0400) to PNG.

    tools/vdg2png.py screens/NAME.bin out.png [scale]

Semigraphics cells are drawn exactly (2x2 blocks per cell); text cells
as plain green or black blocks, which is all zbarimg needs to read a
QRCODE screen.
"""
import sys
from PIL import Image

COL = [(54, 169, 59), (201, 201, 62), (35, 35, 155), (155, 40, 50),
       (233, 231, 223), (58, 168, 156), (196, 73, 159), (208, 106, 38)]
BLACK = (13, 13, 13)

def render(buf, scale=8):
    img = Image.new("RGB", (64 * scale, 32 * scale), BLACK)
    px = img.load()
    for i, b in enumerate(buf[:512]):
        r, c = divmod(i, 32)
        for q, bit in enumerate((8, 4, 2, 1)):
            if b >= 0x80:
                col = COL[(b >> 4) & 7] if b & bit else BLACK
            else:
                col = BLACK if b < 0x40 else COL[0]
            x0, y0 = (c * 2 + q % 2) * scale, (r * 2 + q // 2) * scale
            for y in range(y0, y0 + scale):
                for x in range(x0, x0 + scale):
                    px[x, y] = col
    return img

if __name__ == "__main__":
    s = int(sys.argv[3]) if len(sys.argv) > 3 else 8
    render(open(sys.argv[1], "rb").read(), s).save(sys.argv[2])
