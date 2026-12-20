#!/usr/bin/env python3
"""Every two-letter error FujiDOS can print is in Appendix A.

The codes come from the ROMs themselves: Color BASIC's table in
bas13.rom, Extended BASIC's in extbas11.rom (both from the rig's ROM
directory), and Disk BASIC's (LC290) in $FDSRC/fujidos.asm.  Appendix A
lists each code as the first cell of a reftab() row ("XX", [...]).
Exit status 1, with the missing codes, if any is absent.
"""
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BOOK = os.path.dirname(HERE)
SRC = os.environ.get("FDSRC", os.path.expanduser("~/Workspace/fujidos-coco"))
ROMS = os.environ.get("FDROMS", os.path.join(BOOK, "rig", "out", "roms"))


def rom_codes(name, first, count):
    """The `count` two-letter codes of the table that starts with `first`."""
    data = open(os.path.join(ROMS, name), "rb").read()
    at = data.find(first.encode())
    if at < 0:
        sys.exit(f"errcheck: no error table in {name}")
    text = data[at:at + 2 * count].decode("ascii")
    return [text[i:i + 2] for i in range(0, len(text), 2)]


def main():
    codes = rom_codes("bas13.rom", "NFSNRGOD", 25)
    codes += rom_codes("extbas11.rom", "UFNE", 2)
    asm = open(os.path.join(SRC, "fujidos.asm"), encoding="latin-1").read()
    block = asm[asm.index("LC290"):]
    codes += re.findall(r"fcc\s+'(..)'", block)[:11]
    codes.append("HP")  # Color Computer 3 BASIC's, raised by QRCODE

    appx = open(os.path.join(BOOK, "ch", "appendices.typ")).read()
    a = appx[appx.index('#appendix("A"'):appx.index('#appendix("B"')]
    listed = set(re.findall(r'^\s*"(..)", \[', a, re.M))
    missing = [c for c in codes if c not in listed]
    print(f"errcheck: {len(codes)} codes, {len(missing)} missing")
    for c in missing:
        print("  not in Appendix A:", c)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
