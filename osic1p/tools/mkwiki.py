#!/usr/bin/env python3
"""mkwiki.py TEMPLATE.md OUT.md -- the GitHub-wiki edition of a book.

Copies TEMPLATE.md to OUT.md, replacing each line
  `{{screen NAME [whole]}}` with the screen shot NAME (screens/NAME.bin in the book's folder)
      as a text block: the window a TV shows, drawn by screen2txt.py, or all of video
      memory with `whole`;
  `{{file PATH [LANG]}}` with the file PATH (from the book's folder) as a code block.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import screen2txt  # noqa: E402


def render(path, whole):
    shot = open(path, "rb").read()
    lines = [l.rstrip() for l in screen2txt.lines(shot, whole=whole)]
    while lines and not lines[-1]:
        lines.pop()
    while lines and not lines[0]:
        lines.pop(0)
    # a run of empty rows prints as one
    kept = []
    for line in lines:
        if line or (kept and kept[-1]):
            kept.append(line)
    return "```\n" + "\n".join(kept) + "\n```"


def main():
    template, out = sys.argv[1:3]
    book = os.path.dirname(os.path.dirname(os.path.abspath(template)))
    text = open(template).read()

    def sub(match):
        return render(os.path.join(book, "screens", match.group(1) + ".bin"),
                      match.group(2) == "whole")

    text = re.sub(r"^\{\{screen (\S+)(?: (whole))?\}\}$", sub, text, flags=re.M)

    def inline(match):
        body = open(os.path.join(book, match.group(1))).read().rstrip("\n")
        return "```" + (match.group(2) or "") + "\n" + body + "\n```"

    text = re.sub(r"^\{\{file (\S+)(?: (\w+))?\}\}$", inline, text, flags=re.M)
    open(out, "w").write(text)


if __name__ == "__main__":
    main()
