#!/usr/bin/env python3
"""mkwiki.py TEMPLATE.md OUT.md -- the GitHub-wiki edition of a book.

Copies TEMPLATE.md to OUT.md, replacing each line
  `{{screen NAME [FIRST:LAST]}}` with the screen shot NAME (screens/NAME.bin in the book's
      folder) as a text block, drawn by screen2txt.py the way a stock Model I shows it;
  `{{file PATH [LANG]}}` with the file PATH (from the book's folder) as a code block.
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import screen2txt  # noqa: E402


def render(path, rows):
    data = open(path, "rb").read()
    first, last = rows
    lines = ["".join(screen2txt.cell(b) for b in data[r * 64:r * 64 + 64]).rstrip()
             for r in range(first, last)]
    while lines and not lines[-1]:
        lines.pop()
    return "```\n" + "\n".join(lines) + "\n```"


def main():
    template, out = sys.argv[1:3]
    book = os.path.dirname(os.path.dirname(os.path.abspath(template)))
    text = open(template).read()

    def sub(match):
        name = match.group(1)
        rows = (0, 16)
        if match.group(2):
            rows = tuple(int(v) for v in match.group(2).split(":"))
        return render(os.path.join(book, "screens", name + ".bin"), rows)

    text = re.sub(r"^\{\{screen (\S+)(?: (\d+:\d+))?\}\}$", sub, text, flags=re.M)

    def inline(match):
        body = open(os.path.join(book, match.group(1))).read().rstrip("\n")
        return "```" + (match.group(2) or "") + "\n" + body + "\n```"

    text = re.sub(r"^\{\{file (\S+)(?: (\w+))?\}\}$", inline, text, flags=re.M)
    open(out, "w").write(text)


if __name__ == "__main__":
    main()
