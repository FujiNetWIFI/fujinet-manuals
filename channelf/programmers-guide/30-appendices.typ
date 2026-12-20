#import "lib.typ": *

#chapter("Appendix A: The Mailbox at a Glance", cols: 2, span: 1, label: <apx-a>)[
#ftable(columns: (24%, 1fr),
  [Address], [Is],
  [\$F800-\$FBFF], [the reply, up to 1K],
  [\$FC00], [ACKSEQ: the last request answered],
  [\$FC01], [bit 0 the link is up, bit 1 busy],
  [\$FC02], [the last request's mailbox error (below)],
  [\$FC03], [\$06 ACK, \$15 NAK],
  [\$FC04-\$FC05], [the reply's length, low first],
  [\$FC06], [boot state: 0 idle, 1 receiving, 2 ready, \$80 failed],
  [\$FC07], [boot progress, 0-100],
  [\$FC08], [boot error (below)],
  [\$FC09-\$FC0A], [#hx("FN")],
  [\$FC0B], [protocol version, 2],
  [\$FC0E-\$FC0F], [the 60 Hz tick, low first: read high, low, high, and again if the highs
    differ],
  [\$FD00+n], [a store sets register n (below)],
  [\$FD80+n], [a store selects page n at \$4800],
  [\$FDFE], [a store swaps in the staged program (after BOOTLOCK)],
  [\$FF00-\$FFFF], [a store adds a byte to the request],
)

#ftable(columns: (16%, 1fr),
  [Register], [Is],
  [\$00], [device], [\$01], [command], [\$02], [NPARAM],
  [\$05], [any value: the request's bytes start again],
  [\$06], [which slice of the reply \$F800 shows: always 0 here, the reply is one slice],
  [\$10], [SEQ: sends the request],
  [\$11], [\$B5: arms the staged program for the swap (BOOTLOCK)],
  [\$12, \$13], [\$B5 to \$12, then \$4A to \$13: the cartridge chip restarts into its BOOTSEL
    loader],
)

#ftable(columns: (16%, 1fr),
  [\$FC02], [Mailbox error],
  [0], [none: the FujiNet answered],
  [1], [no link to the FujiNet],
  [2], [the FujiNet did not answer in time, or not all of it],
  [3], [the answer was damaged],
  [4], [the request or the answer was too big for the cartridge's buffers],
)

#ftable(columns: (16%, 1fr),
  [\$FC08], [Boot error],
  [1], [the image is too big: over 16K and not 16K and whole pages],
  [2], [it arrived cut short],
  [3], [it has pages but no #hx("FUJI") claim, so they could never be selected],
  [4], [the only place it fits is the one being served from],
)
#ix("mailbox", sub: "at a glance")
]

#chapter("Appendix B: The Library", cols: 1, span: 1, label: <apx-b>)[
Every routine in #hx("listings/booklib.inc"), from its own comment. "Clobbers" lists what it
spoils; a register not named is left alone. The macros are in #hx("bookdefs.inc").
#ix("library", sub: "routines")

#columns(2, gutter: gutter)[
  #libref(L("booklib.inc"))
]
]

#chapter("Appendix C: The BIOS", cols: 2, span: 1, label: <apx-c>)[
The console's BIOS, in its 2K at \$0000, starts the cartridge and offers a few routines a
program can use. The library uses three.
#ix("BIOS")

#ftable(columns: (16%, 1fr),
  [Address], [Does],
  [\$00D0], [clears the screen to the value in r3’s bits 7-6, columns 125 and 126 (the
    palettes) included],
  [\$0107], [pushes K, a saved return address, onto the BIOS's stack in r40-r58; r59 is the
    stack's pointer. Spoils r7 and the ISAR],
  [\$011E], [pops K back],
)

#sect("How the BIOS starts a cartridge")
At power-on and at RESET the BIOS sets up the console, clears the scratchpad, sets r59 to 40
(the empty stack), and reads \$0800. If it holds \$55, the BIOS jumps to \$0802; the byte at
\$0801 is skipped. Otherwise it runs its own games.
]

#chapter("Appendix D: The F8 Instructions in This Guide", cols: 1, span: 1, label: <apx-d>)[
The instructions every program, example and routine in this guide uses, and no others: the
list is made from the guide's own sources by #hx("tools/f8table.py"), the operand forms from
MAME's F8 disassembler, and what each does checked against MAME's F8, which ran them all. The
flags are OVF, ZERO, CARRY and SIGN; SIGN is set for a result whose bit 7 is 0. In the forms,
#hx("r") is r0 to r11, or #hx("S"), #hx("I"), #hx("D") for the register the ISAR points at
(left alone, stepped up after, stepped down after).
#ix("F8", sub: "instructions")

