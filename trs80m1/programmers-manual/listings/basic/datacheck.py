#!/usr/bin/env python3
"""datacheck.py SENDSTR.BIN FILE.BAS... -- the DATA bytes TERM and WEBGET POKE
in at 7F00h must be SENDSTR.ASM, assembled. Exits 1 if any file's differ."""
import re
import sys

want = list(open(sys.argv[1], "rb").read())
bad = 0
for path in sys.argv[2:]:
    got = []
    for line in open(path):
        match = re.match(r"\s*\d+\s+DATA\s+([\d,\s]+)$", line)
        if match:
            got += [int(v) for v in match.group(1).split(",") if v.strip()]
    if got != want:
        print("datacheck: %s's DATA isn't SENDSTR.ASM (%d bytes vs %d)" % (path, len(got), len(want)))
        bad = 1
    else:
        print("datacheck: %s: %d bytes, the same" % (path, len(got)))
sys.exit(bad)
