// ============================================================
// osi.typ — the house style of the FujiNet Superboard II /
// Challenger 1P books
//
// After Ohio Scientific's August 1978 "Superboard II / Challenger
// 1P Users Manual" (the scan is in ../learn/): a typewritten
// letter page, all-capital heads centred and underlined, lettered
// sections with folios like "B-3", boxes typed out of = and :,
// figures in plain line art with their captions in capitals,
// full-page plates turned on their side, a black-framed cover in
// tight Helvetica with a "Preliminary" stamp, and a contents page
// headed in Lubalin Graph.
//
// Set well where the typist couldn't: real Courier at an even
// leading, listings in Letter Gothic as the 1978 program pages
// were, a contents with page numbers, an index, drawn keycaps,
// and screens in the C1P's own character ROM.
//
// Both books import this file; build them with --root .. so the
// shared fonts/, images/ and this file are in reach.
// ============================================================

// ---------- fonts -------------------------------------------
#let f-type  = "Courier 10 Pitch"     // the typewriter: body, heads, captions
#let f-list  = "Letter Gothic"        // program listings and tables
#let f-cover = "Helvetica"            // the cover and the stamp
#let f-disp  = "Lubalin Graph ITC Turner" // "Table of Contents", "Index" (Bold, 700)
#let f-scrn  = "OSI C1P Screen"       // the C1P's character ROM (tools/mkfont.py)

// ---------- palette -----------------------------------------
#let ink   = rgb("#151515")
#let paper = rgb("#ffffff")
#let glass = rgb("#121314")           // a TV with the C1P's white-on-black
#let phos  = rgb("#eef0f2")
#let wash  = rgb("#e4e4e2")           // the light tone behind tables' heads

// ---------- geometry ----------------------------------------
#let page-w = 8.5in
#let page-h = 11in
#let mar-l  = 1.1in
#let mar-r  = 1.0in
#let text-w = page-w - mar-l - mar-r   // 6.4in: 64 characters of 10-pitch type

// ---------- sections and folios ------------------------------
// Each lettered section starts a page and leaves a mark there; a folio is the
// section's letter and the page's place in it, "B-3". Pages before the first
// section (the cover, the contents) have none.
#let sec-mark(letter, title, toc: true) = [#metadata((letter: letter, title: title, toc: toc))<osi-sec>]

#let folio-of(loc) = {
  let marks = query(selector(<osi-sec>).before(loc))
  if marks.len() == 0 { return none }
  let m = marks.last()
  let start = counter(page).at(m.location()).first()
  let p = counter(page).at(loc).first()
  m.value.letter + "-" + str(p - start + 1)
}

#let page-foot = context {
  let f = folio-of(here())
  if f != none {
    align(center, text(font: f-type, size: 10pt, fill: ink, f))
  }
}

// The whole document's setup. Use: #show: osi.with(title: "...")
#let osi(title: "", author: "FujiNet", body) = {
  set document(title: title, author: author)
  set page(width: page-w, height: page-h,
    margin: (left: mar-l, right: mar-r, top: 0.95in, bottom: 1.0in),
    fill: paper, footer: page-foot, footer-descent: 45%)
  set text(font: f-type, size: 10.6pt, fill: ink, lang: "en", region: "us",
    hyphenate: false)
  set par(justify: false, leading: 0.62em, spacing: 1.05em, first-line-indent: 0pt)
  // The typewriter's straight quotes and its dash of two hyphens.
  set smartquote(enabled: false)
  show "\u{2014}": "--"
  show "\u{2013}": "--"
  set list(marker: [--], indent: 0.35in, body-indent: 0.6em, spacing: 0.8em)
  set enum(indent: 0.35in, body-indent: 0.8em, spacing: 0.85em, numbering: "1.")
  set table(stroke: 0.6pt + ink)
  show strong: set text(weight: 700)
  show emph: it => underline(offset: 2pt, stroke: 0.6pt, it.body)
  show raw: set text(font: f-list, size: 1.08em)
  show figure: set block(breakable: false)
  show figure.caption: it => text(font: f-type, size: 9.6pt,
    [FIGURE #context it.counter.display(it.numbering). #upper(it.body)])
  body
}

// ---------- index -------------------------------------------
// ix("term") marks the place; ix("term", "sub") a subentry. The mark
// prints nothing.
#let ix(term, sub: none) = [#metadata((term: term, sub: sub))<osi-ix>]

// ---------- headings ----------------------------------------
// A section opener: a new page, the title in typed capitals, centred and
// underlined, as "GETTING YOUR COMPUTER "UP AND RUNNING"".
#let section(letter, title, toc: true, head: true) = {
  pagebreak(weak: true)
  sec-mark(letter, title, toc: toc)
  if head {
    v(0.1in)
    align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt, upper(title))))
    v(0.22in)
  }
}

