# FujiNet Superboard II / Challenger 1P Programmers Manual

*Preliminary edition, December 2026. The wiki edition of the PDF in
`fujinet-manuals/osic1p/programmers-manual/`; `make wiki` rebuilds this page from
`wiki/template.md`, so edit the template.*

> **About this preliminary edition.** Every program here was run in MAME's Challenger 1P with
> the card's own bus code grafted in, at the stock 0.98 MHz, against the FujiNet's firmware
> built for a PC (the branch `osic1p-dev` `ee1087604` of
> [tschak909/fujinet-firmware](https://github.com/tschak909/fujinet-firmware/tree/osic1p-dev)).
> The page prints the files that ran (`listings/`, `make -C listings check`: 24 runs, all
> pass). fujinet-lib's osic1p target is the branch `osic1p-dev` of
> [tschak909/fujinet-lib](https://github.com/tschak909/fujinet-lib/tree/osic1p-dev), not yet
> in a release.
>
> **The disks** are ready made on `APPS.IRATA.ONLINE` (CONFIG's host slot 3): the programs'
> in `OSI/MANUAL/`, the DOS disks in `OSI/DOS/`. The network programs talk to public servers
> (tcpbin.com's echo port 4242, GitHub, `APPS.IRATA.ONLINE`), so each works as printed.

Superboard II and Challenger 1P are names Ohio Scientific, Inc. gave its computers. FujiNet
is not affiliated with Ohio Scientific or its successors.

## Contents

- [A. The card from a program](#a-the-card-from-a-program)
- [B. BASIC](#b-basic)
- [C. 6502 assembly language](#c-6502-assembly-language)
- [D. C with fujinet-lib](#d-c-with-fujinet-lib)
- [E. The floppy interface](#e-the-floppy-interface)
- [F. Unfinished business](#f-unfinished-business)

## A. The card from a program

The card's memory is $2000-$7FFF; its floppy interface the 610's PIA ($C000) and ACIA
($C010); its **pipe** to the FujiNet four addresses at $C200:

| Address | Decimal | Read | Write |
|---|---|---|---|
| $C200 | 49664 | GETC: the next byte (takes it) | PUTC |
| $C201 | 49665 | STATUS | CONTROL |
| $C202 | 49666 | TICK: milliseconds, 8 bits | - |

STATUS: bit 7 a byte is waiting; bit 0 the way out is full; `STATUS AND $7E` = `$2C` when
the card is there. The pipe holds 4096 bytes each way; an empty GETC gives the last byte
again and takes nothing.

| CONTROL | Does |
|---|---|
| $08 | FLUSH both ways |
| $40 + parts | on now and at every reset |
| $50 + parts | off from the next reset |
| $60 | INFO: `C`, `1`, kept on, held off by switches, on now, screen choices |
| $68 + choices | keep CONFIG's screen choices (1 48X12, 2 color, 4 32X28) |

Parts: 1 RAM $2000, 2 RAM $4000, 4 RAM $6000, 8 floppy. J1 has no reset line: the card takes
the 6502's fetch of $FFFC for a reset; the parts kept on come on, the PIA clears, memory and
pipe keep their contents.

**The rule of one read:** an NMOS 6502 makes stray reads (`STA abs,X`, `STA (zp),Y`, indexed
reads across a page, read-modify-write). A stray read of $C200 loses a byte. Use LDA, BIT
and STA absolute on the pipe, nothing else.

**FujiBus:** a six-byte head (device, command, length low/high of the whole packet,
checksum, descriptor), then parameters and data. Devices: $70 FujiNet, $71-$78 N1:-N8:, $45
clock, $31-$38 disks, $40 printer. Descriptor low bits: 0 none, 1-4 one-byte parameters, 5
one two-byte, 6 two, 7 one four-byte. Checksum: sum of every byte (checksum as 0), 255 off
whenever over 255. SLIP: $C0 at each end, $C0 inside as $DB $DC, $DB as $DB $DD. The reply's
command is $06 ACK or $15 NAK; its data follows its six-byte head.

## B. BASIC

BREAK, C, RETURN at MEMORY SIZE? and TERMINAL WIDTH?: 31999 BYTES FREE.

### Program 1: PROBE

{{file listings/basic/probe.bas basic}}

{{screen b-probe}}

### Program 2: POKETEST

BASIC's POKE is `STA ($11),Y` with Y=0: on an NMOS 6502 it reads its target first. A POKE
to $C200 takes a waiting byte:

{{file listings/basic/poketest.bas basic}}

{{screen b-poketest}}

The cure: FLUSH (`POKE 49665,8`), send the whole request, then read.

### Program 3: FUJIBUS (the host slots, by hand)

{{file listings/basic/fujibus.bas basic}}

{{screen b-fujibus}}

### Program 4: WEBGET

OPEN $4F (descriptor 2: mode 4 read, translation 0; data the address), STATUS $53 (reply:
bytes waiting, connected, error), READ $52 (descriptor 5: how many), CLOSE $43.

{{file listings/basic/webget.bas basic}}

{{screen b-webget}}

Line 30's page is `HELLO.TXT` in `OSI/MANUAL/` on `APPS.IRATA.ONLINE`, which serves its files
on the web too. With SHIFT LOCK down the C1P types capitals only; a path with small letters
needs SHIFT LOCK up for them. BASIC moves about 27 bytes a second through the pipe. The ROM's
PRINT takes CR back to the start of the line without moving down.

### Program 5: WEATHER, in FujiNet BASIC

FujiNet BASIC gives OS-65D 3.3's BASIC network commands as DOS commands (`DISK!"NOPEN ..."`,
or typed at A\*), and the FujiNet printer as device 4. It needs OS-65D 3.3 and the card's
memory on. Its disk is `OS65D33-FUJINET.65D` in `OSI/DOS/` on `APPS.IRATA.ONLINE` (tutorial
disk five with FujiNet BASIC on tracks 37-39; 9 at the menu for BASIC); its source is
[FujiNetWIFI/fujinet-osi](https://github.com/FujiNetWIFI/fujinet-osi), and every command is
in the [OS-65D FujiNet BASIC Users Manual](OS-65D-FujiNet-BASIC-Users-Manual) (section J
has them all on one page). This is
WEATHER.C in FujiNet BASIC:

{{file listings/basic/weather.bas basic}}

{{screen b-fnweather}}

All in capitals, as the C1P types: the FujiNet finds JSON's names whatever their case
(`/NOW/TEMP` finds `now`/`temp`), but a web path cares, so this `WEATHER.JSON` is the copy on
`APPS.IRATA.ONLINE`, whose folders are in capitals.

## C. 6502 assembly language

ca65/ld65 at $2000 with `c1p.cfg`; `mk65d.py boot` (tschak909/fujinet-firmware `osic1p-dev`,
`pico/osic1p/tools`) puts the card's loader `boot.s` (`pico/osic1p/client`) in track 0 and
the program after it. Boot it from slot 1. The disks are in `OSI/MANUAL/` on
`APPS.IRATA.ONLINE`: `FUJIINFO.65D`, `NETCAT.65D`, `NETCATC.65D`, `WEATHER.65D`,
`MOUNTER.65D`, `BOOTDISK.65D`, `INDEX.65D`.

{{file listings/asm/pipe.inc asm}}

{{file listings/asm/fujibus.inc asm}}

`screen.inc` (printing into the 24x24 window) is in `listings/asm/`.

### Program 6: FUJIINFO

{{file listings/asm/fujiinfo.s asm}}

{{screen a-fujiinfo}}

### Program 7: NETCAT

{{file listings/asm/netcat.s asm}}

{{screen a-netcat}}

tcpbin.com's port 4242 sends back each line; its lines end in LF, the C1P's (as the FujiNet
sees them) in CR LF. So N1 opens with translation 2 (LF): CR LF going out becomes LF, LF
coming back becomes CR LF. For another service change `address` and the translation: 0
none, 1 CR, 2 LF, 3 CR LF.

## D. C with fujinet-lib

cl65 `-t osic1p -O --start-addr 0x1000` against `r2r/osic1p/fujinet.osic1p.lib`; the programs
need an 8K C1P with the card's RAM on. `clrscr()` first (osic1p conio has no constructor);
`"\r\n"` for a new line; `cputs`/`cprintf`, no stdout.

### Program 8: NETCAT.C

{{file listings/c/netcat.c c}}

{{screen c-netcat}}

### Program 9: WEATHER.C

{{file listings/c/weather.c c}}

The document is this manual's own `listings/www/WEATHER.JSON`, read from GitHub: a C string
holds the small letters GitHub's paths need.

{{screen c-weather}}

### Program 10: MOUNTER.C

{{file listings/c/mounter.c c}}

{{screen c-mounter}}

The microSD card here holds three DOS disks in a folder `osi/`, copied from
`APPS.IRATA.ONLINE`'s `OSI/DOS/`. MOUNTER shows a folder's first nine entries only, so it can't
page on to `OSI/` in `APPS.IRATA.ONLINE`'s long top folder.

## E. The floppy interface

| Register | Bit | Means |
|---|---|---|
| $C000 port A | 0 / 4 | drive A or C / B or D not ready |
| | 1 | not at track 0 |
| | 5 | writable (1) |
| | 6 | output: 1 drive A or C, 0 drive B or D |
| | 7 | index hole: 0 while it passes |
| $C002 port B | 0 | 1 read, 0 write |
| | 2 | step direction: 1 toward track 0 |
| | 3 | step on 1 to 0 |
| | 5 | 1 the A/B pair, 0 the C/D pair |
| | 7 | head: 0 loaded |

The ACIA ($C010/$C011) gives the track a byte at a time, 8E1 at 125 kbit/s, 88 µs a byte; a
turn is 200 ms. A `.65D` holds 2304 bytes a track, 1 to 80 tracks. The index waits until the
track is in the card; a rewritten sector lands on the sector it replaces.

### Program 11: BOOTDISK

The ROM's D reads track 0: address (high first), a page count, the pages; then jumps.

{{file listings/asm/bootdisk.s asm}}

{{file listings/asm/mkboot.py python}}

{{screen a-bootdisk}}

### Program 12: INDEX

{{file listings/asm/index.s asm}}

{{screen a-index}}

## F. Unfinished business

- **F1:** READ DIRECTORY ENTRY ($F6) shortens a long name by cutting out its middle; a name
  cut that way can't be opened.
- **F2:** READ DEVICE SLOTS ($F2) gives the file name without its folders.
- **F3:** nothing of the card is in a FujiNet release yet: tschak909/fujinet-firmware
  `osic1p-dev`; CONFIG's source is FujiNetWIFI/fujinet-config `osic1p-dev`.
- **L1:** fujinet-lib sends 256 bytes of JSON query, and of path for SET_DEVICE_FULLPATH and
  OPEN_DIRECTORY, whatever the string's length; near $C000 that would read registers that act
  on reads. Give it full-size buffers.
- **L2:** fujinet-lib flushes before each call and leaves each reply's closing $C0 in the
  pipe: flush first when mixing your own pipe code with it.
- **L3:** the osic1p target is not in a fujinet-lib release yet (tschak909/fujinet-lib
  `osic1p-dev`).
- **L4:** fujinet-lib's osic1p settings say the C1P's line end is CR (`FUJI_NATIVE_EOL`); the
  firmware translates to and from CR LF, the card's bus's. With a translation on, send lines
  ending in CR LF.
- **C1, C2:** cc65's osic1p console needs `clrscr()` first, and has no stdout.

The full FujiBus command reference (118 commands) is Appendix F-1 of the PDF, typeset from
`tools/commands.json`; the evidence for everything here is `listings/FINDINGS.md`.
