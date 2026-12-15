// ============================================================
// sinclair.typ -- the house style of the FujiNet ZX Spectrum books
//
// After the two books in the ZX Spectrum's box (the scans are in
// ../learn/): Sinclair Research's 1982 "ZX Spectrum Introduction"
// for the User's Manual, and Steven Vickers' "ZX Spectrum BASIC
// Programming" (second edition, 1983) for the Programmer's Manual.
//
// Kept: the booklet page in Helvetica, justified with an indent
// and no space between paragraphs; "Chapter n" over each page and
// the folio at the foot, both at the outer edge; keywords and keys
// in bold; BASIC in bold Helvetica with slashed zeros, indented;
// screens inside a drawn TV; ruled boxes; the Introduction's
// "n. Title" chapter heads and one-line contents; the BASIC book's
// full-page CHAPTER openers with their outlined numerals, its
// Summary lists and its Exercises.
//
// Changed: the screens are the Spectrum's own dots (tools/
// scr2svg.py) rather than type; machine code and C are set in the
// Spectrum's own character set; an index; no Sinclair marks.
//
// Both books import this file; build them with --root .. so the
// shared fonts/, images/ and this file are in reach.
// ============================================================

// ---------- fonts -------------------------------------------
#let f-body = "Helvetica"
#let f-zx   = "ZX Spectrum ROM"       // the ROM's character set (tools/mkfont.py)

// ---------- palette -----------------------------------------
#let ink   = rgb("#141414")
#let paper = rgb("#ffffff")
#let rule-ink = rgb("#141414")
// the four stripes the Spectrum wore, for the covers only
#let stripe-red    = rgb("#d8262e")
#let stripe-yellow = rgb("#f4c51f")
#let stripe-green  = rgb("#2c9f45")
#let stripe-blue   = rgb("#1e73be")

// ---------- geometry ----------------------------------------
// The books' A5, with the BASIC book's text block (about 118 by 175 mm).
#let page-w = 148mm
#let page-h = 210mm
#let mar-in = 16mm
#let mar-out = 14mm
#let text-w = page-w - mar-in - mar-out
#let body-size = 9pt

// ---------- chapters ----------------------------------------
// Each chapter leaves a mark where it starts; the running head is the chapter of the
// last mark at or before the page's top, and a chapter's first page (Introduction
// style) or its opener (BASIC book style) carries none.
#let ch-mark(num, title, toc: true, desc: none, keys: none, plain: false, label: none) = {
  [#metadata((num: num, title: title, toc: toc, desc: desc, keys: keys, plain: plain))<zx-ch>]
  // a chapter's own label goes on an invisible mark of its own, just after the chapter's
  if label != none [#metadata((chapter: num))#label]
}
#let ch-quiet() = [#metadata("quiet")<zx-quiet>]

#let page-is-quiet(loc) = {
  let p = counter(page).at(loc).first()
  query(<zx-quiet>).any(q => counter(page).at(q.location()).first() == p)
}

#let running-head = context {
  let here-page = here().page()
  if page-is-quiet(here()) { return }
  let marks = query(<zx-ch>).filter(m => m.location().page() <= here-page)
  if marks.len() == 0 { return }
  let m = marks.last().value
  if m.plain { return }
  let label = if type(m.num) == int { "Chapter " + str(m.num) } else { m.num }
  let odd = calc.odd(here-page)
  align(if odd { right } else { left }, text(size: 8.4pt, label))
}

#let page-foot = context {
  let here-page = here().page()
  let marks = query(<zx-ch>).filter(m => m.location().page() <= here-page)
  if marks.len() == 0 { return }
  let odd = calc.odd(here-page)
  align(if odd { right } else { left },
    text(size: 9pt, str(counter(page).get().first())))
}

