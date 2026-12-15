#!/usr/bin/env python3
"""mkboot.py PROGRAM.BIN OUT.65d ADDRESS -- a one-track boot disk.

A .65d holds the bytes of each track as the 610's ACIA reads them from
the index, 2304 to a track. The monitor ROM's D reads track 0: the
address to load at (high byte first), the number of 256-byte pages,
then the pages; then it jumps to the address. One track is a whole
disk: the card mounts a .65d of 1 to 80 tracks.
"""
import sys

TRACK = 2304
PAGE = 256


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    program = open(sys.argv[1], "rb").read()
    address = int(sys.argv[3], 0)
    pages = (len(program) + PAGE - 1) // PAGE
    body = bytes([address >> 8, address & 0xFF, pages])
    body += program + bytes(pages * PAGE - len(program))
    if len(body) > TRACK:
        sys.exit("mkboot: %d bytes won't fit in a track" % len(body))
    open(sys.argv[2], "wb").write(body + bytes(TRACK - len(body)))
    print("%s: %d pages at $%04X" % (sys.argv[2], pages, address))


if __name__ == "__main__":
    main()
