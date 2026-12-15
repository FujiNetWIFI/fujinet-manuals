#!/usr/bin/env python3
"""
cmdcheck.py --- the completeness gate for the ZX Spectrum Programmer's Manual.

The ZX Spectrum card speaks FujiBus to an ESP32 built for RS232, so the
commands a Spectrum program can use are the ones the RS232 build's
devices dispatch. This reads them out of a fujinet-firmware checkout,
device by device, and diffs them against tools/commands.json, from which
Appendix A is typeset: every dispatched command needs an entry, and
every entry must name a command its device dispatches.

    cmdcheck.py            the diff; exit 1 on any problem
    cmdcheck.py --list     the dispatched set as JSON

An entry's dev is the device (one id, or a range such as "71h-78h") and
its code the command byte, written C4h.

FUJINET_FIRMWARE names the checkout (default: ~/Workspace/fn-zx, the ZX
card's dev tree, else ~/Workspace/fujinet-firmware). With none it says so and exits 0: a
missing source tree is not a book error.
"""

import json
import pathlib
import os
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
MANUAL = HERE / "manual.typ"

CANDIDATES = [
    os.environ.get("FUJINET_FIRMWARE", ""),
    str(Path.home() / "Workspace" / "fn-zx"),
    str(Path.home() / "Workspace" / "fujinet-firmware"),
]

# The RS232 build's FujiBus devices (src/main.cpp BUILD_RS232 and
# rs232Fuji::setup): the device id(s), and where each finds its commands.
#   map    '{ CMD::NAME,' entries (handler tables)
#   case   'case CMD::NAME:' labels
DEVICES = [
    ("FUJINET", "70h", [
        ("map", "lib/device/fujiDevice/fujiDevice.cpp"),
        ("map", "lib/device/fujiDevice/Base64Mixin.h"),
        ("map", "lib/device/fujiDevice/HashMixin.h"),
        ("map", "lib/device/fujiDevice/QRMixin.h"),
        ("map", "lib/device/fujiDevice/AppKeyMixin.h"),
        ("case", "lib/device/rs232/rs232Fuji.cpp"),
    ]),
    ("NETWORK", "71h-78h", [("map", "lib/device/NDevice/NDevice.cpp")]),
    ("CLOCK", "45h", [("case", "lib/device/fujiClock/fujiClock.cpp")]),
    ("DISK", "31h-38h", [("case", "lib/device/rs232/disk.cpp")]),
    ("PRINTER", "40h", [("case", "lib/device/rs232/printer.cpp")]),
    ("MODEM", "50h", [("case", "lib/device/rs232/modem.cpp")]),
]


def find_firmware():
    for cand in CANDIDATES:
        if cand and (Path(cand) / "include" / "fujiCommandID.h").is_file():
            return Path(cand)
    return None


def command_values(fw):
    """CMD name -> value, from include/fujiCommandID.h."""
    text = (fw / "include" / "fujiCommandID.h").read_text()
    out = {}
    for match in re.finditer(r"^\s*([A-Z0-9_]+)\s*=\s*(0x[0-9A-Fa-f]+|\d+)", text, re.M):
        out[match.group(1)] = int(match.group(2), 0)
    return out


def strip_dead(text):
    """Drops #if 0 ... #endif and #ifdef OBSOLETE ... #endif blocks."""
    return re.sub(r"#if(?:def)?\s+(?:0|OBSOLETE)\b.*?#endif", "", text, flags=re.S)


def dispatched(fw):
    """[(device, dev, name, value)] for every command a device dispatches."""
    values = command_values(fw)
    out = []
    for device, dev, sources in DEVICES:
        names = []
        for kind, rel in sources:
            src = fw / rel
            if not src.is_file():
                print("cmdcheck: missing %s" % rel, file=sys.stderr)
                continue
            text = strip_dead(src.read_text())
            pattern = r"\{\s*CMD::([A-Z0-9_]+)\s*," if kind == "map" else r"case\s+CMD::([A-Z0-9_]+)\s*:"
            for match in re.finditer(pattern, text):
                if match.group(1) not in names:
                    names.append(match.group(1))
        for name in names:
            out.append((device, dev, name, values.get(name)))
    return out


def hexval(text):
    match = re.search(r"(?:0x|\$)([0-9A-Fa-f]{2})\b|\b([0-9A-Fa-f]{2})h\b", text)
    if not match:
        return None
    return int(match.group(1) or match.group(2), 16)


def dev_ids(text):
    """'70h' -> {0x70}; '71h-78h' -> {0x71..0x78}."""
    hexes = [int(h, 16) for h in re.findall(r"([0-9A-Fa-f]{2})h", text)]
    if len(hexes) >= 2 and "-" in text:
        return set(range(hexes[0], hexes[1] + 1))
    return set(hexes)


def carded():
    """(name, dev, code) for every #cmd() card in the manual."""
    text = MANUAL.read_text()
    out = []
    for match in re.finditer(r'#cmd\(\s*"([^"]+)"([^)]*)\)', text, re.S):
        args = match.group(2)
        dev = re.search(r'dev:\s*"([^"]*)"', args)
        code = re.search(r'code:\s*"([^"]*)"', args)
        out.append((match.group(1), dev.group(1) if dev else "", code.group(1) if code else ""))
    return out


def main():
    fw = find_firmware()
    if fw is None:
        print("cmdcheck: no fujinet-firmware checkout found; skipping.")
        print("          set FUJINET_FIRMWARE to enable this check.")
        return 0
    table = dispatched(fw)

    if "--list" in sys.argv:
        print(json.dumps([{"device": d, "dev": dv, "name": n,
                           "code": "%02Xh" % v if v is not None else None}
                          for d, dv, n, v in table], indent=1))
        return 0

    # Appendix A is typeset from tools/commands.json: check it, not hand-written cards.
    reference = pathlib.Path(__file__).resolve().parent / "commands.json"
    if not reference.is_file():
        print("cmdcheck: no tools/commands.json; nothing to check.")
        return 0
    cards = [(c["name"], c["dev"], c["code"]) for c in json.loads(reference.read_text())]
    have = set()
    for _, dev, code in cards:
        value = hexval(code)
        for ident in dev_ids(dev):
            have.add((ident, value))

    problems = 0
    missing = []
    for device, dev, name, value in table:
        ids = dev_ids(dev)
        if value is not None and not any((ident, value) in have for ident in ids):
            missing.append("%-8s %-8s %-36s %02Xh" % (device, dev, name, value))
    if missing:
        problems += len(missing)
        print("cmdcheck: dispatched but not carded:")
        for line in missing:
            print("   ", line)

    answered = set()
    for _, dev, _, value in table:
        for ident in dev_ids(dev):
            answered.add((ident, value))
    stray = []
    for name, dev, code in cards:
        value = hexval(code)
        ids = dev_ids(dev)
        if value is None or not ids or not any((ident, value) in answered for ident in ids):
            stray.append("%-36s dev %-8s code %s" % (name, dev, code))
    if stray:
        problems += len(stray)
        print("cmdcheck: carded but not dispatched (or unreadable dev/code):")
        for line in stray:
            print("   ", line)

    if problems:
        print("cmdcheck: %d problem(s)" % problems)
        return 1
    print("cmdcheck: commands.json's %d entries cover %d dispatched commands: ok"
          % (len(cards), len(table)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
