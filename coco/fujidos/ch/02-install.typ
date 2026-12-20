#import "../style.typ": *

#chapter("2. Putting FujiDOS in Its Place", subs: ("Which ROM?",
  "Update the FujiNet First", "Getting the ROM Images",
  "The Serial-Port Cartridge", "With an EPROM Programmer", "With a One ROM",
  "On an Emulator"))
#ix("Installing FujiDOS")

// a two-position DIP switch, drawn: ON is up
#let dip(a, b) = box(baseline: 30%, {
  let pos(on) = box(width: 7pt, height: 13pt, fill: white,
    stroke: 0.5pt + ink, {
      place(if on { top } else { bottom } + center, dy: if on { 1pt } else { -1pt },
        rect(width: 5pt, height: 5pt, fill: ink))
    })
  box(fill: rgb("#3a6fb0"), inset: 2.5pt, radius: 1pt,
    stack(dir: ltr, spacing: 2.5pt, pos(a), pos(b)))
})

#cols2[
#sect[Which ROM?]

How FujiDOS gets into your Computer depends on how your FujiNet
connects to it.

#strong[A FujiNet cartridge that plugs into the slot and talks over the
cartridge bus] — the newer kind, still a prototype as this is written —
carries FujiDOS inside its own firmware. There is nothing to install: the
cartridge answers the Computer with the Becker-port ROM, and updating the
FujiNet's firmware brings you the newest FujiDOS.

#strong[The serial-port FujiNet cartridge] — the #strong[CoCoFuji] Rev000
or Rev0000, with its short cable to the #strong[SERIAL I/O] jack — boots
from an EPROM in a socket inside the case. It came with HDB-DOS. To have
FujiDOS you replace that chip with one holding FujiDOS, as this chapter
describes.

#strong[An emulator] — the FujiNet Go CoCo Desktop, XRoar, MAME — joined
to a FujiNet running on your computer uses the Becker-port ROM,
#cw("fujidos.rom").

#sect[Update the FujiNet First]
#ix("Firmware, FujiNet")

FujiDOS asks more of the FujiNet than HDB-DOS ever did. Before you
change ROMs, update the FujiNet's own firmware with the FujiNet flasher
from #pc("fujinet.online"). Network files (Chapter 9) need a firmware
built on or after November 28, 2026; XML and HTML parsing, plain-ASCII
query results and the reason for a failed #tt("OPEN") (Chapter 10) need
firmware newer than release 1.6.1.

#sect[Getting the ROM Images]

Every FujiDOS release is on its project page,
#pc("github.com/RichStephens/fujidos-coco"), under #emph[Releases]. The
files carry the version in their names:

#block(inset: (left: 0.2in), {
  set par(leading: 0.5em)
  cw("fujidos-1.3.rom"); linebreak()
  cw("fujidos-bitbanger-coco1-1.3.rom"); linebreak()
  cw("fujidos-bitbanger-coco2-1.3.rom"); linebreak()
  cw("fujidos-bitbanger-coco3-1.3.rom"); linebreak()
  cw("fujidos-bitbanger-27c512-1.3.rom"); linebreak()
  cw("fdtests-1.3.dsk")
})

The last one is a disk of six FujiDOS programs, which Chapter 12 prints
and explains. Copy it to your FujiNet's microSD card; you'll want it.

#colbreak()

#sect[The Serial-Port Cartridge]
#ix("27C512 EPROM", "DIP switches", "CoCoFuji")

The serial-port cartridge holds a 27C512 — a 64K EPROM — and the two DIP
switches on its edge choose which 16K quarter of the chip your Computer
sees. The same switches tell the FujiNet how fast to talk.
#cw("fujidos-bitbanger-27c512.rom") is a 64K image laid out for exactly
this chip:

