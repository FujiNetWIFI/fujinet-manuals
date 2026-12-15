// ============================================================
// PROGRAMMER'S MANUAL FOR FUJINET — TRS-80 MODEL I NETWORK ADAPTER
// Preliminary edition, December 2026
//
// In the house style of Radio Shack's 1977 "User's Manual for
// Level 1" (26-2101): see ../common/lien.typ. Like that book it
// teaches by doing: BASIC first, then Z80 assembly, then C.
//
// Every program printed here is read from listings/ at typeset
// time, and every one of them passed its scenario in the MAME
// trs80fn rig (listings/README.md, `make -C listings check`).
// Every screen is video RAM captured in the same rig. Facts not
// seen in the rig come from the sources:
//   fujinet-firmware  pico/trs80m1 (the card), pico/common
//                     (the pipe), lib/bus/FujiBusPacket,
//                     lib/device/rs232 (what answers)
//   fujinet-lib       main (bus/trs80m1)
// listings/FINDINGS.md is the record of what the rig turned up.
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "/common/lien.typ": *

#let L(p) = "/programmers-manual/listings/" + p
#let S(name) = "/programmers-manual/screens/" + name + ".bin"
#let scr(name, ..args) = m1screen(S(name), ..args)
#let A(path, ..args) = art("/images/" + path, ..args)
#let asm(src) = code(src)
#let asmx(file, from, to: none) = code(excerpt(L(file), from, to: to))
#let cx(file, from, to: none) = code(excerpt(L(file), from, to: to))
#let hx(s) = text(font: f-mono, size: 0.88em, s)

#show: lien.with(title: "Programmer's Manual for FujiNet: TRS-80 Model I Network Adapter (Preliminary)")

// ---------------------------------------------------------------
// COVER
// ---------------------------------------------------------------
#cover(("PROGRAMMER'S", "MANUAL FOR", "FUJINET"), "TRS-80",
  ("MODEL I", "NETWORK", "ADAPTER"),
  logo: "/images/fujinet-logo-gray.png",
  art: "/images/cover-m1.png",
  corner: [PRELIMINARY \ EDITION],
  foot: "Preliminary edition · FujiNet is not affiliated with Tandy Corporation or Radio Shack")

// ---------------------------------------------------------------
// ABOUT THIS EDITION
// ---------------------------------------------------------------
#{
  bar-on.update(false)
  folio-on.update(false)
  pagebreak()
}
#v(0.5in)
#align(center, block(width: 7.2in, stroke: 6pt + ink, inset: 5pt,
  block(width: 100%, stroke: 1.2pt + ink, inset: (x: 0.45in, y: 0.35in), {
    align(center, text(font: f-sans, weight: 700, size: 15pt, tracking: 1pt,
      "ABOUT THIS PRELIMINARY EDITION"))
    v(0.15in)
    set text(size: 9.6pt)
    set par(justify: true, leading: 0.55em)
    [This Manual is for people who want to write programs for the FujiNet card on the TRS-80
    Model I: in Level II BASIC, in Z80 assembly language, and in C.

    *No Revision 0 card has been built yet.* Every program in this Manual was typed in, or
    assembled, or compiled, and run against the card's real firmware in an emulator: MAME's
    Model I with the card's own bus code grafted in, talking to the FujiNet's own firmware
    built for a PC. Every screen in it was captured there. The programs are printed from
    the very files that ran, so a listing here cannot have drifted from one that works.

    What has not been tried is a real card on a real Model I. Where timing matters (and on a
    1.77 MHz Model I it often does), a real machine may behave a little differently.

    This edition also found some things in the firmware that aren't finished. They are
    named where you'll meet them, and collected in Appendix B, so that someone can fix them.
    When that happens, this Manual will be wrong in those places, and a new edition is owed.]
    v(0.12in)
    align(center, text(font: f-sans, weight: 700, size: 10pt, tracking: 0.8pt,
      "IMPORTANT NOTICE"))
    v(0.04in)
    [TRS-80, Radio Shack and Tandy are trademarks of Tandy Corporation, or of its
    successors. FujiNet is not affiliated with, sponsored by, or endorsed by Tandy
    Corporation or Radio Shack. This Manual's look is a tribute to Radio Shack's 1977
    _User's Manual for Level 1_ (26-2101) by Dr. David A. Lien.]
  })))

// imprint
#pagebreak()
#v(1fr)
#block(width: 3.3in, text(size: 7.6pt, {
  set par(leading: 0.5em)
  [PRELIMINARY EDITION — DECEMBER 2026 \
  For the FujiNet TRS-80 Model I card, Revision 0

  Firmware described: fujinet-firmware master 7bcc170ac (December 13, 2026), with the card's
  bus controller (pico/trs80m1). fujinet-lib: its main branch, which has the trs80m1 target
  (release 5.1.1 does not). z88dk v25085. The programs were proven in MAME's trs80fn, a stock
  1.774 MHz Model I with the Level II ROM.

  Copyright © 2026 the FujiNet project. This Manual is free documentation: you may
  redistribute it and modify it under the terms of the GNU General Public License, version
  3, like the rest of the fujinet-manuals collection. The programs in it may be used freely
  in your own.

  The screen characters are Kreative Korp's _Another Man's Treasure_, the Model I's own
  character set, used under its free license.]
}))
#v(0.3in)

// ---------------------------------------------------------------
// CONTENTS
// ---------------------------------------------------------------
#{
  bar-on.update(false)
  folio-on.update(true)
  pagebreak()
}
#contents()

// ---------------------------------------------------------------
// THIS MANUAL AND YOU
// ---------------------------------------------------------------
#front-head("This Manual and You", bar: true)
#A("m1-keyboard.png", caption: "Let's get going!", width: 2.9in)

This Manual has been written for the person who already knows a little programming on the
TRS-80 (a few lines of BASIC will do) and wants to make the FujiNet card do things.

The Manual is organized in three parts, like the Model I's own first manual:

+ *Part A: Twelve Chapters.* Chapters 1 to 6 use nothing but Level II BASIC: finding the
  card, talking to it, packets, the modem, a web page. Chapters 7 to 9 do the same and more
  in Z80 assembly language, with a little library you can use in your own programs.
  Chapters 10 and 11 use C, with the FujiNet's own C library. Chapter 12 is about the disk
  controller and interrupts, for people who write DOSes and games.

  At the end of each Chapter are some *Exercises*, to give you a chance to try out your
  knowledge ON YOUR OWN, and a box called *Learned in Chapter N*.
+ *Part B: Sample Answers* to the Exercises.
+ *Part C: Programs*: every program in the book, complete.

The *Appendix* has the FujiBus command reference, the list of unfinished things found in
the firmware, the ports and memory map, and a summary.

You should have the _Owner's Manual for FujiNet_ at hand: it shows how to cable the card,
use CONFIG, and boot a DOS. This Manual starts where that one stops.

#note(dy: 1.0in)[Have you noticed that we use Ø for the number zero in program lines? The
Video Display does it this way, so we do the same, just as the Model I's own manual did.]

So, on you go. Type the programs in, run them, change them, break them. That's how it's
done.

