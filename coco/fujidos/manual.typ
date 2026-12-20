// ============================================================
// FUJINET COLOR COMPUTER — FUJIDOS OWNER'S MANUAL &
// PROGRAMMING GUIDE
//
// The third CoCo book, cut from the same cloth as the Getting
// Started manual and the Programmer's Handbook (see style.typ),
// and laid out after Radio Shack's 1981 "Color Computer Disk
// System Owner's Manual & Programming Guide" (26-3022): three
// sections — the disk, the disk program, the technical
// information — then appendices.
//
// Every fact in it was read out of the FujiDOS 1.3 source
// (github.com/RichStephens/fujidos-coco, tag 1.3), and every
// screen in it was captured from a Color Computer running the
// FujiDOS 1.3 release ROM against a FujiNet (rig/, tools/rig.py).
//
// Build: make  (typst compile --font-path fonts manual.typ)
// ============================================================

#import "style.typ": *

// ============================================================
// DOCUMENT SETUP
// ============================================================
#set document(title: "FujiDOS Owner's Manual & Programming Guide",
  author: "The FujiNet Community")
#set text(font: f-body, size: 9.3pt, fill: ink, hyphenate: true)
#set par(leading: 0.5em, spacing: 0.65em, justify: true, first-line-indent: 0pt)
#set strong(delta: 300)
#set page(width: 10in, height: 8in, fill: paper,
  margin: (x: 0.72in, top: 0.55in, bottom: 0.62in),
  footer: foot, footer-descent: 38%)
#set enum(numbering: "1.", indent: 0pt, body-indent: 7pt, spacing: 0.7em)
#set text(costs: (hyphenation: 220%, runt: 500%, widow: 900%, orphan: 900%))
#set smartquote(enabled: false)

// ============================================================
// FRONT COVER
// ============================================================
#page(margin: 0pt, footer: none)[
  #place(image("images/starfield.png", width: 100%, height: 100%))
  #place(top + left, dx: 0.32in, dy: 0.32in,
    rect(width: 10in - 0.64in, height: 8in - 0.64in,
      stroke: 2.6pt + cvr-blu))
  #place(top + left, dx: 0.38in, dy: 0.38in,
    rect(width: 10in - 0.76in, height: 8in - 0.76in,
      stroke: 0.8pt + cvr-blu))

  #place(top + right, dx: -0.62in, dy: 0.52in,
    text(font: f-sans, size: 9pt, fill: cvr-blu)[Catalog No. FN-COCO-DOS-13])

  #place(top + left, dx: 0.85in, dy: 0.9in, {
    set par(leading: 0.35em, spacing: 0.5em)
    text(font: f-cover, weight: 700, size: 38pt, fill: cvr-blu)[FUJINET#h(2pt)#text(size: 14pt, baseline: -14pt)[®]]
    v(0.22in)
    text(font: f-cover, weight: 700, size: 46pt, fill: cvr-mag)[COLOR]
    v(0.1in)
    text(font: f-cover, weight: 700, size: 46pt, fill: cvr-mag)[COMPUTER]
    v(0.24in)
    text(font: f-cover, weight: 700, size: 52pt, fill: cvr-blu)[FUJIDOS]
  })

  #place(top + left, dx: 0.9in, dy: 5.05in, {
    set par(leading: 0.5em)
    text(font: f-cover, weight: 700, size: 17pt, fill: cvr-blu)[OWNER'S MANUAL &]
    linebreak()
    text(font: f-cover, weight: 700, size: 17pt, fill: cvr-blu)[PROGRAMMING GUIDE]
    v(0.12in)
    text(font: f-sans, size: 9.5pt, fill: cvr-mag, tracking: 0.4pt)[FOR FUJIDOS 1.3]
  })

  #place(top + right, dx: -0.5in, dy: 2.3in,
    image("images/cocofuji-hero.png", width: 4.15in))

  #place(bottom + center, dy: -0.55in,
    text(font: f-sans, size: 8pt, fill: cvr-blu, tracking: 0.6pt)[
      CUSTOM CRAFTED BY THE FUJINET COMMUNITY
      #h(4pt)#box(image("images/fujinet-logo.png", height: 11pt), baseline: 2.5pt)#h(4pt)
      A WORLDWIDE FREE-SOFTWARE PROJECT])
]