#block(breakable: false, align(center, table(
  columns: (auto, auto, auto, auto, auto), stroke: 0.6pt + ink,
  inset: 4.5pt, align: center + horizon,
  table.header(..([Bank], [Computer], [Speed], [SW1-1 SW1-2], [])
    .map(h => text(font: f-head, weight: 700, size: 8.6pt, h))),
  cw("$0000"), [Color Computer 1], [38,400], [ON #h(6pt) ON], dip(true, true),
  cw("$4000"), [Color Computer 2], [57,600], [OFF #h(4pt) ON], dip(false, true),
  cw("$8000"), [Color Computer 3], [115,200], [ON #h(4pt) OFF], dip(true, false),
  cw("$C000"), [(blank)], [], [OFF #h(2pt) OFF], dip(false, false))))

#ybox(title: [KEEP THE ORIGINAL CHIP])[The chip your cartridge came with
has HDB-DOS for the Dragon 32 and 64 in its fourth bank. FujiDOS has no
Dragon version, and that bank is blank in the FujiDOS image. If you have
a Dragon, keep the old chip.]

You can make the new chip two ways: with an EPROM programmer, or with a
#strong[One ROM], a small board that takes the place of the chip.
FujiDOS has been tested both ways: with a One ROM Fire 28 C in a 512K
Color Computer 3, and from an EPROM in a Color Computer 1, a Color
Computer 2 and a 2-megabyte Color Computer 3 with a GIME-Z.

#ybox(title: [CAUTION])[Turn the Computer OFF and unplug the cartridge
before opening it. Handle the chip by its ends; touch something grounded
first.]

#sect[With an EPROM Programmer]

+ Write the whole 64K file, #cw("fujidos-bitbanger-27c512-1.3.rom"), to a
  27C512 or a compatible chip such as the Winbond W27C512, and verify it.
  A UV-erasable EPROM has to be erased first; the programmer erases a
  W27C512 by itself.
+ Fit the chip in the cartridge's socket with its notch matching the
  socket's notch.
+ Set the two switches for your Computer, from the table.

#sect[With a One ROM]
#ix("One ROM")

A 28-pin One ROM (#pc("onerom.org")) takes the place of the chip. It has
to be set up as a #strong[27512], so that it reads the two bank lines
the switches drive.

+ Solder a row of 14 pins along each long edge, from the underside. The
  small block of holes at the end isn't needed.
+ With the Computer off, connect the One ROM to a personal computer by
  USB.
+ In a Chromium-based browser open #pc("onerom.org/web"), choose the
  #emph[Custom ROM Image] tab, and set:
  #block(breakable: false, table(columns: (auto, 1fr), stroke: 0.5pt + ink,
    inset: 3.5pt, align: left,
    text(size: 8.4pt)[Model, PCB Revision], text(size: 8.4pt)[your board,
    for example Fire and Fire 28 C],
    text(size: 8.4pt)[Upload ROM Image], cw("fujidos-bitbanger-27c512-1.3.rom"),
    text(size: 8.4pt)[File Format], text(size: 8.4pt)[Binary],
    text(size: 8.4pt)[ROM Type], text(size: 8.4pt)[27512],
    text(size: 8.4pt)[Size Handling], text(size: 8.4pt)[None]))
+ Click #emph[Connect] and choose One ROM, then #emph[Build Firmware],
  then #emph[Program].
+ Unplug the USB cable, fit the One ROM with pin 1 at the socket's notch,
  and set the switches for your Computer.

A One ROM Fire can also be written with the Raspberry Pi
#cw("picotool"): click #emph[Save Firmware] instead of #emph[Program],
then, with your file's name in place of #cw("firmware.bin"):

#shbox("sudo picotool reboot -u --vid 0x1209 --pid 0xf542
sudo picotool load -v -x firmware.bin -t bin -o 0x10000000")

The first command isn't needed if the One ROM already shows up as
"RP2350 Boot".

#sect[On an Emulator]
#ix("Emulators", "XRoar", "FujiNet Go CoCo Desktop")

The #strong[FujiNet Go CoCo Desktop] has FujiDOS built in, and a FujiNet
too; there's nothing to set up. As this is written it carries FujiDOS
1.0, which lacks #tt("FINFO") and #tt("FUJIEXP"); everything else in this
book works the same.

Any other emulator with a #strong[Becker port] — XRoar and MAME both have
one — can run FujiDOS against a FujiNet running on your computer
(FujiNet-PC). Give the emulator #cw("fujidos-1.3.rom") as the ROM of a
Disk BASIC (#emph[RS-DOS]) cartridge, and turn its Becker port on. In
XRoar the options for this are #cw("-cart-type rsdos"),
#cw("-cart-rom") and #cw("-cart-becker"); the FujiNet listens on port
65504, which is the Becker port's usual number.

#v(4pt)
#gbar
]
