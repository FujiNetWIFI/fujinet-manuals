#!/usr/bin/env python3
"""unbake.py fujiconfigrom.h out.a52 -- CONFIG as the cartridge ships it: the
bytes of the firmware's baked header (pico/atari-5200/firmware/baked/), whose
first line names the fujinet-config revision it was made from."""
import re
import sys

src = open(sys.argv[1]).read()
body = src[src.index("{") + 1:src.rindex("}")]
data = bytes(int(h, 16) for h in re.findall(r"0x([0-9A-Fa-f]{2})", body))
size = int(re.search(r"FUJI_CONFIGROM_SIZE\s+(\d+)", src).group(1))
assert len(data) == size, f"{len(data)} bytes, header says {size}"
open(sys.argv[2], "wb").write(data)
print(f"{sys.argv[2]}: {size} bytes; {src.splitlines()[0]}")