// ===============================================================
// PART A
// ===============================================================
#{
  bar-on.update(false)
  pagebreak()
}
#[#toc-mark("part", none, "Part A: Chapters")]
#v(2.2in)
#align(center, text(font: f-head, weight: 700, size: 34pt, "Part A"))
#align(center, text(font: f-head, weight: 700, size: 18pt, "Twelve Chapters"))

// ---------------------------------------------------------------
// CHAPTER 1 — HELLO, FUJINET
// ---------------------------------------------------------------
#chapter(1, "Hello, FujiNet: getting to BASIC, and the map")
#sect[Getting to BASIC]

When you switch the Model I on with the FujiNet plugged in, it boots the FujiNet's CONFIG
program from drive 0. That's what you want most days, but not today. Today we want Level II
BASIC.

Hold #BREAK while you switch the Computer on (or while you press RESET). The Level II ROM
skips the disk and asks the old familiar question:

#scr("basic-ready", rows: (0, 4), width: 4.0in, float: false,
  caption: [Level II BASIC, with the FujiNet card plugged in.], label: <fig-basic>)

Just press #ENTER, and BASIC takes all the memory there is. Now type

#typed("PRINT MEM")

On a 16K Model I with the FujiNet's memory switched on, the answer is *48340*: 16K of your
own, plus the FujiNet's 32K at addresses 8000H to FFFFH. With the FujiNet's memory switched
off it is *15572*.

#note(dy: -0.6in)[Hold #BREAK only a moment. Hold it too long and BASIC reads it as #BREAK
at MEMORY SIZE? too, and asks again. No harm done: just answer again.]

#sect[Where Everything Is]

The FujiNet card answers the Computer at these places:

#sumtable(columns: (1.4in, 1fr, 0.75in),
  [Where], [What], [Block],
  [8000H–FFFFH], [32K of memory], [RAM],
  [37E0H–37E3H], [the interrupt latch (read) and drive select (write)], [EI],
  [37E8H–37EBH], [the printer port], [EI],
  [37ECH–37EFH], [the FD1771 disk controller], [EI],
  [ports 232–235 (E8H–EBH)], [the RS-232 board, answered by the FujiNet's modem], [RS-232],
  [ports 208–210 (D0H–D2H)], [the *pipe*: the FujiNet's own command port], [always])

The first four are the places a Radio Shack Expansion Interface used, so old programs and
DOSes find what they expect. The RS-232 board is where Radio Shack's RS-232 board sat. The
*pipe* is new: it's how a program talks to the FujiNet itself. Most of this Manual is about
the pipe.

#note[A *block* can be switched off: with a switch on the card, or from CONFIG, or from your
program (Chapter 3). The pipe can't: it always answers.]

#sect[Is Anybody There?]

Let's say hello. Type

#typed("PRINT INP(209)")

The Computer should answer *44*. Port 209 is the pipe's *status* port, and 44 is how the
FujiNet card signs its name. On a Model I with no card there, nothing answers port 209, and
INP gives 255.

Congratulations. You have just talked to the FujiNet.

#exercise("1-1")[Write a one-line program that prints YES if the FujiNet card is there and
NO if it isn't. (Hint: look at Chapter 2 first if you like, to see which bits are the
signature.)]
#exercise("1-2", lines: 2)[What does #tt("PRINT MEM") say on a 16K Model I when the
FujiNet's RAM switch is closed?]

#learned(1, (
  ("Statements", ([PRINT INP(209)], [PRINT MEM])),
  ("Keys", ([#BREAK at power-on: BASIC], [#ENTER at MEMORY SIZE?])),
  ("Miscellaneous", ([8000H–FFFFH: 32K], [the pipe: ports 208–210], [44: the signature])),
))

// ---------------------------------------------------------------
// CHAPTER 2 — THE PIPE
// ---------------------------------------------------------------
#chapter(2, "The Pipe: ports 208, 209 and 210")
#sect[Three Ports]

The pipe is three ports, side by side:

#sumtable(columns: (1.1in, 1fr, 1fr),
  [Port], [INP], [OUT],
  [208 (D0H)], [the next byte from the FujiNet; if there's none, the last one again], [a byte to the FujiNet],
  [209 (D1H)], [*status*], [*control*],
  [210 (D2H)], [*tick*: a counter that goes up by one every millisecond], [nothing])

#note[Port 211 (D3H) belongs to the pipe too, but nothing answers there yet.]

The *status* port packs three things into one byte:

#sumtable(columns: (0.9in, 1fr),
  [Bit], [Means],
  [7 (128)], [a byte is waiting at port 208],
  [6–1], [always 010110: the card's signature, 44 when the other bits are 0],
  [0 (1)], [hold off: the card's buffer toward the FujiNet is nearly full])

So a program that wants to know whether the card is there masks off bits 7 and 0 (AND 126)
and looks for 44. A program that wants a byte waits until the status is 128 or more, then
reads port 208.

The *tick* port counts milliseconds, from 0 to 255 and round again. It's the only clock a
program can count on with interrupts off, and the reason a program's timeouts mean the same
on a stock Model I as on one with a speed-up kit.

The *control* port takes commands for the card itself. 8 empties the pipe both ways (a fresh
start); 96 asks the card about itself; the rest are in Chapter 3.

#sect[A Program That Looks]

Here is a program that uses all three. Type it in carefully, then RUN it:

#basfile(L("basic/probe.bas"))

#scr("probe", caption: [PROBE at work.], label: <fig-probe>,
  side: [Your millisecond numbers will be different: they depend on when you pressed
  #ENTER, and BASIC takes several milliseconds for each INP.])

Line 20 reads the status and line 30 checks the signature. Line 60 reads the tick five times
with a little delay between. Line 70 sends 96 to the control port, which asks the card to put
five bytes in the pipe; lines 80 and 90 wait for each and read it. The first two are the
letters M and 1 (Model I); the fifth says what the card has switched on: 1 for its memory, 2
for its Expansion Interface, 4 for its RS-232 board, added up. 7 means all three.

#exercise("2-1", lines: 4)[Write a few lines that wait until the tick has gone up by 100 (a
tenth of a second). Remember that it goes round from 255 to 0.]
#exercise("2-2", lines: 2)[The status port says 172. What does that tell you?]

#learned(2, (
  ("Ports", ([208: data], [209: status / control], [210: tick])),
  ("Statements", ([INP], [OUT], [AND])),
  ("Miscellaneous", ([128: a byte waits], [44: the signature], [OUT 209,8: flush], [OUT 209,96: the card's info])),
))

// ---------------------------------------------------------------
// CHAPTER 3 — THE CARD'S OWN COMMANDS
// ---------------------------------------------------------------
#chapter(3, "The Card's Own Commands")
#sect[On, Off, and Who Are You]

The control port, 209, takes commands for the FujiNet card itself, not for the FujiNet
behind it:

#sumtable(columns: (1.1in, 1fr),
  [OUT 209,], [Does],
  [8], [empties the pipe in both directions],
  [64 + _blocks_], [switches those blocks *on*, now and at every start after],
  [80 + _blocks_], [switches those blocks *off*, from the next reset on],
  [96], [puts the card's five info bytes in the pipe])

_Blocks_ is 1 for the card's memory, 2 for its Expansion Interface (disks, printer port,
heartbeat), 4 for its RS-232 board, added together. The card keeps what you set in its own
flash memory, so it's still there tomorrow.

#note[Off waits for the next reset on purpose: a program can't pull the memory it is running
in out from under itself.]

The five info bytes are:

#sumtable(columns: (0.9in, 1fr),
  [Byte], [Is],
  [1, 2], [77 and 49: the letters M and 1],
  [3], [the blocks saved (what the next start will switch on)],
  [4], [the blocks forced off by the switches on the card],
  [5], [the blocks switched on right now])

CONFIG's card settings screen (#key("K")) is nothing more than these commands with a menu.

#sect[Getting the Disks Back]

Here's a trick worth knowing. If the Expansion Interface block has been switched off, the
Computer starts with no disks, and so no CONFIG either: just MEMORY SIZE?. The pipe still
answers, so BASIC can switch it back on:

#typed("OUT 209,66")

That's 64 (on) plus 2 (the Expansion Interface). Now press RESET, or switch the Computer off
and on: it finds its disks, and CONFIG comes back.

#scr("out-209", rows: (0, 6), width: 4.0in, float: false,
  caption: [The disks switched back on from BASIC.], label: <fig-out209>)