#columns(2, gutter: gutter)[
  #ftable(columns: (14%, 26%, 1fr), size: 7.8pt,
    [Name], [Forms], [Does],
    ..json("/programmers-guide/f8table.json").map(r => (
      text(font: f-code, size: 7.8pt, weight: 700, r.mn),
      text(font: f-code, size: 7.4pt, r.forms.join(linebreak())),
      r.does)).flatten())
]
]

#chapter("Appendix E: Findings", cols: 2, span: 1, label: <apx-e>)[
Writing and running this guide's programs and its 118 examples, and the Owner's Manual's
screens, turned these up. They are listed for the people who can fix them; where the guide
works round one, it says so. The evidence for each, logs and bytes, is in
#hx("programmers-guide/FINDINGS.md") and #hx("owners-manual/FINDINGS.md").
#ix("findings")

#sect("In the FujiNet's firmware")
/ F1: A request with fewer parameters than its command reads stops fujinet-pc: the
  parameter is read with #hx("at()"), which throws, and nothing catches it. Every request
  after it fails with no link. Seen for MOUNT_HOST with none; most commands are exposed.
  Always send every parameter a card lists.
/ F2: The modem's replies go to the RS-232 port raw, not as FujiBus packets, so a cartridge
  never gets an answer from any of the ten modem commands; each ends after 5 seconds with
  error 2, although the FujiNet does the work.
/ F3: WRITE_DEVICE_SLOTS keeps each slot's host and mode, but not its file name.
/ F4: The RS-232 build's own handlers for STATUS, RESET and SET_SSID are never reached:
  STATUS always answers four zeros, RESET restarts without an ACK, SET_SSID takes no
  parameter.
/ F5: A NAK never carries data, though some commands try to send it with one.
/ F6: GET_HOST_PREFIX sends 256 bytes of a buffer filled only up to the prefix's NUL;
  PRINTER_STATUS's second byte is never set on RS-232.
/ F7: GET_REMOTE ends its text with \$9B, the Atari's end of line, on every machine.
/ F8: A UDP channel listens on the port it sends to, so it cannot open when that port is in
  use where the FujiNet runs.
/ F9: Raw disk images always have 512-byte sectors, too big for the cartridge's 320-byte
  request; the guide's disk examples use IMD images, with 128.
/ F10: MODEM_LISTEN with port 0 answers twice.
/ F11: TNFS lock and unlock are a CHMOD, which some servers ignore; the FujiNet then retries
  for about 13 seconds.
/ F12: On RS-232 the clock's command \$54 reads the time rather than setting the zone.
/ F13: Base64 encoding adds a line feed every 72 characters and at the end.

#sect("On the Channel F cartridge")
/ C1: The cartridge waits 5 seconds for most commands; some take longer, and when it gives
  up, the FujiNet is still busy and the next requests are lost. Fetch a document with
  NET_STATUS (90 seconds) before NET_PARSE (5).
/ C2: There is no FujiNet firmware for the Channel F board in FujiNet's releases yet, and the
  board's FujiNet cannot yet update the cartridge chip (firmware issue 2534).

#sect("In CONFIG")
/ U1: Renaming a host empties the other host slots: CONFIG sends the host table through its
  routine for sending a path, which stops at the first NUL.
/ U2: CONFIG's footers call button 3 MODE and button 2 HOLD, as MAME names them; the
  console's BIOS, and its panel, have them the other way round.
/ U3: CONFIG's font draws small a and m alike, and small g and o.
/ U4: The FujiNet's information is shown only from a folder, not from the host list.
/ U5: On the keyboard the knob moves only up and down; buttons 1 and 2 move left and right.
/ U6: CONFIG's library says a path must be padded to 256 bytes; at this firmware a short one
  works. The guide pads anyway.
/ U7: All seven Channel F network games read the buttons as CONFIG does (U2), and none has a
  way back to CONFIG but turning the console off and on.

#sect("In MAME")
/ M1: MAME's names for the console's buttons 2 and 3 are swapped (U2).
/ M2: MAME's FujiNet cartridge answers a request inside the store that sends it, so a
  progress bar goes from empty to full at once and the tick stands still across a request.
]

#chapter("Index", cols: 4, span: 1, label: <index>)[
#index-page()
#end-mark()
]
