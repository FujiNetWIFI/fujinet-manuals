// ============================================================
// OWNER'S MANUAL FOR FUJINET — TRS-80 MODEL I NETWORK ADAPTER
// Preliminary edition, December 2026
//
// In the house style of Radio Shack's 1977 "User's Manual for
// Level 1" (26-2101): see ../common/lien.typ.
//
// Sources, read for every claim:
//   fujinet-hardware  TRS-80-Model-I/FujiNet-TRS80M1-Rev0 (README,
//                     case/case-spec.md, the schematic sheets)
//   fujinet-firmware  pico/trs80m1 (card), lib/device/rs232,
//                     lib/hardware (status light, PICOBOOT updater)
//   fujinet-config    src/trs80m1 (every screen and key)
// Screens are video RAM captured from MAME's trs80fn (the card's
// own firmware, grafted) on fujinet-pc: see screens/*.steps and
// ../tools/shoot.sh.
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "/common/lien.typ": *

#let use-art = true
#let A(path, ..args) = if use-art { art("/images/" + path, ..args) } else {
  art-box("/images/" + path, ..args) }
#let P(path, ..args) = plate("/images/" + path, ..args)
#let S(name) = "/owners-manual/screens/" + name + ".bin"
#let scr(name, ..args) = m1screen(S(name), ..args)

#show: lien.with(title: "Owner's Manual for FujiNet: TRS-80 Model I Network Adapter (Preliminary)")

// ---------------------------------------------------------------
// COVER
// ---------------------------------------------------------------
#cover(("OWNER'S MANUAL", "FOR", "FUJINET"), "TRS-80",
  ("MODEL I", "NETWORK", "ADAPTER"),
  logo: "/images/fujinet-logo-gray.png",
  art: if use-art { "/images/cover-m1.png" } else { none },
  corner: [PRELIMINARY \ EDITION],
  foot: "Preliminary edition · FujiNet is not affiliated with Tandy Corporation or Radio Shack")

// ---------------------------------------------------------------
// ABOUT THIS EDITION (where 26-2101 had its warranty)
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
    [This Manual describes the FujiNet for the TRS-80 Model I, Revision 0: a card in its
    own case that takes the place of the Expansion Interface, on a 40-wire ribbon from the
    expansion edge at the back of the Keyboard.

    *No Revision 0 card has been built yet.* Everything here was written from the card's
    design files and its firmware, and every screen in this Manual was captured from the
    real CONFIG program running against the card's real firmware in an emulator: MAME's
    Model I with the card's own bus code grafted in, talking to the FujiNet's own firmware
    built for a PC. What you see on these pages is what the firmware does today.

    What has not been tried is a soldered card on a real Model I. Cable lengths, case
    fit, and anything else that only a real machine can show may change before the first
    boards are made. Where this Manual says a thing "should" happen, that is why.

    FujiNet is free, open hardware and software, made by volunteers. The card's design is
    in the *fujinet-hardware* repository, its firmware in *fujinet-firmware*, and the CONFIG
    program in *fujinet-config*, all at github.com/FujiNetWIFI.]
    v(0.12in)
    align(center, text(font: f-sans, weight: 700, size: 10pt, tracking: 0.8pt,
      "IMPORTANT NOTICE"))
    v(0.04in)
    [TRS-80, Radio Shack and Tandy are trademarks of Tandy Corporation, or of its
    successors. FujiNet is not affiliated with, sponsored by, or endorsed by Tandy
    Corporation or Radio Shack. This Manual's look is a tribute to Radio Shack's 1977
    _User's Manual for Level 1_ (26-2101), written by Dr. David A. Lien, which taught a
    great many people to love their Computer.]
  })))

// ---------------------------------------------------------------
// A PERSONAL NOTE (the typewritten page)
// ---------------------------------------------------------------
#pagebreak()
#v(0.35in)
#align(center, rotate(-4deg, reflow: false, block(width: 6.6in, fill: paper,
  stroke: 0.6pt + rgb("#bdbdbb"), inset: (x: 0.45in, y: 0.4in), {
    text(font: f-head, weight: 700, size: 19pt, "A Personal Note from the Builders")
    v(0.15in)
    set text(font: f-type, size: 10pt)
    set par(leading: 0.75em, justify: false)
    [This is not a conventional manual. There are plenty of good conventional manuals,
    and plenty that are not so good.

    This one is for people who already own a TRS-80 Model I, or are about to, and who
    want it to do something it has never done: reach out of its own case and talk to the
    world. The Model I was the first computer a great many of us ever touched. It deserves
    a network.

    The FujiNet gives it one. It also gives it the things the Expansion Interface used to
    give: memory, disk drives, a printer port and the RS-232 board, all in one small box,
    with every disk an image on an SD card or a server somewhere.

    Sit back, relax, plug in. Take it one chapter at a time. When something works, holler.
    When it doesn't, the Troubleshooting chapter is at the back.

    Enjoy your new FujiNet!]
    v(0.2in)
    align(right, [the FujiNet project \ December, 2026])
  })))

