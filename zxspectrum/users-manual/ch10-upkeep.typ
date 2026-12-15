#import "lib.typ": *

#chapter(10, "The SD card, the web page and updates", label: <upkeep>)

#sect("The microSD card")
#ix("SD card")
The slot on the right-hand side of the card takes a microSD card. Put it in or take it out
with the card switched off. The FujiNet reads cards formatted the usual way for cameras and computers (FAT32), so
you can copy programs on to it with any computer.

Make a folder called *zx* at the top of the card. Nothing has to go in it, but the NMI
button saves its snapshots there (#chref(<nmi>)), and it is a tidy place for your Spectrum
programs. CONFIG shows the card as host *SD*.

#sect("The FujiNet's web page")
#ix("web page")
The FujiNet has a web page of its own, for the things that are easier with a mouse than
from a Spectrum. On a computer, tablet or phone on the same network, type the FujiNet's
address into a web browser: the address CONFIG shows on its bottom line, or *%info* gives.
On the web page you can choose the printer (#chref(<printing>)), collect what it has
printed, and change the network and the FujiNet's other settings.

#sect("Updates")
#ix("updates")
The FujiNet's firmware is updated from a computer, with the FujiNet flasher program that
the FujiNet website offers, through a USB-C lead from the computer to the card's USB-C
socket. One update covers both halves of the card: the FujiNet's own firmware carries the
card's, and the first time the FujiNet starts after an update it brings the card up to date
by itself. That takes a few seconds more than an ordinary start; leave it be.

The four pin-holes on top of the card are for when an update has gone wrong, and the
FujiNet's own instructions will say which to press with a straightened paper clip. You need
never use them otherwise.
