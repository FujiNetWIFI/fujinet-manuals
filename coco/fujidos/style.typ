// ============================================================
// FUJIDOS OWNER'S MANUAL & PROGRAMMING GUIDE — house style
//
// Lines from "fonts" to "THE TELEVISION" are the Getting Started
// manual's preamble (../getting_started/manual.typ), and "THE
// PROGRAMMER'S FURNITURE" is the Programmer's Handbook's
// (../programmers-handbook/manual.typ), both carried over
// unchanged so the three books match (save that section heads are
// sticky, so none is left at the foot of a column).  What this book
// adds is at the end: the statement card and the captured screen.
// ============================================================

// No photographs in this book: every picture is drawn or captured.
#let photos = (:)

// ---------- fonts -------------------------------------------
#let f-body  = "C059"                  // URW Century Schoolbook — body
#let f-head  = "Century Schoolbook"    // Monotype bold — display heads
#let f-sans  = "Helvetica"             // keycaps, index headers, labels
#let f-cover = "Souvenir"              // the soft-serif cover lettering
#let f-scrn  = "Hot CoCo"              // genuine MC6847 VDG charset

// ---------- palette -----------------------------------------
#let ink     = rgb("#231f1c")          // letterpress near-black
#let paper   = rgb("#fbfaf6")          // warm white stock
#let note-bg = rgb("#f5f2bf")          // the pale yellow caution panel
#let grn-d   = rgb("#4e8c2f")          // ornament green, dark
#let grn-m   = rgb("#79b347")          // gradient bar middle
#let grn-l   = rgb("#cfe3a8")          // gradient bar light
#let rule-c  = rgb("#5a5a52")          // hairline rules
#let cvr-blu = rgb("#7aaedd")          // cover blue
#let cvr-mag = rgb("#d5418e")          // cover magenta

// VDG screen colors (tuned to a well-adjusted color TV)
#let vg = (
  g: rgb("#36a93b"),   // green
  y: rgb("#c9c93e"),   // yellow
  b: rgb("#23239b"),   // blue
  r: rgb("#9b2832"),   // red
  w: rgb("#e9e7df"),   // buff
  c: rgb("#3aa89c"),   // cyan
  m: rgb("#c4499f"),   // magenta
  o: rgb("#d06a26"),   // orange
  k: rgb("#0d0d0d"),   // black
)

// ---------- helpers ------------------------------------------
#let rp(s, n) = range(n).map(_ => s).join("")

// index + toc marks
#let chmark(title, subs) = metadata((kind: "chapter", title: title, subs: subs))
#let ix(..terms) = terms.pos().map(t => metadata((kind: "ix", term: t))).join()

// ---------- page foot: folio at the outer corner -------------
#let fst = state("folio", false)
#let foot = context {
  if not fst.get() { return }
  let p = counter(page).get().first()
  let folio = text(font: f-body, size: 9pt, fill: ink, str(p))
  if calc.even(p) {
    align(left + horizon, folio)
  } else {
    align(right + horizon, folio)
  }
}

// ---------- the Tandy double rule with center ornament -------
#let orn-rule = block(width: 100%, height: 9pt, {
  place(horizon, dy: -1.6pt, line(length: 100%, stroke: 0.7pt + rule-c))
  place(horizon, dy: 1.6pt, line(length: 100%, stroke: 0.7pt + rule-c))
  // the green pod with its darts
  place(center + horizon, box(width: 64pt, height: 9pt, fill: paper, {
    place(center + horizon, ellipse(width: 22pt, height: 7pt,
      fill: gradient.linear(grn-m, grn-d), stroke: 0.5pt + grn-d))
    place(horizon + left, dx: 6pt,
      polygon(fill: grn-d, (0pt, 2.6pt), (9pt, 0pt), (9pt, 5.2pt)))
    place(horizon + right, dx: -6pt,
      polygon(fill: grn-d, (0pt, 0pt), (0pt, 5.2pt), (9pt, 2.6pt)))
  }))
})

// ---------- chapter opener ------------------------------------
#let chapter(title, subs: (), toc: true) = {
  pagebreak(weak: true)
  if toc { chmark(title, subs) }
  v(0.25in)
  orn-rule
  v(10pt)
  align(center, text(font: f-head, weight: 700, size: 23pt,
    tracking: 0.8pt, fill: ink, upper(title)))
  v(8pt)
  orn-rule
  v(0.28in)
}

