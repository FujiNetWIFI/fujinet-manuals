// lib.typ -- the Programmer's Guide's own helpers. Every chapter file imports this.
#import "/common/fairchild.typ": *

#let S(name) = "/programmers-guide/screens/" + name + ".svg"
#let L(name) = "/programmers-guide/listings/" + name
#let IMG(name) = "/images/" + name + ".png"

// A program, whole or in part, as the rig assembled and ran it.
#let listing(name, ..args) = codefile(L(name), title: name, ..args)

// Hexadecimal as the guide writes it: $F800, F9h.
#let hx(s) = text(font: f-code, size: 0.95em, s)

// ---------- the command reference ---------------------------
// One card per command, typeset from tools/commands.json; the example is the very file
// tools/refrun.sh assembled and ran, and "In the rig" is what it got (build/refresults.json).
#let cmdlab(s) = text(weight: 700, size: 7pt, fill: green, tracking: 0.04em, upper(s))
#let mini-table(columns, head, rows, size: 7.4pt) = {
  set text(size: size)
  set par(leading: 0.36em, spacing: 0.36em)
  table(columns: columns, inset: (x: 3pt, y: 2.2pt),
    fill: (x, y) => if y == 0 { pale },
    stroke: (x, y) => if y == 0 { (bottom: 0.7pt + green) } else { (bottom: 0.25pt + ink) },
    table.header(..head.map(h => text(weight: 700, h))),
    ..rows.flatten())
}
#let ex-text(s) = if type(s) == str { s } else { s }

// The request's size on the TX page: each parameter is its size byte and its value, then
// the data. The reply's, from its layout. Either is none when a size varies.
#let num(v) = {
  let t = str(v).trim()
  if t.len() > 0 and t.clusters().all(c => c >= "0" and c <= "9") { int(t) } else { none }
}
#let tx-bytes(c) = {
  let sizes = c.params.map(p => num(p.size))
  if sizes.any(x => x == none) { return none }
  let n = sizes.map(x => x + 1).sum(default: 0)
  let pl = c.at("payload", default: none)
  if pl != none and type(pl) == dictionary {
    let m = num(pl.at("size", default: "0"))
    if m == none { return none }
    n += m
  }
  n
}
#let rx-bytes(c) = {
  let rl = c.at("reply_layout", default: ())
  if rl.len() == 0 { return none }
  let ends = rl.map(((o, s, f)) => if num(o) == none or num(s) == none { none } else {
    num(o) + num(s) })
  if ends.any(x => x == none) { none } else { ends.fold(0, calc.max) }
}