// imprint
#pagebreak()
#v(1fr)
#block(width: 3.3in, text(size: 7.6pt, {
  set par(leading: 0.5em)
  [PRELIMINARY EDITION — DECEMBER 2026 \
  For the FujiNet TRS-80 Model I card, Revision 0

  Firmware described: fujinet-firmware master 7bcc170ac (December 13, 2026) with the
  card's bus controller (pico/trs80m1); CONFIG from fujinet-config 15b0693.

  Copyright © 2026 the FujiNet project. This Manual is free documentation: you may
  redistribute it and modify it under the terms of the GNU General Public License,
  version 3, like the rest of the fujinet-manuals collection.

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
#A("m1-keyboard.png", caption: "So plug in!!", width: 2.9in)

This Manual has been written for the average person who owns a TRS-80 Model I and has no
experience at all with networks. We've deliberately kept it light, the way the Model I's
own first manual was. (And why _shouldn't_ learning be fun . . . ?)

The Manual is organized like this:

+ *Setting Up the System* and *Turning the System On* get the FujiNet unpacked, cabled to
  your Computer, and running.
+ *Nine Chapters* walk you through everything the FujiNet's CONFIG program does: joining
  your network, finding disks, putting them in your drives, booting your favorite DOS, and
  more. At the end of each Chapter is a box called *Learned in Chapter N*: use it to make
  sure you didn't miss anything.
+ *Troubleshooting* is for when things go wrong (they will, now and then).
+ The *Appendix* has the technical details: how the expansion edge is wired, the memory
  and port map, and a summary of every key CONFIG answers to.

All through the Manual you'll see notes like the gray one at the right. They are hints,
warnings, and sometimes a little history. Read them.

If you want to _program_ the FujiNet from BASIC, assembly language or C, there is a
companion book: the _Programmer's Manual for FujiNet_. This one is about using it.

#note(dy: 1.2in)[Have you noticed that the Video Display shows only capital letters? A
stock Model I has no lower case at all. The FujiNet's CONFIG program knows this and prints
everything in capitals, so every screen in this Manual is in capitals too.]

So, on you go. We hope you have as much fun with this book as we had making it.

// ---------------------------------------------------------------
// SETTING UP THE SYSTEM
// ---------------------------------------------------------------
#front-head("Setting Up the System", bar: true)
#A("card-hero.png", caption: "Now where did I put the Expansion Interface?", width: 2.9in)

Carefully unpack the FujiNet. Remove all packing material and be sure you locate all
cables and papers. Save the packing material in case you need to transport the FujiNet.

#sect[You Need to Have]

- the FujiNet card in its case;
- a 40-wire *ribbon cable* with a card-edge connector at one end (for the Computer) and a
  2×20 socket at the other (for the FujiNet);
- a *USB-C cable* and a USB *charger* rated 1 amp or more: the FujiNet takes all of its
  power from its USB-C socket, never from the Computer;
- a *microSD card*, if you want to keep disk images on the FujiNet itself (you don't have
  to: the FujiNet can fetch them from servers on the Internet);
- your TRS-80 Model I: the Keyboard (the computer itself), its Video Display, and their
  power supply.

#note[The FujiNet draws about half an amp when its WiFi radio is busy. A
computer's USB 2.0 port gives only half an amp, so a small wall charger is better.]
You do *not* need an Expansion Interface. The FujiNet is one. It gives the Model I the same
things the Expansion Interface did:


- *32K of memory* above the Keyboard's own 4K or 16K, at addresses 8000H to FFFFH;
- *four disk drives*, each one a disk image the FujiNet holds;
- the *printer port*, for LPRINT and LLIST;
- the *RS-232 board*, which here is a modem that dials anywhere on the Internet;

and something the Expansion Interface never had: a *network*.

#sect[A Tour of the FujiNet]

Have a look around the case.

#beside(art-fig("/images/card-ports.png", caption: "Ports and holes, holes and ports", width: 2.9in), [
- On the *left side*, seen from the top with the label the right way up, is the socket for
  the ribbon. An arrow marked PIN 1 shows which end the cable's stripe goes to.
- On the *back* is the *USB-C* socket. This is the FujiNet's power.
- On the *front* is the slot for the *microSD card*. Push the card in, label up, until it
  clicks. Push again to let it out.
- On the *top* are two little windows. Through the round one the *status light* glows white
  when the FujiNet is on your network, and flickers orange while it is busy with your
  Computer. Through the small one a *red light* shows while the card is passing a message
  between the Computer's bus and the FujiNet.
- Also on top: the *RESET* button, three tiny pinholes (for firmware work; you won't need
  them), and the *switch window*.
])

#sect[The Three Switches]

#A("card-dips.png", caption: "Off means off", width: 2.6in)

Through the switch window are three little slide switches: *RAM*, *EI* and *RS-232*. Each one
can *force off* one part of the FujiNet:

#sumtable(columns: (0.9in, 1fr),
  [Switch], [Forces off],
  [RAM], [the 32K of memory at 8000H–FFFFH],
  [EI], [the disk drives, the printer port and the 25-millisecond heartbeat: everything the Expansion Interface did],
  [RS-232], [the RS-232 board (the modem)])

With every switch _open_, the FujiNet decides for itself what to switch on, from settings
you make in CONFIG (Chapter 7). A switch _closed_ holds its part off no matter what.

Why would you ever want that? Because you might already own an Expansion Interface, with
its own memory and drives, and want to keep it. Two boxes answering to the same address
would fight. So: close the switch for each thing your Expansion Interface already does.

#NOTE[Leave all three switches open unless you have an Expansion Interface plugged in as
well. A pen tip flips them.]

#sect[Connecting the Ribbon]

#caution(title: "CAUTION: THE STRIPE GOES ON THE LEFT")[
Every connection on this page is made with the Computer *and* the FujiNet unplugged.

Seen from the *back* of the Keyboard, the ribbon's *red stripe* goes at the *left* end of
the expansion edge, and the cable leaves the connector going *up*. That is upside down
from the way Tandy's own Expansion Interface cable went on.

Plugged the other way round, the FujiNet's ground wires land on three of the Computer's
signals (WAIT\*, OUT\* and A10) and hold them down. The Computer will not start. Unplug
everything and turn the connector over.]

#A("m1-rear-ribbon.png", caption: "Stripe to the left, cable up", width: 2.9in, dy: -1.5in)

+ Turn the Keyboard around so you're looking at its back. At the left end is a small door
  over the *expansion edge*: a row of gold fingers on the Computer's circuit board.
+ Hold the ribbon's card-edge connector with the *red stripe to the left* and the cable
  pointing *up*, and press it firmly onto the edge. It has no key, so nothing stops you
  plugging it on wrong: check the stripe.
+ Plug the other end into the FujiNet's socket, the red stripe toward the *PIN 1* arrow.
  This end has a key and goes in only one way.
+ Keep the ribbon short: 15 centimeters (6 inches) is ideal, and 30 is the most.

#sect[Check It with a Meter]
#note[You can still plug the cable on "Tandy's way round" (stripe at the right) if you
crimp the socket end with its stripe at pin 40 instead. Most people will find it easier
to just turn the connector over.]

If you have a meter, take two minutes to check the cable before you power anything. With the
Computer off:

+ *The cable alone.* Unplug it from both ends. Pin 1 of the 2×20 socket (the red-stripe
  end) should ring through to the card-edge connector's contact at its stripe end. Pin 40
  of the socket should ring through to the contact at the far end, on the other row. That
  shows the ribbon is straight.
+ *On the Computer.* With the card-edge connector plugged on, pins *7*, *30* and *38* of the
  socket should all ring through to the Computer's ground (the metal of the cassette jacks
  will do). If any of the three doesn't, the connector is on upside down.


