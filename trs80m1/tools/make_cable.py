#!/usr/bin/env python3
"""The 40-wire ribbon, its connectors, and the scenes they tie together.

A flat 40-wire ribbon (50.8 mm wide) bends only about its width, so each run is a
centre line in the (y, z) plane swept across x. Wire 1's red stripe is drawn as a
dark band on the ribbon's +X edge. The connectors:
  - a card-edge IDC connector on the keyboard unit's expansion edge (and on an EI's),
    the ribbon crimped across its back face and leaving it at the TOP: the way the
    Rev0 README tells you to plug it, upside down from Tandy's own cables. Seen from
    the Model I's rear, the stripe is then at the LEFT (edge pins 1-2);
  - the card's 2x20 IDC socket in the case's west wall, stripe at header pin 1 (the
    south end).

Scenes (each a set of STLs named SCENE_*.stl in OUTDIR, the card and the Model I
parts placed): `sys` (keyboard unit, Video Display, the card behind the keyboard
unit's left rear, a 15 cm ribbon), `rear` (the keyboard unit's rear left, the
connector plugged on, the ribbon going up and away), `daisy` (three connectors on
one ribbon: the keyboard unit, the card on top of a real Expansion Interface, and
the EI's own edge).

Needs make_m1.py's and make_card.py's STLs in OUTDIR first.
Run:  python3 make_cable.py OUTDIR
"""
import os
import sys

import numpy as np

from make_m1 import EDGE_X, EDGE_Z, KU_D
from stlkit import box, load_stl, place, ribbon, save_stl

WIDTH = 40 * 1.27                    # the ribbon
STRIPE = 2.8                         # the stripe band, drawn a little wider than a wire
X0, X1 = EDGE_X - WIDTH / 2, EDGE_X + WIDTH / 2
CARD_PARTS = ("card_tray", "card_lid", "card_pcb", "card_dark", "card_light", "card_metal")
# the card's 2x20 socket in the case frame (see make_card.py): it fills the west wall's
# opening, centred on the header (board y 78), its back face at case x 38.6
SOCK_Y, SOCK_BACK = -78.0, 38.6


def strip(path):
    """One run: the ribbon in five bands of eight wires, alternate bands as two
    parts so the renderer draws a line between them (it reads as ribbon cable),
    and the stripe."""
    band = WIDTH / 5
    edges = [X0 + i * band for i in range(5)] + [X1 - STRIPE]
    odd, even = [], []
    for i in range(5):
        (odd if i % 2 == 0 else even).extend(ribbon(path, edges[i], edges[i + 1]))
    return odd, even, ribbon(path, X1 - STRIPE, X1)


def edge_connector(y_face, z_mid, outward):
    """A card-edge IDC connector pushed onto an edge that stands out of a face at
    y_face toward `outward` (+1 = +Y, the keyboard unit's back; -1 = -Y, an EI's
    front). Returns (body, cover, y of the ribbon's centre line on its back)."""
    s = outward
    ya, yb = sorted((y_face + s * 0.6, y_face + s * 13.0))
    body = box(EDGE_X - 31, EDGE_X + 31, ya, yb, z_mid - 7.0, z_mid + 7.0)
    ca, cb = sorted((y_face + s * 13.0, y_face + s * 16.0))
    cover = box(EDGE_X - 30, EDGE_X + 30, ca, cb, z_mid - 6.0, z_mid + 6.0)
    return body, cover, y_face + s * 16.5


def card_socket():
    """The 2x20 IDC socket in the case frame: (body, cover)."""
    body = box(40.6, 52.0, SOCK_Y - 28.5, SOCK_Y + 28.5, 7.7, 15.4)
    cover = box(SOCK_BACK, 40.6, SOCK_Y - 27.5, SOCK_Y + 27.5, 8.0, 15.1)
    return body, cover


def placed_card(out, rot, offset):
    """The card's parts and its socket, turned and moved into a scene."""
    parts = {name: place(load_stl(os.path.join(out, name + ".stl")), rot, offset)
             for name in CARD_PARTS}
    body, cover = card_socket()
    parts["sock_body"] = place(body, rot, offset)
    parts["sock_cover"] = place(cover, rot, offset)
    return parts


def card_offset(y_ribbon, z):
    """Where the card goes, turned so its west wall faces -Y, for the ribbon's centre
    line to lie on its socket's back face at y_ribbon and the header to sit on
    EDGE_X: turning by +90 degrees takes case (x, y) to (-y, x)."""
    return (EDGE_X + SOCK_Y, y_ribbon - (SOCK_BACK - 0.5), z)


def write(out, scene, parts):
    for name, tris in parts.items():
        save_stl(os.path.join(out, f"{scene}_{name}.stl"), tris)


def scene_sys(out):
    body, cover, yk = edge_connector(KU_D, EDGE_Z, +1)
    y_s = yk + 40.0                                   # the socket's back face
    zb = EDGE_Z - 6.0
    path = [(yk, zb), (yk, 30), (yk, 55), (yk, 78), (y_s, 78), (y_s, 55), (y_s, 30), (y_s, 8.0)]
    rib, rib_b, stripe = strip(path)
    parts = placed_card(out, 90, card_offset(y_s, 0.0))
    parts.update({name: place(load_stl(os.path.join(out, name + ".stl")), 0, (175, 290, 0))
                  for name in ("vd_case", "vd_front", "vd_glass", "vd_knobs")})
    parts.update(conn_body=body, conn_cover=cover, ribbon=rib, ribbon_b=rib_b, stripe=stripe)
    write(out, "sys", parts)


def scene_rear(out):
    body, cover, yk = edge_connector(KU_D, EDGE_Z, +1)
    zb = EDGE_Z - 6.0
    path = [(yk, zb), (yk, 30), (yk, 50), (yk, 66), (yk + 24, 66), (yk + 60, 66), (yk + 170, 66)]
    rib, rib_b, stripe = strip(path)
    write(out, "rear", dict(conn_body=body, conn_cover=cover, ribbon=rib, ribbon_b=rib_b, stripe=stripe))


def scene_daisy(out):
    kbody, kcover, yk = edge_connector(KU_D, EDGE_Z, +1)
    y_ei = 294.0                                      # the EI's front face
    ebody, ecover, ye = edge_connector(y_ei, 30.0, -1)
    ei = {name: place(load_stl(os.path.join(out, name + ".stl")), 0, (0, y_ei, 0))
          for name in ("ei_case", "ei_lid", "ei_board", "ei_fingers")}
    zb = EDGE_Z - 6.0
    path = [(yk, zb), (yk, 40), (yk, 90), (yk, 128), (ye, 128), (ye, 90), (ye, 40), (ye, 23.0)]
    rib, rib_b, stripe = strip(path)
    parts = placed_card(out, 90, card_offset(ye, 82.0))
    parts.update(ei)
    parts.update(k_conn_body=kbody, k_conn_cover=kcover, e_conn_body=ebody, e_conn_cover=ecover,
                 ribbon=rib, ribbon_b=rib_b, stripe=stripe)
    write(out, "daisy", parts)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    scene_sys(out)
    scene_rear(out)
    scene_daisy(out)
    print("make_cable: wrote the sys, rear and daisy scenes to", out)


if __name__ == "__main__":
    np.seterr(all="ignore")
    main()
