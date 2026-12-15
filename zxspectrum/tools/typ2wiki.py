#!/usr/bin/env python3
"""typ2wiki.py BOOKDIR OUT.md TITLE -- a book's GitHub-wiki edition, from its Typst sources.

Reads BOOKDIR/manual.typ's #include list and turns each chapter file into GitHub markdown,
knowing the small set of functions the two ZX books use (common/sinclair.typ and each
book's lib.typ): chapters and openers become heads, screens and drawings become pictures in
OUT's images/ folder, listings become code blocks, tables become tables. Screens are their
.svg made into .png (rsvg-convert); a drawing Typst makes itself is compiled on its own to a
.png (typst). Figure and chapter references are numbered as the PDF numbers them.
"""
import os
import re
import shutil
import subprocess
import sys
import tempfile

ZX = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


# ---------- a small reader for Typst calls ----------

def match_close(s, i, open_ch, close_ch):
    """s[i] is open_ch: the index of its partner, skipping strings and nesting."""
    depth = 0
    j = i
    while j < len(s):
        c = s[j]
        if c == '"':
            j += 1
            while j < len(s) and s[j] != '"':
                j += 2 if s[j] == "\\" else 1
        elif c == "\\":
            j += 1
        elif c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
            if depth == 0:
                return j
        j += 1
    raise ValueError("unbalanced from %d: %r" % (i, s[i:i + 60]))


def split_args(s):
    """The top-level comma-separated pieces of an argument list."""
    out, depth, cur, j = [], 0, "", 0
    while j < len(s):
        c = s[j]
        if c == '"':
            k = j + 1
            while k < len(s) and s[k] != '"':
                k += 2 if s[k] == "\\" else 1
            cur += s[j:k + 1]
            j = k + 1
            continue
        if c == "\\" and j + 1 < len(s):
            cur += s[j:j + 2]
            j += 2
            continue
        if c in "([{":
            depth += 1
        elif c in ")]}":
            depth -= 1
        if c == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += c
        j += 1
    if cur.strip():
        out.append(cur.strip())
    return out


def call_at(s, i):
    """s[i] is '#': (name, args string, trailing [body] or None, end index)."""
    m = re.match(r"#([A-Za-z][\w.-]*)", s[i:])
    if not m:
        return None
    name = m.group(1)
    j = i + m.end()
    args = None
    if j < len(s) and s[j] == "(":
        k = match_close(s, j, "(", ")")
        args = s[j + 1:k]
        j = k + 1
    body = None
    if j < len(s) and s[j] == "[":
        k = match_close(s, j, "[", "]")
        body = s[j + 1:k]
        j = k + 1
    return name, args, body, j


def unstring(a):
    a = a.strip()
    if a.startswith('"') and a.endswith('"'):
        return a[1:-1].replace('\\"', '"').replace("\\\\", "\\")
    return a


def content(a):
    a = a.strip()
    if a.startswith("[") and a.endswith("]"):
        return a[1:-1]
    return unstring(a)


def kwargs(args):
    pos, kw = [], {}
    for a in split_args(args or ""):
        m = re.match(r"([a-z-]+)\s*:\s*(.*)$", a, re.S)
        if m and not a.startswith(("[", '"')):
            kw[m.group(1)] = m.group(2).strip()
        else:
            pos.append(a)
    return pos, kw


# ---------- the book ----------