#exercise("3-1", lines: 2)[Write the OUT statement that switches the card's memory off from the
next reset.]
#exercise("3-2", lines: 2)[With the RS-232 switch on the card closed and everything else on,
what are the five info bytes?]

#learned(3, (
  ("Statements", ([OUT 209,64+b], [OUT 209,80+b], [OUT 209,96])),
  ("Blocks", ([1: memory], [2: Expansion Interface], [4: RS-232 board])),
  ("Miscellaneous", ([on: at once], [off: at the next reset], [kept in the card's flash])),
))

// ---------------------------------------------------------------
// CHAPTER 4 — PACKETS
// ---------------------------------------------------------------
#chapter(4, "Talking in Packets: FujiBus")
#sect[What a Packet Looks Like]

To ask the FujiNet itself for something (the time, a web page, the list of disks) a program
sends it a *packet* through the pipe, and gets a packet back. The packets are called
*FujiBus*, and every FujiNet that talks over a serial line speaks it.

A packet is a six-byte header, then any *parameters*, then any *data*:

#sumtable(columns: (0.75in, 1fr),
  [Byte], [Is],
  [0], [the *device* the packet is for: 70H the FujiNet itself, 71H–78H the network devices N1: to N8:, 45H the clock, 31H–38H the disks, 40H the printer, 50H the modem],
  [1], [the *command*],
  [2, 3], [the length of the whole packet, header and all: low byte first],
  [4], [the *checksum*],
  [5], [the *descriptor*: what parameters follow])

The descriptor's low three bits say what follows the header: 0 nothing, 1 to 4 that many
one-byte parameters, 5 one two-byte parameter, 6 two of them, 7 one four-byte parameter.
Two-byte and four-byte numbers go low byte first, the Z80's own order.

#note[Bit 7 of a descriptor means another descriptor byte follows, for packets with mixed
parameters. You won't need it in this book.]

The *checksum* adds up every byte of the packet, counting the checksum itself as 0, and
whenever the sum goes over 255, takes 255 off. (Programmers call that "folding the carry
back in.")

#sect[Wrapping It Up]

Before it goes into the pipe, the packet is wrapped so the FujiNet can tell where it starts
and ends. The wrapping is called *SLIP*:

- a 192 (C0H) goes before the packet and another after it;
- a 192 inside the packet is sent as 219, 220 (DBH DCH);
- a 219 inside the packet is sent as 219, 221 (DBH DDH).

The reply comes back wrapped the same way. Its device is the one you asked, its command is 6
(ACK) if all went well or 21 (NAK) if not, its descriptor is 0, and what you asked for comes
after the header as its data.

#sect[A Packet in BASIC]

BASIC is slow, but it can do all of this. Here's a program that asks the FujiNet's clock
(device 69, 45H) for the time, with its command 73 (49H), which needs no parameters:

#basfile(L("basic/fujibus.bas"))

#scr("fujibus", rows: (13, 16), width: 4.0in, float: false,
  caption: [The FujiNet says what time it is.], label: <fig-fujibus>)

Line 30 is the packet's six bytes: device 69, command 73, length 6 (then 0, the length's high
byte), the checksum (0 for now) and descriptor 0. Lines 40 and 50 work out the checksum.
Line 60 empties the pipe and sends the first 192; line 70 sends the six bytes, wrapped by the
subroutine at 300, and the last 192. Lines 80 to 120 wait for the reply's first 192 and
collect bytes until the second one, unwrapping as they go. Byte 1 of the reply should be 6,
ACK; the time is in the data, from byte 6 on.

#note[The bytes that went over the wire, caught in the emulator:

#hx("> C0 45 49 06 00 94 00 C0")

#hx("< C0 45 06 1F 00 37 00 ...")

#hx("94") is the checksum: 69 + 73 + 6 = 148.]

#exercise("4-1", lines: 3)[Work out the checksum of a packet for the FujiNet itself (device
112, 70H) with command 244 (F4H, read the host slots), no parameters.]
#exercise("4-2", lines: 2)[A byte in your packet is 192. What do you send instead?]

#learned(4, (
  ("Packet", ([device], [command], [length], [checksum], [descriptor])),
  ("Wrapping", ([192 at each end], [192 → 219 220], [219 → 219 221])),
  ("Miscellaneous", ([ACK 6], [NAK 21], [low byte first])),
))

// ---------------------------------------------------------------
// CHAPTER 5 — THE MODEM
// ---------------------------------------------------------------
#chapter(5, "The Modem from BASIC")
#sect[The RS-232 Board]

The FujiNet card answers where Radio Shack's RS-232 board did, at ports 232 to 235, and the
FujiNet behind it plays a modem: one that dials Internet addresses, not telephone numbers.

#sumtable(columns: (1.1in, 1fr, 1fr),
  [Port], [INP], [OUT],
  [232 (E8H)], [modem status: always 224 (all ready)], [resets the board],
  [233 (E9H)], [the board's switches: 111 (8 bits, no parity, 1 stop)], [baud rate: 238 is 9600 both ways],
  [234 (EAH)], [status: 128 a byte has come; 64 ready to send], [control: 108 is 8 bits, no parity],
  [235 (EBH)], [the byte that came], [a byte to send])

#note[The card hands received bytes on at the baud rate you set: 9600 baud is about a
character a millisecond.]

You talk to the modem with *AT commands*. Two are all you need: #tt("ATNET0"), which turns
off the telnet talk the modem does by default, and #tt("ATDT") with a host name and a port.

#sect[Four Things to Know]

The FujiNet's modem on the Model I is unfinished, and a BASIC program has to work around it:

+ *It takes a burst of characters as one whole command.* The card passes characters to the
  FujiNet when 5 milliseconds go by with nothing more. BASIC can't send characters that fast,
  so #tt("ATDT...") sent from BASIC arrives as one-letter commands, and nothing happens. The
  cure is a 24-byte machine-language routine that sends a whole string at once.
+ *It never answers a command.* No OK, no CONNECT. A program sends a command, waits a moment,
  and carries on.
+ *#tt("+++") doesn't work*, so there's no hanging up. RESET will do.
+ *It holds only 256 characters* that come in at once. More than that, and the rest are lost.

#sect[A Terminal]