#sect[Keeping a Real Expansion Interface Too]

#A("ei-daisy.png", caption: "Three on a string", width: 2.9in)

If you own an Expansion Interface and want to keep using it alongside the FujiNet:

+ Crimp a *third connector* onto the same ribbon, for the Expansion Interface's own card
  edge.
+ Plug it onto the Expansion Interface the *same way round* as the Computer's end: the
  stripe at the end of that edge's pins 1 and 2.
+ On the FujiNet, close the switch for each thing the Expansion Interface already does:
  RAM if it has its own memory, EI if you want its disk drives and printer, RS-232 if it
  has an RS-232 board.

#sect[Connecting the Power]

+ Connect the Model I as its own manual says: the Video Display to the Keyboard's VIDEO
  jack, the power supply to the Keyboard's POWER jack, and both into the wall.
+ Plug the USB-C cable into the FujiNet's back and the charger into the wall. The FujiNet
  starts at once. In a few seconds its status light comes on.

#learned("", title: [Learned in Setting Up the System], (
  ("Parts", ([the FujiNet card], [40-wire ribbon], [USB-C power], [microSD card])),
  ("Switches", ([RAM], [EI], [RS-232], [open = CONFIG decides], [closed = forced off])),
  ("Remember", ([stripe on the left, seen from the back], [cable leaves going up], [power the FujiNet first])),
))

// ---------------------------------------------------------------
// TURNING THE SYSTEM ON
// ---------------------------------------------------------------
#front-head("Turning the System On", bar: true)
#A("m1-system.png", caption: "All together now", width: 2.3in)

Turn things on in this order:

+ The *FujiNet* first. Wait until its status light is on (white if it already knows your
  WiFi network; if it doesn't yet, it stays dark until Chapter 1).
+ The *Video Display*.
+ The *Computer*: press the POWER button at the back right of the Keyboard.

The Model I's Level II BASIC looks for a disk drive when it starts. The FujiNet tells it
"yes, and there's a disk in drive 0," and the disk in drive 0 is the FujiNet's own *CONFIG*
program. In a few seconds you should see it:

#scr("hosts", caption: [CONFIG, the first thing you see.], label: <fig-hosts>)

CONFIG lives inside the FujiNet. You don't need a disk, a server, or even a network to get this far.

If you've never told the FujiNet about your WiFi network, you'll see a list of networks
instead: turn to Chapter 1.

#sect[If It Doesn't Appear]

- If the screen says *MEMORY SIZE?*, the Computer didn't find the FujiNet. Turn the Computer
  off and check the ribbon (stripe to the left!) and the FujiNet's power.
- If the screen stays full of junk, or nothing happens at all, turn the Computer off at once
  and check the ribbon's orientation with the meter test in *Setting Up the System*.
- If the bottom line says *NEEDS 32K. R: TURN ON THE CARD'S RAM*, CONFIG wants the
  FujiNet's 32K of memory and it is switched off. Press #key("R"). If nothing happens, the
  RAM switch is closed: open it (Computer off first).

#m1screen(S("needs-ram"), rows: (15, 16), width: 4.6in, float: false, nul: false)

#sect[On and Off Again]

The FujiNet stays on when the Computer goes off. That's on purpose:

- Turn the *Computer* off and on again, and CONFIG comes back, ready for you to choose
  something else.
- Press the *RESET* button (inside the little door at the back left of the Keyboard), and
  the Computer starts over from whatever disk is in drive 0 _without_ going back to CONFIG.
  That's the quick way to restart a game or a DOS.

#note[The FujiNet notices the Computer going off because its bus goes quiet. When it comes
back, the FujiNet puts CONFIG back in drive 0.]

#sect[Straight to BASIC]

To skip the disks and go to Level II BASIC, hold #BREAK while you switch the Computer on or
press RESET. BASIC asks MEMORY SIZE? as usual. With the FujiNet's memory switched on, #ENTER
gives you 48K: #tt("PRINT MEM") says 48340 on a 16K Model I.

When you're done for the day, turn off the Computer first, then the Video Display, and
unplug the FujiNet last.

#learned("", title: [Learned in Turning the System On], (
  ("Order", ([FujiNet], [Video Display], [Computer])),
  ("Screens", ([Host Slots], [MEMORY SIZE? (no FujiNet)], [NEEDS 32K])),
  ("Miscellaneous", ([power off/on = back to CONFIG], [RESET = boot drive 0 again])),
))

// ---------------------------------------------------------------
// CHAPTER 1 — JOINING YOUR NETWORK
// ---------------------------------------------------------------
#chapter(1, "Joining Your Network: the WiFi screens")
#sect[Getting Acquainted]

The first time the FujiNet starts, it doesn't know your WiFi network. CONFIG looks for the
networks it can hear and lists them:

#scr("wifi-list", caption: [The networks the FujiNet can hear.], side: [The little bars and the number after each name show how strong the signal
is. The number is in dBm: the closer to zero, the stronger.], label: <fig-wifi-list>)

The top line says *WIFI NOT CONNECTED*, and the line over the list shows the FujiNet's own
MAC address (the number your router knows it by).

Use #UP and #DOWN to move the *bar* (the #tt(">") at the left) to your network, and press
#ENTER. If your network doesn't broadcast its name, choose *\<ENTER A NETWORK NAME\>* at
the bottom of the list and type the name. If your network isn't on the list at all, press
#key("R") to look again.

#sect[The Password]

CONFIG asks for the network's password:

#side-screen(S("wifi-password"), caption: [Type the password; CONFIG shows stars.], label: <fig-wifi-password>)

#NOTE[Passwords are usually case-sensitive, and a stock Model I has no lower case.
Hold #SHIFT for the other case of a letter: on a Model I, a letter typed with SHIFT is the
lower-case one.]

Type it carefully. CONFIG shows a star for each letter, so nobody looking over your shoulder
can read it. Press #LEFT to rub out a mistake, then #ENTER when it's right.


The FujiNet joins the network, the top line changes to show the network's name and the
FujiNet's address on it, and you're on the Host Slots screen. HEY MA, IT WORKS!

The FujiNet remembers your network. From now on it joins by itself every time it starts, and
you'll go straight to the Host Slots screen.

#sect[The Information Screen]

Press #key("C") on the Host Slots or Drive Slots screen at any time, and CONFIG shows
everything the FujiNet knows about its network:

