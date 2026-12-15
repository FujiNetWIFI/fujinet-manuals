# Owner's Manual for FujiNet: TRS-80 Model I Network Adapter

*Preliminary edition, December 2026. The wiki edition of the PDF in
`fujinet-manuals/trs80m1/owners-manual/`; `make wiki` rebuilds this page from
`wiki/template.md`, so edit the template.*

> **About this preliminary edition.** No Revision 0 card has been built yet. This manual
> was written from the card's design files and firmware. Every screen on this page was
> captured from the real CONFIG program running against the card's real firmware in an
> emulator: MAME's Model I with the card's bus code grafted in, talking to the FujiNet's
> firmware built for a PC. What a soldered card on a real Model I does may differ in
> details only a real machine can show.

TRS-80, Radio Shack and Tandy are trademarks of Tandy Corporation or its successors.
FujiNet is not affiliated with Tandy Corporation or Radio Shack.

![The FujiNet for the TRS-80 Model I](images/card-hero.png)

## Contents

- [What the FujiNet is](#what-the-fujinet-is)
- [Setting up the system](#setting-up-the-system)
- [Turning the system on](#turning-the-system-on)
- [1. Joining your network](#1-joining-your-network)
- [2. Host slots](#2-host-slots)
- [3. Finding a disk](#3-finding-a-disk)
- [4. Drive slots](#4-drive-slots)
- [5. Booting a DOS](#5-booting-a-dos)
- [6. New disks and copies](#6-new-disks-and-copies)
- [7. The card settings](#7-the-card-settings)
- [8. The printer and the modem](#8-the-printer-and-the-modem)
- [9. The web page, updates and lights](#9-the-web-page-updates-and-lights)
- [Troubleshooting](#troubleshooting)
- [Appendix A: pin connections for the expansion edge](#appendix-a-pin-connections-for-the-expansion-edge)
- [Appendix B: interface specifications](#appendix-b-interface-specifications)
- [Appendix C: summary of CONFIG](#appendix-c-summary-of-config)

## What the FujiNet is

The FujiNet for the TRS-80 Model I is a card in its own case that takes the place of the
Expansion Interface, on a 40-wire ribbon from the expansion edge at the back of the
Keyboard. It gives the Model I what the Expansion Interface did:

- **32K of memory** above the Keyboard's own 4K or 16K, at 8000H–FFFFH;
- **four disk drives**, each one a disk image the FujiNet holds;
- the **printer port**, for LPRINT and LLIST;
- the **RS-232 board**, which here is a modem that dials anywhere on the Internet;

and a **network**. It takes all of its power from its own USB-C socket.

A stock Model I has no lower case, so CONFIG prints everything in capitals, and so does
this page.

## Setting up the system

### You need

- the FujiNet card in its case;
- a 40-wire ribbon cable: a card-edge connector at one end (for the Computer), a 2×20
  socket at the other (for the FujiNet);
- a USB-C cable and a USB charger of 1 A or more (the FujiNet draws about half an amp when
  its WiFi radio is busy, so a computer's USB 2.0 port may not do);
- a microSD card, if you want disk images on the FujiNet itself;
- your TRS-80 Model I: the Keyboard, its Video Display, and their power supply.

You do **not** need an Expansion Interface: the FujiNet is one.

### A tour of the FujiNet

![The ribbon socket and USB-C](images/card-ports.png)

- **Left side:** the socket for the ribbon, with a **PIN 1** arrow for the stripe.
- **Back:** the **USB-C** socket, the FujiNet's power.
- **Front:** the **microSD** slot. Push the card in, label up, until it clicks.
- **Top:** the **status light** (white on your WiFi network, flickering orange while busy
  with the Computer), a **red light** (a message is passing between the Computer's bus
  and the FujiNet), the **RESET** button, three pinholes for firmware work, and the
  **switch window**.

### The three switches

![The switch window](images/card-dips.png)

| Switch | Forces off |
|---|---|
| RAM | the 32K of memory at 8000H–FFFFH |
| EI | the disk drives, the printer port and the 40 Hz heartbeat: everything the Expansion Interface did |
| RS-232 | the RS-232 board (the modem) |

With every switch **open**, the FujiNet decides from settings made in CONFIG (chapter 7).
A switch **closed** holds its part off whatever is saved. Close the switch for each thing
a real Expansion Interface, plugged in as well, already does. Otherwise leave all three
open.

### Connecting the ribbon

> **CAUTION: the stripe goes on the left.** Make every connection with the Computer and the
> FujiNet unplugged. Seen from the **back** of the Keyboard, the ribbon's red stripe goes at
> the **left** end of the expansion edge, and the cable leaves the connector going **up**:
> upside down from Tandy's own cable. Plugged the other way round, the FujiNet's ground
> wires hold WAIT\*, OUT\* and A10 down and the Computer will not start.

![The ribbon on the expansion edge](images/m1-rear-ribbon.png)

1. At the back left of the Keyboard is a small door over the expansion edge.
2. Press the card-edge connector on with the red stripe to the left and the cable pointing
   up. It has no key: check the stripe.
3. Plug the other end into the FujiNet, the stripe toward the PIN 1 arrow. This end is
   keyed.
4. Keep the ribbon short: 15 cm (6 in) is ideal, 30 cm the most.

### Check it with a meter

With the Computer off:

1. **The cable alone:** socket pin 1 (the stripe end) rings through to the card-edge
   connector's contact at its stripe end; socket pin 40 to the contact at the far end, on
   the other row.
2. **On the Computer:** socket pins 7, 30 and 38 all ring through to the Computer's ground.
   If any doesn't, the connector is upside down.

Crimping the socket end with its stripe at pin 40 lets the card-edge end go on Tandy's way
round (stripe right) instead.

### Keeping a real Expansion Interface too

![Three connectors on one ribbon](images/ei-daisy.png)

Crimp a third connector onto the same ribbon for the Expansion Interface's own edge, plug it
on the same way round as the Computer's end (stripe at the end of that edge's pins 1 and 2),
and close the FujiNet's switch for each thing the Expansion Interface does.

### Connecting the power

Connect the Model I as its own manual says, then plug the FujiNet's USB-C into its charger.
The FujiNet starts at once.

## Turning the system on

![The whole outfit](images/m1-system.png)

1. The **FujiNet** first: wait for its status light.
2. The **Video Display**.
3. The **Computer**: the POWER button at the back right of the Keyboard.

Level II BASIC looks for a disk drive when it starts; the FujiNet answers, and the disk in
drive 0 is the FujiNet's own CONFIG program:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- HOST SLOTS ---------------------------------------------------
> 1 SD
  2 APPS.IRATA.ONLINE
  3 FUJINET.ONLINE
  4 EMPTY
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY


----------------------------------------------------------------

 ENTER BROWSE  E EDIT  1-8 SLOT  RIGHT DRIVES
 C INFO/WIFI  K CARD  BREAK MOUNT AND BOOT
```

CONFIG lives inside the FujiNet: no disk, server or network is needed to get this far. If
the FujiNet has never joined your WiFi network, a list of networks appears instead
(chapter 1).

### If it doesn't appear

- **MEMORY SIZE?**: the Computer didn't find the FujiNet. Check the ribbon and the
  FujiNet's power.
- **Junk or nothing**: turn the Computer off at once and check the ribbon's orientation.
- **NEEDS 32K. R: TURN ON THE CARD'S RAM** on the bottom line: CONFIG wants the FujiNet's
  memory and it is switched off. Press R. If nothing happens, the RAM switch is closed.

```
NEEDS 32K. R: TURN ON THE CARD'S RAM@@@@@@@@@@@@@@@@@@@@@@@@@@@@
```

### On and off again

The FujiNet stays on when the Computer goes off. Turn the **Computer** off and on and CONFIG
comes back. Press **RESET** (inside the door at the back left of the Keyboard) and the
Computer starts over from whatever disk is in drive 0, without CONFIG.

To skip the disks and go to Level II BASIC, hold BREAK while you switch the Computer on or
press RESET. With the FujiNet's memory on, ENTER at MEMORY SIZE? gives 48K (`PRINT MEM` says
48340 on a 16K Model I).

## 1. Joining your network

The first time, CONFIG lists the networks it can hear:

```
 FUJINET CONFIG                              WIFI NOT CONNECTED
- WIFI NETWORKS --------------------------MAC 24:0A:C4:5E:71:80-
> HOME-NETWORK                          #### -41 DBM
  KITCHEN-2G                            ###  -55 DBM
  GUEST                                 ###  -63 DBM
  ARCADE                                ##   -70 DBM
  NEIGHBOR                              #    -78 DBM
  FREE-CAFE                             #    -86 DBM
  <ENTER A NETWORK NAME>



----------------------------------------------------------------
 CHOOSE A NETWORK.
 ENTER CHOOSE  R LOOK AGAIN
 BREAK SKIP
```

Move the bar (the `>`) with the up and down arrows and press ENTER. Choose `<ENTER A
NETWORK NAME>` for a network that hides its name; press R to look again. Then type the
password; CONFIG shows a star for each letter. LEFT rubs out.

```
 FUJINET CONFIG                              WIFI NOT CONNECTED
- WIFI NETWORKS --------------------------MAC 24:0A:C4:5E:71:80-
  HOME-NETWORK                          #### -41 DBM
  KITCHEN-2G                            ###  -55 DBM
  GUEST                                 ###  -63 DBM
  ARCADE                                ##   -70 DBM
  NEIGHBOR                              #    -78 DBM
  FREE-CAFE                             #    -86 DBM
  <ENTER A NETWORK NAME>



----------------------------------------------------------------
 PASSWORD FOR HOME-NETWORK: ********#
 ENTER DONE  BREAK CANCEL  LEFT RUB OUT
```

Passwords are case-sensitive, and on a Model I a letter typed with SHIFT is the lower-case
one. The FujiNet joins, remembers the network, and from then on goes straight to the Host
Slots.

Press **C** on the Host Slots or Drive Slots screen to see what the FujiNet knows about its
network:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- FUJINET ------------------------------------------------------
        SSID: HOME-NETWORK
    HOSTNAME: FUJINET
  IP ADDRESS: 192.168.1.42
     GATEWAY: 192.168.1.1
         DNS: 192.168.1.1
     NETMASK: 255.255.255.0
         MAC: 24:0A:C4:5E:71:80
       BSSID: 9C:53:22:0F:4A:11
    FIRMWARE: V1.6-7BCC170AC
      CONFIG: 15B0693  LIB V5.1.2-DEV
----------------------------------------------------------------

 S CHANGE WIFI  R RECONNECT  K CARD SETTINGS
 ANY OTHER KEY: BACK TO THE HOSTS
```

S picks a different network, R reconnects, K opens the card settings, any other key goes
back.

## 2. Host slots

A disk on the FujiNet is an **image**: a file holding everything that was on a diskette.
Images live on a **host**: the FujiNet's own microSD card (**SD**), or a **TNFS** server on
the Internet or your own network. CONFIG keeps eight host slots (the screen under *Turning
the system on*).

- Up and down move the bar; past slot 8, or RIGHT, goes to the drive slots.
- 1–8 jump to a slot. ENTER opens the host.
- **E** edits a slot: type a server's name, or `SD`. ENTER keeps it, BREAK puts the old
  name back, LEFT rubs out. ENTER on an empty slot edits it too.

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- HOST SLOTS ---------------------------------------------------
  1 SD
  2 APPS.IRATA.ONLINE
  3 FUJINET.ONLINE
  4 TNFS.EXAMPLE.ORG#
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY


----------------------------------------------------------------
 HOST NAME, OR SD FOR THE FUJINET'S SD CARD:
 ENTER DONE  BREAK CANCEL  LEFT RUB OUT
```

## 3. Finding a disk

ENTER on a host lists what it has. Names ending in `/` are folders:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- SD:/TRS80/ ---------------------------------------------------
> LDOS531.DSK
  NEWDOS80.DSK
  TRSDOS23.DSK







----------------------------------------------------------------

 ENTER OPEN  LEFT UP  < > PAGE  F FILTER  N NEW  C COPY
 BREAK BACK TO THE HOSTS
```

- Up and down move the bar and turn pages at the ends; RIGHT, `>` or `.` next page; `<` or
  `,` previous page.
- LEFT goes up a folder; BREAK goes back to the hosts.
- **F** filters the list: type part of a name, with `*` for "anything here".

```
----------------------------------------------------------------
 SHOW ONLY NAMES MATCHING: *DOS*#
 ENTER DONE  BREAK CANCEL  LEFT RUB OUT
```
```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- SD:/TRS80/ -------------------------------------FILTER: *DOS*-
> LDOS531.DSK
  NEWDOS80.DSK
  TRSDOS23.DSK







----------------------------------------------------------------

 ENTER OPEN  LEFT UP  < > PAGE  F FILTER  N NEW  C COPY
 BREAK BACK TO THE HOSTS
```

## 4. Drive slots

ENTER on a disk asks which drive to put it in:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- SD:/TRS80/ ---------------------------------------------------
        FILE: LDOS531.DSK
        SIZE: 88K  2026-12-13
> 1 EMPTY
  2 EMPTY
  3 EMPTY
  4 EMPTY
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY
----------------------------------------------------------------
 PUT IT IN WHICH DRIVE?
 ENTER MOUNT R/O  W MOUNT R/W  E EJECT  1-8 SLOT
 BREAK CANCEL
```

Move the bar or press 1–8, then ENTER (or R) for **read-only**, W for **read/write**, E to
empty the slot, BREAK to change your mind.

RIGHT from the hosts shows every drive:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- DRIVE SLOTS --------------------------------------------------
  1 R/O LDOS531.DSK                        SD
> 2 R/W NEWDOS80.DSK                       SD
  3 EMPTY
  4 EMPTY
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY


----------------------------------------------------------------
 SD:/TRS80/NEWDOS80.DSK
 E EJECT  R READ ONLY  W READ/WRITE  X EJECT ALL
 LEFT HOSTS  C INFO/WIFI  K CARD  BREAK BOOT
```

E ejects, R and W set the mode, X ejects every drive, LEFT goes back to the hosts.

| Drive slot | The Computer's drive |
|---|---|
| 1 | drive 0 (it boots from this one) |
| 2 | drive 1 |
| 3 | drive 2 |
| 4 | drive 3 |
| 5 to 8 | none: only programs that ask the FujiNet directly use them |

## 5. Booting a DOS

BREAK on the hosts or drives mounts every drive, showing how each one went, then starts the
Computer over from slot 1:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- MOUNTING DRIVES ----------------------------------------------
  1 R/O LDOS531.DSK                        SD              ...
  2 R/W NEWDOS80.DSK                       SD
  3 EMPTY
  4 EMPTY
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY


----------------------------------------------------------------
 MOUNTING THE DRIVES...
```
```
   L D O S - THE LOGICAL DISK OPERATING SYSTEM - VER 5.3.1
      COPYRIGHT 1991 MISOSYS, INC., ALL RIGHTS RESERVED



 ##              ###########     ############    ############ TM
 ##              ##       ###    ##        ##    ##
 ##              ##        ##    ##        ##    ############
 ##              ##       ###    ##        ##              ##
 ############    ###########     ############    ############


                       DATE ? _
```

A drive that can't be mounted says FAIL. If it was slot 1, CONFIG goes back to the hosts
when you press a key; otherwise the Computer boots anyway.

| DOS | Tried through the card's firmware |
|---|---|
| LDOS 5.3.1 | boot, DIR, FREE |
| NEWDOS/80 2.0 | boot, COPY a file and run it again |
| TRSDOS 2.3 | boot, run a program from the disk |

The FujiNet reads **JV1** images (`.DSK`, `.JV1`): single-sided, single-density, 10
sectors of 256 bytes a track, 35 to 80 tracks. **JV3** and **DMK** images, which can hold
double density, are not read yet. A disk mounted read/write keeps what you save on it;
read-only refuses, and your DOS reports a write-protected disk.

## 6. New disks and copies

**N** in a folder makes a new disk image: type a name (CONFIG adds `.DSK`), then choose a
drive and press ENTER. It is a 35-track JV1, empty and unformatted: format it with your DOS.

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- SD:/TRS80/MYDISK.DSK -----------------------------------------
    NEW DISK: /TRS80/MYDISK.DSK

> 1 EMPTY
  2 EMPTY
  3 EMPTY
  4 EMPTY
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY
----------------------------------------------------------------
 PUT IT IN WHICH DRIVE?
 ENTER CREATE HERE  E EJECT  1-8 SLOT
 BREAK CANCEL
```

**C** on a disk copies it: choose the host to copy to, find the folder, and press C again
("copy here"). The FujiNet does the copying; BREAK cancels before it starts.

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- COPY TO WHICH HOST? ------------------------------------------
> 1 SD
  2 APPS.IRATA.ONLINE
  3 FUJINET.ONLINE
  4 EMPTY
  5 EMPTY
  6 EMPTY
  7 EMPTY
  8 EMPTY


----------------------------------------------------------------
 SD:/TRS80/LDOS531.DSK
 ENTER CHOOSE  1-8 SLOT
 BREAK CANCEL THE COPY
```

## 7. The card settings

**K** on the Host Slots, Drive Slots or Information screen:

```
 FUJINET CONFIG                       HOME-NETWORK 192.168.1.42
- MODEL I CARD SETTINGS ----------------------------------------
  BLOCK                         NOW   AFTER RESET
> 1 32K RAM, 8000H-FFFFH        ON    ON
  2 EXPANSION INTERFACE: DISK   ON    ON
  3 RS-232 MODEM                ON    ON






----------------------------------------------------------------

 ENTER SWITCH ON/OFF  1-3 BLOCK
 BREAK BACK
```

NOW is what answers the Computer now; AFTER RESET what will answer at the next start. ENTER
or SPACE switches the block under the bar. **On** takes effect at once; **off** at the next
reset, so CONFIG never pulls its own memory away. A closed switch on the FujiNet shows OFF
(DIP SWITCH) and CONFIG won't switch that block on.

> **Careful with the disk block.** Switch it off and the next start has no disks and no
> CONFIG: just BASIC. To get it back, answer MEMORY SIZE? with ENTER, type `OUT 209,66`
> and ENTER ("disk block on, now"), then press RESET or turn the Computer off and on.

```
MEMORY SIZE?
RADIO SHACK LEVEL II BASIC
READY
>OUT 209,66
READY
>_
```

## 8. The printer and the modem

The FujiNet answers at the printer port, 37E8H, so **LPRINT**, **LLIST** and your DOS's
printer commands print on it. Open its web page to get the page as a PDF and to choose the
printer it pretends to be.

On the RS-232 board's ports, E8H–EBH, it answers with a **modem** that dials Internet
addresses: send `ATNET0` (plain data, no telnet), then `ATDT host:port`.

> **The modem is still unfinished.** In the firmware this edition describes:
> - it takes each burst of characters as one whole command, so a command must arrive all at
>   once; a terminal program that sends a command a key at a time won't dial;
> - it never answers a command: no OK, no CONNECT; only NO CARRIER, when the far end hangs up;
> - `+++` doesn't work, so there is no hanging up but to switch off or reset;
> - a reply of more than 256 characters at once is cut short.
>
> The Programmer's Manual has a BASIC terminal program that works around all of this.

## 9. The web page, updates and lights

Type the FujiNet's IP address (C in CONFIG) into a web browser for its settings, slots and
printer pages.

To update: get the firmware for the **fujiversal-trs80m1** board from fujinet.online and
flash it through the FujiNet's USB-C with the FujiNet flasher. The firmware carries the
card's bus controller too; the FujiNet brings the bus controller up to date by itself the
next time it starts.

| Light | Means |
|---|---|
| status, white | on your WiFi network |
| status, orange flicker | busy with the Computer: a sector, a printer line, a network read |
| status, dark | no network yet, or no power |
| red | a message is passing between the Computer's bus and the FujiNet |

RESET on top restarts the whole FujiNet. The pinholes (BOOTSEL, the ESP32's BOOT and EN)
are for firmware developers.

## Troubleshooting

| Symptom | Cure |
|---|---|
| The Computer won't start; junk or blank screen | The ribbon is probably upside down: stripe to the left seen from the back. Do the meter test. |
| MEMORY SIZE? instead of CONFIG | Is the FujiNet powered? Is the ribbon on firmly, the right way round? Is the EI switch open? |
| NEEDS 32K. R: TURN ON THE CARD'S RAM | Press R. If nothing happens, open the RAM switch. |
| CONTACTING FUJINET... and no further | Wait ten seconds; then press the FujiNet's RESET and turn the Computer off and on. |
| WIFI NOT CONNECTED on the top line | C, then S, and choose your network. |
| A host shows nothing or an error | Check its name. Try SD to rule out the network. |
| A drive says FAIL when mounting | The image is gone, or its server can't be reached. |
| The DOS won't boot | The image is probably JV3 or DMK, not JV1. |
| The DOS says write-protected | The drive is R/O: W on the Drive Slots screen. |
| A key in CONFIG does nothing | CONFIG takes each key once until you let go. Press it again. |
| You want CONFIG back | Turn the Computer off and on. RESET only boots drive 0 again. |
| Two things answer at once with an Expansion Interface plugged in | Close the FujiNet's switch for each thing the Expansion Interface does. |

## Appendix A: pin connections for the expansion edge

Tandy numbers the edge (Technical Reference Handbook 26-2103) as seen from the back of the
Keyboard: odd pins on top, pin 1 at the left. That is the mirror image of an ordinary ribbon
connector, so the FujiNet's socket carries the edge's pins swapped in pairs: socket 1 is
edge 2, socket 2 is edge 1, and so on.

| Edge | Socket | Signal | FujiNet | Edge | Socket | Signal | FujiNet |
|---|---|---|---|---|---|---|---|
| 1 | 2 | RAS\* | not used | 21 | 22 | INT\* | interrupt out (open drain) |
| 2 | 1 | SYSRES\* | system reset in | 22 | 21 | D1 | data |
| 3 | 4 | CAS\* | not used | 23 | 24 | TEST\* | not used |
| 4 | 3 | A10 | address in | 24 | 23 | D6 | data |
| 5 | 6 | A12 | address in | 25 | 26 | A0 | address in |
| 6 | 5 | A13 | address in | 26 | 25 | D3 | data |
| 7 | 8 | A15 | address in | 27 | 28 | A1 | address in |
| 8 | 7 | GND | ground | 28 | 27 | D5 | data |
| 9 | 10 | A11 | address in | 29 | 30 | GND | ground |
| 10 | 9 | A14 | address in | 30 | 29 | D0 | data |
| 11 | 12 | A8 | address in | 31 | 32 | A4 | address in |
| 12 | 11 | OUT\* | port write in | 32 | 31 | D2 | data |
| 13 | 14 | WR\* | memory write in | 33 | 34 | WAIT\* | wait out (open drain, unused) |
| 14 | 13 | INTAK\* | interrupt acknowledge in | 34 | 33 | A3 | address in |
| 15 | 16 | RD\* | memory read in | 35 | 36 | A5 | address in |
| 16 | 15 | MUX | not used | 36 | 35 | A7 | address in |
| 17 | 18 | A9 | address in | 37 | 38 | GND | ground |
| 18 | 17 | D4 | data | 38 | 37 | A6 | address in |
| 19 | 20 | IN\* | port read in | 39 | 40 | +5V / GND | not connected |
| 20 | 19 | D7 | data | 40 | 39 | A2 | address in |

Pin 39 is +5 V on Keyboard boards A–E and ground on later ones, so the FujiNet leaves it
unconnected.

## Appendix B: interface specifications

| Address | What | Block |
|---|---|---|
| 8000H–FFFFH | 32K of memory | RAM |
| 37E0H–37E3H | read: the interrupt latch (heartbeat, disk); write: drive select | EI |
| 37E8H–37EBH | the printer's status and data | EI |
| 37ECH–37EFH | the FD1771 disk controller; drives 0–3 are slots 1–4 | EI |
| ports E8H–EBH | the RS-232 board, as the FujiNet's modem | RS-232 |
| ports D0H–D3H | the FujiNet's own command port (see the Programmer's Manual) | always |

| Item | Specification |
|---|---|
| Bus controller | Raspberry Pi RP2354B, on the Computer's bus through 3.3 V buffers |
| FujiNet | Espressif ESP32-S3, 16 MB flash, 8 MB PSRAM; WiFi 802.11 b/g/n, 2.4 GHz |
| Storage | microSD card slot |
| Power | USB-C, 5 V, about 0.53 A at its busiest; use a 1 A charger or larger |
| Interface | 40-wire flat ribbon to the expansion edge; 15 cm recommended, 30 cm at most |
| Case | 105 × 81 × 19 mm, printed plastic |
| Disk images | JV1 (.DSK, .JV1), single density, 35 to 80 tracks; new disks 35 tracks |

## Appendix C: summary of CONFIG

| Screen | Keys |
|---|---|
| Host Slots | up/down move (past 8 to the drives); 1–8 jump; ENTER open (edit if empty); E edit; RIGHT drives; C information; K card; BREAK mount and boot |
| Drive Slots | up/down move (past 1 to the hosts); 1–8 jump; E eject; R / W read-only / read-write; X eject all; LEFT hosts; C / K; BREAK mount and boot |
| File browser | up/down move and turn pages; ENTER open or choose; LEFT up a folder; RIGHT `>` `.` next page; `<` `,` previous page; F filter; N new disk; C copy (copy here); BREAK back to the hosts |
| Put it in which drive? | 1–8 or up/down choose; ENTER / R read-only (new disk: create); W read/write; E eject; BREAK back |
| Editing a line | LEFT rub out; ENTER done; BREAK put the old text back |
| Information | S change WiFi; R reconnect; K card settings; any other key back |
| Card settings | ENTER / SPACE switch; 1–3 choose; BREAK back |

CLEAR does what BREAK does everywhere in CONFIG.
