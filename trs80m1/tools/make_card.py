#!/usr/bin/env python3
"""The FujiNet-TRS80M1 Rev0 card in its printed case, for the line art.

Exports the tray and the lid (in place, the RESET plunger fitted) from the case's
OpenSCAD source, and generates what shows through the case's openings: the board,
the box header's shroud and pins in the west wall, the USB-C in the north wall, the
microSD in the south wall, the DIP switch under its window, and the two LEDs.
Everything is in the case's own frame (case/FujiNet-TRS80M1-Case.scad):
  X = board x (mm, west 50 .. east 150), Y = -(board y) (north +Y), Z up from the
  tray's underside; the board's F.Cu at z 7.1, the lid's top at z 18.7.
Positions come from case/board-anchors.scad (generated from the board).

Run:  python3 make_card.py OUTDIR [CASE_DIR]
"""
import os
import re
import subprocess
import sys

from stlkit import box, cyl, dome, save_stl

CASE = os.path.expanduser(
    "~/Workspace/fujinet-hardware/TRS-80-Model-I/FujiNet-TRS80M1-Rev0/case")
Z_B, Z_F, Z_TOP = 5.5, 7.1, 18.7          # B.Cu, F.Cu, the lid's top face


def anchors(case_dir):
    """The numbers this script needs from board-anchors.scad."""
    text = open(os.path.join(case_dir, "board-anchors.scad")).read()
    vals = {}
    for name in ("hdr_mouth", "usb_c", "microsd", "sw_dip", "led_status", "led_rp"):
        m = re.search(name + r"\s*=\s*\[([-\d.]+),\s*([-\d.]+)\]", text)
        vals[name] = (float(m.group(1)), float(m.group(2)))
    for name in ("hdr_len", "hdr_h"):
        vals[name] = float(re.search(name + r"\s*=\s*([-\d.]+)", text).group(1))
    return vals


def export_case(case_dir, out):
    """tray.stl and lid.stl (with the plunger) from OpenSCAD, in place."""
    lib = os.path.join(out, "case_lib.scad")
    src = open(os.path.join(case_dir, "FujiNet-TRS80M1-Case.scad")).read()
    src = src.split("// ---------------------------------------------------------------- output --")[0]
    src = src.replace("include <board-anchors.scad>",
                      "include <" + os.path.join(case_dir, "board-anchors.scad") + ">")
    open(lib, "w").write(src)
    for name, body in (("card_tray", "tray();"), ("card_lid", "lid();\nplunger_fitted();")):
        scad = os.path.join(out, name + ".scad")
        open(scad, "w").write("include <case_lib.scad>\n" + body + "\n")
        subprocess.run(["openscad", "-q", "-o", os.path.join(out, name + ".stl"), scad],
                       check=True)


def accents(a, out):
    pcb, dark, light, metal = [], [], [], []
    # the board, seen only through the openings
    pcb += box(50.2, 149.8, -115.8, -40.2, Z_B, Z_F)
    # the box header: a black shroud along the west edge, its mouth just past the board
    hx, hy = a["hdr_mouth"]
    y0, y1 = -hy - a["hdr_len"] / 2, -hy + a["hdr_len"] / 2
    z1 = Z_F + a["hdr_h"]
    dark += box(hx, hx + 9.0, y0, y1, Z_F, Z_F + 1.2)               # floor
    ym = (y0 + y1) / 2                                               # roof, its key slot
    dark += box(hx, hx + 9.0, y0, ym - 2.25, z1 - 1.2, z1)
    dark += box(hx, hx + 9.0, ym + 2.25, y1, z1 - 1.2, z1)
    dark += box(hx, hx + 9.0, y0, y0 + 1.6, Z_F, z1)                # ends
    dark += box(hx, hx + 9.0, y1 - 1.6, y1, Z_F, z1)
    dark += box(hx + 6.0, hx + 9.0, y0, y1, Z_F, z1)                # back wall
    zm = (Z_F + z1) / 2
    for i in range(20):                                              # 2 x 20 pins
        py = y0 + 4.5 + i * 2.54
        for pz in (zm - 1.27, zm + 1.27):
            light += box(hx + 1.5, hx + 6.0, py - 0.32, py + 0.32, pz - 0.32, pz + 0.32)
    # USB-C, north wall: a stadium shell, its tongue inside
    ux, uy = a["usb_c"]
    uz = Z_F + 1.63
    metal += box(ux - 3.3, ux + 3.3, -uy - 7.0, -uy, uz - 1.63, uz + 1.63)
    metal += cyl((ux - 3.3, -uy - 7.0, uz), (ux - 3.3, -uy, uz), 1.63, seg=16)
    metal += cyl((ux + 3.3, -uy - 7.0, uz), (ux + 3.3, -uy, uz), 1.63, seg=16)
    dark += box(ux - 3.6, ux + 3.6, -uy - 6.9, -uy + 0.2, uz - 1.1, uz + 1.1)
    light += box(ux - 2.6, ux + 2.6, -uy - 6.0, -uy - 0.4, uz - 0.35, uz + 0.35)
    # microSD, south wall: the socket and the latched card's edge
    sx, sy = a["microsd"]
    metal += box(sx - 7.0, sx + 7.0, -sy, -sy + 15.0, Z_F, Z_F + 1.85)
    dark += box(sx - 5.5, sx + 5.5, -sy - 0.4, -sy + 12.0, Z_F + 0.6, Z_F + 1.4)
    # the DIP switch: three slides in a dark body
    dx, dy = a["sw_dip"]
    dark += box(dx - 3.8, dx + 3.8, -dy - 3.05, -dy + 3.05, Z_F, Z_F + 2.4)
    for i in (-1, 0, 1):
        light += box(dx + i * 2.3 - 0.7, dx + i * 2.3 + 0.7, -dy - 0.4, -dy + 1.9,
                     Z_F + 2.4, Z_F + 3.2)
    # the two LEDs, as light pipes flush with the lid
    for (lx, ly), r in ((a["led_status"], 1.4), (a["led_rp"], 0.95)):
        light += cyl((lx, -ly, Z_F), (lx, -ly, Z_TOP - 0.3), r, seg=16)
        light += dome((lx, -ly, Z_TOP - 0.3), r, seg=16, rings=4)
    for name, tris in (("card_pcb", pcb), ("card_dark", dark), ("card_light", light),
                       ("card_metal", metal)):
        save_stl(os.path.join(out, name + ".stl"), tris)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "."
    case_dir = sys.argv[2] if len(sys.argv) > 2 else CASE
    os.makedirs(out, exist_ok=True)
    export_case(case_dir, out)
    accents(anchors(case_dir), out)
    print("make_card: wrote the case and its accents to", out)


if __name__ == "__main__":
    main()