// Captions as the Introduction's: "Figure 3" at the left, then the words.
#let caption-style(it) = align(left, text(size: 8.2pt,
  [#it.supplement #context it.counter.display(it.numbering)#if it.body != [] [#h(0.7em)#it.body]]))

// The whole document's setup. Use: #show: zx.with(title: "...")
#let zx(title: "", author: "FujiNet", body) = {
  set document(title: title, author: author)
  set page(width: page-w, height: page-h,
    margin: (inside: mar-in, outside: mar-out, top: 17mm, bottom: 17mm),
    fill: paper, header: running-head, header-ascent: 38%,
    footer: page-foot, footer-descent: 34%)
  set text(font: f-body, size: body-size, fill: ink, lang: "en", region: "gb",
    hyphenate: true, costs: (hyphenation: 160%, runt: 120%, widow: 300%, orphan: 300%))
  set par(justify: true, leading: 0.58em, spacing: 0.58em,
    first-line-indent: (amount: 1.1em, all: false))
  set smartquote(enabled: false)
  set list(marker: text(size: 0.8em, baseline: -0.1em, sym.bullet), indent: 0.9em,
    body-indent: 0.6em, spacing: 0.62em)
  set enum(indent: 0.4em, body-indent: 0.6em, spacing: 0.62em, numbering: "1.")
  set table(stroke: 0.5pt + ink)
  show strong: set text(weight: 700)
  show emph: set text(style: "oblique")
  show raw: set text(font: f-zx, size: 0.84em, tracking: -0.14em)
  show figure: set block(breakable: false)
  set place(clearance: 1.2em)
  show heading: set text(weight: 700)
  show figure.caption: caption-style
  body
}

// ---------- index -------------------------------------------
// ix("term") marks the place; ix("term", sub: "sub") a subentry. The mark prints nothing.
#let ix(term, sub: none) = [#metadata((term: term, sub: sub))<zx-ix>]

// ---------- headings ----------------------------------------
// The Introduction's chapter head: a new page, "6. Using the cassette recorder" in
// bold, and no running head on that page.
#let chapter(num, title, toc: true, desc: none, label: none) = {
  pagebreak(weak: true)
  ch-quiet()
  ch-mark(num, title, toc: toc, desc: desc, label: label)
  block(above: 0pt, below: 1.1em, sticky: true, {
    v(10mm)
    let head = if type(num) == int { str(num) + ". " + title } else { title }
    text(size: 17pt, weight: 700, tracking: -0.2pt, hyphenate: false,
      par(justify: false, leading: 0.35em, first-line-indent: 0pt, head))
  })
}

// The BASIC book's opener: a right-hand page with CHAPTER and the outlined numeral
// low at the right, then the chapter's own page: its title, and the Summary of what it
// teaches. keys: a list of lines, each content (bold keywords in it).
#let opener(num, title, keys: (), desc: none, toc: true, label: none) = {
  pagebreak(to: "odd", weak: true)
  ch-quiet()
  ch-mark(num, title, toc: toc, desc: desc, keys: keys, label: label)
  block(width: 100%, height: 100%, {
    place(bottom + right, dy: 4mm, align(right, {
      text(font: f-body, weight: 700, size: 40pt, tracking: -2.4pt,
        top-edge: "cap-height", bottom-edge: "baseline", "CHAPTER")
      v(-2mm)
      text(font: f-body, weight: 700, size: 190pt, tracking: -6pt, fill: rgb(0, 0, 0, 0),
        stroke: 1.6pt + ink, top-edge: "cap-height", bottom-edge: "baseline",
        if type(num) == int { str(num) } else { num })
    }))
  })
  pagebreak()
  block(above: 0pt, below: 1.0em, sticky: true,
    text(size: 17pt, weight: 700, tracking: -0.2pt, hyphenate: false,
      par(justify: false, leading: 0.35em, first-line-indent: 0pt, title)))
  if keys.len() > 0 {
    block(above: 0.4em, below: 1.4em, breakable: false, {
      text(weight: 700, size: 9.4pt, "Summary")
      v(0.3em)
      pad(left: 1.4em, par(justify: false, leading: 0.42em, first-line-indent: 0pt,
        keys.join(linebreak())))
    })
  }
}

// A head inside a chapter: bold, flush left, kept with what follows.
#let sect(title) = block(above: 1.5em, below: 0.75em, sticky: true,
  text(size: 10.4pt, weight: 700, hyphenate: false, title))
#let subsect(title) = block(above: 1.2em, below: 0.6em, sticky: true,
  text(size: 9pt, weight: 700, hyphenate: false, title))