Here's a terminal program. It POKEs the little sending routine in at the top of a 16K
machine's memory, 32512 (7F00H), so answer MEMORY SIZE? with *32511* before you type it in.

#basfile(L("basic/term.bas"))

#scr("term", rows: (10, 16), width: 4.0in, float: false,
  caption: [TERM, talking to a computer that sends everything back.], label: <fig-term>)

Line 20 POKEs the routine in from the DATA lines, and line 30 tells USR where it is (Level II
keeps that at 16526 and 16527). Line 40 sets the board up: reset, 9600 baud, 8 bits.

#note[INPUT stops at a colon, which is why TERM asks for the host and the port separately.]

Lines 60 and 70 send #tt("ATNET0") and the dial command through the routine (the subroutine at
300 calls it, then waits a moment). From line 90 on, every key you press goes straight out,
and everything that comes in is printed.

The machine-language routine is in Part C, with what each of its bytes does.

#exercise("5-1", lines: 2)[Change TERM so it always dials BBS.EXAMPLE.ORG, port 23, without
asking.]
#exercise("5-2", lines: 3)[Why can't TERM send #tt("ATDT...") with
#tt("OUT 235,ASC(MID$(A$,I,1))") in a FOR loop?]

#learned(5, (
  ("Ports", ([232: reset], [233: baud], [234: status], [235: data])),
  ("Commands", ([ATNET0], [ATDT host:port])),
  ("Miscellaneous", ([USR(VARPTR(A\$))], [MEMORY SIZE? 32511], [no OK, no hang-up], [256 at a time])),
))

// ---------------------------------------------------------------
// CHAPTER 6 — A WEB PAGE
// ---------------------------------------------------------------
#chapter(6, "A Web Page from BASIC")
#sect[Speaking HTTP]

A web server is just a computer on port 80 that waits for a few lines of text and answers with
a page. With the modem we can be the web browser. After dialling, send

#bas("GET /PAGE.TXT HTTP/1.0", "HOST: THE.SERVER.NAME", "")

with a carriage return and line feed after each line, and an empty line at the end. The server
sends back a few lines about the page, an empty line, the page itself, and hangs up.

#sect[WEBGET]

Answer MEMORY SIZE? with 32511 again, and type:

#basfile(L("basic/webget.bas"))

#scr("webget", rows: (3, 16), width: 4.0in, float: false,
  caption: [WEBGET reads a page.], label: <fig-webget>,
  side: [NO CARRIER is the modem telling us the server hung up. It's the only thing the modem
  ever says.])

WEBGET is TERM with the typing taken out and a GET put in. Line 90 waits about a second and a
half for the connection, since the modem won't say when it's made. Line 100 sends the request
in one burst. Lines 120 to 140 print whatever comes, until nothing has come for a while.

#caution[Remember the modem's 256 characters. A page longer than that, headers included, is
cut short. The page here is small on purpose.]

#exercise("6-1", lines: 2)[Which line sends the empty line that ends the request?]
#exercise("6-2", lines: 2)[A page is 1000 characters long. About how much of it will WEBGET
show?]

#learned(6, (
  ("HTTP", ([GET /page HTTP/1.0], [HOST:], [empty line])),
  ("Statements", ([CHR\$(13)], [CHR\$(10)], [CLEAR 300])),
  ("Miscellaneous", ([NO CARRIER], [256 at a time])),
))

// ---------------------------------------------------------------
// CHAPTER 7 — ASSEMBLY LANGUAGE
// ---------------------------------------------------------------
#chapter(7, "Assembly Language: the pipe in Z80")
#sect[Tools]

BASIC was a fine way to meet the FujiNet, but a real program wants speed. From here on we write
Z80 assembly language, assembled on a modern computer with z88dk's assembler:

#code("z88dk-z80asm -b -o NETCAT.bin netcat.asm")

The programs start at 5200H, where LDOS keeps its programs, so one binary does for both ways
of running it. The firmware's #hx("mkjv1.py") tool makes either:

- *a boot disk*: put it in drive slot 1, switch on, and it runs with no DOS at all;
- *a /CMD file*, to run under LDOS or another DOS.

#code("mkjv1.py boot boot.bin NETCAT.bin netcat.dsk --tracks 35\nmkjv1.py cmd NETCAT.bin NETCAT.CMD")

#note[#hx("boot.bin") is the card's own boot sector, from the firmware's
#hx("pico/trs80m1/client/boot.asm"): it loads a program from track 1 on and jumps to it.]

#sect[Three Rules]

+ *Put DI first.* The Level II ROM's interrupt routine at 4012H is just EI and RET, and the
  card's interrupt line stays on until it's dealt with. With interrupts on, the Computer would
  do nothing else.
+ *Use the ROM for the screen and keys.* The routines at 0033H (display a character), 002BH
  (scan the keyboard) and 0040H (read a line) work booted from slot 1 as well as under a DOS.
+ *Go home by 402DH.* Under a DOS, a JP 402DH goes back to it. Booted alone there's nothing to
  go back to, so our programs say PRESS RESET and stop.

#sect[The Pipe Library]

Here is the heart of FNPIPE.ASM, the pipe routines all our programs use. First, is the card
there?

#asmx("asm/fnpipe.asm", "PINIT:", to: "PFLUSH:")

And a byte from the FujiNet, waiting up to DE milliseconds by the tick:

#asmx("asm/fnpipe.asm", "PGET:", to: "PWAIT:")

#note[PSPEND, in Part C, counts the milliseconds the tick has moved since last time, so the
wait works whatever the Computer's speed.]

PPUT sends a byte, giving the card a few hundred tries if it says hold off. PFLUSH sends 8 to
the control port. That's all there is to the pipe.

#exercise("7-1", lines: 3)[Write the three lines that wait half a second for a byte from the
FujiNet and jump to NONE if none comes.]
#exercise("7-2", lines: 2)[Why do our programs count the tick and not loop a fixed number of
times?]

#learned(7, (
  ("Tools", ([z88dk-z80asm], [mkjv1.py boot], [mkjv1.py cmd])),
  ("Routines", ([PINIT], [PFLUSH], [PPUT], [PGET], [PWAIT])),
  ("Miscellaneous", ([ORG 5200H], [DI first], [JP 402DH])),
))

// ---------------------------------------------------------------
// CHAPTER 8 — PACKETS IN ASSEMBLY
// ---------------------------------------------------------------
#chapter(8, "Packets in Assembly: what the FujiNet knows")
#sect[The FujiBus Library]

FUJIBUS.ASM builds packets, wraps them, sends them and unwraps the reply. You use it like this:

#sumtable(columns: (1in, 1fr),
  [Routine], [Does],
  [FBNEW], [starts a packet: A the device, C the command, B the descriptor],
  [FBBYTE], [adds the byte in A],
  [FBWORD], [adds HL, low byte first],
  [FBSTR], [adds the 0-ended string at HL],
  [FBCALL], [sends it and waits for the reply; carry set if none came (after three tries); Z for ACK, with HL at the reply's data and BC its length])

The checksum and the wrapping are done for you. Here's the checksum, the same sum the BASIC
program did:

#asmx("asm/fujibus.asm", "; The checksum of BC", to: "FBCALL:")

#sect[FUJIINFO]

FUJIINFO asks the FujiNet three questions, none with parameters, and shows the answers:

#sumtable(columns: (0.5in, 2.45in, 1fr),
  [Code], [Command], [Replies],
  [C4H], [`GET_ADAPTERCONFIG_EXTENDED`], [240 bytes: the network, the addresses as text, the firmware version],
  [F4H], [`READ_HOST_SLOTS`], [8 × 32 bytes, each a 0-ended host name],
  [F2H], [`READ_DEVICE_SLOTS`], [8 × 38 bytes: host slot, mode, file name])

