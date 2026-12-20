// ============================================================
// fairchild.typ -- the house style of the FujiNet Channel F books
//
// After Fairchild's own 1976 booklet for the console, "The Fairchild
// Video Entertainment System: The Best of the Video Games, Explained."
// (Computer History Museum 102646127; the scan is in ../learn/).
//
// Kept: the 10 x 7.5 in landscape page on cream stock, printed in two
// inks, black and Fairchild's green; a thin green rule across the
// head of every page and the folio at the foot's outer corner; heads
// in ITC Kabel, green and tightly set; the body in Helvetica Light on a
// four-column grid, ragged right, with space between paragraphs; steps
// numbered with a bold lead-in, each beside the console button it
// uses and the screen it brings up, the screen in a black TV; the
// green contents page with a photograph; the black covers with the
// title in big green Kabel and a barred box for the maker's name.
//
// Changed: the screens are the console's own dots in their own
// colours (tools/chf2svg.py); the barred box holds the FujiNet logo,
// never Fairchild's; a Preliminary stamp; an index; programs and the
// command reference in Letter Gothic.
//
// Both books import this file; build them with --root .. so the
// shared fonts/, images/ and this file are in reach.
// ============================================================

// ---------- fonts -------------------------------------------
#let f-head  = "ITC Kabel Std"       // Victor Caruso's ITC Kabel, 1976: the booklet's heads
#let f-body  = "Helvetica"           // Light (300) for text, Bold for lead-ins
#let f-panel = "Eurostile Extended"  // the console's panel lettering
#let f-code  = "Letter Gothic"

// ---------- the two inks and the stock ----------------------
#let green = rgb("#5caa40")      // sampled from the booklet's green contents page
#let ink   = rgb("#231f1e")      // its black, on the cover
#let paper = rgb("#fcfbe6")      // the cream stock
#let tint  = rgb("#bade9c")      // the green tint behind its TV pictures
#let pale  = rgb("#e3efce")      // a lighter tint, for table heads and code panels

// ---------- geometry ----------------------------------------
#let page-w = 10in
#let page-h = 7.5in
#let mar-x  = 0.5in
#let mar-top = 0.62in
#let mar-bot = 0.6in
#let text-w = page-w - 2 * mar-x
#let gutter = 0.24in
#let body-size = 9pt

// ---------- chapters and marks ------------------------------
// A chapter leaves a mark where it starts; contents and cross references read the marks.
#let ch-mark(title, toc: true, label: none, num: none) = {
  [#metadata((title: title, toc: toc, num: num))<chf-ch>]
  if label != none [#metadata((chapter: title))#label]
}
// A page that wants no folio and no rule (covers, the green pages).
#let quiet() = [#metadata("quiet")<chf-quiet>]
#let page-is-quiet(loc) = {
  let p = counter(page).at(loc).first()
  query(<chf-quiet>).any(q => counter(page).at(q.location()).first() == p)
}

#let page-rule = context {
  if page-is-quiet(here()) { return }
  place(top + left, dy: 0.34in, line(length: page-w, stroke: 1.1pt + green))
}
#let page-foot = context {
  if page-is-quiet(here()) { return }
  let p = here().page()
  align(if calc.odd(p) { right } else { left },
    text(font: f-body, weight: 300, size: 9pt, str(counter(page).get().first())))
}

// The whole document. Use: #show: fairchild.with(title: "...")
#let fairchild(title: "", author: "FujiNet", body) = {
  set document(title: title, author: author)
  set page(width: page-w, height: page-h,
    margin: (x: mar-x, top: mar-top, bottom: mar-bot),
    fill: paper, background: page-rule, footer: page-foot, footer-descent: 40%,
    columns: 4)
  set columns(gutter: gutter)
  set text(font: f-body, weight: 300, size: body-size, fill: ink, lang: "en", region: "us",
    hyphenate: false, costs: (runt: 140%, widow: 400%, orphan: 400%))
  set par(justify: false, leading: 0.5em, spacing: 0.95em, first-line-indent: 0pt)
  set smartquote(enabled: true)
  set list(marker: text(fill: green, sym.bullet), indent: 0pt, body-indent: 0.55em,
    spacing: 0.7em)
  set enum(indent: 0pt, body-indent: 0.5em, spacing: 0.8em,
    numbering: n => text(weight: 700, str(n) + "."))
  set table(stroke: none)
  show strong: set text(weight: 700)
  show emph: set text(style: "oblique")
  show raw: set text(font: f-code, size: 0.94em)
  show figure: set block(breakable: false)
  set place(clearance: 1.1em)
  show heading: set text(font: f-head)
  body
}

