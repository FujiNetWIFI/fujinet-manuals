# FujiDOS Owner's Manual & Programming Guide for the Color Computer

How to use FujiDOS, the disk operating system in ROM for the TRS-80 Color Computer with a FujiNet: starting it, its four drive slots, every disk command, the disk files every Disk BASIC knows, and the words that only FujiDOS knows — network files, JSON, XML and HTML queries, printing to the FujiNet, and QR codes. The last section goes inside the ROM.

This is the wiki edition of the *FujiDOS Owner's Manual & Programming Guide*.

**Preliminary edition for FujiDOS 1.3**

## Contents

- [About This Book](#about-this-book)

**Section I. The Disk System**

- [1. Meet FujiDOS](#1-meet-fujidos)
- [2. Putting FujiDOS in Its Place](#2-putting-fujidos-in-its-place)
- [3. Four Drives and Then Some](#3-four-drives-and-then-some)
- [4. You're the Boss](#4-youre-the-boss)
- [5. Say It Again](#5-say-it-again)

**Section II. The Disk Program**

- [6. One Thing at a Time](#6-one-thing-at-a-time)
- [7. A More Direct Approach](#7-a-more-direct-approach)
- [8. Ask the FujiNet](#8-ask-the-fujinet)
- [9. A File Called N:](#9-a-file-called-n)
- [10. Picking Out the Plums](#10-picking-out-the-plums)
- [11. Paper, Squares and Speed](#11-paper-squares-and-speed)
- [12. Six Programs to Try](#12-six-programs-to-try)

**Section III. Technical Information**

- [13. Inside FujiDOS](#13-inside-fujidos)
- [14. How Much Can One Disk Hold?](#14-how-much-can-one-disk-hold)
- [Appendix A. Error Messages](#appendix-a-error-messages)
- [Appendix B. Reserved Words](#appendix-b-reserved-words)
- [Appendix C. Network Error Codes](#appendix-c-network-error-codes)
- [Appendix D. Quick Reference](#appendix-d-quick-reference)
- [Appendix E. Troubleshooting](#appendix-e-troubleshooting)
- [Appendix F. Version History](#appendix-f-version-history)

---

> **WARNING**
>
> Before inserting or removing the FujiNet — or any Program Pak (TM) — be sure the Computer is OFF. Otherwise, the FujiNet or the Computer could be damaged.

> **PRELIMINARY**
>
> This edition describes FujiDOS 1.3, released December 16, 2026. FujiDOS is young and growing; a newer version may know more words than this book does. Every screen in this book was copied, byte for byte, from a Color Computer running the FujiDOS 1.3 ROM. When this book and your Computer disagree, believe the Computer — and tell us, so the next edition can catch up.

*FujiNet FujiDOS Owner's Manual & Programming Guide* for the TRS-80 (R) Color Computer. Preliminary edition. Copyright 2026 the FujiNet contributors, released under the GNU General Public License v3 as part of the fujinet-manuals repository. Copy it for a friend.

This book is typeset in loving tribute to the Radio Shack *Color Computer Disk System Owner's Manual & Programming Guide* (1981). TRS-80, Color Computer, Program Pak and Radio Shack are trademarks of Tandy Corporation; OS-9 is a trademark of Microware. FujiNet is a community project and is not affiliated with, endorsed by, or sponsored by either company or their successors.

**FujiDOS** is by Rich Stephens, and it is almost entirely **HDB-DOS**: Copyright 2004 Boisy G. Pitre, its source begun as a 2002 disassembly of Roger Krupski's binary, with work by Robert Gault, David Ladd and Darren Atkinson, who also wrote the DriveWire read and write routines. **Disk Extended Color BASIC** is Tandy's, under license from Microsoft and Microware. **FlexiKey** is Copyright 1984 Colin J. Stearman, from *The Rainbow*, October 1984.

FujiDOS lives at github.com/RichStephens/fujidos-coco; HDB-DOS and its full history live in the NitrOS-9 project's ToolShed.

---


## About This Book

This book shows you how to read and write on a disk with FujiDOS — and
how to read and write on the network, which FujiDOS treats as one more
kind of disk. When we wrote it, we had three groups of people in mind.

**The first group includes all of you who already know Disk
Extended Color BASIC.** You'll find your old friends here, unchanged:
`DIR`, `SAVE`, `OPEN`, `FIELD`. Skim Section I for
what is new — drive numbers up to 255, the FujiNet's drive slots, the
line-recall keys — then go straight to Chapters 8 through 11, where the
FujiNet words live.

**The second group is those of you who have never kept a program
on a disk.** Read Section I from the start. It tells you how to start
FujiDOS and what every disk command does, with nothing assumed. You
don't need to know anything about programming to read it.

**The third group is the programmers.** Section II is yours: the
two kinds of disk file every Disk BASIC knows, then network files —
web pages, JSON, XML, raw TCP connections — opened with the same
`OPEN` statement and read with the same `LINE INPUT #`.
Section III goes inside the ROM, for machine-language programmers.

### Why FujiDOS?

Your Color Computer's disk system was designed in 1981 for four floppy
drives. A FujiNet has no floppy drives at all. It has a microSD card and
the whole of the network behind it, and it hands your Computer whatever
disk you like, as if it were in a drive.

The disk ROM that does the talking is **HDB-DOS**, which has spoken
DriveWire to disk servers for twenty years. **FujiDOS** is HDB-DOS
with one more thing added: words for everything a FujiNet can do that a
disk drive can't. With FujiDOS your BASIC program can ask the FujiNet for
the time, read a web page a line at a time, pick one value out of a JSON
reply, draw a QR code, or go back to the FujiNet's CONFIG program — each
with a single word.

> **A NOTE ON NAMES**
>
> The project is called FujiDOS; the ROM
> introduces itself on the screen as `FUJI-DOS`. They are the same
> thing. "HDB-DOS" in this book means the disk system FujiDOS is built on,
> and "Disk BASIC" means the part of it Tandy wrote in 1981.

### How to Use This Book

Appendix D gathers every command on a few pages. When you want to know exactly what
one word does, look it up in the index: every command has a card, like
this one, with what you type and the errors it can give:

#### TIME$

*Layer: FujiDOS*

```
TIME$
```

Errors: none — `""` if the FujiNet doesn't answer

The FujiNet's clock,
as `HH:MM:SS`. Chapter 8.

What you type is set `LIKE THIS`. On a card, the parts you choose
are in `italic`. The screens in this book were copied, byte for
byte, from a Color Computer running FujiDOS 1.3, and set in the
Computer's own characters, exactly as it drew them.

## Section I. The Disk System

FujiDOS is a disk operating system: it puts files on disks and takes
them off again. The FujiNet supplies the disks — four drives of them,
from the network or a microSD card, each holding as many as 256 disks.

This section shows you how to start FujiDOS, how its drives are
arranged, and every command for keeping programs on them. You don't
need to know anything about programming to read it.

## 1. Meet FujiDOS

### Three Layers in One ROM

FujiDOS is a 16K ROM that your Color Computer finds in its cartridge
slot when you turn it on, just as it would find a Radio Shack disk
controller's ROM. Inside are three layers, each built on the one below:

- **FujiDOS** (Rich Stephens, 2026) — The FujiNet words: `CONFIG`, `TIME$`, `FINFO`, network files, JSON queries, `QRCODE`, and the rest. Chapters 3 and 8–11.
- **HDB-DOS 1.5** (Boisy Pitre and friends, 2002–2004) — Talks DriveWire to the FujiNet instead of driving floppies. Drives 0–255, `DRIVE #`, `RUNM`, FlexiKey. Chapters 3–5.
- **Disk Extended Color BASIC 1.1** (Tandy, 1981–1982) — Files, directories, `SAVE`, `LOAD`, `OPEN`, `FIELD`: the disk system every CoCo owner knows. Chapters 4, 6, 7.

Every Disk BASIC program you own runs under FujiDOS. Every HDB-DOS trick
still works. The FujiNet words are simply more words — and since the
Color Computer's BASIC has no room left for new keywords, they are spelled
out in plain letters, a fact that matters in Chapter 8.

### The Five ROMs

FujiDOS comes in five ROM images. They differ only in how they reach the
FujiNet: through a **Becker port** — a simple data port that some
cartridges and every Color Computer emulator provide — or through the
Computer's own **SERIAL I/O** jack, the "bit-banger".

| ROM image | For |
|---|---|
| `fujidos.rom` | The Becker port, on a Color Computer 2 or 3 |
| `fujidos-bitbanger-coco1.rom` | The serial port of a Color Computer 1, at 38,400 bps |
| `fujidos-bitbanger-coco2.rom` | The serial port of a Color Computer 2, at 57,600 bps |
| `fujidos-bitbanger-coco3.rom` | The serial port of a Color Computer 3, at 115,200 bps |
| `fujidos-bitbanger-27c512.rom` | All three serial ROMs in one 64K EPROM, for the serial-port FujiNet cartridge |

Chapter 2 tells you which one your FujiNet needs and how to put it there.
Everything else in this book is the same for all five, except where it
says otherwise.

### Turning It On

With the FujiNet in the cartridge slot and its disk image in drive 0, turn
on your television and then your Computer. On a Color Computer 2 you'll
see this:

In the screens in this book, a lower-case letter is inverse video, and block graphics, such as the cursor, are drawn with block characters.

```
DISK EXTENDED COLOR BASIC 1.1
COPYRIGHT (C) 1982 BY TANDY
UNDER LICENSE FROM MICROSOFT

FUJI-DOS 1.3 BECKER COCO 3

OK
█
```

*Figure 1. FujiDOS on a Color Computer 2. The Becker ROM says COCO 3 here too.*

The last line is FujiDOS introducing itself. You'll hear one short beep
as it does. A Color Computer 3 shows its own Disk BASIC banner above the
same line:

```
DISK EXTENDED COLOR BASIC 2.1
COPR. 1982, 1986 BY TANDY
UNDER LICENSE FROM MICROSOFT
AND MICROWARE SYSTEMS CORP.

FUJI-DOS 1.3 BECKER COCO 3

OK
```

*Figure 2. FujiDOS on a Color Computer 3.*

The sign-on line tells you three things: the FujiDOS version (`1.3`),
how it reaches the FujiNet (`BECKER` for the Becker port, `DW3`
for the serial port), and the machine the ROM was built for. The Becker
ROM was built for the Color Computer 3 and checks at power-up which
machine it is really in, so it says `COCO 3` on a Color Computer 2
too. The serial ROMs say `DW3 COCO 1`, `DW3 COCO 2` or
`DW3 COCO 3`.

> **IS IT FUJIDOS?**
>
> If the last line says `HDB-DOS`
> instead, your cartridge has the plain HDB-DOS ROM. Everything in Chapters
> 4–7 still works; the FujiNet words of Chapters 3 and 8–11 answer
> `?SN ERROR`. Chapter 2 tells you how to get FujiDOS.

### AUTOEXEC.BAS

After the beep, FujiDOS reads drive 0. If the disk there has a BASIC
program named `AUTOEXEC.BAS`, FujiDOS loads it and runs it — this is
how a disk can start itself. If there is no such program, you get
`OK`.

To start *without* running `AUTOEXEC.BAS`, hold down
**SHIFT** as you turn the Computer on, until `OK` appears.
FujiDOS then doesn't read the disk at all.

`AUTOEXEC.BAS` runs only at power-up. Pressing the **RESET**
button gives you `OK` without the sign-on, the beep or the program;
it keeps the drive settings you've made (Chapter 3) and the program in
memory. A machine-language `AUTOEXEC.BIN` is never run.

### If the FujiNet Doesn't Answer

The two kinds of ROM behave differently here, and it's worth knowing
which you have.

**With a serial-port ROM**, FujiDOS waits about a second and a half
for the FujiNet. If nothing comes, it gives up quietly and prints
`OK`; a disk command later gives `?IO ERROR`.

**With the Becker-port ROM** there is no time limit: FujiDOS waits for
an answer as long as it takes. If the FujiNet isn't there — it's still
starting, or its Becker connection is down — the Computer stops after the
beep, with no `OK`, and **BREAK** does nothing. Press
**RESET** once the FujiNet is ready, or turn the Computer off and on
again. Holding **SHIFT** at power-up skips the disk read and gets you
to `OK` regardless. The same is true later: with the Becker ROM, any
command that waits for the FujiNet waits for good if it never answers.

## 2. Putting FujiDOS in Its Place

### Which ROM?

How FujiDOS gets into your Computer depends on how your FujiNet
connects to it.

**A FujiNet cartridge that plugs into the slot and talks over the
cartridge bus** — the newer kind, still a prototype as this is written —
carries FujiDOS inside its own firmware. There is nothing to install: the
cartridge answers the Computer with the Becker-port ROM, and updating the
FujiNet's firmware brings you the newest FujiDOS.

**The serial-port FujiNet cartridge** — the **CoCoFuji** Rev000
or Rev0000, with its short cable to the **SERIAL I/O** jack — boots
from an EPROM in a socket inside the case. It came with HDB-DOS. To have
FujiDOS you replace that chip with one holding FujiDOS, as this chapter
describes.

**An emulator** — the FujiNet Go CoCo Desktop, XRoar, MAME — joined
to a FujiNet running on your computer uses the Becker-port ROM,
`fujidos.rom`.

### Update the FujiNet First

FujiDOS asks more of the FujiNet than HDB-DOS ever did. Before you
change ROMs, update the FujiNet's own firmware with the FujiNet flasher
from `fujinet.online`. Network files (Chapter 9) need a firmware
built on or after November 28, 2026; XML and HTML parsing, plain-ASCII
query results and the reason for a failed `OPEN` (Chapter 10) need
firmware newer than release 1.6.1.

### Getting the ROM Images

Every FujiDOS release is on its project page,
`github.com/RichStephens/fujidos-coco`, under *Releases*. The
files carry the version in their names:

```
fujidos-1.3.rom
fujidos-bitbanger-coco1-1.3.rom
fujidos-bitbanger-coco2-1.3.rom
fujidos-bitbanger-coco3-1.3.rom
fujidos-bitbanger-27c512-1.3.rom
fdtests-1.3.dsk
```

The last one is a disk of six FujiDOS programs, which Chapter 12 prints
and explains. Copy it to your FujiNet's microSD card; you'll want it.

### The Serial-Port Cartridge

The serial-port cartridge holds a 27C512 — a 64K EPROM — and the two DIP
switches on its edge choose which 16K quarter of the chip your Computer
sees. The same switches tell the FujiNet how fast to talk.
`fujidos-bitbanger-27c512.rom` is a 64K image laid out for exactly
this chip:

| Bank | Computer | Speed | SW1-1 SW1-2 |
|---|---|---|---|
| `$0000` | Color Computer 1 | 38,400 | ON  ON |
| `$4000` | Color Computer 2 | 57,600 | OFF  ON |
| `$8000` | Color Computer 3 | 115,200 | ON  OFF |
| `$C000` | (blank) |  | OFF  OFF |

> **KEEP THE ORIGINAL CHIP**
>
> The chip your cartridge came with
> has HDB-DOS for the Dragon 32 and 64 in its fourth bank. FujiDOS has no
> Dragon version, and that bank is blank in the FujiDOS image. If you have
> a Dragon, keep the old chip.

You can make the new chip two ways: with an EPROM programmer, or with a
**One ROM**, a small board that takes the place of the chip.
FujiDOS has been tested both ways: with a One ROM Fire 28 C in a 512K
Color Computer 3, and from an EPROM in a Color Computer 1, a Color
Computer 2 and a 2-megabyte Color Computer 3 with a GIME-Z.

> **CAUTION**
>
> Turn the Computer OFF and unplug the cartridge
> before opening it. Handle the chip by its ends; touch something grounded
> first.

### With an EPROM Programmer

1. Write the whole 64K file, `fujidos-bitbanger-27c512-1.3.rom`, to a
   27C512 or a compatible chip such as the Winbond W27C512, and verify it.
   A UV-erasable EPROM has to be erased first; the programmer erases a
   W27C512 by itself.
2. Fit the chip in the cartridge's socket with its notch matching the
   socket's notch.
3. Set the two switches for your Computer, from the table.

### With a One ROM

A 28-pin One ROM (`onerom.org`) takes the place of the chip. It has
to be set up as a **27512**, so that it reads the two bank lines
the switches drive.

1. Solder a row of 14 pins along each long edge, from the underside. The
   small block of holes at the end isn't needed.
2. With the Computer off, connect the One ROM to a personal computer by
   USB.
3. In a Chromium-based browser open `onerom.org/web`, choose the
   *Custom ROM Image* tab, and set:

|  |  |
|---|---|
| Model, PCB Revision | your board, for example Fire and Fire 28 C |
| Upload ROM Image | `fujidos-bitbanger-27c512-1.3.rom` |
| File Format | Binary |
| ROM Type | 27512 |
| Size Handling | None |

4. Click *Connect* and choose One ROM, then *Build Firmware*,
   then *Program*.
5. Unplug the USB cable, fit the One ROM with pin 1 at the socket's notch,
   and set the switches for your Computer.

A One ROM Fire can also be written with the Raspberry Pi
`picotool`: click *Save Firmware* instead of *Program*,
then, with your file's name in place of `firmware.bin`:

```
sudo picotool reboot -u --vid 0x1209 --pid 0xf542
sudo picotool load -v -x firmware.bin -t bin -o 0x10000000
```

The first command isn't needed if the One ROM already shows up as
"RP2350 Boot".

### On an Emulator

The **FujiNet Go CoCo Desktop** has FujiDOS built in, and a FujiNet
too; there's nothing to set up. As this is written it carries FujiDOS
1.0, which lacks `FINFO` and `FUJIEXP`; everything else in this
book works the same.

Any other emulator with a **Becker port** — XRoar and MAME both have
one — can run FujiDOS against a FujiNet running on your computer
(FujiNet-PC). Give the emulator `fujidos-1.3.rom` as the ROM of a
Disk BASIC (*RS-DOS*) cartridge, and turn its Becker port on. In
XRoar the options for this are `-cart-type rsdos`,
`-cart-rom` and `-cart-becker`; the FujiNet listens on port
65504, which is the Becker port's usual number.

## 3. Four Drives and Then Some

### The FujiNet's Drive Slots

A FujiNet has four **drive slots**, numbered 0 to 3. Each holds one
**disk image** — a file, on the FujiNet's microSD card or on a
server somewhere on the network, that contains the sectors of a disk.
The FujiNet's CONFIG program is where you put images in slots: pick a
host, pick a file, pick a slot. (The *Getting Started* manual walks
you through it.)

FujiDOS reads and writes those images as if they were diskettes in a
drive. The slot settings are kept in the FujiNet, so they are still there
the next time you turn it on.

### Two Kinds of Drive Number

A Radio Shack disk system had drives 0 to 3, and that was that. FujiDOS
has two kinds of drive number, and it's worth getting them straight now:

- **The slot** — which of the FujiNet's four drive slots FujiDOS is
  using. You choose it with `DRIVE #`. It starts at 0.
- **The disk** — which disk *inside that slot's image*. You
  choose it the way you always chose a drive: `DRIVE 1`,
  `DIR 1`, `SAVE "GAME:1"`. It runs from 0 to 255.

An ordinary disk image holds one disk, disk 0. So most of the time the
slot is the only number that matters, and every command you knew works on
"drive 0" as before.

### Several Disks in One Image

A disk image is just the disk's sectors, one after another: 630 of them,
161,280 bytes. HDB-DOS was written for hard disks, and it treats a bigger
image as *several* disks laid end to end. Disk 0 is the first 630
sectors, disk 1 the next 630, and so on, up to disk 255.

*Slot 1: /TWO.DSK, holding 2 disks, numbered 0 to 1.*

So an image twice the usual size holds disks 0 and 1. FujiDOS can't make
such an image itself; you make it on a personal computer by joining
`.DSK` files end to end (`cat a.dsk b.dsk > two.dsk` on Linux or
a Mac, `copy /b a.dsk+b.dsk two.dsk` in Windows). A disk that is all
`$FF` bytes is an empty, ready-to-use disk.

```
DRIVE #1
OK
10 PRINT "I LIVE ON DISK 1"
SAVE "HELLO:1"
OK
DIR 1

HELLO   .BAS  1
DRIVE=1  FREE=67
OK
DIR 2
?IO ERROR
OK
```

*Figure 3. Disk 1 of a two-disk image in slot 1.*

Asking for a disk past the end of the image gives `?IO ERROR`, as
`DIR 2` did in Figure 3. The FujiNet won't make the image longer by
itself.

### Choosing a Slot

#### DRIVE \#

*Layer: HDB-DOS*

```
DRIVE #slot
```

Errors: ?FC if `slot` is over 255

Makes `slot` the
FujiNet drive slot that FujiDOS uses from now on. It closes any open
files and makes disk 0 the current drive. A FujiNet has slots 0 to 3.

```basic
DRIVE #1
DIR
DRIVE #0
```

Nothing on the screen tells you which slot you're using; FujiDOS
remembers it until you change it, press **RESET** (which keeps it),
or turn the Computer off (which puts it back to 0). `COPY` can reach
into other slots without changing it — see *Copying Between Slots*,
below.

### Making Disks on the SD Card

These three commands work on the FujiNet's microSD card and drive slots.
For the first two, the FujiNet needs a host named `SD` — capital S,
capital D — in its host list, as it has unless you've changed it. A
`#` in front of the drive number is what tells FujiDOS you mean a
slot; without it, `DSKINI` and `BACKUP` are Disk BASIC's own
(Chapter 4).

#### DSKINI \#

*Layer: FujiDOS*

```
DSKINI #slot,"name"
```

Errors: ?FC slot over 3 or name not 1–100 characters; ?AE already on the card; ?IO no `SD` host

Makes a new,
empty disk image `name.DSK` in the top folder of the SD
card and puts it in `slot`, ready to read and write.
`.DSK` is added unless the name already ends with it.

#### BACKUP \#

*Layer: FujiDOS*

```
BACKUP #from TO #to
```

Errors: ?FC slot over 3, or the same slot twice; ?AE already on the card; ?IO slot empty, or no `SD` host

Copies
the whole image in slot `from` to the top folder of the SD card,
under the same file name, and puts the copy in slot `to`.

`BACKUP #` is how you keep a disk you found on the network: put it
in a slot with CONFIG, then back it up to the card. The copy goes in with
the same access as the original — a read-only original gives a read-only
copy. Since the copy keeps its name, backing up an image that is already
in the card's top folder gives `?AE ERROR`.

### Copying Between Slots

#### COPY :\#

*Layer: FujiDOS*

```
COPY "file:#from" TO "file:#to"
COPY "file:#from" TO #to
```

Errors: ?FC slot over 3; ?NE; ?AE; ?IO

Copies one file from disk 0 of the image in
slot `from` to disk 0 of the image in slot `to`. With
`TO #` the copy keeps its name.

A name without `:#` is on the current slot and drive, as always, so
`COPY "GAME:#1" TO "GAME"` copies from slot 1 into the disk
you're using. If the file already exists in the other slot, FujiDOS asks
`OVERWRITE? (Y/N)` (in a program it just overwrites).

```
DSKINI #2,"MYDISK"
OK
COPY "WEATHER.BAS:#1" TO #2
OK
BACKUP #1 TO #3
OK
DRIVE #2:DIR:DRIVE #0

WEATHER .BAS  1
DRIVE=0  FREE=67
OK
```

*Figure 4. A new disk, a copy into it, and a backup.*

In Figure 4 the image in slot 1 was `/LIBRARY/TOOLS.DSK`; the backup
made `/TOOLS.DSK` and put it in slot 3.

### Back to CONFIG

The *Getting Started* manual takes you back to the FujiNet's CONFIG
program by pressing **RESET** and typing `DOS`. FujiDOS gives
you three words that go there directly. Each
closes your files and restarts the Computer, so save your program first.

#### CONFIG

*Layer: FujiDOS*

```
CONFIG
```

Errors: ?SN if anything follows

Tells the FujiNet to put its CONFIG disk in drive 0, and restarts the
Computer into CONFIG.

#### LOBBY

*Layer: FujiDOS*

```
LOBBY
```

Errors: ?SN if anything follows

The same, with the FujiNet's game lobby, where you can find a networked
game and the people playing it.

#### FUJIEXP

*Layer: FujiDOS*

```
FUJIEXP
```

Errors: ?NE no FUJIEXP disk found; ?IO

Finds the newest copy of the **FujiNet Explorer** disk
— any file whose name starts `FUJIEXP` — in the top folder of the
SD card and in `/COCO` on `tnfs.fujinet.online`, puts it in
drive 0, and starts it.

`FUJIEXP` compares the dates of the two copies and starts the newer;
if they tie, the SD card's. If no host slot is `tnfs.fujinet.online`,
it adds that server to the first empty host slot (and the FujiNet
remembers it); with no empty host slot, it looks only on the SD card. The
drive slots the FujiNet has saved are left as they were, so the next
power-up brings back your own disks.

```
 fujiexp 1.0
CHOOSE A HOST
█████████████hosts██████████████
█1 sd                          █
█2 TNFS.FUJINET.ONLINE         █
█3 (EMPTY)                     █
█4 (EMPTY)                     █
█5 (EMPTY)                     █
█6 (EMPTY)                     █
█7 (EMPTY)                     █
█8 (EMPTY)                     █
█                              █
█                              █
█                              █
████████████████████████████████
enter=open  shift-h=help
```

*Figure 5. The FujiNet Explorer, started by FUJIEXP.*

### What Is My FujiNet?

#### FINFO

*Layer: FujiDOS*

```
FINFO
```

Errors: ?SN if anything follows; ?IO no answer

Prints the FujiNet's network settings and firmware version.

```
FINFO

    SSID: DUMMY CAFE
HOSTNAME: FUJINET
      IP: 127.0.0.1
 NETMASK: 255.0.0.0
     DNS: 1.1.1.1
     MAC: D0:1C:ED:C0:FF:EE
   BSSID: D0:1C:ED:C0:FF:EE
   FNVER: V1.6-A60742CAF

OK
PRINT TIME$,DATE$
15:55:20        2026-12-20
OK
```

*Figure 6. FINFO, then TIME\$ and DATE\$, on FujiNet-PC.*

The lines are the network's name (SSID), the FujiNet's own name, its IP
address, network mask and name server, its hardware (MAC) address, the
hardware address of the WiFi base station (BSSID), and the FujiNet's
firmware version. Figure 6 was taken on FujiNet-PC, the FujiNet that runs
on a personal computer, so its addresses are that computer's; a real
FujiNet shows your own network's. On a 32-column screen a long network or
host name wraps to the next line.

## 4. You're the Boss

This chapter is every command for keeping programs on a disk. Most of
them are exactly as Radio Shack made them in 1981; where FujiDOS (or
HDB-DOS, underneath it) does something different, the card says so.
Each command works on the current slot (Chapter 3) and, unless you give
a drive number, on the current drive.

### File Names

A file name has two parts: a **name** of up to 8 characters and an
**extension** of up to 3, joined by a period or a slash —
`SIMPLE.PRO` and `SIMPLE/PRO` are the same file. You may leave
the extension off; then FujiDOS supplies one: `BAS` for BASIC
programs, `BIN` for machine language, `DAT` for data files.

To name a drive, put it after a colon: `"SIMPLE.PRO:1"` is on drive
1 — disk 1 of the current slot. Drive numbers run from 0 to 255. Without
one, a command uses the current drive, which `DRIVE` sets.

#### DRIVE

*Layer: Disk BASIC*

```
DRIVE drive
```

Errors: ?FC over 255

Makes `drive` the current drive, the one
used when a command doesn't say. It stays until you change it, press
**RESET** (which keeps it), or turn the Computer off.

### What's on the Disk?

#### DIR

*Layer: HDB-DOS*

```
DIR
DIR drive
```

Errors: ?IO disk not there; ?FC over 255

Lists the files on a
disk.

```
DIR

MY FIRST DISK
SIMPLE  .PRO  1 SIMPLE2 /BAS  1
DRIVE=0  FREE=66
OK
```

*Figure 7. A directory.*

HDB-DOS lists two files to a line (five on a Color Computer 3 in
`WIDTH 80`). Each shows its name, a `.` or `/` (a slash
means the file is ASCII text), its extension, and its size in
**granules** — the disk's unit of space, 2,304 bytes. The first line
is the disk's own name, if it has one. The last line gives the drive and
the number of free granules; an empty disk has 68.

#### FREE

*Layer: Disk BASIC*

```
FREE(drive)
```

Errors: ?FC over 255; ?IO

The number of free granules on a disk, as a
number your program can use.

#### RENAME DRIVE

*Layer: HDB-DOS*

```
RENAME DRIVE drive,"name"
```

Errors: ?FC; ?IO

Gives a disk a name, which
`DIR` prints at the top. `""` removes it. The name is kept on
track 17, sector 17, where Disk BASIC never looks.

### Programs In and Out

#### SAVE

*Layer: Disk BASIC*

```
SAVE "file"
SAVE "file",A
```

Errors: ?DF disk full; ?IO; ?FN bad name

Puts the program in memory on the disk. With `,A` it is saved as
ASCII text — the way you'd type it — which `MERGE` and other
programs can read. A file of the same name is replaced without asking.

#### LOAD

*Layer: Disk BASIC*

```
LOAD "file"
LOAD "file",R
```

Errors: ?NE not found; ?FM not a BASIC program; ?IO

Loads a BASIC program, erasing the one in memory. `,R` runs it
too, and leaves your open files open.

#### RUN

*Layer: Disk BASIC*

```
RUN "file"
```

Errors: ?NE; ?FM; ?IO

Loads a program and runs it.

#### MERGE

*Layer: Disk BASIC*

```
MERGE "file"
MERGE "file",R
```

Errors: ?FM not saved with `,A`; ?NE; ?IO

Adds the lines of an ASCII program to the program in memory; a line
number in both is replaced by the disk's. `,R` runs the result.

```basic
SAVE "SIMPLE/PRO"
SAVE "SIMPLE2",A
LOAD "SIMPLE/PRO"
RUN "SIMPLE.PRO:1"
```

### Tidying Up

#### KILL

*Layer: Disk BASIC*

```
KILL "file"
```

Errors: ?NE not found; ?AO open; ?IO

Removes a file from the disk.
The extension isn't supplied for you: say `KILL "SIMPLE.BAS"`.

#### RENAME

*Layer: Disk BASIC*

```
RENAME "old" TO "new"
```

Errors: ?NE no such file; ?AE new name taken

Changes a file's name.
Both names need their extensions.

### Copies

#### COPY

*Layer: HDB-DOS*

```
COPY "file" TO "file"
COPY "file" TO drive
COPY "file"
```

Errors: ?NE; ?AE on the same drive; ?DF; ?IO

Copies one file.
`TO` a drive number keeps the name. With no `TO` at all, Disk
BASIC copies through one drive, asking you to change diskettes as it
goes — a leftover from single-floppy days.

If the new file already exists on *another* drive, HDB-DOS asks
before replacing it — in a program, it just replaces it. A copy onto an
existing file on the *same* drive gives `?AE ERROR`, as in
1981.

```
COPY "SIMPLE.PRO" TO "SIMPLE.PRO
:1"
OK
COPY "SIMPLE.PRO" TO "SIMPLE.PRO
:1"

FILE ALREADY EXISTS
```

*Figure 8. Copying onto a file that's already there.*

Press **Y** to replace it, any other key to stop (`ABORTED`).
For copies between the FujiNet's slots, see `COPY :#` in Chapter 3.

#### BACKUP

*Layer: Disk BASIC*

```
BACKUP drive TO drive
BACKUP drive
```

Errors: ?OM not enough memory; ?IO; ?DN no drive

Copies a whole disk, all 35 tracks, onto another — erasing what
was there. Both drives are in the current slot; to copy a whole image
between slots, see `BACKUP #`.

`BACKUP` uses all the free memory as a buffer, so it is fastest from
an empty `NEW` memory. Given one drive, it is the one-floppy backup,
and asks you to swap diskettes.

### A Fresh Disk

#### DSKINI

*Layer: HDB-DOS*

```
DSKINI drive
```

Errors: ?IO; ?FC over 255; ?SN a skip factor

Empties a disk: every
sector becomes `$FF`, which is how an empty Disk BASIC disk looks.
There is nothing to format on a FujiNet, so there's no skip factor.

Typed at `OK`, `DSKINI` asks first:

```
DSKINI 1

ERASE DISK 1
ARE YOU SURE? (Y/N) █
```

*Figure 9. DSKINI makes sure.*

**Y** empties the disk; any other key gives `ABORTED`. In a
program it doesn't ask. `DSKINI 0` erases the disk you're probably
using, so stop and read the drive number twice. To make a new disk image
on the SD card, use `DSKINI #` (Chapter 3).

#### VERIFY

*Layer: Disk BASIC*

```
VERIFY ON
VERIFY OFF
```

Errors: ?VF when a sector reads back wrong

With `ON`, every sector
written is read back and checked. It makes writing slower; the network
already checks what it carries, so most people leave it `OFF`.

#### UNLOAD

*Layer: Disk BASIC*

```
UNLOAD drive
```

Errors: ?FC

Closes every file open on one drive.

### Machine Language

#### SAVEM

*Layer: Disk BASIC*

```
SAVEM "file",start,end,exec
```

Errors: ?DF; ?IO

Saves memory from `start` to `end` as a
machine-language program that starts at `exec`.

#### LOADM

*Layer: Disk BASIC*

```
LOADM "file"
LOADM "file",offset
```

Errors: ?NE; ?FM not machine language; ?IO

Loads a machine-language program, `offset` bytes higher than
it was saved if you give one. `EXEC` then starts it.

#### RUNM

*Layer: HDB-DOS*

```
RUNM "file"
```

Errors: ?NE; ?FM; ?IO

Loads a machine-language program and starts
it: `LOADM` and `EXEC` in one word.

```basic
POKE &H3E00,&H86:POKE &H3E01,&H41:POKE &H3E02,&HB7
POKE &H3E03,&H05:POKE &H3E04,&H00:POKE &H3E05,&H39
SAVEM "LETTER",&H3E00,&H3E05,&H3E00
CLS:RUNM "LETTER"
```

Those six bytes are `LDA #$41 : STA $0500 : RTS`, a program that puts
an `A` in the middle of the screen. `RUNM` ran it:

```
OK
█






A

```

*Figure 10. RUNM.*

### Starting Up

#### DOS

*Layer: HDB-DOS*

```
DOS
DOS drive
```

Errors: ?IO; ?SN

Starts a disk. If track 34 holds an OS-9 or
NitrOS-9 boot, `DOS` loads it and runs it. If not, it runs the disk's
`AUTOEXEC.BAS`, if it has one, and otherwise just says `OK`.

> **TWO MORE THINGS HDB-DOS KNOWS**
>
> `PRINT CHR$(7)` rings
> the Computer's beep, and `PRINT CHR$(12)` clears the screen, as on
> many other computers.

### Real Floppies

HDB-DOS can share the drive numbers between the FujiNet and a Radio Shack
floppy controller — if the Computer has one, in a Multi-Pak with the
FujiNet. Most FujiNet owners never need these.

#### DRIVE OFF

*Layer: HDB-DOS*

```
DRIVE OFF
DRIVE OFF n
DRIVE ON
```

Errors: ?FC `n` over 3

`DRIVE OFF` sends drives 0 to 3 to the floppy controller instead of
the FujiNet; `DRIVE OFF n` only drives 0 to `n`. `DRIVE ON`
puts every drive back on the FujiNet, as at power-up.

Without a floppy controller, a disk command on an "off" drive waits for
a controller that isn't there — perhaps for good. Press **RESET**
(which doesn't change the setting) and type `DRIVE ON`.

#### DRIVE STOP

*Layer: HDB-DOS*

```
DRIVE STOP
DRIVE RESTORE
```

Errors: none

Left from
HDB-DOS's hard-disk days, when they parked a drive's heads and woke it
again. On a FujiNet they just close all files.

## 5. Say It Again

You've just typed a long line, pressed **ENTER**, and got
`?SN ERROR` because of one missing quote. Color BASIC would have you
type the whole thing again. FujiDOS remembers it.

The line recall built into FujiDOS is **FlexiKey**, written by Colin
J. Stearman for *The Rainbow* in 1984 and carried in HDB-DOS ever
since. It works whenever you're typing at the `OK` prompt.

### The Last Line, Again

Every time you press **ENTER**, FujiDOS keeps a copy of the line —
up to 250 characters. Then, on the next line:

- **→** brings back the next character of the old line.
- **SHIFT** **→** brings back all the rest of it.

So **SHIFT** **→** **ENTER** runs the last line again, and
holding **→** lets you walk along the old line to the place you
want to change.

### Changing It

As you walk along the old line, whatever you type takes the place of
what was there — it *overtypes*. To insert instead, press
**SHIFT** **↑** first: what you type then goes in ahead of the rest
of the old line. To leave out part of the old line, press **↓** once
for each character to skip.

Here a line was typed and run once, then edited three ways. Each began
with seven **→** presses, which bring back `PRINT "`:

```
PRINT "HELLO THERE, WORLD"
HELLO THERE, WORLD
OK
PRINT "JELLO THERE, WORLD"
PRINT "OH, HELLO THERE, WORLD"
PRINT "THERE, WORLD"
THERE, WORLD
OK
█
```

*Figure 11. Overtyping, inserting, and deleting with FlexiKey.*

- Line 4: typed `JELLO` over `HELLO`, then **SHIFT**
  **→** for the rest.
- Line 5: **SHIFT** **↑**, typed `OH, `, then
  **SHIFT** **→**.
- Line 6: **↓** six times to skip `HELLO `, then
  **SHIFT** **→**, and **ENTER**.

The first two were abandoned with **BREAK**, which keeps the
remembered line; only **ENTER** replaces it.

### The Keys

| Key | What it does |
|---|---|
| **→** | Brings back the next character of the last line. |
| **SHIFT** **→** | Brings back the rest of the last line. |
| **SHIFT** **↑** | Insert: what you type next goes in ahead of the old line's text instead of over it. Bringing back a character ends it. |
| **↓** | Skips the next character of the last line. |
| **←** | Erases the character before the cursor, as always, and steps back along the old line too. |
| **SHIFT** **←** | Erases the line you're typing, as always, and starts over at the beginning of the old one. |
| **SHIFT** **↓** | Ends the line *without* running it: FujiDOS prints `_`, keeps the line as the one to bring back, and starts a new line. Handy for building a line in two goes. |
| **SHIFT** **CLEAR** | Takes the next key literally — even an arrow or **CLEAR** — and puts it in the line. |
| **CLEAR**, **BREAK** | Do what they always do, and start the old line over from its beginning. |
| **ENTER** | Runs the line, and keeps it as the one to bring back. |

> **NOTE**
>
> FlexiKey works only while you type at the `OK`
> prompt. Programs that read the keyboard with `INKEY$` see the arrow
> keys as usual. Cassette input and output share FlexiKey's memory, so after
> `CLOAD` or `CSAVE` there is no line to bring back until you
> press **ENTER** again.

## Section II. The Disk Program

A program can keep its own information on a disk — a mailing list, a
high-score table, a diary — and with FujiDOS it can just as easily read
a web page, ask the network for the time, or print a QR code.

This section is for those of you who write programs in BASIC. Chapters
6 and 7 are the disk files every Disk BASIC knows; Chapters 8 through 11
are the words that only FujiDOS knows.

## 6. One Thing at a Time

A program can keep information of its own on a disk: names and telephone
numbers, scores, a diary. The simplest way is a **sequential file**,
written from beginning to end and read back the same way — one thing at a
time, like a cassette tape, only much faster.

### Files and File Numbers

A program works on a file through a **file number**: you `OPEN`
a file as number 1, say, then `PRINT #1` to it or `INPUT #1`
from it, and `CLOSE #1` when you're done. File numbers 1 to 15 are
disk (or network) files. A few others are always there: `#0` is the
screen and keyboard, `#-1` the cassette, and `#-2` the printer.

#### OPEN

*Layer: Disk BASIC*

```
OPEN "O",#n,"file"
OPEN "I",#n,"file"
```

Errors: ?NE no such file (for `I`); ?AO already open; ?DN number past `FILES`; ?FM bad mode

Opens a file as number `n`: `"O"`
to write a new file (one of the same name is erased), `"I"` to read
one. The extension is `DAT` unless you give one.

#### CLOSE

*Layer: Disk BASIC*

```
CLOSE #n
CLOSE
```

Errors: none

Finishes a file: the last of what you wrote goes onto the
disk. `CLOSE` alone closes every file. Always close a file you've
written; until then, the disk doesn't know where it ends.

### Writing a File

#### WRITE \#

*Layer: Disk BASIC*

```
WRITE #n,item,item...
```

Errors: ?NO not open; ?FM opened for input

Writes the items on one line, with commas between them and quotes around
each string — exactly the form `INPUT #` reads back.

#### PRINT \#

*Layer: Color BASIC*

```
PRINT #n,item;item...
PRINT #n,USING "format";item...
```

Errors: ?NO; ?FM

Writes to a file just as `PRINT` writes on the
screen — no quotes, and commas mean spaces.

Use `WRITE #` for data you'll read back with `INPUT #`. With
`PRINT #` a comma in a string (`SMITH, JOHN`) would read back as
two items.

```basic
10 OPEN "O",#1,"PHONE"
20 FOR I=1 TO 4
30 READ N$,P$
40 WRITE #1,N$,P$
50 NEXT I
60 CLOSE #1
70 PRINT "4 NUMBERS SAVED"
80 DATA "SMITH, JOHN","555-1234"
90 DATA "JONES, MARY","555-2368"
100 DATA "BROWN, ALAN","555-0912"
110 DATA "GREEN, ROSE","555-7777"
```

### Reading It Back

#### INPUT \#

*Layer: Color BASIC*

```
INPUT #n,variable,variable...
```

Errors: ?IE past the end; ?NO; ?FM opened for output

Reads items from a file into variables, the way
`INPUT` reads them from the keyboard.

#### EOF

*Layer: Color BASIC*

```
EOF(n)
```

Errors: ?NO

`-1` (true) when there's nothing more to read, else `0`.

```basic
10 OPEN "I",#1,"PHONE"
20 IF EOF(1) THEN 60
30 INPUT #1,N$,P$
40 PRINT N$;TAB(16);P$
50 GOTO 20
60 CLOSE #1
```

```
RUN
SMITH, JOHN     555-1234
JONES, MARY     555-2368
BROWN, ALAN     555-0912
GREEN, ROSE     555-7777
OK
```

*Figure 12. Reading the phone list.*

Test `EOF` *before* each `INPUT #`, as line 20 does.
Reading past the end gives `?IE ERROR`.

### Adding to a File

A sequential file can't be opened to add to its end. Instead, copy it
to a new file, add the new things, and give the new file the old name:

```basic
10 OPEN "I",#1,"PHONE"
20 OPEN "O",#2,"PHONE.NEW"
30 IF EOF(1) THEN 70
40 INPUT #1,N$,P$
50 WRITE #2,N$,P$
60 GOTO 30
70 CLOSE #1
80 LINE INPUT "NAME? ";N$
90 IF N$="" THEN 130
100 LINE INPUT "PHONE? ";P$
110 WRITE #2,N$,P$
120 GOTO 80
130 CLOSE #2
140 KILL "PHONE.DAT"
150 RENAME "PHONE.NEW" TO "PHONE.DAT"
```

Lines 80 and 100 use `LINE INPUT` so that a comma can be typed
into a name. Press **ENTER** alone at `NAME?` to finish.

### A Line at a Time

#### LINE INPUT \#

*Layer: Color BASIC*

```
LINE INPUT #n,string variable
```

Errors: ?IE; ?NO; ?FM

Reads a whole line,
commas, quotes and all, into one string.

```basic
10 OPEN "I",#1,"PHONE"
20 IF EOF(1) THEN 50
30 LINE INPUT #1,L$:PRINT L$
40 GOTO 20
50 CLOSE #1
```

```
RUN
"SMITH, JOHN","555-1234"
"JONES, MARY","555-2368"
"BROWN, ALAN","555-0912"
"GREEN, ROSE","555-7777"
"WOOD, ED","555-4321"
OK
DIR

PHONE   /DAT  1
DRIVE=0  FREE=67
```

*Figure 13. LINE INPUT shows the file as WRITE # wrote it.*

Figure 13 shows what `WRITE #` really put on the disk, and the
`/` in the directory says the file is plain ASCII text.
`LINE INPUT #` is also how you read a file some other program wrote
— and, in Chapter 9, how you read a web page.

### How Many Files at Once?

At power-up FujiDOS has room for two files open at once, numbers 1 and 2.
Opening `#3` gives `?DN ERROR` until you ask for more:

#### FILES

*Layer: Disk BASIC*

```
FILES n
FILES n,size
```

Errors: ?FC more than 15; ?OM

Makes room for `n` open files
(0 to 15), and `size` bytes of buffer for direct-access records
(Chapter 7; 256 at power-up). It closes every file and moves your
program, so use it at the very start.

Each file takes 281 bytes of memory. And keep to four drives with files
open at once: a fifth gives `?OB ERROR`.

## 7. A More Direct Approach

A sequential file has to be read from the start to find the hundredth
thing in it. A **direct-access file** is cut into **records**,
all the same length and numbered from 1, and you can read or write any
one of them straight away: record 100 is as quick to reach as record 1.

### Records

You choose the record length when you open the file. It can be anything
from 1 byte up; 256 if you don't say. Here every record is 17 bytes: a
12-character item name and a 5-byte number.

#### OPEN "D"

*Layer: Disk BASIC*

```
OPEN "D",#n,"file",length
```

Errors: ?FC length 0; ?AO; ?DN

Opens a
direct-access file for reading *and* writing, making it if it isn't
there. `"R"` means the same as `"D"`.

### Laying Out a Record

A record travels between your program and the disk through the file's
**buffer**. `FIELD` divides the buffer into named strings:

#### FIELD

*Layer: Disk BASIC*

```
FIELD #n,width AS string,width AS string...
```

Errors: ?FO fields longer than the record

Gives names to pieces of
the file's buffer: the first `width` bytes are the first string,
the next `width` bytes the next.

A field string is not like other strings. Don't assign it with `=`;
that would make an ordinary string and leave the buffer alone. Put text
in with `LSET` or `RSET`:

#### LSET

*Layer: Disk BASIC*

```
LSET field=string
RSET field=string
```

Errors: ?SE not a field

Puts `string` in a field, against its left end
(`LSET`) or its right end (`RSET`), filling the rest with
spaces and cutting what doesn't fit.

### Putting and Getting

#### PUT

*Layer: Disk BASIC*

```
PUT #n,record
PUT #n
```

Errors: ?BR bad record number; ?DF disk full; ?IO

Writes the buffer to
record `record` (the next one if you leave it off).

#### GET

*Layer: Disk BASIC*

```
GET #n,record
GET #n
```

Errors: ?BR; ?IO

Reads record `record` into the buffer, where
the field strings see it.

### Numbers in Records

A number in a field would take as many characters as it has digits.
`MKN$` packs any number into exactly 5 bytes, and `CVN`
unpacks it:

#### MKN$

*Layer: Disk BASIC*

```
MKN$(number)
CVN(5-byte string)
```

Errors: ?FC `CVN` of a string shorter than 5

`MKN$` makes the 5-byte form of a
number; `CVN` turns it back.

```basic
10 OPEN "D",#1,"STOCK",17
20 FIELD #1,12 AS I$,5 AS Q$
30 FOR R=1 TO 3
40 READ N$,Q
50 LSET I$=N$:LSET Q$=MKN$(Q)
60 PUT #1,R
70 NEXT R
80 CLOSE #1
90 DATA DISKETTES,50,RIBBONS,12,CABLES,7
```

To change a record, `GET` it, change its fields, and `PUT` it
back. This sells one box of ribbons:

```basic
10 OPEN "D",#1,"STOCK",17
20 FIELD #1,12 AS I$,5 AS Q$
30 GET #1,2
40 LSET Q$=MKN$(CVN(Q$)-1)
50 PUT #1,2
60 CLOSE #1
```

### Where Am I?

#### LOF

*Layer: Disk BASIC*

```
LOF(n)
```

Errors: ?NO

For a direct-access file, the number of the last record in the file. (For
a network file, Chapter 9.)

#### LOC

*Layer: Disk BASIC*

```
LOC(n)
```

Errors: ?NO

For a direct-access file, the number of the next record: the one a
`GET #n` or `PUT #n` without a record number would use. (For a
network file, Chapter 9.)

```basic
10 OPEN "D",#1,"STOCK",17
20 FIELD #1,12 AS I$,5 AS Q$
30 PRINT "RECORDS:";LOF(1)
40 FOR R=1 TO LOF(1)
50 GET #1,R
60 PRINT LOC(1);I$;CVN(Q$)
70 NEXT R
80 CLOSE #1
```

```
RUN
RECORDS: 3
 2 DISKETTES    50
 3 RIBBONS      11
 4 CABLES       7
OK
```

*Figure 14. The stock list, after one sale.*

After `GET #1,R`, `LOC(1)` is `R+1`, as Figure 14 shows.

> **RECORD LENGTH AND FILES**
>
> The record length can't be more
> than the direct-access buffer that `FILES` set aside — 256 bytes
> unless you've changed it. A longer one gives `?OB ERROR`. Records
> don't have to fit in a sector; Disk BASIC lets them cross from one to the
> next.

## 8. Ask the FujiNet

A FujiNet knows things your Computer doesn't: the time, its own network
address, how to make up a number nobody has ever used. This chapter is
the FujiDOS words that ask for them — and a set of string helpers for the
network files of the next chapters.

### Words Without Tokens

When you type a BASIC line, each keyword is squeezed into a one-byte
**token**. Color BASIC, Extended BASIC and Disk BASIC between them
use up nearly every token there is, so FujiDOS words aren't tokens: they
stay as the letters you typed, and FujiDOS looks for them as the line
runs. For you that has a few consequences.

- **They are reserved.** `CONFIG=1` isn't an assignment; it is
  the `CONFIG` command followed by `=1`, and that's a
  `?SN ERROR`. So is `TIME$="12:00:00"` — the FujiDOS words
  can be read, never set.
- **They are found by their first letters.** A variable whose name
  merely *starts* with a command word is taken for the command:
  `CONFIGURED=5` and `LOBBYIST=3` are syntax errors too. A string
  variable has to match up to its `$`, so `IP$` is taken but
  `IPX` is free.
- **`LET` is the way out.** `LET CONFIG=1` is an ordinary
  assignment, for any variable that collides with a command word.
- **`FPRINT ON` needs its space.** `ON` has to be BASIC's
  own `ON`, so `FPRINTON` is a syntax error.

```
CONFIG=1
?SN ERROR
OK
LET CONFIG=1:PRINT CONFIG
 1
OK
CONFIGURED=5
?SN ERROR
OK
TIME$="12:00:00"
?SN ERROR
OK
```

*Figure 15. Reserved words.*

Command words work anywhere a statement starts — after a line number, a
colon, `THEN` or `ELSE`. Function words work anywhere a value
can go. Neither is ever looked for inside quotes, a `REM` or a
`DATA` line. Appendix B lists them all.

### The Clock

#### TIME$

*Layer: FujiDOS*

```
TIME$
```

Errors: none

The FujiNet's time, as
`HH:MM:SS` on a 24-hour clock.

#### DATE$

*Layer: FujiDOS*

```
DATE$
```

Errors: none

The FujiNet's date, as
`YYYY-MM-DD`.

The FujiNet sets its clock from the network, in the time zone chosen in
its web control panel (Coordinated Universal Time until you choose
one). If the FujiNet doesn't answer — on a serial-port ROM, after about a
second and a half — `TIME$` and `DATE$` are `""`.

```basic
10 CLS
20 PRINT @235,DATE$;
30 PRINT @268,TIME$;
40 GOTO 20
```

That's a desk clock; press **BREAK** to stop it.

### Who Am I?

#### IP$

*Layer: FujiDOS*

```
IP$
```

Errors: none

The FujiNet's IP address on
your network, such as `192.168.1.50`. `""` if it has none
yet or doesn't answer.

#### GUID$

*Layer: FujiDOS*

```
GUID$
```

Errors: none

A new GUID — a 36-character
identifier, different every time, and different from every other one
anyone will ever make. `""` if the FujiNet doesn't answer.

A GUID is a handy name for something your program creates: a game, a
message, an entry in an online scoreboard. It is in lower case, which a
32-column screen shows in inverse video:

```
PRINT IP$
127.0.0.1
OK
PRINT TIME$
16:09:22
OK
PRINT DATE$
2026-12-20
OK
PRINT GUID$
de3a35dd-7e33-4871-bcda-ba3859b4
d662
OK
```

*Figure 16. IP\$, TIME\$, DATE\$ and GUID\$.*

`FINFO` (Chapter 3) prints the rest of what the FujiNet knows about
its network.

### String Helpers

Five functions for tidying text — the kind that comes back from the
network.

#### UCASE$

*Layer: FujiDOS*

```
UCASE$(string)
LCASE$(string)
```

Errors: ?TM not a string

The string with
a–z made capitals (`UCASE$`) or A–Z made lower case
(`LCASE$`). Nothing else changes.

#### TRIM$

*Layer: FujiDOS*

```
TRIM$(string)
```

Errors: ?TM

The string
without the spaces and control characters — carriage returns, line feeds,
tabs — at either end.

#### URLENCODE$

*Layer: FujiDOS*

```
URLENCODE$(string)
```

Errors: ?LS result over 255 characters; ?TM

The string made safe to
put in a web address: every character but letters, digits and
`- . _ ~` becomes `%` and two hexadecimal digits. A space is
`%20`.

#### FIELD$

*Layer: FujiDOS*

```
FIELD$(string,n,delimiter)
```

Errors: ?FC `n` not 1–255, or `delimiter` empty; ?TM

Piece `n` of `string`, cut wherever
`delimiter` appears (it may be more than one character).
`""` if there are fewer pieces. Two delimiters side by side make an
empty piece.

```
PRINT UCASE$("hello")
HELLO
OK
PRINT LCASE$("HELLO")
hello
OK
PRINT TRIM$("   HI   ");"!"
HI!
OK
PRINT URLENCODE$("BIG & TALL")
BIG%20%26%20TALL
OK
PRINT FIELD$("RED,BLUE",2,",")
BLUE
OK
```

*Figure 17. The string helpers.*

Don't confuse `FIELD$` with Disk BASIC's `FIELD` statement
(Chapter 7); the `$` and the parentheses tell them apart.

## 9. A File Called N:

Everything in Chapter 6 — `OPEN`, `PRINT #`,
`LINE INPUT #`, `EOF`, `CLOSE` — works on the network
too. Give `OPEN` a name that starts `N:` and the "file" is a web
page, a web service, or a connection to another computer. This little
program reads a file from a web server, a line at a time:

```basic
10 OPEN "I",#1,"N:https://httpbin.org/robots.txt"
20 IF EOF(1) THEN 50
30 LINE INPUT #1,L$:PRINT L$
40 GOTO 20
50 PRINT "NETERR:";NETERR(1)
60 CLOSE #1
```

```
10 OPEN "I",#1,"N:https://httpbi
n.org/robots.txt"
20 IF EOF(1) THEN 50
30 LINE INPUT #1,L$:PRINT L$
40 GOTO 20
50 PRINT "NETERR:";NETERR(1)
60 CLOSE #1
RUN
User-agent: *
Disallow: /deny
NETERR: 136
OK
█
```

*Figure 18. A web page, read like a disk file.*

### Network Names

A network name is `N:` and a web-style address (a **URL**):
the protocol, `://`, the computer's name, and whatever else that
protocol wants. The FujiNet does the talking, so a FujiDOS program can use
any protocol your FujiNet's firmware knows — `HTTP`, `HTTPS`,
`TCP`, `UDP`, `TELNET`, `SSH`, `FTP`,
`TNFS` and more. The *FujiNet Network Protocol Handbook*
describes each one.

> **LOWER CASE**
>
> Web addresses are often in lower case, and a
> path on a server may care which case you use. Press **SHIFT**
> **0** to type lower case; a 32-column screen shows it in inverse
> video, as in Figure 18.

The FujiNet has eight **network units**. `N:` uses the unit with
the same number as the file: `OPEN "I",#3,"N:..."` uses unit 3.
To choose the unit yourself, write `N1:` to `N8:`. Two open
files can't share a unit (`?AO ERROR`).

The file number has to be one `FILES` has made room for — 1 or 2,
until you say `FILES 8` — and no more than 8 with plain `N:`.

> **N:1 IS A DISK FILE**
>
> A protocol name must follow the colon.
> `"N:1"` is still the disk file `N` on drive 1, as it always
> was, and so is `"N1:2"`.

#### OPEN N:

*Layer: FujiDOS*

```
OPEN "mode",#n,"N:url"
OPEN "mode",#n,"Nunit:url",eol
```

Errors: ?IO the FujiNet couldn't open it; ?FM bad mode; ?AO file or unit in use; ?DN file number; ?FC `eol` over 3

Opens a network file. `eol` chooses the
line ending (below).

### Modes

The mode letter says what the connection does. For web addresses it
chooses the **HTTP method**:

| Mode | Use |
|---|---|
| `I` | Read. For the web, an HTTP **GET**. |
| `O` | Write. For the web, an HTTP **PUT** of what you `PRINT #`, sent when you `CLOSE`. |
| `D`, `R` | Read and write: a **GET** that can carry extra headers; and the mode for TCP, TELNET and other two-way connections. |
| `P` | HTTP **POST**: `PRINT #` the body, then read the reply. |
| `K` | HTTP **DELETE**, then read the reply. |

### Line Endings

Computers disagree about how a line ends. A disk file uses a carriage
return (CR); most of the network uses CR and line feed (CR LF), or a
line feed alone (LF). The last number in `OPEN` — where a disk file
would have its record length — chooses:

- `0` — raw: nothing is changed, in or out
- `1` — CR
- `2` — LF
- `3` — CR LF, if you leave it off

`PRINT #` ends each line with the one you choose. Reading, any of
CR, LF or CR LF ends a line and arrives as a plain CR — unless you chose
0, which hands you every byte exactly as it came.

### Reading

`INPUT #`, `LINE INPUT #` and `EOF` work as on a disk.
When nothing has arrived yet, `LINE INPUT #` waits for it; press
**BREAK** if you get tired of waiting. `EOF` becomes true only
when nothing is left to come. Two more functions tell you how things
stand:

#### LOF N:

*Layer: FujiDOS*

```
LOF(n)
```

Errors: ?NO

For a network file, the number of bytes that have arrived and are waiting
to be read.

#### LOC N:

*Layer: FujiDOS*

```
LOC(n)
```

Errors: ?NO

For a network file, `-1` while the connection is open, `0` once
it has closed.

### Writing

`PRINT #` and `WRITE #` send what you give them — but not at
once. FujiDOS collects it, and sends it at the end of each line, every
128 characters, and before your next read or `CLOSE`. A
`PRINT #1,X$;` ending in a semicolon waits for one of those.

```basic
10 OPEN "D",#1,"N:TCP://tcpbin.com:4242"
20 PRINT #1,"ARE YOU THERE?"
30 LINE INPUT #1,A$
40 PRINT "IT SAID: ";A$
50 CLOSE #1
```

```
30 LINE INPUT #1,A$
40 PRINT "IT SAID: ";A$
50 CLOSE #1
```

*Figure 19. A conversation with a TCP echo server.*

### Headers

An HTTP request can carry **headers**: lines that tell the server
what you want, or who you are.

#### HEADER

*Layer: FujiDOS*

```
HEADER #n,"name: value"
```

Errors: ?NO not open; ?FM a disk file; ?IO refused

Adds one header
to the request a network file will make. Use one `HEADER` for each,
before the first read.

`HEADER` works with a file of any mode, as long as it comes before
the first read or `PRINT #`. This program posts a line of text to a test server, which sends back a
description of what it got, in JSON. Chapter 10 is about
`JSONQUERY$`:

```basic
10 OPEN "P",#1,"N:https://httpbin.org/post"
20 HEADER #1,"Content-Type: text/plain"
30 PRINT #1,"HELLO FROM A COCO";
40 JSONPARSE #1
50 PRINT JSONQUERY$(1,"/data")
60 CLOSE #1
```

```
50 PRINT JSONQUERY$(1,"/data")
60 CLOSE #1
RUN
```

*Figure 20. A POST.*

### When Things Go Wrong

If the FujiNet can't open a network file, `OPEN` stops your program
with `?IO ERROR`. The reason is a number, from `NETERR`:

#### NETERR

*Layer: FujiDOS*

```
NETERR(n)
NETERR(0)
```

Errors: ?NO; ?FM a disk file; ?DN

`NETERR(n)` is the FujiNet's
error code for open network file `n`: `1` all is well,
`136` the end of the data, and the rest in Appendix C.
`NETERR(0)` is the code from the last network `OPEN` —
`1` if it worked.

Disk BASIC has no `ON ERROR`, so after a `?IO ERROR` ask
`PRINT NETERR(0)` at the `OK`:

```basic
10 OPEN "I",#1,"N:https://httpbin.org/status/404"
20 PRINT "404 GIVES";NETERR(1)
30 CLOSE #1
40 OPEN "D",#1,"N:TCP://127.0.0.1:9"
```

```
RUN
404 GIVES 170
?IO ERROR IN 40
OK
PRINT NETERR(0)
 200
OK
```

*Figure 21. A missing page, and nobody listening.*

A web server's answers are codes of their own: a missing page (HTTP 404)
is `170`, and the `OPEN` succeeds — the page arrives, and says
it's missing. Port 9 on the FujiNet has nobody listening, so that
connection is refused: `200`. For a web address the FujiNet can't
reach at all, the `OPEN` succeeds too and the trouble shows up on
the first read: `EOF` is true at once, and `NETERR` is
`207`, not connected.

> **HOW LONG WILL IT WAIT?**
>
> With a serial-port ROM, a network
> command that gets no answer from the FujiNet for about 30 seconds gives
> `?IO ERROR`. The Becker-port ROM waits as long as it takes (Chapter
> 1); a FujiNet that never answers needs **RESET**.

### Raw Bytes

#### NREAD$

*Layer: FujiDOS*

```
NREAD$(n,count)
```

Errors: ?FC `count` over 255; ?FM an `O` file

Up to
`count` bytes that have already arrived, exactly as they came;
`""` if none have. It never waits.

`NREAD$` is the tool for a terminal program, which must show what
arrives without waiting for a whole line — see NETCAT in Chapter 12 —
and for binary data, together with line ending 0.

### Closing

`CLOSE` sends whatever is left, makes the request for an `O`,
`P` or `K` file if it hasn't been made, and hangs up. It never
reports an error. A BASIC error closes every file, network ones too, but
it's good manners to close your own: the FujiNet has only eight units.

## 10. Picking Out the Plums

Most of what a web service sends isn't meant to be read a line at a
time. It is **JSON** or **XML** — text with a structure, where
the one value you want is buried among dozens you don't. Picking it out
in BASIC would take pages of `MID$` and `INSTR`. The FujiNet can
do it for you: it **parses** the reply, and your program asks for a
value by its path.

### Parse, Then Query

#### JSONPARSE

*Layer: FujiDOS*

```
JSONPARSE #n
XMLPARSE #n
HTMLPARSE #n
```

Errors: ?NO not open; ?FM a disk file; ?IO the FujiNet couldn't parse it

Has the FujiNet read the whole reply of network file
`n` and parse it as JSON, XML or HTML. For a `P` file, what
you've `PRINT #`ed is sent first.

#### JSONQUERY$

*Layer: FujiDOS*

```
JSONQUERY$(n,"path")
XMLQUERY$(n,"path")
HTMLQUERY$(n,"path")
```

Errors: ?NO; ?FM; ?TM; ?IO

The value at `path` in a parsed reply, up to 255
characters; `""` if there's nothing there.

Parse once; then query as many times as you like, in any order, until
you `CLOSE` the file.

### JSON

A JSON reply is a set of named values, which may themselves hold named
values, or lists. This one, from `httpbin.org/json`, is a slide
show:

**JSON**

```
{"slideshow": {
  "author": "Yours Truly",
  "title": "Sample Slide Show",
  "slides": [
    {"title": "Wake up to WonderWidgets!", ...},
    {"title": "Overview", ...}
  ], ...}}
```

A **path** names the way down from the top, a `/` before each
step: `/slideshow/title`. A step into a list is a number, counting
from 0: `/slideshow/slides/1/title` is the second slide's title.

```basic
10 OPEN "I",#1,"N:https://httpbin.org/json"
20 JSONPARSE #1
30 PRINT JSONQUERY$(1,"/slideshow/title")
40 PRINT JSONQUERY$(1,"/slideshow/author")
50 FOR I=0 TO 1
60 PRINT I;JSONQUERY$(1,"/slideshow/slides/"+MID$(STR$(I),2)+"/title")
70 NEXT I
80 CLOSE #1
```

```
RUN
Sample Slide Show
Yours Truly
 0 Wake up to WonderWidgets!
 1 Overview
OK
█
```

*Figure 22. Four values from a JSON reply.*

Line 60 builds each path from `I`. `STR$` puts a space in front
of a positive number, so `MID$(...,2)` takes it off.

### XML

XML wraps values in named tags, and may hang **attributes** on a
tag: `<slideshow title="...">`. The path is again the way down,
with `@` in front of an attribute's name:

```basic
10 OPEN "I",#1,"N:https://httpbin.org/xml"
20 XMLPARSE #1
30 PRINT XMLQUERY$(1,"/slideshow/@title")
40 PRINT XMLQUERY$(1,"/slideshow/@author")
50 PRINT XMLQUERY$(1,"/slideshow/slide/title")
60 CLOSE #1
```

```
RUN
Sample Slide Show
Yours Truly
Wake up to WonderWidgets!
OK
█
```

*Figure 23. The same slide show, as XML.*

Where several tags share a name, as `slide` does here, the path finds
the first.

### HTML

A web page is HTML. Its paths are tag names; `h1` finds the page's
first main heading:

```basic
10 OPEN "I",#1,"N:https://httpbin.org/html"
20 HTMLPARSE #1
30 PRINT HTMLQUERY$(1,"h1")
40 CLOSE #1
```

```
RUN
Herman Melville - Moby-Dick
OK
```

*Figure 24. A heading from a web page.*

### What Comes Back

- A value is at most 255 characters — a BASIC string can't hold more.
  A longer one is cut off.
- Line endings at the end of a value are removed.
- The FujiNet turns HTML entities such as `&amp;` into the
  characters they stand for, and folds accented letters to plain ones:
  é comes back as e. Your Computer has no é to show.
- Most text on the network is in upper and lower case. On a 32-column
  screen the lower case shows in inverse video, as in Figures 22–24; for
  plain capitals, wrap the query in `UCASE$()`.

> **FIRMWARE**
>
> XML and HTML parsing, the folding to plain
> ASCII, and the reason for a failed `OPEN` need FujiNet firmware
> newer than release 1.6.1. With older firmware JSON still works, and
> values come back exactly as the server sent them.

The test disk's WEATHER program (Chapter 12) puts all of this together:
it asks a weather service for today's forecast and picks out each number
with `JSONQUERY$`.

## 11. Paper, Squares and Speed

### The FujiNet's Printer

The FujiNet has a printer built in — a make-believe one, whose pages you
fetch from the FujiNet's web control panel, as a file to keep or print
on a printer of today. Disk BASIC prints through the Computer's serial
port; `FPRINT` sends that printing to the FujiNet instead.

#### FPRINT

*Layer: FujiDOS*

```
FPRINT ON
FPRINT OFF
```

Errors: ?SN anything else (`FPRINT` and `ON` need a space between)

With
`ON`, everything printed — `LLIST`, `PRINT #-2` — goes to the
FujiNet's printer. `OFF` sends it back to the serial port.

```basic
10 REM A PROGRAM LISTING
20 PRINT "HELLO, PRINTER"
FPRINT ON
LLIST
PRINT #-2,"THE END"
FPRINT OFF
```

Then, on a personal computer, open the FujiNet's web control panel and
choose the printer page. What came out was:

**The printout**

```
10 REM A PROGRAM LISTING
20 PRINT "HELLO, PRINTER"
THE END
```

Each time you fetch the printout, the FujiNet starts a new one.

FujiDOS sends a **print job** to the FujiNet as it goes, and tells
the FujiNet the job is finished at `FPRINT OFF`, at `CLOSE` or
`CLOSE #-2`, and whenever BASIC comes back to `OK` — so a
program's printing, or an `LLIST` typed at the keyboard, is complete
the moment you see `OK`. The printer's style (plain text, or one of
the printers it imitates) is chosen in the web control panel.

### QR Codes

A QR code is a square of black and white blocks that a telephone's camera
reads as text — usually a web address. FujiDOS has the FujiNet work out the
pattern and draws it on the screen with the Computer's block graphics.

#### QRCODE

*Layer: FujiDOS*

```
QRCODE "text"
QRCODE @position,"text"
```

Errors: ?LS text too long; ?FC empty text, or off the screen; ?HP in `WIDTH 40` or `80`; ?IO

Draws `text` as a QR code on
the 32-column screen: in the middle, or with its top left corner at
`PRINT @` `position`.

The code is drawn black on buff, and `QRCODE` draws no border round
it. A reader needs a quiet margin of light round a code, so clear the
screen to buff first with `CLS 5`:

```basic
10 CLS 5:QRCODE "HTTPS://FUJINET.ONLINE/"
20 GOTO 20
```

```


     ▄▄▄▄▄▄▄ ▄ ▄   ▄▄▄▄▄▄▄
     █ ▄▄▄ █ █████ █ ▄▄▄ █
     █ ███ █ ▀██ ▄ █ ███ █
     █▄▄▄▄▄█ █ █ █ █▄▄▄▄▄█
     ▄▄  ▄▄▄    ▄█  ▄ ▄▄▄▄
     ▀ ▄▀▄▄▄ ▄▄ ▄█▄  █▄▄▀▄
     █▄▀▄▄█▄ ▄ █▄█   ▀  █▄
     ▄▄▄▄▄▄▄ ▀▀▀▀▄▀▀  ▀▀ ▄
     █ ▄▄▄ █ █ ▀█▄█ ▀  ▄█▀
     █ ███ █  ██ █ █▀ ██▀▀
     █▄▄▄▄▄█ █   ▄▄▀▄██ ▄█



```

*Figure 25. A QR code. Point a telephone at it.*

Line 20 holds the picture: at `OK` BASIC would print over it.

### How Big?

Each block of the code is half a character cell tall and one cell wide,
so the code fits the 32-by-16 screen in three sizes. FujiDOS uses the
smallest that holds your text:

| Blocks | Screen | Text it holds |
|---|---|---|
| 21 × 21 | 21 × 11 | up to 17 characters |
| 25 × 25 | 25 × 13 | up to 32 |
| 29 × 29 | 29 × 15 | up to 53 |

Text in capitals, digits and a few symbols (`space $ % * + - . / :`)
packs tighter, so it can be longer — the address in Figure 26 is 44
characters in the middle size. Lower case takes the full room per
character. Text that won't fit the largest size gives `?LS ERROR`.

### Where?

Without `@`, the code is centered. With `@` it starts at that
`PRINT @` position (0 to 511), in the lower half of the character
cell; a code that would run off the right or bottom edge gives
`?FC ERROR`.

```basic
10 CLS 5
20 QRCODE @1,"HTTPS://GITHUB.COM/RICHSTEPHENS/FUJIDOS-COCO"
30 GOTO 30
```

```
 ▄▄▄▄▄▄▄   ▄   ▄▄▄ ▄▄▄▄▄▄▄
 █ ▄▄▄ █ █▄▄█ ██▀  █ ▄▄▄ █
 █ ███ █ ▄▀ ██▀▄ ▄ █ ███ █
 █▄▄▄▄▄█ █▀▄ ▄ ▄ ▄ █▄▄▄▄▄█
 ▄▄ ▄  ▄▄▀▀█ ▄▀▄█▀ ▄▄▄ ▄▄
 ▀   ▀█▄▄▀▄▄▄▄ ▄█▄█▄ ▄▄ ██
  ▀█ █▀▄ ▀  ▄▄████▀▀▄█ ▄ ▀
 ▄ ▄▀▄▀▄ ▀▄█▄█▄██▄ ██  ▀█▀
 ▄█▄▀▀█▄ ▄▄▄█ ▄▄▀█▄█▄▄█▄ ▄
 ▄▄▄▄▄▄▄ █▀█▄▄▄█ █ ▄ █▄█▀█
 █ ▄▄▄ █  ▄▀▄ █▀ █▄▄▄█▄▄▀█
 █ ███ █ ▀▄▄██▄ ▄█ ▄█▀▀▄ ▄
 █▄▄▄▄▄█ █▀▄▀▀▀██▀▀▄▀▄ ▀ █



```

*Figure 26. A larger code, placed at the top left.*

`QRCODE` writes straight into the 32-column text screen. On a Color
Computer 3 in `WIDTH 40` or `80` it gives `?HP ERROR`;
type `WIDTH 32` first. It doesn't check for a graphics screen: if one
is showing, the code is drawn on the hidden text screen.

### Double Speed

A Color Computer 3 can run its processor at twice the usual speed. Color
BASIC has `POKE 65497,0` for it, and no way to ask which speed it's
at. FujiDOS has a word for both:

#### CPUSPEED

*Layer: FujiDOS*

```
CPUSPEED
CPUSPEED HI
CPUSPEED LO
```

Errors: ?SN anything else

Alone, prints `HI` or `LO`: the
processor's speed. With `HI` or `LO`, sets it.

```
CPUSPEED LO:CPUSPEED
LO
OK
DIR
...
CPUSPEED
HI
OK
```

A Color Computer 1 or 2 is always `LO`, and `CPUSPEED HI` does
nothing on one. On a Color Computer 3 every disk or network transfer leaves
the processor at `HI`, as the example shows — so set `LO` again
after disk work if your program needs the normal speed (for its timing,
or for a cassette).

## 12. Six Programs to Try

### The Test Disk

FujiDOS comes with a disk of programs, `fdtests-1.3.dsk`, on its
releases page (Chapter 2). Copy it to the FujiNet's SD card, put it in
drive 0 with CONFIG, and they're yours to run, list and borrow from.

Every listing in this chapter is printed straight from FujiDOS 1.3's
source, so it is exactly what's on the disk. Lower-case letters in the
listings are what you'd type with **SHIFT** **0** — they matter in
web addresses and in JSON names.

```
DADJOKE .BAS  1 DEMO    .BAS  3
NETCAT  .BAS  1 NETTEST .BAS  2
QRDEMO  .BAS  1 WEATHER .BAS  1
DRIVE=0  FREE=59
```

*Figure 27. The test disk.*

### DADJOKE

A joke from `icanhazdadjoke.com`, a web service that answers in JSON
if you ask it to — which is what the `HEADER` in line 50 does. Line 80
makes the joke capitals on a 32-column screen, and lines 100–180 print it
without splitting a word across two lines. Lines 25–26 find out whether a
Color Computer 3 is in `WIDTH 40` or `80`.

```
I WAS SHOCKED WHEN I WAS
DIAGNOSED AS COLORBLIND... IT
CAME OUT OF THE PURPLE.

```

*Figure 28. DADJOKE.*

**DADJOKE.BAS**

```basic
10 REM A RANDOM JOKE FROM ICANHAZDADJOKE.COM
20 CLEAR 1000:SW=32
24 REM COCO 3 WIDTH 40 OR 80
25 IF PEEK(&HFFFC)=&HFE THEN W=PEEK(&HE7) ELSE W=0
26 IF W=1 THEN SW=40 ELSE IF W=2 THEN SW=80
30 CLS:PRINT "GETTING A JOKE..."
40 OPEN "D",#1,"N:https://icanhazdadjoke.com/"
50 HEADER #1,"Accept: application/json"
60 JSONPARSE #1:A$=JSONQUERY$(1,"/joke"):CLOSE #1
70 IF A$="" THEN PRINT "NO JOKE TODAY":GOTO 200
80 IF SW=32 THEN A$=UCASE$(A$):REM LOWERCASE SHOWS AS INVERSE AT 32 COLUMNS
90 CLS
100 REM A LINE AT A TIME, BROKEN AT SPACES
105 P=1:L=LEN(A$):N=SW-1
110 IF P>L THEN 200
120 IF L-P<N THEN PRINT MID$(A$,P):GOTO 200
130 B=P+N
140 IF B>P AND MID$(A$,B,1)<>" " THEN B=B-1:GOTO 140
150 IF B=P THEN B=P+N
160 PRINT MID$(A$,P,B-P):P=B
170 IF MID$(A$,P,1)=" " THEN P=P+1:GOTO 170
180 GOTO 110
200 PRINT:PRINT "PRESS A KEY FOR ANOTHER"
210 IF INKEY$="" THEN 210
220 GOTO 30
```

### WEATHER

Two web services, one after the other. `ip-api.com` says roughly
where the FujiNet is, from its network address; `open-meteo.com`
gives the weather there. Every value is picked out with `JSONQUERY$`,
and the `DATA` lines turn the weather service's condition number into
words. (The first lines of the screen, which name the town, are left out
of Figure 29.)

```
CONDITIONS:  CLEAR
TEMPERATURE: 52.6 F
FEELS LIKE:  45.6 F
HUMIDITY:    71%
WIND:        12.6 MPH

AS OF 2026-12-20 10:00
```

*Figure 29. WEATHER.*

**WEATHER.BAS**

```basic
10 REM CURRENT WEATHER WHERE IP-API.COM PLACES THIS FUJINET, FROM OPEN-METEO
20 CLEAR 1000:CLS
30 PRINT "FINDING YOUR LOCATION..."
40 OPEN "I",#1,"N:http://ip-api.com/json/?fields=status,city,regionName,countryCode,lat,lon"
50 JSONPARSE #1
60 IF JSONQUERY$(1,"/status")<>"success" THEN CLOSE #1:PRINT "LOCATION LOOKUP FAILED":END
70 PL$=UCASE$(JSONQUERY$(1,"/city")+", "+JSONQUERY$(1,"/regionName")+" "+JSONQUERY$(1,"/countryCode"))
80 LA$=JSONQUERY$(1,"/lat"):LO$=JSONQUERY$(1,"/lon")
90 CLOSE #1
100 PRINT "GETTING THE WEATHER..."
110 U$="N:https://api.open-meteo.com/v1/forecast?latitude="+LA$+"&longitude="+LO$+"&timezone=auto"
120 U$=U$+"&current=temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code"
130 U$=U$+"&temperature_unit=fahrenheit&wind_speed_unit=mph"
140 OPEN "I",#1,U$
150 JSONPARSE #1
160 T$=JSONQUERY$(1,"/current/temperature_2m"):F$=JSONQUERY$(1,"/current/apparent_temperature")
170 H$=JSONQUERY$(1,"/current/relative_humidity_2m"):W$=JSONQUERY$(1,"/current/wind_speed_10m")
180 WC=VAL(JSONQUERY$(1,"/current/weather_code")):TM$=JSONQUERY$(1,"/current/time")
190 CLOSE #1
200 IF T$="" THEN PRINT "WEATHER LOOKUP FAILED":END
210 RESTORE
220 READ N,D$:IF N<>WC AND N>=0 THEN 220
230 IF LEN(TM$)>10 THEN MID$(TM$,11,1)=" "
240 CLS:PRINT "WEATHER FOR":PRINT PL$:PRINT
250 PRINT "CONDITIONS:  ";D$
260 PRINT "TEMPERATURE: ";T$;" F"
270 PRINT "FEELS LIKE:  ";F$;" F"
280 PRINT "HUMIDITY:    ";H$;"%"
290 PRINT "WIND:        ";W$;" MPH"
300 PRINT:PRINT "AS OF ";TM$
310 END
800 DATA 0,CLEAR,1,MAINLY CLEAR,2,PARTLY CLOUDY,3,OVERCAST,45,FOG,48,FREEZING FOG
810 DATA 51,LIGHT DRIZZLE,53,DRIZZLE,55,HEAVY DRIZZLE,56,FREEZING DRIZZLE,57,FREEZING DRIZZLE
820 DATA 61,LIGHT RAIN,63,RAIN,65,HEAVY RAIN,66,FREEZING RAIN,67,FREEZING RAIN
830 DATA 71,LIGHT SNOW,73,SNOW,75,HEAVY SNOW,77,SNOW GRAINS
840 DATA 80,LIGHT SHOWERS,81,SHOWERS,82,HEAVY SHOWERS,85,SNOW SHOWERS,86,HEAVY SNOW SHOWERS
850 DATA 95,THUNDERSTORM,96,THUNDERSTORM WITH HAIL,99,THUNDERSTORM WITH HAIL,-1,UNKNOWN
```

### NETCAT

A terminal in eight lines. Give it an address — `TELNET://` for a
bulletin board, `TCP://` for anything else — or press **ENTER**
for the one it suggests. Line 60 shows what has arrived with
`NREAD$`, which never waits; line 70 sends each key you press. The
`,1` in line 40 makes the line ending a plain CR, as a terminal
expects, and line 35 tells a telnet server the size of your screen.

```
\    /←←\ \  \ /←←\ \   ←←/ \←←/

\←←← \←←   \/  \←←  \  /←←←   /

The official BBS of
RetroBattlestations.com


Enter your username or NEW or VI
SITOR
User:
```

*Figure 30. NETCAT calling a bulletin board.*

**NETCAT.BAS**

```basic
10 REM A SMALL NETCAT: BREAK TO QUIT
20 CLEAR 1000:D$="N:TELNET://BBS.FOZZTEXX.COM:23/":SW=32:SH=16
24 REM COCO 3 WIDTH 40 OR 80
25 IF PEEK(&HFFFC)=&HFE THEN W=PEEK(&HE7) ELSE W=0
26 IF W=1 THEN SW=40:SH=24 ELSE IF W=2 THEN SW=80:SH=24
30 PRINT "ENTER URL, OR ENTER FOR":PRINT D$:LINE INPUT U$:IF U$="" THEN U$=D$
34 REM TELL A TELNET HOST THE SCREEN SIZE
35 IF INSTR(U$,"?")=0 AND INSTR(UCASE$(U$),"TELNET://")>0 THEN U$=U$+"?cols="+MID$(STR$(SW),2)+"&rows="+MID$(STR$(SH),2)
40 OPEN "D",#1,U$,1
50 IF EOF(1) THEN PRINT:PRINT "CLOSED":CLOSE #1:END
60 PRINT NREAD$(1,255);
70 K$=INKEY$:IF K$<>"" THEN PRINT #1,K$;
80 GOTO 50
```

### QRDEMO

The three sizes of QR code, one per key press, each with its text below
it where there's room. The second has the same address as the first in
lower case, which needs the next size up.

```


     ▄▄▄▄▄▄▄ ▄▄  ▄ ▄▄▄▄▄▄▄
     █ ▄▄▄ █ ▄ ▄ ▄ █ ▄▄▄ █
     █ ███ █ ██▄█▀ █ ███ █
     █▄▄▄▄▄█ ▄ ▄ ▄ █▄▄▄▄▄█
     ▄▄▄▄  ▄ ▄▀█▄▀▄  ▄▄▄ ▄
     ▄█▀▀▀█▄▀▄▀▀▄████▀▄▄ ▀
     ▀█▄█ █▄▄▀▀████▄█▀▀
     ▄▄▄▄▄▄▄ ▀▄█▄█▄▀▄ ▄ █
     █ ▄▄▄ █  █▀ ▀▀ ▀▀█▀▀▀
     █ ███ █ █▄▄▄  ▄▀█▀ ▀
     █▄▄▄▄▄█ █ ▄  ▄▄█ █▄▄

     HTTPS://FUJINET.ONLINE

```

*Figure 31. QRDEMO's first code.*

**QRDEMO.BAS**

```basic
10 REM QRCODE IN ITS THREE SIZES. A KEY SHOWS THE NEXT
20 FOR I=1 TO 3:READ U$,P
30 CLS 5:QRCODE U$
40 IF P>0 THEN PRINT@P,UCASE$(U$);
50 IF INKEY$="" THEN 50
60 NEXT:CLS
70 REM THE TEXT, AND WHERE ITS CAPTION FITS (0 = NOWHERE)
80 DATA "HTTPS://FUJINET.ONLINE",453
90 DATA "https://fujinet.online/",484
100 DATA "https://github.com/FujiNetWIFI/fujinet-firmware",0
```

### NETTEST

FujiDOS's own test of its network words, against `httpbin.org`, a
service made for testing: thirty checks, a dot for each that passes. It's
the best reference there is for exactly how each word behaves — and if
your FujiNet's firmware is too old for something, NETTEST says which.

```
FUJIDOS NETWORK TESTS

..............................
 30 PASSED, 0 FAILED
OK
```

*Figure 32. NETTEST, all passed.*

**NETTEST.BAS**

```basic
10 REM FUJIDOS NETWORK FEATURE TESTS, AGAINST HTTPBIN.ORG
20 CLEAR 1000:CLS:P=0:F=0
30 H$="N:https://httpbin.org/"
40 PRINT "FUJIDOS NETWORK TESTS":PRINT
100 REM CLOCK, GUID, IP AND STRING FUNCTIONS
110 T$="TIME$":R=(LEN(TIME$)=8):GOSUB 900
120 T$="DATE$":R=(LEN(DATE$)=10):GOSUB 900
130 T$="GUID$":R=(LEN(GUID$)=36):GOSUB 900
140 T$="UCASE$":R=(UCASE$("az{@`Zq1")="AZ{@`ZQ1" AND UCASE$("")=""):GOSUB 900
150 T$="LCASE$":R=(LCASE$("AZ[@`zQ1")="az[@`zq1" AND LCASE$("")=""):GOSUB 900
160 T$="TRIM$":R=(TRIM$("  A B "+CHR$(13)+CHR$(10))="A B" AND TRIM$("   ")="" AND TRIM$("")="" AND TRIM$("X")="X"):GOSUB 900
170 T$="URLENCODE$":R=(URLENCODE$("a b&c=d/~-_.Z9"+CHR$(255))="a%20b%26c%3Dd%2F~-_.Z9%FF" AND URLENCODE$("")=""):GOSUB 900
180 A$="A,BB,,D":T$="FIELD$":R=(FIELD$(A$,1,",")="A" AND FIELD$(A$,2,",")="BB" AND FIELD$(A$,3,",")="" AND FIELD$(A$,4,",")="D" AND FIELD$(A$,5,",")=""):GOSUB 900
185 T$="FIELD$, LONG DELIMITER":R=(FIELD$("K=V",2,"=")="V" AND FIELD$("A::B:C",2,"::")="B:C" AND FIELD$("",1,",")="" AND FIELD$("AB",1,"ABC")="AB"):GOSUB 900
190 I$=IP$:T$="IP$":R=(VAL(FIELD$(I$,1,"."))>0 AND LEN(FIELD$(I$,4,"."))>0 AND FIELD$(I$,5,".")=""):GOSUB 900
200 REM PLAIN GET
210 OPEN "I",#1,H$+"robots.txt"
215 T$="NETERR OK":R=(NETERR(1)=1):GOSUB 900
216 T$="NETERR(0) OK":R=(NETERR(0)=1):GOSUB 900
220 T$="LOF":R=(LOF(1)>0):GOSUB 900
230 LINE INPUT #1,A$:T$="LINE INPUT":R=(A$="User-agent: *"):GOSUB 900
240 LINE INPUT #1,A$:T$="LAST LINE AND EOF":R=(A$="Disallow: /deny" AND EOF(1)):GOSUB 900
245 T$="NETERR AT EOF":R=(NETERR(1)=136):GOSUB 900
246 T$="LOC AT EOF":R=(LOC(1)=0):GOSUB 900
250 CLOSE #1
260 OPEN "I",#1,H$+"status/404":T$="NETERR 404":R=(NETERR(1)=170):GOSUB 900:CLOSE #1
270 OPEN "I",#1,"WEATHER.BAS":T$="DISK FILE LOC":R=(LOC(1)>0):GOSUB 900:CLOSE #1
280 OPEN "I",#1,H$+"robots.txt",0:A$=NREAD$(1,5):B$=NREAD$(1,255)
285 T$="NREAD$":R=(A$="User-" AND MID$(B$,9,1)=CHR$(10) AND MID$(B$,10,15)="Disallow: /deny" AND NREAD$(1,9)=""):GOSUB 900:CLOSE #1
290 OPEN "I",#1,H$+"robots.txt":LINE INPUT #1,A$
295 T$="NREAD$ AFTER A LINE":R=(NREAD$(1,8)="Disallow"):GOSUB 900:CLOSE #1
296 B$="":FOR I=1 TO 9:READ X:B$=B$+CHR$(X):NEXT:DATA 0,13,10,255,128,127,254,1,0
297 OPEN "I",#1,H$+"base64/AA0K_4B__gEA",0:T$="NREAD$ BINARY":R=(NREAD$(1,255)=B$):GOSUB 900:CLOSE #1
298 OPEN "I",#1,H$+"base64/AA0K_4B__gEA":T$="NREAD$ BINARY, TEXT FILE":R=(NREAD$(1,255)=B$):GOSUB 900:CLOSE #1
300 REM HEADER ON A GET, READ BACK AS JSON
310 OPEN "D",#1,H$+"headers":HEADER #1,"X-Test: fujidos":JSONPARSE #1
320 T$="HEADER, JSONQUERY$":R=(JSONQUERY$(1,"/headers/X-Test")="fujidos"):GOSUB 900
330 CLOSE #1
340 REM THE FIRMWARE'S OWN USER-AGENT (FUJINET-FIRMWARE PR 2360)
350 OPEN "I",#1,H$+"user-agent":JSONPARSE #1
360 T$="USER-AGENT":R=(LEFT$(JSONQUERY$(1,"/user-agent"),8)="FujiNet/"):GOSUB 900
370 CLOSE #1
400 REM POST A FORM
410 OPEN "P",#1,H$+"post":HEADER #1,"Content-Type: application/x-www-form-urlencoded"
420 PRINT #1,"a=1&b=two";:JSONPARSE #1
430 T$="POST":R=(JSONQUERY$(1,"/form/b")="two"):GOSUB 900
440 CLOSE #1
500 REM DELETE
510 OPEN "K",#1,H$+"delete":JSONPARSE #1
520 T$="DELETE":R=(JSONQUERY$(1,"/url")="https://httpbin.org/delete"):GOSUB 900
530 CLOSE #1
600 REM XML AND HTML
610 OPEN "I",#1,H$+"xml":XMLPARSE #1
620 T$="XMLQUERY$":R=(XMLQUERY$(1,"/slideshow/@title")="Sample Slide Show"):GOSUB 900
630 CLOSE #1
640 OPEN "I",#1,H$+"html":HTMLPARSE #1
650 T$="HTMLQUERY$":R=(HTMLQUERY$(1,"h1")="Herman Melville - Moby-Dick"):GOSUB 900
660 CLOSE #1
700 REM TWO NETWORK FILES AT ONCE, ON UNITS 2 AND 3
710 OPEN "I",#1,"N2:https://httpbin.org/robots.txt":OPEN "I",#2,"N3:https://httpbin.org/robots.txt"
720 LINE INPUT #1,A$:LINE INPUT #2,B$
730 T$="TWO FILES":R=(A$=B$ AND A$="User-agent: *"):GOSUB 900
740 CLOSE #1,#2
800 PRINT:PRINT P;"PASSED,";F;"FAILED":END
890 REM A DOT FOR A PASS, A LINE FOR A FAILURE
900 IF R THEN P=P+1:PRINT ".";:RETURN
910 F=F+1:PRINT:PRINT "FAIL ";T$:RETURN
```

### DEMO

A guided tour of FujiDOS, a group of words per menu choice. Choose a
number and it shows each word working, with the statement it used. The
DEMO on the 1.3 test disk was written before `FINFO` and
`FUJIEXP`; a newer DEMO in the FujiDOS project shows them too.

```
       A TOUR OF FUJIDOS

 1 CLOCK AND FUJINET INFO
 2 STRING FUNCTIONS
 3 READING FROM THE NETWORK
 4 WEB APIS: JSON, XML, HTML
 5 QR CODES
 6 DISKS AND PRINTER
 7 SYSTEM COMMANDS
 Q QUIT

```

*Figure 33. DEMO's menu.*

**DEMO.BAS**

```basic
10 REM A TOUR OF FUJIDOS, ONE GROUP OF FEATURES PER MENU CHOICE
20 CLEAR 2000
30 IF PEEK(&HFFFC)=&HFE THEN WIDTH 32
40 H$="N:https://httpbin.org/":Q$=CHR$(34)
100 CLS:PRINT "       A TOUR OF FUJIDOS":PRINT
110 PRINT " 1 CLOCK AND FUJINET INFO"
120 PRINT " 2 STRING FUNCTIONS"
130 PRINT " 3 READING FROM THE NETWORK"
140 PRINT " 4 WEB APIS: JSON, XML, HTML"
150 PRINT " 5 QR CODES"
160 PRINT " 6 DISKS AND PRINTER"
170 PRINT " 7 SYSTEM COMMANDS"
180 PRINT " Q QUIT":PRINT:PRINT "YOUR CHOICE? ";
200 K$=INKEY$:IF K$="" THEN 200
210 IF K$="Q" THEN CLS:END
220 K=VAL(K$):IF K<1 OR K>7 THEN 200
230 ON K GOSUB 1000,2000,3000,4000,5000,6000,7000
240 GOTO 100
1000 T$="CLOCK AND FUJINET INFO":GOSUB 9000
1010 PRINT "THE FUJINET SUPPLIES THESE."
1020 PRINT "EACH IS EMPTY IF IT IS OFFLINE.":PRINT
1030 PRINT "TIME$ = ";TIME$
1040 PRINT "DATE$ = ";DATE$
1050 PRINT "IP$   = ";IP$
1060 PRINT:PRINT "GUID$, A NEW ONE EACH TIME:":PRINT GUID$
1070 PRINT:PRINT "THEY CAN BE READ BUT NOT SET."
1080 GOTO 9100
2000 T$="STRING FUNCTIONS":GOSUB 9000
2010 A$="  Hello, World  ":B$="RED,GREEN,BLUE"
2020 PRINT "A$ = [";A$;"]"
2030 PRINT "UCASE$(A$)":PRINT "  [";UCASE$(A$);"]"
2040 PRINT "LCASE$(A$)":PRINT "  [";LCASE$(A$);"]"
2050 PRINT "TRIM$(A$)":PRINT "  [";TRIM$(A$);"]"
2060 PRINT "URLENCODE$(TRIM$(A$))":PRINT "  ";URLENCODE$(TRIM$(A$))
2070 PRINT "FIELD$(";Q$;B$;Q$;",2,";Q$;",";Q$;")":PRINT "  ";FIELD$(B$,2,",")
2080 PRINT "(LOWERCASE SHOWS AS INVERSE)"
2090 GOTO 9100
3000 T$="READING FROM THE NETWORK":GOSUB 9000
3010 PRINT "A FILE NAME STARTING N: OPENS A"
3020 PRINT "URL ON A FILE NUMBER. THEN USE"
3030 PRINT "LINE INPUT #, EOF, LOF, CLOSE."
3040 PRINT:PRINT "OPEN ";Q$;"I";Q$;",#1,";Q$;"N:HTTPS://"
3050 PRINT "  HTTPBIN.ORG/ROBOTS.TXT";Q$:PRINT
3060 OPEN "I",#1,H$+"robots.txt"
3070 PRINT "LOF(1) =";LOF(1);"BYTES WAITING"
3080 IF EOF(1) THEN 3100
3090 LINE INPUT #1,A$:PRINT "> ";UCASE$(A$):GOTO 3080
3100 PRINT "NETERR(1) =";NETERR(1);"(136 = END)"
3110 CLOSE #1:GOSUB 9100
3200 T$="MORE ON NETWORK FILES":GOSUB 9000
3210 PRINT "OPEN MODES:"
3220 PRINT " I READ (HTTP GET)"
3230 PRINT " O WRITE (HTTP PUT)"
3240 PRINT " D BOTH WAYS (GET, TCP)"
3250 PRINT " P HTTP POST   K HTTP DELETE"
3260 PRINT:PRINT "NREAD$(F,N) READS UP TO N RAW"
3270 PRINT "BYTES, FOR BINARY DATA:"
3280 OPEN "I",#1,H$+"base64/AA0K_4B__gEA",0
3290 A$=NREAD$(1,255):CLOSE #1
3300 IF A$="" THEN PRINT " NO DATA":GOTO 3320
3310 FOR I=1 TO LEN(A$):PRINT ASC(MID$(A$,I,1));:NEXT:PRINT
3320 PRINT:PRINT "N1: TO N8: PICK ONE OF 8 UNITS,"
3330 PRINT "SO SEVERAL CAN BE OPEN AT ONCE."
3340 GOTO 9100
4000 T$="WEB APIS: JSON":GOSUB 9000
4010 PRINT "HEADER # ADDS A REQUEST HEADER."
4020 PRINT "JSONPARSE # READS THE REPLY AND"
4030 PRINT "JSONQUERY$ PICKS VALUES OUT."
4040 PRINT:PRINT "FROM ICANHAZDADJOKE.COM:":PRINT
4050 OPEN "D",#1,"N:https://icanhazdadjoke.com/"
4060 HEADER #1,"Accept: application/json"
4070 JSONPARSE #1:A$=UCASE$(JSONQUERY$(1,"/joke")):CLOSE #1
4080 IF A$="" THEN A$="NO JOKE TODAY"
4090 GOSUB 9200:GOSUB 9100
4100 T$="WEB APIS: POSTING A FORM":GOSUB 9000
4110 PRINT "MODE P POSTS WHAT YOU PRINT #,"
4120 PRINT "THEN YOU READ THE REPLY.":PRINT
4130 LINE INPUT "YOUR NAME? ";N$
4140 OPEN "P",#1,H$+"post":HEADER #1,"Content-Type: application/x-www-form-urlencoded"
4150 PRINT #1,"name="+URLENCODE$(N$);:JSONPARSE #1
4160 PRINT:PRINT "SENT: NAME=";URLENCODE$(N$)
4170 PRINT "HTTPBIN.ORG SAW:":PRINT " ";JSONQUERY$(1,"/form/name")
4180 CLOSE #1:GOSUB 9100
4200 T$="WEB APIS: XML AND HTML":GOSUB 9000
4210 PRINT "XMLPARSE # AND HTMLPARSE # WORK"
4220 PRINT "THE SAME WAY, WITH XMLQUERY$"
4230 PRINT "AND HTMLQUERY$.":PRINT
4240 OPEN "I",#1,H$+"xml":XMLPARSE #1
4250 PRINT "XML /SLIDESHOW/@TITLE:":PRINT " ";UCASE$(XMLQUERY$(1,"/slideshow/@title")):CLOSE #1
4260 OPEN "I",#1,H$+"html":HTMLPARSE #1
4270 PRINT "HTML H1:":PRINT " ";UCASE$(HTMLQUERY$(1,"h1")):CLOSE #1
4280 GOTO 9100
5000 T$="QR CODES":GOSUB 9000
5010 PRINT "QRCODE DRAWS TEXT AS A QR CODE"
5020 PRINT "ON THE 32-COLUMN SCREEN, FOR A"
5030 PRINT "PHONE TO SCAN. IT DRAWS BLACK"
5040 PRINT "ON BUFF, SO USE CLS 5 FIRST.":PRINT
5050 PRINT "CLS 5":PRINT "QRCODE ";Q$;"HTTPS://FUJINET.ONLINE";Q$
5060 PRINT:PRINT "QRCODE @POS,TEXT PUTS ITS TOP"
5070 PRINT "LEFT AT A PRINT @ POSITION."
5080 GOSUB 9100
5090 CLS 5:QRCODE "HTTPS://FUJINET.ONLINE":PRINT@453,"HTTPS://FUJINET.ONLINE";
5100 IF INKEY$="" THEN 5100
5110 RETURN
6000 T$="DISKS":GOSUB 9000
6010 PRINT "THE FUJINET HAS 4 DRIVES, #0 TO"
6020 PRINT "#3, EACH HOLDING A DISK IMAGE."
6030 PRINT:PRINT "BACKUP #0 TO #1"
6040 PRINT " COPIES DRIVE 0'S IMAGE TO THE"
6050 PRINT " SD CARD AND MOUNTS IT IN #1."
6060 PRINT "DSKINI #1,";Q$;"WORK";Q$
6070 PRINT " MAKES A BLANK WORK.DSK ON THE"
6080 PRINT " SD CARD AND MOUNTS IT IN #1."
6090 PRINT "COPY ";Q$;"A.BAS:#0";Q$;" TO #1"
6100 PRINT " COPIES A FILE BETWEEN DRIVES."
6110 PRINT "(NOT RUN: THEY WRITE TO THE SD)"
6130 GOSUB 9100
6200 T$="PRINTER":GOSUB 9000
6210 PRINT "FPRINT ON SENDS PRINT #-2 AND"
6220 PRINT "LLIST TO THE FUJINET PRINTER."
6230 PRINT "GET THE PAGES FROM THE FUJINET"
6240 PRINT "WEB PAGE. FPRINT OFF GOES BACK"
6250 PRINT "TO THE SERIAL PORT."
6260 PRINT:PRINT "PRINT A TEST PAGE NOW (Y/N)? ";
6270 K$=INKEY$:IF K$="" THEN 6270
6280 IF K$<>"Y" THEN RETURN
6290 FPRINT ON:PRINT #-2,"HELLO FROM FUJIDOS":PRINT #-2,DATE$;" ";TIME$:FPRINT OFF
6300 PRINT:PRINT:PRINT "SENT.":GOTO 9100
7000 T$="SYSTEM COMMANDS":GOSUB 9000
7010 PRINT "CPUSPEED SHOWS A COCO 3'S SPEED"
7020 PRINT "CPUSPEED HI OR LO SETS IT."
7030 PRINT "RIGHT NOW IT IS: ";:CPUSPEED
7040 PRINT:PRINT "CONFIG REBOOTS INTO THE FUJINET"
7050 PRINT "CONFIG PROGRAM, TO PICK DISKS."
7060 PRINT "LOBBY REBOOTS INTO THE FUJINET"
7070 PRINT "GAME LOBBY."
7080 PRINT:PRINT "FUJIDOS WORDS ARE RESERVED LIKE"
7090 PRINT "BASIC'S: CONFIG=1 IS AN ERROR."
7100 PRINT@480,"C = RUN CONFIG, ELSE THE MENU";
7110 K$=INKEY$:IF K$="" THEN 7110
7120 IF K$="C" THEN CONFIG
7130 RETURN
8990 REM TITLE T$
9000 CLS:PRINT T$:PRINT STRING$(LEN(T$),"-"):RETURN
9090 REM WAIT FOR A KEY
9100 PRINT@490,"PRESS A KEY";
9110 IF INKEY$="" THEN 9110
9120 RETURN
9190 REM PRINT A$ BROKEN AT SPACES
9200 P=1:L=LEN(A$):N=31
9210 IF P>L THEN RETURN
9220 IF L-P<N THEN PRINT MID$(A$,P):RETURN
9230 B=P+N
9240 IF B>P AND MID$(A$,B,1)<>" " THEN B=B-1:GOTO 9240
9250 IF B=P THEN B=P+N
9260 PRINT MID$(A$,P,B-P):P=B
9270 IF MID$(A$,P,1)=" " THEN P=P+1:GOTO 9270
9280 GOTO 9210
```

## Section III. Technical Information

How FujiDOS is put together: where it lives in memory, how it talks to
the FujiNet, and how a disk is laid out, sector by sector.

This section is for machine-language programmers, and for the curious.
You can use FujiDOS for years without reading a word of it.

## 13. Inside FujiDOS

### The ROM

FujiDOS is a 16K cartridge ROM for `$C000`–`$FEFF`; the last 256
bytes are left empty, because a Color Computer 3 keeps its vectors there.

| Address | What's there |
|---|---|
| `$C000-$C001` | `DK`: the mark Color BASIC looks for in a disk ROM |
| `$C002` | Cold start |
| `$C004-$C005` | Address of DSKCON, the sector routine (Chapter 14) |
| `$C006-$C007` | Address of DSKCON's parameters, `$00EA` |
| `$C00A-$C00B` | Address of the `DOS` command |
| `$C000-$DFFF` | The lower 8K: Disk Extended Color BASIC 1.1 with HDB-DOS's changes; the DriveWire driver from `$D930` |
| `$E000-$FDFF` | The upper 8K: the FujiNet words, FlexiKey, and in the serial-port ROMs the serial routines |
| `$FE00-$FEFF` | Unused |

### The Color Computer 3's Upper 8K

A Color Computer 3 copies its ROMs into RAM at power-up — but only the
first 8K of a cartridge. FujiDOS's upper 8K needs looking after:

- With **512K or more**, FujiDOS copies its upper 8K into RAM
  block `$2F` (physical `$5E000`–`$5FFFF`) and maps it in
  at `$E000` whenever a FujiDOS word, a line edit or a file transfer
  runs. A program that writes over block `$2F` crashes FujiDOS the
  next time it's needed; one that changes the memory management unit must
  put task 0's last page (`$FFA7`) back as it found it.
- With **128K**, FujiDOS switches to ROM mode and runs the upper
  8K straight from the cartridge, at normal speed, for the length of each
  word, and puts everything back afterwards.

### RAM FujiDOS Uses

Besides Disk BASIC's own memory — `$0600`–`$0988`, then the
direct-access buffer and the file buffers from `$0989` — FujiDOS
keeps a few things of its own:

| Address | What's there |
|---|---|
| `$0149-$0151` | HDB-DOS: `$014E` floppy drives (`DRIVE OFF`), `$0150` highest drive (255), `$0151` the slot from `DRIVE #` |
| `$01D1-$01D5` | FlexiKey's pointers |
| `$01DA-$02D9` | FlexiKey's line, in the cassette buffer |
| `$0600-$07FF` | The two sector buffers; `FINFO`, `QRCODE`, `BACKUP #`, `DSKINI #` and `FUJIEXP` use them too |
| `$095A` | The current drive (`DRIVE`) |
| `$0980` | `NETERR(0)` |
| `$0981` | `FPRINT`: 0 off, `$80` on, `$81` a job open |

A network file uses its file buffer: 128 bytes for what's coming in,
128 for what's going out, and a few more for its unit, mode and line
ending.

### How the Words Are Found

Color BASIC calls through RAM hooks at `$015E` on, so that a disk
ROM can add to it. FujiDOS adds its own code to several of them:

- At the start of each statement, it compares the text with its command
  words. A statement that starts with a token, or with a letter no FujiDOS
  word starts with, goes straight on to BASIC.
- At the start of each expression term, it compares the text with its
  function words.
- In direct mode BASIC would run the first statement before the
  statement hook sees it, so FujiDOS takes the hook that crunches a typed
  line and sends direct statements through its own check.
- On a Color Computer 2, BASIC's `IF` is in ROM and runs
  `THEN` and `ELSE` statements without the hook, so FujiDOS does
  `IF` itself. A Color Computer 3's BASIC is in RAM, and FujiDOS
  patches its `IF` instead.
- The file hooks — open, character in and out, `EOF`, `LOF`,
  `LOC`, close — send `N:` files to the network.

### DriveWire

FujiDOS talks to the FujiNet with **DriveWire**, Boisy Pitre's
protocol for serving a Color Computer's disks from another computer. A
transfer is a few bytes each way:

- **Becker port**: status at `$FF41` (bit 1 set when a byte
  is waiting), data at `$FF42`. No speed to set, and no time limit.
- **Serial port**: out on `$FF20` bit 1, in on `$FF22`
  bit 0, 8 data bits, no parity, 1 stop bit, timed by counting the 6809's
  cycles: 38,400 bps on a Color Computer 1, 57,600 on a 2, 115,200 on a 3 at
  double speed. A reply that hasn't started in about 1.4 seconds (0.7 on a
  Color Computer 3) is given up; network replies get about 30 seconds.

Interrupts are off during each transfer. A sector read is

```
[ $D2 ][ slot ][ LSN high ][ LSN mid ][ LSN low ]
```

then 256 bytes back, a 2-byte checksum from the Computer, and a status
byte from the FujiNet; a bad checksum is retried up to 8 times. A write is
`$57`, the same 4 bytes, the 256 bytes of data and the checksum. The
**LSN** is the sector's number in the image, from the start of disk 0
(Chapter 14).

### What the Words Send

The FujiNet words are DriveWire commands too: `$E2` for the
FujiNet's own commands, `$E3` for a network unit, `$E5` for the
clock and `$50` for the printer. The *FujiNet Programmer's
Handbook for the Color Computer* describes each command fully.

| Word | Commands |
|---|---|
| TIME\$, DATE\$ | \$E5 \$54 \$00, 7 bytes back |
| IP\$, FINFO | \$E2 \$E8 (adapter configuration, 140 bytes) |
| GUID\$ | \$E2 \$BB |
| CONFIG, LOBBY | \$E2 \$D6 boot mode 0 or 2, then a cold start |
| FUJIEXP | \$E2 \$F4 \$F3 \$F9 \$F7 \$F6 \$F5 \$F2 \$E2 \$F8 |
| BACKUP # | \$E2 \$F2 \$F9 \$DA \$D8 (copy file) \$E2 \$F8 |
| DSKINI # | \$E2 \$E7 (new disk) \$E2 \$F8 |
| QRCODE | \$E2 \$BC \$BD \$BE \$BF |
| OPEN N: | $E3 unit 'O' mode 0, the 256-byte name |
| PRINT #, INPUT # | $E3 unit 'W' / 'R', 128 bytes at most |
| EOF, LOF, LOC, NETERR | $E3 unit 'S' (4-byte status) |
| HEADER | $E3 unit 'M' mode 3, then 'W' |
| JSONPARSE | \$E3 unit \$FC type, \$FB (ASCII), 'P' |
| JSONQUERY\$ | \$E3 unit 'Q', the 256-byte path, then a read |
| CLOSE | $E3 unit 'C' |
| FPRINT ON | \$50 for each character, \$46 to end the job |

### Building FujiDOS

FujiDOS is built with `lwasm` from William Astle's LWTOOLS, and the
test disk with `decb` from ToolShed:

```
git clone https://github.com/RichStephens/fujidos-coco
cd fujidos-coco
make           # the five ROMs
make disk      # fdtests.dsk
```

One source makes every ROM; the `Makefile` chooses with symbols:

|  |  |
|---|---|
| fujidos.rom | -DDW -DLevel=2 -DBECKER |
| …-coco1.rom | -DDW -DLevel=1 -DBAUD38400 |
| …-coco2.rom | -DDW -DLevel=1 |
| …-coco3.rom | -DDW -DLevel=2 |

The 1.3 ROMs built from the `1.3` tag are byte for byte the ones on
the releases page.

## 14. How Much Can One Disk Hold?

### Tracks, Sectors, Granules

A FujiDOS disk is laid out exactly as a Radio Shack diskette was: 35
**tracks**, numbered 0 to 34, each of 18 **sectors**, numbered 1
to 18, each of 256 bytes. That's 630 sectors, 161,280 bytes.

Files are given space a **granule** at a time: 9 sectors, half a
track, 2,304 bytes. There are 68 granules — two on every track but track
17 — so a disk holds 156,672 bytes of files.

Granule *g* is on track *g*/2 (rounded down), plus one if that
is 17 or more; it is sectors 1–9 if *g* is even, 10–18 if odd. So
granule 0 is track 0, sectors 1–9; granule 34 is track 18, sectors 1–9.

### Track 17

Track 17 is the disk's catalog:

| Sector | Holds |
|---|---|
| 2 | The file allocation table |
| 3–11 | The directory: 8 entries a sector, 72 files at most |
| 17 | The disk's name (`RENAME DRIVE`), ending with a zero byte |
| 1, 12–16, 18 | Nothing |

### The Allocation Table

The first 68 bytes of sector 2 are one per granule:

- `$FF` — the granule is free.
- `$00`–`$43` — it's in use, and the number is the file's
  next granule.
- `$C0`–`$C9` — it's a file's last granule, and the low
  four bits say how many of its sectors are used.

### The Directory

Each 32-byte entry:

| Bytes | Holds |
|---|---|
| 0–7 | Name, padded with spaces. `$00` in byte 0: a killed file; `$FF`: never used, and the end of the directory. |
| 8–10 | Extension |
| 11 | Type: 0 BASIC program, 1 BASIC data, 2 machine language, 3 editor source |
| 12 | `$00` binary, `$FF` ASCII |
| 13 | First granule |
| 14–15 | Bytes used in the last sector |
| 16–31 | Unused |

### Disks in an Image

The FujiNet sees an image as a row of sectors, numbered from 0 — the
**logical sector number**, or LSN. Disk *d* of an image, track
*t*, sector *s* is

`LSN = 630 × d + 18 × t + s − 1`

So disk 0's directory sector (track 17, sector 3) is LSN 308 — the
sector every `DIR` reads — and disk 1's is LSN 938.

### Reading a Sector from BASIC

#### DSKI$

*Layer: Disk BASIC*

```
DSKI$ drive,track,sector,string1,string2
DSKO$ drive,track,sector,string1,string2
```

Errors: ?FC track over 34, sector not 1–18, drive over 255; ?OS string space; ?IO

`DSKI$` reads one sector:
its first 128 bytes into `string1`, the rest into
`string2`. `DSKO$` writes one, from the two strings.

Those two strings need 256 bytes of string space, more than BASIC's 200
at power-up — hence the `CLEAR` in line 10. This program reads the
first directory sector and prints the first four entries:

```basic
10 CLEAR 500:DSKI$ 0,17,3,A$,B$
20 FOR E=0 TO 3
30 N$=MID$(A$,E*32+1,8):X$=MID$(A$,E*32+9,3)
40 G=ASC(MID$(A$,E*32+14,1))
50 PRINT N$;".";X$;" GRANULE";G
60 NEXT E
```

```
RUN
DADJOKE .BAS GRANULE 34
DEMO    .BAS GRANULE 35
NETCAT  .BAS GRANULE 36
NETTEST .BAS GRANULE 37
OK
```

*Figure 34. The test disk's directory, by hand.*

`DSKO$` writes whatever you give it, directory and allocation table
included, without a question. Practice on a copy.

### DSKCON

A machine-language program reads and writes sectors through
**DSKCON**, the routine whose address is at `$C004`. Put the
request in six bytes of direct-page memory, then `JSR [$C004]`:

|  |  |  |
|---|---|---|
| $EA | DCOPC | 2 to read, 3 to write |
| $EB | DCDRV | Drive, 0–255 |
| $EC | DCTRK | Track, 0–34 |
| $ED | DCSEC | Sector, 1–18 |
| \$EE-\$EF | DCBPT | Address of a 256-byte buffer |
| $F0 | DCSTA | Comes back 0 if all went well |

The drive is a disk in the current slot, as everywhere else. A failure
over DriveWire comes back as `$80`. This BASIC program does it with a
five-byte routine, `JSR [$C004] : RTS`, to read the allocation table
and count the free granules:

```basic
10 REM JSR [$C004] : RTS
20 POKE &H3E00,&HAD:POKE &H3E01,&H9F:POKE &H3E02,&HC0
30 POKE &H3E03,&H04:POKE &H3E04,&H39
40 POKE &HEA,2:POKE &HEB,0:POKE &HEC,17:POKE &HED,2
50 POKE &HEE,&H3F:POKE &HEF,0
60 EXEC &H3E00
70 PRINT "STATUS";PEEK(&HF0)
80 F=0:FOR G=0 TO 67
90 IF PEEK(&H3F00+G)=255 THEN F=F+1
100 NEXT G
110 PRINT F;"FREE GRANULES"
```

```
RUN
STATUS 0
 59 FREE GRANULES
OK
```

*Figure 35. DSKCON, from BASIC.*

## Appendix A. Error Messages

An error stops your program and prints `?` and two letters —
`?IO ERROR`, or `?IO ERROR IN 40` in a program — and closes
every open file. HDB-DOS and FujiDOS add no letters of their own; their
errors use these.

### Color and Extended BASIC

| Code | Meaning | From the disk system, when |
|---|---|---|
| `NF` | NEXT without FOR |  |
| `SN` | Syntax error | A FujiDOS word used as a variable, or with something after it that it doesn't take |
| `RG` | RETURN without GOSUB |  |
| `OD` | Out of data |  |
| `FC` | Illegal function call | A drive over 255, a slot over 3, a track or sector out of range, a bad `QRCODE` position |
| `OV` | Overflow |  |
| `OM` | Out of memory | `BACKUP` hasn't room for a track; `FILES` |
| `UL` | Undefined line |  |
| `BS` | Bad subscript |  |
| `DD` | Redimensioned array |  |
| `/0` | Division by zero |  |
| `ID` | Illegal direct | `INPUT #` typed at `OK` |
| `TM` | Type mismatch | A number where a string belongs |
| `OS` | Out of string space | `DSKI$` without a `CLEAR` |
| `LS` | String too long | `URLENCODE$` over 255; `QRCODE` text too long |
| `ST` | String formula too complex |  |
| `CN` | Can't continue |  |
| `FD` | Bad file data | `INPUT #` of a string into a number |
| `AO` | File already open | A file number, or network unit, already in use |
| `DN` | Device number | A file number past `FILES`; `N:` on a file past 8; `BACKUP` with no drive |
| `IO` | Input/output error | The FujiNet didn't answer, or refused: a missing disk in a drive, a failed network `OPEN`, no `SD` host |
| `FM` | Bad file mode | Reading an `O` file; a bad `OPEN` mode; `MERGE` of a non-ASCII file; `GET` on a network file |
| `NO` | File not open |  |
| `IE` | Input past end | Reading past `EOF` |
| `DS` | Direct statement in file |  |
| `UF` | Undefined function |  |
| `NE` | File not found | Also `FUJIEXP` with no FUJIEXP disk |
| `HP` | High-resolution print | Color Computer 3: `QRCODE` in `WIDTH 40` or `80` |

### Disk BASIC

| Code | Meaning | When |
|---|---|---|
| `BR` | Bad record | Record number 0 or too big |
| `DF` | Disk full | No free granule, or 72 files |
| `OB` | Out of buffer space | A record longer than the `FILES` buffer; files open on more than four drives |
| `WP` | Write protected | Not on a FujiNet: a read-only image gives `?IO` |
| `FN` | Bad file name |  |
| `FS` | Bad file structure | A damaged allocation table |
| `AE` | File already exists | `RENAME`; a same-drive `COPY`; `BACKUP #` or `DSKINI #` of a name already on the card |
| `FO` | Field overflow | `FIELD` longer than the record |
| `SE` | Set to non-fielded string | `LSET` or `RSET` of an ordinary string |
| `VF` | Verification error | `VERIFY ON` read back a different sector |
| `ER` | Past end of record | Writing or reading past a record's end |

## Appendix B. Reserved Words

These are the words the disk system adds to BASIC. None can be a
variable name, and — for the FujiDOS words, which aren't tokens — no
variable name may *start* with one (Chapter 8).

### Disk BASIC

`AS  BACKUP  COPY  CVN  DIR  DOS  DRIVE  DSKI$  DSKINI  DSKO$ FIELD  FILES  FREE  KILL  LOAD  LOC  LOF  LSET  MERGE  MKN$  RENAME RSET  SAVE  UNLOAD  VERIFY  WRITE`

HDB-DOS adds no words; it gives new meanings to `DRIVE #`,
`DRIVE ON`, `DRIVE OFF`, `DRIVE STOP`,
`DRIVE RESTORE`, `RENAME DRIVE` and `RUNM`.

### FujiDOS: statements

`CONFIG  CPUSPEED  FINFO  FPRINT  FUJIEXP  HEADER  HTMLPARSE JSONPARSE  LOBBY  QRCODE  XMLPARSE`

### FujiDOS: functions

`DATE$  FIELD$  GUID$  HTMLQUERY$  IP$  JSONQUERY$  LCASE$  NETERR NREAD$  TIME$  TRIM$  UCASE$  URLENCODE$  XMLQUERY$`

### Names That Collide

Because the FujiDOS words are found by their first letters, these make
`?SN ERROR` at the start of a statement:

- any name that starts `CONFIG`, `CPUSPEED`, `FINFO`,
  `FPRINT`, `FUJIEXP`, `HEADER`, `HTMLPARSE`,
  `JSONPARSE`, `LOBBY`, `QRCODE` or `XMLPARSE`;
- a numeric variable that starts `NETERR`;
- the string variables `DATE$`, `GUID$`, `IP$`,
  `TIME$` and the rest of the function names above.

Put `LET` in front to assign to a numeric variable such as
`CONFIGURED`. There's no way round the string names; choose
another.

## Appendix C. Network Error Codes

`NETERR(n)` and `NETERR(0)` return these, from the FujiNet's
firmware. 1 means all is well.

| Code | Meaning |
|---|---|
| `1` | Success |
| `131` | Write only |
| `132` | Invalid command |
| `135` | Read only |
| `136` | End of data — the normal end of a file |
| `138` | Timed out (HTTP 408) |
| `144` | A fatal error; also FujiDOS's own code when the FujiNet doesn't answer a status request |
| `146` | Not implemented (HTTP 405) |
| `151` | File exists |
| `162` | No space on the device |
| `165` | Bad device specification — a malformed `N:` name |
| `166` | Invalid point |
| `167` | Access denied (HTTP 423, 451) |
| `170` | File not found (HTTP 404, 410) |
| `200` | Connection refused |
| `201` | Network unreachable |
| `202` | Socket timed out |
| `203` | Network down |
| `204` | Connection reset |
| `205` | Connection already in progress |
| `206` | Address in use |
| `207` | Not connected — for the web, often a name that doesn't exist |
| `208` | Server not running |
| `209` | No connection waiting |
| `210` | Service not available |
| `211` | Connection aborted |
| `212` | Bad user name or password (HTTP 401, 402, 403, 407) |
| `213` | Couldn't parse JSON |
| `214` | Client error (most other HTTP 4xx) |
| `215` | Server error (HTTP 5xx) |
| `216` | Not a format this device can convert |
| `255` | The FujiNet ran out of memory |

A web server's success codes (HTTP 200–208, 226) are all 1.

## Appendix D. Quick Reference

### Slots and the FujiNet

| Type | To |
|---|---|
| `DRIVE #s` | use FujiNet drive slot *s* (0–3) |
| `DSKINI #s,"NAME"` | make NAME.DSK on the SD card, put it in slot *s* |
| `BACKUP #s TO #d` | copy slot *s*'s image to the SD card, into slot *d* |
| `COPY "F:#s" TO #d` | copy a file between slots |
| `CONFIG` | go to the FujiNet's CONFIG |
| `LOBBY` | go to the game lobby |
| `FUJIEXP` | start the FujiNet Explorer |
| `FINFO` | print the FujiNet's network settings |
| `CPUSPEED [HI\|LO]` | show or set a CoCo 3's speed |

### Disks

| Type | To |
|---|---|
| `DIR [d]` | list a disk |
| `DRIVE d` | make disk *d* (0–255) the current one |
| `SAVE "F"[,A]` | save the program (as ASCII) |
| `LOAD "F"[,R]` | load (and run) a program |
| `RUN "F"` | load and run a program |
| `MERGE "F"[,R]` | add an ASCII program's lines |
| `KILL "F.EXT"` | remove a file |
| `RENAME "A" TO "B"` | rename a file |
| `COPY "A" TO "B"` | copy a file |
| `BACKUP d TO e` | copy a whole disk |
| `DSKINI d` | empty a disk |
| `RENAME DRIVE d,"N"` | name a disk |
| `FREE(d)` | free granules |
| `VERIFY ON\|OFF` | check every write |
| `UNLOAD d` | close a drive's files |
| `SAVEM "F",s,e,x` | save machine language |
| `LOADM "F"[,o]` | load machine language |
| `RUNM "F"` | load and start machine language |
| `DOS [d]` | boot OS-9, or run AUTOEXEC.BAS |
| `DRIVE ON\|OFF [n]` | FujiNet or floppy for drives 0–3 |
| `DSKI$ d,t,s,A$,B$` | read a sector |
| `DSKO$ d,t,s,A$,B$` | write a sector |

### Files

| Type | To |
|---|---|
| `FILES n[,size]` | room for *n* files |
| `OPEN "I\|O",#f,"F"` | a sequential file |
| `OPEN "D",#f,"F",len` | a direct-access file |
| `PRINT #f / WRITE #f` | write |
| `INPUT #f / LINE INPUT #f` | read |
| `EOF(f)` | -1 at the end |
| `FIELD #f,w AS A$...` | lay out a record |
| `LSET / RSET` | fill a field |
| `PUT #f,r / GET #f,r` | write / read a record |
| `LOC(f) / LOF(f)` | next record / last record |
| `MKN$(x) / CVN(a$)` | number to 5 bytes and back |
| `CLOSE [#f]` | finish a file (all files) |

### The Network

| Type | To |
|---|---|
| `OPEN "m",#f,"N:url"[,e]` | modes I O D R P K; line ending 0–3 |
| `HEADER #f,"N: V"` | add an HTTP header |
| `JSONPARSE #f` | parse the reply (also XML-, HTMLPARSE) |
| `JSONQUERY$(f,p$)` | a value (also XML-, HTMLQUERY$) |
| `NREAD$(f,n)` | up to *n* bytes that have arrived |
| `LOF(f) / LOC(f)` | bytes waiting / -1 while connected |
| `NETERR(f) / NETERR(0)` | error code / last OPEN's |
| `TIME$ / DATE$` | the FujiNet's clock |
| `IP$ / GUID$` | address / a new GUID |
| `UCASE$ LCASE$ TRIM$` | tidy a string |
| `URLENCODE$(a$)` | make a string safe in a URL |
| `FIELD$(a$,n,d$)` | piece *n* of a string |
| `FPRINT ON\|OFF` | printing to the FujiNet |
| `QRCODE [@p,]"T"` | draw a QR code |

### FlexiKey

| Type | To |
|---|---|
| **→** | next character of the last line |
| **SHIFT** **→** | all the rest |
| **SHIFT** **↑** | insert |
| **↓** | skip a character |
| **SHIFT** **↓** | end the line without running it |
| **SHIFT** **CLEAR** | next key literally |

## Appendix E. Troubleshooting

| Symptom | Remedy |
|---|---|
| The Computer stops after the sign-on and beep, with no `OK` | The Becker-port ROM is waiting for the FujiNet. Make sure it's on and connected, then press **RESET**. Hold **SHIFT** at power-up to reach `OK` without reading the disk. |
| The last line of the power-up screen says `HDB-DOS` | Your cartridge has plain HDB-DOS. See Chapter 2. |
| `?SN ERROR` on a FujiDOS word | Check the spelling — FujiDOS words are capitals, and `FPRINT ON` needs its space. On a variable: it starts with a FujiDOS word; rename it or use `LET`. |
| `?IO ERROR` on `DIR` | Nothing is in that slot, or you asked for a disk past the end of the image. `DRIVE #0` and `DRIVE 0` get you back to the start. |
| Every disk command waits forever | Someone typed `DRIVE OFF`. Press **RESET** and type `DRIVE ON`. |
| `?IO ERROR` on `OPEN "...",#1,"N:..."` | Type `PRINT NETERR(0)` and look it up in Appendix C. 200: nobody answered at that address and port. 165: a mistake in the name. |
| A web address gives nothing back, and `NETERR` is 207 | The FujiNet couldn't reach the server. Check the spelling of the name, and that the FujiNet has WiFi (`FINFO`). |
| `?DN ERROR` on `OPEN "I",#3,...` | Type `FILES 3` (or more) first. |
| A query gives `""` | The path is wrong — JSON names are case-sensitive, so type them in lower case where the service does (**SHIFT** **0**). List numbers count from 0. |
| `XMLPARSE`, `HTMLPARSE` or a failed `OPEN`'s `NETERR(0)` doesn't work | Update the FujiNet's firmware (Chapter 2). |
| `BACKUP #` or `DSKINI #` gives `?IO ERROR` | The FujiNet needs a host named `SD` in capitals. For `BACKUP #`, the slot you copy from must hold an image. |
| `BACKUP #` gives `?AE ERROR` | A file of that name is already in the SD card's top folder — perhaps the very image you're copying. |
| A program's timing is off on a Color Computer 3 | Disk and network transfers leave it at double speed. Type `CPUSPEED LO` after them. |
| `FINFO` or `FUJIEXP` answer `?SN ERROR` in the FujiNet Go CoCo Desktop | The desktop has FujiDOS 1.0. Its next release will catch up. |

## Appendix F. Version History

### 1.3 — December 16, 2026

- `FINFO` prints the FujiNet's network settings and firmware
  version.
- `FUJIEXP` starts the newest FujiNet Explorer disk, from the SD
  card or `tnfs.fujinet.online`.

### 1.2 — December 7, 2026

- Fixed a crash at power-up on a 2-megabyte Color Computer 3 with the
  GIME-Z.

### 1.1 — November 28, 2026

- ROMs for the serial-port FujiNet cartridge, for the Color Computer 1
  (38,400 bps), 2 (57,600) and 3 (115,200), and all three as one image for
  its 27C512.

### 1.0 — November 24, 2026

- HDB-DOS 1.5 for the Becker port, as a 16K ROM for the Color Computer
  2 and 3.
- `CONFIG` and `LOBBY`; `TIME$`, `DATE$`,
  `GUID$`, `IP$`; `UCASE$`, `LCASE$`, `TRIM$`,
  `URLENCODE$`, `FIELD$`.
- Network files, with `HEADER`, `NREAD$`, `NETERR` and
  JSON, XML and HTML queries.
- `FPRINT`; `BACKUP #`, `DSKINI #`, `COPY` between
  slots; `QRCODE`; `CPUSPEED`.
- The test disk.
