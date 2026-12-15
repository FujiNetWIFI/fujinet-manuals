#!/usr/bin/env python3
"""Build a parametric Challenger 1P, and the scene of it with the FujiNet card, for the
books' line art.

The C1P follows the user's photo of their own machine (fujinet-go-osi-desktop
tools/icons/reference/c1p-photo.png): a putty case with a low front deck carrying the
53 black keys and the space bar, a raised hood across the back with an aluminium
nameplate on its face (drawn blank: no Ohio Scientific marks), and side cheeks. The
proportions are roughly right, not measured: this is line art, not a replica.

The scene puts the FujiNet-C1P Rev0 card (fujinet-hardware's KiCad board, exported by
images.mk to card_*.stl) on the table at the C1P's right, a DIP-40 plug on its J1 with
the 40-wire ribbon running into the case, where the 600 board's J1 is, and a USB-C
cable from the card's north edge to a power adapter.

Frames (mm, Z up, the user sits at -Y): the C1P x 0..W, y 0..D, on z = 0.

Run:  python3 make_c1p.py STLDIR      (STLDIR holds card_*.stl; the C1P and scene go there)
"""
import os
import sys

import numpy as np

from stlkit import box, cyl, load_stl, place, prism_x, ribbon, save_stl

W, D = 383.0, 330.0          # case width and depth
Z_FRONT, Z_DECK = 38.0, 56.0  # the deck's height at the front edge and at the hood
Y_HOOD = 200.0               # the hood's face
Z_HOOD = 100.0
CHEEK = 14.0                 # the side cheeks' width
U = 19.05                    # key pitch

# The keyboard as on the photo: (row, first key's x offset in units, [(legend, width)])
ROWS = [
    (0, 1.35, [("1", 1)] * 12 + [("RUB", 1)]),
    (1, 0.45, [("ESC", 1)] + [("Q", 1)] * 10 + [("LF", 1), ("RET", 1.55)]),
    (2, 0.3, [("CTRL", 1)] + [("A", 1)] * 10 + [("SL", 1), ("REP", 1), ("BRK", 1)]),
    (3, 0.0, [("SHIFT", 1.55)] + [("Z", 1)] * 10 + [("SHIFT", 1.55)]),
]
KB_X0 = 62.0                 # the keyboard's left edge
KB_Y0 = 46.0                 # the bottom row's front edge
SPACE = (3.1, 9.4)           # the space bar: x offset and width, in units


def zs(y):
    """The deck's top at depth y."""
    return Z_FRONT + (min(y, Y_HOOD) / Y_HOOD) * (Z_DECK - Z_FRONT)


def keycap(x0, w, y0, d=U - 2.6, h=9.0):
    """A key standing on the deck: a skirt and a smaller top, tilted with the deck."""
    f = []
    zb = zs(y0 + d / 2)
    f += box(x0, x0 + w, y0, y0 + d, zb, zb + h * 0.55)
    f += box(x0 + 1.6, x0 + w - 1.6, y0 + 1.2, y0 + d - 2.2, zb + h * 0.55, zb + h)
    return f


def c1p():
    body, deck, keys, plate, cheeks = [], [], [], [], []
    # the case: the deck's wedge, then the hood across the back
    body += prism_x(CHEEK, W - CHEEK, [(0, 0), (0, Z_FRONT), (Y_HOOD, Z_DECK), (Y_HOOD, 0)])
    body += box(CHEEK, W - CHEEK, Y_HOOD, D, 0, Z_HOOD)
    # the side cheeks: a little proud of the deck, flush with the hood
    for x0 in (0, W - CHEEK):
        cheeks += prism_x(x0, x0 + CHEEK, [(0, 0), (0, Z_FRONT + 6), (Y_HOOD - 20, Z_DECK + 10),
                                           (Y_HOOD, Z_HOOD), (D, Z_HOOD), (D, 0)])
    # the keyboard's well: a darker plate the keys stand on
    kb_w = 14.4 * U
    deck += prism_x(KB_X0 - 6, KB_X0 + kb_w + 6,
                    [(KB_Y0 - U - 10, zs(KB_Y0 - U - 10) + 0.6),
                     (KB_Y0 + 4 * U + 6, zs(KB_Y0 + 4 * U + 6) + 0.6),
                     (KB_Y0 + 4 * U + 6, zs(KB_Y0 + 4 * U + 6) - 1),
                     (KB_Y0 - U - 10, zs(KB_Y0 - U - 10) - 1)])
    for row, off, row_keys in ROWS:
        y0 = KB_Y0 + (3 - row) * U
        x = KB_X0 + off * U
        for _, w in row_keys:
            keys += keycap(x + 1.3, w * U - 2.6, y0)
            x += w * U
    keys += keycap(KB_X0 + SPACE[0] * U, SPACE[1] * U, KB_Y0 - U + 1.0, d=U - 4.0)
    # the nameplate on the hood's face, blank
    plate += box(64, 64 + 230, Y_HOOD - 0.8, Y_HOOD + 0.2, 64, 92)
    # four screws along the deck's front, as on the photo
    for sx in (KB_X0 + 1.2 * U, KB_X0 + 12.6 * U):
        plate += cyl((sx, KB_Y0 - U - 5, zs(KB_Y0 - U - 5)),
                     (sx, KB_Y0 - U - 5, zs(KB_Y0 - U - 5) + 1.2), 3.2, seg=16)
    return dict(body=body, deck=deck, keys=keys, plate=plate, cheeks=cheeks)


