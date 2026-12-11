#!/usr/bin/env python3
"""cmdcheck.py -- the command reference against the firmware's dispatch.

Reads what the RS232 build actually answers, device by device:

    FUJI ($70)   fujiDevice.cpp's handler table, the mixins it includes
                 (AppKey, Base64, Hash, QR), and rs232Fuji.cpp's switch
    N: ($71-78)  NDevice.cpp's handler table and rs232Network.cpp
    clock ($45)  fujiClock.cpp
    disk, printer, modem
                 rs232/disk.cpp, printer.cpp, modem.cpp

resolves every `CMD::NAME` to its byte through fujiCommandID.h, and checks
the reference chapters three ways:

    MISSING      a byte the device answers that its part never mentions
                 outside its NAK list
    ANSWERED     a byte in a part's NAK list that the device does answer
    UNANSWERED   a card (#cmd, code:) for a byte its device doesn't answer

A NAK list is the paragraph containing "earn a NAK".

    tools/cmdcheck.py [firmware-root]
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FW = sys.argv[1] if len(sys.argv) > 1 else os.environ.get(
    "FUJI_FIRMWARE", os.path.expanduser("~/Workspace/fujinet-firmware"))

ids = {}
for line in open(os.path.join(FW, "include", "fujiCommandID.h")):
    m = re.match(r"\s*([A-Z0-9_]+)\s*=\s*0x([0-9A-Fa-f]{2})", line)
    if m:
        ids[m.group(1)] = int(m.group(2), 16)

DEV = "lib/device/"
SOURCES = {
    "fuji": [DEV + "fujiDevice/fujiDevice.cpp", DEV + "fujiDevice/AppKeyMixin.h",
             DEV + "fujiDevice/Base64Mixin.h", DEV + "fujiDevice/HashMixin.h",
             DEV + "fujiDevice/QRMixin.h", DEV + "rs232/rs232Fuji.cpp"],
    "net": [DEV + "NDevice/NDevice.cpp", DEV + "rs232/rs232Network.cpp"],
    "clock": [DEV + "fujiClock/fujiClock.cpp"],
    "disk": [DEV + "rs232/disk.cpp"],
    "printer": [DEV + "rs232/printer.cpp"],
    "modem": [DEV + "rs232/modem.cpp"],
}
# Where each device's cards are, and the device ids its cards carry.
PARTS = {"fuji": ("17-ref-fuji.typ", {"$70"}), "net": ("18-ref-net.typ", {"$71"}),
         "clock": ("19-ref-other.typ", {"$45"}), "disk": ("19-ref-other.typ", {"$31"}),
         "printer": ("19-ref-other.typ", {"$40"}), "modem": ("19-ref-other.typ", {"$50"})}

ENTRY = re.compile(r"\{\s*CMD::([A-Z0-9_]+)\s*,")      # a handler-table entry
CASE = re.compile(r"case\s+CMD::([A-Z0-9_]+)\s*:")     # a switch arm


def strip_dead(txt):
    """Drop `#if 0` blocks: QRCODE_CLEAR lives in one."""
    out, depth = [], 0
    for line in txt.splitlines():
        s = line.strip()
        if depth:
            if s.startswith("#if"):
                depth += 1
            elif s.startswith("#endif"):
                depth -= 1
            continue
        if re.match(r"#\s*if\s+0\b", s):
            depth = 1
            continue
        out.append(line)
    return "\n".join(out)


answered = {}
for dev, files in SOURCES.items():
    for f in files:
        txt = strip_dead(open(os.path.join(FW, f)).read())
        for m in list(ENTRY.finditer(txt)) + list(CASE.finditer(txt)):
            if m.group(1) in ids:
                answered.setdefault(dev, {})[m.group(1)] = ids[m.group(1)]

CARD = re.compile(r'#cmd\("([^"]+)",\s*code:\s*"\$([0-9A-Fa-f]{2})",\s*dev:\s*"([^"]*)"')
bad = 0
texts = {}
for dev, (part, devids) in PARTS.items():
    text = texts.setdefault(part, open(os.path.join(ROOT, "parts", part)).read())
    paras = text.split("\n\n")
    naklist = " ".join(p for p in paras if "earn a NAK" in p)
    body = "\n\n".join(p for p in paras if "earn a NAK" not in p)
    mentioned = set(int(c, 16) for c in re.findall(r"\$([0-9A-Fa-f]{2})\b", body))
    naks = set(int(c, 16) for c in re.findall(r"\$([0-9A-Fa-f]{2})\b", naklist))
    cmds = answered.get(dev, {})
    by_byte = {}
    for name, byte in cmds.items():
        by_byte.setdefault(byte, []).append(name)
    for byte, names in sorted(by_byte.items(), key=lambda kv: -kv[0]):
        if byte not in mentioned:
            print("MISSING    %-8s $%02X %s" % (dev, byte, " / ".join(sorted(names))))
            bad += 1
        if byte in naks:
            print("ANSWERED   %-8s $%02X %s is in the NAK list" % (dev, byte, " / ".join(sorted(names))))
            bad += 1
    for m in CARD.finditer(text):
        name, byte, cdev = m.group(1), int(m.group(2), 16), m.group(3)
        if cdev in devids and byte not in by_byte:
            print("UNANSWERED %-8s $%02X card %s" % (dev, byte, name))
            bad += 1
    print("%-8s %3d bytes answered, %s" % (dev, len(by_byte), part))
sys.exit(1 if bad else 0)
