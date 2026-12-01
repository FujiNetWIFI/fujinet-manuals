#!/usr/bin/env python3
"""The FujiNet 5200 cartridge, from the hardware repo's own shell.

The two halves, the RESET plunger and the board are exported by OpenSCAD from
ATARI-5200/FujiNet-5200-Rev0/case/FujiNet-5200-Shell.scad (merged in hw #75
and #76), read with `git show` into build/hwcase, never written there.  The
book adds what the shell leaves to the board and the owner: the lights and
buttons behind their holes, the USB-C socket and the microSD slot in the top
wall, the screw heads, and a label in the shell's 66 x 34 mm recess.  The
label is the book's own design: no label has been published.

    python3 tools/make_cart.py ~/Workspace/fujinet-hardware origin/master build

Cartridge frame, millimetres (the shell's frame turned, a proper rotation):
    x  across the label, the player's right is +x (board x - 100)
    z  up from the edge connector's tip (150 - board y); the shell's open
       bottom is edge_in below it
    y  the label face at y = -(shell_d - z_f) faces -y, the player; the
       board's copper top (where the buttons and lights are) is at y = 0
Parts go to build/stl/c_<name>.stl; build/stl/cart.json has the marks.
"""
import json
import os
import re
import subprocess
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
from letters import ink_front, text_img  # noqa: E402
from stlkit import box, cat, cyl, load_stl, save_stl, tube  # noqa: E402

HW, REV, B = sys.argv[1], sys.argv[2], sys.argv[3]
OUT = os.path.join(B, "stl")
CASE = os.path.join(B, "hwcase")
os.makedirs(OUT, exist_ok=True)
os.makedirs(CASE, exist_ok=True)
DIR = "ATARI-5200/FujiNet-5200-Rev0/case/"
for f in ("FujiNet-5200-Shell.scad", "board-anchors.scad"):
    src = subprocess.run(["git", "-C", HW, "show", f"{REV}:{DIR}{f}"],
                         check=True, capture_output=True).stdout
    open(os.path.join(CASE, f), "wb").write(src)
rev = subprocess.run(["git", "-C", HW, "rev-parse", "--short", REV], check=True,
                     capture_output=True, text=True).stdout.strip()


def params(path):
    """Every `name = number;` or `name = [numbers];` at the file's top level."""
    p = {}
    text = re.sub(r"//[^\n]*", "", open(path).read())
    for m in re.finditer(r"(?<![\w.$])(\w+)\s*=\s*([-\d.\[\], ]+)(?=;)", text):
        try:
            p[m.group(1)] = json.loads(m.group(2).strip())
        except ValueError:
            pass
    return p


A = params(os.path.join(CASE, "board-anchors.scad"))
S = params(os.path.join(CASE, "FujiNet-5200-Shell.scad"))

# the shell's own exports, in its assembled frame
for mod in ("label_half", "back_half", "plunger_fitted", "board"):
    scad = os.path.join(CASE, mod + ".scad")
    open(scad, "w").write(f"use <FujiNet-5200-Shell.scad>\n{mod}();\n")
    subprocess.run(["openscad", "--export-format", "binstl", "-o",
                    os.path.join(CASE, mod + ".stl"), scad], check=True,
                   capture_output=True)

# ---- the shell's frame -> the book's -------------------------------------
PCB = A["pcb_t"]
z_b = (S["shell_d"] - PCB) / 2          # as the scad derives them
z_f = z_b + PCB
FACE = -(S["shell_d"] - z_f)            # the label face, book y
BACK = z_f                              # the back face, book y
y_top = A["pcb_y0"] - S["clr"] - S["lip"] - S["top_wall"]
TOP = A["pcb_y1"] - y_top               # the shell's top, book z
BASE = -S["edge_in"]                    # its open bottom
X1 = S["shell_w"] / 2


def cx(x):
    return x - 100.0


def cz(y):
    return A["pcb_y1"] - y


def by(Z):                              # shell Z -> book y
    return z_f - Z


def turn(tris):
    """(X, Y, Z) in the shell -> (x, y, z) in the book: X - 100, z_f - Z,
    Y + pcb_y1.  det = +1, so nothing is mirrored."""
    t = np.asarray(tris, dtype=np.float64).copy()
    X, Y, Z = t[..., 0].copy(), t[..., 1].copy(), t[..., 2].copy()
    t[..., 0], t[..., 1], t[..., 2] = X - 100.0, z_f - Z, Y + A["pcb_y1"]
    return t