#scr("info", caption: [The FujiNet's information screen.], side: [Press #key("S") here to choose a different network, or #key("R") to
reconnect to the one you have.], label: <fig-info>)

The lines that matter most are *IP ADDRESS* (you'll type it into a web browser in Chapter 9)
and the *FIRMWARE* and *CONFIG* versions (anyone helping you will ask for them). Then:


- #key("S") picks a different network (the list in @fig-wifi-list again);
- #key("R") reconnects to the one you have;
- #key("K") opens the card settings (Chapter 7);
- any other key goes back to the Host Slots.

#learned(1, (
  ("Keys", ([#UP #DOWN move the bar], [#ENTER choose], [#key("R") look again], [#LEFT rub out], [#key("C") information])),
  ("Screens", ([WiFi Networks], [Password], [Information])),
  ("Miscellaneous", ([network name (SSID)], [signal in dBm], [IP address], [MAC address])),
))

// ---------------------------------------------------------------
// CHAPTER 2 — HOST SLOTS
// ---------------------------------------------------------------
#chapter(2, "Host Slots: where the disks are")
#sect[What Is a Host?]

On the Model I, a disk lived in a drive. On the FujiNet, a disk is an *image*: a file that
holds everything that was on a diskette, track by track. The FujiNet keeps those files on a
*host*. A host is either:

- the FujiNet's own *microSD card*, called *SD*; or
- a *server* on the Internet (or on your own network) that hands out disk images. These
  servers speak a little protocol called *TNFS*, made for FujiNet and its cousins.

CONFIG keeps a list of eight hosts, the *host slots*, and that's the screen you start on:

#note[A new FujiNet comes with a few servers already in its host slots. You can
change any of them.]
You met the Host Slots screen in @fig-hosts.

Slot 1 here is the SD card; slots 2 and 3 are servers; the rest are empty. The bottom two
lines always tell you which keys do what on the screen you're looking at.

#sect[Moving Around]

- #UP and #DOWN move the bar. Going #DOWN past slot 8 takes you to the *drive slots* (Chapter
  4); so does #RIGHT.
- The number keys #key("1") to #key("8") jump straight to a slot.
- #ENTER opens the host under the bar, so you can look for disks on it (Chapter 3).

#sect[Editing a Host Slot]

To put a host in a slot, or change one, move the bar to it and press #key("E"):

#scr("host-edit", caption: [Editing host slot 4.], side: [Want the SD card? Type just #tt("SD").], label: <fig-host-edit>)

Type the server's name, like #tt("APPS.IRATA.ONLINE"), or #tt("SD") for the FujiNet's own
card. #LEFT rubs out. #ENTER keeps what you typed; #BREAK puts back what was there.

#NOTE[Server names don't care about capitals, so a Model I's all-capitals typing is fine.]

If you press #ENTER on an empty slot, CONFIG assumes you want to fill it and goes straight
to editing it.

#learned(2, (
  ("Keys", ([#UP #DOWN #RIGHT], [#key("1")–#key("8") jump], [#key("E") edit], [#ENTER open / done], [#BREAK cancel])),
  ("Screens", ([Host Slots], [Edit a slot])),
  ("Miscellaneous", ([host], [SD], [TNFS server], [disk image])),
))

// ---------------------------------------------------------------
// CHAPTER 3 — FINDING A DISK
// ---------------------------------------------------------------
#chapter(3, "Finding a Disk: the file browser")
#sect[Looking Inside a Host]

Move the bar to a host and press #ENTER. CONFIG asks the host what it has and lists it:

#side-screen(S("browse-root"), caption: [The top of the SD card.], label: <fig-browse-root>)

The line over the list shows where you are: the host's name, a colon, and the path. Names
that end in a slash are *folders*. Move the bar to one and press #ENTER to go into it:

#scr("browse-dir", caption: [Inside a folder: three DOS disks.], label: <fig-browse-dir>)

Three disk images: LDOS 5.3.1, NEWDOS/80 2.0, and TRSDOS 2.3. The line under the list shows
the full name of the one under the bar.

#sect[Getting Around]

#note[If a folder holds more than ten names, the line under the list says #tt("NEXT PAGE >")
and the line over it #tt("< PREVIOUS PAGE").]

- #UP and #DOWN move the bar; going past the bottom or top turns the page.
- #RIGHT, or #key(">") (or #key(".")), shows the next page; #key("<") (or #key(",")) the
  previous one.
- #LEFT goes back up one folder.
- #BREAK goes back to the Host Slots.

#sect[The Filter]

A big server can have hundreds of disks in one folder. Press #key("F") and type part of a
name to see only the names that match. Use #tt("*") for "anything here":

#side-screen(S("filter"), caption: [Show only the names with DOS in them.], label: <fig-filter>)

#scr("filtered", caption: [The filter at work: it shows top right.], side: [The filter stays on while you're in this host. Press #key("F") again and
rub it out to see everything.], label: <fig-filtered>)

When you see the disk you want, move the bar to it and press #ENTER. CONFIG asks which drive
to put it in: that's Chapter 4.

#learned(3, (
  ("Keys", ([#ENTER open], [#LEFT up a folder], [#RIGHT #key(">") #key("<") pages], [#key("F") filter], [#BREAK back to hosts])),
  ("Screens", ([the file browser], [Filter])),
  ("Miscellaneous", ([folder (ends in /)], [path], [#tt("*") matches anything])),
))

// ---------------------------------------------------------------
// CHAPTER 4 — DRIVE SLOTS
// ---------------------------------------------------------------
#chapter(4, "Drive Slots: putting disks in drives")
#sect[Which Drive?]

When you choose a disk image, CONFIG shows what you picked and asks where to put it:

#scr("pick-drive", caption: [Put it in which drive?], side: [Drive slot 1 is the drive the Computer starts from.], label: <fig-pick-drive>)

There are eight *drive slots*. Move the bar with #UP and #DOWN, or press #key("1") to
#key("8"), then:

- #ENTER (or #key("R")) puts the disk in *read-only*: programs can read it but never change
  it;
- #key("W") puts it in *read/write*, so your DOS can save on it;
- #key("E") empties the slot under the bar;
- #BREAK changes your mind and goes back to the file list.

#NOTE[Read-only is the safe choice, and the right one for a disk you share with other
people on a server. Use read/write for your own disks on your own SD card.]

#sect[The Drive Slots Screen]

Back on the Host Slots, press #RIGHT to see every drive at once:

#scr("drives", caption: [LDOS in drive 1, read-only; NEWDOS/80 in drive 2, read/write.], side: [The line under the list shows the full host and path of the disk under the
bar.], label: <fig-drives>)

Each line shows the slot, the mode (R/O or R/W), the disk's name, and its host. Here:

- #key("E") ejects the disk under the bar;
- #key("R") makes it read-only, #key("W") read/write;
- #key("X") ejects every drive at once;
- #LEFT goes back to the Host Slots.

#sect[Drives and Slots]

The Model I's disk system had four drives, numbered 0 to 3. The FujiNet's drive slots 1 to
4 _are_ those drives:

#align(center, sumtable(columns: (1.4in, 1.6in),
  [Drive slot], [The Computer's drive],
  [1], [drive 0 (it boots from this one)],
  [2], [drive 1],
  [3], [drive 2],
  [4], [drive 3],
  [5 to 8], [none]))