// ---------- boxes and notes ---------------------------------
// A ruled box with a bold title, as "Making sure your program is saved".
#let boxed(title, body, breakable: false) = block(above: 1.2em, below: 1.2em, width: 100%,
  breakable: breakable, stroke: 0.6pt + ink, inset: (x: 7pt, y: 7pt), {
    if title != none { block(below: 0.7em, sticky: true, text(weight: 700, title)) }
    body
  })
// WARNING. as the Introduction set it: underlined, a full stop, run on.
#let warning(body) = block(above: 1em, below: 1em,
  par(first-line-indent: 0pt, [#underline(offset: 1.6pt, stroke: 0.6pt, text(weight: 700,
    "WARNING."))#h(0.5em)#body]))
#let note(body) = block(above: 1em, below: 1em,
  par(first-line-indent: 0pt, [#text(weight: 700, "Note.")#h(0.5em)#body]))
// What the dev-tree firmware does today and may change before it is released.
#let maychange(body) = block(above: 1.1em, below: 1.1em, width: 100%, breakable: false,
  stroke: (left: 1.6pt + ink), inset: (left: 8pt, y: 3pt),
  par(first-line-indent: 0pt, [#text(weight: 700, "Preliminary.")#h(0.5em)#body]))

// The BASIC book's Exercises: a head, then numbered questions.
#let exercises(..items) = block(above: 1.6em, below: 1em, {
  block(below: 0.8em, sticky: true, text(weight: 700, size: 9.4pt, "Exercises"))
  set par(first-line-indent: 0pt)
  enum(spacing: 0.9em, ..items)
})

// ---------- keys and the cursor -----------------------------
// Keys are named in bold, as both books did.
#let key(name) = text(weight: 700, name)
#let ENTER = key("ENTER")
#let BREAK = key("BREAK")
#let CS = key("CAPS SHIFT")
#let SS = key("SYMBOL SHIFT")
#let SPACE = key("SPACE")
#let DELETE = key("DELETE")
#let EDIT = key("EDIT")
// The flashing cursor as the books print it: the letter in inverse, in the ROM's own
// character set. cursor("L"), cursor("K"), cursor("E"), cursor("G"), cursor("C").
#let cursor(letter, size: 1.05em) = box(baseline: 0.08em, text(font: f-zx, size: size,
  str.from-unicode(0xE100 + letter.to-unicode())))
// Characters as the Spectrum draws them, inline.
#let zxt(s, size: 0.95em) = text(font: f-zx, size: size, s)

// ---------- listings ----------------------------------------
// BASIC as the books set it: bold Helvetica, indented, zeros slashed so they aren't O.
#let slashed-zero = box({
  "0"
  place(top + left, dx: 0.1em, dy: 0.06em,
    line(start: (0.04em, 0.64em), end: (0.44em, 0em), stroke: 0.075em + ink))
})
#let bas-line(s) = {
  show "0": slashed-zero
  s
}
#let bas(..lines, indent: 2.2em, breakable: false) = block(above: 0.9em, below: 0.9em,
  inset: (left: indent), breakable: breakable, {
    set text(weight: 700, size: 8.8pt, hyphenate: false)
    set par(justify: false, leading: 0.42em, spacing: 0.42em, first-line-indent: 0pt,
      hanging-indent: 2.2em)
    lines.pos().map(bas-line).join(parbreak())
  })
#let basfile(path, indent: 2.2em, breakable: true) = {
  let lines = read(path).split("\n").filter(l => l.trim() != "")
  bas(..lines, indent: indent, breakable: breakable)
}
// One BASIC line or keyword inline: bold, zeros slashed.
#let b(s) = text(weight: 700, bas-line(s))

// Machine code and C in the Spectrum's own characters: strings, so Typst's markup never
// touches a quote or a dash. from/to: the first and last lines' starts, to show a part.
#let lst(..lines, indent: 0.6em, size: 7.4pt, breakable: false) = block(above: 0.9em,
  below: 0.9em, inset: (left: indent), breakable: breakable, {
    set text(font: f-zx, size: size, fill: ink, hyphenate: false)
    set par(justify: false, leading: 0.36em, spacing: 0.36em, first-line-indent: 0pt,
      hanging-indent: 4em)
    lines.pos().map(l => if l == "" { h(0pt) } else { l }).join(parbreak())
  })
