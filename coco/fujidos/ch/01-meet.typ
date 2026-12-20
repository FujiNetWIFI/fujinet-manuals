#import "../style.typ": *

#chapter("1. Meet FujiDOS", subs: ("Three Layers in One ROM", "The Five ROMs",
  "Turning It On", "AUTOEXEC.BAS", "If the FujiNet Doesn't Answer"))
#ix("FujiDOS, described", "Power-up")

// the three layers, drawn as a stack
#let band(label, who, fill, body) = block(width: 100%, breakable: false,
  above: 0pt, below: 0pt, fill: fill, inset: (x: 10pt, y: 7pt),
  stroke: 0.6pt + code-bd, {
    grid(columns: (1fr, auto), align: (left + bottom, right + bottom),
      text(font: f-head, weight: 700, size: 10.5pt, fill: white, label),
      text(font: f-sans, size: 6.6pt, fill: white, tracking: 0.4pt, upper(who)))
    v(2pt)
    set par(justify: false, leading: 0.45em)
    text(size: 8.4pt, fill: white, body)
  })

#cols2[
#sect[Three Layers in One ROM]

FujiDOS is a 16K ROM that your Color Computer finds in its cartridge
slot when you turn it on, just as it would find a Radio Shack disk
controller's ROM. Inside are three layers, each built on the one below:

#v(4pt)
#block(breakable: false, {
  band("FujiDOS", "Rich Stephens, 2026", grn-d)[The FujiNet words:
  #tt("CONFIG"), #tt("TIME$"), #tt("FINFO"), network files, JSON
  queries, #tt("QRCODE"), and the rest. Chapters 3 and 8–11.]
  band("HDB-DOS 1.5", "Boisy Pitre and friends, 2002–2004", slate)[Talks
  DriveWire to the FujiNet instead of driving floppies. Drives 0–255,
  #tt("DRIVE #"), #tt("RUNM"), FlexiKey. Chapters 3–5.]
  band("Disk Extended Color BASIC 1.1", "Tandy, 1981–1982",
    rgb("#8a6d2f"))[Files, directories, #tt("SAVE"), #tt("LOAD"),
  #tt("OPEN"), #tt("FIELD"): the disk system every CoCo owner knows.
  Chapters 4, 6, 7.]
})
#v(4pt)

Every Disk BASIC program you own runs under FujiDOS. Every HDB-DOS trick
still works. The FujiNet words are simply more words — and since the
Color Computer's BASIC has no room left for new keywords, they are spelled
out in plain letters, a fact that matters in Chapter 8.

#sect[The Five ROMs]
#ix("ROMs, the five")

FujiDOS comes in five ROM images. They differ only in how they reach the
FujiNet: through a #strong[Becker port] — a simple data port that some
cartridges and every Color Computer emulator provide — or through the
Computer's own #strong[SERIAL I/O] jack, the "bit-banger".

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.6pt + ink,
  inset: 4.5pt, align: left,
  table.header(text(font: f-head, weight: 700, size: 9pt)[ROM image],
    text(font: f-head, weight: 700, size: 9pt)[For]),
  text(font: f-mono, size: 7.4pt)[fujidos.rom], [The Becker port, on a Color
  Computer 2 or 3],
  text(font: f-mono, size: 7.4pt)[fujidos-bitbanger-coco1.rom], [The serial
  port of a Color Computer 1, at 38,400 bps],
  text(font: f-mono, size: 7.4pt)[fujidos-bitbanger-coco2.rom], [The serial
  port of a Color Computer 2, at 57,600 bps],
  text(font: f-mono, size: 7.4pt)[fujidos-bitbanger-coco3.rom], [The serial
  port of a Color Computer 3, at 115,200 bps],
  text(font: f-mono, size: 7.4pt)[fujidos-bitbanger-27c512.rom], [All three
  serial ROMs in one 64K EPROM, for the serial-port FujiNet cartridge]))

Chapter 2 tells you which one your FujiNet needs and how to put it there.
Everything else in this book is the same for all five, except where it
says otherwise.

#colbreak()

#sect[Turning It On]
#ix("Power-up screen", "Sign-on message")

With the FujiNet in the cartridge slot and its disk image in drive 0, turn
on your television and then your Computer. On a Color Computer 2 you'll
see this:

#fig("1", [FujiDOS on a Color Computer 2. The Becker ROM says COCO 3 here too.], vdg("screens/boot-coco2.bin", to: 8))

The last line is FujiDOS introducing itself. You'll hear one short beep
as it does. A Color Computer 3 shows its own Disk BASIC banner above the
same line:

#fig("2", [FujiDOS on a Color Computer 3.], vdg("screens/boot-coco3.bin", to: 8))

(The project is called FujiDOS; the ROM spells itself #tt("FUJI-DOS").
They're the same thing.) The sign-on line tells you three things: the FujiDOS version (#tt("1.3")),
how it reaches the FujiNet (#tt("BECKER") for the Becker port, #tt("DW3")
for the serial port), and the machine the ROM was built for. The Becker
ROM was built for the Color Computer 3 and checks at power-up which
machine it is really in, so it says #tt("COCO 3") on a Color Computer 2
too. The serial ROMs say #tt("DW3 COCO 1"), #tt("DW3 COCO 2") or
#tt("DW3 COCO 3").

#ybox(title: [IS IT FUJIDOS?])[If the last line says #tt("HDB-DOS")
instead, your cartridge has the plain HDB-DOS ROM. Everything in Chapters
4–7 still works; the FujiNet words of Chapters 3 and 8–11 answer
#tt("?SN ERROR"). Chapter 2 tells you how to get FujiDOS.]

#sect[AUTOEXEC.BAS]
#ix("AUTOEXEC.BAS")

After the beep, FujiDOS reads drive 0. If the disk there has a BASIC
program named #tt("AUTOEXEC.BAS"), FujiDOS loads it and runs it — this is
how a disk can start itself. If there is no such program, you get
#tt("OK").

To start #emph[without] running #tt("AUTOEXEC.BAS"), hold down
#key("SHIFT") as you turn the Computer on, until #tt("OK") appears.
FujiDOS then doesn't read the disk at all.

#tt("AUTOEXEC.BAS") runs only at power-up. Pressing the #key("RESET")
button gives you #tt("OK") without the sign-on, the beep or the program;
it keeps the drive settings you've made (Chapter 3) and the program in
memory. A machine-language #tt("AUTOEXEC.BIN") is never run.

#sect[If the FujiNet Doesn't Answer]
#ix("Hang at power-up", "Timeout")

The two kinds of ROM behave differently here, and it's worth knowing
which you have.

#strong[With a serial-port ROM], FujiDOS waits about a second and a half
for the FujiNet. If nothing comes, it gives up quietly and prints
#tt("OK"); a disk command later gives #tt("?IO ERROR").

#strong[With the Becker-port ROM] there is no time limit: FujiDOS waits for
an answer as long as it takes. If the FujiNet isn't there — it's still
starting, or its Becker connection is down — the Computer stops after the
beep, with no #tt("OK"), and #key("BREAK") does nothing. Press
#key("RESET") once the FujiNet is ready, or turn the Computer off and on
again. Holding #key("SHIFT") at power-up skips the disk read and gets you
to #tt("OK") regardless. The same is true later: with the Becker ROM, any
command that waits for the FujiNet waits for good if it never answers.

#v(4pt)
#gbar
]
