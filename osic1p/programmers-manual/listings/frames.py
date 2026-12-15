#!/usr/bin/env python3
"""frames.py TAPFILE [--all] -- the FujiBus packets in a rig tap, decoded.

c1pprog.lua's `tap` writes every CPU access to the pipe, one a line:
"W C200 C0 pc=B42F t=150.67" a byte to the FujiNet, "R C200 06 ..." a
byte back, "W C201 08 ..." a CONTROL (FLUSH is 08h, INFO 60h). STATUS
and TICK reads are only counted. A read of C200 made by the same
instruction, at the same moment, as the write after it is the 6502's
dummy read of STA (zp),Y: it is counted apart, with the values it
read. An empty pipe answers GETC with its last byte again, so a value
there was taken only if a byte was waiting.

This rebuilds the SLIP frames, unescapes them and prints each request
with its reply, as raw hex and as header fields. The first time each
(device, command) is seen is printed; --all prints every one.
"""
import sys

SLIP_END, SLIP_ESC, SLIP_EEND, SLIP_EESC = 0xC0, 0xDB, 0xDC, 0xDD
FIELDS = {0: (0, 0), 1: (1, 1), 2: (2, 1), 3: (3, 1), 4: (4, 1), 5: (1, 2), 6: (2, 2), 7: (1, 4)}


def frames(raw):
    """SLIP-framed bytes -> (raw framed bytes, unescaped payload) per frame."""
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
        count, size = FIELDS[d & 7]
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


def parse(path):
    """The tap as (kind, addr, byte, pc, t) tuples, kind W, R or D (a dummy read)."""
    rows = []
    for line in open(path):
        parts = line.split()
        if len(parts) != 5 or parts[0] not in ("R", "W"):
            continue
        rows.append([parts[0], int(parts[1], 16), int(parts[2], 16), parts[3], parts[4]])
    for idx in range(len(rows) - 1):
        cur, nxt = rows[idx], rows[idx + 1]
        if cur[0] == "R" and nxt[0] == "W" and cur[3] == nxt[3] and cur[4] == nxt[4]:
            cur[0] = "D"
    return rows


def main():
    path = sys.argv[1]
    every = "--all" in sys.argv
    rows = parse(path)
    dummies = [r for r in rows if r[0] == "D"]
    controls = [r for r in rows if r[0] == "W" and r[1] == 0xC201]
    stream = [(r[0], r[2]) for r in rows if r[1] == 0xC200 and r[0] in ("R", "W")]
    seen, runs, cur_kind, cur = set(), [], None, []
    for kind, val in stream:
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
            key = (pkt[0], pkt[1]) if len(pkt) > 1 else None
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
    print("CONTROL writes: " + " ".join("%02X" % r[2] for r in controls[:16])
          + (" ..." if len(controls) > 16 else ""))
    # An empty pipe answers GETC with the last byte again, so a value here was
    # taken only if a byte was waiting; the tap can't tell (POKETEST can).
    values = sorted({r[2] for r in dummies})
    print("dummy reads of C200: %d (pc %s), values read: %s" % (
        len(dummies), ",".join(sorted({r[3][3:] for r in dummies})) or "-",
        " ".join("%02X" % v for v in values) or "-"))


if __name__ == "__main__":
    main()
