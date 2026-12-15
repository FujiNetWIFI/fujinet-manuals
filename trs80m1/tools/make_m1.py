#!/usr/bin/env python3
"""Build a parametric TRS-80 Model I for the manuals' line art.

The keyboard unit (the long wedge with 53 typewriter keys and a 12-key pad, the
expansion edge at the left rear in its opening, the DIN sockets and POWER at the
back), the Video Display, and an Expansion Interface box, each as a few STLs so
stl2png.py can tone them apart. Proportions follow the real thing only roughly
(keyboard unit 16.5 x 8 x 2.4 in at the back): this is line art, not a replica.

Frames (mm, Z up, the user sits at -Y):
  keyboard unit  x 0..419, y 0..203 (front edge y = 0), on z = 0
  Video Display  x 0..380, y 0..330 (screen face y = 0), on z = 0
  Expansion Interface  x 0..305, y 0..230 (front y = 0), on z = 0
The expansion edge (keyboard unit) and the EI's edge are 58 mm tongues centred on
x = EDGE_X, their contacts on z = EDGE_Z; make_cable.py plugs connectors onto them.

Run:  python3 make_m1.py OUTDIR
"""
import os
import sys

from stlkit import box, cyl, prism_x, save_stl

KU_W, KU_D = 419.0, 203.0
Z_FRONT, Z_BACK, Y_SLOPE = 30.0, 60.0, 130.0
EDGE_X = 59.0            # centre of the expansion edge (and the EI's), along x
EDGE_Z = 15.0            # its board's mid-plane above the table
EDGE_W = 58.0            # the tongue's width: 2 x 20 contacts at 0.1 in, plus margins
EDGE_OUT = 10.0          # how far the tongue stands out of its opening
PITCH = 19.05


def zs(y):
    """Height of the keyboard unit's top surface at depth y."""
    return Z_FRONT + (min(y, Y_SLOPE) / Y_SLOPE) * (Z_BACK - Z_FRONT)


def slanted(x0, x1, y0, y1, lift, h, taper=0.0):
    """A block lying on the slope: its base `lift` over the surface, `h` tall."""
    return prism_x(x0, x1, [(y0, zs(y0) + lift), (y1, zs(y1) + lift),
                            (y1 - taper, zs(y1) + lift + h), (y0 + taper, zs(y0) + lift + h)])


def edge_tongue(fingers, board, x_mid, y_face, z_mid, outward):
    """A card edge standing out of a face at y_face, toward -Y (outward = -1) or
    +Y (+1): the board, and 20 contacts a side as thin strips."""
    y_tip = y_face + outward * EDGE_OUT
    ya, yb = sorted((y_face, y_tip))
    board += box(x_mid - EDGE_W / 2, x_mid + EDGE_W / 2, ya, yb, z_mid - 0.8, z_mid + 0.8)
    for i in range(20):
        cx = x_mid - 20 * 2.54 / 2 + (i + 0.5) * 2.54
        ga, gb = sorted((y_tip - outward * 7.5, y_tip - outward * 0.6))
        fingers += box(cx - 0.8, cx + 0.8, ga, gb, z_mid + 0.8, z_mid + 1.0)
        fingers += box(cx - 0.8, cx + 0.8, ga, gb, z_mid - 1.0, z_mid - 0.8)


