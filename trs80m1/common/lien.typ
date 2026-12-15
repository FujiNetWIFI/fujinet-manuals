// ============================================================
// lien.typ — the house style of the TRS-80 Model I FujiNet books
//
// After Radio Shack's 1977 "User's Manual for Level 1" (26-2101),
// Dr. David A. Lien's book: a landscape 10¾ × 8½ page, a wide
// text column on the left, a heavy halftone rule, and a narrow
// right-hand column of gray-screened notes and drawings with
// quoted captions; "Chapter N" set big in a Times bold; Century
// Schoolbook text; black keycaps; program lines in tracked sans
// capitals with a slashed zero; a "Learned in Chapter N" box at
// each chapter's end; ruled exercise and "Notes:" pages.
//
// Both books import this file; build them with --root .. so the
// shared fonts/, images/ and this file are in reach.
// ============================================================

// ---------- fonts -------------------------------------------
#let f-body  = "C059"                 // URW Century Schoolbook: body, notes
#let f-head  = "Nimbus Roman"         // URW Times: chapter titles, heads
#let f-sans  = "Helvetica"            // captions, keycaps, program lines
#let f-mono  = "Source Code Pro"      // assembly and C
#let f-scrn  = "Another Mans Treasure MIA 64C 2X3Y"  // the Model I's own ROM
#let f-cover = "Eurostile Extended"   // the cover lettering
#let f-type  = "Nimbus Mono PS"       // the typewritten personal note

// ---------- palette -----------------------------------------
#let ink     = rgb("#1b1b1a")
#let paper   = rgb("#ffffff")
#let screen  = rgb("#c4c4c2")         // the halftone gray, as a flat tone
#let phos    = rgb("#e9ecef")         // the Video Display's white phosphor
#let glass   = rgb("#141516")
#let cvr-gray = rgb("#9c9c9a")        // the cover's gray lettering

// ---------- geometry ----------------------------------------
#let page-w  = 10.75in
#let page-h  = 8.5in
#let mar-l   = 0.7in
#let main-w  = 5.75in
#let bar-x   = 6.78in                 // the halftone rule's left edge
#let bar-w   = 0.11in
#let side-x  = 7.12in                 // the right-hand column
#let side-w  = 3.25in
#let side-dx = side-x - mar-l         // the same, from the text column

// ---------- the halftone ------------------------------------
// A 45° dot screen, like the printer's 85-line screen on the book's
// notes and rules, drawn as dots so it stays crisp.
#let halftone(dot: 0.42pt, pitch: 1.5pt, fill: ink) = tiling(
  size: (pitch, pitch),
  {
    place(dx: pitch / 2 - dot / 2, dy: pitch / 2 - dot / 2,
      circle(radius: dot / 2, fill: fill))
    place(dx: -dot / 2, dy: -dot / 2, circle(radius: dot / 2, fill: fill))
    place(dx: pitch - dot / 2, dy: -dot / 2, circle(radius: dot / 2, fill: fill))
    place(dx: -dot / 2, dy: pitch - dot / 2, circle(radius: dot / 2, fill: fill))
    place(dx: pitch - dot / 2, dy: pitch - dot / 2, circle(radius: dot / 2, fill: fill))
  })
#let tone-light = halftone(dot: 0.5pt, pitch: 1.55pt)
#let tone-bar   = halftone(dot: 0.95pt, pitch: 1.5pt)

// ---------- page state --------------------------------------
// bar: the rule down the page; folio: page numbers on.
#let bar-on   = state("lien-bar", false)
#let folio-on = state("lien-folio", false)

#let page-bg = context {
  if bar-on.get() {
    place(top + left, dx: bar-x, rect(width: bar-w, height: page-h, fill: tone-bar))
  }
}

#let page-foot = context {
  if not folio-on.get() { return }
  let p = counter(page).get().first()
  let folio = text(font: f-body, size: 9pt, fill: ink, str(p))
  if calc.even(p) {
    place(left + horizon, folio)
  } else {
    place(right + horizon, dx: page-w - mar-l - main-w - 0.55in, folio)
  }
}

