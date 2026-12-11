#!/usr/bin/env python3
"""dataranges.py -- the data in each bank, as checkrom.py --data arguments.

    python3 tools/dataranges.py 0:build/bslobby.lst 1:build/bsgame.lst ...

checkrom.py scans a bank as code from its first byte to its last, and a table
or a string in the middle of a bank throws that scan out of step: an operand
byte that happens to be $91 then reads as STA (zp),Y. Its --data ranges skip
the bytes that are not code. This reads them out of the assembler's own
listings -- every DB and DW line, with its continuation lines -- so there is
no hand-kept list to go stale, and prints one --data argument a range.
"""
import re
import sys

LINE = re.compile(r'^\s*(?:\(\d+\))?\s*(?:\d+/)?\s*([0-9A-F]{4}) :((?: [0-9A-F]{2})*)\s*(.*)$')
DATA = re.compile(r'^(?:[A-Za-z_][A-Za-z0-9_]*:)?\s*(DB|DW)\b', re.I)


def ranges(path):
    out = []
    indata = False
    for raw in open(path, encoding='latin-1'):
        match = LINE.match(raw.rstrip('\n'))
        if not match:
            continue
        addr = int(match.group(1), 16)
        nbytes = len(match.group(2).split())
        src = match.group(3)
        if src.strip():
            indata = bool(DATA.match(src.strip()))
        if not (indata and nbytes):
            continue
        first, last = addr, addr + nbytes - 1
        if out and out[-1][1] + 1 >= first:
            out[-1][1] = max(out[-1][1], last)
        else:
            out.append([first, last])
    return out


def main():
    args = []
    for spec in sys.argv[1:]:
        bank, path = spec.split(':', 1)
        for first, last in ranges(path):
            args.append('--data=%s:$%04X-$%04X' % (bank, first, last))
    print(' '.join(args))


if __name__ == '__main__':
    main()
