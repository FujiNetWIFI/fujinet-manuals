#import "lib.typ": *

#chapter("The Memory Map", cols: 2, span: 1, label: <map>)[
With the FujiNet cartridge in, the Channel F's 64K of address space is laid out like this.
Everything above \$07FF is the cartridge's.
#ix("memory map")

#ftable(columns: (26%, 1fr),
  [Addresses], [What is there],
  [\$0000-\$07FF], [the console's BIOS, 2K of ROM],
  [\$0800-\$47FF], [the cartridge's 16K window: the program. \$0800 must hold \$55; the BIOS
    jumps to \$0802. A FujiNet program's claim, #hx("FUJI"), is at \$47FC.],
  [\$4800-\$67FF], [the page window: one 8K page of a banked program, or \$FF],
  [\$6800-\$7FFF], [nothing; reads \$FF],
  [\$8000-\$F7FF], [30K of RAM, the program's own],
  [\$F800-\$FBFF], [the reply: up to 1K, the FujiNet's answer, read where it lies],
  [\$FC00-\$FCFF], [the status page: how the last request went, the boot state, the tick],
  [\$FD00-\$FDFF], [registers: a store to \$FD00+n sets register n; \$FD80+n selects page n;
    \$FDFE swaps in a staged program],
  [\$FE00-\$FEFF], [kept for the firmware's own decoder; a program has no use for it],
  [\$FF00-\$FFFF], [the request's bytes: a store anywhere in the page adds one],
)

#sect("The status page")
The cartridge paints these bytes for the program to read; nothing written there has any
effect.
#ftable(columns: (16%, 1fr),
  [Address], [Holds],
  [\$FC00], [ACKSEQ: the number of the last request the FujiNet answered],
  [\$FC01], [bit 0: the link to the FujiNet is up; bit 1: busy],
  [\$FC02], [the mailbox's error code for the last request: 0 none, 1 no link, 2 timed out,
    3 a bad frame, 4 too big],
  [\$FC03], [the FujiNet's answer: \$06 ACK or \$15 NAK],
  [\$FC04-\$FC05], [the reply's length, low byte first],
  [\$FC06], [boot state: 0 idle, 1 receiving, 2 ready, \$80 failed],
  [\$FC07], [boot progress, 0 to 100],
  [\$FC08], [why a boot failed: 1 too big, 2 cut short, 3 pages but no claim, 4 busy],
  [\$FC09-\$FC0A], [#hx("FN"): the cartridge is here],
  [\$FC0B], [the mailbox's version: 2],
  [\$FC0E-\$FC0F], [the tick: 60 a second since power-up, low byte first],
)
#ix("status page")

#sect("Registers")
#ftable(columns: (16%, 1fr),
  [Register], [Is],
  [\$00], [the FujiBus device the request is for: \$70 the FujiNet, \$71-\$78 the network…],
  [\$01], [the command],
  [\$02], [how many parameters follow (NPARAM)],
  [\$05], [any value: start the request's bytes again],
  [\$10], [SEQ: a store here sends the request],
  [\$11], [BOOTLOCK: \$B5 arms a staged program for the swap],
  [\$12, \$13], [two magic values in turn: restart the cartridge into its BOOTSEL loader],
)
A register is set by one store: the address picks the register and the byte is the value,
so #hx("DCI $FD01") followed by #hx("LI $F9") and #hx("ST") sets register 1 to \$F9.
#ix("registers")

#sect("What survives what")
The cartridge's RAM, its mailbox and its count of requests outlast the console's RESET, and
outlast the swap to a new program: only turning the power off clears them. That is why a
program takes each request's number from the cartridge (#chref(<mailbox>)) rather than
counting its own, and why the swap's last instructions can run from RAM.
]
