// A. THE CARD FROM A PROGRAM
#import "lib.typ": *

#section("A", "The card from a program")

#sub[Introduction]

A program on the Challenger 1P meets the card at three kinds of address. Its *memory*, three
blocks of 8K from \$2000 to \$7FFF, is plain memory and needs no more said. Its *floppy
interface*, at \$C000 and \$C010, answers exactly as the 610's 6820 PIA and 6850 ACIA did,
so the ROM, OS-65D and every program written for the 610 use it unchanged; Section E tells
how. And its *pipe*, at \$C200, is new: four addresses through which a program talks to the
FujiNet, and to the card itself. Most of this Manual is about the pipe.#ix("pipe")

#part("The memory map")

#ttable(columns: (1.35in, 1fr, 1.15in),
  [Address], [What], [Who],
  [\$0000-\$1FFF], [memory, 8K (4K on some machines)], [600 board],
  [\$2000-\$7FFF], [memory, three blocks of 8K], [card],
  [\$A000-\$BFFF], [BASIC in ROM], [600 board],
  [\$C000-\$C003], [the floppy's 6820 PIA], [card],
  [\$C010-\$C011], [the floppy's 6850 ACIA], [card],
  [\$C200-\$C203], [the pipe], [card],
  [\$D000-\$D3FF], [video memory], [600 board],
  [\$D800], [screen layout and color (written only)], [600 board],
  [\$DF00], [the keyboard], [600 board],
  [\$F000-\$F001], [the cassette port's ACIA], [600 board],
  [\$F800-\$FFFF], [the monitor ROM], [600 board])
#ix("memory map")

#part("The pipe")

#ttable(columns: (0.9in, 0.9in, 1fr),
  [Address], [Decimal], [Is],
  [\$C200], [49664], [read: GETC, the next byte from the FujiNet. Write: PUTC, a byte to it.],
  [\$C201], [49665], [read: STATUS. Write: CONTROL, a command to the card itself.],
  [\$C202], [49666], [read: TICK, a count that goes up 1000 times a second.],
  [\$C203], [49667], [nothing: reads 255.])
#ix("pipe", sub: "registers")

STATUS has three things in it:

#ttable(columns: (0.9in, 1fr),
  [Bit], [Means],
  [7], [a byte is waiting at GETC],
  [6], [always 0],
  [5-1], [always 10110: the card's mark],
  [0], [the way out is full: wait before the next PUTC])

So #tt("STATUS AND \$7E") is #tt("\$2C") (44) whenever the card is there: that is how a
program finds it. Each way, the pipe holds 4096 bytes. GETC with nothing waiting gives the
last byte again and takes nothing away.#ix("STATUS")

TICK is eight bits: it comes round every 256 milliseconds. A program times a wait by noting
TICK, then counting how far it has moved each time it looks.#ix("TICK")

#part("The card's own commands")

A byte written to CONTROL is a command to the card, not to the FujiNet:#ix("CONTROL")

#ttable(columns: (1.1in, 1fr),
  [Write], [Does],
  [\$08], [FLUSH: empty the pipe, both ways],
  [\$40 + parts], [turn the parts on now, and keep them on at every reset],
  [\$50 + parts], [turn the parts off from the next reset, and keep them off],
  [\$60], [INFO: six bytes about the card come back through GETC],
  [\$68 + choices], [keep CONFIG's screen choices])

The parts: 1 the RAM at \$2000, 2 the RAM at \$4000, 4 the RAM at \$6000, 8 the floppy
interface; add them up for more than one. So \$47 turns all the memory on, and \$48 (72) the
floppy; the _Users Manual_ uses #tt("POKE 49665,72") to rescue a card whose floppy was turned
off. A part turned off goes quiet only at the next reset, so a program never pulls its own
memory out from under itself. A part the card's switch holds off stays off whatever is
written.

The screen choices: 1 the 48X12 layout, 2 color, 4 the 32X28 layout. The \$D800 register that
sets them can't be read back, so CONFIG keeps them on the card, where any program can find
them.

INFO's six bytes:

#ttable(columns: (0.7in, 1fr),
  [Byte], [Is],
  [1, 2], [the letters C and 1],
  [3], [the parts kept on (as \$40 + parts last left them)],
  [4], [the parts the switches hold off],
  [5], [the parts on now],
  [6], [CONFIG's screen choices])
#ix("INFO")

J1 carries no reset line. The card takes the 6502's fetch of its reset address (\$FFFC) for a
reset: the parts kept on come on, the rest go quiet, and the floppy's PIA clears. The card's
memory and the pipe keep what is in them.

#part("The rule of one read")

A read of GETC takes a byte away. That is simple, except that an NMOS 6502 makes reads a
program never asked for. These instructions read their target address once more than you
would think:#ix("dummy reads")

- #tt("STA abs,X"), #tt("STA abs,Y") and #tt("STA (zp),Y") read the target before they write it;
- an indexed read whose address crosses a page reads the wrong page first;
- read-modify-write instructions (#tt("INC"), #tt("ASL") and the rest) read, then write twice.

Pointed at \$C200, each of those reads loses a byte from the FujiNet. So the rule for the
pipe is: *read it with LDA or BIT absolute, write it with STA absolute, and nothing else.* The
assembly library in Section C keeps to it. BASIC can't (Section B shows what that costs and
how to live with it), and neither can a C compiler that is free to choose its instructions,
which is why the C programs in Section D leave the pipe to fujinet-lib.

#part("Talking in packets: FujiBus")

To ask the FujiNet for something (the host slots, a web page, a disk image) a program sends it
a *packet* through the pipe, and gets a packet back. The packets are called *FujiBus*, and
every FujiNet that talks over a serial line speaks it.#ix("FujiBus")

A packet is a six-byte head, then any parameters, then any data:

#ttable(columns: (0.7in, 1fr),
  [Byte], [Is],
  [1], [the device: \$70 the FujiNet itself, \$71-\$78 the network devices N1: to N8:, \$45 the clock, \$31-\$38 the disks, \$40 the printer],
  [2], [the command],
  [3, 4], [the length of the whole packet, head and all: low byte first],
  [5], [the checksum],
  [6], [the descriptor: what parameters follow])

The descriptor's low three bits say what follows the head: 0 nothing, 1 to 4 that many
one-byte parameters, 5 one two-byte parameter, 6 two of them, 7 one four-byte parameter. A
number of two or four bytes goes low byte first, the 6502's own order.

The checksum adds up every byte of the packet, counting the checksum itself as 0, and whenever
the sum goes over 255, takes 255 off. (Programmers call that "folding the carry back
in".)#ix("checksum")

Before it goes into the pipe, the packet is wrapped so the FujiNet can tell where it starts
and ends. The wrapping is called *SLIP*:#ix("SLIP")

- a 192 (\$C0) goes before the packet and another after it;
- a 192 inside the packet is sent as 219, 220 (\$DB \$DC);
- a 219 inside the packet is sent as 219, 221 (\$DB \$DD).

The reply comes back wrapped the same way. Its device is the one you asked, its command is 6
(ACK) if all went well or 21 (NAK) if not, and what you asked for comes after its six-byte
head. Appendix F-1 lists every command the FujiNet answers.
