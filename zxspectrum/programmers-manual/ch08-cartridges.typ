#import "lib.typ": *

#opener(8, "Cartridges that use the FujiNet", label: <cartridges>,
  desc: [A 16K program in place of the ROM, with the network],
  keys: ([The cartridge's 16K at 0000h], [Its own interrupt and NMI], [Printing with no ROM],
    [The mailbox in slot 2], [The clock device, 45h]))

The Interface 2 took a 16K cartridge in place of the Spectrum's ROM, and the Spectrum started
it the moment it was switched on. The card does the same with a `.rom` file in slot 1
(User's Manual, chapter 4). But a cartridge on the card can do what no Interface 2 cartridge
could: talk to the FujiNet, through the same mailbox as any other program.
#ix("cartridges")

#sect("What a cartridge has")
When the card starts a cartridge, the cartridge's 16K is the card's window, paged in for good:
its four slots show the image's four 4K pages. There is no ROM, so the cartridge has the
whole machine to itself, and must bring everything with it:

- its own start at 0000h, where the Z80 begins;
- its own interrupt routine at 0038h, if it uses interrupts (if only to wake a *HALT*), and
  its own NMI routine at 0066h: the card's NMI button sends the NMI straight to it;
- its own stack, somewhere in RAM above 4000h;
- its own printing, since *RST 10h* is the ROM's.

The card's ports work just as they do for any program, so a cartridge can put the mailbox in
slot 2. That hides 2000h to 2FFFh of the cartridge itself while the mailbox is there, so a
cartridge that uses the FujiNet keeps its code below 2000h, or pages the mailbox in only
when it needs it and puts its own page (52h, for 2000h) back after.

#sect("A clock")
The FujiNet's clock device, 45h, sets itself from the internet. Its command 49h ("I") answers
with the local date and time as text. This cartridge asks for it once a second and prints it:

#listing("asm/clock.asm")

The interrupt routine at 0038h is just *EI* and *RET*: all it is for is to wake the *HALT* at
*WAIT* fifty times a second. The mailbox goes into slot 2 once, at *START*, and stays, since
nothing of the cartridge is above 2000h (the *IF* at the end makes sure). The printing comes
from an include of its own, which draws each character from a font kept in the cartridge;
the book's copy uses the FujiNet ROM's font.

#listing("asm/cartscr.inc")

#figref(<clock>) is the cartridge running.

#scr("asm-clock", [The clock cartridge], label: <clock>)

#sect("Making the .rom")
A cartridge is assembled to start at 0000h and padded to exactly 16384 bytes. The book's was
assembled with z88dk-z80asm and padded with the firmware's *mkcart.py*; any assembler that
can write a plain binary will do. Put the .rom on the SD card or a server, put it in slot 1
with CONFIG, and leave CONFIG with BREAK.
#ix(".rom files")

#exercises(
  [Change *clock* to show only the time, not the date. (The answer looks like
    2026-12-15T18:30:10+0000.)],
  [Add a key to the clock: ENTER makes it ask the clock device for UTC instead (command 5Ah).
    With no ROM, the cartridge must read the keyboard itself, with *IN* from port FEh.],
  [Why doesn't the clock need *DI* before it uses the mailbox?],
)