// A head that starts a part of a section on the same page, centred and
// underlined like the opener, with a mark for the contents.
#let part(title) = {
  block(above: 2.0em, below: 1.1em, sticky: true, width: 100%,
    align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt, upper(title)))))
  [#metadata((title: title))<osi-part>]
}

// A side head: typed capitals at the margin, as "SYSTEM ARRIVAL". Set bold, which
// the typist couldn't, so the eye finds it.
#let sub(title) = block(above: 1.7em, below: 0.8em, sticky: true,
  text(weight: 700, upper(title)))
// A run-in head for a paragraph.
#let lead(title) = [#text(weight: 700, upper(title))#h(0.6em)]

// ---------- the typed boxes ---------------------------------
// The 1978 book typed its warnings and "ONLY" notes in a little box of = and :.
// typed-label("WARNING") sets one, centred.
#let typed-label(label) = {
  let n = label.len() + 4
  let rule = "=" * n
  align(center, block(breakable: false, above: 1.2em, below: 0.9em,
    text(size: 10pt, par(leading: 0.25em,
      [#rule#linebreak()#":"#h(0.6em * 1)#label#h(0.6em * 1)#":"#linebreak()#rule]))))
}

// A warning: the box, then the text in capitals beneath it, indented.
#let warning(body, label: "WARNING") = block(breakable: false, above: 1.2em, below: 1.2em, {
  typed-label(label)
  pad(x: 0.45in, text(size: 10pt, upper(body)))
})

// What applies to one machine only, as the 1978 "CHALLENGER 1P ONLY": the box,
// then the text with a rule down its left so its end is plain.
#let only(machine, body, breakable: true) = block(above: 1.3em, below: 1.3em, width: 100%,
  breakable: breakable, {
    typed-label(upper(machine) + " ONLY")
    block(width: 100%, stroke: (left: 0.8pt + ink), inset: (left: 12pt, y: 2pt), body)
  })

// The book's NOTE: typed capitals, run on.
#let NOTE(body) = block(above: 1em, below: 1em, inset: (left: 0.35in), [NOTE: #body])

// ---------- keycaps -----------------------------------------
// The C1P's black keys with white legends, drawn: the 1978 book typed <RETURN>.
#let key(name, font: f-cover) = box(baseline: 1.7pt, fill: ink, radius: 1.4pt,
  inset: (x: 2.8pt, top: 2.2pt, bottom: 1.9pt),
  text(font: font, weight: 700, size: 7.4pt, fill: paper, tracking: 0.3pt, upper(name)))
#let RETURN = key("Return")
#let BREAK = key("Break")
#let SHIFT = key("Shift")
#let SHIFTLOCK = key("Shift Lock")
#let CTRL = key("Ctrl")
#let RUBOUT = key("Rub Out")
#let ESC = key("Esc")
#let SPACE = key("Space")

// ---------- listings ----------------------------------------
// Program lines in Letter Gothic, indented from the text as the 1978 pages set
// theirs. Strings, so Typst's markup never touches a quote or a dash.
#let lst(..lines, indent: 0.45in, size: 9.6pt, breakable: false) = block(above: 1em,
  below: 1em, inset: (left: indent), breakable: breakable,
  text(font: f-list, size: size, fill: ink, par(leading: 0.5em, justify: false,
    lines.pos().join(linebreak()))))
