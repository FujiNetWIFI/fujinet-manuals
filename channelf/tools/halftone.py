#!/usr/bin/env python3
"""halftone.py IN.png OUT.png [--cell 7] [--lines 70] [--white 236] -- 1978 dot screens.

Turns a flat-shaded render (stl2png.py) into black and white the way the 1978 Users Manual
printed its drawings: outlines solid black, flat tones as a 45-degree clustered dot screen,
paper white. Transparent pixels become white.

  --cell   the screen's pitch in pixels (7 at 1600 px across a 6-inch plate is about 65 lpi)
  --lines  darker than this (0-255) is outline: solid black
  --white  lighter than this is paper: no dots
"""
import argparse

import numpy as np
from PIL import Image


def screen(h, w, cell):
    """A 45-degree clustered-dot threshold map, 0..1, the same size as the image."""
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float64)
    # rotate 45 degrees, then distance from the nearest cell centre
    u = (xx + yy) / (cell * np.sqrt(2))
    v = (xx - yy) / (cell * np.sqrt(2))
    du = u - np.round(u)
    dv = v - np.round(v)
    # round dots that grow into each other: cos-sum spot function, 0 (centre) .. 1 (corner)
    spot = (np.cos(2 * np.pi * du) + np.cos(2 * np.pi * dv)) / 4 + 0.5
    return 1.0 - spot


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--cell", type=float, default=7.0)
    ap.add_argument("--lines", type=int, default=70)
    ap.add_argument("--white", type=int, default=236)
    ap.add_argument("--gamma", type=float, default=1.0,
                    help="darken (<1) or lighten (>1) the tones before screening")
    ap.add_argument("--ink", default=None,
                    help="RRGGBB: dots in this colour on a transparent ground")
    a = ap.parse_args()

    im = Image.open(a.src).convert("RGBA")
    bg = Image.new("RGBA", im.size, (255, 255, 255, 255))
    gray = np.asarray(Image.alpha_composite(bg, im).convert("L"), dtype=np.float64)
    h, w = gray.shape
    ink = 1.0 - gray / 255.0                       # 0 paper .. 1 black
    ink = np.clip(ink, 0, 1) ** a.gamma
    th = screen(h, w, a.cell)
    out = np.where(ink > th, 0, 255)
    out[gray < a.lines] = 0
    out[gray >= a.white] = 255
    if a.ink:
        # the Channel F books: dots in the booklet's black, paper left transparent so the
        # cream stock (or the green page) shows between them
        r, g, b = (int(a.ink[i:i + 2], 16) for i in (0, 2, 4))
        rgba = np.zeros((h, w, 4), dtype=np.uint8)
        dots = out == 0
        rgba[dots] = (r, g, b, 255)
        Image.fromarray(rgba, "RGBA").save(a.dst, optimize=True)
        return
    Image.fromarray(out.astype(np.uint8), "L").save(a.dst)


if __name__ == "__main__":
    main()
