#!/usr/bin/env python3
"""make_cover.py OUTDIR -- the two covers' paintings, as JPEGs at A5 and 300 dpi.

The 1982 books wore full-bleed airbrushed paintings: an orange city of the future on the
Introduction, a red sunset on BASIC Programming. These are new pictures in that manner,
made from gradients, shapes, blur and grain, with a seed so they come out the same each
time:
  cover-intro.jpg  a city of towers at dusk, lit windows, a mast sending rings out over it
  cover-prog.jpg   the sun going down into the sea behind a headland and its radio mast
Needs numpy and Pillow.
"""
import math
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H = 1748, 2480


def gradient(stops):
    """A vertical gradient: stops are (y fraction, (r, g, b))."""
    ys = np.linspace(0, 1, H)
    out = np.zeros((H, W, 3), dtype=np.float32)
    for channel in range(3):
        col = np.interp(ys, [s[0] for s in stops], [s[1][channel] for s in stops])
        out[:, :, channel] = col[:, None]
    return out


def to_image(arr):
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), "RGB")


def glow(base, centre, radius, colour, strength):
    yy, xx = np.mgrid[0:H, 0:W]
    dist = np.hypot(xx - centre[0], yy - centre[1]) / radius
    amount = np.exp(-dist ** 2) * strength
    base += amount[:, :, None] * (np.array(colour, dtype=np.float32) - base)
    return base


def grain(img, amount, seed):
    rng = np.random.default_rng(seed)
    arr = np.asarray(img).astype(np.float32)
    noise = rng.normal(0, amount, (H, W, 1))
    return to_image(arr + noise)


def layer_paste(img, mask_draw_fn, colour, blur=0):
    mask = Image.new("L", (W, H), 0)
    mask_draw_fn(ImageDraw.Draw(mask))
    if blur:
        mask = mask.filter(ImageFilter.GaussianBlur(blur))
    solid = Image.new("RGB", (W, H), colour)
    img.paste(solid, (0, 0), mask)