// ---------- section + sub-section heads -----------------------
#let sect(title) = block(above: 1.5em, below: 0.8em, breakable: false,
  sticky: true,
  text(font: f-head, weight: 700, size: 13pt, fill: ink, title))
#let subsect(title) = block(above: 1.3em, below: 0.6em, breakable: false,
  sticky: true,
  text(font: f-head, weight: 700, size: 10pt, fill: ink, title))

// ---------- the pale-yellow caution panel ---------------------
#let ybox(body, title: none) = block(above: 1.1em, below: 1.1em,
  breakable: false, width: 100%, fill: note-bg, inset: (x: 12pt, y: 9pt), {
    set par(justify: true, first-line-indent: 0pt)
    if title != none {
      align(center, text(font: f-head, weight: 700, size: 9.6pt, title))
      v(5pt)
    }
    text(weight: 700, size: 9.4pt, body)
  })

// ---------- green gradient end bar ----------------------------
#let gbar = block(width: 100%, above: 1.4em, below: 0.6em, align(right,
  box(width: 58%, stack(dir: ttb,
    rect(width: 100%, height: 3.4pt,
      fill: gradient.linear(paper, grn-l, angle: 0deg)),
    rect(width: 100%, height: 3.4pt,
      fill: gradient.linear(grn-l, grn-m, angle: 0deg)),
    rect(width: 100%, height: 3.4pt,
      fill: gradient.linear(grn-m, grn-d, angle: 0deg))))))

// ---------- keycaps: the black pill ---------------------------
#let key(l) = box(baseline: 22%, rect(fill: ink, radius: 4.5pt,
  inset: (x: 4pt, y: 2.2pt),
  text(font: f-sans, weight: 700, size: 6.4pt, fill: white, upper(l))))
// arrow keycaps use the genuine VDG arrow glyphs, like the CoCo keyboard
#let karr(s) = box(baseline: 22%, rect(fill: ink, radius: 4.5pt,
  inset: (x: 3.4pt, y: 1.8pt),
  text(font: f-scrn, size: 6.8pt, fill: white, s)))
#let key-up    = karr("\u{2191}")
#let key-down  = karr("\u{2193}")
#let key-left  = karr("\u{2190}")
#let key-right = karr("\u{2192}")
// the case's counterclockwise reset-arrow marking, drawn inline
#let rsym = box(width: 9pt, height: 8pt, baseline: 15%, {
  place(center + horizon, dy: 0.6pt, circle(radius: 3pt, stroke: 1.15pt + ink))
  place(top + left, rect(width: 4.4pt, height: 2.4pt, fill: paper))
  place(top + left, dx: 3.2pt, dy: -0.4pt,
    polygon(fill: ink, (3.4pt, 1.5pt), (0pt, 0pt), (0pt, 3pt)))
})

// ---------- "what you type" — the VDG face in print ink -------
#let tt(s) = text(font: f-scrn, size: 7.6pt, fill: ink, s)
// what you type on a PC, set like the manual's web addresses
#let pc(s) = text(font: f-sans, size: 8.2pt, fill: ink, s)
// page number of a label, for "(page 21)"-style cross-references
#let pg(lbl) = context str(counter(page).at(lbl).first())

// ---------- bullets -------------------------------------------
#let bl(body) = block(above: 0.45em, below: 0.45em,
  grid(columns: (0.16in, 1fr),
    align(left, move(dy: 2.2pt, circle(radius: 1.9pt, fill: ink))),
    par(leading: 0.5em, first-line-indent: 0pt, justify: true, body)))

// ---------- figures & photographs -----------------------------
#let figcap(num, title) = block(above: 0.55em, below: 1.1em,
  par(leading: 0.45em, first-line-indent: 0pt, justify: false,
    text(font: f-head, weight: 700, size: 9.2pt)[Figure #num. #title]))

#let phimg(file, desc, height: 2.2in) = {
  if photos.at(file, default: false) {
    align(center, image("images/" + file, height: height))
  } else {
    rect(width: 100%, height: height, fill: rgb("#f1efe6"),
      stroke: (paint: rule-c, thickness: 0.7pt, dash: "dashed"),
      align(center + horizon, par(justify: false, leading: 0.6em,
        text(font: f-body, size: 8pt, fill: rule-c,
          "[ PHOTO: " + file + " ]\n") +
        text(font: f-body, size: 8pt, style: "italic", fill: rule-c, desc))))
  }
}

#let fig(num, title, body) = block(breakable: false, above: 1.2em, below: 0.6em, {
  body
  figcap(num, title)
})

