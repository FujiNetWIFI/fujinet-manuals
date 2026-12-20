#!/usr/bin/env python3
"""
cmdcheck.py --- the completeness gate for the Channel F Programmer's Guide.

The Channel F cart speaks FujiBus to an ESP32 built for RS232, so the commands
a Channel F program can send are the ones the RS232 build's devices dispatch.
This reads them out of fujinet-firmware at a pinned commit (git show, never a
checkout, so a patched rig tree cannot skew it), device by device, and diffs
them against tools/commands.json, from which the Command Reference is typeset:
every dispatched command needs an entry, and every entry must name a command
its device dispatches.

    cmdcheck.py            the diff; exit 1 on any problem
    cmdcheck.py --list     the dispatched set as JSON

Env: FUJINET_FIRMWARE (the repository, default ~/Workspace/fujinet-firmware),
FW_COMMIT (default 0688d54c1). Adapted from the ZX Spectrum Programmer's
Manual's tools/cmdcheck.py.
"""

import json
import os
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
REPO = os.environ.get("FUJINET_FIRMWARE", str(Path.home() / "Workspace" / "fujinet-firmware"))
COMMIT = os.environ.get("FW_COMMIT", "0688d54c1")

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


def show(rel):
    r = subprocess.run(["git", "-C", REPO, "show", "%s:%s" % (COMMIT, rel)],
                       capture_output=True, text=True)
    if r.returncode != 0:
        return None
    return r.stdout


def command_values():
    """CMD name -> value, from include/fujiCommandID.h."""
    text = show("include/fujiCommandID.h")
    out = {}
    for match in re.finditer(r"^\s*([A-Z0-9_]+)\s*=\s*(0x[0-9A-Fa-f]+|\d+)", text, re.M):
        out[match.group(1)] = int(match.group(2), 0)
    return out


def strip_dead(text):
    """Drops #if 0 ... #endif and #ifdef OBSOLETE ... #endif blocks."""
    return re.sub(r"#if(?:def)?\s+(?:0|OBSOLETE)\b.*?#endif", "", text, flags=re.S)


def dispatched():
    """[(device, dev, name, value)] for every command a device dispatches."""
    values = command_values()
    out = []
    for device, dev, sources in DEVICES:
        names = []
        for kind, rel in sources:
            text = show(rel)
            if text is None:
                print("cmdcheck: missing %s at %s" % (rel, COMMIT), file=sys.stderr)
                continue
            text = strip_dead(text)
            pattern = (r"\{\s*CMD::([A-Z0-9_]+)\s*," if kind == "map"
                       else r"case\s+CMD::([A-Z0-9_]+)\s*:")
            for match in re.finditer(pattern, text):
                if match.group(1) not in names:
                    names.append(match.group(1))
        for name in names:
            out.append((device, dev, name, values.get(name)))
    return out


def hexval(text):
    match = re.search(r"\b([0-9A-Fa-f]{2})h\b", text)
    return int(match.group(1), 16) if match else None


def dev_ids(text):
    """'70h' -> {0x70}; '71h-78h' -> {0x71..0x78}."""
    hexes = [int(h, 16) for h in re.findall(r"([0-9A-Fa-f]{2})h", text)]
    if len(hexes) >= 2 and "-" in text:
        return set(range(hexes[0], hexes[1] + 1))
    return set(hexes)


def main():
    table = dispatched()
    if "--list" in sys.argv:
        print(json.dumps([{"device": d, "dev": dv, "name": n,
                           "code": "%02Xh" % v if v is not None else None}
                          for d, dv, n, v in table], indent=1))
        return 0

    reference = HERE / "commands.json"
    cards = [(c["name"], c["dev"], c["code"]) for c in json.loads(reference.read_text())]
    have = set()
    for _, dev, code in cards:
        for ident in dev_ids(dev):
            have.add((ident, hexval(code)))

    problems = 0
    missing = ["%-8s %-8s %-36s %02Xh" % (d, dv, n, v) for d, dv, n, v in table
               if v is not None and not any((i, v) in have for i in dev_ids(dv))]
    if missing:
        problems += len(missing)
        print("cmdcheck: dispatched but not in commands.json:")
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
        if value is None or not ids or not any((i, value) in answered for i in ids):
            stray.append("%-36s dev %-8s code %s" % (name, dev, code))
    if stray:
        problems += len(stray)
        print("cmdcheck: in commands.json but not dispatched (or unreadable dev/code):")
        for line in stray:
            print("   ", line)

    if problems:
        print("cmdcheck: %d problem(s)" % problems)
        return 1
    print("cmdcheck: commands.json's %d entries cover the %d commands dispatched at %s: ok"
          % (len(cards), len(table), COMMIT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
