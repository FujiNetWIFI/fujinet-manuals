// lib.typ -- the User's Manual's own helpers: screens by name, the card's labelled views,
// the drawing of how it all plugs together. Every chapter file imports this.
#import "/common/sinclair.typ": *

#let S(name) = "/users-manual/screens/" + name + ".svg"
#let scr(name, caption, ..args) = zxscreen(S(name), caption, ..args)
#let IMG(name) = "/images/" + name + ".png"
#let anchors = json("/images/anchors.json")
#let plan-box = json("/images/plan-box.json").box   // x0, x1, y0, y1, z0, z1 (mm)

// A numbered marker, as the books' figures were labelled.
#let marker(n, size: 9pt) = box(width: size, height: size, circle(radius: size / 2,
  fill: paper, stroke: 0.7pt + ink, align(center + horizon,
    text(size: size * 0.62, weight: 700, str(n)))))

// The card from above, the Spectrum to the south, with numbered markers at the shell's
// anchors (images/anchors.json, from the hardware's case/board-anchors.scad).
// marks: ((name or (x, y)), n, dx, dy) with the offset in mm.
#let plan-view(img, width, marks) = {
  let (x0, x1, y0, y1) = (plan-box.at(0), plan-box.at(1), plan-box.at(2), plan-box.at(3))
  let height = width * (y1 - y0) / (x1 - x0)
  box(width: width, height: height, {
    place(top + left, image(img, width: width))
    for (at, n, dx, dy) in marks {
      let (x, y) = if type(at) == str { anchors.at(at) } else { at }
      let fx = (x + dx - x0) / (x1 - x0)
      let fy = (y1 - (y + dy)) / (y1 - y0)
      place(top + left, dx: width * fx - 4.5pt, dy: height * fy - 4.5pt, marker(n))
    }
  })
}

// The card's west wall: the joystick plug, the EAR socket and USB-C. In the drawing the
// north edge (the through-port) is at the left and the Spectrum's edge at the right, the
// image spanning the tab's end (Y 108) to J1's sawn front (Y -10.6).
#let west-view(width, marks) = {
  let img = image(IMG("card-west"), width: width)
  let ratio = 474 / 2052
  let height = width * ratio
  box(width: width, height: height, {
    place(top + left, img)
    for (y, n, fz) in marks {
      let fx = (108 - y) / 118.6
      place(top + left, dx: width * fx - 4.5pt, dy: height * fz - 4.5pt, marker(n))
    }
  })
}

// A key list for the markers: two columns of "n  what it is".
#let marker-key(..items, cols: 2) = block(above: 0.9em, below: 1em, {
  set par(justify: false, first-line-indent: 0pt, leading: 0.4em)
  set text(size: 8.2pt)
  grid(columns: (1fr,) * cols, column-gutter: 4mm, row-gutter: 0.55em,
    ..items.pos().map(((n, what)) => grid(columns: (11pt, 1fr), column-gutter: 3pt,
      marker(n, size: 8.5pt), what)))
})

