// The inside cover: this edition, the notices; then the contents.
#import "lib.typ": *

#pagebreak()
#v(0.6in)
#align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt,
  "ABOUT THIS PRELIMINARY EDITION")))
#v(0.2in)

This Manual describes FujiNet BASIC 1.0 for OS-65D V3.3: twenty-two commands that let a
Superboard II or Challenger 1P with the FujiNet card reach files, web servers and other
computers over the network, from BASIC or from the DOS's own prompt.

Every program in it was typed into OS-65D and run, and every screen in it was captured from
those runs, in an emulator: MAME's Challenger 1P with the card's bus code grafted in,
talking to the FujiNet's firmware built for a PC. The servers the examples name answered
from the same machine, so that what you see is what the commands do, not what a server
happened to say that day. Your own answers will differ where the world does: your address,
your city.

This edition was checked in the emulator only. It will change as owners try it on their own
machines, and so may the firmware: the C1P card follows the bring-up branch osic1p-dev of
fujinet-firmware, which has not yet joined the FujiNet releases.

FujiNet is free, open hardware and software, made by volunteers. FujiNet BASIC is in the
fujinet-osi repository, the card's firmware in fujinet-firmware, both at
github.com/FujiNetWIFI.

#v(0.25in)
#align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt, "NOTICE")))
#v(0.1in)

OS-65D, Superboard II and Challenger 1P are names Ohio Scientific, Inc. gave its software
and computers. FujiNet is not affiliated with, sponsored by, or endorsed by Ohio Scientific
or its successors. OS-65D itself is Ohio Scientific's: FujiNet BASIC adds to a copy of it and
changes none of its files but the two it replaces (Section B).

#v(1fr)
#text(size: 9pt)[OS-65D FujiNet BASIC Users Manual. Preliminary edition, December 2026.
Part of the fujinet-manuals repository, GNU General Public License, version 3.]

#pagebreak()
#contents()