#scr("fujiinfo", caption: [FUJIINFO, booted from slot 1.], label: <fig-fujiinfo>,
  side: [The drive slots show FUJIINFO.DSK in slot 1: the program's own boot disk.])

Asking is three lines each:

#asmx("asm/fujiinfo.asm", "; FujiNet command C", to: "NOTHING:")

The adapter configuration is a fixed layout. These are the fields a program most often wants:

#sumtable(columns: (1.6in, 0.8in, 0.7in),
  [Field], [Offset], [Bytes],
  [network name], [0], [33],
  [host name], [33], [64],
  [firmware version], [125], [15],
  [IP address, as text], [140], [16],
  [MAC address, as text], [204], [18])

#exercise("8-1", lines: 4)[Write the lines that ask the FujiNet (70H) to read the host slots
(F4H).]
#exercise("8-2", lines: 2)[In a drive slot's 38 bytes, the second byte is 65. What does that
mean?]

#learned(8, (
  ("Routines", ([FBNEW], [FBBYTE], [FBWORD], [FBSTR], [FBCALL])),
  ("Commands", ([C4H adapter config], [F4H host slots], [F2H drive slots])),
  ("Miscellaneous", ([mode 1 read, 2 write, 40H mounted], [names 0-ended])),
))

// ---------------------------------------------------------------
// CHAPTER 9 — THE NETWORK DEVICE
// ---------------------------------------------------------------
#chapter(9, "The Network Device: NETCAT")
#sect[Five Commands]

The FujiNet's network devices are N1: to N8:, devices 71H to 78H. Each holds one connection:
a TCP socket, a web page, a file on a server. Five commands do almost everything:

#sumtable(columns: (0.55in, 0.85in, 1fr),
  [Code], [Command], [Parameters, data and reply],
  [4FH ('O')], [OPEN], [two one-byte parameters, the mode (4 read, 8 write, 12 both) and translation (0 none); data: the device spec, like #tt("N1:TCP://HOST:PORT")],
  [57H ('W')], [WRITE], [one two-byte parameter, how many; data: the bytes],
  [53H ('S')], [STATUS], [none; replies bytes waiting (two bytes), connected, error],
  [52H ('R')], [READ], [one two-byte parameter, how many; replies the bytes],
  [43H ('C')], [CLOSE], [none])

#note[The device spec's #tt("N1:") must match the device the packet goes to: 71H for N1:, 72H
for N2:, and so on.]

#sect[NETCAT]

NETCAT opens a TCP connection, sends every key you press, and prints everything that comes back.
It's the network's "Hello, world." The OPEN:

#asmx("asm/netcat.asm", "        LD      A,NET1          ; OPEN", to: "OPENED:")

#scr("netcat-asm", rows: (0, 5), width: 4.0in, float: false,
  caption: [NETCAT, talking to a computer that sends everything back.], label: <fig-netcat-asm>)

Then round and round: a key, if there is one, goes out with WRITE; STATUS says whether anything
has come; READ fetches it. When the other end hangs up, STATUS says not connected. #BREAK sends
CLOSE.

NETCAT runs as a boot disk and, unchanged, as NETCAT/CMD under LDOS: when it's done, it goes
back to LDOS Ready.

#exercise("9-1", lines: 2)[What OPEN mode would you use to read a web page?]
#exercise("9-2", lines: 2)[NETCAT is using N1:. What two things change to use N2: instead?]

#learned(9, (
  ("Commands", ([OPEN 'O'], [WRITE 'W'], [STATUS 'S'], [READ 'R'], [CLOSE 'C'])),
  ("Devices", ([N1: 71H], [... N8: 78H])),
  ("Miscellaneous", ([mode 4 read, 12 both], [device spec #tt("N1:TCP://...")], [connected, error])),
))

// ---------------------------------------------------------------
// CHAPTER 10 — C
// ---------------------------------------------------------------
#chapter(10, "C and fujinet-lib")
#sect[The Library]

*fujinet-lib* is the FujiNet's own C library, the same on every computer FujiNet serves. On the
Model I it rides on z88dk's C compiler. Its Model I version is on the library's main branch
(release 5.1.1 doesn't have it yet): in a checkout,

#code("make trs80m1")

builds #hx("r2r/trs80m1/fujinet.trs80m1.lib"). Then a program compiles with

#code("zcc +trs80 -subtype=disk -D__TRS80M1__ -I$FNLIB/include -create-app \\\n    -o build/netcat netcat.c -lndos -l$FNLIB/r2r/trs80m1/fujinet.trs80m1.lib")

#note[Leave off #hx("-D__TRS80M1__") and the library's headers stop with "Unknown
FUJI_BUS_CALL_ARGS".]

The result, #hx("netcat.cmd"), is a /CMD; #hx("mkjv1.py cmdboot") makes a boot disk from it.

#sect[NETCAT in C]

The same program, a third the length:

#cx("c/netcat.c", "  if (network_open", to: "  network_close")

#scr("netcat-c", rows: (0, 5), width: 4.0in, float: false,
  caption: [NETCAT in C.], label: <fig-netcat-c>)

#sect[Two Things About C on a Model I]

+ *Each library call takes 30 to 50 milliseconds* on a stock Model I. A key pressed and let go
  in that time is missed. So NETCAT looks at the keyboard 40 times for every look at the
  network.
+ *Upper case.* The C library's screen output writes lower case straight to the screen, and a
  stock Model I can't show it. NETCAT puts everything from the network through #hx("toupper").

#exercise("10-1", lines: 2)[Why does NETCAT.C look at the keyboard so much more often than at the
network?]
#exercise("10-2", lines: 2)[Booted from slot 1, why shouldn't a C program return from main?]

#learned(10, (
  ("Tools", ([zcc +trs80 -subtype=disk], [-D\_\_TRS80M1\_\_], [-lndos])),
  ("Calls", ([`network_open`], [`network_write`], [`network_status`], [`network_read`], [`network_close`])),
  ("Miscellaneous", ([30–50 ms a call], [toupper])),
))

// ---------------------------------------------------------------
// CHAPTER 11 — JSON AND DISKS IN C
// ---------------------------------------------------------------
#chapter(11, "JSON and Disks in C")
#sect[Let the FujiNet Read It]

A lot of what's on the Internet comes as *JSON*: text full of braces and quotes that a Model I
would take all day to pick apart. The FujiNet will do it for you. Open the page, tell the
FujiNet it's JSON, and ask for the fields you want by a path like #tt("/now/temp"); each answer
comes back as plain text.

WEATHER reads this little file from a web server:

#code(read(L("www/WEATHER.JSON")))

#cx("c/weather.c", "  if (network_open", to: "  for (day")

