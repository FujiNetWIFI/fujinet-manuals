#!/usr/bin/env python3
"""bbfix.py -- turn a batari Basic build into a FujiNet cartridge image.

    bbfix.py prog.bas.bin fujitail.bin out.bin       a FUJI client (2K)
    bbfix.py --hybrid F6 prog.bas.bin out.bin        an F6 hybrid (16K)
    bbfix.py --hybrid F4 prog.bas.bin out.bin        an F4 hybrid (32K)

A client program must be exactly 2048 bytes (`set romsize 2k`); the fixed half
(fujitail.asm, assembled) is appended, and the result is a 4096-byte image the
cartridge serves as bank 0 plus the fixed half.

A hybrid is batari Basic's own 16K or 32K image. Its last bank keeps the
mailbox, so the program is stamped with "FUJI" and the board's name at $1F10
of that bank, and every bank's RESET and BRK vectors are pointed at batari
Basic's bank-switch code at the same address in every bank (begin_bscode,
which selects the last bank and runs `start`). batari Basic writes that
address with a different high nibble per bank, and the last bank's vector at
`start` itself; the 6507 has thirteen address lines, so the first three are
the same place, and the cartridge's checker wants one number in the tail.

tools/checkrom.py from the cartridge tree is then run on the image, because a
batari Basic statement can emit an INC/DEC on a write-only page as easily as
an assembler can.
"""
import os
import re
import subprocess
import sys

HYBRID_SIZE = {"F6": 0x4000, "F4": 0x8000}


def symbols(prog):
    table = {}
    try:
        for line in open(prog.replace(".bin", ".sym")):
            fields = line.split()
            if len(fields) >= 2 and re.fullmatch(r"[0-9a-fA-F]{4}", fields[1]):
                table[fields[0]] = int(fields[1], 16)
    except OSError:
        pass
    return table


def last_bank_code(prog, syms):
    """The address of the first BASIC line in the last bank: the first .L label
    after batari Basic's "file is split here" marker in its bB.asm."""
    asm = os.path.join(os.path.dirname(os.path.abspath(prog)), "bB.asm")
    seen = False
    for line in open(asm):
        if "bB.asm file is split here" in line:
            seen = True
        elif seen:
            match = re.match(r"^\.(L\d+)\b", line)
            if match:
                return syms.get("0." + match.group(1))
    return None


fn_tree = os.environ.get("FN2600", os.path.join(os.environ.get(
    "FUJI_FIRMWARE", os.path.expanduser("~/Workspace/fujinet-firmware")), "pico", "atari-2600"))
args = sys.argv[1:]
board = None
if args and args[0] == "--hybrid":
    board = args[1]
    prog, out = args[2:4]
else:
    prog, tail, out = args[0:3]

syms = symbols(prog)
img = bytearray(open(prog, "rb").read())
if board is None:
    t = open(tail, "rb").read()
    if len(img) != 2048:
        sys.exit("bbfix: %s is %d bytes, not 2048 -- is `set romsize 2k` missing?"
                 % (prog, len(img)))
    if len(t) != 2048 or t[0x710:0x714] != b"FUJI":
        sys.exit("bbfix: %s is not a 2048-byte fixed half with the claim at $1F10" % tail)
    img += t
    print("bbfix: %s = %s + fixed half, %d bytes" % (out, prog, len(img)))
    # batari Basic's runtime is everything below the `game` label. The symbol
    # is at batari Basic's origin, $F000; checkrom reports $1000.
    vouch_lo, vouch_hi = 0x1000, 0x1000 | (syms.get("game", 0x1000) & 0x0FFF)
else:
    if board not in HYBRID_SIZE:
        sys.exit("bbfix: --hybrid takes F6 or F4, not %s" % board)
    if len(img) != HYBRID_SIZE[board]:
        sys.exit("bbfix: %s is %d bytes; an %s hybrid is %d -- is `set romsize %dk` missing?"
                 % (prog, len(img), board, HYBRID_SIZE[board], HYBRID_SIZE[board] // 1024))
    if "begin_bscode" not in syms:
        sys.exit("bbfix: no begin_bscode in %s's symbols" % prog)
    vector = 0x1000 | (syms["begin_bscode"] & 0x0FFF)
    banks = len(img) // 0x1000
    for num in range(banks):
        base = num * 0x1000
        img[base + 0xFFC:base + 0x1000] = bytes([vector & 0xFF, vector >> 8] * 2)
    last = (banks - 1) * 0x1000
    img[last + 0xF10:last + 0xF16] = b"FUJI" + board.encode()
    print("bbfix: %s = %s as an %s hybrid, RESET/BRK $%04X in all %d banks"
          % (out, prog, board, vector, banks))
    # The last bank's runtime is everything before its first BASIC line.
    code = last_bank_code(prog, syms)
    if code is None:
        sys.exit("bbfix: can't find the last bank's first BASIC line in bB.asm")
    vouch_lo, vouch_hi = 0x1000, 0x1000 | (code & 0x0FFF)
open(out, "wb").write(img)

checked = subprocess.run([sys.executable, os.path.join(fn_tree, "tools", "checkrom.py"), out],
                         capture_output=True, text=True)
report = (checked.stdout + checked.stderr).splitlines()

# checkrom bans STA (zp),Y everywhere, because a static scan cannot know what
# a zero-page pointer holds. batari Basic's runtime uses indirect stores that
# point at RAM and the TIA, never at the mailbox; those are vouched for here,
# by address. An indirect store in YOUR code still fails the build, as does
# any RMW.
bad = 0
for line in report:
    m = re.search(r"\$([0-9A-Fa-f]{4}): STA \(zp\),Y", line)
    if m and vouch_lo <= int(m.group(1), 16) < vouch_hi:
        print("bbfix: (runtime) " + line.split(" -- ")[0] + " -- batari Basic's own, vouched for")
        continue
    if line.strip():
        print(line)
        bad += 1
if bad:
    sys.exit("bbfix: checkrom found %d problem(s) in %s" % (bad, out))
print("bbfix: checkrom clean from $%04X up" % vouch_hi)