So to your DOS, a disk in slot 2 is in drive 1: #tt("DIR :1") lists it.

#note[Slots 5 to 8 hold disks too, but the Computer's disk controller sees only four drives.
Programs that ask the FujiNet for a disk directly can use them.]

#learned(4, (
  ("Keys", ([#ENTER / #key("R") read-only], [#key("W") read/write], [#key("E") eject], [#key("X") eject all], [#LEFT #RIGHT hosts / drives])),
  ("Screens", ([Put it in which drive?], [Drive Slots])),
  ("Miscellaneous", ([R/O], [R/W], [slot 1 = drive 0], [slots 5–8: programs only])),
))

// ---------------------------------------------------------------
// CHAPTER 5 — BOOTING A DOS
// ---------------------------------------------------------------
#chapter(5, "Booting a DOS: BREAK and away")
#sect[Mount and Boot]

When your disks are in their slots, press #BREAK on the Host Slots or Drive Slots screen.
CONFIG *mounts* every drive (tells the FujiNet to open each disk image and get it ready),
showing how each one went:

#side-screen(S("mounting"), caption: [Mounting the drives, then booting from slot 1.], label: <fig-mounting>)

#NOTE[Slot 1 must have a disk in it, or there's nothing to boot: CONFIG says so
and waits.]

Then the Computer starts over, just as if it had been switched on with that disk in drive 0.
With LDOS in slot 1, a moment later:

#scr("ldos", caption: [LDOS 5.3.1, booted from the FujiNet.], label: <fig-ldos>)

HEY MA, IT'S ON THE NET!

If a drive can't be mounted (the image has gone, or a server can't be reached), its line
says *FAIL*. If it was slot 1, CONFIG says so and goes back to the hosts when you press a
key; if it was another drive, the Computer boots anyway when you press a key.

#sect[DOSes That Work]

#note[LDOS 5.3.1 is free to use and copy today. Look for it on the Internet as
"LDOS 5.3.1 for the Model I".]
These DOSes have been booted through the card's firmware, and used:

#sumtable(columns: (1.6in, 1fr),
  [DOS], [What was tried],
  [LDOS 5.3.1], [boot, DIR, FREE],
  [NEWDOS/80 2.0], [boot, COPY a file and run it again],
  [TRSDOS 2.3], [boot, run a program from the disk])


Any other DOS for the Model I that runs on single-density disks should work too.

#sect[Disk Images the FujiNet Reads]

The FujiNet reads one kind of Model I disk image: *JV1*. A JV1 image is single-sided and
single-density: 10 sectors of 256 bytes on every track, as many tracks as the disk had (35,
40 or 80). JV1 images end in *.DSK* or *.JV1*.

#caution[Some Model I images are *JV3* or *DMK*: those can hold double-density disks
(from a doubler) or odd formats. The FujiNet doesn't read them yet. A JV3 image named .DSK
won't boot.]

#sect[Saving Your Work]

A disk mounted *read/write* keeps what you save on it: the FujiNet writes the change into
the image on the SD card or server right away. A disk mounted *read-only* refuses: your DOS
reports a write-protected disk.

#learned(5, (
  ("Keys", ([#BREAK mount and boot], [RESET boot drive 0 again])),
  ("Screens", ([Mounting Drives], [your DOS])),
  ("Miscellaneous", ([mount], [JV1 (.DSK, .JV1)], [single density], [JV3 not yet])),
))

// ---------------------------------------------------------------
// CHAPTER 6 — NEW DISKS AND COPIES
// ---------------------------------------------------------------
#chapter(6, "New Disks and Copies")
#sect[Making a Blank Disk]

To make a new, empty disk image, go into the folder where you want it (on a host you can
write to, like your SD card) and press #key("N"):

#side-screen(S("new-name"), caption: [Name the new disk.], label: <fig-new-name>)

#NOTE[CONFIG adds #tt(".DSK") to the name if you leave it off.]

Type a name and press #ENTER. CONFIG asks which drive to put it in:

#scr("new-drive", caption: [Choose a drive for the new disk.], label: <fig-new-drive>)

Move the bar and press #ENTER. CONFIG creates the image and puts it in that drive.

#note[A blank disk image is like a box of new diskettes: your DOS has to format it
first.]
The new disk is a 35-track JV1: the size of a Model I's own diskette. It's empty, not
formatted: format it with your DOS (FORMAT under LDOS or TRSDOS, for example) before you use
it.


#sect[Copying a Disk]

To copy a disk image from one host to another (say, from a server onto your SD card):

+ Find the disk in the file browser and put the bar on it.
+ Press #key("C"). CONFIG asks where to copy it:

#side-screen(S("copy-host"), caption: [Copy to which host?], label: <fig-copy-host>)

#block[
#set enum(start: 3)
+ Choose the host to copy to and press #ENTER.
+ Find the folder to put it in, and press #key("C") again: "copy here."
]

CONFIG says *COPYING... THIS CAN TAKE A WHILE.* and the FujiNet copies the file itself; the
Computer just waits. #BREAK cancels the copy before it starts.