#scr("weather", caption: [WEATHER: the FujiNet did the reading.], label: <fig-weather>,
  side: [Each answer ends with the Model I's end of line, a carriage return and line feed.])

#sect[Disks, the Way CONFIG Does It]

MOUNTER does what CONFIG does when you put a disk in a drive: it reads the host slots, opens a
host, walks its folders, and mounts a disk image in a drive slot. Everything is picked by
number, because a Model I can't type lower case and most servers care.

#sumtable(columns: (1.9in, 1fr),
  [Call], [Does],
  [`fuji_get_host_slots`], [`READ_HOST_SLOTS`, F4H],
  [`fuji_mount_host_slot`], [`MOUNT_HOST`, F9H],
  [`fuji_open_directory`], [`OPEN_DIRECTORY`, F7H],
  [`fuji_read_directory`], [`READ_DIR_ENTRY`, F6H; an entry starting with 7FH is the end],
  [`fuji_close_directory`], [`CLOSE_DIRECTORY`, F5H],
  [`fuji_set_device_filename`], [`SET_DEVICE_FULLPATH`, E2H],
  [`fuji_mount_disk_image`], [`MOUNT_IMAGE`, F8H])

#scr("mounter", caption: [MOUNTER puts NEWDOS/80 in drive slot 3.], label: <fig-mounter>)

#exercise("11-1", lines: 2)[What query gives Tuesday's high?]
#exercise("11-2", lines: 2)[How does MOUNTER know it has read the last entry of a folder?]

#learned(11, (
  ("Calls", ([`network_json_parse`], [`network_json_query`], [`fuji_open_directory`], [`fuji_mount_disk_image`])),
  ("JSON", ([/place], [/now/temp], [/days/0/day])),
  ("Miscellaneous", ([pick by number], [7FH: the end])),
))

// ---------------------------------------------------------------
// CHAPTER 12 — DISKS AND INTERRUPTS
// ---------------------------------------------------------------
#chapter(12, "The Disk Side and Interrupts")
#sect[The FD1771]

For DOS writers and anyone who talks to the disk hardware directly: the card answers as the
Expansion Interface's FD1771 did, at 37ECH to 37EFH (command and status, track, sector, data),
and its drives 0 to 3 are the FujiNet's drive slots 1 to 4.

- *Drive select* is a write to 37E0H–37E3H: bits 0 to 3 pick drives 0 to 3. Every write also
  starts the motor timer again, three seconds, as the Expansion Interface's one-shot did.
- The data is ready when you poll for it: the FujiNet has the track before the Computer asks.
  Steps, index pulses and the motor still keep real time.
- Disk images are *JV1*: 10 sectors of 256 bytes a track, single density, up to 96 tracks.
  JV1 keeps no address marks, so the directory track, 17, reads with the FAH data mark DOSes
  expect there.
- A read-only drive slot reports write protect.

#sect[The Interrupt Latch]

Reading 37E0H gives the Expansion Interface's interrupt latch:

#sumtable(columns: (1in, 1fr),
  [Bit], [Means],
  [7 (80H)], [the heartbeat: 40 times a second; reading the latch clears it],
  [6 (40H)], [the FD1771 has finished a command])

The card holds the Computer's interrupt line on while either bit is set (and its Expansion
Interface block is on). It is a level, not a pulse: an interrupt routine must read 37E0H, or
the interrupt comes straight back. That's also why a program that doesn't want interrupts
must keep them off (Chapter 7).

#sect[The Printer Port]

#sumtable(columns: (1in, 1fr),
  [37E8H], [Does],
  [read], [48 (30H): ready; 176 (B0H): busy, the card's 512-byte printer buffer is full],
  [write], [a character to print])

#exercise("12-1", lines: 2)[Your interrupt routine forgets to read 37E0H. What happens?]
#exercise("12-2", lines: 2)[Which drive slot does a write of 4 to 37E1H select?]

#learned(12, (
  ("Addresses", ([37E0H latch / select], [37E8H printer], [37ECH–37EFH FD1771])),
  ("Bits", ([80H heartbeat], [40H disk done], [select bits 0–3])),
  ("Miscellaneous", ([JV1], [track 17: FAH], [a level, not a pulse])),
))

// ===============================================================
// PART B — SAMPLE ANSWERS
// ===============================================================
#{
  bar-on.update(false)
  pagebreak()
}
#[#toc-mark("part", none, "Part B: Sample Answers to the Exercises")]
#v(2.2in)
#align(center, text(font: f-head, weight: 700, size: 34pt, "Part B"))
#align(center, text(font: f-head, weight: 700, size: 18pt, "Sample Answers to the Exercises"))

#ruled-head("Sample Answers", toc: false)

#let ans(id, body) = block(above: 0.9em, below: 0.6em, breakable: false,
  [*#id* #h(0.5em) #body])

#ans("1-1")[#bas("10 IF (INP(209) AND 126)=44 THEN PRINT \"YES\" ELSE PRINT \"NO\"", indent: 0in)]
#ans("1-2")[15572: the Computer's own 16K, less what BASIC keeps for itself. The FujiNet's 32K
isn't there.]
#ans("2-1")[#bas("10 T=INP(210)", "20 D=INP(210)-T:IF D<0 THEN D=D+256", "30 IF D<100 THEN 20", indent: 0in)
(Check often: BASIC takes a few milliseconds a line, and a wait longer than 255 milliseconds
needs the tick counted in steps.)]
#ans("2-2")[172 is 128 + 44: the card is there and a byte is waiting at port 208.]
#ans("3-1")[#tt("OUT 209,81"): 80 (off) plus 1 (memory).]
#ans("3-2")[77, 49, 7, 4, 3: the letters M and 1; 7 saved; 4, the RS-232 board, forced off by
its switch; 3 on now.]
#ans("4-1")[112 + 244 + 6 = 362, which is over 255, so 362 − 255 = 107 (6BH). The packet is
#hx("70 F4 06 00 6B 00").]
#ans("4-2")[The two bytes 219, 220 (DBH DCH).]
#ans("5-1")[Replace line 50 with #tt("50 H$=\"BBS.EXAMPLE.ORG\":P$=\"23\"").]
#ans("5-2")[A FOR loop sends a character every 10 milliseconds or so. The card passes on what
it has after 5 quiet milliseconds, so each character reaches the modem as a command of its
own.]
#ans("6-1")[Line 100: the request ends with L\$+L\$, a carriage return and line feed on an
empty line.]
#ans("6-2")[About 256 characters, headers included: the headers, and the first part of the
page.]
#ans("7-1")[#code("        LD      DE,500\n        CALL    PGET\n        JR      C,NONE")]
#ans("7-2")[So a timeout lasts as long on a stock 1.77 MHz Model I as on one with a speed-up
kit, and doesn't change when the program changes.]
#ans("8-1")[#code("        LD      A,70h\n        LD      C,0F4h\n        LD      B,0\n        CALL    FBNEW\n        CALL    FBCALL")]
#ans("8-2")[65 is 64 + 1: the image is mounted, read-only.]
#ans("9-1")[4, read only. (The URL is #tt("N1:HTTP://HOST/PAGE").)]
#ans("9-2")[The device byte, 72H instead of 71H, and the device spec, #tt("N2:") instead of
#tt("N1:").]
#ans("10-1")[A library call takes 30 to 50 milliseconds, and a key pressed and let go during
one is never seen.]
#ans("10-2")[There's nothing to return to: z88dk's start-up does a RET to whatever called it,
and a boot disk wasn't called by anything.]
#ans("11-1")[#tt("/days/1/high"): days count from 0.]
#ans("11-2")[The entry's first byte is 7FH.]
#ans("12-1")[The latch stays set, the card holds the interrupt line on, and the interrupt
comes straight back the moment interrupts are enabled again: the Computer does nothing else.]
#ans("12-2")[4 is bit 2: drive 2, which is drive slot 3.]

