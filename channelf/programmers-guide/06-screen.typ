#import "lib.typ": *

#chapter("The Screen and Sound", cols: 2, span: 1, label: <screen>)[
#sect("The picture")
The Channel F's picture is 128 dots across and 64 down, two bits a dot, in memory of its own
that a program can write but never read back. A TV shows about 102 by 58 of them, from column
4 and row 4; the safe area on a real set is a little smaller, about 95 by 58. Everything goes
out through the CPU's I/O ports, one dot at a time:
#ix("screen")

#ftable(columns: (16%, 1fr),
  [Port], [Carries],
  [1], [bits 7-6: the dot's value, inverted],
  [4], [bits 6-0: the column, inverted],
  [5], [bits 5-0: the row, inverted; bits 7-6 are the sound, and must be kept],
  [0], [bit 5: the write strobe, \$60 then \$50, then a short wait],
)

The library's #hx("DPLOT") does exactly what the BIOS's own plotter does, step for step,
including the wait after the strobe. MAME tests only bit 5 of port 0, so a strobe that is
wrong on a real console would still work there: copy this one.
#ix("DPLOT")

#sect("Color is a value, not a color")
A dot's two bits are a value, 0 to 3, and what color a value shows is chosen row by row: the
values in columns 125 and 126 of each row (only bit 1 of each counts) pick the row's palette.
#ix("palettes")

#ftable(columns: (14%, 1fr, 1fr, 1fr, 1fr),
  [Palette], [Value 0], [1], [2], [3],
  [0], [black], [white], [white], [white],
  [1], [light blue], [blue], [red], [green],
  [2], [light gray], [blue], [red], [green],
  [3], [light green], [blue], [red], [green],
)

#hx("DPAL") sets one palette on every row; a program that wants bands of color writes columns
125 and 126 of each row itself. The BIOS's clear, at \$00D0, paints those columns too, so
#hx("DPAL") must come after it. The library's #hx("CLS") does both, and chooses palette 2,
CONFIG's light gray:

#codefile(L("booklib.inc"), from: "CLS:", to: "\tLEAVE", title: "booklib.inc: CLS")

#sect("Text")
The BIOS's own characters are the digits and a few letters, enough for a score. The library
draws a font of its own instead, CONFIG's: every printable character from space to #hx("~"),
three dots wide and five high in a cell of 4 by 6, so 23 characters fit across the safe area
and 9 lines down. Small letters are the capitals squashed into four rows.
#ix("text")
#ix("font")

#codefile(L("bookdefs.inc"), from: "AT\tMACRO", to: "\tENDM", title: "bookdefs.inc: AT")

#hx("AT") puts the next text at a cell, #hx("INK") picks the value it is drawn in, and
#hx("PRINT") draws a string ending in a NUL. #hx("PRHEX") and #hx("PRDEC") draw a number.
Every dot goes out through the ports one at a time, so drawing is slow: draw what changes, not
the whole screen.

#sect("Sound")
The console has one voice and three tones, set by bits 7-6 of port 5: 0 is silence, 1 a tone of
1000 Hz, 2 one of 500 Hz, 3 a low buzz. The same port carries the plotter's row, so a program
changes only the top two bits:
#ix("sound")

#codefile("/programmers-guide/snippets/beep.asm", title: "A beep")

The tone plays until the bits change. A program that draws while a tone plays must keep them
set; #hx("DPLOT") does.
]