// The whole document's setup. Use: #show: lien.with(title: "...")
#let lien(title: "", author: "FujiNet", body) = {
  set document(title: title, author: author)
  set page(width: page-w, height: page-h,
    margin: (left: mar-l, right: page-w - mar-l - main-w, top: 0.72in, bottom: 0.8in),
    fill: paper, background: page-bg, footer: page-foot, footer-descent: 40%)
  set text(font: f-body, size: 10.6pt, fill: ink, lang: "en", region: "us",
    hyphenate: false, number-width: "proportional")
  set par(justify: false, leading: 0.62em, spacing: 1.05em, first-line-indent: 0pt)
  set smartquote(enabled: true)
  set list(marker: text(size: 0.8em, baseline: -0.1em, "■"), indent: 0.6em, body-indent: 0.55em,
    spacing: 0.75em)
  set enum(indent: 0.4em, body-indent: 0.55em, spacing: 0.75em)
  set table(stroke: 0.6pt + ink)
  show strong: set text(weight: 700)
  show figure.where(kind: "m1screen"): set block(breakable: false)
  show figure.caption.where(kind: "m1screen"): it => text(font: f-body, style: "italic",
    size: 9pt, [#it.supplement #context it.counter.display(it.numbering). #it.body])
  show raw: set text(font: f-mono, size: 1.25em)
  body
}

// ---------- marks for the contents --------------------------
#let toc-mark(kind, num, title, page-label: none) = metadata(
  (kind: kind, num: num, title: title))

// ---------- headings ----------------------------------------
// A chapter opener: "Chapter N" big and centred over the text
// column, a long breath of white, then the text. The contents
// list it as "Chapter N  title".
#let chapter(num, title, toc: true) = {
  bar-on.update(true)
  folio-on.update(true)
  pagebreak(weak: true)
  if toc { [#toc-mark("chapter", num, title)] }
  v(0.15in)
  align(center, text(font: f-head, weight: 700, size: 34pt,
    [Chapter #num]))
  v(0.55in)
}

// A front-matter or appendix head set over the text column,
// e.g. "This Manual and You", with the bar up or not.
#let front-head(title, toc: true, bar: false, size: 23pt, num: none) = {
  bar-on.update(bar)
  folio-on.update(true)
  pagebreak(weak: true)
  if toc { [#toc-mark("front", num, title)] }
  v(0.55in)
  text(font: f-head, weight: 700, size: size, title)
  v(0.25in)
}

// An appendix or program page: the heavy black rule across the
// text column, the title under it.
#let ruled-head(title, sub: none, toc: true, kind: "appendix", num: none, bar: true) = {
  bar-on.update(bar)
  folio-on.update(true)
  pagebreak(weak: true)
  if toc { [#toc-mark(kind, num, if sub == none { title } else { title + " " + sub })] }
  block(width: 100%, below: 0.18in, {
    rect(width: 100%, height: 5pt, fill: ink)
    v(4pt)
    text(font: f-head, weight: 700, size: 20pt, title)
    if sub != none {
      linebreak()
      text(font: f-head, weight: 700, size: 15pt, sub)
    }
  })
}

#let sect(title) = block(above: 1.55em, below: 0.65em, sticky: true,
  text(font: f-head, weight: 700, size: 12.5pt, title))
#let subsect(title) = block(above: 1.25em, below: 0.5em, sticky: true,
  text(font: f-head, weight: 700, size: 10.8pt, title))

// ---------- the right-hand column ---------------------------
// A gray-screened note, set at the current height in the right
// column. dy nudges it down when two would touch.
#let note-box(body) = block(width: side-w, fill: tone-light, inset: (x: 7pt, y: 6pt), {
  set text(font: f-body, weight: 700, size: 9.4pt, fill: ink)
  set par(leading: 0.5em, justify: false, spacing: 0.7em)
  body
})
#let note(body, dy: 0pt) = place(left, dx: side-dx, dy: dy, note-box(body))

// A drawing in the right column with a Lien caption under it:
//   #art("../images/card-hero.png", "HEY MA, IT'S ON THE NET!")
#let caption-text(s) = text(font: f-sans, weight: 700, size: 9pt, tracking: 0.3pt,
  ["#upper(s)"])
#let art-fig(path, caption: none, width: 2.7in) = block(width: side-w, align(center, {
    image(path, width: width)
    if caption != none {
      v(3pt)
      caption-text(caption)
    }
  }))
