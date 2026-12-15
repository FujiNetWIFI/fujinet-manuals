#!/usr/bin/env python3
"""table.py RESULTS -- make check's lines ("PROG MODEL MODE PASS|FAIL") as a table, one row a
program and a column a model and mode; exits 1 if any run failed."""
import sys

rows, cols, cell = [], [], {}
for line in open(sys.argv[1]):
    prog, model, mode, verdict = line.split()
    col = model + "/" + mode
    if prog not in rows:
        rows.append(prog)
    if col not in cols:
        cols.append(col)
    cell[prog, col] = verdict
order = ["spectrum", "spec128", "specpls3"]
cols.sort(key=lambda c: (order.index(c.split("/")[0]) if c.split("/")[0] in order else 9, c))
rows.sort()
width = max(len(r) for r in rows) + 2
print("".ljust(width) + " ".join(c.rjust(16) for c in cols))
for prog in rows:
    print(prog.ljust(width) + " ".join(cell.get((prog, c), "-").rjust(16) for c in cols))
fails = sum(1 for v in cell.values() if v != "PASS")
print("%d runs, %d failed" % (len(cell), fails))
sys.exit(1 if fails else 0)