// ============================================================
// THE TELEVISION — 32x16 VDG screens, drawn cell-exact
// ============================================================
#let scrsz = 8.1pt
#let CW = scrsz * 2 / 3       // the MC6847 cell is 8x12 dots
#let CH = scrsz

// segments: N normal (black on green), I inverse (green on black),
// FB filler block of n cells in color c
#let N(s) = (txt: s, bg: vg.g, fg: vg.k)
#let I(s) = (txt: s, bg: vg.k, fg: vg.g)
#let FB(n, c) = (txt: none, n: n, bg: c)

#let vrow(..segs) = stack(dir: ltr, ..segs.pos().map(s => {
  let w = if s.txt == none { s.n * CW } else { s.txt.clusters().len() * CW }
  box(width: w, height: CH, fill: s.bg, clip: false,
    if s.txt != none {
      align(left + horizon, text(font: f-scrn, size: scrsz, fill: s.fg, s.txt))
    })
}))

// a full row of one color (unprinted CLS fill)
#let FR(c) = box(width: 32 * CW, height: CH, fill: c)

// the semigraphic "shadow" row: SG4 byte c|0x03 across, c|0x0B first
#let SH(c) = box(width: 32 * CW, height: CH, fill: vg.k, {
  place(bottom + left, rect(width: 32 * CW, height: CH / 2, fill: c))
  place(top + left, rect(width: CW / 2, height: CH / 2, fill: c))
})

// the set: black bezel (the VDG alphanumeric border) around 32x16
#let tv(..rows) = align(center, block(breakable: false, above: 1.1em, below: 0.7em,
  box(fill: vg.k, inset: (x: 0.3in, y: 0.22in), radius: 3pt,
    stack(dir: ttb, ..rows.pos()))))

// VDG arrows (Hot CoCo PUA: 6847 codes 0x1E up, 0x1F left)
#let vup = "\u{E05E}"
#let vleft = "\u{E05F}"

// ============================================================
// THE PROGRAMMER'S FURNITURE
//
// Everything above this line is the Getting Started manual's
// preamble, carried over unchanged so the two books match.
// Everything below it is what a reference needs and a
// getting-started guide does not.
// ============================================================

// ---------- the monospace face --------------------------------
// Hot CoCo is the MC6847 character set and has no lowercase, so
// it stays where the other book put it: what you type, and what
// the screen shows.  Program listings need a real monospace.
#let f-mono  = "Source Code Pro"

#let code-bg = rgb("#f2efe4")          // listing panel, warm
#let code-bd = rgb("#cfc9b6")          // its hairline
#let slate   = rgb("#46586a")          // the second language
#let dim     = rgb("#7a7568")          // line numbers, labels

// ---------- a code word in running prose ----------------------
#let cw(s) = text(font: f-mono, size: 8.1pt, fill: ink, s)

// ---------- a hexadecimal byte --------------------------------
// Typst reads a bare dollar sign as the start of a formula, and
// this book is made of dollar signs.  #hx("E2") writes $E2.
#let hx(v) = text(font: f-mono, size: 8.1pt, fill: ink, "$" + v)

// ---------- a centred devicespec ------------------------------
#let spec(s) = align(center, block(above: 0.7em, below: 0.7em,
  text(font: f-mono, size: 8.4pt, fill: ink, s)))

// ---------- numbered steps ------------------------------------
#let step(n, body) = block(above: 0.5em, below: 0.5em,
  grid(columns: (0.24in, 1fr), column-gutter: 4pt,
    align(right, text(font: f-head, weight: 700, size: 9.3pt, fill: grn-d,
      str(n) + ".")),
    par(leading: 0.5em, first-line-indent: 0pt, justify: true, body)))