#let art(path, caption: none, width: 2.7in, dy: 0pt) = place(left, dx: side-dx, dy: dy,
  art-fig(path, caption: caption, width: width))

// While the drawings are being made: a box of the drawing's size.
#let art-ready = true
#let art-box(path, caption: none, width: 2.7in, dy: 0pt) = place(left, dx: side-dx, dy: dy,
  block(width: side-w, align(center, {
    block(width: width, height: width * 0.7, stroke: (dash: "dashed", paint: ink, thickness: 0.6pt),
      align(center + horizon, text(font: f-sans, size: 7pt, path.split("/").last())))
    if caption != none { v(3pt); caption-text(caption) }
  })))

// A drawing across the text column, the caption under it.
#let plate(path, caption: none, width: 100%, label: none) = block(breakable: false,
  above: 1.1em, below: 1.2em, width: 100%, align(center, {
    image(path, width: width)
    if caption != none {
      v(4pt)
      caption-text(caption)
    }
  }))

// ---------- keycaps -----------------------------------------
// The book's reversed keys: white capitals on a black key.
#let key(name, font: f-sans) = box(baseline: 1.6pt, fill: ink, radius: 1.2pt,
  inset: (x: 2.6pt, top: 2.1pt, bottom: 1.9pt),
  text(font: font, weight: 700, size: 7.6pt, fill: paper, tracking: 0.25pt, upper(name)))
#let ENTER = key("Enter")
#let BREAK = key("Break")
#let CLEAR = key("Clear")
#let SHIFT = key("Shift")
#let SPACE = key("Space")
#let LEFT  = key(sym.arrow.l, font: f-body)
#let RIGHT = key(sym.arrow.r, font: f-body)
#let UP    = key(sym.arrow.t, font: f-body)
#let DOWN  = key(sym.arrow.b, font: f-body)

// ---------- program lines -----------------------------------
// The book's program and screen lines: tracked sans capitals, the
// zero slashed (Ø) as the Video Display slashes it. Strings, so
// Typst's markup never touches a quote or a dash.
#let slz(s) = s.replace("0", "Ø")
#let bas(..lines, indent: 0.3in, size: 9.2pt, breakable: false) = block(above: 0.9em, below: 0.9em,
  inset: (left: indent), breakable: breakable,
  text(font: f-sans, size: size, tracking: 0.11em, fill: ink,
    par(leading: 0.62em, justify: false,
      lines.pos().map(l => slz(l)).join(linebreak()))))
// A BASIC program from a file, every line as the book sets program lines. A Model I
// line is longer than the column: it wraps with a hanging indent.
#let basfile(path, size: 8.6pt, breakable: true) = {
  let lines = read(path).split("\n").filter(l => l.trim() != "")
  block(above: 0.9em, below: 0.9em, inset: (left: 0.25in), breakable: breakable, {
    set text(font: f-sans, size: size, tracking: 0.09em, fill: ink)
    set par(leading: 0.6em, justify: false, hanging-indent: 0.35in, spacing: 0.6em)
    lines.map(l => slz(l)).join(parbreak())
  })
}
// Lines of a source file from the first that starts with `from` up to, not
// including, the first after it that starts with `to` (to the end if none).
#let excerpt(path, from, to: none) = {
  let lines = read(path).split("\n")
  let first = lines.position(l => l.starts-with(from))
  assert(first != none, message: "excerpt: no line starts with " + from + " in " + path)
  let rest = lines.slice(first + 1)
  let last = if to == none { none } else { rest.position(l => l.starts-with(to)) }
  let body = if last == none { lines.slice(first) } else { lines.slice(first, first + 1 + last) }
  while body.len() > 0 and body.last().trim() == "" { body = body.slice(0, -1) }
  body.join("\n")
}

// One inline: the word to type, as the book sets it.
#let tt(s) = text(font: f-sans, size: 0.88em, tracking: 0.1em, slz(s))
// A line to type followed by ENTER.
#let typed(s, indent: 0.3in) = block(above: 0.8em, below: 0.8em, inset: (left: indent),
  breakable: false, {
    text(font: f-sans, size: 9.2pt, tracking: 0.11em, slz(s))
    h(0.7em)
    ENTER
  })