// ---------- index -------------------------------------------
#let ix(term, sub: none) = [#metadata((term: term, sub: sub))<chf-ix>]

// ---------- heads -------------------------------------------
// The booklet's head: green Kabel Medium, set tight, over the first column(s).
#let head-text(title, size: 21pt, fill: green) = text(font: f-head, weight: 500, size: size, fill: fill,
  tracking: -0.035em, hyphenate: false,
  par(leading: 0.28em, justify: false, title))

// A chapter: a new page in `cols` columns, the head spanning `span` of them.
// head: false when the body sets the head itself, where a page's layout wants it elsewhere.
// On a green page (page-fill: green) the heads, the bullets and the rule go cream, as on the
// booklet's own green pages.
#let on-green = state("chf-on-green", false)
#let chapter(title, cols: 4, span: 2, toc: true, label: none, num: none, page-fill: none,
             head: true, body) = {
  let fill = if page-fill == none { paper } else { page-fill }
  let green-page = page-fill == green
  page(columns: cols, fill: fill, {
    on-green.update(green-page)
    ch-mark(title, toc: toc, label: label, num: num)
    if head {
      place(top + left, scope: "parent", float: true, clearance: 14pt,
        block(width: span / cols * 100% - gutter * (cols - span) / cols,
          head-text(title, fill: if green-page { paper } else { green })))
    }
    set list(marker: text(fill: if green-page { paper } else { green }, sym.bullet))
    body
    on-green.update(false)
  })
}
// A second head on a page already begun, at the top of the next column: "FCC Cautions"
// and "Tuning-In for Game Play" share a page this way.
#let colhead(title, toc: true, label: none, num: none) = {
  ch-mark(title, toc: toc, label: label, num: num)
  block(above: 1.8em, below: 12pt, sticky: true,
    context head-text(title, fill: if on-green.get() { paper } else { green }))
}
// The booklet's run-in heads: Helvetica Bold, kept with what follows.
#let sect(title) = block(above: 1.3em, below: 0.55em, sticky: true,
  text(weight: 700, size: 9.6pt, hyphenate: false, title))
#let subsect(title) = block(above: 1.1em, below: 0.45em, sticky: true,
  text(weight: 700, size: 9pt, hyphenate: false, title))
// A bold lead-in run into the paragraph: "First, disconnect the antenna..."
#let lead(s) = text(weight: 700, s)
// What a screen or a menu says, as the booklet sets the console's own words ("a G? will
// appear"): bold.
#let say(s) = text(weight: 700, s)