// ===============================================================
// PART C — PROGRAMS
// ===============================================================
#{
  bar-on.update(false)
  pagebreak()
}
#[#toc-mark("part", none, "Part C: Programs")]
#v(2.2in)
#align(center, text(font: f-head, weight: 700, size: 34pt, "Part C"))
#align(center, text(font: f-head, weight: 700, size: 18pt, "Programs"))
#v(0.3in)
#align(center, block(width: 5.5in, text(size: 10pt, [Every program in this book, complete. Each
was run in the emulator exactly as printed here; the scenario that proves it is beside it in
#hx("listings/"), and #hx("make -C listings check") runs them all.])))

#ruled-head("Probe", kind: "program")
Finds the card, watches the tick, and asks the card about itself (Chapter 2).
#basfile(L("basic/probe.bas"))

#ruled-head("Term", kind: "program")
A terminal on the FujiNet's modem (Chapter 5). Answer MEMORY SIZE? with 32511 first.
#basfile(L("basic/term.bas"))
The DATA lines are this routine's bytes, which the listings' Makefile checks:
#codefile(L("basic/sendstr.asm"))

#ruled-head("Webget", kind: "program")
A web page through the modem (Chapter 6). Answer MEMORY SIZE? with 32511 first.
#basfile(L("basic/webget.bas"))

#ruled-head("FujiBus", kind: "program")
One FujiBus packet, built and unwrapped in BASIC: the clock's time (Chapter 4).
#basfile(L("basic/fujibus.bas"))

#ruled-head("The Assembly Library", kind: "program")
CONSOLE.ASM, FNPIPE.ASM and FUJIBUS.ASM, which every assembly program INCLUDEs (Chapters 7
and 8).
#codefile(L("asm/console.asm"))
#codefile(L("asm/fnpipe.asm"))
#codefile(L("asm/fujibus.asm"))

#ruled-head("FujiInfo", kind: "program")
The FujiNet's network, host slots and drive slots (Chapter 8).
#codefile(L("asm/fujiinfo.asm"))

#ruled-head("Netcat in Assembly", kind: "program")
A TCP connection on N1: (Chapter 9).
#codefile(L("asm/netcat.asm"))

#ruled-head("Netcat in C", kind: "program")
The same with fujinet-lib (Chapter 10).
#codefile(L("c/netcat.c"))

#ruled-head("Weather", kind: "program")
JSON over HTTP, read by the FujiNet (Chapter 11).
#codefile(L("c/weather.c"))

#ruled-head("Mounter", kind: "program")
A disk image into a drive slot, the way CONFIG does it (Chapter 11).
#codefile(L("c/mounter.c"))

// ===============================================================
// APPENDIX
// ===============================================================
#{
  bar-on.update(false)
  pagebreak()
}
#[#toc-mark("part", none, "Appendix")]
#v(1.6in)
#grid(columns: (3.4in, 1fr), column-gutter: 0.2in,
  align(center, {
    image("/images/m1-keyboard.png", width: 3.2in)
    v(3pt)
    caption-text("If this bothers you, we'll have it removed.")
  }),
  {
    text(font: f-head, weight: 700, size: 30pt, "Appendix:")
    v(0.1in)
    set text(font: f-head, weight: 700, size: 16pt)
    [A. FujiBus Command Reference \
     B. Unfinished Business \
     C. Ports and Memory \
     D. Summary]
  })

// ---------------------------------------------------------------
// APPENDIX A — COMMAND REFERENCE (from tools/commands.json)
// ---------------------------------------------------------------
#ruled-head("Appendix A:", sub: "FujiBus Command Reference", bar: false)

#full-width[Every command the FujiNet answers on the Model I card's pipe, read from the
firmware's dispatch tables (fujinet-firmware 7bcc170ac, RS232 build). Codes are in hex.
Parameters are listed in packet order; a two-byte parameter goes low byte first. "Data" is
what the request carries after its parameters; "Reply" is what an ACK carries.
#hx("tools/cmdcheck.py") checks this table against the firmware.]

