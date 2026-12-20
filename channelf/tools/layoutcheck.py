#!/usr/bin/env python3
"""layoutcheck.py BOOK.pdf -- words outside the type area of the Channel F books' page.

The page is 10 x 7.5 in (720 x 540 pt) with 0.5 in side margins, the body between the green
rule (0.62 in down) and 0.6 in from the foot, and the folio below that. A word past a side
margin, below the folio band or above the rule is a layout fault: a line, table or listing
too wide for its column, or a page that overran. The covers and the green contents page
(the first two pages and the last) are skipped: they bleed on purpose.
"""
import re
import subprocess
import sys
from html import unescape

pdf = sys.argv[1]
xml = subprocess.run(["pdftotext", "-bbox", pdf, "-"], capture_output=True, text=True).stdout
pages = re.findall(r'<page width="([\d.]+)" height="([\d.]+)">(.*?)</page>', xml, re.S)
W, H = 720.0, 540.0
LEFT, RIGHT = 36.0, W - 36.0
TOP, FOOT = 0.34 * 72, H - 8.0      # above the rule's line, and the folio's band
TOL = 2.0
flags = 0
for n, (_, _, body) in enumerate(pages, 1):
    if n <= 2 or n == len(pages):
        continue
    for x0, y0, x1, y1, t in re.findall(
            r'<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">(.*?)</word>',
            body):
        x0, y0, x1, y1 = float(x0), float(y0), float(x1), float(y1)
        t = unescape(t)
        tol = 4.0 if re.search(r"[.,;:)\-—]$", t) else TOL
        if x0 < LEFT - TOL or x1 > RIGHT + tol or y0 < TOP or y1 > FOOT:
            print("p%3d  outside  x %.1f-%.1f  y %.1f-%.1f  %r" % (n, x0, x1, y0, y1, t))
            flags += 1
print("layout: %d word(s) outside the type area" % flags if flags else "layout: ok")
sys.exit(1 if flags else 0)
