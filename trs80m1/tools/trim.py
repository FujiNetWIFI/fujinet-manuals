#!/usr/bin/env python3
"""Trim each PNG to its drawing (plus a small margin) and store it small: a
64-colour palette, which line art in a few greys loses nothing to.

Run:  python3 trim.py FILE.png...
"""
import sys

import numpy as np
from PIL import Image

MARGIN = 10


def trim(path):
    img = Image.open(path)
    arr = np.asarray(img.convert("RGBA"))
    if img.mode == "RGBA":
        ink = arr[:, :, 3] > 0
    else:
        ink = (arr[:, :, :3] < 250).any(axis=2)
    ys, xs = np.nonzero(ink)
    x0, x1 = max(xs.min() - MARGIN, 0), min(xs.max() + MARGIN + 1, arr.shape[1])
    y0, y1 = max(ys.min() - MARGIN, 0), min(ys.max() + MARGIN + 1, arr.shape[0])
    img = img.crop((x0, y0, x1, y1))
    if img.mode == "RGBA":
        img = img.quantize(64, method=Image.Quantize.FASTOCTREE)
    else:
        img = img.convert("RGB").quantize(64)
    img.save(path, optimize=True)
    print(f"trim: {path} {img.width}x{img.height}")


for name in sys.argv[1:]:
    trim(name)
