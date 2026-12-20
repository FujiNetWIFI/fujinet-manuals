#!/usr/bin/env python3
"""Every word FujiDOS knows has a card in this book.

The words come from the FujiDOS source ($FDSRC/fujidos.asm, the 1.3 tag):
Disk BASIC's two token tables (LC192, LC219), FujiDOS's own word tables
(FDTAB, FDFTAB), and the forms HDB-DOS and FujiDOS give old words, which
have no table of their own and are listed here.  The cards are the
stmt() metadata in the compiled book (typst query).

Exit status 1, with the missing words, if any word has no card.
"""
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BOOK = os.path.dirname(HERE)
SRC = os.environ.get("FDSRC", os.path.expanduser("~/Workspace/fujidos-coco"))

# Forms with no table: old words with new meanings, and the Color BASIC
# file statements the disk system extends.
EXTRA = [
    "DRIVE #", "DRIVE ON", "DRIVE OFF", "DRIVE STOP", "DRIVE RESTORE",
    "RENAME DRIVE", "RUNM", "LOADM", "SAVEM",
    "BACKUP #", "DSKINI #", "COPY :#", "OPEN N:", "OPEN \"D\"",
    "OPEN", "CLOSE", "PRINT #", "INPUT #", "LINE INPUT #", "EOF",
    "GET", "PUT", "RUN", "LOC N:", "LOF N:",
]
# Table entries that aren't words a user types on their own.
SKIP = {"AS"}


def table(asm, label):
    """The FCS/FCC strings of a table, from its label to the first line
    that isn't one."""
    words, on = [], False
    for line in asm:
        if line.startswith(label + " ") or line.startswith(label + "\t"):
            on = True
        elif on and not re.match(r"^\s+fc[sc]\s", line):
            break
        if on:
            m = re.search(r"fc[sc]\s+'([^']+)'", line)
            if m:
                words.append(m.group(1))
    return words


def main():
    path = os.path.join(SRC, "fujidos.asm")
    if not os.path.exists(path):
        print(f"wordcheck: no {path}; set FDSRC to a fujidos-coco checkout "
              "at tag 1.3", file=sys.stderr)
        return 2
    asm = open(path, encoding="latin-1").read().splitlines()
    want = []
    for label in ("LC192", "LC219", "FDTAB", "FDFTAB"):
        got = table(asm, label)
        if not got:
            print(f"wordcheck: table {label} not found", file=sys.stderr)
            return 2
        want += got
    want += ["FIELD$"] + EXTRA
    want = [w for w in dict.fromkeys(want) if w not in SKIP]

    out = subprocess.run(
        ["typst", "query", "--font-path", os.path.join(BOOK, "fonts"),
         os.path.join(BOOK, "manual.typ"), "metadata", "--field", "value"],
        capture_output=True, text=True, check=True).stdout
    cards = set()
    for v in json.loads(out):
        if isinstance(v, dict) and v.get("kind") == "stmt":
            cards.update(v["words"])

    missing = [w for w in want if w not in cards]
    print(f"wordcheck: {len(want)} words, {len(cards)} card names, "
          f"{len(missing)} missing")
    for w in missing:
        print("  no card:", w)
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
