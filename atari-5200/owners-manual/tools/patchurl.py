#!/usr/bin/env python3
"""patchurl.py in.a52 out.a52 OLD NEW [all] -- a bench copy of a game that
talks to the book's own server: the default server address, OLD, replaced by
NEW (no longer than OLD) and NUL-padded, everything else byte for byte the
published image.  OLD must be there exactly once, or with "all" (a Super
Cart game that keeps a copy in every bank) at least once, every copy
replaced.  Used only for the screenshots; never published.
"""
import sys

src, dst, old, new = sys.argv[1:5]
every = sys.argv[5:] == ["all"]
data = bytearray(open(src, "rb").read())
o, n = old.encode(), new.encode()
assert len(n) <= len(o), "the new address must not be longer"
hits = []
i = data.find(o + b"\0")
while i >= 0:
    hits.append(i)
    i = data.find(o + b"\0", i + 1)
assert hits and (every or len(hits) == 1), f"{old}: {len(hits)} copies"
for i in hits:
    data[i:i + len(o)] = n + b"\0" * (len(o) - len(n))
open(dst, "wb").write(data)
print(f"{dst}: {old} -> {new} at " + ", ".join(f"${i:05X}" for i in hits))