#learned(6, (
  ("Keys", ([#key("N") new disk], [#key("C") copy / copy here], [#BREAK cancel])),
  ("Screens", ([New disk name], [Copy to which host?])),
  ("Miscellaneous", ([35-track JV1], [format before use])),
))

// ---------------------------------------------------------------
// CHAPTER 7 — THE CARD SETTINGS
// ---------------------------------------------------------------
#chapter(7, "The Card Settings")
#sect[Three Blocks]

The FujiNet's three blocks (the memory, the disk side, and the RS-232 board) can each be
switched on or off. Press #key("K") on the Host Slots, Drive Slots or Information screen:

#scr("card", caption: [The card settings: everything on.], side: [The settings live inside the FujiNet, so they stay put when everything is
switched off.], label: <fig-card>)

For each block, *NOW* says whether it is answering the Computer right now, and *AFTER RESET*
what it will do the next time the Computer starts. Move the bar and press #ENTER (or
#SPACE) to switch the block:

- switching a block *on* takes effect at once, and at every start after;
- switching a block *off* takes effect at the *next reset*, so CONFIG never pulls its own
  memory out from under itself.

#BREAK goes back.

#sect[The Switches Win]

If one of the three switches on the FujiNet is closed, its block shows
*OFF (DIP SWITCH)* under AFTER RESET, and CONFIG won't switch it on: "A DIP switch holds that
block off."

#note[Careful with the disk block! Switch it off and the next start has no disk drives, so
no CONFIG either: just BASIC's MEMORY SIZE?. To get it back, see "If You Switched the Disks
Off" below.]

#sect[When to Change Them]

- Turn *off* the RAM if a program needs a 16K Model I (a few old games do), or you have
  memory in an Expansion Interface.
- Turn *off* the RS-232 board if you have a real one.
- Leave the disk block on: without it there is no CONFIG and no disks.

#sect[If You Switched the Disks Off]

#side-screen(S("card-ei-off"), caption: [The disk block, off from the next reset.], label: <fig-card-ei-off>)

The FujiNet's command port answers whatever the settings say, and BASIC can talk to it. So
if the Computer comes up without its disks:

+ Answer *MEMORY SIZE?* with #ENTER, so BASIC says *READY*. (After RESET you may get
  *READY* straight away.)
+ Type this, which tells the FujiNet "disk block on, now, and from now on":

#typed("OUT 209,66")

#block[
#set enum(start: 3)
+ Press the RESET button at the back of the Keyboard, or turn the Computer off and on. It
  finds its disks again, and CONFIG comes back.
]

#m1screen(S("out-209"), rows: (0, 6), width: 4.0in, float: false)

#learned(7, (
  ("Keys", ([#key("K") card settings], [#ENTER / #SPACE switch], [#key("1")–#key("3") block], [#BREAK back])),
  ("Screens", ([Model I Card Settings],)),
  ("Miscellaneous", ([NOW], [AFTER RESET], [on: at once], [off: at the next reset])),
))

// ---------------------------------------------------------------
// CHAPTER 8 — THE PRINTER AND THE MODEM
// ---------------------------------------------------------------
#chapter(8, "The Printer and the Modem")
#sect[The Printer]

The FujiNet answers at the Model I's printer port, address 37E8H, where the Expansion
Interface's printer connector used to be. So *LPRINT* and *LLIST* in BASIC, and the printer
commands of your DOS, all print on the FujiNet.

#note(dy: -0.2in)[The FujiNet's printer never runs out of paper or ink.]

Try it from BASIC:

#typed("LPRINT \"HELLO FROM MY MODEL I\"")

The FujiNet turns what the Computer prints into a page you can save or print on a modern
printer: open its web page (Chapter 9) and look for the printer. You can choose there which
printer the FujiNet pretends to be.

#sect[The Modem]

The Model I had an optional RS-232 board for talking to a modem. The FujiNet answers on that
board's ports (E8H to EBH) with a *modem* of its own, one that dials Internet addresses instead
of telephone numbers. You drive it with *AT commands*: first #tt("ATNET0") (plain data, no
telnet), then the dial command with a host name and port:

#bas("ATDT BBS.EXAMPLE.ORG:23")

From then on, everything sent to the RS-232 board goes to that address, and whatever comes
back arrives at the board.

#caution(title: "THE MODEM IS STILL UNFINISHED")[
In the firmware this edition describes, the FujiNet's modem has some rough edges on the
Model I:
- It takes each burst of characters as one whole command, so a command must arrive all at
  once. A terminal program that sends a command a key at a time, as you type, won't dial.
- It never answers a command: no OK, no CONNECT. Only NO CARRIER comes, when the far end
  hangs up.
- #tt("+++") doesn't work, so there is no hanging up but to switch off or reset.
- A reply of more than 256 characters at once is cut short. Typing back and forth is fine;
  a long web page or a full screen from a bulletin board is not.]

#note[The Programmer's Manual has a terminal program in BASIC that works around all of this.]

#learned(8, (
  ("Statements", ([LPRINT], [LLIST])),
  ("Commands", ([ATNET0], [ATDT host:port])),
  ("Miscellaneous", ([printer port 37E8H], [RS-232 board E8H–EBH], [NO CARRIER])),
))

// ---------------------------------------------------------------
// CHAPTER 9 — KEEPING UP TO DATE
// ---------------------------------------------------------------
#chapter(9, "The Web Page, Updates and Lights")
#sect[The FujiNet's Web Page]

The FujiNet has a web page of its own. On any computer, tablet or telephone on the same
network, type the FujiNet's IP address (press #key("C") in CONFIG to see it) into a web
browser. The page shows the FujiNet's settings, its host and drive slots, the printer's
pages, and more.

#note(dy: -0.2in)[Bookmark it. You'll be back.]

#sect[Updating the Firmware]

The FujiNet's firmware gets better all the time. To update it:

+ Get the firmware for the *TRS-80 Model I* FujiNet (its board name is
  *fujiversal-trs80m1*) from fujinet.online.
+ Plug the FujiNet's USB-C into a computer and flash it with the FujiNet flasher, as for any
  FujiNet.
+ That's all. The firmware file carries the card's bus controller too: the next time the
  FujiNet starts, it brings the bus controller up to date by itself, once.

#sect[The Lights]

#sumtable(columns: (1.5in, 1fr),
  [Light], [Means],
  [status, white], [the FujiNet is on your WiFi network],
  [status, orange flicker], [the FujiNet is busy with the Computer: a disk sector, a printer line, a network read],
  [status, dark], [no network yet (Chapter 1), or no power],
  [red], [a message is passing between the Computer's bus and the FujiNet])

#sect[The Buttons]

- *RESET* (the button on top) starts the whole FujiNet over, as if you had unplugged it.
- The three *pinholes* are for firmware developers: BOOTSEL and the ESP32's BOOT and EN. You
  won't need them unless someone helping you asks.

#learned(9, (
  ("Places", ([the web page], [fujinet.online])),
  ("Lights", ([white], [orange flicker], [red])),
  ("Miscellaneous", ([firmware], [fujiversal-trs80m1], [RESET button])),
))

