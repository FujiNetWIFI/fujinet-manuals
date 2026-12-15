# Programmer's Manual for FujiNet: TRS-80 Model I Network Adapter

*Preliminary edition, December 2026. The wiki edition of the PDF in
`fujinet-manuals/trs80m1/programmers-manual/`; `make wiki` rebuilds this page from
`wiki/template.md`, so edit the template. The listings below are inlined from the same files
the PDF prints.*

> **About this preliminary edition.** No Revision 0 card has been built yet. Every program
> here was run against the card's real firmware in an emulator: MAME's Model I (`trs80fn`)
> with the card's bus code grafted in, talking to fujinet-pc built for RS232 from
> fujinet-firmware 7bcc170ac. Every screen was captured there. A real card on a real Model I
> may differ where timing matters.

TRS-80, Radio Shack and Tandy are trademarks of Tandy Corporation or its successors.
FujiNet is not affiliated with Tandy Corporation or Radio Shack.

## Contents

- [1. Getting to BASIC, and the map](#1-getting-to-basic-and-the-map)
- [2. The pipe](#2-the-pipe)
- [3. The card's own commands](#3-the-cards-own-commands)
- [4. FujiBus packets](#4-fujibus-packets)
- [5. The modem from BASIC](#5-the-modem-from-basic)
- [6. A web page from BASIC](#6-a-web-page-from-basic)
- [7. Assembly language](#7-assembly-language)
- [8. Packets in assembly](#8-packets-in-assembly)
- [9. The network device](#9-the-network-device)
- [10. C and fujinet-lib](#10-c-and-fujinet-lib)
- [11. JSON and disks in C](#11-json-and-disks-in-c)
- [12. The disk side and interrupts](#12-the-disk-side-and-interrupts)
- [Unfinished business](#unfinished-business)
- [Ports and memory](#ports-and-memory)

## 1. Getting to BASIC, and the map

Switched on, the Model I boots the FujiNet's CONFIG from drive 0. **Hold BREAK while you
switch on, or press RESET**, and the Level II ROM skips the disk and asks MEMORY SIZE?.
Hold it only a moment: held too long, it is also read at the prompt, which then asks again.

{{screen basic-ready 0:4}}

ENTER takes all the memory. `PRINT MEM` says 48340 on a 16K Model I with the card's 32K on
(15572 with it off).

| Where | What | Block |
|---|---|---|
| 8000H–FFFFH | 32K of memory | RAM |
| 37E0H–37E3H | interrupt latch (read), drive select (write) | EI |
| 37E8H–37EBH | printer port | EI |
| 37ECH–37EFH | FD1771 disk controller | EI |
| ports 232–235 (E8H–EBH) | the RS-232 board, answered by the FujiNet's modem | RS-232 |
| ports 208–210 (D0H–D2H) | the **pipe**: the FujiNet's own command port | always |

`PRINT INP(209)` says **44** when the card is there; with no card, port 209 reads 255.

## 2. The pipe

| Port | INP | OUT |
|---|---|---|
| 208 (D0H) | the next byte from the FujiNet; when none, the last one again | a byte to the FujiNet |
| 209 (D1H) | status: 128 a byte is waiting; bits 6–1 the signature (44); 1 hold off | control (chapter 3) |
| 210 (D2H) | tick: milliseconds, 0–255, round and round | nothing |

Check the signature with `(INP(209) AND 126)=44`. The tick is the only clock a program can
count on with interrupts off, and the reason timeouts mean the same on a speed-up kit.

{{file listings/basic/probe.bas}}

{{screen probe 8:16}}

## 3. The card's own commands

| `OUT 209,` | Does |
|---|---|
| 8 | empties the pipe both ways |
| 64 + blocks | switches those blocks on, now and at every start after |
| 80 + blocks | switches those blocks off, from the next reset |
| 96 | puts five info bytes in the pipe: M, 1, saved, forced off, on now |

Blocks: 1 memory, 2 Expansion Interface (disks, printer, heartbeat), 4 RS-232 board. The card
keeps them in its flash. If the Expansion Interface block was switched off, `OUT 209,66` and
RESET bring the disks (and CONFIG) back:

{{screen out-209 0:6}}

## 4. FujiBus packets

A packet is a six-byte header, then parameters, then data:

| Byte | Is |
|---|---|
| 0 | device: 70H the FujiNet, 71H–78H N1:–N8:, 45H clock, 31H–38H disks, 40H printer, 50H modem |
| 1 | command |
| 2, 3 | length of the whole packet, low byte first |
| 4 | checksum: the sum of every byte (checksum counted as 0), each carry folded back in |
| 5 | descriptor: 0 none; 1–4 one-byte parameters; 5 one two-byte; 6 two; 7 one four-byte; bit 7 another follows |

SLIP-framed: C0H at each end; C0H inside becomes DBH DCH, DBH becomes DBH DDH. The reply comes
from the same device with command 06H (ACK) or 15H (NAK), descriptor 0, then the data.

The clock's time, in BASIC:

{{file listings/basic/fujibus.bas}}

{{screen fujibus 13:16}}

```
> C0 45 49 06 00 94 00 C0
< C0 45 06 1F 00 37 00 "2026-12-13T21:04:03+0000" 00 C0
```

## 5. The modem from BASIC

| Port | INP | OUT |
|---|---|---|
| 232 (E8H) | modem status: 224 | reset the board |
| 233 (E9H) | switches: 111 (8N1) | baud: 238 = 9600 both ways |
| 234 (EAH) | status: 128 received, 64 ready to send | control: 108 = 8N1 |
| 235 (EBH) | the byte received | a byte to send |

Send `ATNET0`, then `ATDT host:port`. In the firmware described here:

1. **A burst of characters is one whole command.** The card passes characters on after 5 quiet
   milliseconds; BASIC sends one every 5–12 ms, so a command sent from BASIC arrives as
   one-letter commands. TERM sends with a 24-byte USR routine (below).
2. **No answers:** no OK, no CONNECT. Only NO CARRIER.
3. **`+++` doesn't work:** no hanging up.
4. **256 characters at a time:** more is lost.

Answer MEMORY SIZE? with 32511 first: the routine goes at 32512 (7F00H).

{{file listings/basic/term.bas}}

{{screen term 10:16}}

{{file listings/basic/sendstr.asm}}

## 6. A web page from BASIC

{{file listings/basic/webget.bas}}

{{screen webget 3:16}}

A page over 256 characters, headers included, is cut short.

## 7. Assembly language

Assemble with z88dk: `z88dk-z80asm -b -o NAME.bin NAME.asm`. Programs start at 5200H. The
firmware's `pico/trs80m1/tools/mkjv1.py` makes a boot disk (`boot boot.bin NAME.bin
NAME.dsk`) or a /CMD (`cmd NAME.bin NAME.CMD`).

1. **DI first.** The ROM's interrupt vector at 4012H is EI;RET and the card's INT\* is a level.
2. **Screen and keys through the ROM:** 0033H display, 002BH scan, 0040H read a line. They work
   booted from slot 1 and under a DOS.
3. **Home by JP 402DH** under a DOS; booted alone, say PRESS RESET.

The pipe library:

{{file listings/asm/fnpipe.asm}}

## 8. Packets in assembly

{{file listings/asm/fujibus.asm}}

FUJIINFO asks C4H (adapter config: SSID at 0, host name at 33, version at 125, IP text at
140, MAC text at 204, 240 bytes), F4H (host slots, 8 × 32) and F2H (drive slots, 8 × 38:
host slot, mode 1 read 2 write 40H mounted, name):

{{screen fujiinfo}}

The full listing, and the console routines it uses, are in `listings/asm/`.

## 9. The network device

| Code | Command | Parameters, data, reply |
|---|---|---|
| 4FH 'O' | OPEN | mode (4 read, 8 write, 12 both), translation (0); data the device spec, `N1:TCP://HOST:PORT` |
| 57H 'W' | WRITE | count (2 bytes); data the bytes |
| 53H 'S' | STATUS | replies waiting (2), connected, error |
| 52H 'R' | READ | count (2); replies the bytes |
| 43H 'C' | CLOSE | — |

{{file listings/asm/netcat.asm}}

{{screen netcat-asm 0:5}}

## 10. C and fujinet-lib

fujinet-lib's Model I target is on its main branch (not 5.1.1): `make trs80m1` builds
`r2r/trs80m1/fujinet.trs80m1.lib`.

```
zcc +trs80 -subtype=disk -D__TRS80M1__ -I$FNLIB/include -create-app \
    -o build/netcat netcat.c -lndos -l$FNLIB/r2r/trs80m1/fujinet.trs80m1.lib
```

A library call takes a stock Model I 30–50 ms, so NETCAT looks at the keyboard 40 times per
network look. z88dk's console writes lower case a stock Model I can't show: put network text
through `toupper`.

{{file listings/c/netcat.c c}}

{{screen netcat-c 0:5}}

## 11. JSON and disks in C

{{file listings/www/WEATHER.JSON json}}

{{file listings/c/weather.c c}}

{{screen weather}}

{{file listings/c/mounter.c c}}

{{screen mounter}}

## 12. The disk side and interrupts

- FD1771 at 37ECH–37EFH; drives 0–3 are drive slots 1–4.
- Drive select: a write to 37E0H–37E3H, bits 0–3; it restarts the 3-second motor timer.
- JV1 images: 10 × 256-byte sectors a track, single density, up to 96 tracks; track 17 reads
  with the FAH data mark.
- Interrupt latch, read 37E0H: 80H heartbeat (40 Hz; reading clears it), 40H disk done. The
  card holds INT\* on while either is set: it is a level.
- Printer at 37E8H: read 30H ready, B0H busy (512-byte buffer full); write a character.

## Unfinished business

Firmware (7bcc170ac):

- **F1** The modem takes each burst as a whole command; the card flushes after 5 quiet ms.
- **F2** The modem's command answers are switched off: no OK, ERROR or CONNECT.
- **F3** `+++` is compiled out and DTR isn't passed on: no hang-up.
- **F4** The card's 256-byte RS-232 receive ring has no flow control.
- **F5** Four modem commands read parameters without checking they were sent (by reading).
- **F6** READ_DEVICE_SLOTS leaves a longer path's tail after a name's 0.
- **F7** The clock's second 54H command can't be reached.

fujinet-lib (main):

- **L1** Internal field flags leak into the descriptor byte (masked off by the firmware).
- **L2** `network_json_query` sends 256 bytes, reading past the string.
- **L3** The reply's closing C0H is left in the pipe until the next FLUSH.

## Ports and memory

| Port | IN | OUT |
|---|---|---|
| 208 D0H | the next byte from the FujiNet | a byte to the FujiNet |
| 209 D1H | status: 80H waiting, 2CH signature, 01H hold off | control: 08H flush; 40H+b on; 50H+b off at reset; 60H info |
| 210 D2H | tick, 0–255 ms | — |
| 232 E8H | modem status E0H | reset the board |
| 233 E9H | switches 6FH | baud, EEH = 9600 |
| 234 EAH | 80H received, 40H ready to send | control, 6CH = 8N1 |
| 235 EBH | the byte received | a byte to send |
