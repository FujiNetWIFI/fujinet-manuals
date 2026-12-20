#!/usr/bin/env python3
"""refcov.py -- the Command Reference's completeness gate.

Every entry of tools/commands.json must say what each parameter means and what
values it takes, what the reply is (a layout, or text), what can fail, and have
an example (ref/NAME.asm, which must exist) and an expectation for the rig.
An entry may lack a run only if tools/refexempt.json names it, with a reason.
With --results, every entry not exempt must also have passed in
build/refresults.json. Exit 1 on any gap.
"""
import json
import sys
from pathlib import Path

PG = Path(__file__).resolve().parent.parent
cmds = json.loads((PG / "tools" / "commands.json").read_text())
exempt = json.loads((PG / "tools" / "refexempt.json").read_text())
gaps = []
for c in cmds:
    n = c["name"]
    for k in ("device", "dev", "name", "code", "summary", "nparam", "params", "fails",
              "chf_note", "example", "expect"):
        if k not in c:
            gaps.append("%s: no %s" % (n, k))
    if not c.get("summary"):
        gaps.append("%s: empty summary" % n)
    for i, prm in enumerate(c.get("params", [])):
        for k in ("size", "name", "meaning", "range"):
            if not prm.get(k):
                gaps.append("%s: parameter %d has no %s" % (n, i + 1, k))
    if not c.get("reply") and not c.get("reply_layout"):
        gaps.append("%s: no reply or reply_layout" % n)
    for row in c.get("reply_layout") or []:
        if len(row) != 3 or not row[2]:
            gaps.append("%s: a reply_layout row is not [offset, size, field]" % n)
    pay = c.get("payload")
    if pay is not None and (not pay.get("size") or not pay.get("layout")):
        gaps.append("%s: payload without size or layout" % n)
    ex = PG / c.get("example", "")
    if not ex.is_file():
        gaps.append("%s: example %s missing" % (n, c.get("example")))
    if not c.get("expect", {}).get("reply"):
        gaps.append("%s: expect has no reply" % n)
for n in exempt:
    if n not in {c["name"] for c in cmds}:
        gaps.append("refexempt.json names %s, which is not a command" % n)
    elif not exempt[n]:
        gaps.append("refexempt.json gives no reason for %s" % n)
if "--results" in sys.argv:
    res = json.loads((PG / "build" / "refresults.json").read_text())
    for c in cmds:
        if c["name"] not in exempt and not res.get(c["name"], {}).get("ok"):
            gaps.append("%s: no passing run in build/refresults.json" % c["name"])
for g in gaps:
    print("refcov:", g)
print("refcov: %d entries, %d exempt, %d gaps" % (len(cmds), len(exempt), len(gaps)))
sys.exit(1 if gaps else 0)