parts = {}
parts["c_front"] = turn(load_stl(os.path.join(CASE, "label_half.stl")))
parts["c_rear"] = turn(load_stl(os.path.join(CASE, "back_half.stl")))
parts["c_button"] = turn(load_stl(os.path.join(CASE, "plunger_fitted.stl")))
parts["c_pcb"] = turn(load_stl(os.path.join(CASE, "board.stl")))

# the gold fingers, both faces, 3 mm up inside the open bottom
fing = []
for i in range(18):
    fx = (i - 8.5) * 2.54
    fing.append(box(fx - 0.85, fx + 0.85, -0.05, 0.0, 0.6, 7.6))
    fing.append(box(fx - 0.85, fx + 0.85, PCB, PCB + 0.05, 0.6, 7.6))
parts["c_fingers"] = cat(*fing)

# ---- behind the label face: what shows through its holes ----------------
inner = FACE + S["plate_f"]             # the label plate's inner face
pins = []
for k in ("sw_bootsel", "sw_s3_en", "sw_s3_boot"):
    p = A[k]
    pins.append(cyl((cx(p[0]), inner + 0.2, cz(p[1])),
                    (cx(p[0]), inner - 0.2, cz(p[1])), 1.15, seg=16))
parts["c_pinholes"] = cat(*pins)
# the lights, just under their windows (3.0 and 2.0 mm)
for k, name, d in (("led_ws", "c_led_white", 3.0), ("led_rp", "c_led_red", 2.0)):
    p = A[k]
    parts[name] = cyl((cx(p[0]), inner + 0.3, cz(p[1])),
                      (cx(p[0]), FACE + 0.35, cz(p[1])), d / 2 - 0.05, seg=24)

# ---- the label, in the recess -------------------------------------------
lw, lh = S["label"]
lx, lz = cx(S["label_c"][0]), cz(S["label_c"][1])
lt = S["label_t"]
paper = (FACE + 0.05, FACE + lt)        # the label: lt deep, 0.05 below the face
parts["c_label"] = box(lx - lw / 2 + 0.3, lx + lw / 2 - 0.3, *paper,
                       lz - lh / 2 + 0.3, lz + lh / 2 - 0.3)
ink = (FACE - 0.1, FACE + 0.06)         # printing: on the label's surface
bands = ["#e8553f", "#d9567f", "#9a5cb8", "#5a6fcf", "#3fa3b5", "#5cbb62",
         "#ecd447"]
# the rainbow stripe runs across the label under the lock-up, as on the
# cover: the colours change along it
sw = (lw - 0.6) / len(bands)
for i, _ in enumerate(bands):
    x0_ = lx - lw / 2 + 0.3 + i * sw
    parts[f"c_stripe{i}"] = box(x0_, x0_ + sw, *ink, lz - 1.6, lz + 1.6)
word = text_img("FUJINET", "Helvetica-Bold.ttf", 160)
num = text_img("5200", "AvantGardeGothic-Medium.otf", 160)
cap = 6.2                               # FUJINET's height on the label
nh = cap * num.height / word.height * 1.08
ww = cap * word.width / word.height
nw = nh * num.width / num.height
gap = 2.4
x0 = lx - (ww + gap + nw) / 2
parts["c_label_word"] = ink_front(word, x0 + ww / 2, lz + 8.4, cap, *ink)
parts["c_label_num"] = ink_front(num, x0 + ww + gap + nw / 2, lz + 8.4 + (nh - cap) / 2,
                                 nh, *ink)
tag = text_img("NETWORK ADAPTER CARTRIDGE", "Helvetica-Bold.ttf", 120, track=12)
parts["c_label_tag"] = ink_front(tag, lx, lz - 8.4, 2.4, *ink)

# ---- the top wall: the USB-C socket and the microSD slot -----------------
u = cx(A["usb_c"][0])
s = cx(A["microsd"][0])
ztop = cz(A["pcb_y0"])                  # the board's top edge
# the USB-C receptacle: 8.9 x 3.2, centred 1.6 above the copper; its mouth
usb_y = -1.6
parts["c_usb_socket"] = box(u - 4.45, u + 4.45, usb_y - 1.6, usb_y + 1.6,
                            ztop - 7.0, ztop + 0.3)
