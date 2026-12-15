// lib.typ -- the Users Manual's own helpers: screens by name, the drawn figures.
// Every section file imports this.
#import "/common/osi.typ": *

#let S(name) = "/users-manual/screens/" + name + ".bin"
#let scr(name, caption, ..args) = osiscreen(S(name), caption, ..args)
#let IMG(name) = "/images/" + name + ".png"

// ---------- the C1P's keyboard -------------------------------
// The 53 keys and the space bar as on a Challenger 1P (from a photo of a real one),
// in key units from ESC's left edge. A key in `dark` is drawn black, the rest open.
#let kb-rows = (
  (0.88, (("!", "1"), ("\"", "2"), ("#", "3"), ("$", "4"), ("%", "5"), ("&", "6"),
          ("'", "7"), ("(", "8"), (")", "9"), ("", "0"), ("*", ":"), ("=", "-"),
          ("RUB", "OUT"))),
  (0.0, (("", "ESC"), ("", "Q"), ("", "W"), ("", "E"), ("", "R"), ("", "T"), ("", "Y"),
         ("", "U"), ("", "I"), ("", "O"), ("", "P"), ("LINE", "FEED"), ("", "RETURN", 1.4))),
  (-0.05, (("", "CTRL"), ("", "A"), ("", "S"), ("", "D"), ("", "F"), ("", "G"), ("", "H"),
           ("", "J"), ("", "K"), ("", "L"), ("+", ";"), ("SHIFT", "LOCK"), ("", "REPEAT"),
           ("", "BREAK"))),
  (-0.4, (("", "SHIFT", 1.6), ("", "Z"), ("", "X"), ("", "C"), ("", "V"), ("", "B"),
          ("", "N"), ("", "M"), ("<", ","), (">", "."), ("?", "/"), ("", "SHIFT", 1.6))),
)
#let keyboard(dark: (), unit: 0.37in, numbers: (:)) = {
  let u = unit
  let gap = 0.08 * u
  let x0 = 0.45 * u
  box(width: 14.5 * u, height: 5.2 * u, {
    for (r, row) in kb-rows.enumerate() {
      let (off, keys) = row
      let x = off
      for k in keys {
        let (ktop, kbot) = (k.at(0), k.at(1))
        let w = if k.len() > 2 { k.at(2) } else { 1.0 }
        let name = if ktop != "" and kbot.len() > 1 { ktop + " " + kbot } else { kbot }
        let is-dark = name in dark or kbot in dark
        let fg = if is-dark { paper } else { ink }
        place(top + left, dx: x0 + x * u + gap / 2, dy: r * u + gap / 2,
          rect(width: w * u - gap, height: u - gap, radius: 0.12 * u,
            fill: if is-dark { ink } else { paper }, stroke: 0.7pt + ink,
            inset: 0pt, align(center + horizon, {
              set text(font: f-cover, weight: 700, fill: fg)
              set par(leading: 0.15em)
              if ktop != "" and kbot.len() == 1 or ktop != "" and kbot in (",", ".", "/", ";", ":", "-") {
                stack(spacing: 0.06 * u, text(size: 0.27 * u, ktop), text(size: 0.27 * u, kbot))
              } else if ktop != "" {
                stack(spacing: 0.04 * u, text(size: 0.17 * u, ktop), text(size: 0.17 * u, kbot))
              } else if kbot.len() == 1 {
                text(size: 0.3 * u, kbot)
              } else {
                text(size: 0.17 * u, kbot)
              }
            })))
        x += w
      }
    }
    // numbered call-outs, as the 1978 Figure 3 had: a badge on each key's corner, drawn
    // after every key so none hides under the next row
    for (r, row) in kb-rows.enumerate() {
      let (off, keys) = row
      let x = off
      for k in keys {
        let (ktop, kbot) = (k.at(0), k.at(1))
        let w = if k.len() > 2 { k.at(2) } else { 1.0 }
        let name = if ktop != "" and kbot.len() > 1 { ktop + " " + kbot } else { kbot }
        if name in numbers or kbot in numbers {
          let n = numbers.at(name, default: numbers.at(kbot, default: none))
          place(top + left, dx: x0 + (x + w) * u - 0.24 * u, dy: r * u - 0.14 * u,
            circle(radius: 0.16 * u, fill: paper, stroke: 0.7pt + ink,
              align(center + horizon, text(font: f-type, weight: 700, size: 0.24 * u, str(n)))))
        }
        x += w
      }
    }
    // the space bar
    place(top + left, dx: x0 + 2.0 * u + gap / 2, dy: 4 * u + gap / 2,
      rect(width: 9.2 * u - gap, height: u - gap, radius: 0.12 * u, stroke: 0.7pt + ink,
        fill: paper, align(center + horizon, text(font: f-cover, weight: 700,
          size: 0.17 * u, tracking: 2pt, "SPACE"))))
  })
}

