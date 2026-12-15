#!/usr/bin/env python3
"""frames.py TAPFILE [--all] -- the FujiBus packets in a rig tap, decoded.

m1prog.lua's `tap` writes every byte the Model I puts through the pipe
("W D0 xx" toward the FujiNet, "R D0 xx" back, "W D1 08" a FLUSH) and the
RS-232 board ("W EB xx" out, "R EB xx" in). This rebuilds the SLIP frames,
unescapes them and prints each as raw hex and as its header fields. The
first time each (device, command) is seen is printed; --all prints every one.
RS-232 bytes are printed as runs of text.
"""
import sys

SLIP_END, SLIP_ESC, SLIP_EEND, SLIP_EESC = 0xC0, 0xDB, 0xDC, 0xDD
FIELDS = {0: (0, 0), 1: (1, 1), 2: (2, 1), 3: (3, 1), 4: (4, 1), 5: (1, 2), 6: (2, 2), 7: (1, 4)}


def frames(raw):
    """SLIP-framed bytes -> (raw framed bytes, unescaped payload) per frame. A
    frame cut off by the end of the run counts too: fujinet-lib reads a reply
    only as far as its length field says and leaves the closing C0h for its
    next call's FLUSH to throw away."""
    out, cur, framed, esc, inside = [], [], [], False, False
    for byte in raw:
        if byte == SLIP_END:
            if inside and cur:
                out.append((framed + [byte], cur))
                cur, framed, inside = [], [], False
                continue
            inside, cur, framed = True, [], [byte]
            continue
        if not inside:
            continue
        framed.append(byte)
        if esc:
            cur.append(SLIP_END if byte == SLIP_EEND else SLIP_ESC)
            esc = False
        elif byte == SLIP_ESC:
            esc = True
        else:
            cur.append(byte)
    if inside and cur:
        out.append((framed, cur))
    return out


def describe(pkt):
    if len(pkt) < 6:
        return "short frame"
    dev, cmd, length, chk, descr = pkt[0], pkt[1], pkt[2] | pkt[3] << 8, pkt[4], pkt[5]
    pos, params, d = 6, [], descr
    while True:
        count, size = FIELDS[d & 7]   # bits 3-6 aren't the firmware's
        for _ in range(count):
            params.append(int.from_bytes(bytes(pkt[pos:pos + size]), "little"))
            pos += size
        if not d & 0x80:
            break
        d = pkt[pos]
        pos += 1
    data = bytes(pkt[pos:])
    text = "dev %02Xh cmd %02Xh%s len %d chk %02Xh descr %02Xh" % (
        dev, cmd, " '%c'" % cmd if 0x20 < cmd < 0x7F else "", length, chk, descr)
    if params:
        text += " params " + " ".join("%Xh" % v for v in params)
    if data:
        shown = data[:48]
        printable = "".join(chr(b) if 32 <= b < 127 else "." for b in shown)
        text += " data(%d) \"%s\"%s" % (len(data), printable, "..." if len(data) > 48 else "")
    return text


def main():
    path = sys.argv[1]
    every = "--all" in sys.argv
    stream = []  # (direction, byte) in order
    uart = []
    for line in open(path):
        parts = line.split()
        if len(parts) != 3:
            continue
        kind, port, val = parts[0], int(parts[1], 16), int(parts[2], 16)
        if port == 0xD0:
            stream.append((kind, val))
        elif port == 0xD1 and kind == "W":
            stream.append(("F", val))
        elif port == 0xEB:
            uart.append((kind, val))
    # Split the pipe stream into alternating request/reply byte runs.
    seen, runs, cur_kind, cur = set(), [], None, []
    for kind, val in stream:
        if kind == "F":
            continue
        if kind != cur_kind and cur:
            runs.append((cur_kind, cur))
            cur = []
        cur_kind = kind
        cur.append(val)
    if cur:
        runs.append((cur_kind, cur))
    pending = None
    for kind, raw in runs:
        for framed, pkt in frames(raw):
            key = (kind, pkt[0], pkt[1]) if len(pkt) > 1 else None
            if kind == "W":
                pending = (framed, pkt, key)
                continue
            if pending is None:
                continue
            rframed, rpkt, rkey = pending
            pending = None
            if not every and rkey in seen:
                continue
            seen.add(rkey)
            print("> " + " ".join("%02X" % b for b in rframed))
            print("    " + describe(rpkt))
            print("< " + " ".join("%02X" % b for b in framed[:64]) + (" ..." if len(framed) > 64 else ""))
            print("    " + describe(pkt))
    if uart:
        print("RS-232:")
        text, kind0 = "", None
        for kind, val in uart:
            if kind != kind0 and text:
                print("  %s %r" % ("out" if kind0 == "W" else "in ", text))
                text = ""
            kind0 = kind
            text += chr(val)
        if text:
            print("  %s %r" % ("out" if kind0 == "W" else "in ", text))


if __name__ == "__main__":
    main()
