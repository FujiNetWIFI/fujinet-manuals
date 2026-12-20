#import "lib.typ": *

#chapter("The Tools", cols: 2, span: 1, label: <tools>)[
#sect("The assembler")
The programs are written for the Macro Assembler AS by Alfred Arnold, with #hx("CPU F3850"),
the F8’s CPU chip. AS is free, runs everywhere, and is what FujiNet's CONFIG and games for
the Channel F are assembled with. Two of its programs are needed: #hx("asl"), which assembles,
and #hx("p2bin"), which turns its output into a cartridge image.
#ix("AS (assembler)")

A program is assembled like this:

#code((
  "asl -L -q hello.asm",
  "p2bin hello.p hello.bin -r 0x800-0x47ff -l 0xff -q",
), title: "Assembling a 16K program")

#hx("-r 0x800-0x47ff") takes exactly the cartridge's 16K window, from \$0800, whatever the
program's size; #hx("-l 0xff") fills what the program does not use with \$FF, as an empty
ROM reads. #hx("-L") writes a listing, with every address, which is the first thing to read
when a program does not do what it should.

#sect("The book's library")
Every program begins with the guide's library, in #hx("listings/"):

- #hx("bookdefs.inc"), the names of the mailbox's addresses, registers, commands and codes,
  and of the BIOS's routines;
- #hx("booklib.inc"), the routines that send a request and read the answer, draw text and
  read the controls.

Appendix B lists every routine in it: what it takes, what it gives back, and which
registers it spoils. The library is built on the FujiNet firmware's own test programs and on
CONFIG, so what works in the guide works the way CONFIG does.
#ix("library")

#sect("Checking an image")
The firmware's #hx("pico/channelf/tools/checkrom.py") checks that an image is one the
cartridge will boot as a FujiNet program: #hx("--claim") for a 16K image, #hx("--banked")
for 16K and pages. The guide's #hx("listings/build.sh") assembles a program and runs the same
checks.
#ix("checkrom.py")

#colhead("Running a Program")
#lead[On a Channel F with the cartridge,] copy the image to the cartridge's memory card or to
a TNFS server, and load it from CONFIG (Owner's Manual, _Loading a Program_). This is the
way that counts; the other two are for working.

#lead[In FujiNet Go Channel F,] the desktop program for Linux, Windows and macOS: open the
image with #say[Machine › Open Cartridge…], or put it on the program's own SD folder with
#say[Import Cartridge to SD…] and load it from CONFIG. Its debugger (F12) shows the F8’s
registers, the scratchpad, the video memory, and every byte that passes through the mailbox.

#lead[In MAME,] with the FujiNet cartridge grafted in. The firmware's
#hx("pico/channelf/emu/apply.sh") adds the cartridge to a MAME source tree; then a FujiNet
built for RS232 (fujinet-pc) answers it:

#code((
  "# fujinet-pc's fnconfig.ini:  [BOIP] enabled=1 port=9995",
  "FUJINET_TCP=127.0.0.1:9995 mame channelf -bios sl31253 \\",
  "    -cartslot fujinet -cart hello.bin",
), title: "MAME with the FujiNet cartridge")

The checks behind this guide run this way, headless, from scripts.

#note[MAME's FujiNet cartridge answers a request inside the store that sends it, so a
  program never sees a request in progress there, and the 60 Hz tick stands still across
  one. A real cartridge takes real time. Write every wait as a wait (the library's does),
  and never count on an answer being instant.]
#ix("MAME", sub: "differences")
]