// "In the rig:" what the example got: the answer, the reply's length, its first bytes in
// hex (and as text, when they are text), and the run's note.
#let rig-line(r) = {
  let hexes = range(0, calc.min(r.head_hex.len(), 16), step: 2).map(k =>
    r.head_hex.slice(k, k + 2))
  let hexval(h) = h.clusters().fold(0, (n, c) => n * 16 + "0123456789ABCDEF".position(upper(c)))
  let bytes = hexes.map(hexval)
  let printable = bytes.len() > 2 and bytes.all(b => b >= 32 and b < 127)
  let shown = bytes.map(b => str.from-unicode(b)).join()
  let what = if r.ack == "ACK" {
    if r.len == 0 [ACK, no data] else {
      let astext = if printable [ (#text(font: f-code, shown))] else []
      let unit = if r.len == 1 [byte] else [bytes]
      let lead = if r.len > hexes.len() [, starting] else [:]
      [ACK, #r.len #unit#lead #text(font: f-code, hexes.join(" "))#astext]
    }
  } else if r.ack == "NAK" [NAK] else [no answer]
  let note = r.at("note", default: "")
  let line = if note.starts-with("no answer") { [#note] } else if note != "" {
    what + [; ] + [#note] } else { what }
  block(above: 0.4em, below: 0pt, text(size: 7.4pt, style: "oblique", [In the rig: #line.]))
}

#let cmdcard(c, results: (:)) = block(width: 100%, above: 1.1em, below: 1.2em,
  breakable: true, {
    set par(leading: 0.42em, spacing: 0.55em)
    let rx = rx-bytes(c)
    // the head: the name in Kabel, the code on a chip, and the one-line facts
    block(sticky: true, below: 0.4em, {
      line(length: 100%, stroke: 0.9pt + green)
      v(2pt)
      grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
        text(font: f-head, weight: 600, size: 11.5pt, fill: ink, tracking: -0.01em,
          hyphenate: false, c.name),
        box(fill: green, inset: (x: 4pt, y: 2.5pt), radius: 1.5pt,
          text(font: f-code, size: 9pt, fill: paper, weight: 700, c.code)))
      v(-1pt)
      let tx = tx-bytes(c)
      let txs = if tx == none { "varies" } else { str(tx) + " bytes" }
      let facts = [Device #hx(c.dev) • NPARAM #c.nparam • request #txs]
      if c.at("reply_layout", default: ()).len() > 0 {
        let rxs = if rx == none { "varies" } else { str(rx) + " bytes" }
        facts = [#facts • reply #rxs]
      }
      text(size: 7.6pt, facts)
    })
    text(size: 8.4pt, c.summary + ".")
    if c.params.len() > 0 {
      block(sticky: true, above: 0.6em, below: 0.25em, cmdlab("Parameters, in order"))
      mini-table((auto, auto, auto, 1fr), ([No.], [Size], [Name], [Meaning and range]),
        c.params.enumerate().map(((i, p)) => (str(i + 1), str(p.size), p.name,
          [#p.meaning#if p.at("range", default: "") != "" [ (#p.range)]])))
    } else {
      block(above: 0.6em, below: 0.25em, [#cmdlab("Parameters") #h(0.4em)#text(size: 7.8pt,
        "none")])
    }
    let pl = c.at("payload", default: none)
    if pl != none and type(pl) == dictionary and str(pl.at("size", default: "0")) != "0" {
      block(sticky: true, above: 0.6em, below: 0.25em, [#cmdlab("Data after the parameters")
        #h(0.4em)#text(size: 7.8pt, str(pl.size) + " bytes")])
      let lay = pl.at("layout", default: ())
      if type(lay) == array and lay.len() > 0 {
        mini-table((auto, auto, 1fr), ([Offset], [Size], [Field]),
          lay.map(((o, s, f)) => (str(o), str(s), f)))
      } else if type(lay) == str { text(size: 7.8pt, lay) }
    }
    let rl = c.at("reply_layout", default: ())
    if rl.len() > 0 {
      block(sticky: true, above: 0.6em, below: 0.25em, cmdlab("Reply, at $F800"))
      mini-table((auto, auto, 1fr), ([Offset], [Size], [Field]),
        rl.map(((o, s, f)) => (str(o), str(s), f)))
      if c.at("reply", default: "") != "" { text(size: 7.8pt, c.reply) }
    } else {
      block(above: 0.6em, below: 0.25em, [#cmdlab("Reply") #h(0.4em)#text(size: 7.8pt,
        c.at("reply", default: "ACK, no data"))])
    }
    let fails = c.at("fails", default: ())
    if type(fails) == str { fails = if fails == "" { () } else { (fails,) } }
    if fails.len() > 0 {
      block(above: 0.55em, below: 0.25em, [#cmdlab("Fails") #h(0.4em)#text(size: 7.8pt,
        fails.join("; ") + ".")])
    }
    if c.at("chf_note", default: "") != "" {
      block(above: 0.55em, below: 0.25em, stroke: (left: 1.6pt + green), inset: (left: 5pt),
        text(size: 7.8pt, [#text(weight: 700, "On the Channel F:") #c.chf_note]))
    }
    block(sticky: true, above: 0.6em, below: 0pt, cmdlab("Example"))
    codefile("/programmers-guide/" + c.example, size: 7.1pt)
    let r = results.at(c.name, default: none)
    if r != none { rig-line(r) }
  })

// A device's section of the reference: its commands, grouped by topic in the order given;
// a command the topics do not name still gets a card, under "Other commands".
#let ref-section(device, topics, results: (:)) = {
  let all = json("/programmers-guide/tools/commands.json").filter(c => c.device == device)
  let named = topics.map(((t, names)) => names).flatten()
  let rest = all.filter(c => c.name not in named)
  for (title, names) in topics + if rest.len() > 0 { (("Other commands", rest.map(c => c.name)),) } else { () } {
    block(above: 1.6em, below: 0.4em, sticky: true,
      text(font: f-head, weight: 500, size: 14pt, fill: green, title))
    for n in names {
      let found = all.filter(c => c.name == n)
      assert(found.len() == 1, message: "ref-section: no single " + n + " in " + device)
      cmdcard(found.first(), results: results)
    }
  }
}

// ---------- Appendix B: the library, from its own comments -----
// Every routine's header in booklib.inc is a comment block that starts "; NAME -- what it
// does" between two rules of dashes; the appendix prints those blocks, so it can never
// disagree with the code.
#let libref(path) = {
  let lines = read(path).split("\n")
  let blocks = ()
  let cur = none
  for l in lines {
    let m = l.match(regex("^; ([A-Z][A-Z0-9]*(?:, [A-Z][A-Z0-9]*)*) -- (.*)$"))
    if m != none {
      if cur != none { blocks.push(cur) }
      cur = (name: m.captures.at(0), text: (m.captures.at(1),))
    } else if cur != none and l.starts-with(";   ") {
      cur.text.push(l.slice(4).trim())
    } else if cur != none and l.starts-with("; ") and not l.starts-with("; ---") {
      cur.text.push(l.slice(2).trim())
    } else if cur != none {
      blocks.push(cur)
      cur = none
    }
  }
  if cur != none { blocks.push(cur) }
  ftable(columns: (17%, 1fr), size: 7.8pt, [Routine], [Takes, gives back, spoils],
    ..blocks.map(b => (text(font: f-code, size: 7.8pt, b.name), b.text.join(" "))).flatten())
}