// ---------- J1 and the ribbon ---------------------------------
// One DIP-40 socket seen from above, notch up: pin 1 at the top of the left row.
#let dip40(label, w: 0.55in, h: 2.1in, pin1-note: true) = box(width: w + 1.6in, height: h + 0.6in, {
  let x = 0.8in
  place(top + left, dx: x, dy: 0.3in, rect(width: w, height: h, stroke: 1.1pt + ink,
    fill: paper))
  // the notch
  place(top + left, dx: x + w / 2 - 0.09in, dy: 0.3in - 0.001in,
    box(width: 0.18in, height: 0.09in, clip: true,
      place(dy: -0.09in, circle(radius: 0.09in, stroke: 1.1pt + ink, fill: paper))))
  // pins: 20 a side
  for i in range(20) {
    let y = 0.3in + 0.07in + i * (h - 0.14in) / 19
    place(top + left, dx: x + 0.05in, dy: y - 0.02in, rect(width: 0.06in, height: 0.04in, fill: ink))
    place(top + left, dx: x + w - 0.11in, dy: y - 0.02in, rect(width: 0.06in, height: 0.04in, fill: ink))
  }
  place(top + left, dx: x - 0.38in, dy: 0.3in, text(size: 8.6pt, "1 ->"))
  place(top + left, dx: x - 0.43in, dy: 0.3in + h - 0.12in, text(size: 8.6pt, "20 ->"))
  place(top + left, dx: x + w + 0.06in, dy: 0.3in, text(size: 8.6pt, "<- 40"))
  place(top + left, dx: x + w + 0.06in, dy: 0.3in + h - 0.12in, text(size: 8.6pt, "<- 21"))
  place(top + left, dx: 0in, dy: h + 0.4in, box(width: w + 1.6in, align(center,
    text(size: 8.6pt, upper(label)))))
  place(top + left, dx: 0in, dy: 0.02in, box(width: w + 1.6in, align(center,
    text(size: 8.6pt, "NOTCH"))))
})

// ---------- call-outs on a drawing -----------------------------
// items: (label, tx, ty, lx, ly): the target point and the label's anchor, as
// fractions of the drawing's width and height (a label may sit outside 0..1).
#let callouts(path, items, width: 5.6in, aspect: 1.0, pad: 1.45in, label-w: 1.32in) = {
  let h = width / aspect
  let top-gap = 0.55in
  box(width: width + 2 * pad, height: h + top-gap + 0.75in, {
    place(top + left, dx: pad, dy: top-gap, image(path, width: width))
    for (label, tx, ty, lx, ly) in items {
      let tp = (pad + tx * width, top-gap + ty * h)
      let lp = (pad + lx * width, top-gap + ly * h)
      place(top + left, line(start: lp, end: tp, stroke: 0.7pt + ink))
      place(top + left, dx: tp.at(0) - 2pt, dy: tp.at(1) - 2pt, circle(radius: 2pt, fill: ink))
      let to-right = lx > tx
      place(top + left, dx: lp.at(0) + (if to-right { 4pt } else { -label-w - 4pt }),
        dy: lp.at(1) - 0.55em, box(width: label-w, align(if to-right { left } else { right },
          text(size: 8.6pt, par(leading: 0.4em, upper(label))))))
    }
  })
}

// Two screens side by side, each a numbered figure with its own caption.
#let scr2(a, cap-a, b, cap-b, width: 2.85in, la: none, lb: none) = block(breakable: false,
  above: 1.1em, below: 1.1em, grid(columns: (1fr, 1fr), column-gutter: 0.25in,
    scr(a, cap-a, width: width, label: la), scr(b, cap-b, width: width, label: lb)))
