#import "lib.typ": *

#opener(11, "Printers, the joystick and the NMI", label: <ports>,
  desc: [The card's other ports, from a program's side],
  keys: ([*OUT 11323*: the text printer], [Port FBh: the ZX Printer], [*%lprint*],
    [*IN 31*: Kempston], [The NMI]))

#sect("The text printer")
#ix("printer port")
Port 2C3Bh (11323) takes characters for the FujiNet's printer. Each byte written to it is one
character; the card gathers them and passes them on to the FujiNet's printer in pieces of up
to 128, at a line feed (10), or when a twentieth of a second goes by with nothing more. This
program prints a line on it:

#listing("basic/printer.bas")

Line 40 sends the line's characters one by one, and line 60 ends it with ENTER.

That is what *%lprint* arranges for *LPRINT* and *LLIST*: it points stream 3's channel at a routine in the card that writes each character to port 2C3Bh,
spelling the keywords out and ending each line with CR LF. *NEW* puts the channel back.
#ix("%lprint")

#sect("The ZX Printer")
#ix("ZX Printer")
The ROM drives the ZX Printer through port FBh, a dot at a time: bit 7 of what it writes is the
stylus, bit 2 stops the motor, and when it reads the port, bit 7 says the printer is ready for
the next dot and bit 0 marks the paper's movement. The card answers in the printer's place,
always ready, so the ROM never waits; it collects the dots of each line of 256 and sends the
FujiNet's printer each line as Epson printer graphics. A program that prints on the ZX
Printer through the ROM, or drives port FBh the way the ROM does, prints on the FujiNet.

With the card's ZX Printer setting off, the card leaves port FBh alone for a real ZX Printer
behind the through-port.

#sect("The joystick")
#ix("Kempston")
The card's joystick answers as a Kempston interface does: port 31 (1Fh, and any port with A0
high and A5 to A7 low) reads the joystick as 000FUDLR, a 1 for each direction pushed:

#ztable(columns: (18%, 1fr),
  [Bit], [Is],
  [0], [right],
  [1], [left],
  [2], [down],
  [3], [up],
  [4], [fire],
)

With the card's Kempston setting off, or its KEMP switch on, the card leaves the port for
another interface.

#sect("The NMI")
#ix("NMI")
The card's NMI button pulls the Z80's NMI line, and the card answers the fetch at 0066h with
its own menu (User's Manual, chapter 5). A program can't take the NMI for itself while the card
is in its own mode: the 48K ROM's NMI routine, and the system variable NMIADD it uses, never
run. In a cartridge, the cartridge's own 0066h gets the NMI (#chref(<cartridges>)); in
SpectraNet mode, SpectraNet's.

#exercises(
  [Write a program that prints the date and time (from *%time*) on the FujiNet's printer.
    (*%time* prints on the current stream; can you send it to stream 3?)],
  [Draw a picture and *COPY* it: what does the FujiNet's printer need to be set to?],
  [Write a joystick test that prints which bits of *IN 31* are set, as words.],
)