def city(path):
    rng = np.random.default_rng(1982)
    sky = gradient([(0.0, (46, 12, 6)), (0.28, (122, 30, 8)), (0.52, (214, 86, 18)),
                    (0.66, (246, 168, 64)), (0.72, (252, 214, 140)), (1.0, (40, 12, 4))])
    sky = glow(sky, (W * 0.36, H * 0.63), W * 0.34, (255, 226, 160), 0.75)
    img = to_image(sky)
    horizon = int(H * 0.72)
    # the sun
    layer_paste(img, lambda d: d.ellipse((W * 0.36 - 230, H * 0.63 - 230, W * 0.36 + 230,
                                          H * 0.63 + 230), fill=255), (255, 236, 190), blur=6)
    # far towers, hazy
    def far(d):
        x = -40
        while x < W:
            w = rng.integers(40, 120)
            h = rng.integers(60, 330)
            d.rectangle((x, horizon - h, x + w, horizon + 10), fill=255)
            x += w + rng.integers(-10, 30)
    layer_paste(img, far, (196, 96, 46), blur=3)
    # near towers: tall, dark, lit windows, a few masts
    towers = []

    def near(d):
        x = -30
        while x < W:
            w = int(rng.integers(90, 230))
            h = int(rng.integers(200, 1050))
            if abs(x + w / 2 - W * 0.36) < 260:
                h = int(h * 0.45)          # keep the sun clear
            top = horizon + 120 - h
            d.rectangle((x, top, x + w, H), fill=255)
            if rng.random() < 0.35:
                d.rectangle((x + w // 2 - 4, top - 160, x + w // 2 + 4, top), fill=255)
            towers.append((x, top, w))
            x += w + int(rng.integers(8, 60))
    layer_paste(img, near, (34, 10, 6), blur=1.2)
    rim = Image.new("L", (W, H), 0)
    rdraw = ImageDraw.Draw(rim)
    sun_x = W * 0.36
    for x, top, w in towers:
        if x + w < sun_x:
            rdraw.rectangle((x + w - 12, top, x + w, H), fill=150)
        elif x > sun_x:
            rdraw.rectangle((x, top, x + 12, H), fill=150)
        rdraw.rectangle((x, top, x + w, top + 6), fill=110)
    fade = Image.linear_gradient("L").resize((W, H))      # 0 at the top, 255 at the foot
    rim = Image.composite(Image.new("L", (W, H), 0), rim, fade.point(lambda v: min(255, v * 2)))
    img.paste(Image.new("RGB", (W, H), (255, 150, 64)), (0, 0), rim.filter(
        ImageFilter.GaussianBlur(4)))
    draw = ImageDraw.Draw(img)
    for x, top, w in towers:
        for wy in range(top + 30, H - 330, 36):
            for wx in range(x + 14, x + w - 14, 26):
                if rng.random() < 0.22:
                    lum = int(rng.integers(170, 255))
                    draw.rectangle((wx, wy, wx + 9, wy + 14), fill=(255, lum, 90))
    # the mast and its rings, over the tallest tower right of the sun
    right = [t for t in towers if t[0] > W * 0.6]
    mx, mtop, mw = min(right, key=lambda t: t[1]) if right else (W * 0.75, H * 0.3, 120)
    cx, cy = mx + mw / 2, mtop - 330
    draw.rectangle((cx - 6, cy, cx + 6, mtop), fill=(30, 9, 5))
    for k in range(1, 6):
        r = 90 * k
        ring = Image.new("L", (W, H), 0)
        ImageDraw.Draw(ring).arc((cx - r, cy - r, cx + r, cy + r), 200, 340, fill=255,
                                 width=9)
        ring = ring.filter(ImageFilter.GaussianBlur(3))
        img.paste(Image.new("RGB", (W, H), (255, 214, 120)), (0, 0),
                  ring.point(lambda v, k=k: int(v * (1.0 - 0.14 * k))))
    draw.ellipse((cx - 14, cy - 14, cx + 14, cy + 14), fill=(255, 240, 200))
    # the ground: a road of light lines running in to the city
    road = Image.new("L", (W, H), 0)
    rd = ImageDraw.Draw(road)
    vx, vy = W * 0.36, horizon + 140
    for k in range(-9, 10):
        rd.line((vx, vy, vx + k * 260, H + 40), fill=120, width=4)
    for j in range(1, 9):
        y = vy + (H - vy) * (j / 9) ** 1.8
        rd.line((0, y, W, y), fill=70, width=3)
    road = road.filter(ImageFilter.GaussianBlur(2.5))
    shade = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shade).rectangle((0, int(H * 0.86), W, H), fill=255)
    road = Image.composite(road, Image.new("L", (W, H), 0), shade)
    img.paste(Image.new("RGB", (W, H), (250, 150, 50)), (0, 0), road)
    img = img.filter(ImageFilter.GaussianBlur(1.1))
    grain(img, 7, 7).save(path, quality=88)


def sunset(path):
    rng = np.random.default_rng(1983)
    horizon = int(H * 0.64)
    sky = gradient([(0.0, (38, 8, 26)), (0.22, (96, 18, 36)), (0.42, (186, 44, 34)),
                    (0.56, (236, 104, 40)), (0.64, (255, 196, 102)), (0.641, (60, 14, 18)),
                    (1.0, (14, 4, 8))])
    sky = glow(sky, (W * 0.46, horizon), W * 0.45, (255, 210, 130), 0.55)
    img = to_image(sky)
    # the sun, half down
    sun = Image.new("L", (W, H), 0)
    ImageDraw.Draw(sun).ellipse((W * 0.46 - 250, horizon - 250, W * 0.46 + 250,
                                 horizon + 250), fill=255)
    ImageDraw.Draw(sun).rectangle((0, horizon, W, H), fill=0)
    img.paste(Image.new("RGB", (W, H), (255, 228, 160)), (0, 0), sun.filter(
        ImageFilter.GaussianBlur(4)))
    # cloud bands, dark with lit undersides
    for k in range(9):
        y = int(H * (0.12 + 0.05 * k + rng.uniform(-0.015, 0.015)))
        x0 = int(rng.uniform(-300, W * 0.5))
        x1 = int(x0 + rng.uniform(W * 0.6, W * 1.2))
        thick = int(rng.uniform(28, 70))
        band = Image.new("L", (W, H), 0)
        ImageDraw.Draw(band).ellipse((x0, y - thick, x1, y + thick), fill=230)
        band = band.filter(ImageFilter.GaussianBlur(18))
        img.paste(Image.new("RGB", (W, H), (70, 14, 30)), (0, 0), band)
        lit = Image.new("L", (W, H), 0)
        ImageDraw.Draw(lit).ellipse((x0 + 60, y + thick - 16, x1 - 60, y + thick + 8),
                                    fill=200)
        img.paste(Image.new("RGB", (W, H), (255, 150, 70)), (0, 0),
                  lit.filter(ImageFilter.GaussianBlur(7)))
    # the sea: the sky's colour near the horizon, dark below, warm under the sun
    arr = np.asarray(img).astype(np.float32)
    ys = np.arange(H)[:, None]
    xs = np.arange(W)[None, :]
    depth = np.clip((ys - horizon) / (H - horizon), 0, 1)
    sea = np.zeros((H, W, 3), dtype=np.float32)
    for channel, (near_c, far_c) in enumerate(((214, 34), (96, 8), (62, 20))):
        sea[:, :, channel] = near_c + (far_c - near_c) * depth ** 0.55
    warm = np.exp(-((xs - W * 0.46) / (W * 0.28)) ** 2) * (1 - depth) ** 1.5
    sea += warm[:, :, None] * (np.array([255, 170, 90]) - sea) * 0.55
    below = (ys >= horizon)[:, :, None]
    img = to_image(np.where(below, sea, arr))
    # the sun's path on the sea
    draw = ImageDraw.Draw(img)
    for row in range(horizon + 8, H, 14):
        depth = (row - horizon) / (H - horizon)
        half = 230 * (1 - 0.35 * depth) + 260 * depth
        for _ in range(3):
            cx = W * 0.46 + rng.normal(0, half * 0.45)
            length = rng.uniform(30, 140) * (1 + depth)
            lum = int(255 * max(0.0, 1 - depth * 0.9) * rng.uniform(0.55, 1.0))
            draw.line((cx - length / 2, row, cx + length / 2, row),
                      fill=(255, min(255, lum), int(lum * 0.55)), width=4)
    # the headland and its mast, left
    land = Image.new("L", (W, H), 0)
    ld = ImageDraw.Draw(land)
    # a headland on the horizon: its foot just below the waterline, the sea in front of it
    pts = []
    for x in range(-20, 900, 10):
        rise = 210 * math.exp(-((x - 300) / 250) ** 2) + 60 * math.exp(-((x - 640) / 120) ** 2)
        rise *= min(1.0, (900 - x) / 180)
        rise += 8 * math.sin(x / 37.0) + 5 * math.sin(x / 13.0)
        pts.append((x, horizon + 6 - rise))
    pts += [(900, horizon + 14), (300, horizon + 30), (-20, horizon + 40)]
    ld.polygon(pts, fill=255)
    img.paste(Image.new("RGB", (W, H), (22, 6, 10)), (0, 0), land.filter(
        ImageFilter.GaussianBlur(1.5)))
    mast_x, mast_base, mast_top = 300, horizon - 160, horizon - 960
    for side in (-1, 1):
        draw.line((mast_x + side * 34, mast_base, mast_x + side * 4, mast_top), fill=(22, 6, 10),
                  width=8)
    for y in range(mast_base, mast_top, -70):
        frac = (mast_base - y) / (mast_base - mast_top)
        half = 34 - 30 * frac
        draw.line((mast_x - half, y, mast_x + half, y - 70), fill=(22, 6, 10), width=4)
        draw.line((mast_x + half, y, mast_x - half, y - 70), fill=(22, 6, 10), width=4)
    for k in range(1, 7):
        r = 110 * k
        ring = Image.new("L", (W, H), 0)
        ImageDraw.Draw(ring).arc((mast_x - r, mast_top - r, mast_x + r, mast_top + r), 290, 70,
                                 fill=255, width=8)
        ring = ring.filter(ImageFilter.GaussianBlur(3))
        img.paste(Image.new("RGB", (W, H), (255, 196, 120)), (0, 0),
                  ring.point(lambda v, k=k: int(v * (1.0 - 0.13 * k))))
    draw.ellipse((mast_x - 15, mast_top - 15, mast_x + 15, mast_top + 15), fill=(255, 90, 60))
    img = img.filter(ImageFilter.GaussianBlur(1.0))
    grain(img, 6, 8).save(path, quality=88)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    city(os.path.join(out, "cover-intro.jpg"))
    sunset(os.path.join(out, "cover-prog.jpg"))


if __name__ == "__main__":
    main()