// Assembly and C, in a light box.
#let code(src, lang: none, size: 8.4pt) = block(above: 0.9em, below: 0.9em, width: 100%,
  inset: (x: 8pt, y: 6pt), stroke: (left: 2.4pt + ink), breakable: true,
  text(font: f-mono, size: size, raw(src, lang: lang, block: true)))
#let codefile(path, lang: none, size: 8.2pt) = code(read(path), lang: lang, size: size)

// ---------- the Video Display -------------------------------
// m1screen(path) sets 1024 bytes of video RAM (a `shot` from
// tools/m1shots.lua) cell for cell in the Model I's own character
// ROM: white on a black screen, 64 by 16. A stock Model I has no
// lower case, so small letters show as capitals unless lower: true.
#let m1char(c, lower: false, nul: true) = {
  if c == 0 and not nul { return str.from-unicode(0xE020) }
  let code = if c < 0x20 { c + 0x40 }
    else if c >= 0x60 and c < 0x80 and not lower { c - 0x20 }
    else { c }
  str.from-unicode(0xE000 + code)
}
#let m1lines(path, lower: false, rows: (0, 16), nul: true) = {
  let b = read(path, encoding: none)
  range(rows.at(0), rows.at(1)).map(r =>
    range(64).map(c => m1char(b.at(r * 64 + c), lower: lower, nul: nul)).join())
}
// width: of the glass. Cells are a third of an em wide and an em
// tall, so 64 of them span 21⅓ em and 16 rows 16 em: 4 by 3.
#let screen-box(path, width: 4.0in, lower: false, rows: (0, 16), nul: true) = {
  let size = width / (64 / 3)
  let lines = m1lines(path, lower: lower, rows: rows, nul: nul)
  block(fill: glass, radius: 6pt * (width / 4in), inset: (x: size * 1.1, y: size * 0.9),
    stack(spacing: 0pt, ..lines.map(l => box(height: size, width: width,
      text(font: f-scrn, size: size, fill: phos, top-edge: "ascender",
        bottom-edge: "descender", l)))))
}
// A screen across the text column, numbered as a figure and floated to the top or
// bottom of the page; side: a note, side-art: anything, beside it in the right column.
#let m1screen(path, width: 4.0in, lower: false, rows: (0, 16), caption: none,
  side: none, side-art: none, side-dy: 0pt, float: true, label: none, nul: true) = {
  let body = block(breakable: false, width: 100%, {
    if side != none { place(top + left, dx: side-dx, dy: side-dy, note-box(side)) }
    if side-art != none { place(top + left, dx: side-dx, dy: side-dy, side-art) }
    align(center, screen-box(path, width: width, lower: lower, rows: rows, nul: nul))
  })
  if caption == none { return block(above: 1em, below: 1.1em, body) }
  let fig = figure(body, kind: "m1screen", supplement: [Fig.], caption: caption, gap: 4pt,
    placement: if float { auto } else { none })
  if label != none [#fig#label] else { fig }
}
// A smaller screen in the right column, where the cartoons were, at the current height.
#let side-screen(path, caption: none, width: 3.05in, dy: 0pt, lower: false, label: none) = {
  let fig = figure(screen-box(path, width: width, lower: lower), kind: "m1screen",
    supplement: [Fig.], caption: caption, gap: 4pt)
  place(left, dx: side-dx, dy: dy, block(width: side-w,
    if label != none [#fig#label] else { fig }))
}
// Any block with something beside it in the right column, moving with it.
#let beside(side, body, side-dy: 0pt, breakable: false) = block(breakable: breakable,
  width: 100%, above: 1em, below: 1em, {
    place(top + left, dx: side-dx, dy: side-dy, side)
    body
  })
// The same screen as plain text, for prose that quotes a line.
#let m1text(path, row, from: 0, to: 64) = {
  let b = read(path, encoding: none)
  range(from, to).map(c => {
    let x = b.at(row * 64 + c)
    if x < 0x20 { str.from-unicode(x + 0x40) } else if x < 0x80 { str.from-unicode(x) } else { " " }
  }).join().trim()
}

// ---------- panels ------------------------------------------
// The book's NOTE: a bold lead-in, run on.
#let NOTE(body) = block(above: 0.9em, below: 0.9em, [*NOTE:* #body])

// A caution set off by rules, for what can do harm.
#let caution(body, title: "CAUTION") = block(breakable: false, above: 1.1em, below: 1.1em,
  width: 100%, inset: (x: 10pt, y: 8pt), fill: tone-light, stroke: 1.4pt + ink, {
    text(font: f-head, weight: 700, size: 11pt, title)
    v(-0.2em)
    set par(leading: 0.58em)
    body
  })