// ---------- notes -------------------------------------------
// "Note: The Adaptor Box enclosed..." -- the booklet sets its notes in italic.
#let note(body) = block(above: 1em, below: 1em,
  text(style: "oblique", [#text(weight: 700, style: "oblique", "Note:") #body]))
#let caution(body) = block(above: 1em, below: 1em, breakable: false,
  stroke: (left: 2pt + green), inset: (left: 7pt, y: 2pt),
  [#text(weight: 700, "Caution:") #body])
// What the books say of a cart nobody has built yet.
#let prelim(body) = block(above: 1.1em, below: 1.1em, width: 100%, breakable: false,
  stroke: 1pt + green, inset: 7pt, radius: 2pt,
  [#text(font: f-head, weight: 600, fill: green, size: 10pt, "Preliminary")#v(-0.3em)
   #set text(size: 8.4pt); #body])
#let maychange(body) = block(above: 1em, below: 1em, breakable: false,
  stroke: (left: 2pt + green), inset: (left: 7pt, y: 2pt),
  text(size: 8.6pt, [#text(weight: 700, "May change.") #body]))

// ---------- the console's panel -----------------------------
// One button as the booklet draws it: the panel's label over the button in a black bar,
// the numbered button in its frame, and under it what the button does here.
//   btn(1, "TIME", sub: "2 MIN", under: "PAGE UP");  btn("RESET")
#let btn(n, top: none, sub: none, under: none, w: 0.46in) = {
  let reset = type(n) == str
  let label = if reset { n } else { top }
  box(width: w, {
    set align(center)
    set par(leading: 0.15em, spacing: 0pt)
    block(width: 100%, fill: ink, inset: (x: 1pt, top: 2.6pt, bottom: 2.2pt), below: 0pt, {
      text(font: f-panel, size: 5.6pt, fill: paper, tracking: 0.02em, label)
      if sub != none { linebreak(); text(font: f-panel, size: 3.8pt, fill: paper, sub) }
    })
    block(width: 100%, height: w * 0.98, fill: ink, inset: (x: w * 0.12, y: w * 0.1),
      above: 0pt, below: 0pt,
      block(width: 100%, height: 100%, fill: paper, stroke: 0.6pt + ink, inset: w * 0.07,
        block(width: 100%, height: 100%, stroke: 0.9pt + ink,
          fill: if reset { tiling(size: (2pt, 2pt), place(dx: 0.5pt, dy: 0.5pt,
            circle(radius: 0.32pt, fill: ink))) } else { paper },
          align(center + horizon, if not reset { text(font: f-panel, size: 9pt,
            fill: ink, str(n)) })))
    )
    if under != none {
      block(width: 100%, fill: ink, inset: (x: 1pt, y: 2.4pt), above: 0pt,
        text(font: f-panel, size: 4.2pt, fill: paper, under))
    }
  })
}

// The whole panel, as the booklet's strip: RESET and the four buttons with their labels.
// legend: what each of buttons 1-4 does here (an array of four strings, or none).
#let panel(legend: none, width: 100%) = block(width: width, fill: ink, inset: (x: 8pt, y: 6pt),
  radius: 1pt, breakable: false, {
    set text(font: f-panel, fill: paper)
    set par(leading: 0.2em, spacing: 0pt)
    grid(columns: (1.25fr, 1fr, 1fr, 1fr, 1fr), column-gutter: 4pt, row-gutter: 4pt,
      align: center + horizon,
      [], ..("TIME", "MODE", "HOLD", "START").map(s => text(size: 8.4pt, s)),
      text(size: 8.4pt, "RESET"), ..("2 MIN", "5 MIN", "10 MIN", "20 MIN").map(s =>
        text(size: 5.4pt, s)),
      ..range(5).map(i => block(width: 82%, height: 0.42in, fill: paper,
        stroke: 0.8pt + paper, inset: 3pt,
        block(width: 100%, height: 100%, stroke: 1pt + ink,
          fill: if i == 0 { tiling(size: (2.2pt, 2.2pt), place(dx: 0.6pt, dy: 0.6pt,
            circle(radius: 0.36pt, fill: ink))) } else { paper },
          align(center + horizon, if i > 0 { text(size: 12pt, fill: ink, str(i)) })))),
      ..if legend != none { ([], ..legend.map(s => text(size: 5.6pt, s))) } else { () },
    )
  })

// ---------- the TV ------------------------------------------
// The booklet's TV: a black rounded set with the picture inset, its corners rounded too.
// body: the picture (an image), shown at 4:3.
#let tv(body, width: 1.55in) = {
  let h = width * 0.80
  box(width: width, height: h, fill: ink, radius: width * 0.07, inset: (x: width * 0.07,
    top: width * 0.065, bottom: width * 0.09),
    box(width: 100%, height: 100%, radius: width * 0.06, clip: true, fill: tint, body))
}
// A screen by its .svg path, in a TV. The picture fills the inset at 4:3.
#let screen(path, width: 1.55in) = tv(image(path, width: 100%, height: 100%, fit: "stretch"),
  width: width)
// A screen as a numbered figure with a caption under it.
#let scrfig(path, caption, width: 2.0in, label: none) = {
  let f = figure(screen(path, width: width), caption: text(size: 8pt, caption), kind: image,
    supplement: [Figure], gap: 6pt)
  if label != none [#f#label] else { f }
}

// ---------- steps -------------------------------------------
// One numbered step as the booklet's "Playing Hockey": the bold instruction and its words,
// then the button it uses and the screen it brings up, side by side.
#let step(n, head, body, button: none, shot: none, tvw: 1.45in) = block(above: 0.9em,
  below: 0.9em, breakable: false, width: 100%,
  grid(columns: (1fr, if button != none { 0.5in } else { 0pt },
                 if shot != none { tvw } else { 0pt }),
    column-gutter: if button != none or shot != none { 7pt } else { 0pt },
    align: (left + top, center + top, left + top),
    {
      set par(hanging-indent: 1.05em)
      [#text(weight: 700, str(n) + ".")#h(0.4em)#text(weight: 700, head) #body]
    },
    if button != none { button },
    if shot != none { if type(shot) == str { screen(shot, width: tvw) } else { shot } },
  ))

// ---------- the hand controller ---------------------------------
// The Channel F's hand-controller, in silhouette as the booklet's photographs show it: a long
// ribbed grip, a short neck, and the wedge-shaped knob on top. action: none, "push", "pull",
// "twist-left", "twist-right", "up" (tilt away), "down" (tilt toward), "left", "right".
#let ctl(action: none, width: 0.55in) = {
  let w = width
  let gw = w * 0.56                 // the grip's width at the top
  let gx = (w * 1.5 - gw) / 2       // the grip's left edge
  let cx = gx + gw / 2              // the centre line
  let gtop = w * 0.78               // where the grip starts
  let gh = w * 1.95                 // the grip's length
  let arrow-head(x, y, ang) = place(top + left, dx: x, dy: y, rotate(ang, origin: top + left,
    polygon(fill: green, (0pt, 0pt), (-4.2pt, -2.7pt), (-4.2pt, 2.7pt))))
  let arrow(a, b) = {
    place(top + left, line(start: a, end: b, stroke: 1.3pt + green))
    let ang = calc.atan2((b.at(0) - a.at(0)) / 1pt, (b.at(1) - a.at(1)) / 1pt)
    arrow-head(b.at(0), b.at(1), ang)
  }
  // the knob and its neck, tilted by `rot` about the neck's foot, lifted by `lift`
  let knob(rot: 0deg, lift: 0pt) = place(top + left, dx: cx - w * 0.36, dy: w * 0.05 - lift,
    rotate(rot, origin: bottom + center, box(width: w * 0.72, height: gtop - w * 0.05, {
      place(top + left, polygon(fill: ink,
        (w * 0.36, 0pt), (w * 0.72, w * 0.46), (w * 0.62, w * 0.53), (w * 0.1, w * 0.53),
        (0pt, w * 0.46)))
      place(top + left, dx: w * 0.36 - w * 0.08, dy: w * 0.5,
        rect(width: w * 0.16, height: gtop - w * 0.55, fill: ink))
    })))
  box(width: w * 1.5, height: gtop + gh + w * 0.1, {
    // the grip: a long rounded body, a little narrower at the foot, with its ribs
    place(top + left, dx: gx, dy: gtop, rect(width: gw, height: gh, fill: ink,
      radius: (top-left: w * 0.08, top-right: w * 0.08, bottom-left: w * 0.24,
               bottom-right: w * 0.24)))
    for i in range(7) {
      place(top + left, dx: gx + gw * 0.18, dy: gtop + w * (0.3 + i * 0.2),
        line(length: gw * 0.64, stroke: 0.45pt + paper.darken(45%)))
    }
    if action == "push" {
      knob(lift: -w * 0.08)
      arrow((cx, -w * 0.32), (cx, w * 0.02))
    } else if action == "pull" {
      knob(lift: w * 0.1)
      arrow((cx, w * 0.02), (cx, -w * 0.34))
    } else if action in ("left", "right", "up", "down") {
      let sgn = if action in ("left", "down") { -1 } else { 1 }
      knob(rot: sgn * 20deg)
      let y = w * 0.12
      arrow((cx + sgn * w * 0.28, y), (cx + sgn * w * 0.66, y))
      if action in ("up", "down") {
        place(top + left, dx: cx + sgn * w * 0.38 - (if sgn < 0 { w * 0.45 } else { 0pt }),
          dy: y + w * 0.12, text(size: 5.2pt, weight: 700, fill: green,
            if action == "up" { "AWAY" } else { "TOWARD" }))
      }
    } else if action == "twist-left" or action == "twist-right" {
      knob()
      let y = w * 0.62
      let (x0, x1) = if action == "twist-left" { (cx + w * 0.46, cx - w * 0.46) } else {
        (cx - w * 0.46, cx + w * 0.46) }
      place(top + left, curve(stroke: 1.3pt + green,
        curve.move((x0, y)), curve.cubic((x0, y + w * 0.32), (x1, y + w * 0.32), (x1, y))))
      arrow-head(x1, y, -90deg)
    } else {
      knob()
    }
  })
}

// ---------- listings ----------------------------------------
// F8 assembly in Letter Gothic, tabs at every 8th column as AS reads them. A listing
// is the file the rig assembled and ran: never retyped.
#let expand-tabs(s) = {
  let out = ""
  for c in s.clusters() {
    if c == "\t" { out += " " * (8 - calc.rem(out.len(), 8)) } else { out += c }
  }
  out
}
#let code(lines, size: 7.6pt, breakable: true, title: none) = block(above: 0.9em,
  below: 0.9em, width: 100%, breakable: breakable,
  stroke: (left: 1.4pt + green), inset: (left: 6pt, y: 1pt), {
    if title != none {
      block(below: 0.45em, sticky: true, text(weight: 700, size: 7.8pt, fill: green, title))
    }
    set text(font: f-code, size: size, fill: ink, hyphenate: false)
    set par(justify: false, leading: 0.5em, spacing: 0.5em, first-line-indent: 0pt)
    lines.map(l => if l.trim() == "" { h(0pt) } else { expand-tabs(l) }).join(parbreak())
  })