// ---------- how it all plugs together ------------------------
// A plan of a 48K Spectrum with the card on its edge and every lead, in the manner of the
// Introduction's Figure 1. Millimetres from J1's centre, north up; s points to the mm.
#let setup-drawing(s: 0.92pt) = {
  let X(x) = (x + 175) * s
  let Y(y) = (128 - y) * s
  let w = 315 * s
  let h = 300 * s
  let line-w = 0.8pt + ink
  let lead = 1.5pt + ink
  // a label whose top-left (or top-centre) is at (x, y) mm
  let lbl(x, y, body, wd: 30mm, al: left) = place(top + left,
    dx: if al == center { X(x) - wd / 2 } else if al == right { X(x) - wd } else { X(x) },
    dy: Y(y), box(width: wd, align(al, text(size: 7.4pt, par(justify: false, leading: 0.3em,
      first-line-indent: 0pt, body)))))
  box(width: w, height: h, {
    // the Spectrum: 233 x 144 mm, its edge connector's slot behind J1
    place(top + left, dx: X(-123), dy: Y(0), rect(width: 233 * s, height: 144 * s,
      radius: 3 * s, stroke: line-w, fill: paper))
    // its keys: four rows of ten, the rubber keys of a 48K
    for row in range(4) {
      for col in range(10) {
        let kx = -112 + col * 20.5 + row * 4.5
        let ky = -30 - row * 19.5
        place(top + left, dx: X(kx), dy: Y(ky), rect(width: 15.5 * s, height: 12.5 * s,
          radius: 2 * s, stroke: 0.6pt + ink))
      }
    }
    place(top + left, dx: X(-112), dy: Y(-112), rect(width: 192 * s, height: 0.6pt,
      fill: ink))
    lbl(-6, -122, [ZX Spectrum], al: center)
    // the rear sockets: TV, EAR, MIC, 9V DC
    for (x, name) in ((-110, "TV"), (-92, "EAR"), (-77.5, "MIC"), (55.2, "9V DC")) {
      place(top + left, dx: X(x) - 2.6 * s, dy: Y(0) - 1.5pt, rect(width: 5.2 * s,
        height: 4 * s, fill: ink))
      lbl(x, -4, text(size: 6.4pt, name), wd: 14mm, al: center)
    }
    // the card behind it, J1's sawn front in the Spectrum's opening
    place(top + left, dx: X(-68.5), dy: Y(100.5), rect(width: 115 * s, height: 101 * s,
      radius: 2 * s, stroke: line-w, fill: paper))
    place(top + left, dx: X(-36.5), dy: Y(108), rect(width: 73 * s, height: 7.5 * s,
      stroke: 0.6pt + ink))
    lbl(-11, 56, [FujiNet card], al: center)
    lbl(-11, 118, text(size: 6.4pt, [through-port]), al: center)
    // the leads
    // USB-C: west, to a 5 V supply
    place(top + left, curve(stroke: lead,
      curve.move((X(-68.5), Y(44))),
      curve.cubic((X(-95), Y(44)), (X(-108), Y(70)), (X(-118), Y(78)))))
    lbl(-175, 84, [USB-C power,\ 5 volts], wd: 17mm)
    // EAR: from the card's EAR socket round to the Spectrum's EAR
    place(top + left, curve(stroke: lead,
      curve.move((X(-68.5), Y(56.5))),
      curve.cubic((X(-112), Y(62)), (X(-104), Y(22)), (X(-92), Y(2)))))
    lbl(-175, 52, [EAR lead], wd: 17mm)
    // the joystick, west
    place(top + left, curve(stroke: lead,
      curve.move((X(-68.5), Y(79.5))),
      curve.cubic((X(-95), Y(82)), (X(-108), Y(104)), (X(-118), Y(112)))))
    lbl(-175, 118, [Kempston\ joystick], wd: 17mm)
    // the TV lead
    place(top + left, curve(stroke: lead,
      curve.move((X(-110), Y(0))),
      curve.cubic((X(-114), Y(10)), (X(-118), Y(14)), (X(-124), Y(18)))))
    lbl(-175, 20, [to the TV], wd: 17mm)
    // 9 V DC from the Spectrum's own supply
    place(top + left, curve(stroke: lead,
      curve.move((X(55.2), Y(0))),
      curve.cubic((X(60), Y(14)), (X(85), Y(16)), (X(108), Y(8)))))
    lbl(88, 30, [Spectrum's own\ 9 V supply], wd: 28mm)
  })
}

// ---------- the joystick plug ---------------------------------
// The DE9 plug's face as you look at the card's west wall, pins numbered.
#let de9-face(width: 46mm) = {
  let s = width / 46
  box(width: width, height: 22 * s, {
    place(top + left, dx: 4 * s, dy: 2 * s, curve(stroke: 0.9pt + ink, fill: paper,
      curve.move((0pt, 0pt)), curve.line((38 * s, 0pt)), curve.line((34 * s, 16 * s)),
      curve.line((4 * s, 16 * s)), curve.close()))
    for (i, n) in (1, 2, 3, 4, 5).enumerate() {
      let x = 7.5 * s + i * 6.25 * s
      place(top + left, dx: x, dy: 5 * s, circle(radius: 1.3 * s, fill: ink))
      place(top + left, dx: x - 1 * s, dy: -0.8 * s, text(size: 6pt, str(n)))
    }
    for (i, n) in (6, 7, 8, 9).enumerate() {
      let x = 10.6 * s + i * 6.25 * s
      place(top + left, dx: x, dy: 11.5 * s, circle(radius: 1.3 * s, fill: ink))
      place(top + left, dx: x - 1 * s, dy: 17.6 * s, text(size: 6pt, str(n)))
    }
  })
}