#let lstfile(path, size: 7.4pt, indent: 0.6em, breakable: true, from: none, to: none) = {
  let lines = read(path).split("\n")
  if from != none {
    let first = lines.position(l => l.starts-with(from))
    assert(first != none, message: "lstfile: no line starts with " + from + " in " + path)
    lines = lines.slice(first)
    if to != none {
      let last = lines.slice(1).position(l => l.starts-with(to))
      assert(last != none, message: "lstfile: no line starts with " + to + " in " + path)
      lines = lines.slice(0, last + 2)
    }
  }
  while lines.len() > 0 and lines.last().trim() == "" { lines = lines.slice(0, -1) }
  lst(..lines, size: size, indent: indent, breakable: breakable)
}
// What to type: bold, indented, as "SAVE "Squares"" stands in the Introduction.
#let typed(s, indent: 2.2em) = block(above: 0.9em, below: 0.9em, inset: (left: indent),
  breakable: false, text(weight: 700, size: 8.8pt, hyphenate: false, bas-line(s)))

// ---------- the TV ------------------------------------------
// The books drew their screens in a TV's face: a wide rounded outline whose sides bow
// out a little. crt(width, body) draws one round body (the picture, 9:7).
#let crt(width, body) = {
  let w = width
  let h = width * 0.80
  let r = 0.09 * w      // corner
  let bow = 0.018 * w   // how far each side bows out
  box(width: w, height: h, {
    place(top + left, curve(stroke: 1.3pt + ink,
      curve.move((r, 0pt)),
      curve.cubic((w * 0.35, -bow), (w * 0.65, -bow), (w - r, 0pt)),
      curve.cubic((w - r * 0.35, 0pt), (w, r * 0.35), (w, r)),
      curve.cubic((w + bow, h * 0.35), (w + bow, h * 0.65), (w, h - r)),
      curve.cubic((w, h - r * 0.35), (w - r * 0.35, h), (w - r, h)),
      curve.cubic((w * 0.65, h + bow), (w * 0.35, h + bow), (r, h)),
      curve.cubic((r * 0.35, h), (0pt, h - r * 0.35), (0pt, h - r)),
      curve.cubic((-bow, h * 0.65), (-bow, h * 0.35), (0pt, r)),
      curve.cubic((0pt, r * 0.35), (r * 0.35, 0pt), (r, 0pt)),
      curve.close(mode: "straight")))
    place(center + horizon, box(width: w * 0.9, body))
  })
}

// A shot by its .svg path (make screens: tools/scr2svg.py), in a TV, as a figure.
// caption: the words after "Figure n".
#let zxscreen(path, caption, width: 0.64 * text-w, label: none, placement: auto) = {
  let f = figure(crt(width, image(path, width: 100%)), caption: caption, kind: image,
    supplement: [Figure], gap: 8pt, placement: placement)
  if label != none [#f#label] else { f }
}
// Two figures side by side, floated together to the top or foot of a page.
#let pair(a, b, placement: auto) = place(placement, float: true, clearance: 1.2em,
  grid(columns: (1fr, 1fr), column-gutter: 4mm, a, b))
// A part of a screen (an .svg made with --rows), in a thin frame, as a figure.
#let zxstrip(path, caption, width: 82%, label: none) = {
  let f = figure(box(stroke: 0.6pt + ink, image(path, width: width)), caption: caption,
    kind: image, supplement: [Figure], gap: 7pt)
  if label != none [#f#label] else { f }
}
// A drawing as a figure.
#let fig(path, caption, width: 100%, label: none, placement: none) = {
  let f = figure(image(path, width: width), caption: caption, kind: image,
    supplement: [Figure], gap: 7pt, placement: placement)
  if label != none [#f#label] else { f }
}
// figref(<label>) prints "Figure n".
#let figref(lbl) = context {
  let f = query(lbl).first()
  let n = counter(figure.where(kind: image)).at(f.location()).first()
  [Figure #n]
}
// pageref(<label>): the page number of a labelled place.
#let pageref(lbl) = context str(counter(page).at(query(lbl).first().location()).first())
// chref(<label>): "Chapter n" for a chapter's label, or for any label inside a chapter.
#let chref(lbl) = context {
  let at = query(lbl).first().location()
  let marks = query(selector(<zx-ch>).before(at))
  let m = marks.last().value
  if type(m.num) == int [Chapter #m.num] else [#m.num]
}