// A program from a file. Long lines wrap with a hanging indent.
#let lstfile(path, size: 9.2pt, indent: 0.45in, breakable: true, from: none, to: none) = {
  let lines = read(path).split("\n")
  if from != none {
    let first = lines.position(l => l.starts-with(from))
    assert(first != none, message: "lstfile: no line starts with " + from + " in " + path)
    lines = lines.slice(first)
    if to != none {
      let last = lines.slice(1).position(l => l.starts-with(to))
      if last != none { lines = lines.slice(0, last + 1) }
    }
  }
  while lines.len() > 0 and lines.last().trim() == "" { lines = lines.slice(0, -1) }
  block(above: 1em, below: 1em, inset: (left: indent), breakable: breakable, {
    set text(font: f-list, size: size, fill: ink)
    set par(leading: 0.5em, justify: false, hanging-indent: 0.5in, spacing: 0.5em)
    lines.map(l => if l == "" { h(0pt) } else { l }).join(parbreak())
  })
}
// One inline: what to type, in Letter Gothic.
#let tt(s) = text(font: f-list, size: 1.02em, s)
// A line to type and RETURN.
#let typed(s, indent: 0.45in) = block(above: 0.9em, below: 0.9em, inset: (left: indent),
  breakable: false, { text(font: f-list, size: 10pt, s); h(0.8em); RETURN })

// ---------- figures -----------------------------------------
// A drawing in the text, its caption under it: FIGURE 3. THE CARD.
#let fig(path, caption, width: 100%, label: none, placement: none) = {
  let f = figure(image(path, width: width), caption: caption, kind: image, supplement: none,
    gap: 8pt, placement: placement)
  if label != none [#f#label] else { f }
}
// A full-page plate turned on its side, as the 1978 book printed its big
// drawings: the caption runs up the fore-edge. body is the landscape content,
// laid out on a (page-h - margins) x text-w area.
#let plate(body, caption, label: none) = {
  pagebreak(weak: true)
  // The plate turned a quarter: the drawing's top at the spine, its caption along
  // the fore-edge, read with the book turned. The figure's own caption is drawn
  // inside the turn, so it is left empty here and numbered by hand.
  let f = figure(kind: image, supplement: none, caption: none, gap: 0pt,
    rotate(-90deg, reflow: true, block(width: page-h - 2.15in, height: text-w, {
      place(top + center, block(width: 100%, height: text-w - 0.45in,
        align(center + horizon, body)))
      place(bottom + left, text(size: 9.6pt, context [FIGURE
        #counter(figure.where(kind: image)).get().first(). #upper(caption)]))
    })))
  if label != none [#f#label] else { f }
}

// ---------- the TV ------------------------------------------
// osiscreen(path) sets a shot from tools/c1pshots.lua (video RAM $D000-$D3FF and
// the last $D800 byte) cell for cell in the C1P's character ROM: the part a TV
// shows, 24 by 24 from row 4, column 5 of 32, or 48 by 12 from row 2, column 11
// of 64 when $D800 bit 0 is set. The C1P's dots aren't square on a TV: a 24x24
// cell is 4/3 as wide as it is tall, a 48x12 cell 1/3. Either window is 4:3.
#let shot-bytes(path) = read(path, encoding: none)
#let shot-wide(b) = b.len() > 1024 and calc.rem(b.at(1024), 2) == 1
// whole: all of video RAM, 32 by 32 or 64 by 16, for a program that draws past the
// TV's window (CP/M-65 does).
#let shot-geom(b, whole: false) = {
  let wide = shot-wide(b)
  if whole { if wide { (64, 0, 0, 64, 16) } else { (32, 0, 0, 32, 32) } }
  else if wide { (64, 2, 11, 48, 12) } else { (32, 4, 5, 24, 24) }
}
#let shot-rows(b, rows: none, whole: false) = {
  let (stride, row0, col0, w, h) = shot-geom(b, whole: whole)
  let r = range(row0, row0 + h)
  if rows != none { r = r.slice(rows.at(0), rows.at(1)) }
  r.map(row => range(col0, col0 + w).map(c =>
    str.from-unicode(0xE000 + b.at(row * stride + c))).join())
}
#let screen-box(path, width: 3.6in, rows: none, whole: false) = {
  let b = shot-bytes(path)
  let wide = shot-wide(b)
  let cols = shot-geom(b, whole: whole).at(3)
  // s is a cell's height; a cell is 1/3 (48x12) or 4/3 (24x24) of it wide
  let sx = if wide { 100% / 3 } else { 400% / 3 }
  let s = width / (cols * sx / 100%)
  let lines = shot-rows(b, rows: rows, whole: whole)
  block(fill: glass, radius: 0.09 * width, inset: (x: 0.07 * width, y: 0.06 * width),
    stack(spacing: 0pt, ..lines.map(l => box(height: s, width: width,
      scale(x: sx, y: 100%, origin: left, reflow: true,
        box(width: cols * s + 1pt, text(font: f-scrn, size: s, fill: phos, top-edge: "ascender",
          bottom-edge: "descender", l)))))))
}
// A screen as a numbered figure, with its caption.
#let osiscreen(path, caption, width: 3.6in, rows: none, whole: false, label: none,
  placement: none) = {
  let f = figure(screen-box(path, width: width, rows: rows, whole: whole), caption: caption,
    kind: image, supplement: none, gap: 8pt, placement: placement)
  if label != none [#f#label] else { f }
}
// One row of a screen as plain text, for prose that quotes it.
#let screen-text(path, row) = {
  let b = shot-bytes(path)
  let (stride, row0, col0, w) = if shot-wide(b) { (64, 2, 11, 48) } else { (32, 4, 5, 24) }
  range(col0, col0 + w).map(c => {
    let x = b.at((row0 + row) * stride + c)
    if x >= 0x20 and x < 0x7F { str.from-unicode(x) } else { " " }
  }).join().trim()
}
// C1P characters inline: osichars("A") or osichars(0xE5) for a ROM code.
#let osichar(code, size: 1em) = box(text(font: f-scrn, size: size,
  str.from-unicode(0xE000 + code)))