// ---------- one code panel ------------------------------------
// Blank lines survive as spaces so that a listing's shape does.
#let cpanel(title, body, size: 7.4pt, accent: grn-d) = block(
  fill: code-bg, inset: (x: 8pt, y: 6pt), width: 100%,
  stroke: (left: 2.5pt + accent, rest: 0.6pt + code-bd), {
    set par(justify: false, leading: 0.48em, first-line-indent: 0pt)
    text(font: f-sans, weight: 700, size: 6.4pt, fill: accent,
      tracking: 0.5pt, upper(title))
    v(3pt)
    text(font: f-mono, size: size, fill: ink,
      body.split("\n").map(l => if l == "" { " " } else { l })
        .join(linebreak()))
  })

// ---------- the two languages, side by side -------------------
#let pair(asm-txt, c-txt, size: 7.4pt) = block(above: 0.8em, below: 0.9em,
  breakable: false, width: 100%,
  grid(columns: (1fr, 1fr), column-gutter: 9pt,
    cpanel("6809 assembler", asm-txt, size: size, accent: grn-d),
    cpanel("cmoc c", c-txt, size: size, accent: slate)))

// ---------- the two languages, one above the other ------------
// Inside the two-column narrative chapters a side-by-side pair
// would be 1.9in wide and wrap every line.  Stacked, each panel
// gets the full column: about 65 characters at 7.4pt.
#let vpair(asm-txt, c-txt, size: 7.4pt) = block(above: 0.8em, below: 0.9em,
  breakable: false, width: 100%, {
    cpanel("6809 assembler", asm-txt, size: size, accent: grn-d)
    v(4pt)
    cpanel("cmoc c", c-txt, size: size, accent: slate)
  })

// ---------- one language on its own ---------------------------
#let asmbox(t, size: 7.4pt) = block(above: 0.8em, below: 0.9em,
  breakable: false, cpanel("6809 assembler", t, size: size, accent: grn-d))
#let cbox(t, size: 7.4pt) = block(above: 0.8em, below: 0.9em,
  breakable: false, cpanel("cmoc c", t, size: size, accent: slate))
#let basbox(t, size: 7.4pt) = block(above: 0.8em, below: 0.9em,
  breakable: false, cpanel("extended color basic", t, size: size,
    accent: rgb("#8a6d2f")))
#let shbox(t, size: 7.4pt) = block(above: 0.8em, below: 0.9em,
  breakable: false, cpanel("at the prompt", t, size: size, accent: dim))


// ---------- a byte-by-byte frame diagram ----------------------
// Each field is (label, width-in-units). One unit is one byte
// unless the label says otherwise.
#let bytefield(..fields) = {
  let fs = fields.pos()
  let total = fs.fold(0, (a, f) => a + f.at(1))
  block(above: 1.0em, below: 1.0em, breakable: false, width: 100%,
    grid(columns: fs.map(f => f.at(1) * 1fr), column-gutter: 0pt,
      ..fs.map(f => block(width: 100%, height: 22pt, fill: code-bg,
        stroke: 0.6pt + code-bd,
        align(center + horizon,
          text(font: f-mono, size: 7.4pt, fill: ink, f.at(0)))))))
}

// ---------- SYMPTOM / REMEDY ----------------------------------
#let symrem(..rows) = {
  let cell(b) = {
    set par(leading: 0.5em, justify: false, first-line-indent: 0pt)
    set text(size: 8.8pt)
    b
  }
  table(columns: (1.9in, 1fr), stroke: 0.6pt + ink, inset: 6pt,
    table.header(
      text(font: f-head, weight: 700, size: 10pt)[Symptom],
      text(font: f-head, weight: 700, size: 10pt)[Remedy]),
    ..rows.pos().map(r => (cell(r.at(0)), cell(r.at(1)))).flatten())
}