// A file, whole or the part from the line starting `from` to the line starting `to`
// (that line included), or to the line before the one starting `before`.
#let codefile(path, from: none, to: none, before: none, ..args) = {
  let lines = read(path).split("\n")
  if from != none {
    let first = lines.position(l => l.starts-with(from))
    assert(first != none, message: "codefile: no line starts with " + from + " in " + path)
    lines = lines.slice(first)
    if to != none {
      let last = lines.slice(1).position(l => l.starts-with(to))
      assert(last != none, message: "codefile: no line starts with " + to + " in " + path)
      lines = lines.slice(0, last + 2)
    } else if before != none {
      let last = lines.slice(1).position(l => l.starts-with(before))
      assert(last != none, message: "codefile: no line starts with " + before + " in " + path)
      lines = lines.slice(0, last + 1)
    }
  }
  while lines.len() > 0 and lines.last().trim() == "" { lines = lines.slice(0, -1) }
  code(lines, ..args)
}

// ---------- tables ------------------------------------------
// A table: heads in bold on the pale tint, a green rule under them, hairlines between rows.
#let ftable(columns: (), breakable: true, size: 8.4pt, align: left + top, ..cells) = block(
  breakable: breakable, above: 0.9em, below: 0.9em, width: 100%, {
    set par(justify: false, leading: 0.42em, spacing: 0.42em)
    set text(size: size)
    let all = cells.pos()
    let n = columns.len()
    table(columns: columns, inset: (x: 3.5pt, y: 3pt), align: align,
      fill: (x, y) => if y == 0 { pale },
      stroke: (x, y) => if y == 0 { (bottom: 0.9pt + green) } else { (bottom: 0.3pt + ink) },
      table.header(..all.slice(0, n).map(c => text(weight: 700, c))),
      ..all.slice(n))
  })
