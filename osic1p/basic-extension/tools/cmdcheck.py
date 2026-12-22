#!/usr/bin/env python3
"""cmdcheck.py HOOK BOOK... -- every command in FujiNet BASIC's command table (HOOK,
src/hook.inc's `cmd "NAME", ...` lines) has its entry in the book (a #command("NAME"
or `also: ("NAME",)` in a .typ), and the book has no entry for a command the table
doesn't have. Also: every program in programs/ is typed by a run and printed in the
book, and every screen the book shows is shot by a run."""
import glob
import os
import re
import sys

hook, book = sys.argv[1], sys.argv[2]
table = re.findall(r'^\s*cmd\s+"(N[A-Z]+)"', open(hook).read(), re.M)
text = "".join(open(f).read() for f in glob.glob(os.path.join(book, "*.typ")))
entries = set(re.findall(r'#command\("(N[A-Z]+)"', text))
for also in re.findall(r'also: \(([^)]*)\)', text):
    entries |= set(re.findall(r'"(N[A-Z]+)"', also))
runs = "".join(open(f).read() for f in glob.glob(os.path.join(book, "runs", "*")))
bad = []
for name in table:
    if name not in entries:
        bad.append("no entry for %s" % name)
for name in sorted(entries - set(table)):
    bad.append("an entry for %s, which the table hasn't" % name)
for path in sorted(glob.glob(os.path.join(book, "programs", "*.bas"))):
    name = os.path.basename(path)[:-4]
    if name != "bexec1" and not re.search(r"^program %s$" % name, runs, re.M):
        bad.append("program %s: no run types it" % name)
    if not re.search(r'(prog|P)\("%s"' % name, text):
        bad.append("program %s: not in the book" % name)
for name in sorted(set(re.findall(r'scr2?\("([a-z0-9-]+)"', text)) |
                   set(re.findall(r'scr2\("[a-z0-9-]+", "[^"]*", "([a-z0-9-]+)"', text))):
    if not re.search(r"^shot %s$" % name, runs, re.M):
        bad.append("screen %s: no run shoots it" % name)
for line in bad:
    print("cmdcheck:", line, file=sys.stderr)
print("cmdcheck: %d commands, %d entries%s" % (len(table), len(entries),
                                                ", ok" if not bad else ""))
sys.exit(1 if bad else 0)