// ---------- dot-leader definitions ----------------------------
#let dotdef(..rows) = block(above: 0.8em, below: 0.8em, {
  let lead = box(width: 1fr, inset: (bottom: 1.5pt),
    align(bottom, repeat(text(size: 7.5pt)[.#h(2.2pt)])))
  for r in rows.pos() {
    block(above: 0.4em, below: 0pt, {
      text(font: f-mono, size: 8.2pt, r.at(0))
      lead
      text(size: 9pt, r.at(1))
    })
  }
})

// ---------- a whole source file, read off the disk ------------
// Appendix C prints these.  Because the file is read at build
// time, a listing in this book cannot drift from one that
// builds.
#let code-listing(title, path, cols: auto, size: 6.4pt) = {
  let lines = read(path).split("\n")
  while lines.len() > 0 and lines.last().trim() == "" { lines.pop() }
  let w = str(lines.len()).len()
  let numbered = lines.enumerate().map(((i, l)) => {
    let n = str(i + 1)
    let gutter = rp(" ", w - n.len()) + n + "  "
    text(fill: dim, gutter) + text(fill: ink, if l == "" { " " } else { l })
  })
  block(breakable: true, above: 1.1em, below: 1.1em, {
    block(below: 0.5em, sticky: true, {
      text(font: f-head, weight: 700, size: 9.6pt, fill: ink, title)
      v(3pt)
      line(length: 100%, stroke: 0.9pt + grn-d)
    })
    set par(justify: false, leading: 0.42em, first-line-indent: 0pt)
    set text(font: f-mono, size: size)
    // A short file in two columns reads as a mistake; a long one in
    // one column wastes half the page.
    let c = if cols == auto { if lines.len() < 20 { 1 } else { 2 } } else { cols }
    if c == 1 {
      numbered.join(linebreak())
    } else {
      columns(c, gutter: 0.3in, numbered.join(linebreak()))
    }
  })
}
// ---------- appendix opener -----------------------------------
#let appendix(letter, title, subs: ()) = {
  pagebreak(weak: true)
  chmark("Appendix " + letter + ". " + title, subs)
  v(0.25in)
  orn-rule
  v(10pt)
  align(center, text(font: f-head, weight: 700, size: 15pt,
    tracking: 0.8pt, fill: grn-d, upper("Appendix " + letter)))
  v(4pt)
  align(center, text(font: f-head, weight: 700, size: 23pt,
    tracking: 0.8pt, fill: ink, upper(title)))
  v(8pt)
  orn-rule
  v(0.28in)
}

// ============================================================
// WHAT THIS BOOK ADDS
// ============================================================

// ---------- a syntax line --------------------------------------
// "OPEN \"I\",#{f},\"N:{url}\"": what you type upright, what you
// choose ({in braces}) in italic, the way Tandy set its formats.
#let syn(s, size: 8.6pt) = {
  let parts = s.split("{")
  let out = ()
  out.push(text(font: f-mono, size: size, fill: ink, parts.at(0)))
  for p in parts.slice(1) {
    let q = p.split("}")
    out.push(text(font: f-mono, size: size, style: "italic", fill: slate, q.at(0)))
    if q.len() > 1 {
      out.push(text(font: f-mono, size: size, fill: ink, q.slice(1).join("}")))
    }
  }
  box(out.join())
}

// ---------- the layer a word belongs to ------------------------
#let layer-c = (
  "DISK BASIC": rgb("#8a6d2f"),
  "HDB-DOS": slate,
  "FUJIDOS": grn-d,
  "COLOR BASIC": dim,
)
#let layer(l) = box(baseline: 20%, rect(fill: layer-c.at(l, default: dim),
  radius: 3pt, inset: (x: 4pt, y: 2pt),
  text(font: f-sans, weight: 700, size: 6pt, fill: white, tracking: 0.4pt, l)))

// ---------- the statement card ---------------------------------
// One card per word.  The checks in tools/ find every card by its
// metadata, so a word the ROM knows and this book does not is a
// failed build.
#let stmtlab(s) = text(font: f-sans, weight: 700, size: 6.4pt, fill: dim,
  tracking: 0.5pt, upper(s))

#let stmt(name, from: "FUJIDOS", syntax: (), errors: none, words: none,
          body) = block(width: 100%, above: 1.15em, below: 1.0em,
                        breakable: true, {
  metadata((kind: "stmt", words: if words == none { (name,) } else { words },
            layer: from))
  block(breakable: false, sticky: true, fill: code-bg,
    stroke: (left: 3pt + layer-c.at(from, default: dim), rest: 0.6pt + code-bd),
    inset: (x: 10pt, y: 7pt), width: 100%, {
    grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
      text(font: f-head, weight: 700, size: 11.5pt, fill: ink, name),
      layer(from))
    v(4pt)
    set par(leading: 0.45em, first-line-indent: 0pt, justify: false)
    let rows = ()
    for (i, sx) in syntax.enumerate() {
      rows.push(if i == 0 { stmtlab("type") } else { [] })
      rows.push(syn(sx))
    }
    if errors != none {
      rows.push(stmtlab("errors"))
      rows.push(text(size: 8.4pt, errors))
    }
    grid(columns: (40pt, 1fr), row-gutter: 4pt, column-gutter: 6pt, ..rows)
  })
  v(3pt)
  set par(first-line-indent: 0pt)
  body
})