// ---------- tables ------------------------------------------
// Typed tables: a rule under the heads, Letter Gothic cells.
#let ttable(columns: (), breakable: false, size: 9.4pt, ..cells) = block(
  breakable: breakable, above: 1em, below: 1em, table(columns: columns,
  inset: (x: 5pt, y: 3.6pt),
  stroke: (x, y) => if y == 0 { (bottom: 0.9pt + ink) } else { (bottom: 0.3pt + ink) },
  align: left + top,
  ..cells.pos().enumerate().map(((i, c)) => if i < columns.len() {
    text(font: f-type, weight: 700, size: size, c)
  } else { text(font: f-list, size: size, c) })))

// A glossary entry, as the 1978 D-2 set them: the term, a dash, the meaning,
// with the turnover lines indented.
#let gloss(term, body) = block(above: 0.55em, below: 0.55em,
  par(hanging-indent: 0.45in, [#text(weight: 700, term)- #body]))

// ---------- the contents ------------------------------------
// The 1978 contents: "Table of Contents" in Lubalin Graph, the entries typed,
// the folio in a column at the right. Every section, and the parts inside it,
// with their folios.
#let contents(extra: ()) = context {
  align(center, text(font: f-disp, weight: 700, size: 30pt, tracking: -0.6pt, "Table of Contents"))
  v(0.3in)
  let secs = query(<osi-sec>).filter(m => m.value.toc)
  let parts = query(<osi-part>)
  set text(size: 10.2pt)
  block(width: 100%, inset: (x: 0.35in), {
    for (i, s) in secs.enumerate() {
      let next = if i + 1 < secs.len() { secs.at(i + 1).location() } else { none }
      let inner = parts.filter(p => {
        let pp = p.location().position()
        let sp = s.location().position()
        let after = (pp.page > sp.page) or (pp.page == sp.page and pp.y > sp.y)
        let before = next == none or {
          let np = next.position()
          (pp.page < np.page) or (pp.page == np.page and pp.y < np.y)
        }
        after and before
      })
      block(above: 0.9em, below: 0.3em, sticky: true, grid(columns: (1fr, 0.7in),
        text(weight: 700, s.value.letter + ".  " + upper(s.value.title)),
        align(right, folio-of(s.location()))))
      for p in inner {
        block(above: 0.25em, below: 0.25em, grid(columns: (1fr, 0.7in),
          pad(left: 0.4in, p.value.title), align(right, folio-of(p.location()))))
      }
    }
  })
}

// ---------- the index ---------------------------------------
#let index-page() = context {
  align(center, text(font: f-disp, weight: 700, size: 30pt, tracking: -0.6pt, "Index"))
  v(0.25in)
  let marks = query(<osi-ix>)
  let terms = (:)
  for m in marks {
    let t = m.value.term
    let s = if m.value.sub == none { "" } else { m.value.sub }
    let f = folio-of(m.location())
    if f == none { continue }
    let entry = terms.at(t, default: (:))
    let fol = entry.at(s, default: ())
    if f not in fol { fol.push(f) }
    entry.insert(s, fol)
    terms.insert(t, entry)
  }
  let keys = terms.keys().sorted(key: k => lower(k))
  set text(size: 9.4pt)
  set par(leading: 0.45em, spacing: 0.45em, hanging-indent: 0.25in)
  columns(2, gutter: 0.35in, {
    let letter = ""
    for k in keys {
      let first = upper(k.first())
      let alpha = first >= "A" and first <= "Z"
      if first != letter and (alpha or letter == "") {
        letter = if alpha { first } else { "#" }
        if alpha { block(above: 0.9em, below: 0.35em, sticky: true, text(weight: 700, first)) }
      }
      let entry = terms.at(k)
      let main = entry.at("", default: ())
      par[#k#if main.len() > 0 [, #main.join(", ")]]
      for s in entry.keys().filter(x => x != "").sorted() {
        par[#h(0.25in)#s, #entry.at(s).join(", ")]
      }
    }
  })
}

// ---------- a ruled page for notes ---------------------------
#let notes-page() = {
  pagebreak(weak: true)
  align(center, underline(offset: 3pt, stroke: 0.7pt, "NOTES"))
  v(0.25in)
  stack(spacing: 0.33in, ..range(24).map(_ => line(length: 100%, stroke: 0.5pt + ink)))
}
// Enough notes pages for the book to end on an even page. The page is read at
// a fixed mark, so the answer can't move the mark.
#let pad-even() = {
  [#metadata("osi-end")<osi-end>]
  context {
    let at = query(<osi-end>).first().location()
    if calc.odd(counter(page).at(at).first()) { notes-page() }
  }
}

// ---------- the cover ---------------------------------------
// After the 1978 cover: white stock, a heavy black frame, the title in tight
// Helvetica Bold capitals, a boxed "Preliminary" stamp turned up the page, and
// the date and maker at the foot. No Ohio Scientific marks.
// "II" as the 1978 cover set it: the Roman numeral, barred top and bottom.
#let roman-two(size) = box(baseline: 0pt, inset: (x: 0.02em), {
  let w = 0.62em
  box(width: w, height: 0.72em, {
    place(top + left, rect(width: w, height: 0.11em, fill: ink))
    place(bottom + left, rect(width: w, height: 0.11em, fill: ink))
    place(top + left, dx: 0.1em, rect(width: 0.15em, height: 0.72em, fill: ink))
    place(top + right, dx: -0.1em, rect(width: 0.15em, height: 0.72em, fill: ink))
  })
})

