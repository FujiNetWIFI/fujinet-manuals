#!/usr/bin/env python3
"""Redraw the wiki edition's screens from screens/*.bin.

    tools/wikiscreens.py

Each "*Figure N. ...*" caption in the wiki follows a code block holding
that figure's screen.  This finds which capture and which rows figure N
shows (from the fig()/prog() calls in ch/*.typ) and rewrites the block,
so the wiki always shows the same capture as the book.  Lower case is
inverse video; a semigraphics cell is drawn with the Unicode quadrant
blocks, lit quadrants inked — except in the QR-code screens, where the
black quadrants are inked so the code reads right way round.
"""
import glob
import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
BOOK = os.path.dirname(HERE)
WIKI = os.path.join(BOOK, "wiki", "FujiDOS-Manual-for-the-Color-Computer.md")
QUAD = " ▗▖▄▝▐▞▟▘▚▌▙▀▜▛█"


def rows(buf, qr):
    out = []
    for r in range(16):
        s = ""
        for b in buf[r * 32:(r + 1) * 32]:
            if b >= 0x80:
                q = b & 0x0F
                s += QUAD[(~q & 0x0F) if qr else q]
                continue
            c = b & 0x3F
            ch = chr(c + 0x40 if c < 0x20 else c)
            if c == 0x1E:
                ch = "↑"
            elif c == 0x1F:
                ch = "←"
            if b < 0x40 and ch.isalpha():
                ch = ch.lower()
            s += ch
        out.append(s.rstrip())
    return out


def figures():
    """Figure number -> (bin path, from, to), from the chapter sources."""
    figs = {}
    for path in sorted(glob.glob(os.path.join(BOOK, "ch", "*.typ"))):
        src = open(path).read()
        for m in re.finditer(r'#fig\("(\d+)",.*?vdg\("([^"]+)"([^)]*)\)', src, re.S):
            figs[m.group(1)] = (m.group(2), m.group(3))
        for m in re.finditer(r'#prog\("[A-Z]+", "(\d+)", \[[^\]]*\],\s*"([^"]+)"([^)\[]*)', src):
            figs[m.group(1)] = (m.group(2), m.group(3))
    out = {}
    for n, (p, opts) in figs.items():
        a = re.search(r"from: (\d+)", opts)
        b = re.search(r"to: (\d+)", opts)
        out[n] = (p, int(a.group(1)) if a else 0, int(b.group(1)) if b else 16)
    return out


def main():
    figs = figures()
    lines = open(WIKI).read().split("\n")
    done = 0
    caps = [(i, re.match(r"\*Figure (\d+)\.", line)) for i, line in enumerate(lines)]
    # from the end, so a redrawn block can't move a caption still to come
    for i, m in reversed(caps):
        if not m or m.group(1) not in figs:
            continue
        j = i - 1
        while j >= 0 and lines[j].strip() == "":
            j -= 1
        if lines[j] != "```":
            continue
        k = j - 1
        while k >= 0 and lines[k] != "```":
            k -= 1
        p, a, b = figs[m.group(1)]
        buf = open(os.path.join(BOOK, p), "rb").read()
        new = rows(buf, "qr" in os.path.basename(p))[a:b]
        lines[k + 1:j] = new
        done += 1
    open(WIKI, "w").write("\n".join(lines))
    print(f"wikiscreens: {done} of {len(figs)} figures redrawn")


if __name__ == "__main__":
    main()
