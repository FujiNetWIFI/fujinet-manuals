#!/usr/bin/env python3
"""setini.py FILE SECTION KEY VALUE -- set KEY=VALUE in [SECTION] of a fnconfig.ini."""
import re
import sys

path, section, key = sys.argv[1:4]
value = " ".join(sys.argv[4:]).strip()
text = open(path).read()
head = re.search(r"^\[%s\]\n" % re.escape(section), text, re.M)
if not head:
    text = text.rstrip("\n") + "\n\n[%s]\n" % section
    head = re.search(r"^\[%s\]\n" % re.escape(section), text, re.M)
body = re.compile(r"^%s=.*$" % re.escape(key), re.M)
end = text.find("\n[", head.end())
end = len(text) if end < 0 else end + 1
part = text[head.end():end]
part = body.sub(lambda _m: "%s=%s" % (key, value), part) if body.search(part) \
    else part + "%s=%s\n" % (key, value)
open(path, "w").write(text[:head.end()] + part + text[end:])