// ============================================================
// TITLE PAGE
// ============================================================
#counter(page).update(1)
#page(footer: none)[
  #v(0.9in)
  #align(center, {
    set par(leading: 0.4em)
    text(font: f-cover, weight: 700, size: 30pt,
      fill: paper, stroke: 0.6pt + rgb("#8a8578"))[FUJINET#h(2pt)#text(size: 12pt, baseline: -10pt)[®]]
    v(0.28in)
    text(font: f-cover, weight: 700, size: 36pt,
      fill: rgb("#f3eecb"), stroke: 0.7pt + rgb("#8a8578"))[COLOR COMPUTER]
    v(0.28in)
    text(font: f-cover, weight: 700, size: 40pt,
      fill: paper, stroke: 0.7pt + rgb("#8a8578"))[FUJIDOS]
    v(0.28in)
    text(font: f-cover, weight: 700, size: 22pt,
      fill: paper, stroke: 0.5pt + rgb("#8a8578"))[OWNER'S MANUAL & PROGRAMMING GUIDE]
  })
  #v(1fr)
  #align(center, {
    image("images/fujinet-logo.png", width: 0.85in)
    v(4pt)
    text(font: f-sans, weight: 700, size: 8.5pt)[THE FUJINET COMMUNITY]
    linebreak()
    text(font: f-sans, size: 7.5pt)[A WORLDWIDE FREE-SOFTWARE PROJECT — FUJINET.ONLINE]
  })
  #v(0.4in)
]

// ============================================================
// WARNINGS + COPYRIGHT  (page 2)
// ============================================================
#counter(page).update(2)
#fst.update(true)

#v(0.35in)
#align(center, box(width: 5.4in,
  ybox(title: [WARNING])[Before inserting or removing the FujiNet — or any
  Program Pak#h(1pt)#super[TM] — be sure the Computer is OFF. Otherwise,
  the FujiNet or the Computer could be damaged.]))

#v(0.12in)
#align(center, box(width: 5.4in,
  ybox(title: [PRELIMINARY])[This edition describes FujiDOS 1.3, released
  December 16, 2026. FujiDOS is young and growing; a newer version may know
  more words than this book does. Every screen in this book was copied, byte
  for byte, from a Color Computer running the FujiDOS 1.3 ROM. When this book and your
  Computer disagree, believe the Computer — and tell us, so the next edition
  can catch up.]))

#v(0.18in)
#align(center, box(width: 7.4in, {
  set text(size: 8.4pt)
  set par(leading: 0.5em, justify: true)
  grid(columns: (1fr, 1fr), column-gutter: 0.4in,
    [
      #emph[FujiNet FujiDOS Owner's Manual & Programming Guide] for the
      TRS-80#h(1pt)#super[®] Color Computer. Preliminary edition. Copyright
      2026 the FujiNet contributors, released under the GNU General Public
      License v3 as part of the #text(font: f-sans, size: 7.6pt)[fujinet-manuals]
      repository. Copy it for a friend.

      This book is typeset in loving tribute to the Radio Shack #emph[Color
      Computer Disk System Owner's Manual & Programming Guide] (1981). TRS-80,
      Color Computer, Program Pak and Radio Shack are trademarks of Tandy
      Corporation; OS-9 is a trademark of Microware. FujiNet is a community
      project and is not affiliated with, endorsed by, or sponsored by either
      company or their successors.
    ],
    [
      #strong[FujiDOS] is by Rich Stephens, and it is almost entirely
      #strong[HDB-DOS]: Copyright 2004 Boisy G. Pitre, its source begun as a
      2002 disassembly of Roger Krupski's binary, with work by Robert Gault,
      David Ladd and Darren Atkinson, who also wrote the DriveWire read and
      write routines. #strong[Disk Extended Color BASIC] is Tandy's, under
      license from Microsoft and Microware. #strong[FlexiKey] is Copyright
      1984 Colin J. Stearman, from #emph[The Rainbow], October 1984.

      FujiDOS lives at github.com/RichStephens/fujidos-coco; HDB-DOS and its
      full history live in the NitrOS-9 project's ToolShed.

      #v(4pt)
      #text(font: f-mono, size: 7.6pt)[10 9 8 7 6 5 4 3 2 1]
    ])
}))

// ============================================================
// CONTENTS
// ============================================================
#pagebreak(weak: true)
#v(0.1in)
#align(center, text(font: f-head, weight: 700, size: 24pt)[CONTENTS])
#v(0.2in)

