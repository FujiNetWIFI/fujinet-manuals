#!/usr/bin/env python3
"""typ2wiki.py BOOKDIR OUT.md TITLE -- a Channel F book's GitHub-wiki edition, from its sources.

Reads BOOKDIR/manual.typ's #include list and turns each chapter file into GitHub markdown,
knowing the functions of common/fairchild.typ and the books' lib.typ: chapters and their
heads, steps (each with its screen), screens and drawings as pictures in OUT's images/
folder, tables, listings, and the Programmer's Guide's command cards, made from the same
tools/commands.json and ref/*.asm as the PDF. The firmware wiki keeps all its pictures in one
folder, so each is named channelf-<book>-<name>.png.
"""
import json
import os
import re
import shutil
import subprocess
import sys

CH = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))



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
        return re.sub(r'\\(.)', lambda m: {"t": "\t", "n": "\n"}.get(m.group(1), m.group(1)),
                      a[1:-1])
    return a


def content(a):
    a = a.strip()
    if a.startswith("[") and a.endswith("]"):
        return a[1:-1]
    return unstring(a)


def kwargs(args):
    pos, kw = [], {}
    for a in split_args(args or ""):
        m = re.match(r"([a-z][a-z0-9-]*)\s*:\s*(.*)$", a, re.S)
        if m and not a.startswith(("[", '"')):
            kw[m.group(1)] = m.group(2).strip()
        else:
            pos.append(a)
    return pos, kw




def drop_lets(text):
    """Every #let definition removed whole, however many lines its value runs to."""
    out, i = "", 0
    while True:
        j = text.find("#let ", i)
        if j < 0:
            return out + text[i:]
        out += text[i:j]
        k = j + 5
        while k < len(text) and (text[k].isalnum() or text[k] in "_-"):
            k += 1
        if k < len(text) and text[k] == "(":
            k = match_close(text, k, "(", ")") + 1
        eq = text.find("=", k)
        nl = text.find("\n", k)
        if eq < 0 or (0 <= nl < eq):
            i = nl + 1 if nl >= 0 else len(text)
            continue
        k = eq + 1
        while k < len(text) and text[k] in " \t":
            k += 1
        if k < len(text) and text[k] in "{[(":
            k = match_close(text, k, text[k], "}])"["{[(".index(text[k])]) + 1
        else:
            call = call_at("#" + text[k:], 0)
            k = k + call[3] - 1 if call else (text.find("\n", k) if "\n" in text[k:] else len(text))
        i = k


def strip_markup_dollars(s):
    return s.replace("\\$", "$")


def code_to_markup(s):
    """A Typst code block's statements, as markup: each call at a line's start gets its #."""
    s = re.sub(r"(?m)^(\s*)set ", r"\1#set ", s)
    return re.sub(r"(?m)^(\s*)([a-z][\w-]*)\(", r"\1#\2(", s)


def normalize_para(p):
    """One paragraph of markdown: indentation gone, lines joined, list items kept."""
    lines = [l.strip() for l in p.split("\n") if l.strip()]
    if not any(re.match(r"([-+]|\d+\.) ", l) for l in lines):
        return " ".join(lines)
    items, n = [], 0
    for l in lines:
        m = re.match(r"([-+]|\d+\.) (.*)", l)
        if m:
            if m.group(1) == "+":
                n += 1
                items.append("%d. %s" % (n, m.group(2)))
            else:
                items.append(m.group(1) + " " + m.group(2))
        elif items:
            items[-1] += " " + l
        else:
            items.append(l)
    return "\n".join(items)


BUTTONS = {"b-time": "button 1, TIME", "b-mode": "button 2, MODE", "b-hold": "button 3, HOLD",
           "b-start": "button 4, START", "b-reset": "RESET",
           "c-push": "push the plunger down", "c-pull": "pull the plunger up",
           "c-up": "tilt the knob away", "c-down": "tilt the knob toward you",
           "c-twl": "twist the knob left", "c-twr": "twist the knob right"}


