#import "lib.typ": *

#title-page({
  text(weight: 700, size: 15pt, tracking: 0.3pt, "FUJINET")
  h(0.25em)
  text(weight: 400, size: 15pt, "programming")
})[
  The FujiNet Programmer's Manual \
  for the ZX Spectrum

  Preliminary edition \
  December 2026

  Every program in this book was run, as printed, on an emulated 48K, 128K and +3 with the
  card's own firmware, and every screen in it was made there.

  Cover painting made for this book by a program, after the manner of the 1982 Spectrum
  manuals.

  FujiNet is not affiliated with Sinclair Research Ltd, Amstrad plc or Sky Group. ZX
  Spectrum is their name for their computer, used here only to say which computer the card
  is for.
]

#pagebreak()
#contents-basic()
#chapter("Introduction", "Introduction", toc: false)
This book is for the reader who has the FujiNet card working as the User's Manual
describes, and wants to write programs that use it: programs that read pages off the
internet, talk to servers, keep their files on the FujiNet, or drive the card itself. It
assumes you know Spectrum BASIC as Steven Vickers' book teaches it, and for the later
chapters some Z80 machine code or C.

It begins with BASIC. The *%* statements that the card adds to 48 BASIC can do a great deal
in a few lines: chapters 2 to 4 show them in programs, joining the Spectrum's streams to
the network and moving files. Chapters 5 to 8 go under the floor, to the card's ports and
its _mailbox_, through which a machine-code program can send the FujiNet any of its
commands. Chapter 9 does the same in C, with the FujiNet library, and chapter 10 shows the
card as a SpectraNet. Chapter 11 gathers up the card's other ports. The appendices list every
command the FujiNet answers, the ports and registers, and the reports.

Each chapter starts with a summary of what it covers and ends with exercises. Every program
is printed exactly as it was run, and the screens beside them are what it showed. The
programs talk to small servers the test rig set up on its own machine: where a program says
*127.0.0.1*, put a server of your own.

Numbers in machine-code listings are hexadecimal when they end in *h*, as *3E00h*; in BASIC
they are decimal, as the Spectrum wants them.

#boxed("This is a preliminary edition")[
  The FujiNet card for the ZX Spectrum is at its first revision, Rev0, and none has been
  built yet. Its firmware and its C library are being merged into FujiNet's own, and some
  of what this book describes may change on the way: the card's port numbers, its own
  commands, and how tapes and snapshots reach it. Where a part is still being settled, a
  note marked *Preliminary* says so.
]
