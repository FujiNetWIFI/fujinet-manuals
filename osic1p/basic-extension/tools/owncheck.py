#!/usr/bin/env python3
"""owncheck.py FNOSI DISK -- after runs/owndisk: DISK (the stock disk the run wrote
on) holds FUJNET's three tracks, byte for byte as the FujiNet BASIC disk has them,
and its BEXEC* begins with the line that loads them."""
import sys

sys.path.insert(0, sys.argv[1] + "/tools")
import os65d  # noqa: E402

fujinet = os65d.Disk.load(sys.argv[1] + "/build/os65d33-fujinet.65d")
own = os65d.Disk.load(sys.argv[2])
for track in (37, 38, 39):
    if own.sectors(track) != fujinet.sectors(track):
        sys.exit("track %d differs" % track)
lines = os65d.parse_program(own.read_file("BEXEC*"))[3]
first = lines[0]
print("BEXEC* line", first)
text = "%d %s" % (first[0], os65d.detokenize(first[1]))
if text != '1 IFPEEK(8960)>126THENDISK!"CA 6400=37,1":DISK!"GO 6400"':
    sys.exit("BEXEC* line 1 is " + text)
print("ok:", text)