// ---------- what you type, and what comes back -----------------
// A short session at the keyboard, set in the VDG face on paper.
#let session(..lines) = block(above: 0.7em, below: 0.8em, breakable: false,
  inset: (left: 0.2in), {
    set par(leading: 0.42em, justify: false, first-line-indent: 0pt)
    lines.pos().map(l => text(font: f-scrn, size: 7.6pt, fill: ink, l))
      .join(linebreak())
  })

// ---------- a captured screen ----------------------------------
// screens/NAME.bin is the 512 bytes of the text screen at $0400,
// saved by tools/rig.py from a Color Computer running FujiDOS 1.3.
// Each byte is drawn as the MC6847 draws it: $00-$3F inverse,
// $40-$7F normal, $80-$FF a semigraphics-4 block in its colour.
#let sg-colors = (vg.g, vg.y, vg.b, vg.r, vg.w, vg.c, vg.m, vg.o)

#let vdg-char(c) = {
  if c == 0x1E { "\u{2191}" }
  else if c == 0x1F { "\u{2190}" }
  else if c < 0x20 { str.from-unicode(c + 0x40) }
  else { str.from-unicode(c) }
}

#let vdg-sg(b) = {
  let c = sg-colors.at(calc.rem(calc.quo(b, 16), 8))
  let q(bit) = if calc.rem(calc.quo(b, bit), 2) == 1 { c } else { vg.k }
  box(width: CW, height: CH, grid(columns: (CW / 2, CW / 2),
    rows: (CH / 2, CH / 2),
    rect(width: CW / 2, height: CH / 2, fill: q(8)),
    rect(width: CW / 2, height: CH / 2, fill: q(4)),
    rect(width: CW / 2, height: CH / 2, fill: q(2)),
    rect(width: CW / 2, height: CH / 2, fill: q(1))))
}

#let vdg-row(bs) = {
  // runs of text cells that share a look, each set as one string
  let segs = ()
  let run = ""
  let inv = none
  for b in bs {
    if b >= 0x80 {
      if run != "" { segs.push(if inv { I(run) } else { N(run) }); run = "" }
      segs.push((sg: b))
      inv = none
    } else {
      let i = b < 0x40
      if inv != none and i != inv and run != "" {
        segs.push(if inv { I(run) } else { N(run) })
        run = ""
      }
      inv = i
      run += vdg-char(calc.rem(b, 64))
    }
  }
  if run != "" { segs.push(if inv { I(run) } else { N(run) }) }
  stack(dir: ltr, ..segs.map(s => if "sg" in s { vdg-sg(s.sg) } else {
    box(width: s.txt.clusters().len() * CW, height: CH, fill: s.bg,
      align(left + horizon, text(font: f-scrn, size: scrsz, fill: s.fg, s.txt)))
  }))
}

#let vdg-rows(path, from: 0, to: 16) = {
  let b = read(path, encoding: none)
  range(from, to).map(r => vdg-row(array(b.slice(r * 32, r * 32 + 32))))
}

#let vdg(path, from: 0, to: 16) = tv(..vdg-rows(path, from: from, to: to))

// ---------- a section opener -----------------------------------
// Tandy's Disk System manual opens each of its three sections with a
// page of its own: the section, its name, and who should read it.
#let section(num, title, body) = {
  pagebreak(weak: true)
  metadata((kind: "section", title: "Section " + num + ". " + title))
  v(1.6in)
  align(center, text(font: f-head, weight: 700, size: 15pt, tracking: 1pt,
    fill: grn-d, upper("Section " + num)))
  v(6pt)
  align(center, box(width: 4.6in, orn-rule))
  v(8pt)
  align(center, text(font: f-head, weight: 700, size: 28pt, tracking: 1pt,
    fill: ink, upper(title)))
  v(8pt)
  align(center, box(width: 4.6in, orn-rule))
  v(0.35in)
  align(center, box(width: 4.6in, {
    set par(justify: true, leading: 0.55em, spacing: 0.9em)
    text(weight: 700, size: 9.6pt, body)
  }))
}

// two text columns, as in the other books
#let cols2(body) = columns(2, gutter: 0.32in, body)
