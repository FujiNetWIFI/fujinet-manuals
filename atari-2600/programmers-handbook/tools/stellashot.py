#!/usr/bin/env python3
"""stellashot.py out.png frame.ppm [frame2.ppm] -- a print-size screen from Stella.

vcsprobe's frames are 160 pixels a line, one per colour clock. The copy for the
book keeps every pixel sharp and gives it the television's shape: six device
pixels across for every three down. Given two consecutive frames (the 36-column
kernel draws half of every glyph a frame) a pixel is ink if it differs from its
scanline's most common colour in either frame."""
import sys
from collections import Counter

from PIL import Image

out = sys.argv[1]
frames = [Image.open(path).convert("RGB") for path in sys.argv[2:]]
width, height = frames[0].size
pixels = [frame.load() for frame in frames]
img = Image.new("RGB", (width, height))
dst = img.load()
for row in range(height):
    modes = [Counter(pix[col, row] for col in range(width)).most_common(1)[0][0]
             for pix in pixels]
    for col in range(width):
        colour = pixels[0][col, row]
        for pix, mode in zip(pixels, modes):
            if pix[col, row] != mode:
                colour = pix[col, row]
                break
        dst[col, row] = colour
img.resize((width * 6, height * 3), Image.NEAREST).save(out)
print("stellashot: %s (%dx%d from %d frame%s)" % (out, width * 6, height * 3, len(frames),
                                                "s" if len(frames) > 1 else ""))