// A Symptom / Check table as the booklet's troubleshooting page.
#let trouble(..rows) = ftable(columns: (32%, 1fr), [If], [Check], ..rows)

// ---------- call-outs -----------------------------------------
// A drawing with its parts called out, as "Getting Acquainted with the Components" does:
// a fine line from each part to its name. marks: a dictionary of name: (x, y), fractions of
// the picture (tools/stl2png.py --mark writes them); items: (mark, label, lx, ly), where the
// label sits, also as fractions (outside 0..1 is beside the picture).
#let callouts(path, marks, items, width: 5in, label-w: 1.15in, size: 7.6pt) = context {
  let im = image(path, width: width)
  let sz = measure(im)
  box(width: width, height: sz.height, {
    place(top + left, im)
    for (key, body, lx, ly) in items {
      let (mx, my) = marks.at(key)
      let p = (mx * sz.width, my * sz.height)
      let q = (lx * sz.width, ly * sz.height)
      place(top + left, line(start: p, end: q, stroke: 0.55pt + ink))
      place(top + left, dx: p.at(0) - 1.6pt, dy: p.at(1) - 1.6pt, circle(radius: 1.6pt, fill: ink))
      let left-side = lx < mx
      let lbl = box(width: label-w, align(if left-side { right } else { left },
        text(size: size, weight: 400, par(leading: 0.35em, body))))
      let lh = measure(lbl).height
      place(top + left, dx: if left-side { q.at(0) - label-w - 3pt } else { q.at(0) + 3pt },
        dy: q.at(1) - lh / 2, lbl)
    }
  })
}

