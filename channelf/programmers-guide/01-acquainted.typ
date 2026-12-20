#import "lib.typ": *

#chapter("Getting Acquainted with the Cartridge", cols: 2, span: 1, label: <acquainted>)[
The Channel F looks like the hardest machine there is to network: 64 bytes of scratchpad
in its F8, no memory of its own a program can write to, and a cartridge slot made for 2K of
ROM. It turns out to be the easiest. This guide shows why, and how to write programs for the
FujiNet cartridge in F8 assembly language.
#ix("FujiNet cartridge")

#sect("A cartridge that is a peer on the bus")
The F8 has no address bus. Every memory chip on its bus, the console's BIOS ROMs and any
Videocart alike, keeps its own copy of the CPU's program counters (PC0, PC1) and data
counters (DC0, DC1), and works out the address of every cycle from five ROMC lines that say
what the CPU is doing. A Videocart is such a chip.
#ix("ROMC")

So is the FujiNet cartridge. Its RP2040 follows the ROMC lines on every cycle, and since one
of their states is a store through DC0, it can be written to as well as read. That gives a
Channel F program three things no Videocart ever had:

- *30K of RAM*, at \$8000-\$F7FF, for anything: strings, buffers, tables, a stack.
- *a mailbox* above it, where the program writes a request and reads the FujiNet's answer.
- *more program*: a 16K window at \$0800, and with banking up to 64K.

#sect("What a FujiNet program is")
A program for this cartridge is an ordinary Channel F cartridge image, with two differences.
It is exactly 16K, or 16K and whole 8K pages, and it carries the four bytes #hx("FUJI") at
\$47FC. The BIOS starts it the way it starts any Videocart; the claim tells the cartridge to
keep the mailbox alive once the program is running. Without the claim, the cartridge
behaves exactly like a Videocart of the image's size, and the mailbox is gone until the
console is turned off.
#ix("claim, FUJI")

#sect("How this guide works")
Every example is F8 assembly for the Macro Assembler AS, the assembler FujiNet's own
Channel F programs use. Every listing in this guide is the file that was assembled and run:
the programs in their chapters on an emulated Channel F with a FujiNet, and every example
in the Command Reference against the same FujiNet, with its result printed under it.
#ix("examples, how they were checked")

The early chapters cover the machine: the tools, the memory map, the F8’s habits, the
mailbox, the screen, the controls. The middle chapters are complete programs, each a step
further. The Command Reference is every command the FujiNet answers, with its parameters and
an example each.

#prelim[No FujiNet-ChannelF cartridge has been built yet. This guide was written against
  the cartridge's firmware, fujinet-firmware #hx("0688d54c1"), running in MAME's Channel F
  with the cartridge grafted in, and a FujiNet built from the same commit. Where the real
  console may differ, the text says so.]
]
