// The inside cover and the contents.
#import "lib.typ": *

#pagebreak()
#v(0.6in)
#align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt,
  "ABOUT THIS PRELIMINARY EDITION")))
#v(0.2in)

This Manual is for programmers of the FujiNet card for the Ohio Scientific Superboard II and
Challenger 1P, Revision 0. It shows what a program can reach on the card, and teaches by
doing: in the ROM's BASIC first, then in 6502 assembly language, then in C. Its companion,
the _Users Manual_, covers setting the card up and its CONFIG program.

Every program printed here was run in an emulator: MAME's Challenger 1P with the card's own
bus code grafted in, at the stock 0.98 MHz, talking to the FujiNet's firmware built for a PC.
The book prints the very files that ran, so a listing can't drift from a program that works.
Every screen shown is the program's own, captured from video memory.

This edition follows the bring-up branch osic1p-dev of fujinet-firmware, and the osic1p
target of fujinet-lib as it stood in December 2026, before either joined a release. Section
F lists what writing the programs turned up.

#v(0.25in)
#align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt, "NOTICE")))
#v(0.1in)

Superboard II and Challenger 1P are names Ohio Scientific, Inc. gave its computers. FujiNet
is not affiliated with, sponsored by, or endorsed by Ohio Scientific or its successors. This
Manual's look is a tribute to Ohio Scientific's August 1978 _Superboard II / Challenger 1P
Users Manual_.

#v(1fr)
#text(size: 9pt)[FujiNet Superboard II / Challenger 1P Programmers Manual. Preliminary
edition, December 2026. Part of the fujinet-manuals repository, GNU General Public License,
version 3.]

#pagebreak()
#contents()