// ---------- figures and references --------------------------
#let fig(path, caption, width: 100%, label: none) = {
  let f = figure(image(path, width: width), caption: text(size: 8pt, caption), kind: image,
    supplement: [Figure], gap: 6pt)
  if label != none [#f#label] else { f }
}
#let figref(lbl) = context {
  let f = query(lbl).first()
  let n = counter(figure.where(kind: image)).at(f.location()).first()
  [Figure #n]
}
#let pageref(lbl) = context str(counter(page).at(query(lbl).first().location()).first())
// "Hosts and Files, page 14": a chapter's title and page, by its label.
// A label not yet in the book prints ??, which make check refuses.
#let chref(lbl) = context {
  let found = query(lbl)
  if found.len() == 0 { return [??] }
  let at = found.first().location()
  let m = query(selector(<chf-ch>).before(at)).last()
  [_#m.value.title;_, page #counter(page).at(m.location()).first()]
}

// ---------- the contents ------------------------------------
// The booklet's contents: a green page, "Contents" in Kabel, the page number then the
// chapters on it, in light type; a photograph in the corner.
#let contents-page(photo: none, extra: none) = page(fill: green, columns: 1, {
  quiet()
  set text(fill: paper)
  grid(columns: (46%, 1fr), column-gutter: 0.3in, {
    v(0.1in)
    text(font: f-head, weight: 500, size: 21pt, tracking: -0.035em, "Contents")
    v(0.18in)
    context {
      let marks = query(<chf-ch>).filter(m => m.value.toc)
      // one line per page: the page number, then every chapter starting on it
      let pages = ()
      for m in marks {
        let p = counter(page).at(m.location()).first()
        if pages.len() > 0 and pages.last().at(0) == p {
          pages.last().at(1).push(m.value.title)
        } else { pages.push((p, (m.value.title,))) }
      }
      set par(leading: 0.42em, spacing: 0.42em)
      let size = if pages.len() > 24 { 7.6pt } else { 9.4pt }
      set text(size: size)
      grid(columns: (0.3in, 1fr), column-gutter: 0.14in,
        row-gutter: if pages.len() > 24 { 0.32em } else { 0.55em },
        ..pages.map(((p, ts)) => (align(right, str(p)), ts.join(linebreak()))).flatten())
    }
    if extra != none { v(0.15in); extra }
  }, [])
  if photo != none { place(bottom + right, dx: mar-x, dy: mar-bot, photo) }
})