#let cover(lines, date: "", maker: "FujiNet", foot: none) = {
  set page(margin: 0pt, footer: none, fill: paper)
  place(top + left, dx: 0.55in, dy: 0.62in, rect(width: page-w - 1.1in,
    height: page-h - 1.3in, stroke: 4.2pt + ink))
  place(top + left, dx: 1.35in, dy: 2.35in, block(width: 5.5in, {
    set text(font: f-cover, weight: 700, size: 31pt, fill: ink, tracking: -0.9pt)
    set par(leading: 0.62em, spacing: 0.62em)
    for l in lines { par(l) }
  }))
  // the stamp
  place(top + left, dx: 2.05in, dy: 5.55in, rotate(-30deg, origin: center + horizon,
    block(stroke: 2.6pt + ink, inset: (x: 0.2in, y: 0.12in),
      text(font: f-cover, weight: 700, size: 30pt, tracking: -0.6pt, "Preliminary"))))
  place(top + right, dx: -1.35in, dy: page-h - 2.75in, align(right, {
    set text(font: f-cover, weight: 700, size: 21pt, tracking: -0.5pt)
    set par(leading: 0.9em)
    par(date)
    par(maker)
  }))
  if foot != none {
    place(bottom + center, dy: -0.3in, block(width: page-w - 1.4in, align(center,
      text(font: f-cover, size: 7pt, fill: ink, foot))))
  }
}

// ---------- references --------------------------------------
// figref(<label>) prints "FIGURE n" for a figure, a screen or a plate.
#let figref(lbl) = context {
  let f = query(lbl).first()
  let n = counter(figure.where(kind: image)).at(f.location()).first()
  [FIGURE #n]
}
// secref(<label>) prints a folio, "B-3", for any labelled place.
#let pageref(lbl) = context folio-of(query(lbl).first().location())