def keyboard_unit(out):
    body, plate, well, keys, dark, board, fingers = [], [], [], [], [], [], []
    # the wedge
    body += prism_x(0, KU_W, [(0, 0), (0, Z_FRONT), (Y_SLOPE, Z_BACK), (KU_D, Z_BACK), (KU_D, 0)])
    # a shallow plinth line along the bottom, so the base reads as a separate part
    body += box(4, KU_W - 4, 3, KU_D - 3, -4, 0)
    # the light top panel: a slab on the slope and one on the flat, inset from the sides
    plate += slanted(6, KU_W - 6, 4, Y_SLOPE, 0.0, 0.8)
    plate += box(6, KU_W - 6, Y_SLOPE, KU_D - 6, Z_BACK, Z_BACK + 0.8)
    # the name plate, rear right
    plate += box(300, 404, 150, 188, Z_BACK + 0.8, Z_BACK + 1.6)
    # the dark key wells, main block and pad
    well += slanted(12, 286, 17, 117, 0.8, 0.6)
    well += slanted(318, 392, 36, 117, 0.8, 0.6)
    # 53 keys: four rows of 13 and the space bar
    ky = [28.0, 47.05, 66.1, 85.15, 104.2]
    x0s = [None, 30.3, 25.5, 20.8, 16.0]
    k = 17.0
    for row in range(1, 5):
        for col in range(13):
            x = x0s[row] + col * PITCH
            keys += slanted(x + 1, x + 1 + k, ky[row] - k / 2, ky[row] + k / 2, 1.4, 6.0, taper=1.6)
    keys += slanted(92, 236, ky[0] - k / 2, ky[0] + k / 2, 1.4, 6.0, taper=1.6)
    # the 12-key pad
    for row in range(1, 5):
        for col in range(3):
            x = 322 + col * PITCH
            keys += slanted(x + 1, x + 1 + k, ky[row] - k / 2, ky[row] + k / 2, 1.4, 6.0, taper=1.6)
    # the back: the expansion opening at the left rear, the board's edge standing out
    dark += box(EDGE_X - 42, EDGE_X + 42, KU_D, KU_D + 0.8, 5, 27)
    edge_tongue(fingers, board, EDGE_X, KU_D, EDGE_Z, +1)
    # DIN sockets: video, cassette, power
    for x in (236.0, 268.0, 300.0):
        dark += cyl((x, KU_D, 34), (x, KU_D + 1.6, 34), 8.0)
        body += cyl((x, KU_D, 34), (x, KU_D + 2.2, 34), 5.6)
    # POWER, rear right
    plate += box(372, 392, KU_D, KU_D + 7, 30, 42)
    for name, tris in (("m1_body", body), ("m1_plate", plate), ("m1_well", well),
                       ("m1_keys", keys), ("m1_dark", dark), ("m1_board", board),
                       ("m1_fingers", fingers)):
        save_stl(os.path.join(out, name + ".stl"), tris)


def video_display(out):
    case, front, glass, knobs = [], [], [], []
    W, D, H = 380.0, 330.0, 290.0
    case += box(0, W, 0, 230, 8, H)                      # the cabinet
    case += box(80, W - 80, 230, D, 50, H - 70)          # the tube's neck at the back
    case += box(24, W - 24, 18, 210, 0, 8)               # its plinth
    front += box(10, W - 10, -2.5, 0, 10, H - 10)        # the bezel
    glass += box(30, 284, -4.5, -1.5, 34, 258)           # the screen
    front += box(296, 360, -4.0, -2.0, 232, 252)         # the badge
    for z in (150.0, 108.0):                             # contrast, brightness
        knobs += cyl((328, -2, z), (328, -14, z), 11.0)
    for name, tris in (("vd_case", case), ("vd_front", front), ("vd_glass", glass),
                       ("vd_knobs", knobs)):
        save_stl(os.path.join(out, name + ".stl"), tris)


def expansion_interface(out):
    case, lid, board, fingers = [], [], [], []
    W, D, H = 305.0, 230.0, 82.0
    case += box(0, W, 0, D, 0, 56)
    lid += box(0, W, 0, D, 56.6, H)                      # the lid, a seam below it
    case += box(6, W - 6, 6, D - 6, 56, 56.6)
    # the keyboard unit's edge at the front left, like the keyboard unit's own
    edge_tongue(fingers, board, EDGE_X, 0.0, 30.0, -1)
    lid += box(EDGE_X - 40, EDGE_X + 40, -0.8, 0, 18, 42)
    for name, tris in (("ei_case", case), ("ei_lid", lid), ("ei_board", board),
                       ("ei_fingers", fingers)):
        save_stl(os.path.join(out, name + ".stl"), tris)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    os.makedirs(out, exist_ok=True)
    keyboard_unit(out)
    video_display(out)
    expansion_interface(out)
    print("make_m1: wrote the keyboard unit, Video Display and EI to", out)


if __name__ == "__main__":
    main()