#let have-cmds = true
#let cmds = if have-cmds { json("/programmers-manual/tools/commands.json") } else { () }
#let devnames = (
  "FUJINET": "The FujiNet, device 70H",
  "NETWORK": "The network devices N1:–N8:, 71H–78H",
  "CLOCK": "The clock, device 45H",
  "MODEM": "The modem, device 50H. It answers raw: a reply's data comes with no FujiBus frame, and an ACK or NAK is no bytes at all. With the modem off in the FujiNet's settings, it doesn't answer.",
  "DISK": "The disks, devices 31H–38H",
  "PRINTER": "The printer, device 40H",
)
#let pdesc(ps) = if ps.len() == 0 { [—] } else {
  ps.map(p => [#p.name (#p.size)]).join([, ])
}
#for dev in ("FUJINET", "NETWORK", "CLOCK", "MODEM", "DISK", "PRINTER") {
  let rows = cmds.filter(c => c.device == dev)
  block(sticky: true, above: 1.2em, below: 0.4em,
    text(font: f-head, weight: 700, size: 11.5pt, devnames.at(dev)))
  full-width(table(columns: (0.45in, 2.05in, 1.5in, 1.25in, 1.6in, 2.45in),
    inset: (x: 3pt, y: 2.6pt), align: left + top,
    stroke: (x, y) => if y == 0 { (bottom: 1pt + ink) } else { (bottom: 0.3pt + ink) },
    table.header(..([Code], [Command], [Parameters], [Data], [Reply], [What it does]).map(h =>
      text(weight: 700, size: 7.6pt, h))),
    ..rows.map(c => (
      text(font: f-mono, size: 7pt, c.code.trim("h", at: end)),
      text(font: f-mono, size: 6.6pt, c.name),
      text(size: 7.2pt, pdesc(c.params)),
      text(size: 7.2pt, c.data),
      text(size: 7.2pt, c.reply),
      text(size: 7.2pt, c.summary + if c.notes != "" { [ _(#c.notes)_ ] } else { [] }),
    )).flatten()))
}

// ---------------------------------------------------------------
// APPENDIX B — UNFINISHED BUSINESS
// ---------------------------------------------------------------
#ruled-head("Appendix B:", sub: "Unfinished Business")

Writing this book turned up some things in the firmware and the C library that don't work as
they should yet. They are listed here so that someone can fix them; when they are fixed, the
places in this book that work around them can go.

#note[F1–F4, F6 and F7 were seen in the emulator. F5 and F8–F11 were found by reading the
code.]

#sect[In the Firmware]

/ F1: The modem takes each burst of characters as a whole command line, and the card passes
  characters on after 5 quiet milliseconds. A program or a person sending a key at a time never
  forms a command. (A real modem gathers a command up to its carriage return.)
/ F2: The modem's answers to commands are switched off: no OK, ERROR or CONNECT ever reach
  the Computer. Only NO CARRIER does.
/ F3: The modem's #tt("+++") escape is compiled out, and the card doesn't pass DTR on, so the
  Model I can't hang up or get back to command mode.
/ F4: The card holds 256 received characters for the RS-232 board, with no way to tell the
  FujiNet to wait. A longer reply is cut short.
/ F5: Four modem commands (`SET_DUMP`, `LISTEN`, `BAUDRATELOCK`, `AUTOANSWER`) read their parameters
  without checking they were sent.
/ F6: `READ_DEVICE_SLOTS` leaves the end of a longer path after a file name's ending 0.
  Harmless to a program that stops at the 0.
/ F7: The clock's command 54H is the simple time. A second command with the same code in its
  table can never be reached.
/ F8: A packet with fewer parameters than its command reads stops the FujiNet altogether:
  the handlers take parameters without counting them, and the firmware is built without C++
  exceptions, so the out-of-range read aborts. Send every parameter a command lists.
/ F9: The printer's WRITE copies its data into a 320-byte buffer without checking the length,
  and passes the length on as one byte.
/ F10: GET_SSID returns the saved WiFi password in clear.
/ F11: QUERY sends its whole data part, zeros and all. JSON stops at the first zero; HTML and
  XML don't, so a padded query (like the library's, L2) matches nothing there.

#sect[In fujinet-lib]

/ L1: The library's own field flags leak into the descriptor byte it sends (08H and 10H). The
  firmware looks only at the low three bits, so it works today.
/ L2: #hx("network_json_query") always sends 256 bytes of query, reading past the end of the
  string. The firmware stops at the 0, so the answers are right.
/ L3: The library leaves a reply's closing 192 in the pipe and throws it away with the FLUSH
  before its next call. A program mixing its own pipe code with the library's must FLUSH
  first too.

// ---------------------------------------------------------------
// APPENDIX C — PORTS AND MEMORY
// ---------------------------------------------------------------
#ruled-head("Appendix C:", sub: "Ports and Memory")

#sect[Memory]

#sumtable(columns: (1.3in, 1fr, 0.7in),
  [Address], [What], [Block],
  [8000H–FFFFH], [32K of memory], [RAM],
  [37E0H–37E3H], [read: interrupt latch (80H heartbeat, 40H disk); write: drive select (bits 0–3)], [EI],
  [37E4H–37E7H], [(the cassette select: not answered)], [—],
  [37E8H–37EBH], [printer: read 30H ready, B0H busy; write a character], [EI],
  [37ECH–37EFH], [FD1771: command and status, track, sector, data], [EI])

#sect[Ports]

#sumtable(columns: (1.1in, 1fr, 1fr),
  [Port], [IN], [OUT],
  [208 D0H], [the next byte from the FujiNet], [a byte to the FujiNet],
  [209 D1H], [status: 80H waiting, 2CH signature, 01H hold off], [control: 08H flush; 40H+b on; 50H+b off at reset; 60H info],
  [210 D2H], [tick: milliseconds, 0–255], [—],
  [232 E8H], [modem status: E0H], [reset the board],
  [233 E9H], [switches: 6FH], [baud: EEH = 9600],
  [234 EAH], [status: 80H received, 40H ready to send], [control: 6CH = 8 bits, no parity],
  [235 EBH], [the byte received], [a byte to send])

#note[b: 1 memory, 2 Expansion Interface, 4 RS-232 board, added together.]

#sect[Level II ROM Addresses Used in This Book]

#sumtable(columns: (1in, 1fr),
  [Address], [What],
  [0033H], [display the character in A],
  [002BH], [scan the keyboard: A is the key or 0 (BREAK is 01H)],
  [0040H], [read a line: HL the buffer, B its size; B the count, carry set on BREAK],
  [01C9H], [clear the screen],
  [0A7FH], [USR's argument into HL],
  [4012H], [the interrupt vector: EI, RET],
  [402DH], [a DOS's way back],
  [408EH], [USR's address (16526, 16527)])

// ---------------------------------------------------------------
// APPENDIX D — SUMMARY
// ---------------------------------------------------------------
#ruled-head("Appendix D:", sub: "Summary of FujiNet for the Model I", bar: false)

#full-width(grid(columns: (1fr, 1fr), column-gutter: 0.35in, {
  sumtable(columns: (1.6in, 1fr),
    [In BASIC], [Does],
    [PRINT INP(209)], [44: the card is there],
    [INP(209) AND 128], [a byte is waiting],
    [INP(208)], [the byte],
    [OUT 208,B], [a byte to the FujiNet],
    [INP(210)], [milliseconds, 0–255],
    [OUT 209,8], [empty the pipe],
    [OUT 209,96], [the card's five info bytes],
    [OUT 209,64+B], [blocks on, now],
    [OUT 209,80+B], [blocks off, at the next reset],
    [OUT 209,66], [the disks back on],
    [X=USR(VARPTR(A\$))], [TERM's routine: A\$ out of the modem in one burst])
  v(0.5em)
  sumtable(columns: (1.6in, 1fr),
    [Packet], [Bytes],
    [header], [device, command, length (2), checksum, descriptor],
    [descriptor], [0 none; 1–4 one-byte; 5 one two-byte; 6 two; 7 one four-byte],
    [wrapping], [C0H … C0H; C0H → DBH DCH; DBH → DBH DDH],
    [reply], [same device; 06H ACK or 15H NAK; then the data])
}, {
  sumtable(columns: (1.2in, 1fr),
    [Device], [Is],
    [70H], [the FujiNet itself],
    [71H–78H], [network devices N1:–N8:],
    [45H], [the clock],
    [31H–38H], [the disks, drive slots 1–8],
    [40H], [the printer],
    [50H], [the modem])
  v(0.5em)
  sumtable(columns: (1.2in, 1fr),
    [Assembly], [Does],
    [PINIT], [carry set if no card],
    [PFLUSH], [empty the pipe],
    [PPUT / PGET], [a byte out / in (DE ms)],
    [FBNEW], [A device, C command, B descriptor],
    [FBBYTE FBWORD FBSTR], [add a parameter or data],
    [FBCALL], [send; Z = ACK, HL data, BC length])
  v(0.5em)
  sumtable(columns: (1.2in, 1fr),
    [C], [Header],
    [`network_*`], [`fujinet-network.h`],
    [`fuji_*`], [`fujinet-fuji.h`],
    [build], [zcc +trs80 -subtype=disk -D\_\_TRS80M1\_\_ … -lndos])
}))

// ---------------------------------------------------------------
// NOTES, BACK COVER
// ---------------------------------------------------------------
#pad-notes()

#{
  bar-on.update(false)
  folio-on.update(false)
  pagebreak()
}
#v(1fr)
#align(center, {
  image("/images/fujinet-logo-trans.png", width: 1.6in)
  v(6pt)
  text(font: f-sans, size: 8.5pt, tracking: 0.8pt, upper[the FujiNet project])
  v(2pt)
  text(font: f-sans, size: 7.5pt, [fujinet.online #h(1.2em) github.com/FujiNetWIFI])
  v(10pt)
  text(font: f-sans, size: 7pt, upper[Preliminary edition · December 2026])
})
#v(0.5in)