// ---------- the index ---------------------------------------
#let index-page() = context {
  let marks = query(<chf-ix>)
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
  let keys = terms.keys().sorted(key: k => lower(k.trim("$").trim("%")))
  set text(size: 7.8pt)
  set par(leading: 0.34em, spacing: 0.34em, hanging-indent: 1em)
  let letter = ""
  for k in keys {
    let first = upper(k.trim("$").trim("%").first())
    let alpha = first >= "A" and first <= "Z"
    let group = if alpha { first } else { "#" }
    if group != letter {
      letter = group
      block(above: 0.9em, below: 0.35em, sticky: true, text(font: f-head, weight: 600,
        size: 10pt, fill: green, if alpha { first } else { "Numbers and symbols" }))
    }
    let entry = terms.at(k)
    let main = entry.at("", default: ())
    par[#k#if main.len() > 0 [ #h(0.3em)#main.join(", ")]]
    for s in entry.keys().filter(x => x != "").sorted() {
      par[#h(0.8em)#s #h(0.3em)#entry.at(s).join(", ")]
    }
  }
}

// ---------- the even page count -----------------------------
#let notes-page() = page(columns: 1, {
  head-text("Notes")
  v(0.2in)
  stack(spacing: 0.3in, ..range(16).map(_ => line(length: 100%, stroke: 0.4pt + green)))
})
// A Notes page if needed, so the back cover lands on an even page. end-mark() goes at the
// very end of the last chapter, inside its page, so the page is read at a fixed mark and the
// answer can't move the mark; pad-even() follows the chapter.
#let end-mark() = [#metadata("chf-end")<chf-end>]
#let pad-even() = {
  context {
    let at = query(<chf-end>).first().location()
    if calc.even(counter(page).at(at).first()) { notes-page() }
  }
}

// ---------- the covers --------------------------------------
// The booklet's front: black stock, the title in big green Kabel, centred, tight; the
// maker's barred box below it -- here holding the FujiNet logo, never Fairchild's.
#let barred-logo(width: 1.9in) = box(width: width, {
  set align(center)
  stack(spacing: 0pt,
    rect(width: 100%, height: 3.4pt, fill: tint),
    v(2.6pt),
    rect(width: 100%, height: width * 0.36, fill: tint, inset: (x: 8pt, y: 5pt),
      image("/images/fujinet-logo-trans.png", width: 100%)),
    v(2.6pt),
    rect(width: 100%, height: 3.4pt, fill: tint))
})
#let cover(title, sub: none, stamp: "Preliminary") = page(fill: ink, columns: 1,
  margin: (x: 0.6in, y: 0.45in), background: none, footer: none, {
  quiet()
  set align(center)
  v(1fr)
  text(font: f-head, weight: 700, size: 52pt, fill: green, tracking: -0.045em,
    par(leading: 0.13em, title))
  if sub != none {
    v(0.38in)
    text(font: f-head, weight: 700, size: 52pt, fill: green, tracking: -0.045em,
      par(leading: 0.13em, sub))
  }
  v(0.42in)
  barred-logo()
  v(1fr)
  if stamp != none {
    place(top + right, dx: 0.2in, dy: -0.1in, rotate(6deg, box(stroke: 1.6pt + green,
      inset: (x: 9pt, y: 5pt), radius: 2pt, text(font: f-head, weight: 600, size: 13pt,
      fill: green, tracking: 0.06em, upper(stamp)))))
  }
})
// The back: black, the barred box, and where to find FujiNet.
#let back-cover(body) = page(fill: ink, columns: 1, background: none, footer: none,
  margin: (x: 0.6in, y: 0.6in), {
  quiet()
  place(bottom + center, dy: -0.2in, align(center, {
    barred-logo(width: 1.6in)
    v(0.18in)
    set text(fill: paper, size: 8.4pt)
    set par(leading: 0.45em)
    body
  }))
})