// ---------- tables ------------------------------------------
// A table: bold heads over a rule, hairlines between rows.
#let ztable(columns: (), breakable: false, size: 8.4pt, align: left + top, ..cells) = block(
  breakable: breakable, above: 1em, below: 1em, {
    set par(justify: false, first-line-indent: 0pt, leading: 0.45em)
    set text(size: size, hyphenate: false)
    let all = cells.pos()
    let n = columns.len()
    table(columns: columns, inset: (x: 4pt, y: 3.2pt), align: align,
      stroke: (x, y) => if y == 0 { (bottom: 0.8pt + ink) } else { (bottom: 0.3pt + ink) },
      table.header(..all.slice(0, n).map(c => text(weight: 700, c))),
      ..all.slice(n))
  })

// ---------- the contents ------------------------------------
// The Introduction's: CHAPTER n, the title in bold, the page in italic, one a line.
#let contents-intro() = context {
  ch-quiet()
  v(12mm)
  text(size: 17pt, weight: 700, "Contents")
  v(10mm)
  let marks = query(<zx-ch>).filter(m => m.value.toc)
  set par(justify: false, first-line-indent: 0pt, leading: 0.4em)
  for m in marks {
    let p = counter(page).at(m.location()).first()
    let lead = if type(m.value.num) == int { "CHAPTER " + str(m.value.num) } else {
      upper(m.value.num) }
    let title = if m.value.title == m.value.num { "" } else if m.value.title.ends-with("?") {
      m.value.title } else { m.value.title + "." }
    block(above: 0pt, below: 0.95em, [#text(size: 10.5pt, lead)#h(0.45em)#text(size: 8pt,
      weight: 700, title)#h(0.35em)#text(size: 8pt, style: "oblique", "Page " + str(p))])
  }
}
// The BASIC book's: two columns of blocks, CHAPTER n, the title in bold with its page,
// a line of what it is about, and the keywords it teaches in bold.
#let contents-basic() = context {
  ch-quiet()
  text(size: 17pt, weight: 700, "Contents")
  v(5mm)
  let marks = query(<zx-ch>).filter(m => m.value.toc)
  set par(justify: false, first-line-indent: 0pt, leading: 0.36em)
  columns(2, gutter: 6mm, {
    for m in marks {
      let p = counter(page).at(m.location()).first()
      let lead = if type(m.value.num) == int { "CHAPTER " + str(m.value.num) } else {
        upper(m.value.num) }
      block(above: 0pt, below: 1.25em, breakable: false, {
        text(size: 10.5pt, lead)
        linebreak()
        let title = if m.value.title == m.value.num { [] } else { text(weight: 700, m.value.title) }
        text(size: 7.8pt, [#title#h(0.3em)#text(style: "oblique", "Page " + str(p))])
        if m.value.desc != none { linebreak(); text(size: 7.8pt, m.value.desc) }
      })
    }
  })
}

// ---------- the index ---------------------------------------
#let index-page(title: "Index") = context {
  let marks = query(<zx-ix>)
  let terms = (:)
  for m in marks {
    let t = m.value.term
    let s = if m.value.sub == none { "" } else { m.value.sub }
    let f = str(counter(page).at(m.location()).first())
    let entry = terms.at(t, default: (:))
    let fol = entry.at(s, default: ())
    if f not in fol { fol.push(f) }
    entry.insert(s, fol)
    terms.insert(t, entry)
  }
  let keys = terms.keys().sorted(key: k => lower(k.trim("%").trim("#")))
  set text(size: 7.8pt)
  set par(justify: false, first-line-indent: 0pt, leading: 0.36em, spacing: 0.36em,
    hanging-indent: 1em)
  columns(2, gutter: 6mm, {
    let letter = ""
    for k in keys {
      let first = upper(k.trim("%").trim("#").first())
      let alpha = first >= "A" and first <= "Z"
      let group = if alpha { first } else { "#" }
      if group != letter {
        letter = group
        block(above: 0.9em, below: 0.35em, sticky: true, text(weight: 700, size: 8.6pt,
          if alpha { first } else { "Symbols" }))
      }
      let entry = terms.at(k)
      let main = entry.at("", default: ())
      par[#k#if main.len() > 0 [ #h(0.3em)#main.join(", ")]]
      for s in entry.keys().filter(x => x != "").sorted() {
        par[#h(0.8em)#s #h(0.3em)#entry.at(s).join(", ")]
      }
    }
  })
}

// ---------- notes and the even page count ---------------------
#let notes-page() = {
  pagebreak(weak: true)
  ch-quiet()
  text(size: 17pt, weight: 700, "Notes")
  v(6mm)
  stack(spacing: 7.2mm, ..range(22).map(_ => line(length: 100%, stroke: 0.4pt + ink)))
}
// Notes pages so the book's last page (the back cover) falls on an even page: the page is
// read at a fixed mark, so the answer can't move the mark.
#let pad-even() = {
  [#metadata("zx-end")<zx-end>]
  context {
    let at = query(<zx-end>).first().location()
    // the back cover follows this mark on a page of its own
    if calc.even(counter(page).at(at).first()) { notes-page() }
  }
}

// ---------- the covers --------------------------------------
// After the two books' covers: a painting to the edges, the name in outlined capitals
// running up the right side, the maker's mark at the top right and the book's name at the
// foot. Here the painting is tools/make_cover.py's, the outlined name is FUJINET, and the
// mark is FujiNet's own. No Sinclair marks.
#let wordmark(size, ink-colour, weight: 1.2pt) = rotate(-90deg, reflow: true,
  text(font: f-body, weight: 700, size: size, tracking: -0.02em, fill: rgb(0, 0, 0, 0),
    stroke: weight + ink-colour, top-edge: "cap-height", bottom-edge: "baseline", "FUJINET"))