#let dots = box(width: 1fr, inset: (bottom: 1.5pt),
  align(bottom, repeat(text(size: 8pt)[.#h(2.6pt)])))

#context {
  let marks = query(metadata).filter(m =>
    type(m.value) == dictionary and
    m.value.at("kind", default: "") in ("chapter", "section"))
  let line(m) = {
    let p = counter(page).at(m.location()).first()
    if m.value.kind == "section" {
      block(above: 0.9em, below: 0.35em, sticky: true,
        text(font: f-head, weight: 700, size: 9.6pt, fill: grn-d,
          upper(m.value.title)))
    } else {
      block(above: 0.32em, below: 0.1em, {
        text(font: f-head, weight: 700, size: 9.4pt, m.value.title)
        dots
        text(font: f-head, weight: 700, size: 9.4pt, str(p))
      })
    }
  }
  columns(2, gutter: 0.5in, for m in marks { line(m) })
}

// ============================================================
// THE BOOK
// ============================================================
#include "ch/00-about.typ"

#section("I", "The Disk System")[
  FujiDOS is a disk operating system: it puts files on disks and takes
  them off again. The FujiNet supplies the disks — four drives of them,
  from the network or a microSD card, each holding as many as 256 disks.

  This section shows you how to start FujiDOS, how its drives are
  arranged, and every command for keeping programs on them. You don't
  need to know anything about programming to read it.
]
#include "ch/01-meet.typ"
#include "ch/02-install.typ"
#include "ch/03-slots.typ"
#include "ch/04-using.typ"
#include "ch/05-flexikey.typ"

#section("II", "The Disk Program")[
  A program can keep its own information on a disk — a mailing list, a
  high-score table, a diary — and with FujiDOS it can just as easily read
  a web page, ask the network for the time, or print a QR code.

  This section is for those of you who write programs in BASIC. Chapters
  6 and 7 are the disk files every Disk BASIC knows; Chapters 8 through 11
  are the words that only FujiDOS knows.
]
#include "ch/06-sequential.typ"
#include "ch/07-direct.typ"
#include "ch/08-words.typ"
#include "ch/09-network.typ"
#include "ch/10-parse.typ"
#include "ch/11-printer-qr.typ"
#include "ch/12-programs.typ"

#section("III", "Technical Information")[
  How FujiDOS is put together: where it lives in memory, how it talks to
  the FujiNet, and how a disk is laid out, sector by sector.

  This section is for machine-language programmers, and for the curious.
  You can use FujiDOS for years without reading a word of it.
]
#include "ch/13-inside.typ"
#include "ch/14-format.typ"

#include "ch/appendices.typ"

// ============================================================
// INDEX
// ============================================================
#chapter("Index", subs: (), toc: true)

#context {
  let marks = query(metadata).filter(m =>
    type(m.value) == dictionary and m.value.at("kind", default: "") == "ix")
  let entries = (:)
  for m in marks {
    let p = counter(page).at(m.location()).first()
    let t = m.value.term
    if t in entries {
      if p not in entries.at(t) { entries.at(t).push(p) }
    } else {
      entries.insert(t, (p,))
    }
  }
  let keys = entries.keys().sorted(key: k => lower(k))
  let lead = box(width: 1fr, inset: (bottom: 1.5pt),
    align(bottom, repeat(text(size: 7.5pt)[.#h(2.2pt)])))
  let entryline(k) = block(above: 0.2em, below: 0pt, breakable: false, {
    text(size: 8.4pt, k)
    lead
    text(size: 8.4pt, entries.at(k).map(str).join(", "))
  })
  columns(3, gutter: 0.35in, for k in keys { entryline(k) })
}

// ============================================================
// NOTES — it keeps the back cover on a left-hand page; if an edit
// changes that, make check says so (odd page count) and this goes
// ============================================================
#chapter("Notes", toc: false)
#for i in range(16) {
  v(0.19in)
  line(length: 100%, stroke: 0.4pt + rule-c)
}

// ============================================================
// BACK COVER
// ============================================================
#pagebreak(weak: true)
#fst.update(false)
#page(margin: 0pt, footer: none)[
  #place(image("images/starfield.png", width: 100%, height: 100%))
  #place(top + left, dx: 0.32in, dy: 0.32in,
    rect(width: 10in - 0.64in, height: 8in - 0.64in,
      stroke: 2.6pt + cvr-blu))

  #place(bottom + center, dy: -1.05in, {
    set align(center)
    set par(leading: 0.7em)
    text(font: f-sans, weight: 700, size: 9.5pt, fill: cvr-mag,
      tracking: 0.5pt)[FUJINET #h(4pt) A WORLDWIDE COMMUNITY PROJECT]
    v(2pt)
    line(length: 3.4in, stroke: 0.7pt + cvr-mag)
    v(4pt)
    text(font: f-sans, size: 8.5pt, fill: cvr-mag)[WEB: FUJINET.ONLINE]
    linebreak()
    text(font: f-sans, size: 8.5pt, fill: cvr-mag)[FUJIDOS: GITHUB.COM/RICHSTEPHENS/FUJIDOS-COCO]
    v(4pt)
    line(length: 3.4in, stroke: 0.7pt + cvr-mag)
    v(4pt)
    grid(columns: (1fr, 1fr, 1fr), column-gutter: 0.3in,
      align(center, text(font: f-sans, size: 7pt, fill: cvr-mag)[CHAT\ DISCORD — LINK AT\ FUJINET.ONLINE]),
      align(center, text(font: f-sans, size: 7pt, fill: cvr-mag)[SOURCE\ GITHUB.COM/\ FUJINETWIFI]),
      align(center, text(font: f-sans, size: 7pt, fill: cvr-mag)[LIBRARY\ TNFS.FUJINET.ONLINE\ /COCO]))
  })
]