// ---------------------------------------------------------------
// TROUBLESHOOTING
// ---------------------------------------------------------------
#front-head("Troubleshooting", bar: true)
#A("m1-keyboard.png", caption: "Don't panic", width: 2.6in)

Most problems have a simple cause. Find yours in the table, and try the cure.

#sumtable(columns: (2.1in, 1fr),
  [Symptom], [Cure],
  [The Computer won't start; the screen is junk or blank],
  [Turn everything off. The ribbon is probably upside down: stripe to the *left* seen from
  the back. Do the meter test in Setting Up the System.],
  [MEMORY SIZE? instead of CONFIG],
  [The Computer didn't find the FujiNet. Is the FujiNet powered (status light)? Is the
  ribbon on firmly, the right way round? Is the EI switch open?],
  [NEEDS 32K. R: TURN ON THE CARD'S RAM],
  [Press R. If nothing happens, the RAM switch is closed: open it, or turn the Computer off
  and on.],
  [CONFIG says CONTACTING FUJINET... and stops there],
  [The FujiNet is still starting, or the card's bus controller can't reach it. Wait ten
  seconds; then press the FujiNet's RESET and turn the Computer off and on.],
  [WIFI NOT CONNECTED on the top line],
  [Press C, then S, and choose your network. Check the password.],
  [A host shows nothing, or an error, when opened],
  [Check the name in the host slot. Is the FujiNet on the network? Try SD to rule out the
  network.],
  [A drive says FAIL when mounting],
  [The image is gone, or its server can't be reached. Put the disk in again.],
  [The DOS won't boot, or reports errors on every disk],
  [The image is probably JV3 or DMK, not JV1. Use a JV1 image.],
  [The DOS says the disk is write-protected],
  [The drive is mounted R/O. Press W on the Drive Slots screen.],
  [A key in CONFIG does nothing],
  [CONFIG takes each key once, until you let go of it. Press it again, a little more
  firmly.],
  [You want CONFIG back],
  [Turn the Computer off and on. RESET only boots drive 0 again.],
  [Two things answer at once with an Expansion Interface plugged in],
  [Close the FujiNet's switch for each thing the Expansion Interface does.])

// ---------------------------------------------------------------
// APPENDIX OPENER
// ---------------------------------------------------------------
#{
  bar-on.update(false)
  pagebreak()
}
#[#toc-mark("part", none, "Appendix")]
#v(1.6in)
#grid(columns: (3.4in, 1fr), column-gutter: 0.2in,
  if use-art { align(center, {
    image("/images/m1-keyboard.png", width: 3.2in)
    v(3pt)
    caption-text("If this bothers you, we'll have it removed.")
  }) } else { [] },
  {
    text(font: f-head, weight: 700, size: 30pt, "Appendix:")
    v(0.1in)
    set text(font: f-head, weight: 700, size: 16pt)
    [A. Pin Connections for the Expansion Edge \
     B. Interface Specifications \
     C. Summary of CONFIG]
  })

// ---------------------------------------------------------------
// APPENDIX A — PIN CONNECTIONS
// ---------------------------------------------------------------
#let edge-fig-side = {
  let w = 0.152in
  let pad(n) = box(width: w * 0.86, height: 0.22in, stroke: 0.5pt + ink, fill: rgb("#e8e2c8"),
    align(center + horizon, text(font: f-sans, size: 4.6pt, str(n))))
  place(left, dx: side-dx, block(width: side-w, align(center, {
    text(font: f-sans, weight: 700, size: 7pt, "THE EDGE, SEEN FROM THE BACK")
    v(3pt)
    stack(spacing: 2.5pt,
      stack(dir: ltr, spacing: w * 0.14, ..range(20).map(i => pad(2 * i + 1))),
      stack(dir: ltr, spacing: w * 0.14, ..range(20).map(i => pad(2 * i + 2))))
    v(2pt)
    text(font: f-sans, size: 6.5pt, [#text(font: f-body, sym.arrow.l) stripe here #h(1fr) far end #text(font: f-body, sym.arrow.r)])
  })))
}
#ruled-head("Appendix A:", sub: "Pin Connections for the Expansion Edge", bar: false)

#edge-fig-side
The Model I's expansion edge has 40 contacts, two rows of 20 at 0.1-inch spacing, numbered
by Tandy as in its _Technical Reference Handbook_ (26-2103): seen from the back of the
Keyboard, the odd pins on top, pin 1 at the left.



A straight ribbon can't give socket pin _n_ = edge pin _n_, so the FujiNet's socket carries
the edge's pins swapped in pairs: socket 1 is edge 2, socket 2 is edge 1, socket 3 is edge 4,
and so on.
#let pins = (
  (1, 2, "SYSRES*", "system reset in"), (2, 1, "RAS*", "not used"),
  (3, 4, "A10", "address in"), (4, 3, "CAS*", "not used"),
  (5, 6, "A13", "address in"), (6, 5, "A12", "address in"),
  (7, 8, "GND", "ground"), (8, 7, "A15", "address in"),
  (9, 10, "A14", "address in"), (10, 9, "A11", "address in"),
  (11, 12, "OUT*", "port write in"), (12, 11, "A8", "address in"),
  (13, 14, "INTAK*", "interrupt acknowledge in"), (14, 13, "WR*", "memory write in"),
  (15, 16, "MUX", "not used"), (16, 15, "RD*", "memory read in"),
  (17, 18, "D4", "data"), (18, 17, "A9", "address in"),
  (19, 20, "D7", "data"), (20, 19, "IN*", "port read in"),
  (21, 22, "D1", "data"), (22, 21, "INT*", "interrupt out (open drain)"),
  (23, 24, "D6", "data"), (24, 23, "TEST*", "not used"),
  (25, 26, "D3", "data"), (26, 25, "A0", "address in"),
  (27, 28, "D5", "data"), (28, 27, "A1", "address in"),
  (29, 30, "D0", "data"), (30, 29, "GND", "ground"),
  (31, 32, "D2", "data"), (32, 31, "A4", "address in"),
  (33, 34, "A3", "address in"), (34, 33, "WAIT*", "wait out (open drain, unused)"),
  (35, 36, "A7", "address in"), (36, 35, "A5", "address in"),
  (37, 38, "A6", "address in"), (38, 37, "GND", "ground"),
  (39, 40, "A2", "address in"), (40, 39, "+5V / GND", "not connected"),
)
#let by-edge = pins.sorted(key: p => p.at(1))
#full-width(block(breakable: false, sumtable(columns: (0.5in, 0.6in, 0.85in, 1.85in, 0.35in, 0.5in, 0.6in, 0.85in, 1.85in), inset: (x: 4pt, y: 2.4pt),
  [Edge], [Socket], [Signal], [FujiNet], [], [Edge], [Socket], [Signal], [FujiNet],
  ..range(20).map(i => {
    let a = by-edge.at(i)
    let b = by-edge.at(i + 20)
    (str(a.at(1)), str(a.at(0)), a.at(2), a.at(3), [], str(b.at(1)), str(b.at(0)), b.at(2), b.at(3))
  }).flatten())))

#v(0.6em)
#full-width[
An asterisk marks a signal that is active when low. Pin 39 is +5 volts on the earliest
Keyboard boards (revisions A to E) and ground on later ones, so the FujiNet leaves it
unconnected and takes its power from USB-C instead. Every input meets a 3.3-volt buffer
right at the socket, so the FujiNet never loads the Computer's bus with more than one
input per line.
]


