#!/usr/bin/env python3
"""anchors.py BOARD-ANCHORS.scad OUT.json -- the Rev0 shell's anchors as JSON.

Reads the hardware's case/board-anchors.scad (written by its tools/case_parts.py from the
routed board): the board's size, its holes, and where every button, pin-hole, light and port
sits, in the shell's frame (mm, X east of J1's centre, Y north of the board's south edge).
The books draw their plan views of the card from these numbers, with each name's comment.
"""
import json
import re
import sys

NUMBER = r"-?\d+(?:\.\d+)?"


def value(text):
    text = text.strip()
    if re.fullmatch(NUMBER, text):
        return float(text)
    return json.loads(text)


def main():
    src, out = sys.argv[1:3]
    anchors = {}
    for line in open(src):
        code, _, comment = line.partition("//")
        for name, val in re.findall(r"(\w+)\s*=\s*([^;]+);", code):
            try:
                anchors[name] = value(val)
            except ValueError:
                continue
            if comment.strip() and "=" not in comment:
                anchors[name + "_note"] = comment.strip()
    with open(out, "w") as handle:
        json.dump(anchors, handle, indent=1, sort_keys=True)
        handle.write("\n")


if __name__ == "__main__":
    main()