#let cover(art, book, sub: none, stamp: "Preliminary") = {
  set page(margin: 0pt, header: none, footer: none, fill: rgb("#1a0d06"))
  ch-quiet()
  place(top + left, image(art, width: page-w, height: page-h, fit: "cover"))
  place(top + right, dx: -9mm, dy: 9mm, image("/images/fujinet-logo-white.png", width: 34mm))
  place(top + right, dx: -10mm, dy: 30mm, wordmark(36mm, white, weight: 1.6pt))
  place(bottom + right, dx: -10mm, dy: -11mm, align(right, {
    set par(leading: 0.3em, justify: false, first-line-indent: 0pt)
    text(fill: white, size: 7.6pt, [for the ZX Spectrum])
    linebreak()
    book
  }))
  if stamp != none {
    place(top + left, dx: 9mm, dy: 10mm, box(stroke: 1.2pt + white, inset: (x: 6pt, y: 4pt),
      text(fill: white, weight: 700, size: 9pt, tracking: 1.2pt, upper(stamp))))
  }
}

// The title page: the same outlined name in black, the book's name at the foot, and the
// credits at the left, as the Introduction's page 3.
#let title-page(book, credits) = {
  pagebreak(weak: true)
  ch-quiet()
  set page(header: none, footer: none)
  place(top + right, dx: 2mm, dy: -4mm, image("/images/fujinet-logo-trans.png", width: 30mm))
  place(top + right, dx: 0mm, dy: 18mm, wordmark(33mm, ink, weight: 1.1pt))
  place(bottom + right, dy: 4mm, book)
  place(bottom + left, dy: 2mm, block(width: 58mm, {
    set par(justify: false, first-line-indent: 0pt, leading: 0.38em, spacing: 0.9em)
    set text(size: 7.2pt)
    credits
  }))
}

// The back cover: the painting's ground, the maker's name and where to find it.
#let back-cover(body) = {
  pagebreak(weak: true)
  set page(margin: 0pt, header: none, footer: none, fill: rgb("#1a0d06"))
  ch-quiet()
  place(bottom + right, dx: -12mm, dy: -14mm, align(right, {
    set par(justify: false, first-line-indent: 0pt, leading: 0.38em, spacing: 0.8em)
    set text(fill: white, size: 7.6pt)
    body
  }))
}