// ---------------------------------------------------------------
// APPENDIX B — INTERFACE SPECIFICATIONS
// ---------------------------------------------------------------
#ruled-head("Appendix B:", sub: "Interface Specifications")

#sect[What the FujiNet Answers]

#sumtable(columns: (1.35in, 1fr, 0.8in),
  [Address], [What], [Block],
  [8000H–FFFFH], [32K of memory], [RAM],
  [37E0H–37E3H], [read: the interrupt latch (heartbeat, disk); write: drive select], [EI],
  [37E8H–37EBH], [the printer's status and data], [EI],
  [37ECH–37EFH], [the FD1771 disk controller; drives 0–3 are slots 1–4], [EI],
  [ports E8H–EBH], [the RS-232 board, as the FujiNet's modem], [RS-232],
  [ports D0H–D3H], [the FujiNet's own command port (see the Programmer's Manual)], [always])

#note(dy: -1.4in)[The heartbeat is the Expansion Interface's 40-times-a-second interrupt, which
DOSes use for their clocks.]

#sect[The Card]

#sumtable(columns: (1.35in, 1fr),
  [Item], [Specification],
  [Bus controller], [Raspberry Pi RP2354B, on the Computer's bus through 3.3-volt buffers],
  [FujiNet], [Espressif ESP32-S3, 16 MB flash, 8 MB PSRAM; WiFi 802.11 b/g/n, 2.4 GHz],
  [Storage], [microSD card slot],
  [Power], [USB-C, 5 volts; about 0.53 amp at its busiest; use a 1-amp charger or larger],
  [Interface], [40-wire flat ribbon to the expansion edge; 15 cm (6 in) recommended, 30 cm at most],
  [Case], [105 × 81 × 19 mm, printed plastic],
  [Board], [100 × 76 mm, four layers],
  [Disk images], [JV1 (.DSK, .JV1), single density, 35 to 80 tracks; new disks 35 tracks],
  [Controls], [RESET button; RAM, EI and RS-232 switches],
  [Lights], [status (white / orange), red link light])

// ---------------------------------------------------------------
// APPENDIX C — SUMMARY OF CONFIG
// ---------------------------------------------------------------
#ruled-head("Appendix C:", sub: "Summary of CONFIG", bar: false)

#let keytable(title, ..rows) = block(breakable: false, above: 0.9em, below: 0.4em, {
  text(font: f-head, weight: 700, size: 11pt, title)
  v(-0.2em)
  sumtable(columns: (1.05in, 1fr), [Key], [Does], ..rows)
})

#full-width(grid(columns: (1fr, 1fr, 1fr), column-gutter: 0.3in,
  {
  keytable("Host Slots",
    [#UP #DOWN], [move the bar; past slot 8 to the drives],
    [#key("1")–#key("8")], [jump to a slot],
    [#ENTER], [open the host (edit it if empty)],
    [#key("E")], [edit the slot],
    [#RIGHT], [the Drive Slots],
    [#key("C")], [information and WiFi],
    [#key("K")], [card settings],
    [#BREAK], [mount every drive and boot slot 1])
  keytable("Drive Slots",
    [#UP #DOWN], [move the bar; past slot 1 to the hosts],
    [#key("1")–#key("8")], [jump to a slot],
    [#key("E")], [eject],
    [#key("R") / #key("W")], [read-only / read/write],
    [#key("X")], [eject every drive],
    [#LEFT], [the Host Slots],
    [#key("C") / #key("K")], [information / card settings],
    [#BREAK], [mount every drive and boot slot 1])
  },
  {
  keytable("File Browser",
    [#UP #DOWN], [move the bar; past the ends to turn the page],
    [#ENTER], [open a folder, or choose a disk],
    [#LEFT], [up one folder],
    [#RIGHT #key(">") #key(".")], [next page],
    [#key("<") #key(",")], [previous page],
    [#key("F")], [filter],
    [#key("N")], [new disk],
    [#key("C")], [copy (when copying: copy here)],
    [#BREAK], [back to the hosts])
  keytable("Put It in Which Drive?",
    [#key("1")–#key("8") #UP #DOWN], [choose a slot],
    [#ENTER / #key("R")], [mount read-only (new disk: create)],
    [#key("W")], [mount read/write],
    [#key("E")], [eject],
    [#BREAK], [back to the files])
  },
  {
  keytable("Editing a Line",
    [#LEFT], [rub out],
    [#ENTER], [done],
    [#BREAK], [cancel: put the old text back])
  keytable("Information · Card Settings",
    [#key("S") / #key("R")], [change WiFi / reconnect],
    [#ENTER / #SPACE], [switch a block],
    [#key("1")–#key("3")], [choose a block],
    [#BREAK], [back])
  }))

#v(0.4em)
#text(size: 9pt)[#CLEAR does what #BREAK does everywhere in CONFIG.]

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
