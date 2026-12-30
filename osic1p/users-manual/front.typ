// The inside cover: this edition, the notices; then the contents.
#import "lib.typ": *

#pagebreak()
#v(0.6in)
#align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt,
  "ABOUT THIS PRELIMINARY EDITION")))
#v(0.2in)

This Manual describes the FujiNet for the Ohio Scientific Superboard II and Challenger 1P,
Revision 0: a card that plugs into J1, the 40-pin expansion socket of the Model 600 board,
where Ohio Scientific's own Model 610 accessory board plugs in. It gives the computer 24K of
memory, four disk drives whose diskettes are files on an SD card or a server, and a way onto
the network.

This edition was written from the card's Revision 0 design files and its firmware. Every
screen in it was captured from the real CONFIG program running on the card's own firmware in
an emulator: MAME's Challenger 1P with the card's bus code grafted in, talking to the
FujiNet's firmware built for a PC. What you see on these pages is what the firmware does
today.

Cable routing, mounting, and anything else that only a real machine can show may change as
the first boards are tried. So may the firmware: this edition follows the bring-up branch
osic1p-dev of fujinet-firmware, at github.com/tschak909/fujinet-firmware, which has not yet
joined the FujiNet releases.

FujiNet is free, open hardware and software, made by volunteers. The card's design is in the
fujinet-hardware repository at github.com/FujiNetWIFI, and its CONFIG program on the branch
osic1p-dev of fujinet-config there. The disks this Manual uses are on APPS.IRATA.ONLINE, the
server in CONFIG's host slot 3, in its folder OSI/: see "Where the disks are" in Section C.

#v(0.25in)
#align(center, text(size: 11.4pt, underline(offset: 3pt, stroke: 0.7pt, "NOTICE")))
#v(0.1in)

Superboard II and Challenger 1P are names Ohio Scientific, Inc. gave its computers. FujiNet
is not affiliated with, sponsored by, or endorsed by Ohio Scientific or its successors. This
Manual's look is a tribute to Ohio Scientific's August 1978 _Superboard II / Challenger 1P
Users Manual_, itself stamped "Preliminary", which taught a great many people to switch on
their first computer.

#v(1fr)
#text(size: 9pt)[FujiNet Superboard II / Challenger 1P Users Manual. Preliminary edition,
December 2026. Part of the fujinet-manuals repository, GNU General Public License,
version 3.]

#pagebreak()
#contents()
