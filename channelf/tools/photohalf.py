#!/usr/bin/env python3
"""photohalf.py IN OUT.png [--crop x0,y0,x1,y1] [--width 1600] [--cell 6] [--gamma 1.0]
[--ink 231f1e] [--paper none|RRGGBB] -- a photograph as the booklet printed one.

Fairchild's booklet ran its photographs as one-colour halftones: a 45-degree screen of round
dots, in black on the cream stock, or in black over the green of the contents page. This
does the same: the dots in --ink, and between them --paper, or nothing (a transparent PNG,
so the page's own green shows through, as the second ink did).
"""
import argparse

import numpy as np
from PIL import Image


def screen(h, w, cell):
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    u = (xx + yy) / (cell * np.sqrt(2))
    v = (xx - yy) / (cell * np.sqrt(2))
    du, dv = u - np.round(u), v - np.round(v)
    spot = (np.cos(2 * np.pi * du) + np.cos(2 * np.pi * dv)) / 4 + 0.5
    return 1.0 - spot


def hexrgb(s):
    return tuple(int(s[i:i + 2], 16) for i in (0, 2, 4))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--crop")
    ap.add_argument("--width", type=int, default=1600)
    ap.add_argument("--cell", type=float, default=6.0)
    ap.add_argument("--gamma", type=float, default=1.0)
    ap.add_argument("--contrast", type=float, default=1.0)
    ap.add_argument("--ink", default="231f1e")
    ap.add_argument("--paper", default="none")
    a = ap.parse_args()
    im = Image.open(a.src).convert("L")
    if a.crop:
        im = im.crop(tuple(int(v) for v in a.crop.split(",")))
    h = round(im.height * a.width / im.width)
    im = im.resize((a.width, h), Image.LANCZOS)
    g = np.asarray(im, dtype=np.float64) / 255.0
    g = np.clip((g - 0.5) * a.contrast + 0.5, 0, 1) ** a.gamma
    dark = (1.0 - g) > screen(h, a.width, a.cell)      # ink where the tone is darker
    out = np.zeros((h, a.width, 4), dtype=np.uint8)
    ink = hexrgb(a.ink)
    out[dark] = (*ink, 255)
    if a.paper != "none":
        out[~dark] = (*hexrgb(a.paper), 255)
    Image.fromarray(out, "RGBA").save(a.dst, optimize=True)


main()