CARD_X, CARD_Y, CARD_Z = 440.0, 120.0, 8.0   # the card's south-west corner, on spacers


def card_part(stldir, name):
    """A card_*.stl moved from KiCad's frame (x = pcb x, y = -pcb y) to the table."""
    t = load_stl(os.path.join(stldir, "card_%s.stl" % name)).reshape(-1, 3)
    t = t + np.array([CARD_X - 50.0, CARD_Y + 116.0, CARD_Z])
    return t.reshape(-1, 3, 3)


def to_world(px, py):
    """A pcb point (mm, y down) in the scene."""
    return CARD_X + (px - 50.0), CARD_Y + (116.0 - py)


def scene(stldir):
    parts = {n: card_part(stldir, n) for n in
             ("board", "silk", "sockets", "s3", "metal", "switch", "led", "parts")}
    # spacers under the four corner holes
    spacers = []
    for hx, hy in ((54, 44), (172, 44), (54, 112), (172, 112)):
        x, y = to_world(hx, hy)
        spacers += cyl((x, y, 0), (x, y, CARD_Z), 3.0, seg=16)
    # a DIP-40 plug on J1: pins 1-20 down the west row from pcb (53.5, 53.87), 15.24 mm rows
    jx0, jy0 = to_world(53.5 - 1.4, 53.87 - 2.5)
    jx1, jy1 = to_world(53.5 + 15.24 + 1.4, 53.87 + 19 * 2.54 + 2.5)
    z_sock = CARD_Z + 1.6 + 7.6           # the socket's top
    plug = box(jx0, jx1, jy1, jy0, z_sock, z_sock + 6.0)
    # the ribbon: 40 wires, 51 mm wide, out of the plug's top, folded west, down to the
    # table, and into the case's right side low down
    ymid = (jy0 + jy1) / 2
    rb_w = 40 * 1.27
    path = [(jx1 - 4, z_sock + 6.6), (jx0 - 8, z_sock + 8), (jx0 - 30, 6), (W + 30, 2.0),
            (W + 6, 16.0), (W - CHEEK - 4, 16.0)]
    # ribbon() runs its width along X and its path in (y, z): build it with the path along
    # Y, then turn it a quarter so the path runs along -X
    yz = [(x - jx1, z) for x, z in path]
    rib = ribbon(yz, -rb_w / 2, rb_w / 2, thick=1.1, steps=5)
    rib = place(rib, -90.0, (0, 0, 0))   # (x, y) -> (y, -x): the path now runs along X
    # after the turn a point (x=width, y=s) lands at (s, -width): shift into place
    rib = rib + np.array([jx1, ymid, 0])
    stripe_yz = yz
    stripe = ribbon(stripe_yz, -rb_w / 2, -rb_w / 2 + 2.5, thick=1.3, steps=5)
    stripe = place(stripe, -90.0, (0, 0, 0)) + np.array([jx1, ymid, 0])
    # the USB-C plug at the card's north edge, the cable, and a wall adapter
    ux, uy = to_world(132.0, 40.0)
    uz = CARD_Z + 3.2
    usb = []
    usb += box(ux - 6, ux + 6, uy, uy + 18, uz - 3.5, uz + 3.5)          # the plug
    pts = [(ux, uy + 18, uz), (ux, uy + 40, uz + 2), (ux + 20, uy + 80, 3),
           (ux + 70, uy + 110, 3), (ux + 110, uy + 118, 3)]
    for a, b in zip(pts, pts[1:]):
        usb += cyl(a, b, 2.2, seg=12)
    ax, ay = pts[-1][0], pts[-1][1]
    adapter = box(ax, ax + 46, ay - 22, ay + 22, 0, 30)
    for dy in (-6, 6):
        adapter += box(ax + 46, ax + 60, ay + dy - 1, ay + dy + 1, 13, 19)
    out = {"sys_" + k: v for k, v in parts.items()}
    out.update(sys_spacers=spacers, sys_plug=plug, sys_ribbon=rib, sys_stripe=stripe,
               sys_usb=usb, sys_adapter=adapter)
    return out


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    stldir = sys.argv[1]
    for name, tris in c1p().items():
        save_stl(os.path.join(stldir, "c1p_%s.stl" % name), tris)
    for name, tris in scene(stldir).items():
        save_stl(os.path.join(stldir, "%s.stl" % name), tris)


if __name__ == "__main__":
    main()
