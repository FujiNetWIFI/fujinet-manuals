// F. APPENDICES: the command reference, unfinished business, a summary; G. the index
#import "lib.typ": *

#section("F", "Appendices")

#part("F-1. FujiBus command reference")

Every command the FujiNet answers through the card's pipe, read from the firmware's dispatch
tables (the RS232 build, which the card's FujiNet is). Codes are in hex. Parameters are listed
in packet order, each with its size in bytes; a number of two or four bytes goes low byte
first. "Data" is what the request carries after its parameters; "reply" is what an ACK
carries. The notes record what reading the code turned up. #tt("tools/cmdcheck.py") checks
this list against the firmware: 118 commands, every one here.#ix("FujiBus", sub: "commands")

#let cmds = json("/programmers-manual/tools/commands.json")
#let devnames = (
  "FUJINET": "The FujiNet, device $70",
  "NETWORK": "The network devices N1: to N8:, $71 to $78",
  "CLOCK": "The clock, device $45",
  "MODEM": "The modem, device $50",
  "DISK": "The disks, devices $31 to $38",
  "PRINTER": "The printer, device $40",
)
#let devnotes = (
  "MODEM": [It answers raw: a reply's data comes with no FujiBus frame, and an ACK or NAK is
    no bytes at all. With the modem off in the FujiNet's settings, it doesn't answer. The card
    has no serial port of its own for it.],
  "DISK": [These are the FujiNet's drive slots 1 to 8, read and written a sector at a time
    through the pipe. The computer's own drives A and B are slots 1 and 2 seen through the
    floppy interface (Section E).],
  "PRINTER": [What a program writes here becomes pages the FujiNet keeps, to read on its web
    page.],
)
#let pdesc(ps) = if ps.len() == 0 { "none" } else {
  ps.map(p => p.name + " (" + str(p.size) + ")").join(", ")
}
#for dev in ("FUJINET", "NETWORK", "CLOCK", "MODEM", "DISK", "PRINTER") {
  block(sticky: true, above: 1.6em, below: 0.5em, text(weight: 700, upper(devnames.at(dev))))
  if dev in devnotes { block(sticky: true, below: 0.6em, text(size: 9.4pt, devnotes.at(dev))) }
  for c in cmds.filter(c => c.device == dev) {
    block(breakable: false, above: 0.7em, below: 0.7em, {
      text(size: 9.2pt, weight: 700, c.code.trim("h", at: end) + "  " + c.name)
      linebreak()
      pad(left: 0.45in, {
        set text(font: f-list, size: 8.6pt)
        set par(leading: 0.42em)
        [#c.summary. Parameters: #pdesc(c.params).]
        if c.data != "" [ Data: #c.data.]
        if c.reply != "" [ Reply: #c.reply.]
        if c.notes != "" { linebreak(); text(size: 8.2pt, c.notes) }
      })
    })
  }
}

#part("F-2. Unfinished business")

Writing this Manual's programs turned up some things that don't work as they should yet, or
that a programmer must know. They are listed here so that someone can fix them; when they are
fixed, the places in this book that work around them can go. All were seen in the emulator;
#tt("listings/FINDINGS.md") has the evidence.#ix("unfinished business")

#sub[In the firmware]

/ F1: READ DIRECTORY ENTRY (\$F6) shortens a long name to the length asked for by cutting out
  its middle, as #tt("--- Fuji...ard ---"). A name cut that way can't be opened. Ask for
  the whole length you need.
/ F2: READ DEVICE SLOTS (\$F2) gives each slot's file name without its folders: a disk mounted
  from #tt("/osi/os65d33.65d") reads back as #tt("os65d33.65d").
/ F3: Nothing of the card is in a FujiNet release yet: its firmware is on the branch
  osic1p-dev of github.com/tschak909/fujinet-firmware, which this edition follows, and the
  source of its CONFIG on the branch osic1p-dev of github.com/FujiNetWIFI/fujinet-config.

#sub[In fujinet-lib]

/ L1: #tt("network_json_query") sends 256 bytes of query whatever its length, and
  SET_DEVICE_FULLPATH and OPEN_DIRECTORY send 256 bytes of path: whatever follows the string
  in memory goes too. The firmware stops at the 0, so the answers are right. But a string
  within 256 bytes of \$C000 would have the library read the floppy and pipe registers, and
  some of those registers act on a read. Give the library buffers of its full size (WEATHER
  and MOUNTER do).
/ L2: The library flushes the pipe before every call and leaves each reply's closing 192 in
  it. A program mixing its own pipe code with the library's must flush first too.
/ L3: The osic1p target is not in a fujinet-lib release yet: it is on the branch osic1p-dev
  of github.com/tschak909/fujinet-lib.
/ L4: The library's osic1p settings give the C1P's line end as CR (#tt("FUJI_NATIVE_EOL")),
  but the firmware translates to and from CR LF, the line end of the card's bus. With a
  translation on, a line the C1P sends ends in CR LF or it isn't turned into the network's,
  and each line that comes in ends in CR LF. NETCAT and NETCAT.C send CR LF.

#sub[In cc65 on the C1P]

/ C1: The osic1p console has no start-up code: until #tt("clrscr()") its screen pointer is 0,
  and printing writes over page zero.
/ C2: There is no standard output: #tt("printf") and #tt("write") print nothing. Use
  #tt("cputs") and #tt("cprintf").

#sub[Not tried for this edition]

A 4K C1P running these programs (they need 8K); the 1.97 MHz speed-up; the 48X12 and 32X28
layouts; BASIC's #tt("WAIT 49665,128"); OS-65D's BASIC talking to the pipe with PEEK and POKE
(FujiNet BASIC talks to it in machine code); and any service beyond the three the programs
use: tcpbin.com, GitHub and APPS.IRATA.ONLINE.

#part("F-3. Summary")

#ttable(columns: (1.6in, 1fr),
  [The pipe], [],
  [\$C200, 49664], [read GETC (takes a byte); write PUTC],
  [\$C201, 49665], [read STATUS: bit 7 waiting, bit 0 full, AND \$7E = \$2C for the card. Write CONTROL],
  [\$C202, 49666], [read TICK, milliseconds, 8 bits])

#ttable(columns: (1.6in, 1fr),
  [CONTROL], [],
  [\$08 (8)], [FLUSH],
  [\$40 + parts], [on now and at every reset (\$47 all RAM, \$48 the floppy)],
  [\$50 + parts], [off from the next reset],
  [\$60 (96)], [INFO: C, 1, kept on, held off, on now, screen choices],
  [\$68 + choices], [keep the screen choices (1 48X12, 2 color, 4 32X28)],
  [parts], [1 RAM \$2000, 2 RAM \$4000, 4 RAM \$6000, 8 floppy])

#ttable(columns: (1.6in, 1fr),
  [FujiBus], [],
  [head], [device, command, length (2), checksum, descriptor],
  [descriptor], [0 none; 1-4 one-byte; 5 one two-byte; 6 two; 7 one four-byte],
  [checksum], [sum of every byte, checksum as 0, 255 off when over 255],
  [SLIP], [\$C0 each end; \$C0 inside as \$DB \$DC; \$DB as \$DB \$DD],
  [reply], [\$06 ACK or \$15 NAK; data after the six-byte head],
  [devices], [\$70 FujiNet, \$71-\$78 N1:-N8:, \$45 clock, \$31-\$38 disks, \$40 printer])

#ttable(columns: (1.6in, 1fr),
  [Rules], [],
  [one read], [the pipe only with LDA, BIT and STA absolute],
  [BASIC], [FLUSH, send all, then read: a POKE's stray read takes a waiting byte],
  [C], [clrscr() first; "\\r\\n" for a new line; fujinet-lib for the pipe])

#section("G", "Index", head: false)
#index-page()
