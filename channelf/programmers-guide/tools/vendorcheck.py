#!/usr/bin/env python3
"""vendorcheck.py -- what the book copied is what it copied from.

  - Each block of listings/booklib.inc between "; >>> CONFIG FILE FIRST-LAST" and
    "; <<< CONFIG" must be fujinet-config's channelf/src/FILE, instruction for
    instruction, from label FIRST to label LAST and the instructions after it
    up to the next label (comments and spacing aside), at CONFIG_COMMIT (42d1426).
  - ENTER and LEAVE in bookdefs.inc must be f8call.inc's macros.
  - The screen and console equates bookdefs.inc shares with CONFIG must have
    CONFIG's values.
  - listings/font.inc must be what CONFIG's tools/mkfont.py makes.
  - tools/checkrom.py must be fujinet-firmware's pico/channelf/tools/checkrom.py at
    FW_COMMIT (0688d54c1), but for the lines of provenance added to its docstring.
Exit 1 on any difference.
"""
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

PG = Path(__file__).resolve().parent.parent
CFG = os.environ.get("FUJINET_CONFIG", str(Path.home() / "Workspace" / "fujinet-config"))
FW = os.environ.get("FUJINET_FIRMWARE", str(Path.home() / "Workspace" / "fujinet-firmware"))
CFG_COMMIT = os.environ.get("CONFIG_COMMIT", "42d1426")
FW_COMMIT = os.environ.get("FW_COMMIT", "0688d54c1")
problems = []


def show(repo, commit, rel):
    return subprocess.run(["git", "-C", repo, "show", "%s:%s" % (commit, rel)],
                          capture_output=True, text=True, check=True).stdout


def code(lines):
    """(label, instruction) per line that has either, comments and spacing gone."""
    out = []
    for l in lines:
        l = l.split(";", 1)[0].rstrip()
        if not l.strip():
            continue
        m = re.match(r"^([A-Za-z_][A-Za-z0-9_]*):?\s*(.*)$", l) if not l[0].isspace() else None
        if m:
            out.append((m.group(1), " ".join(m.group(2).split())))
        else:
            out.append(("", " ".join(l.split())))
    return out


def span(lines, first, last):
    """From label first to label last, and on to the next label after it."""
    c = code(lines)
    i = next((k for k, (lab, _) in enumerate(c) if lab == first), None)
    j = next((k for k, (lab, _) in enumerate(c) if lab == last), None)
    if i is None or j is None:
        return None
    k = j + 1
    while k < len(c) and not c[k][0]:
        k += 1
    return c[i:k]


lib = (PG / "listings" / "booklib.inc").read_text().split("\n")
blocks = 0
for n, l in enumerate(lib):
    m = re.match(r"^; >>> CONFIG (\S+) (\S+)-(\S+)$", l)
    if not m:
        continue
    blocks += 1
    fname, first, last = m.groups()
    end = next(k for k in range(n, len(lib)) if lib[k].startswith("; <<< CONFIG"))
    mine = code(lib[n + 1:end])
    theirs = span(show(CFG, CFG_COMMIT, "channelf/src/" + fname).split("\n"), first, last)
    if theirs is None:
        problems.append("%s: %s or %s not found" % (fname, first, last))
    elif mine != theirs:
        for a, b in zip(mine, theirs):
            if a != b:
                problems.append("%s %s-%s: book has %r, CONFIG %r" % (fname, first, last, a, b))
                break
        else:
            problems.append("%s %s-%s: %d lines in the book, %d in CONFIG"
                            % (fname, first, last, len(mine), len(theirs)))

defs = (PG / "listings" / "bookdefs.inc").read_text()
f8call = show(CFG, CFG_COMMIT, "channelf/src/f8call.inc")
for mac in ("ENTER", "LEAVE"):
    pat = r"^%s\s+MACRO.*?ENDM" % mac
    a = re.search(pat, defs, re.M | re.S)
    b = re.search(pat, f8call, re.M | re.S)
    if not a or not b or code(a.group(0).split("\n")) != code(b.group(0).split("\n")):
        problems.append("macro %s differs from f8call.inc" % mac)


def equs(text):
    return {m.group(1): m.group(2).strip() for m in
            re.finditer(r"^([A-Z_][A-Z0-9_]*)\s+EQU\s+([^;\n]+)", text, re.M)}


disp = equs(show(CFG, CFG_COMMIT, "channelf/src/fujidisp.inc"))
disp.update(equs(f8call))
mine_equ = equs(defs)
shared = [k for k in mine_equ if k in disp]
for k in shared:
    if mine_equ[k].upper() != disp[k].upper():
        problems.append("%s is %s in bookdefs.inc, %s in CONFIG" % (k, mine_equ[k], disp[k]))

with tempfile.TemporaryDirectory() as tmp:
    mk = Path(tmp) / "mkfont.py"
    mk.write_text(show(CFG, CFG_COMMIT, "channelf/tools/mkfont.py"))
    subprocess.run([sys.executable, "-I", str(mk), str(Path(tmp) / "font.inc")],
                   capture_output=True, check=True)
    want = (Path(tmp) / "font.inc").read_text().split("\n")[1:]
    have = (PG / "listings" / "font.inc").read_text().split("\n")
    have = [l for l in have if not l.startswith("; font.inc") and not l.startswith(
        "; mkfont.py") and not l.startswith("; tools/vendorcheck.py")]
    if [l for l in have if l] != [l for l in want if l]:
        problems.append("listings/font.inc differs from what CONFIG's mkfont.py makes")

fwrom = show(FW, FW_COMMIT, "pico/channelf/tools/checkrom.py").split("\n")
ours = (PG / "tools" / "checkrom.py").read_text().split("\n")
ours = [l for l in ours if "Copied from fujinet-firmware" not in l
        and "(GPL-3.0); tools/vendorcheck.py compares it." not in l]
ours = [l for k, l in enumerate(ours) if not (l == "" and k > 0 and ours[k - 1].startswith('"""Enforce'))]
if ours != fwrom:
    problems.append("tools/checkrom.py differs from the firmware's")

for p in problems:
    print("vendorcheck:", p)
print("vendorcheck: %d CONFIG blocks, 2 macros, %d shared equates, font.inc, checkrom.py: %d "
      "problems" % (blocks, len(shared), len(problems)))
sys.exit(1 if problems else 0)