class Book:
    def __init__(self, bookdir, out):
        self.dir = bookdir
        self.name = os.path.basename(bookdir.rstrip("/"))
        self.prefix = "channelf-" + self.name
        self.out = out
        self.imgdir = os.path.join(os.path.dirname(out), "images")
        os.makedirs(self.imgdir, exist_ok=True)
        self.files = re.findall(r'#include "([^"]+)"',
                                open(os.path.join(bookdir, "manual.typ")).read())
        self.labels = {}     # label -> chapter title
        self.chap = None
        self.nfig = 0
        self.results = {}
        res = os.path.join(bookdir, "ref", "results.json")
        if os.path.exists(res):
            self.results = json.load(open(res))

    # ---- paths and pictures ----
    def resolve(self, expr):
        """A path expression as the books write it: S("x"), IMG("x"), L("x"), "/a/b"."""
        expr = expr.strip()
        m = re.match(r'S\("([^"]+)"\)', expr)
        if m:
            return os.path.join(self.dir, "screens", m.group(1) + ".svg")
        m = re.match(r'G\("([^"]+)",\s*"([^"]+)"\)', expr)
        if m:
            return os.path.join(self.dir, "screens", "g-%s-%s.svg" % m.groups())
        m = re.match(r'IMG\("([^"]+)"\)', expr)
        if m:
            return os.path.join(CH, "images", m.group(1) + ".png")
        m = re.match(r'L\("([^"]+)"\)', expr)
        if m:
            return os.path.join(self.dir, "listings", m.group(1))
        p = unstring(expr)
        if p.startswith("/"):
            return os.path.join(CH, p.lstrip("/"))
        return os.path.join(self.dir, p)

    def picture(self, path):
        base = os.path.splitext(os.path.basename(path))[0]
        dst = os.path.join(self.imgdir, "%s-%s.png" % (self.prefix, base))
        if path.endswith(".svg"):
            subprocess.run(["rsvg-convert", "-w", "440", path, "-o", dst], check=True)
        else:
            shutil.copy(path, dst)
        return "images/" + os.path.basename(dst)

    def figure(self, path, caption=""):
        self.nfig += 1
        cap = re.sub(r"\s+", " ", self.inline(caption)).strip() if caption else ""
        alt = cap or os.path.basename(path)
        md = "![%s](%s)" % (alt.replace("]", ""), self.picture(path))
        if cap:
            md += "  \n*%s*" % cap
        return md + "\n"

    # ---- inline markup ----
    def inline(self, s):
        out, i = "", 0
        while i < len(s):
            c = s[i]
            if c == "#":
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
        if name in ("lead", "say"):
            inner = body if body is not None else content(pos[0])
            return "**%s**" % self.inline(inner).strip()
        if name == "hx":
            return "`%s`" % unstring(pos[0])
        if name == "chref":
            return "*%s*" % self.labels.get(pos[0].strip("<>"), "?")
        if name in ("ix", "h", "v", "end-mark", "colbreak"):
            return " " if name == "h" else ""
        if name == "linebreak":
            return "  \n"
        if name in ("text", "emph", "strong", "underline", "box"):
            inner = body if body is not None else (content(pos[-1]) if pos else "")
            out = self.inline(inner)
            return "*%s*" % out if name == "emph" else out
        return ""

    # ---- tables and code ----
    def table(self, ncol, cells):
        cells = [self.inline(content(c)).replace("\n", " ").replace("|", "\\|").strip()
                 for c in cells]
        rows = [cells[k:k + ncol] for k in range(0, len(cells), ncol)]
        md = "| " + " | ".join(rows[0]) + " |\n|" + "---|" * ncol + "\n"
        for r in rows[1:]:
            md += "| " + " | ".join(r + [""] * (ncol - len(r))) + " |\n"
        return md

    def code(self, lines, title=None):
        md = "*%s*\n\n" % title if title else ""
        return md + "```asm\n%s\n```\n" % "\n".join(lines).rstrip("\n")

    def file_lines(self, path, frm=None, to=None, before=None):
        lines = open(path).read().split("\n")
        if frm:
            first = next(k for k, l in enumerate(lines) if l.startswith(frm))
            lines = lines[first:]
            if to:
                last = next(k for k, l in enumerate(lines[1:]) if l.startswith(to))
                lines = lines[:last + 2]
            elif before:
                last = next(k for k, l in enumerate(lines[1:]) if l.startswith(before))
                lines = lines[:last + 1]
        while lines and not lines[-1].strip():
            lines.pop()
        return lines

    # ---- the command cards ----
    def card(self, c):
        md = "#### %s (%s)\n\n" % (c["name"], c["code"])
        md += "Device `%s`, NPARAM %s. %s.\n\n" % (c["dev"], c["nparam"], c["summary"])
        if c["params"]:
            md += "| No. | Size | Name | Meaning and range |\n|---|---|---|---|\n"
            for k, p in enumerate(c["params"], 1):
                rng = (" (%s)" % p["range"]) if p.get("range") else ""
                md += "| %d | %s | %s | %s%s |\n" % (k, p["size"], p["name"], p["meaning"], rng)
            md += "\n"
        else:
            md += "Parameters: none.\n\n"
        pl = c.get("payload")
        if isinstance(pl, dict) and str(pl.get("size", "0")) != "0":
            md += "Data after the parameters, %s bytes:\n\n" % pl["size"]
            lay = pl.get("layout")
            if isinstance(lay, list) and lay:
                md += "| Offset | Size | Field |\n|---|---|---|\n"
                md += "".join("| %s | %s | %s |\n" % tuple(r) for r in lay) + "\n"
            elif isinstance(lay, str):
                md += lay + "\n\n"
        rl = c.get("reply_layout") or []
        if rl:
            md += "Reply, at `$F800`:\n\n| Offset | Size | Field |\n|---|---|---|\n"
            md += "".join("| %s | %s | %s |\n" % tuple(r) for r in rl) + "\n"
            if c.get("reply"):
                md += c["reply"] + "\n\n"
        else:
            md += "Reply: %s.\n\n" % c.get("reply", "ACK, no data")
        fails = c.get("fails") or []
        if isinstance(fails, str):
            fails = [fails] if fails else []
        if fails:
            md += "Fails: %s.\n\n" % "; ".join(fails)
        if c.get("chf_note"):
            md += "> **On the Channel F:** %s\n\n" % c["chf_note"]
        md += self.code(self.file_lines(os.path.join(self.dir, c["example"])), "Example")
        r = self.results.get(c["name"])
        if r:
            md += "\n*In the rig: %s*\n" % r["note"]
        return md + "\n"

    def ref_section(self, device, topics_src):
        cmds = [c for c in json.load(open(os.path.join(self.dir, "tools", "commands.json")))
                if c["device"] == device]
        topics = []
        for t in split_args(topics_src.strip()[1:-1]) if topics_src.strip() not in ("()", "") else []:
            parts = split_args(t.strip()[1:-1])
            topics.append((unstring(parts[0]), re.findall(r'"([A-Z0-9_]+)"', parts[1])))
        named = {n for _, ns in topics for n in ns}
        rest = [c["name"] for c in cmds if c["name"] not in named]
        if rest:
            topics.append(("Other commands", rest))
        md = ""
        for title, names in topics:
            md += "\n### %s\n\n" % title
            for n in names:
                md += self.card(next(c for c in cmds if c["name"] == n))
        return md

    # ---- blocks ----
    def block_call(self, name, args, body):
        pos, kw = kwargs(args)
        if name == "chapter":
            title = unstring(pos[0])
            self.chap = title
            if kw.get("label"):
                self.labels[kw["label"].strip("<>")] = title
            head = "" if kw.get("head") == "false" else "\n## %s\n\n" % title
            return head + self.markup(body or "")
        if name == "program":
            prog, title = unstring(pos[0]), unstring(pos[1])
            self.chap = title
            if len(pos) > 2:
                self.labels[pos[2].strip().strip("<>")] = title
            md = "\n## %s\n\n%s\n\n" % (title, self.markup(body or ""))
            for shot, cap in (("shot", "cap"), ("shot2", "cap2")):
                if shot in kw:
                    md += self.figure(self.resolve('S(%s)' % kw[shot]), content(kw.get(cap, "[]")))
            lines = self.file_lines(os.path.join(self.dir, "listings", prog + ".asm"))
            return md + "\n" + self.code(lines, prog + ".asm")
        if name == "colhead":
            title = unstring(pos[0])
            if kw.get("label"):
                self.labels[kw["label"].strip("<>")] = title
            return "\n## %s\n" % title
        if name in ("sect", "subsect"):
            return "\n%s %s\n" % ("###" if name == "sect" else "####", unstring(pos[0]))
        if name == "step":
            n, head, text = unstring(pos[0]), content(pos[1]), content(pos[2])
            md = "%s. **%s** %s" % (n, self.inline(head).strip(),
                                    re.sub(r"\s+", " ", self.inline(text)).strip())
            if kw.get("button") in BUTTONS:
                b = BUTTONS[kw["button"]]
                md += " (%s.)" % (b[0].upper() + b[1:])
            md += "\n"
            if kw.get("shot"):
                md += "\n" + self.figure(self.resolve(kw["shot"]))
            return md
        if name in ("screen", "scrfig", "fig"):
            cap = content(pos[1]) if len(pos) > 1 else ""
            return self.figure(self.resolve(pos[0]), cap)
        if name == "callouts":
            items = re.findall(r'\(\s*"\w+",\s*\[([^\]]*)\]', args)
            md = self.figure(self.resolve(pos[0]))
            return md + "\n" + "".join("- %s\n" % self.inline(t).strip() for t in items)
        if name == "panel":
            legend = re.findall(r'"([^"]+)"', kw.get("legend", ""))
            if legend:
                return self.table(5, ["[Button]", "[1 TIME]", "[2 MODE]", "[3 HOLD]",
                                      "[4 START]", "[Does]"] + ["[%s]" % l for l in legend])
            return ""
        if name == "ftable":
            ncol = len(split_args(kw["columns"].strip("()")))
            return self.table(ncol, pos)
        if name == "controls":
            return self.table(2, ["[To]", "[Do this]"] + pos)
        if name == "trouble":
            return self.table(2, ["[If]", "[Check]"] + pos)
        if name == "code":
            lines = [unstring(a) for a in split_args(pos[0].strip()[1:-1])]
            return self.code(lines, unstring(kw["title"]) if "title" in kw else None)
        if name in ("codefile", "listing", "snip"):
            if name == "listing":
                path = self.resolve('L("%s")' % unstring(pos[0]))
                title = unstring(pos[0])
            elif name == "snip":
                path = os.path.join(self.dir, "snippets", unstring(pos[0]) + ".asm")
                title = unstring(pos[1])
            else:
                path = self.resolve(pos[0])
                title = unstring(kw["title"]) if "title" in kw else None
            lines = self.file_lines(path, unstring(kw["from"]) if "from" in kw else None,
                                    unstring(kw["to"]) if "to" in kw else None,
                                    unstring(kw["before"]) if "before" in kw else None)
            return self.code(lines, title)
        if name == "ref-section":
            return self.ref_section(unstring(pos[0]), pos[1])
        if name in ("prelim", "caution", "note", "maychange"):
            label = {"prelim": "Preliminary.", "caution": "Caution:", "note": "Note:",
                     "maychange": "May change."}[name]
            inner = body if body is not None else content(pos[0])
            text = re.sub(r"\s+", " ", self.inline(inner)).strip()
            if "\n- " in inner or "\n  - " in inner:
                text = self.markup(inner).replace("\n", "\n> ")
            return "> **%s** %s\n" % (label, text)
        if name in ("grid", "columns", "place", "block", "align", "pad"):
            parts = [p for p in pos if p.strip().startswith(("[", "{", "#", "callouts",
                                                             "head-text", "scrfig", "screen"))]
            md = ""
            for p in parts + ([body] if body else []):
                p = p.strip()
                if p.startswith("{"):
                    md += self.markup(code_to_markup(p[1:-1])) + "\n"
                elif p.startswith("["):
                    md += self.markup(p[1:-1]) + "\n"
                elif p.startswith("#"):
                    md += self.markup(p) + "\n"
                elif re.match(r"[\w-]+\(", p):
                    md += self.markup("#" + p) + "\n"
                else:
                    md += self.markup(p) + "\n"
            return md
        if name == "head-text":
            return "\n## %s\n" % unstring(pos[0])
        if name in ("cover", "contents-page", "back-cover", "pad-even", "end-mark",
                    "index-page", "import", "show", "let", "v", "ix", "set", "ctl", "btn",
                    "pagebreak", "colbreak", "quiet"):
            return ""
        return self.inline_call(name, args, body)

    def markup(self, text):
        text = drop_lets(text)
        text = "\n".join(l for l in text.split("\n")
                         if not l.lstrip().startswith(("//", "#import", "#let", "#set ")))
        out, para, i = [], "", 0
        while i < len(text):
            line_start = text.rfind("\n", 0, i) + 1
            if text[i] == "#" and text[line_start:i].strip() == "":
                call = call_at(text, i)
                if call and call[0] not in ("lead", "say", "hx", "chref", "ix", "h",
                                            "linebreak", "text", "emph", "strong"):
                    if para.strip():
                        out.append(normalize_para(self.inline(para)))
                    para = ""
                    out.append(self.block_call(call[0], call[1], call[2]))
                    i = call[3]
                    m = re.match(r"\s*(<[\w-]+>)", text[i:])
                    if m:
                        self.labels[m.group(1).strip("<>")] = self.chap
                        i += m.end()
                    continue
            if text[i] == "\n" and text[i + 1:i + 3].strip(" \t")[:1] in ("\n", ""):
                j = i + 1
                while j < len(text) and text[j] in " \t":
                    j += 1
                if j < len(text) and text[j] == "\n":
                    if para.strip():
                        out.append(normalize_para(self.inline(para)))
                    para = ""
                    i = j + 1
                    continue
            para += text[i]
            i += 1
        if para.strip():
            out.append(normalize_para(self.inline(para)))
        return "\n\n".join(o.strip("\n") for o in out if o.strip())


def main():
    bookdir, out, title = sys.argv[1:4]
    bookdir = os.path.abspath(bookdir)
    first = Book(bookdir, os.path.abspath(out))
    for f in first.files:                       # a first pass learns every label's chapter
        first.markup(strip_markup_dollars(open(os.path.join(bookdir, f)).read()))
    book = Book(bookdir, os.path.abspath(out))
    book.labels = first.labels
    parts = ["# %s" % title, "",
             "*Preliminary edition, December 2026. The wiki edition of the PDF in "
             "`fujinet-manuals/channelf/%s/`, made from the same sources by `make wiki`.*"
             % book.name, ""]
    for f in book.files:
        parts.append(book.markup(strip_markup_dollars(open(os.path.join(bookdir, f)).read())))
    md = re.sub(r"\n{3,}", "\n\n", "\n\n".join(parts) + "\n")
    open(out, "w").write(md)
    print("%s: %d pictures" % (out, book.nfig))


if __name__ == "__main__":
    main()