class Book:
    def __init__(self, bookdir, out):
        self.dir = bookdir
        self.name = os.path.basename(bookdir.rstrip("/"))
        # The firmware wiki keeps every page's pictures in one images/ folder.
        self.prefix = "zxspectrum-" + self.name
        self.out = out
        self.imgdir = os.path.join(os.path.dirname(out), "images")
        os.makedirs(self.imgdir, exist_ok=True)
        self.files = re.findall(r'#include "([^"]+)"', open(os.path.join(bookdir, "manual.typ")).read())
        self.figs = {}       # label -> number, from the first pass
        self.chapters = {}   # label -> "Chapter n", from the first pass
        self.nfig = 0
        self.ndraw = 0
        self.chap = None
        self.trailing = None
        self.dry = False

    # inline markup -> markdown
    def inline(self, s):
        out, i = "", 0
        while i < len(s):
            c = s[i]
            if c == "#":
                if s.startswith('#"', i):
                    k = i + 2
                    while s[k] != '"':
                        k += 2 if s[k] == "\\" else 1
                    out += unstring(s[i + 1:k + 1])
                    i = k + 1
                    continue
                call = call_at(s, i)
                if call:
                    name, args, body, end = call
                    out += self.inline_call(name, args, body)
                    i = end
                    continue
            if c == "\\" and i + 1 < len(s):
                nxt = s[i + 1]
                out += "  \n" if nxt in " \n" else nxt
                i += 2
                continue
            if c == "*":
                out += "**"
                i += 1
                continue
            if c == "_" and (i == 0 or not s[i - 1].isalnum()) or c == "_" and i + 1 < len(s) \
                    and not s[i + 1].isalnum():
                out += "*"
                i += 1
                continue
            if c == "<" and re.match(r"<[\w-]+>", s[i:]):
                i = s.index(">", i) + 1
                continue
            out += c
            i += 1
        return re.sub(r"[ \t]+\n", "\n", out)

    def inline_call(self, name, args, body):
        pos, kw = kwargs(args)
        keys = {"ENTER": "ENTER", "BREAK": "BREAK", "CS": "CAPS SHIFT", "SS": "SYMBOL SHIFT",
                "SPACE": "SPACE", "DELETE": "DELETE", "EDIT": "EDIT"}
        if name in keys:
            return "**%s**" % keys[name]
        if name in ("key", "b"):
            return "**%s**" % unstring(pos[0])
        if name == "cursor":
            return "`[%s]`" % unstring(pos[0])
        if name == "zxt":
            return "`%s`" % unstring(pos[0])
        if name == "figref":
            lbl = pos[0].strip("<>")
            return "Figure %s" % self.figs.get(lbl, "?")
        if name == "chref":
            lbl = pos[0].strip("<>")
            return self.chapters.get(lbl) or "?"
        if name in ("ix", "h", "v", "pageref", "ch-quiet"):
            return " " if name == "h" else ""
        if name == "sym.copyright":
            return "©"
        if name == "linebreak":
            return "  \n"
        if name in ("text", "emph", "strong", "underline", "box"):
            inner = body if body is not None else (content(pos[-1]) if pos else "")
            return self.inline(inner)
        return ""

    # block calls -> markdown blocks
    def image_for_screen(self, name):
        if self.dry:
            return "images/%s.png" % name
        src = os.path.join(self.dir, "screens", name + ".svg")
        dst = os.path.join(self.imgdir, self.prefix + "-" + name + ".png")
        subprocess.run(["rsvg-convert", "-z", "2", src, "-o", dst], check=True)
        return "images/" + os.path.basename(dst)

    def image_file(self, path):
        src = os.path.join(ZX, path.lstrip("/"))
        dst = os.path.join(self.imgdir, self.prefix + "-" + os.path.basename(src))
        shutil.copy(src, dst)
        return "images/" + os.path.basename(dst)

    def drawing(self, expr):
        self.ndraw += 1
        if self.dry:
            return "images/drawing.png"
        dst = os.path.join(self.imgdir, "%s-drawing-%d.png" % (self.prefix, self.ndraw))
        with tempfile.NamedTemporaryFile("w", suffix=".typ", dir=self.dir, delete=False) as t:
            t.write('#import "/%s/lib.typ": *\n#set page(width: auto, height: auto, margin: 3mm)\n'
                    '#set text(font: "Helvetica", size: 9pt)\n#%s\n' % (self.name, expr))
            tmp = t.name
        try:
            subprocess.run(["typst", "compile", "--root", ZX, "--font-path",
                            os.path.join(ZX, "fonts"), "--ignore-system-fonts", "--ppi", "200",
                            tmp, dst], check=True, capture_output=True)
        finally:
            os.unlink(tmp)
        return "images/" + os.path.basename(dst)

    def note_label(self, lbl):
        if lbl:
            lbl = lbl.strip().strip("<>")
            self.chapters[lbl] = self.chap

    def figure_md(self, src, caption, label=None):
        self.nfig += 1
        if label:
            self.figs[label.strip().strip("<>")] = self.nfig
            self.note_label(label)
        words = re.sub(r"\s+", " ", self.inline(caption)).strip() if caption else ""
        cap = "Figure %d" % self.nfig + (": " + words if words else "")
        return "![%s](%s)  \n*%s*\n" % (cap, src, cap)

    def code(self, lines, lang=""):
        return "```%s\n%s\n```\n" % (lang, "\n".join(lines))

    def table(self, pos, kw):
        ncol = len(split_args(kw["columns"].strip("()")))
        cells = [self.inline(content(c)).replace("\n", " ").replace("|", "\\|").strip()
                 for c in pos]
        rows = [cells[k:k + ncol] for k in range(0, len(cells), ncol)]
        md = "| " + " | ".join(rows[0]) + " |\n|" + "---|" * ncol + "\n"
        for r in rows[1:]:
            md += "| " + " | ".join(r + [""] * (ncol - len(r))) + " |\n"
        return md

    def block_call(self, name, args, body):
        pos, kw = kwargs(args)
        if name == "chapter":
            num = unstring(pos[0])
            title = unstring(pos[1])
            self.chap = ("Chapter " + num) if num.isdigit() else num
            self.note_label(kw.get("label"))
            head = ("%s. %s" % (num, title)) if num.isdigit() else title
            return "\n## %s\n" % head
        if name == "opener":
            num, title = unstring(pos[0]), unstring(pos[1])
            self.chap = "Chapter " + num
            self.note_label(kw.get("label"))
            md = "\n## Chapter %s: %s\n\n**Summary**\n\n" % (num, title)
            keys = split_args(kw.get("keys", "()").strip()[1:-1])
            for k in keys:
                md += "- %s\n" % self.inline(content(k)).replace("\n", " ")
            return md
        if name in ("sect", "subsect"):
            return "\n%s %s\n" % ("###" if name == "sect" else "####", unstring(pos[0]))
        if name == "scr":
            return self.figure_md(self.image_for_screen(unstring(pos[0])), content(pos[1]),
                                  kw.get("label"))
        if name == "pair":
            out = ""
            for p in pos:
                if p.startswith("["):        # a figure written out in a content block
                    inner = p[1:-1].strip()
                    call = call_at(inner, 0)
                    m = re.match(r"\s*(<[\w-]+>)", inner[call[3]:])
                    self.trailing = m.group(1) if m else None
                else:
                    call = call_at("#" + p, 0)
                out += self.block_call(call[0], call[1], call[2])
            return out
        if name == "fig":
            path = pos[0]
            m = re.match(r'IMG\("([^"]+)"\)', path)
            src = "/images/%s.png" % m.group(1) if m else unstring(path)
            return self.figure_md(self.image_file(src), content(pos[1]), kw.get("label"))
        if name == "figure":
            inner = pos[0].strip()
            m = re.match(r'box\(.*image\("([^"]+)"', inner, re.S)
            if m:
                src = self.image_file(m.group(1))
            else:
                src = self.drawing(inner)
            return self.figure_md(src, content(kw.get("caption", "[]")), self.trailing)
        if name == "listing":
            path = unstring(pos[0])
            text = open(os.path.join(self.dir, "listings", path)).read().rstrip("\n")
            lang = {"c": "c", "bas": "", "asm": "asm", "inc": "asm"}[path.rsplit(".", 1)[1]]
            return "*%s*\n\n%s" % (path, self.code(text.split("\n"), lang))
        if name in ("lst", "bas"):
            return self.code([unstring(a) for a in pos if not re.match(r"[a-z-]+\s*:", a)])
        if name == "typed":
            return self.code([unstring(pos[0])])
        if name == "ztable":
            return self.table(pos, kw)
        if name == "boxed":
            title = unstring(pos[0]) if pos else ""
            text = re.sub(r"[ \t]*\n[ \t]*", " ", self.inline(body or "")).strip()
            return "> **%s**\n>\n> %s\n" % (title, text)
        if name in ("warning", "note", "maychange"):
            label = {"warning": "WARNING.", "note": "Note.", "maychange": "Preliminary."}[name]
            text = re.sub(r"\s+", " ", self.inline(body or "")).strip()
            return "> **%s** %s\n" % (label, text)
        if name == "exercises":
            md = "**Exercises**\n\n"
            for n, a in enumerate(pos, 1):
                md += "%d. %s\n" % (n, self.inline(content(a)).replace("\n", " ").strip())
            return md
        if name == "marker-key":
            md = ""
            for a in pos:
                if a.startswith("cols"):
                    continue
                n, what = split_args(a.strip()[1:-1])
                md += "%s. %s\n" % (n, self.inline(content(what)).replace("\n", " ").strip())
            return md
        if name == "command-reference":
            import json
            cmds = json.load(open(os.path.join(self.dir, "tools", "commands.json")))
            names = {"FUJINET": "The FujiNet, device 70h", "NETWORK": "The network devices "
                     "N1: to N8:, 71h to 78h", "CLOCK": "The clock, device 45h", "DISK":
                     "The disks, devices 31h to 38h", "PRINTER": "The printer, device 40h",
                     "MODEM": "The modem, device 50h"}
            md = ""
            for dev in re.findall(r'"(\w+)"', args):
                md += "\n### %s\n\n| Command | Code | Parameters | Data | Reply | Notes |\n" \
                      "|---|---|---|---|---|---|\n" % names[dev]
                for c in (c for c in cmds if c["device"] == dev):
                    params = ", ".join("%s (%d)" % (q["name"], q["size"]) for q in c["params"])
                    cell = lambda v: v.replace("|", "\\|").replace("\n", " ")
                    md += "| %s | %s | %s | %s | %s | %s %s |\n" % (
                        c["name"], c["code"], cell(params or "none"), cell(c["data"]),
                        cell(c["reply"]), cell(c["summary"]) + ".", cell(c["notes"]))
            return md
        if name in ("contents-intro", "contents-basic", "index-page", "pad-even", "title-page",
                    "cover", "back-cover", "page", "pagebreak", "import", "show", "v", "ix"):
            return ""
        return self.inline_call(name, args, body)

    def chapter_md(self, path):
        text = open(os.path.join(self.dir, path)).read()
        text = "\n".join(l for l in text.split("\n")
                         if not l.lstrip().startswith(("//", "#import")))
        out, para, i = [], "", 0
        while i < len(text):
            if text[i] == "#" and (i == 0 or text[i - 1] == "\n"):
                call = call_at(text, i)
                if call and call[0] not in ("b", "key", "ENTER", "BREAK", "CS", "SS", "SPACE",
                                            "figref", "chref", "cursor", "zxt", "ix"):
                    if para.strip():
                        out.append(self.inline(para).strip())
                    para = ""
                    i = call[3]
                    m = re.match(r"\s*(<[\w-]+>)", text[i:])
                    self.trailing = m.group(1) if m else None
                    out.append(self.block_call(call[0], call[1], call[2]))
                    if m:
                        self.note_label(m.group(1))
                        i += m.end()
                    continue
            if text[i] == "\n" and text[i + 1:i + 2] == "\n":
                if para.strip():
                    out.append(self.inline(para).strip())
                para = ""
                i += 2
                continue
            para += text[i]
            i += 1
        if para.strip():
            out.append(self.inline(para).strip())
        return "\n\n".join(o.strip("\n") for o in out if o.strip())


def main():
    bookdir, out, title = sys.argv[1:4]
    book = Book(os.path.abspath(bookdir), os.path.abspath(out))
    book.dry = True
    for f in book.files:
        book.chapter_md(f)
    figs, chapters = book.figs, book.chapters
    book = Book(os.path.abspath(bookdir), os.path.abspath(out))
    book.dry = False
    book.figs, book.chapters = figs, chapters
    parts = ["# %s" % title, "",
             "*Preliminary edition, December 2026. The wiki edition of the PDF in "
             "`fujinet-manuals/zxspectrum/%s/`, made from the same sources by "
             "`make wiki`.*" % book.name, ""]
    for f in book.files:
        parts.append(book.chapter_md(f))
    md = "\n\n".join(parts) + "\n"
    md = re.sub(r"\n{3,}", "\n\n", md)
    open(out, "w").write(md)
    print("%s: %d figures, %d drawings" % (out, book.nfig, book.ndraw))


if __name__ == "__main__":
    main()
