# FujiNet Superboard II / Challenger 1P Users Manual

*Preliminary edition, December 2026. The wiki edition of the PDF in
`fujinet-manuals/osic1p/users-manual/`; `make wiki` rebuilds this page from
`wiki/template.md`, so edit the template.*

> **About this preliminary edition.** This manual describes the FujiNet card for the Ohio
> Scientific Superboard II and Challenger 1P, Revision 0. It was written from the card's
> design files and firmware. Every screen on this page was captured from the real CONFIG
> program running on the card's own firmware in an emulator: MAME's Challenger 1P with the
> card's bus code grafted in, talking to the FujiNet's firmware built for a PC. Cable
> routing, mounting and anything else only a real machine can show may change as the first
> boards are tried. The firmware is the branch `osic1p-dev` of
> [tschak909/fujinet-firmware](https://github.com/tschak909/fujinet-firmware/tree/osic1p-dev),
> not yet in a release; CONFIG's source is the branch `osic1p-dev` of
> [FujiNetWIFI/fujinet-config](https://github.com/FujiNetWIFI/fujinet-config/tree/osic1p-dev).
> The disks this page uses are on `APPS.IRATA.ONLINE` (host slot 3), in `OSI/`: see
> [Where the disks are](#where-the-disks-are).

Superboard II and Challenger 1P are names Ohio Scientific, Inc. gave its computers. FujiNet
is not affiliated with Ohio Scientific or its successors.

![The card and the computer](images/c1p-system.png)

## Contents

- [A. Introduction](#a-introduction)
- [B. Setting up the computer](#b-setting-up-the-computer)
- [C. CONFIG and disks](#c-config-and-disks)
- [D. The card's hardware](#d-the-cards-hardware)
- [E. Troubleshooting hints](#e-troubleshooting-hints)
- [F. Summary of CONFIG's keys](#f-summary-of-configs-keys)

## A. Introduction

The FujiNet card plugs into J1, the 40-pin expansion socket of the Model 600 board, where
Ohio Scientific's Model 610 accessory board plugs in. It does the 610's work, and then some:

- **24K of memory** at $2000-$7FFF, three blocks of 8K. With the 600 board's 8K, BASIC has
  31999 bytes free.
- **Four disk drives,** A to D, answering exactly as the 610's mini-floppy interface. The
  ROM's D boots from them; OS-65D, PICO-DOS and CP/M-65 run from them unchanged. The
  diskettes are `.65D` disk images on the card's microSD or on a server.
- **The FujiNet:** joined to your WiFi, it keeps the disk images, reaches servers, and
  answers programs (see the Programmers Manual).

You will need: the card; a 40-wire ribbon with a DIP-40 plug at each end, straight through
(the 610's own, or any DIP-40 jumper; keep it short); a USB-C cable and a 5 V charger of
1 A or more (J1 carries no power for the card); a Superboard II or Challenger 1P with all
8K on its 600 board (CONFIG loads at $1000); your monitor or TV; a WiFi network.

> **WARNING:** never plug or unplug the ribbon with the computer or the card on. Revision 0
> is a bare board with no case: hold it by its edges, and mind static.

## B. Setting up the computer

![The card's parts](images/card-top.png)

- **J1** takes the ribbon from the computer's J1; pins numbered as OSI numbers J1.
- **J2** is wired pin for pin to J1: a real 610 or 620 can plug in behind the card.
- **USB-C:** the card's only power, and how its firmware is updated.
- **microSD:** disk images.
- **Switches RAM and FLOPPY:** ON forces that part of the card off, for a machine that keeps
  a real 610. Both OFF otherwise.
- **Status light:** white when the FujiNet is on your network; an orange flicker while busy.
  **Red light:** the card is waiting on the FujiNet.
- **RESET** starts the card over. BOOTSEL, S3 RST and S3 BOOT are for firmware work.

### Where the card goes

OSI mounted the 610 inside the Challenger 1P's case, directly under the 600 board, and over
the circuit part of a Superboard II. The card can go in either place on spacers, or beside
the computer. The ribbon must reach J1, the USB-C cable must reach the card, and the card
must not touch metal or the 600 board.

### Connecting the ribbon

J1 on the 600 board is the 40-pin socket beside the 6502, marked EXPANSION CONNECTOR on
OSI's parts layout. Pin 1 is next to the notch at both ends (the card's notch faces its
USB-C edge). Plug the ribbon pin 1 to pin 1 at both ends, and check no pin folded under.

| A real 610 has | Set the card's switches |
|---|---|
| memory | RAM ON |
| the disk interface | FLOPPY ON |
| both | both ON |
| neither, or no 610 | both OFF |

**Power:** switch the card on before the computer: it watches for the computer coming on, and has CONFIG ready in drive A when it does.

### Getting up and running

1. Plug in the card's USB-C.
2. Turn on the computer and the TV.
3. With SHIFT LOCK down, press BREAK: the ROM's prompt appears.

```
D/C/W/M ?_
```

4. Press **D**. The computer boots from drive A, which the card has filled with CONFIG.

```
 FUJINET CONFIG HOME-NE
- HOST SLOTS -----------
> 1 SD
  2 FUJINET.ONLINE
  3 APPS.IRATA.ONLINE
  4 FUJINET.DILLER.ORG
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY

------------------------
 ESC MOUNTS AND BOOTS
 RET OPEN E EDIT 1-8
 P DRIVES C WIFI K CARD
```

The card asks the FujiNet for CONFIG each time the computer is switched on. BREAK doesn't:
BREAK then D boots the disk in drive A again.

**BASIC:** BREAK, C, then RETURN at MEMORY SIZE? and TERMINAL WIDTH?

```
D/C/W/M ?
MEMORY SIZE?
TERMINAL WIDTH?

 31999 BYTES FREE

OSI 6502 BASIC VERSION 1
.0 REV 3.2
COPYRIGHT 1977 BY MICROS
OFT CO.

OK
_
```

With the card's RAM off, BASIC says 7423 BYTES FREE.

## C. CONFIG and disks

### Joining your network

The first time, CONFIG lists the networks it found. Choose yours with U and D, RETURN, then
type the password and RETURN. R looks again.

```
 FUJINET CONFIG NO WIFI
- WIFI NETWORKS --------
> HOME-NETWORK     ████
  KITCHEN-2G       ███
  GUEST            ███
  ARCADE           ██
  NEIGHBOR         █
  FREE-CAFE        █
  <ENTER A NAME>

------------------------
 CHOOSE A NETWORK.
 RET CHOOSE U/D MOVE
 R LOOK AGAIN ESC SKIP
```

C on the slots shows what the FujiNet knows about the network, with the firmware (FW),
CONFIG (CFG) and library (LIB) versions:

```
 FUJINET CONFIG HOME-NE
- FUJINET --------------
  SSID HOME-NETWORK
  HOST FUJINET
    IP 192.168.1.42
  GATE 192.168.1.1
   DNS 192.168.1.1
  MASK 255.255.255.0
   MAC 24:0A:C4:5E:71:80
 BSSID 9C:53:22:0F:4A:11
    FW V1.6-EE1087604
   CFG 6F7627B* LIB V5.1

------------------------

 S WIFI R RECONNECT
 K CARD ANY KEY: BACK
```

### Host slots

A host is where disk images live: SD (the microSD card) or a TNFS server. RETURN opens the
host, E edits it, P goes to the drive slots, C to the network screen, K to the card's
settings, ESC mounts the drives and boots.

### Where the disks are

A new microSD card is empty. The disks this manual uses are on `APPS.IRATA.ONLINE`, host
slot 3, in its folder `OSI/`, beside the network games for the C1P:

- **`OSI/DOS/`:** `OS65D31.65D`, `OS65D32.65D`, `OS65D33.65D` (OS-65D 3.1, 3.2, 3.3 for the
  C1P); `TUTOR5.65D` (OS-65D 3.3's tutorial disk five); `OS65D33-FUJINET.65D` (OS-65D 3.3
  with FujiNet BASIC); `PICODOS.65D` (PICO-DOS 1.1); `CPM65.65D` (CP/M-65).
- **`OSI/MANUAL/`:** the Programmers Manual's programs, a disk each.

The OS-65D and PICO-DOS disks are Ohio Scientific's, as the osiweb.org and Mark's Lab
(osi.marks-lab.com) archives keep them, from the copy at
[douggilliland/Retro-Computers](https://github.com/douggilliland/Retro-Computers); Ohio
Scientific's rights stay with their owners. CP/M-65 is David Given's
([davidgiven/cpm65](https://github.com/davidgiven/cpm65)), from the osiemu emulator's disks.
FujiNet BASIC is the FujiNet project's
([FujiNetWIFI/fujinet-osi](https://github.com/FujiNetWIFI/fujinet-osi)). A server's disks
are for reading: put them in read-only, and copy one to the microSD card to change it.

### Choosing a disk image

```
 FUJINET CONFIG HOME-NE
- ...RATA.ONLINE:/ -----
> APPLE_II/
  APPLE_III/
  ARCADIA/
  ASTROCADE/
  ATARI-2600/
  ATARI-5200/
  ATARI-7800/
  ATARI_8-BIT/
  ATARI_LYNX/
  BBC/
  CHANNEL F/
  COCO/
  COLECO_ADAM/
  COLECOVISION/
  COMMODORE/
  DRAGON/
  FUJIBARRAGE/
  FUJIBLAST/
--------------------->--
 ESC BACK TO THE HOSTS
 RET OPEN B UP ,/. PAGE
 F FILTER N NEW C COPY
```

`APPS.IRATA.ONLINE`'s top folder has a folder for each computer; `OSI/` is on its second
page (`.`):

```
 FUJINET CONFIG HOME-NE
- ...RATA.ONLINE:/ -----
  H89/
  IBM_PC/
  INTV/
  MACINTOSH/
  MSX/
  MULE/
  NES/
  ODYSSEY2/
> OSI/
  SMS/
  STUDIO II/
  ZX-SPECTRUM/
  BOOT.ZX
  GPL.TXT
  PLATO.TAP

--<---------------------
 ESC BACK TO THE HOSTS
 RET OPEN B UP ,/. PAGE
 F FILTER N NEW C COPY
```

```
 FUJINET CONFIG HOME-NE
- ....ONLINE:/OSI/ -----
> DOS/
  MANUAL/
  BATTLESHIP.65D
  FIVE CARD STUD.65D
  FUJITZEE.65D
  TEXAS HOLD'EM.65D

------------------------
 ESC BACK TO THE HOSTS
 RET OPEN B UP ,/. PAGE
 F FILTER N NEW C COPY
```

```
 FUJINET CONFIG HOME-NE
- ...INE:/OSI/DOS/ -----
> CPM65.65D
  OS65D31.65D
  OS65D32.65D
  OS65D33-FUJINET.65D
  OS65D33.65D
  PICODOS.65D
  TUTOR5.65D

------------------------
 ESC BACK TO THE HOSTS
 RET OPEN B UP ,/. PAGE
 F FILTER N NEW C COPY
```

U and D move, `,` and `.` page, RETURN opens a folder or chooses an image, B goes up, F
filters files (`*` any letters, `?` one; capitals don't matter: `OS65D*`; folders always
show, and the filter stays on in the folders you open), N makes a new disk, C copies, ESC
goes back.

```
 FUJINET CONFIG HOME-NE
- ...SI/DOS/ --F:OS65D*-
  OS65D31.65D
  OS65D32.65D
  OS65D33-FUJINET.65D
> OS65D33.65D

------------------------
 ESC BACK TO THE HOSTS
 RET OPEN B UP ,/. PAGE
 F FILTER N NEW C COPY
```

Choosing an image asks for a drive slot: RETURN or R puts it in read-only, W read-write, E
empties the slot.

```
 FUJINET CONFIG HOME-NE
- OS65D33.65D ----------
> 1A EMPTY
  2B EMPTY
  3C EMPTY
  4D EMPTY
  5  EMPTY
  6  EMPTY
  7  EMPTY
  8  EMPTY

------------------------
 90K
 RET R/O W R/W E EJECT
 1-8 SLOT ESC CANCEL
```

**Slots 1 to 4 are the computer's drives A to D,** and CONFIG shows each one's letter. In
OS-65D, `SE C` at the `A*` prompt turns to drive C. The other four are for programs that
read disk images through the card.

### Drive slots and booting

```
 FUJINET CONFIG HOME-NE
- DRIVE SLOTS ----------
> 1A R/O OS65D33.65D
  2B EMPTY
  3C EMPTY
  4D EMPTY
  5  EMPTY
  6  EMPTY
  7  EMPTY
  8  EMPTY

------------------------
 .../OSI/DOS/OS65D33.65D
 R R/O W R/W E EJECT
 X ALL P HOSTS ESC BOOT
```

R and W change the mode, E ejects, X ejects all, ESC boots:

```
 FUJINET CONFIG HOME-NE
- MOUNTING DRIVES ------
  1A R/O OS65D33.6 OK
  2B EMPTY
  3C EMPTY
  4D EMPTY
  5  EMPTY
  6  EMPTY
  7  EMPTY
  8  EMPTY

------------------------
 BOOTING...
```

```
OS-65D V3.3
A*·
```

### New disks and copies

N in a folder makes a 40-track (90K) blank `.65D`; CONFIG adds the `.65D`, asks for a slot,
and puts it there read-write. A DOS must prepare it: OS-65D 3.2's DISKETTE COPIER copies
drive A onto it. C copies the image under the bar to another host or folder (C COPY HERE):
here `OS65D31.65D` from `APPS.IRATA.ONLINE`'s `OSI/DOS/` onto the microSD card.

```
 FUJINET CONFIG HOME-NE
- COPY TO HOST ---------
> 1 SD
  2 FUJINET.ONLINE
  3 APPS.IRATA.ONLINE
  4 FUJINET.DILLER.ORG
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY

------------------------
 .../OSI/DOS/OS65D31.65D
 RET CHOOSE 1-8 SLOT
 ESC CANCEL THE COPY
```

```
 FUJINET CONFIG HOME-NE
- SD:/ -----------------
> MYDISK.65D

------------------------
 COPY: OS65D31.65D
 RET OPEN B UP ,/. PAGE
 C COPY HERE ESC STOP
```

### The card's settings (K)

```
 FUJINET CONFIG HOME-NE
- CARD SETTINGS --------
> 1 RAM 2000-3FFF  ON
  2 RAM 4000-5FFF  ON
  3 RAM 6000-7FFF  ON
  4 FLOPPY DRIVES  ON
  5 LAYOUT         24X24
  6 COLOR          OFF
   630 COLOR BOARD
   610 UNKNOWN

------------------------

 RET CHANGE U/D MOVE
 * ON TILL RESET ESC
```

- **1-3 RAM:** a block turned on answers at once; turned off, it goes quiet at the next reset
  (OFF\* until then). DIP: the switch holds it off.
- **4 Floppy drives:** the same.
- **5 Layout:** 24X24, 48X12 (Series II) or 32X28; each new one asks KEEP THIS? (RETURN keeps,
  ESC or eight seconds undoes).
- **6 Color:** with a 630 board.

Below, CONFIG says whether it sees a 630, and what it sees of a 610 where the card is quiet.

### Diskette storage

Saving a BASIC program under OS-65D 3.1, on a working copy:

1. Copy `OSI/DOS/OS65D31.65D` from `APPS.IRATA.ONLINE` onto the microSD card; open SD and put
   the copy in slot 1 with W (read-write); ESC.
2. At FUNCTION? type `UNLOCK`.
3. `RUN"CREATE"`, password `PASS`, file name `HELLO`, first track `33`, number of tracks `2`
   (with one, PUT says ERR #D), `Y`.
4. `NEW`, then your program, then `DISK!"PUT HELLO"`.
5. `RUN"DIR"`, N: HELLO is on tracks 33-34.

```
------------------------

OS65D3       1  - 6
BEXEC*       14 - 14
CHANGE       15 - 16
CREATE       17 - 19
DELETE       20 - 20
DIR          21 - 21
DIRSRT       22 - 22
RANLST       23 - 24
RENAME       25 - 25
SECDIR       26 - 26
SEQLST       27 - 28
TRACE        29 - 29
ZERO         30 - 31
ASAMPL       32 - 32
HELLO        33 - 34

 49 ENTRIES FREE OUT OF
64

OK
_
```

6. BREAK, D boots the same disk; `UNLOCK`, `DISK!"LOAD HELLO"`, `RUN`.

```
  UNLOCK- UNLOCK SYSTEM
    FOR END USER MODI-
    FICATIONS

FUNCTION? UNLOCK

SYSTEM OPEN

OK
DISK!"LOAD HELLO"

OK
LIST

 10 PRINT "FUJINET SAVED
 ME!"

OK
RUN
FUJINET SAVED ME!

OK
_
```

### Other disks

All in `OSI/DOS/`. OS-65D 3.2 starts at a menu (DISKETTE COPIER copies A to B), OS-65D 3.3 at
A\*, tutorial disk five at a menu, OS-65D 3.3 with FujiNet BASIC says FUJINET BASIC 1.0 (it
needs the card's memory on; the Programmers Manual and the OS-65D FujiNet BASIC Users Manual
have its commands), PICO-DOS asks MEMORY SIZE?, CP/M-65 starts at A> and draws across the
whole of video memory:

```
CP/M-65 for the Ohio Scientific

A>DIR
A: ASM      TXT : HELLO    ASM
A: DEMO     SUB : ASM      COM
A: ATTR     COM : BEDIT    COM
A: CAPSDRV  COM : COPY     COM
A: CPUINFO  COM : DEVICES  COM
A: DINFO    COM : DUMP     COM
A: LS       COM : STAT     COM
A: SUBMIT   COM
A>_
```

## D. The card's hardware

An RP2354B (the bus controller) watches every 6502 cycle on J1 and answers for the card's
memory, the 610's floppy interface and the pipe. An ESP32-S3 is the FujiNet. They talk over
USB on the card. J1 has no reset line: the card takes the 6502's reset-vector fetch for one.

| Address | What | Who |
|---|---|---|
| $0000-$1FFF | memory, 8K (4K on some) | 600 board |
| $2000-$7FFF | memory, three blocks of 8K | card |
| $A000-$BFFF | BASIC in ROM | 600 board |
| $C000-$C003 | the floppy's 6820 PIA | card |
| $C010-$C011 | the floppy's 6850 ACIA | card |
| $C200-$C203 | the pipe to the FujiNet | card |
| $D000-$D3FF | video memory | 600 board |
| $D800 | screen layout and color (written only) | 600 board |
| $DF00 | the keyboard | 600 board |
| $F800-$FFFF | the monitor ROM | 600 board |

| Pin | Signal | Pin | Signal | Pin | Signal |
|---|---|---|---|---|---|
| 1 | /IRQ | 15-20 | A3-A8 | 32 | R/W |
| 2 | /NMI | 21-27 | A9-A15 | 33-36 | BD7, BD6, BD5, BD4 |
| 3 | DD | 28-30 | ground | 37-40 | ground |
| 4-7 | BD0-BD3 | 31 | Phi2 | | |
| 8-10 | ground | 11 | (none) | 12-14 | A2, A1, A0 |

**Web page:** browse to the IP on CONFIG's network screen. **Firmware:** board
`fujiversal-osic1p`, built from `osic1p-dev` (tschak909/fujinet-firmware) until it joins a
release; `.OS5` images convert to `.65D` with its `pico/osic1p/tools/mk65d.py`; flash over USB-C with
the FujiNet flasher; the FujiNet updates the bus controller by itself on its next start.

## E. Troubleshooting hints

1. **Nothing on the screen:** check the TV; try the computer without the ribbon.
2. **Garbage, or a computer running wild:** switch off; check pin 1 at both ends; card on first.
3. **D does nothing:** the card has no power; or its FLOPPY switch is ON; or its floppy was
   turned off in CONFIG: BREAK, C, RETURN, RETURN, `POKE 49665,72`, then BREAK, D.
4. **R: CARD RAM ON:** press R.
5. **NEEDS RAM AT $2000:** the RAM switch is ON.
6. **The network list every time:** the password; 2.4 GHz networks only.
7. **SLOT 1 DID NOT MOUNT / A DRIVE DID NOT MOUNT:** choose the image again, or eject it.
8. **OS-65D ERR #4 when saving:** the disk is read-only: W on the drive slots.
9. **NEEDS AN 8K C1P:** fill out the 600 board's memory, or mount disks from the web page and
   boot with BREAK, D.
10. **7423 BYTES FREE:** the card's RAM is off.
11. **Two boards answering:** set the switches for a real 610.
12. **Nothing else helps:** the card's RESET, then switch the computer off and on.

Help: fujinet.online and github.com/FujiNetWIFI. Give the FW and CFG versions from CONFIG's
network screen.

## F. Summary of CONFIG's keys

| Where | Keys |
|---|---|
| Everywhere | U, D, LINE FEED move; 1-8 jump; RETURN choose; ESC back; RUB OUT rub out |
| Host slots | RETURN open; E edit; P drives; C network; K card; ESC mount and boot |
| Drive slots | R, W mode; E eject; X eject all; P hosts; ESC boot |
| Folders | RETURN open/choose; B up; `,` `.` page; F filter; N new disk; C copy |
| Choosing a slot | RETURN/R read-only; W read-write; E empty; ESC back |
| Network | R look/join again; S another network; K card |
| Card settings | 1-6 and RETURN change; KEEP THIS? RETURN keeps, ESC or wait undoes |

Trying it with no card: FujiNet Go OSI, github.com/FujiNetWIFI/fujinet-go-osi-desktop.
