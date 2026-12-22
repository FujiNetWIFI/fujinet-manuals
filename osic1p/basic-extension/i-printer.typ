// I. THE PRINTER: device 4
#import "lib.typ": *

#section("I", "The printer")

The FujiNet is a printer too. It keeps what it is sent, set out as the printer chosen on its
web page would set it out, and the page lets you look at it and save it.#ix("printer")#ix("device 4")

FujiNet BASIC makes it OS-65D's printer, device 4: the line printer Ohio Scientific sold for
the larger machines, which a C1P doesn't have. So OS-65D's own ways to print work as they
did:

#ttable(columns: (1.8in, 1fr),
  [Type], [To print],
  [PRINT \#4,...], [one line, from BASIC],
  [LIST \#4], [the program],
  [DISK!"IO ,08"], [everything, instead of the screen],
  [DISK!"IO ,0A"], [everything, on the screen as well],
  [DISK!"IO ,02"], [back to the screen alone])

#prog("report", "A report on the printer")

Run, then #tt("LIST #4"), then a line printed with #tt("IO ,0A"), make
#figref(<fig-printer>) on the screen and #figref(<fig-paper>) on the paper. With IO ,0A the
printer gets everything the screen does, Ok and the commands as typed included.

#scr("printer", "On the screen", label: <fig-printer>)

#figure(block(width: 4.6in, stroke: 0.6pt + ink, inset: (x: 0.3in, y: 0.25in),
  align(left, text(font: f-list, size: 9pt, par(leading: 0.5em,
    read("/basic-extension/screens/paper.txt").trim(at: end).split("\n")
      .map(l => if l == "" { h(0pt) } else { l }).join(linebreak()))))),
  caption: "On the paper", kind: image, supplement: none, gap: 8pt)<fig-paper>

#sub[How the paper works]

The printer gets a line at a time: a line goes when its line end comes, or when 64
characters have gathered. A #tt("PRINT #4") that ends in a semicolon waits for the next
one.#ix("printer lines")

#warning[A PRINTER TURNED OFF IN THE FUJINET'S SETTINGS NEVER ANSWERS. THE FIRST LINE
PRINTED WAITS ABOUT HALF A MINUTE, AND THEN DEVICE 4'S OUTPUT IS DROPPED UNTIL YOU BOOT
AGAIN. TURN THE PRINTER ON, OR LEAVE DEVICE 4 ALONE.]