parts["c_ports"] = cat(
    box(u - 3.9, u + 3.9, usb_y - 1.05, usb_y + 1.05, ztop + 0.3, ztop + 0.32),
    box(s - 6.0, s + 6.0, -1.9, -0.9, ztop + 0.0, ztop + 0.05))
# a USB-C plug and its cable, for the power picture
plug = cat(box(u - 5.5, u + 5.5, usb_y - 3.2, usb_y + 3.2, TOP + 0.4, TOP + 15),
           cyl((u, usb_y, TOP + 15), (u, usb_y, TOP + 23), 2.6, r1=2.0))
parts["c_usb_plug"] = plug
parts["c_usb_metal"] = box(u - 4.1, u + 4.1, usb_y - 1.25, usb_y + 1.25,
                           ztop + 0.3, TOP + 0.4)
pts = [(u, usb_y, TOP + 23)]
for t in np.linspace(0, 1, 10)[1:]:
    pts.append((u + 18 * t ** 2, usb_y + 6 * t, TOP + 23 + 40 * t))
parts["c_usb_cable"] = tube(pts, 2.0)
# a microSD card (11 x 0.8), half in
parts["c_sd_card"] = box(s - 5.5, s + 5.5, -1.8, -1.0, ztop - 1.0, TOP + 6.0)

# screw heads, flush in their countersinks on the back
yc = A["pcb_y1"] + S["edge_in"]
corners = [(sx * S["corner_x"], cz(y)) for sx in (-1, 1)
           for y in (yc - S["corner_bot"], y_top + S["corner_top"])]
holes = [(cx(h[0]), cz(h[1])) for h in A["pcb_holes"]] + corners
parts["c_screws"] = cat(*[cyl((hx, BACK - 0.3, hz), (hx, BACK + 0.02, hz), 2.85,
                              seg=24) for hx, hz in holes])

for k, t in parts.items():
    save_stl(os.path.join(OUT, k + ".stl"), t)
anch = {k: [cx(A[k][0]), cz(A[k][1])] for k in
        ("sw_reset", "sw_bootsel", "sw_s3_en", "sw_s3_boot", "led_ws", "led_rp",
         "usb_c", "microsd", "esp32_ant")}
# points the figures label, in this frame
mk = {"reset": [anch["sw_reset"][0], FACE - S["proud"], anch["sw_reset"][1]],
      "pinholes": [(anch["sw_bootsel"][0] + anch["sw_s3_en"][0]) / 2, FACE,
                   (anch["sw_bootsel"][1] + anch["sw_s3_en"][1]) / 2],
      "bootsel": [anch["sw_bootsel"][0], FACE, anch["sw_bootsel"][1]],
      "s3en": [anch["sw_s3_en"][0], FACE, anch["sw_s3_en"][1]],
      "s3boot": [anch["sw_s3_boot"][0], FACE, anch["sw_s3_boot"][1]],
      "led_ws": [anch["led_ws"][0], FACE, anch["led_ws"][1]],
      "led_rp": [anch["led_rp"][0], FACE, anch["led_rp"][1]],
      "label": [lx, FACE, lz], "label_top": [lx, FACE, lz + lh / 2],
      "notch": [s, FACE, TOP - 1.5],
      "usb": [u, usb_y, TOP], "sd": [s, -1.4, TOP], "plug": [u, usb_y, TOP + 8],
      "card": [s, -1.4, TOP + 3], "fingers": [0.0, FACE, BASE + 2.0],
      "top": [0.0, 0.0, TOP], "side": [X1, 0.0, TOP - 20]}
json.dump({"shell_rev": rev, "FACE": FACE, "BACK": BACK, "PCB": PCB, "TOP": TOP,
           "BASE": BASE, "X1": X1, "label": [lw, lh], "bands": bands,
           "anchors": anch, "marks": mk},
          open(os.path.join(OUT, "cart.json"), "w"), indent=1)
print("wrote", len(parts), "cart parts to", OUT, "from the shell at", rev)