// "One More Thought ..." — the book's aside in the text column.
#let thought(title, body) = block(breakable: false, above: 1.2em, below: 1.2em,
  width: 100%, inset: (x: 10pt, y: 8pt), stroke: (top: 1pt + ink, bottom: 1pt + ink), {
    text(font: f-head, weight: 700, size: 11pt, title)
    v(-0.2em)
    body
  })

// ---------- Learned in Chapter N ----------------------------
// cols: an array of (heading, (item, item, ...)) — usually three.
#let learned(num, cols, title: none) = {
  let heads = cols.map(c => c.at(0))
  let items = cols.map(c => c.at(1))
  let rows = calc.max(..items.map(i => i.len()))
  block(breakable: false, above: 1.3em, below: 1.2em, width: 100%, {
    // the title sits in the box's top rule
    box(width: 100%, height: 10pt, {
      place(horizon, line(length: 100%, stroke: 0.8pt + ink))
      place(center + horizon, box(fill: paper, inset: (x: 7pt),
        text(font: f-body, size: 11pt,
          if title != none { title } else [Learned in Chapter #num])))
    })
    v(-5pt)
    block(width: 100%, stroke: (left: 0.8pt + ink, right: 0.8pt + ink, bottom: 0.8pt + ink),
      inset: (x: 10pt, top: 8pt, bottom: 7pt),
      grid(columns: (1fr,) * cols.len(), column-gutter: 10pt, row-gutter: 4.5pt,
        ..heads.map(h => block(width: 100%, fill: tone-light, inset: (x: 4pt, y: 3pt),
          text(font: f-body, weight: 700, size: 9.8pt, h))),
        ..range(rows).map(r => items.map(i => if r < i.len() {
          text(size: 9.2pt, i.at(r))
        } else { [] })).flatten()))
  })
}

// ---------- exercises ---------------------------------------
#let rules(n, gap: 0.3in) = block(above: 0.5em, below: 0.9em, width: 100%,
  stack(spacing: gap, ..range(n).map(_ => line(length: 100%, stroke: 0.5pt + ink))))
#let exercise(id, body, lines: 3) = block(breakable: false, above: 1.2em, below: 0.6em, {
  block(above: 0pt, below: 0.4em, stroke: (top: 2.2pt + ink), inset: (top: 5pt), width: 100%,
    [*EXERCISE #id:* #body])
  rules(lines)
})

// ---------- Notes pages -------------------------------------
#let notes-page() = {
  bar-on.update(false)
  folio-on.update(true)
  pagebreak(weak: true)
  v(0.3in)
  align(center, text(font: f-head, weight: 700, size: 20pt, "Notes:"))
  v(0.25in)
  block(width: page-w - 2 * mar-l - 0.2in,
    stack(spacing: 0.29in, ..range(19).map(_ => line(length: 100%, stroke: 0.55pt + ink))))
}

// Notes pages enough to leave the back cover on an even page: one, then a
// second if the first fell on an even page. The page is read at a fixed mark,
// so the answer can't move the mark.
#let pad-notes() = {
  notes-page()
  [#metadata("lien-notes") <lien-notes>]
  context {
    let at = query(<lien-notes>).first().location()
    if calc.even(counter(page).at(at).first()) { notes-page() }
  }
}

// ---------- the contents ------------------------------------
// The book's contents page: Part heads, "Chapter N  title ....
// page", dotted leaders.
#let contents(title: "Table of Contents") = context {
  let marks = query(metadata).filter(m => type(m.value) == dictionary
    and m.value.at("kind", default: none) in ("chapter", "front", "appendix", "part",
      "program", "answers"))
  block(width: page-w - 2 * mar-l - 0.3in, {
    align(right, block(width: 5.4in, {
      set align(left)
      text(font: f-head, weight: 700, size: 21pt, title)
      v(-8pt)
      line(length: 100%, stroke: 2.4pt + ink)
      v(6pt)
      set text(size: 9.6pt)
      set par(leading: 0.45em, spacing: 0.42em)
      for m in marks {
        let mv = m.value
        let pg = counter(page).at(m.location()).first()
        let lead = box(width: 1fr, repeat(gap: 2.5pt, text(size: 8pt, ".")))
        if mv.kind == "part" {
          v(4pt)
          [*#mv.title* #lead #pg]
          linebreak()
        } else if mv.kind == "chapter" {
          [#h(0.3in)#box(width: 0.98in)[Chapter #mv.num]#mv.title #lead #pg]
          linebreak()
        } else {
          [#mv.title #lead #pg]
          linebreak()
        }
      }
    }))
  })
}

// ---------- tables ------------------------------------------
// The book's summary tables: bold heads over a rule, light rules
// between rows.
#let sumtable(columns: (), inset: (x: 4pt, y: 3.5pt), breakable: false, ..cells) = block(
  breakable: breakable, above: 0.9em, below: 0.9em, table(columns: columns, inset: inset,
  stroke: (x, y) => if y == 0 { (bottom: 1pt + ink) } else { (bottom: 0.3pt + ink) },
  align: left + top,
  ..cells.pos().enumerate().map(((i, c)) => if i < columns.len() {
    text(weight: 700, size: 9pt, c)
  } else { text(size: 9pt, c) })))

// A block across both columns, for a page with the bar off.
#let full-width(body) = block(width: page-w - 2 * mar-l, body)

// ---------- the cover ---------------------------------------
// After 26-2101's: black stock, a gray band, rounded gray frames,
// gray capitals in an extended grotesque. No Radio Shack or Tandy
// marks: the FujiNet logo stands where theirs stood.
#let cover(lines-top, band, lines-bottom, art: none, logo: none, corner: none,
  foot: "") = {
  set page(margin: 0pt, fill: rgb("#0b0b0b"), background: none, footer: none)
  bar-on.update(false)
  folio-on.update(false)
  let g = cvr-gray
  let frame = 10pt
  // the top panel: frame along the top and down the right
  place(top + left, dx: -0.6in, dy: 0.62in, rect(width: 10.75in + 0.6in - 0.42in,
    height: 3.25in, radius: (top-right: 0.9in, bottom-right: 0.9in),
    stroke: (top: frame + g, right: frame + g), fill: none))
  // the band
  place(top + left, dx: -0.6in, dy: 3.62in, rect(width: 10.75in + 0.6in - 0.42in,
    height: 0.95in, radius: (top-right: 0.45in, bottom-right: 0.45in), fill: g))
  // the bottom panel
  place(top + left, dx: -0.6in, dy: 4.38in, rect(width: 10.75in + 0.6in - 0.42in,
    height: 3.45in, radius: (top-right: 0.9in, bottom-right: 0.9in),
    stroke: (right: frame + g, bottom: frame + g), fill: none))
  if corner != none {
    place(top + right, dx: -0.5in, dy: 0.18in, align(center,
      text(font: f-sans, size: 8pt, fill: g, tracking: 0.8pt, corner)))
  }
  place(top + left, dx: 0.85in, dy: 1.05in, text(font: f-cover, weight: 700,
    size: 40pt, fill: g, tracking: 1.2pt, par(leading: 0.08em,
      lines-top.join(linebreak()))))
  if logo != none {
    place(top + right, dx: -0.95in, dy: 2.35in, image(logo, width: 2.35in))
  }
  place(top + right, dx: -0.95in, dy: 3.68in, text(font: f-cover, weight: 700,
    size: 58pt, fill: rgb("#0b0b0b"), band))
  if art != none {
    place(top + left, dx: 0.55in, dy: 4.62in, box(height: 3.0in, width: 4.2in,
      align(left + bottom, image(art, height: 3.0in))))
  }
  place(top + right, dx: -0.95in, dy: 5.1in, align(right, text(font: f-cover, weight: 700,
    size: 44pt, fill: g, tracking: 1.2pt, par(leading: 0.08em,
      lines-bottom.join(linebreak())))))
  place(bottom + center, dy: -0.22in, text(font: f-sans, size: 7.6pt, fill: g,
    tracking: 1.1pt, upper(foot)))
}
