# FujiNet Programmer's Guide for the Fairchild Channel F

*Preliminary edition, December 2026. The wiki edition of the PDF in `fujinet-manuals/channelf/programmers-guide/`, made from the same sources by `make wiki`.*

## Getting Acquainted with the Cartridge

The Channel F looks like the hardest machine there is to network: 64 bytes of scratchpad in its F8, no memory of its own a program can write to, and a cartridge slot made for 2K of ROM. It turns out to be the easiest. This guide shows why, and how to write programs for the FujiNet cartridge in F8 assembly language.

### A cartridge that is a peer on the bus

The F8 has no address bus. Every memory chip on its bus, the console's BIOS ROMs and any Videocart alike, keeps its own copy of the CPU's program counters (PC0, PC1) and data counters (DC0, DC1), and works out the address of every cycle from five ROMC lines that say what the CPU is doing. A Videocart is such a chip.

So is the FujiNet cartridge. Its RP2040 follows the ROMC lines on every cycle, and since one of their states is a store through DC0, it can be written to as well as read. That gives a Channel F program three things no Videocart ever had:

- **30K of RAM**, at $8000-$F7FF, for anything: strings, buffers, tables, a stack.
- **a mailbox** above it, where the program writes a request and reads the FujiNet's answer.
- **more program**: a 16K window at $0800, and with banking up to 64K.

### What a FujiNet program is

A program for this cartridge is an ordinary Channel F cartridge image, with two differences. It is exactly 16K, or 16K and whole 8K pages, and it carries the four bytes `FUJI` at $47FC. The BIOS starts it the way it starts any Videocart; the claim tells the cartridge to keep the mailbox alive once the program is running. Without the claim, the cartridge behaves exactly like a Videocart of the image's size, and the mailbox is gone until the console is turned off.

### How this guide works

Every example is F8 assembly for the Macro Assembler AS, the assembler FujiNet's own Channel F programs use. Every listing in this guide is the file that was assembled and run: the programs in their chapters on an emulated Channel F with a FujiNet, and every example in the Command Reference against the same FujiNet, with its result printed under it.

The early chapters cover the machine: the tools, the memory map, the F8’s habits, the mailbox, the screen, the controls. The middle chapters are complete programs, each a step further. The Command Reference is every command the FujiNet answers, with its parameters and an example each.

> **Preliminary.** No FujiNet-ChannelF cartridge has been built yet. This guide was written against the cartridge's firmware, fujinet-firmware `0688d54c1`, running in MAME's Channel F with the cartridge grafted in, and a FujiNet built from the same commit. Where the real console may differ, the text says so.

## The Tools

### The assembler

The programs are written for the Macro Assembler AS by Alfred Arnold, with `CPU F3850`, the F8’s CPU chip. AS is free, runs everywhere, and is what FujiNet's CONFIG and games for the Channel F are assembled with. Two of its programs are needed: `asl`, which assembles, and `p2bin`, which turns its output into a cartridge image.

A program is assembled like this:

*Assembling a 16K program*

```asm
asl -L -q hello.asm
p2bin hello.p hello.bin -r 0x800-0x47ff -l 0xff -q
```

`-r 0x800-0x47ff` takes exactly the cartridge's 16K window, from $0800, whatever the program's size; `-l 0xff` fills what the program does not use with $FF, as an empty ROM reads. `-L` writes a listing, with every address, which is the first thing to read when a program does not do what it should.

### The book's library

Every program begins with the guide's library, in `listings/`:

- `bookdefs.inc`, the names of the mailbox's addresses, registers, commands and codes, and of the BIOS's routines;
- `booklib.inc`, the routines that send a request and read the answer, draw text and read the controls.

Appendix B lists every routine in it: what it takes, what it gives back, and which registers it spoils. The library is built on the FujiNet firmware's own test programs and on CONFIG, so what works in the guide works the way CONFIG does.

### Checking an image

The firmware's `pico/channelf/tools/checkrom.py` checks that an image is one the cartridge will boot as a FujiNet program: `--claim` for a 16K image, `--banked` for 16K and pages. The guide's `listings/build.sh` assembles a program and runs the same checks.

## Running a Program

**On a Channel F with the cartridge,** copy the image to the cartridge's memory card or to a TNFS server, and load it from CONFIG (Owner's Manual, *Loading a Program*). This is the way that counts; the other two are for working.

**In FujiNet Go Channel F,** the desktop program for Linux, Windows and macOS: open the image with **Machine › Open Cartridge…**, or put it on the program's own SD folder with **Import Cartridge to SD…** and load it from CONFIG. Its debugger (F12) shows the F8’s registers, the scratchpad, the video memory, and every byte that passes through the mailbox.

**In MAME,** with the FujiNet cartridge grafted in. The firmware's `pico/channelf/emu/apply.sh` adds the cartridge to a MAME source tree; then a FujiNet built for RS232 (fujinet-pc) answers it:

*MAME with the FujiNet cartridge*

```asm
# fujinet-pc's fnconfig.ini:  [BOIP] enabled=1 port=9995
FUJINET_TCP=127.0.0.1:9995 mame channelf -bios sl31253 \
    -cartslot fujinet -cart hello.bin
```

The checks behind this guide run this way, headless, from scripts.

> **Note:** MAME's FujiNet cartridge answers a request inside the store that sends it, so a program never sees a request in progress there, and the 60 Hz tick stands still across one. A real cartridge takes real time. Write every wait as a wait (the library's does), and never count on an answer being instant.

## The Memory Map

With the FujiNet cartridge in, the Channel F's 64K of address space is laid out like this. Everything above $07FF is the cartridge's.

| Addresses | What is there |
|---|---|
| $0000-$07FF | the console's BIOS, 2K of ROM |
| $0800-$47FF | the cartridge's 16K window: the program. $0800 must hold $55; the BIOS     jumps to $0802. A FujiNet program's claim, `FUJI`, is at $47FC. |
| $4800-$67FF | the page window: one 8K page of a banked program, or $FF |
| $6800-$7FFF | nothing; reads $FF |
| $8000-$F7FF | 30K of RAM, the program's own |
| $F800-$FBFF | the reply: up to 1K, the FujiNet's answer, read where it lies |
| $FC00-$FCFF | the status page: how the last request went, the boot state, the tick |
| $FD00-$FDFF | registers: a store to $FD00+n sets register n; $FD80+n selects page n;     $FDFE swaps in a staged program |
| $FE00-$FEFF | kept for the firmware's own decoder; a program has no use for it |
| $FF00-$FFFF | the request's bytes: a store anywhere in the page adds one |

### The status page

The cartridge paints these bytes for the program to read; nothing written there has any effect.

| Address | Holds |
|---|---|
| $FC00 | ACKSEQ: the number of the last request the FujiNet answered |
| $FC01 | bit 0: the link to the FujiNet is up; bit 1: busy |
| $FC02 | the mailbox's error code for the last request: 0 none, 1 no link, 2 timed out,     3 a bad frame, 4 too big |
| $FC03 | the FujiNet's answer: $06 ACK or $15 NAK |
| $FC04-$FC05 | the reply's length, low byte first |
| $FC06 | boot state: 0 idle, 1 receiving, 2 ready, $80 failed |
| $FC07 | boot progress, 0 to 100 |
| $FC08 | why a boot failed: 1 too big, 2 cut short, 3 pages but no claim, 4 busy |
| $FC09-$FC0A | `FN`: the cartridge is here |
| $FC0B | the mailbox's version: 2 |
| $FC0E-$FC0F | the tick: 60 a second since power-up, low byte first |

### Registers

| Register | Is |
|---|---|
| $00 | the FujiBus device the request is for: $70 the FujiNet, $71-$78 the network… |
| $01 | the command |
| $02 | how many parameters follow (NPARAM) |
| $05 | any value: start the request's bytes again |
| $10 | SEQ: a store here sends the request |
| $11 | BOOTLOCK: $B5 arms a staged program for the swap |
| $12, $13 | two magic values in turn: restart the cartridge into its BOOTSEL loader |

A register is set by one store: the address picks the register and the byte is the value, so `DCI $FD01` followed by `LI $F9` and `ST` sets register 1 to $F9.

### What survives what

The cartridge's RAM, its mailbox and its count of requests outlast the console's RESET, and outlast the swap to a new program: only turning the power off clears them. That is why a program takes each request's number from the cartridge (*The Mailbox*) rather than counting its own, and why the swap's last instructions can run from RAM.

## The F8 for FujiNet Programmers

The F8 is like no other 8-bit processor, and a few of its habits catch out anyone who knows the 6502 or the Z80. Every one of them below cost real time in writing CONFIG and the FujiNet games; the library and the programs in this guide are written around them.

### The registers

The accumulator, A, does all the arithmetic. Beside it are 64 bytes of scratchpad, r0 to r63, but only r0 to r11 can be named in an instruction. r9 is also J, where the status flags can be kept; r10-r11 are H, r12-r13 K and r14-r15 Q, the pairs that hold addresses. Everything above r15 is reached through the ISAR, the indirect scratchpad address register:

*Reaching r16 and above*

```asm
; r16 to r23 through the ISAR: LISU picks the bank of eight,
; LISL the register in it; S reads in place, I steps up after.
	LISU 2			; registers 16-23
	LISL 0			; r16
	LR A,I			; A = r16, ISAR -> r17
	LR 0,A
	LR A,S			; A = r17
```

The BIOS keeps its own things in the scratchpad: r40 to r58 are its stack of return addresses and r59 the pointer to it. A FujiNet program has the cartridge's 30K of RAM for its variables, so the scratchpad need hold only what a few instructions in a row are working on.

### PI and JMP spoil A

A call, `PI`, and a jump, `JMP`, both pass the target's address through A: when they are done, A holds its high byte. Nothing can be handed to a routine in A.

*Passing a value to a routine*

```asm
; WRONG: the value meant for SHOWIT does not survive the PI
	LR A,5			; A = the value to show
	PI SHOWIT		; PI leaves the high byte of SHOWIT in A

; RIGHT: pass it in a register, and let the routine fetch it
	LR A,5
	LR 0,A			; r0 = the value
	PI SHOWIT		; SHOWIT starts with LR A,0
```

Results come back in A without harm, because `POP` does not touch it. The library's routines take their arguments in r0 to r3 and give back A.

### One return address

`PI` puts the return address in PC1 and `POP` returns to it, but there is only one PC1. A routine that calls another must save its own return address first. The BIOS keeps a stack of nine for this, and the library's `ENTER` and `LEAVE` use it:

*bookdefs.inc: ENTER and LEAVE*

```asm
ENTER	MACRO
	LR K,P
	PI PUSHK
	ENDM

LEAVE	MACRO
	LR 10,A
	PI POPK
	LR A,10
	PK
```

*A routine that calls another*

```asm
; OUTER calls INNER, so OUTER saves its own return address first
OUTER:	ENTER			; push PC1 on the BIOS's K stack
	PI INNER		; PC1 = here; INNER returns with POP
	LIS 1			; A = OUTER's result
	LEAVE			; pop it back, carrying A across

INNER:	CLR			; a leaf: it calls nothing,
	POP			; so a plain POP returns
```

Nine levels is not many. A routine that calls nothing (a *leaf*) needs no `ENTER`. A program's screens are best reached by `JMP`, never `PI`: nothing returns from a screen, so a call would leave its address on the stack for good, and after nine screens the stack runs over. CONFIG did exactly this until it was caught.

### Compares and the flags

The F8 compares with `CI` (an immediate) and `CM` (a byte of memory), each of which subtracts A from the other operand, and with nothing at all for two registers. `BP` and `BM` read bit 7 of the result as a sign: 181 minus 1 is 180, which has bit 7 set and reads as minus. For numbers that are not signed, use the carry, `BC` and `BNC`.

*Unsigned compares*

```asm
; Is the byte in r0 below 100?  CI computes 100 - A: the carry
; is set when 100 >= A, unsigned, and Z when they are equal.
	LR A,0
	CI 99
	BC BELOW		; 99 >= r0: r0 is below 100
	BR NOTBELOW

; Two registers: add r1 to the complement of r0. The sum is
; r1 - r0 - 1, and the carry is set exactly when r1 > r0,
; for every value of both (negating r0 instead fails at 0).
	LR A,0
	COM			; A = 255 - r0
	AS 1			; A = r1 - r0 - 1
	BC R1BIG		; r1 > r0
```

Which operand is negated decides which way the test goes, and a wrong choice reads just as right in the comment. Four of CONFIG's bugs were this one.

### Adding sixteen bits

`LR` leaves the flags alone, so the carry from the low bytes survives to the high bytes' `LNK`:

*A 16-bit add*

```asm
; r2:r3 += r0:r1 (high:low). LR leaves the flags alone, so the
; low byte's carry is still there for LNK.
	LR A,3
	AS 1			; the low bytes; carry out in C
	LR 3,A
	LR A,2
	LNK			; add that carry...
	AS 0			; ...then the high bytes
	LR 2,A			; (a carry out of LNK is lost here:
				;  test it before the AS if it matters)
```

### Short branches

The branches reach 127 bytes either way, no further; the assembler says so when one does not. Turn the test round and jump:

*A branch that is too far*

```asm
; BZ FAR would be out of reach (more than 127 bytes):
; branch round a JMP on the opposite condition instead
	LR A,0
	CI 0
	BNZ NEAR		; the opposite of BZ, and near
	JMP FAR			; JMP reaches anywhere (and spoils A)
NEAR:
```

### Drawing spoils registers

The screen routines use most of r0 to r8 as they work (Appendix B says which). Keep a loop's counter in RAM, not in a register, when the loop draws: three of CONFIG's loops once never ended, or drew one cell, for that reason.

### r9 belongs to the mailbox

`FNGO` and `FNDO` keep the request's number in r9 while they wait. Anything a program keeps in r9 is gone after a request.

## The Mailbox

Everything a program asks of the FujiNet goes through the mailbox at the top of the cartridge's memory, as a *request*: a device, a command, its parameters and its data. The cartridge sends it to the FujiNet over USB and puts the answer where the program can read it. The requests are FujiNet's FujiBus, the same on every machine a FujiNet serves.

### A request, step by step

1. **Name the device, the command and the number of parameters**: registers 0, 1 and 2. The library's `FNBEG` does it from r0, r1 and r2, and starts the request's bytes afresh (register 5). The `REQ` macro loads the three and calls it.
2. **Add the parameters**, in order, each as its size and then its value, low byte first, by storing them anywhere in the TX page, $FF00-$FFFF. `PARB`, `PARW` and `FNPL` add one, two and four bytes.
3. **Add the data**, if the command has any: a store per byte, again anywhere in the TX page. `PAYS` adds a string padded to a width, `FNTXN` bytes as they are.
4. **Send it**, by storing a sequence number in register $10, and **wait** until the cartridge copies that number to ACKSEQ, $FC00. `FNGO` does both.
5. **Read the result**: $FC02 says whether the FujiNet answered at all, $FC03 whether it said ACK or NAK, $FC04-$FC05 how long the reply is, and the reply itself is at $F800.

*booklib.inc: FNBEG*

```asm
FNBEG:	DCI FNREG+FR_DEV
	LR A,0
	ST			; register 0: the device
	LR A,1
	ST			; register 1: the command
	LR A,2
	ST			; register 2: the parameter count
	DCI FNREG+FR_DRST
	CLR
	ST			; register 5: TX bytes start again
	DCI FNTX
	POP
```

Every store in the TX page adds one byte, wherever in the page it lands, so a program points DC0 at the page once and stores away. Each of the library's parameter routines points DC0 at the page itself first, so a `DCI` made between `FNBEG` and a parameter does no harm.

### The sequence number

The number that sends a request must differ from the last one the cartridge answered, and must not be 0. A program takes it from the cartridge: ACKSEQ plus one, with 255 wrapping to 1. Never count requests in RAM: the console's RESET starts the program again but not the cartridge, and a number used twice would read an old answer as a new one.

*booklib.inc: FNGO*

```asm
FNGO:	DCI FNACKSQ
	LM			; the cart's last sequence number
	INC
	BNZ FNGO1
	LIS 1			; 255 wraps to 1: 0 means "never"
FNGO1:	LR 9,A
	DCI FNREG+FR_SEQ
	ST			; this store sends it
FNGO2:	DCI FNACKSQ
	LM
	XS 9
	BNZ FNGO2		; ACKSEQ is written last
	DCI FNERR
	LM
	POP
```

The cartridge writes ACKSEQ last, after the whole reply is in place, so when the number appears the answer is complete.

### The answer

`FNDO` is `FNGO` and the checks in one: it returns A = 0 when the FujiNet answered ACK, $EE (`FNE_NAK`) for a NAK, and the mailbox's own error otherwise: 1 when the cartridge cannot reach the FujiNet, 2 when the FujiNet did not answer in time, 3 for a damaged answer, 4 for a request or an answer too big for the cartridge's buffers.

| Mailbox limit | Is |
|---|---|
| A request | 320 bytes, parameters and data together; bytes past that are dropped     without a word |
| A reply | 1K, at $F800-$FBFF; a longer one is cut to 1K, and the length at $FC04 says     1024 |
| Time | the cartridge waits for the FujiNet 60 seconds for MOUNT_IMAGE and COPY_FILE, 90     for the network devices' OPEN, CLOSE, STATUS and READ, and 5 for anything else; first, up     to 3 seconds for the link, if it is down (`pico/common/src/fujimail.c`) |

### A whole request

This is the reference's example for `MOUNT_HOST`, which connects a host so its folders can be read: device $70, command $F9, one one-byte parameter.

*ref/FUJI_MOUNT_HOST.asm*

```asm
; FUJI_MOUNT_HOST: connect host slot 1 (the second) before reading
; its folders or mounting a file from it.
	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 1		; host slot 1, counting from 0
	PI FNDO
	CI 0		; 0: mounted; FNE_NAK: no such host
	BNZ MHFAIL
	AT 0,2
	PRINT MHOK
	JMP NEXT
MHFAIL:	AT 0,2
	PRINT MHNO
	JMP NEXT
MHOK:	DB "HOST 1 MOUNTED",0
MHNO:	DB "NO HOST 1",0
```

### Two habits worth keeping

**Read a reply before the next request.** The next request replaces it. A program that needs part of a reply later copies it into its own RAM first; `MOVE` copies up to 256 bytes.

**Expect every wait to take time.** On a real cartridge an answer can take seconds: a server far away, a big file. The library waits as long as it has to; a program that draws a progress bar or a spinner reads the cartridge's own percentage at $FC07 during a boot, and the 60 Hz tick at $FC0E otherwise.

## The Screen and Sound

### The picture

The Channel F's picture is 128 dots across and 64 down, two bits a dot, in memory of its own that a program can write but never read back. A TV shows about 102 by 58 of them, from column 4 and row 4; the safe area on a real set is a little smaller, about 95 by 58. Everything goes out through the CPU's I/O ports, one dot at a time:

| Port | Carries |
|---|---|
| 1 | bits 7-6: the dot's value, inverted |
| 4 | bits 6-0: the column, inverted |
| 5 | bits 5-0: the row, inverted; bits 7-6 are the sound, and must be kept |
| 0 | bit 5: the write strobe, $60 then $50, then a short wait |

The library's `DPLOT` does exactly what the BIOS's own plotter does, step for step, including the wait after the strobe. MAME tests only bit 5 of port 0, so a strobe that is wrong on a real console would still work there: copy this one.

### Color is a value, not a color

A dot's two bits are a value, 0 to 3, and what color a value shows is chosen row by row: the values in columns 125 and 126 of each row (only bit 1 of each counts) pick the row's palette.

| Palette | Value 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| 0 | black | white | white | white |
| 1 | light blue | blue | red | green |
| 2 | light gray | blue | red | green |
| 3 | light green | blue | red | green |

`DPAL` sets one palette on every row; a program that wants bands of color writes columns 125 and 126 of each row itself. The BIOS's clear, at $00D0, paints those columns too, so `DPAL` must come after it. The library's `CLS` does both, and chooses palette 2, CONFIG's light gray:

*booklib.inc: CLS*

```asm
CLS:	ENTER
	INK CVAL0
	PI BCLRSCR		; the BIOS clears to r3's value
	LI PAL2A
	LR 3,A
	LI PAL2B
	LR 4,A
	PI DPAL
	LEAVE
```

### Text

The BIOS's own characters are the digits and a few letters, enough for a score. The library draws a font of its own instead, CONFIG's: every printable character from space to `~`, three dots wide and five high in a cell of 4 by 6, so 23 characters fit across the safe area and 9 lines down. Small letters are the capitals squashed into four rows.

*bookdefs.inc: AT*

```asm
AT	MACRO COL,ROW
	LI DORGX+(COL)*DCELLW
	LR 1,A
	LI DORGY+(ROW)*DCELLH
	LR 2,A
	ENDM
```

`AT` puts the next text at a cell, `INK` picks the value it is drawn in, and `PRINT` draws a string ending in a NUL. `PRHEX` and `PRDEC` draw a number. Every dot goes out through the ports one at a time, so drawing is slow: draw what changes, not the whole screen.

### Sound

The console has one voice and three tones, set by bits 7-6 of port 5: 0 is silence, 1 a tone of 1000 Hz, 2 one of 500 Hz, 3 a low buzz. The same port carries the plotter's row, so a program changes only the top two bits:

*A beep*

```asm
; A 500 Hz tone for about a fifth of a second. Port 5 carries the
; tone in bits 7-6 and the plotter's row in bits 5-0: keep the row,
; as the BIOS's own plotter does.
	INS 5
	NI 03FH			; keep the row
	OI 080H			; tone 2: 500 Hz
	OUTS 5
	LI 18
	LR 3,A
	PI DELAYMS		; about 18 x 11 ms
	INS 5
	NI 03FH			; tone 0: quiet
	OUTS 5
```

The tone plays until the bits change. A program that draws while a tone plays must keep them set; `DPLOT` does.

## The Buttons and the Hand-Controllers

The console's four buttons and its two hand-controllers are read through the same ports the picture goes out on. Each read is gated by the last value written to the port: a bit reads 0, pressed, only when the button is down *and* the port's latch bit is clear. So every read first writes 0 to the port, then reads it, then complements the result, after which a 1 is a button held down. Port 0’s bit 6 must also be clear for the hand-controllers to answer at all.

*booklib.inc: INPAN, INRT*

```asm
INPAN:	CLR
	OUTS 0			; latch clear: buttons readable
	INS 0
	COM
	NI 00FH			; buttons 1-4 are bits 0-3
	LR 0,A
	POP

INRT:	CLR
	OUTS 0			; bit 6 clear: controllers on
	OUTS 1
	INS 1			; the right one
	COM
	LR 0,A
	POP
```

### The console's buttons

| Bit | Name | Button |
|---|---|---|
| $01 | `BTIME` | 1, TIME |
| $02 | `BMODE` | 2, MODE |
| $04 | `BHOLD` | 3, HOLD |
| $08 | `BSTART` | 4, START |

These are the console's own: its BIOS reads bit $02 as MODE (Hockey's `M?`) and $04 as HOLD. MAME's names for the two are the other way round, and FujiNet's CONFIG followed MAME's, so its `MODE` is the button marked HOLD (Appendix E). Name buttons in a program by their number and the console's label, and test on the console's terms. RESET is not a bit: it restarts the CPU.

### The hand-controllers

Port 1 is the right-hand controller, port 4 the left. Each gives eight bits:

| Bit | Name | The knob is |
|---|---|---|
| $01 | `CRIGHT` | tilted right |
| $02 | `CLEFT` | tilted left |
| $04 | `CBACK` | pulled back, toward the player |
| $08 | `CFWD` | pushed forward, away from the player |
| $10 | `CTWL` | twisted counter-clockwise |
| $20 | `CTWR` | twisted clockwise |
| $40 | `CPULL` | pulled up |
| $80 | `CPUSH` | pushed down: the "fire" button |

Tilts combine, so the eight directions are the eight sensible pairs of the first four bits.

### A press, not a hold

A program usually wants to know that a button has just gone down, not that it is down: keep last time's bits in RAM, and the new presses are the bits that are set now and were clear then, `COM` of the old ANDed with the new. CONFIG reads every control this way, so a held knob moves its arrow one line, not a line a frame.

> **Preliminary.** The controllers' bits are as MAME reads them, and as the BIOS's own games use them. They have not been checked on a console with the cartridge in.

## The Programs

The eleven programs that follow are complete: each one assembles on its own with the library, and each was run on the rig against a FujiNet with the screen shown beside it. They go a step at a time, from finding the cartridge to fetching from the network, browsing the SD card, loading another program, keeping a score, and growing past 16K.

All of them are in `listings/`, with `build.sh` to assemble them; `make check` runs every one on the rig and checks what it drew. Each listing is printed from its `CPU` line on: the comment above that line in the file says what the chapter's first paragraph says.

| Program | Shows |
|---|---|
| `hello` | the smallest FujiNet program: is the cartridge there? |
| `adapter` | a first request, and a reply read in place |
| `controls` | the buttons and both hand-controllers |
| `netget` | a web page fetched and drawn |
| `json` | values picked out of a JSON document |
| `netcat` | a terminal on a TCP connection |
| `fujidir` | the SD card's folders, browsed |
| `fujiboot` | another program loaded and started |
| `appkey` | a high score kept on the FujiNet |
| `clock` | the date and time, kept by the tick |
| `fujibank` | a program bigger than 16K, and the tick |

The network programs reach servers on the rig at `127.0.0.1`: put your own server's name or address in their URL.

> **Note:** Every program begins with the two bytes the BIOS looks for, $55 and $00 at $0800, starts at $0802, includes the library and its font at the end, and ends with the claim, `FUJI` at $47FC. Only `fujibank` is bigger than 16K.

## Hello, Channel F

The smallest FujiNet program asks nothing of the FujiNet. It clears the screen, looks for the cartridge's `FN` mark at $FC09 with `FNCHK`, and reads two bytes the cartridge keeps up to date: the mailbox's version at $FC0B, and the link bit at $FC01.

Look at the first lines and the last: the BIOS starts a cartridge only if $0800 holds $55, and jumps to $0802; and the claim at $47FC is what keeps the mailbox alive once the program runs. Without it, this program would find no cartridge.

![hello on the rig: the cartridge, protocol 2, the link up.](images/channelf-programmers-guide-hello.png)  
*hello on the rig: the cartridge, protocol 2, the link up.*

*hello.asm*

```asm
; ----------------------------------------------------------------
; hello.asm -- is there a FujiNet in the cartridge slot?
;
; The smallest FujiNet program: it clears the screen, looks for
; the cart's "FN" mark, and says what it found, with the
; mailbox's protocol version and whether the cart can reach the
; FujiNet.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

	ORG FN_ROM_BASE
	DB 055H			; a cart starts 55h, or the BIOS
	DB 000H			; ignores it; it skips this byte

START:	DI			; no interrupts: none are used
	PI CLS			; clear the screen, palette 2

	AT 0,0
	INK CVAL1		; blue
	PRINT TITLE

	PI FNCHK		; "FN" at $FC09? Z is set if so
	BZ FOUND
	AT 0,3
	INK CVAL2		; red
	PRINT NOCART
STOP1:	BR STOP1		; nothing more to do

FOUND:	AT 0,2
	INK CVAL3		; green
	PRINT YES

	AT 0,4
	INK CVAL1
	PRINT PROTO		; r1 is left just past the text
	DCI FNPVER
	LM			; the mailbox's protocol version
	LR 0,A
	PI PRHEX		; drawn where PROTO ended

	AT 0,5
	PRINT LINK
	DCI FNSTATE
	LM			; bit 0: the FujiNet is linked
	NI 001H
	BZ DOWN
	INK CVAL3
	PRINT UP
	BR STOP2
DOWN:	INK CVAL2
	PRINT NOTUP
STOP2:	BR STOP2

TITLE:	DB "HELLO, CHANNEL F",0
NOCART:	DB "NO FUJINET CART",0
YES:	DB "FUJINET CART FOUND",0
PROTO:	DB "PROTOCOL ",0
LINK:	DB "LINK ",0
UP:	DB "UP",0
NOTUP:	DB "DOWN",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"		; this keeps the mailbox alive
	END
```

## The FujiNet's Settings

The first real request: `FUJI_GET_ADAPTERCONFIG_EXTENDED`, device $70, command $C4, no parameters. `REQ` starts it and `FNDO` sends it and waits; A comes back 0 for an ACK.

The 240-byte reply is at $F800, and its text fields each end in a NUL, so `PRINT` draws them straight from the reply window, at their offsets in the reply: the network's name at 0, the address as text at 140. The program reads every field before it makes another request, because the next one would replace them.

![adapter: the rig's FujiNet reports a home network.](images/channelf-programmers-guide-adapter.png)  
*adapter: the rig's FujiNet reports a home network.*

*adapter.asm*

```asm
; ----------------------------------------------------------------
; adapter.asm -- the FujiNet's network settings, on the screen.
;
; One request, FUJI_GET_ADAPTERCONFIG_EXTENDED, answers 240 bytes:
; the settings as numbers and again as text. The text fields end
; in a NUL, so each is drawn straight from the reply window.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

	ORG FN_ROM_BASE
	DB 055H			; a cartridge
	DB 000H

START:	DI
	PI CLS
	PI FNCHK		; a FujiNet cart?
	BZ ASK
	AT 0,0
	INK CVAL2
	PRINT NOCART
STOP1:	BR STOP1

; ---- ask for the settings --------------------------------------
ASK:	REQ DEV_FUJI,FUJI_GET_ADAPTERCONFIG_EXTENDED,0
	PI FNDO			; A = 0: the reply is in
	CI 0
	BZ SHOW
	LR 0,A			; anything else: say which
	AT 0,0
	INK CVAL2
	PRINT FAILED
	PI PRHEX
STOP2:	BR STOP2

; ---- one line a field: a label in blue, the value in green -----
SHOW:	AT 0,0
	INK CVAL1
	PRINT TITLE
	INK CVAL3
	PRINT FNREPLY+125	; the firmware's version, at 125

	AT 0,2
	INK CVAL1
	PRINT LSSID
	INK CVAL3
	PRINT FNREPLY		; the network's name, at 0

	AT 0,3
	INK CVAL1
	PRINT LHOST
	INK CVAL3
	PRINT FNREPLY+33	; the FujiNet's own name

	AT 0,4
	INK CVAL1
	PRINT LIP
	INK CVAL3
	PRINT FNREPLY+140	; its address, as text

	AT 0,5
	INK CVAL1
	PRINT LMASK
	INK CVAL3
	PRINT FNREPLY+172	; the netmask

	AT 0,6
	INK CVAL1
	PRINT LGATE
	INK CVAL3
	PRINT FNREPLY+156	; the gateway

	AT 0,7
	INK CVAL1
	PRINT LDNS
	INK CVAL3
	PRINT FNREPLY+188	; the name server

	AT 0,8
	INK CVAL1
	PRINT LMAC
	INK CVAL3
	PRINT FNREPLY+204	; the MAC address
STOP3:	BR STOP3

TITLE:	DB "FUJINET ",0
NOCART:	DB "NO FUJINET CART",0
FAILED:	DB "NO ANSWER: ",0
LSSID:	DB "SSID ",0
LHOST:	DB "NAME ",0
LIP:	DB "IP   ",0
LMASK:	DB "MASK ",0
LGATE:	DB "GATE ",0
LDNS:	DB "DNS  ",0
LMAC:	DB "MAC  ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## The Controls, Live

This one uses no FujiNet at all: it shows the console's four buttons and both hand-controllers, each name turning green while it is pressed. `INPAN`, `INRT` and `INLT` read them; each row is a table of names and the bit each stands for.

It draws a row again only when that row's bits change, and keeps last time's bits in RAM to know: drawing is slow, and a row that is not redrawn costs nothing.

![controls with button 2 (MODE), the right plunger, and the left knob forward and twisted clockwise, all held.](images/channelf-programmers-guide-controls.png)  
*controls with button 2 (MODE), the right plunger, and the left knob forward and twisted clockwise, all held.*

*controls.asm*

```asm
; ----------------------------------------------------------------
; controls.asm -- the console's buttons and both hand-controllers,
; live: a name turns green while its button is pressed.
;
; Nothing here uses the FujiNet. Each row is a table of names and
; the bit each stands for; SHOWROW draws a row in its colours, and
; a row is drawn again only when its input changes.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VPAN	EQU VARS		; the buttons, as last drawn
VRIGHT	EQU VARS+1		; the right controller
VLEFT	EQU VARS+2		; the left controller

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	AT 0,3
	PRINT RIGHT
	AT 0,6
	PRINT LEFT
	LI 0FFH			; draw every row the first time
	DCI VPAN
	ST
	ST
	ST

; ---- the loop: read, and redraw what changed -------------------
LOOP:	PI INPAN		; r0 = the buttons
	DCI VPAN
	LM
	XS 0			; changed?
	BZ LOOPR
	LR A,0
	DCI VPAN
	ST			; keep the new state
	LR 11,A			; r11: SHOWROW's state
	AT 0,1
	PI BLANK
	AT 0,1
	DCI ROWPAN
	PI SHOWROW

LOOPR:	PI INRT			; r0 = the right controller
	DCI VRIGHT
	LM
	XS 0
	BZ LOOPL
	LR A,0
	DCI VRIGHT
	ST
	LR 11,A
	AT 0,4
	PI BLANK
	AT 0,4
	DCI ROWSTK
	PI SHOWROW		; r11 is kept
	AT 0,5
	PI BLANK
	AT 0,5
	DCI ROWKNB
	PI SHOWROW

LOOPL:	PI INLT			; r0 = the left controller
	DCI VLEFT
	LM
	XS 0
	BZ LOOP
	LR A,0
	DCI VLEFT
	ST
	LR 11,A
	AT 0,7
	PI BLANK
	AT 0,7
	DCI ROWSTK
	PI SHOWROW
	AT 0,8
	PI BLANK
	AT 0,8
	DCI ROWKNB
	PI SHOWROW
	JMP LOOP

; ----------------------------------------------------------------
; BLANK -- clear a row: DCLRR across all 23 cells.
;   In: r1, r2 as AT sets them.
;   Clobbers: A, r0, r2, r4-r8, r10.
; ----------------------------------------------------------------
BLANK:	ENTER
	LI DCOLS
	LR 0,A
	PI DCLRR
	LEAVE

; ----------------------------------------------------------------
; SHOWROW -- draw a row of names, each green if its bit is set.
;   In: DC0 = the row's table: for each name its bit, then the
;   name and a NUL; a 0 ends the table. r11 = the state. r1, r2
;   as AT sets them.
;   Clobbers: A, r0, r3-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
SHOWROW: ENTER
SRNEXT:	LM			; the bit
	CI 0
	BZ SRDONE		; the end of the table
	NS 11			; set in the state?
	LI CVAL1		; LI leaves the flags alone
	BZ SRINK		; not set: blue
	LI CVAL3		; set: green
SRINK:	LR 3,A
	PI DSTR			; DC0 ends past the NUL: the next
	LR A,1			; entry's bit
	AI DCELLW		; and a space between names
	LR 1,A
	BR SRNEXT
SRDONE:	LEAVE

; ---- the rows --------------------------------------------------
ROWPAN:	DB BTIME,"TIME",0
	DB BMODE,"MODE",0
	DB BHOLD,"HOLD",0
	DB BSTART,"START",0
	DB 0
ROWSTK:	DB CLEFT,"LEFT",0
	DB CRIGHT,"RIGHT",0
	DB CFWD,"FWD",0
	DB CBACK,"BACK",0
	DB 0
ROWKNB:	DB CTWL,"CCW",0
	DB CTWR,"CW",0
	DB CPULL,"PULL",0
	DB CPUSH,"PUSH",0
	DB 0

TITLE:	DB "CONSOLE BUTTONS",0
RIGHT:	DB "RIGHT HAND-CONTROLLER",0
LEFT:	DB "LEFT HAND-CONTROLLER",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## A Web Page

The network device N1:, $71, opens a URL: here a page on a web server. Four requests do the work:

1. `NET_OPEN` with the URL as its data: `N:HTTP://` and the page.
2. `NET_STATUS`: how many bytes are waiting. For HTTP, the first STATUS is what sends the request, and the cartridge allows it 90 seconds.
3. `NET_READ` of that many bytes, into the reply window: up to 1K at once.
4. `NET_CLOSE`, last, because its reply would replace the page.

The page is then walked a byte at a time: carriage returns skipped, a line feed ending each line, which is copied into RAM with a NUL and drawn.

![netget: a short text page, a line a row.](images/channelf-programmers-guide-netget.png)  
*netget: a short text page, a line a row.*

*netget.asm*

```asm
; ----------------------------------------------------------------
; netget.asm -- fetch a web page and draw it, a line a row.
;
; OPEN the URL on N1:, ask NET_STATUS how many bytes the page has
; (the first STATUS sends the HTTP request) and READ them all
; into the reply window. Then walk the page: each line is copied
; into RAM with a NUL and drawn; CR is skipped, LF ends a line.
; The cart clears the window past the reply, so a 0 is the end.
; CLOSE comes last: its reply would replace the page.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VLEN	EQU VARS		; 2 bytes: the page's length
VPIX	EQU VARS+2		; the row being drawn, in dots

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	PI FNCHK
	BZ OPEN
	AT 0,2
	INK CVAL2
	PRINT NOCART
	JMP STOP		; too far for a BR (+-127)

; ---- open the page, and ask how long it is ---------------------
OPEN:	REQ DEV_N1,NET_OPEN,2
	PARB 4			; 4: read, an HTTP GET
	PARB 0			; no line-ending translation
	PAYS URL,256
	PI FNDO
	CI 0
	BZ STAT
	JMP FAIL

STAT:	REQ DEV_N1,NET_STATUS,0
	PI FNDO			; this sends the request
	CI 0
	BZ READ
	JMP FAIL

READ:	DCI FNREPLY		; bytes waiting, low byte first:
	LM			; keep them, as REQ uses r0-r2
	DCI VLEN
	ST
	DCI FNREPLY+1
	LM
	DCI VLEN+1
	ST
	REQ DEV_N1,NET_READ,1
	DCI VLEN
	LM
	LR 0,A
	LM
	LR 1,A
	PI FNPW			; read them all (under 1K)
	PI FNDO
	CI 0
	BZ GOTIT
	JMP FAIL

GOTIT:	AT 14,0			; the length, beside the title
	DCI VLEN
	LM
	LR 0,A
	PI PRDEC
	PRINT BYTES

; ---- draw the page: copy each line into BUF, and draw it -------
	LI DORGY+2*DCELLH	; from row 2
	DCI VPIX
	ST
	DCI FNREPLY
	LR Q,DC			; Q: the next byte of the page

LINE:	DCI BUF
	XDC			; DC1: where the line goes
	LR DC,Q			; DC0: the page
	LI DCOLS-1		; at most 22 characters
	LR 11,A
CHAR:	LM			; the next byte
	CI 0
	BZ LAST			; 0: the end of the page
	CI 0AH
	BZ ENDLN		; LF: the end of a line
	CI 0DH
	BZ CHAR			; CR: skip it
	XDC
	ST			; into BUF
	XDC
	DS 11
	BNZ CHAR		; and on, if there is room

ENDLN:	LR Q,DC			; where the next line starts
	PI DRAW
	DCI VPIX
	LM
	CI DORGY+9*DCELLH	; past the last row?
	BZ DONE
	BR LINE

LAST:	PI DRAW			; what there is of the last line

; ---- close the channel: after the drawing, as CLOSE's reply
; replaces the page in the window
DONE:	REQ DEV_N1,NET_CLOSE,0
	PI FNDO
	BR STOP

FAIL:	PI FNACK		; why again: the JMP lost A
	LR 0,A
	AT 0,2
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ----------------------------------------------------------------
; DRAW -- end the line in BUF and draw it at row VPIX, then move
;   VPIX down a row.
;   In: DC1 = the end of the line in BUF.
;   Clobbers: A, r0-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
DRAW:	ENTER
	XDC
	CLR
	ST			; a NUL ends the line
	LI DORGX
	LR 1,A
	DCI VPIX
	LM
	LR 2,A
	INK CVAL3
	PRINT BUF
	DCI VPIX
	LM
	AI DCELLH		; the next row down
	DCI VPIX
	ST
	LEAVE

TITLE:	DB "HTTP GET",0
BYTES:	DB " BYTES",0
NOGOOD:	DB "FAILED: ",0
NOCART:	DB "NO FUJINET CART",0
URL:	DB "N:HTTP://127.0.0.1:8080/news.txt",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## Reading JSON

A FujiNet can take a JSON document apart for a program, which on the Channel F is worth a great deal. After `NET_OPEN`, the program fetches the document with `NET_STATUS` (allowed 90 seconds, where `NET_PARSE` is allowed only 5), chooses the JSON parser, `NET_PARSE`s it, and sets the line ending to a NUL so each value comes back ready to draw.

Then, for each line of the table at the end, `NET_QUERY` sends a path such as `/console/model`, and `NET_STATUS` and `NET_READ` fetch the value. Note `FAIL`: a `JMP` to it has spoiled A, so it asks `FNACK` again for the reason.

![json: six values from one document.](images/channelf-programmers-guide-json.png)  
*json: six values from one document.*

*json.asm*

```asm
; ----------------------------------------------------------------
; json.asm -- read a JSON document and pick values out of it.
;
; OPEN the document, and fetch it with NET_STATUS (the cart allows
; STATUS 90 seconds, PARSE only 5). Choose the JSON parser, PARSE
; it, and set its line ending to a NUL, so every value comes back
; ready to draw.
; Then for each line of the table below: NET_QUERY the path, ask
; NET_STATUS how long the value is, and NET_READ it.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VLEN	EQU VARS		; 2 bytes: a value's length
VPIX	EQU VARS+2		; the row being drawn, in dots

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	PI FNCHK
	BZ OPEN
	AT 0,2
	INK CVAL2
	PRINT NOCART
	JMP STOP

; ---- open, parse, and end values with a NUL --------------------
OPEN:	REQ DEV_N1,NET_OPEN,2
	PARB 4			; read: an HTTP GET
	PARB 0
	PAYS URL,256
	PI FNDO
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_STATUS,0
	PI FNDO			; this fetches it: 90 seconds
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1			; the JSON parser
	PI FNDO
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_PARSE,0
	PI FNDO			; read and parse it all
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_SET_PARAMETER,2
	PARB 1			; 1: the line ending,
	PARB 0			; a NUL
	PI FNDO
	CI 0
	BZ ASKALL
FAILB:	JMP FAIL		; a BR cannot reach FAIL

; ---- one value a row: draw its label, query, read, draw --------
ASKALL:	LI DORGY+2*DCELLH	; from row 2
	DCI VPIX
	ST
	DCI TABLE
	LR Q,DC			; Q: the next entry of the table

ASK:	LR DC,Q
	LM			; a 0 ends the table
	CI 0
	BZ DONE
	LR DC,Q			; DC0: the entry's label
	LI DORGX
	LR 1,A
	DCI VPIX
	LM
	LR 2,A
	INK CVAL1
	LR DC,Q
	PI DSTR			; the label; DC0 is left past it,
	LR Q,DC			; on the query

	REQ DEV_N1,NET_QUERY,0
	LR DC,Q
	XDC			; DC1: the query
	PI FNTXS		; its exact length: no NULs
	XDC
	LR Q,DC			; past the query: the next entry
	PI FNDO
	CI 0
	BNZ FAILB

	REQ DEV_N1,NET_STATUS,0
	PI FNDO			; bytes waiting: the value
	DCI FNREPLY
	LM
	DCI VLEN
	ST
	REQ DEV_N1,NET_READ,1
	DCI VLEN
	LM
	LR 0,A
	CLR
	LR 1,A
	PI FNPW			; read the value and its NUL
	PI FNDO
	CI 0
	BNZ FAILB

	LI DORGX+8*DCELLW	; the value, at column 8
	LR 1,A
	DCI VPIX
	LM
	LR 2,A
	INK CVAL3
	PRINT FNREPLY
	DCI VPIX
	LM
	AI DCELLH		; the next row
	DCI VPIX
	ST
	JMP ASK

DONE:	REQ DEV_N1,NET_CLOSE,0
	PI FNDO
	BR STOP

FAIL:	PI FNACK		; the JMP lost A: ask again
	LR 0,A
	AT 0,8
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ---- the table: a label, then the query, each with a NUL -------
TABLE:	DB "NAME",0,"/name",0
	DB "MAKER",0,"/console/maker",0
	DB "MODEL",0,"/console/model",0
	DB "YEAR",0,"/console/year",0
	DB "GAME",0,"/games/0",0
	DB "PLAYERS",0,"/players",0
	DB 0

TITLE:	DB "JSON DATA.JSON",0
NOGOOD:	DB "FAILED: ",0
NOCART:	DB "NO FUJINET CART",0
URL:	DB "N:HTTP://127.0.0.1:8080/data.json",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## A Terminal

A TCP connection both ways. What the server sends scrolls up rows 1 to 6; the line being typed is row 7. With no keyboard, the right hand-controller types: twist the knob to pick a character on row 8, push to add it, pull to take the last one back, and press START to send the line with a carriage return and a line feed.

Between key presses the program asks `NET_STATUS` whether anything has come, and `NET_READ`s it if so; a press is a bit that is set now and was clear last time, as in *The Buttons and the Hand-Controllers*.

![netcat, talking to the rig's echo server.](images/channelf-programmers-guide-netcat.png)  
*netcat, talking to the rig's echo server.*

*netcat.asm*

```asm
; ----------------------------------------------------------------
; netcat.asm -- a terminal on a TCP connection.
;
; What the server sends scrolls up rows 1-6. Type on row 7 with
; the right hand-controller: twist it to pick a character (row 8),
; push to add it, pull to take the last one back, and press START
; to send the line with CR LF. Between keys the program asks
; NET_STATUS whether anything has come, and READs it.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VPICK	EQU VARS		; the character picked, in CHARS
VOUTN	EQU VARS+1		; characters typed
VCURN	EQU VARS+2		; characters of the line coming in
VPREV	EQU VARS+3		; the controller, last time round
VPPAN	EQU VARS+4		; the buttons, last time round
VN	EQU VARS+5		; bytes of a reply still to see
VEDGE	EQU VARS+6		; controller bits newly pressed
VCH	EQU VARS+8		; the picked character and a NUL
VLINES	EQU BUF			; 6 lines of 24: what came in
VCUR	EQU BUF+144		; the line coming in
VOUT	EQU BUF+168		; the line being typed
NLINE	EQU 24			; bytes a line
MAXIN	EQU DCOLS-1		; 22 characters a line in
MAXOUT	EQU DCOLS-3		; 20 typed, after "> "

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	PI FNCHK
	BZ CLEAR
	AT 0,2
	INK CVAL2
	PRINT NOCART
	JMP STOP

; ---- empty the lines: the cart's RAM starts as anything --------
CLEAR:	DCI VARS
	CLR
	LI 16
	LR 11,A
	CLR
CLR1:	ST
	DS 11
	BNZ CLR1
	DCI BUF
	LI 192
	LR 11,A
	CLR
CLR2:	ST
	DS 11
	BNZ CLR2
	LIS 1
	DCI VPICK
	ST			; start the picker on A

; ---- connect ---------------------------------------------------
	REQ DEV_N1,NET_OPEN,2
	PARB 12			; 12: read and write
	PARB 0
	PAYS URL,256
	PI FNDO
	CI 0
	BZ READY
	LR 0,A
	AT 0,2
	INK CVAL2
	PRINT NOCON
	PI PRHEX
	JMP STOP

READY:	PI SHOWOUT
	PI SHOWPICK

; ---- the loop: keys first, then the network --------------------
LOOP:	PI INRT			; r0 = the controller
	LR A,0
	LR 11,A
	DCI VPREV
	LM
	COM
	NS 11			; pressed now and not before
	DCI VEDGE
	ST
	LR A,11
	DCI VPREV
	ST

	DCI VEDGE		; twisted clockwise: the next one
	LM
	NI CTWR
	BZ KEY2
	DCI VPICK
	LM
	INC
	CI NCHARS
	BNZ KEY1
	CLR			; past the last: back to the first
KEY1:	DCI VPICK
	ST
	PI SHOWPICK

KEY2:	DCI VEDGE		; anticlockwise: the one before
	LM
	NI CTWL
	BZ KEY4
	DCI VPICK
	LM
	CI 0
	BNZ KEY3
	LI NCHARS		; before the first: the last
KEY3:	AI 0FFH			; less 1
	DCI VPICK
	ST
	PI SHOWPICK

KEY4:	DCI VEDGE		; pushed: add the character
	LM
	NI CPUSH
	BZ KEY5
	PI ADD

KEY5:	DCI VEDGE		; pulled: take one back
	LM
	NI CPULL
	BZ KEY6
	PI DEL

KEY6:	PI INPAN		; START: send the line
	LR A,0
	LR 11,A
	DCI VPPAN
	LM
	COM
	NS 11
	NI BSTART
	LR A,11			; LR leaves the flags alone
	DCI VPPAN
	ST
	BZ POLL
	JMP SEND

; ---- has anything come? read at most 200 bytes of it -----------
POLL:	REQ DEV_N1,NET_STATUS,0
	PI FNDO
	CI 0
	BNZ LOOPB
	DCI FNREPLY+1
	LM			; 256 or more waiting?
	CI 0
	BNZ POLL200
	DCI FNREPLY
	LM
	CI 0
	BZ LOOPB		; nothing
	CI 200			; carry: 200 >= A, unsigned
	BC POLLN
POLL200: LI 200
POLLN:	DCI VN
	ST
	REQ DEV_N1,NET_READ,1
	DCI VN
	LM
	LR 0,A
	CLR
	LR 1,A
	PI FNPW
	PI FNDO
	CI 0
	BNZ LOOPB
	PI FNRXL		; what came: r0, under 256
	LR A,0
	DCI VN
	ST
	DCI FNREPLY
	LR Q,DC			; Q walks the reply
	JMP RXB
LOOPB:	JMP LOOP

; ---- each byte: LF ends a line, CR is dropped, the rest added --
RXB:	DCI VN
	LM
	CI 0
	BZ LOOPB		; all looked at
	AI 0FFH
	DCI VN
	ST
	LR DC,Q
	LM			; the byte
	LR Q,DC
	LR 11,A
	CI 0AH
	BZ RXLF
	CI 01FH			; a control character?
	BC RXB			; carry: 1Fh >= A
	CI 07EH			; or past the font?
	BNC RXB			; no carry: A > 7Eh
	DCI VCURN
	LM
	CI MAXIN		; a full line drops the rest
	BZ RXB
	DCI VCUR
	ADC			; DC0 = VCUR + count
	LR A,11
	ST			; the byte
	CLR
	ST			; and a NUL after it
	DCI VCURN
	LM
	INC
	DCI VCURN
	ST
	BR RXB

RXLF:	DCI VLINES+NLINE	; scroll the lines up one
	XDC
	DCI VLINES
	LI 5*NLINE
	LR 0,A
	PI MOVE
	DCI VCUR		; the new line at the bottom
	XDC
	DCI VLINES+5*NLINE
	LI NLINE
	LR 0,A
	PI MOVE
	CLR
	DCI VCURN
	ST
	DCI VCUR
	ST
	PI REDRAW
	BR RXB

; ---- send the typed line, then CR LF ---------------------------
SEND:	REQ DEV_N1,NET_WRITE,1
	DCI VOUTN
	LM
	INC
	INC			; the line, CR and LF
	LR 0,A
	CLR
	LR 1,A
	PI FNPW
	DCI VOUTN
	LM
	CI 0
	BZ SENDE		; FNTXN would take 0 as 256
	LR 0,A
	DCI VOUT
	XDC
	PI FNTXN
SENDE:	LI 0DH
	LR 0,A
	PI FNTXB
	LI 0AH
	LR 0,A
	PI FNTXB
	PI FNDO
	CLR
	DCI VOUTN
	ST
	DCI VOUT
	ST
	PI SHOWOUT
	JMP POLL

STOP:	BR STOP

; ----------------------------------------------------------------
; ADD -- add the picked character to the typed line.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
ADD:	ENTER
	DCI VOUTN
	LM
	CI MAXOUT
	BZ ADDX			; full
	DCI VPICK
	LM
	DCI CHARS
	ADC
	LM			; the character
	LR 11,A
	DCI VOUTN
	LM
	DCI VOUT
	ADC
	LR A,11
	ST
	CLR
	ST
	DCI VOUTN
	LM
	INC
	DCI VOUTN
	ST
	PI SHOWOUT
ADDX:	LEAVE

; ----------------------------------------------------------------
; DEL -- take the last character off the typed line.
;   Clobbers: A, r0-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
DEL:	ENTER
	DCI VOUTN
	LM
	CI 0
	BZ DELX
	AI 0FFH
	DCI VOUTN
	ST
	DCI VOUT
	ADC
	CLR
	ST			; a NUL where it was
	PI SHOWOUT
DELX:	LEAVE

; ----------------------------------------------------------------
; SHOWOUT -- draw row 7: "> " and the typed line.
;   Clobbers: A, r0-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
SHOWOUT: ENTER
	AT 0,7
	LI DCOLS
	LR 0,A
	PI DCLRR
	AT 0,7
	INK CVAL1
	PRINT PROMPT
	INK CVAL2
	PRINT VOUT
	LEAVE

; ----------------------------------------------------------------
; SHOWPICK -- draw row 8: PICK and the character the twist chose.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
SHOWPICK: ENTER
	DCI VPICK
	LM
	DCI CHARS
	ADC
	LM
	LR 11,A
	DCI VCH
	LR A,11
	ST			; the character
	CLR
	ST			; and a NUL
	AT 0,8
	LI DCOLS
	LR 0,A
	PI DCLRR
	AT 0,8
	INK CVAL1
	PRINT PICK
	INK CVAL3
	PRINT VCH
	INK CVAL1
	PRINT HELP
	LEAVE

; ----------------------------------------------------------------
; REDRAW -- draw rows 1-6, the lines that came in.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
REDRAW:	ENTER
	DCI VLINES
	LI DORGY+1*DCELLH
	LR 2,A
	PI SHOWLN
	DCI VLINES+NLINE
	LI DORGY+2*DCELLH
	LR 2,A
	PI SHOWLN
	DCI VLINES+2*NLINE
	LI DORGY+3*DCELLH
	LR 2,A
	PI SHOWLN
	DCI VLINES+3*NLINE
	LI DORGY+4*DCELLH
	LR 2,A
	PI SHOWLN
	DCI VLINES+4*NLINE
	LI DORGY+5*DCELLH
	LR 2,A
	PI SHOWLN
	DCI VLINES+5*NLINE
	LI DORGY+6*DCELLH
	LR 2,A
	PI SHOWLN
	LEAVE

; ----------------------------------------------------------------
; SHOWLN -- clear a row and draw a line on it.
;   In: DC0 = the line, r2 = the row, in dots.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
SHOWLN:	ENTER
	XDC			; keep the line in DC1
	LR A,2
	LR 11,A			; and the row in r11
	LI DCOLS
	LR 0,A
	LI DORGX
	LR 1,A
	PI DCLRR		; this walks r2 down the band
	LI DORGX
	LR 1,A
	LR A,11
	LR 2,A
	INK CVAL3
	XDC
	PI DSTR
	LEAVE

CHARS:	DB " ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.,!?:-"
CHARSEND:
NCHARS	EQU CHARSEND-CHARS
TITLE:	DB "NETCAT 127.0.0.1:7000",0
NOCART:	DB "NO FUJINET CART",0
NOCON:	DB "NO CONNECTION: ",0
PROMPT:	DB "> ",0
PICK:	DB "PICK ",0
HELP:	DB "   START SENDS",0
URL:	DB "N:TCP://127.0.0.1:7000/",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## Browsing the SD Card

The FujiNet's folders are read with device $70’s directory commands: `MOUNT_HOST` for host slot 0, the SD card, then `OPEN_DIRECTORY` with the folder's path, `READ_DIR_ENTRY` for each name, up to seven, and `CLOSE_DIRECTORY`.

The right controller moves the cursor; the plunger, pushed, opens a folder, and pulled goes back up. A name ending in `/` is a folder, and `FNEOF` spots the $7F $7F that ends a folder's list.

![fujidir at the top of the SD card.](images/channelf-programmers-guide-fujidir.png)  
*fujidir at the top of the SD card.*
![...and in a folder.](images/channelf-programmers-guide-fujidir2.png)  
*...and in a folder.*

*fujidir.asm*

```asm
; ----------------------------------------------------------------
; fujidir.asm -- browse the folders on the FujiNet's SD card.
;
; MOUNT_HOST host slot 0, then for each folder OPEN_DIRECTORY, up
; to seven READ_DIR_ENTRYs, and CLOSE_DIRECTORY. Move the cursor
; with the right stick (forward, back); push to open a folder,
; pull to go back up. A folder's name ends in /.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VCOUNT	EQU VARS		; names on the screen, 0-7
VCURS	EQU VARS+1		; the cursor's row, 0-6
VPREV	EQU VARS+2		; the controller, last time round
VEDGE	EQU VARS+3		; controller bits newly pressed
VI	EQU VARS+4		; a loop count
VPATH	EQU BUF			; the folder: up to 127 and a NUL
VNAMES	EQU BUF+128		; 7 names of 24 bytes
NNAME	EQU 24
NROWS	EQU 7

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	PI FNCHK
	BZ MOUNT
	AT 0,2
	INK CVAL2
	PRINT NOCART
	JMP STOP

MOUNT:	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 0			; host slot 0: the SD card
	PI FNDO
	CI 0
	BZ ROOT
	JMP FAIL
ROOT:	DCI VPATH		; start at "/"
	LI '/'
	ST
	CLR
	ST
	DCI VPREV
	ST

; ---- read up to seven names of the folder in VPATH -------------
LIST:	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS VPATH,256		; the path, padded to 256
	PI FNDO
	CI 0
	BZ LIST1
	JMP FAIL
LIST1:	CLR
	DCI VCOUNT
	ST
	DCI VCURS
	ST
LIST2:	REQ DEV_FUJI,FUJI_READ_DIR_ENTRY,2
	PARB NNAME-1		; a name a row: 22 and a NUL,
	PARB 0			; and no details
	PI FNDO
	CI 0
	BNZ LIST3		; no more
	PI FNEOF		; 7Fh 7Fh: the end of the folder
	BZ LIST3
	DCI VCOUNT		; copy it into VNAMES
	LM
	LR 11,A			; DC0 = VNAMES + count x 24
	DCI VNAMES
LIST4:	LR A,11
	CI 0
	BZ LIST5
	AI 0FFH
	LR 11,A
	LI NNAME
	ADC
	BR LIST4
LIST5:	XDC			; DC1: the name's place
	DCI FNREPLY
	XDC			; DC1: the reply, DC0: the place
	LI NNAME-1
	LR 0,A
	PI MOVE
	DCI VCOUNT
	LM
	INC
	DCI VCOUNT
	ST
	CI NROWS		; the screen is full
	BNZ LIST2
LIST3:	REQ DEV_FUJI,FUJI_CLOSE_DIRECTORY,0
	PI FNDO
	PI DRAWALL

; ---- the loop: the stick moves, push opens, pull goes up -------
LOOP:	PI INRT
	LR A,0
	LR 11,A
	DCI VPREV
	LM
	COM
	NS 11
	DCI VEDGE
	ST
	LR A,11
	DCI VPREV
	ST

	DCI VEDGE		; forward: up a row
	LM
	NI CFWD
	BZ KEY2
	DCI VCURS
	LM
	CI 0
	BZ KEY2
	AI 0FFH
	DCI VCURS
	ST
	PI CURSOR

KEY2:	DCI VEDGE		; back: down a row
	LM
	NI CBACK
	BZ KEY3
	DCI VCOUNT
	LM
	CI 0
	BZ KEY3			; an empty folder
	AI 0FFH			; the last row's number
	LR 11,A
	DCI VCURS
	LM
	XS 11
	BZ KEY3			; already there
	DCI VCURS
	LM
	INC
	DCI VCURS
	ST
	PI CURSOR

KEY3:	DCI VEDGE		; push: open a folder
	LM
	NI CPUSH
	BZ KEY4
	JMP OPEN

KEY4:	DCI VEDGE		; pull: back up a folder
	LM
	NI CPULL
	BZ LOOP
	JMP UP

; ---- push: if the name under the cursor ends in /, go in -------
OPEN:	PI NAMEAT		; DC0 = the cursor's name
	CLR
	LR 11,A			; r11 counts its length
OPEN1:	LM
	CI 0
	BZ OPEN2
	LR 10,A			; the last character so far
	LR A,11
	INC
	LR 11,A
	BR OPEN1
OPEN2:	LR A,11
	CI 0
	BZ LOOPB		; no name there
	LR A,10
	CI '/'
	BNZ LOOPB		; a file: nothing to open
	DCI VPATH		; find the path's end
OPEN3:	LM
	CI 0
	BNZ OPEN3
	LI 0FFH			; back onto its NUL
	ADC
	XDC			; DC1: the end of the path
	PI NAMEAT
	XDC			; DC0: the end, DC1: the name
	LR A,11			; copy the name and its NUL
	INC
	LR 0,A
	PI MOVE
	JMP LIST
LOOPB:	JMP LOOP

; ---- pull: cut the path back to the / before its last name -----
UP:	DCI VPATH+1
	LM
	CI 0
	BZ LOOPB		; at "/": nowhere to go
	DCI VPATH		; find the end
	CLR
	LR 11,A
UP1:	LM
	CI 0
	BZ UP2
	LR A,11
	INC
	LR 11,A
	BR UP1
UP2:	LR A,11			; r11 = the length; the last
	AI 0FEH			; character is a /: look from the
	LR 11,A			; one before it
UP3:	DCI VPATH
	LR A,11
	ADC
	LM
	CI '/'
	BZ UP4
	DS 11
	BR UP3
UP4:	CLR			; DC0 is just past that /
	ST			; a NUL there ends the path
	JMP LIST

FAIL:	PI FNACK
	LR 0,A
	AT 0,8
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ----------------------------------------------------------------
; NAMEAT -- point DC0 at the name under the cursor.
;   Out: DC0 = VNAMES + cursor x 24.
;   Clobbers: A, r9.
; ----------------------------------------------------------------
NAMEAT:	DCI VCURS
	LM
	LR 9,A
	DCI VNAMES
NAMEA1:	LR A,9
	CI 0
	BZ NAMEA2
	AI 0FFH
	LR 9,A
	LI NNAME
	ADC
	BR NAMEA1
NAMEA2:	POP

; ----------------------------------------------------------------
; DRAWALL -- draw the path, the names and the cursor.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
DRAWALL: ENTER
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT SDTAG
	PRINT VPATH		; the folder, after SD:
	AT 0,8
	PRINT FOOT
	CLR
	DCI VI
	ST
DRAW1:	DCI VI			; each name, a row from row 1
	LM
	LR 11,A			; r11 = i
	DCI VCOUNT
	LM
	XS 11
	BZ DRAW2		; all drawn
	LI DORGX+DCELLW		; column 1
	LR 1,A
	LR A,11
	INC			; row 1 + i ...
	SL 1			; ... x 6 dots: x2 + x4
	LR 3,A
	SL 1
	AS 3
	AI DORGY
	LR 2,A
	INK CVAL3
	PI NAMEAT2
	PI DSTR
	DCI VI
	LM
	INC
	DCI VI
	ST
	BR DRAW1
DRAW2:	PI CURSOR
	LEAVE

; NAMEAT2 -- DC0 = VNAMES + VI x 24, for DRAWALL. Clobbers A, r9.
NAMEAT2: DCI VI
	LM
	LR 9,A
	DCI VNAMES
	BR NAMEA1

; ----------------------------------------------------------------
; CURSOR -- clear column 0 and draw > on the cursor's row.
;   Clobbers: A, r0-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
CURSOR:	ENTER
	LIS NROWS		; column 0, rows 1-7: one cell
	LR 11,A			; at a time
	LI DORGY+DCELLH
	DCI VI
	ST
CUR1:	LIS 1
	LR 0,A
	LI DORGX
	LR 1,A
	DCI VI
	LM
	LR 2,A
	PI DCLRR
	DCI VI
	LM
	AI DCELLH
	DCI VI
	ST
	DS 11
	BNZ CUR1
	DCI VCURS		; the row: (cursor + 1) x 6
	LM
	INC
	LR 2,A
	SL 1
	LR 3,A
	SL 1
	AS 3
	AI DORGY
	LR 2,A
	LI DORGX
	LR 1,A
	INK CVAL2
	PRINT ARROW
	LEAVE

SDTAG:	DB "SD:",0
FOOT:	DB "PUSH OPENS  PULL: UP",0
ARROW:	DB ">",0
NOCART:	DB "NO FUJINET CART",0
NOGOOD:	DB "FAILED: ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## Loading Another Program

What CONFIG does when you pick a file, in under 200 lines. `MOUNT_HOST` and `SET_DEVICE_FULLPATH` put `/hello.bin` on device slot 0, which is the cartridge's own; `MOUNT_IMAGE` then sends it, and the FujiNet streams the image to the cartridge before it answers.

So `MOUNT_IMAGE` is sent by hand, without `FNDO`: while waiting, the program draws a bar from the cartridge's percentage at $FC07. When the answer is an ACK and $FC06 says 2, ready, START boots it:

1. a store of $B5 to register $11, BOOTLOCK, arms the swap;
2. a seven-byte stub is copied into RAM, because the swap replaces the whole cartridge, this program included;
3. the stub stores to $FDFE, and the very next fetch comes from the new image;
4. `JMP 0` restarts the BIOS, which starts the new program as it would any cartridge.

![fujiboot: the image has arrived.](images/channelf-programmers-guide-fujiboot.png)  
*fujiboot: the image has arrived.*
![...and START has booted it: hello.](images/channelf-programmers-guide-fujiboot2.png)  
*...and START has booted it: hello.*

*fujiboot.asm*

```asm
; ----------------------------------------------------------------
; fujiboot.asm -- load a program from the SD card and run it.
;
; MOUNT_HOST, SET_DEVICE_FULLPATH and MOUNT_IMAGE put /hello.bin
; on device slot 0: the cartridge's. The FujiNet streams the
; image to the cart before it answers, so MOUNT_IMAGE is sent by
; hand here and the cart's per cent ($FC07) drawn as a bar while
; it comes. Then START boots it: arm the swap, copy a seven-byte
; stub into RAM, and run it; the stub swaps the image in and
; restarts the console, whose BIOS starts the new cartridge.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VSEQ	EQU VARS		; MOUNT_IMAGE's sequence number
VCELL	EQU VARS+1		; bar cells drawn so far
STUB	EQU 08800H		; where the stub runs: RAM

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	AT 0,1
	INK CVAL3
	PRINT PATH
	PI FNCHK
	BZ MOUNT
	JMP FAIL

; ---- host slot 0, then its file in device slot 0 ---------------
MOUNT:	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 0			; host slot 0: the SD card
	PI FNDO
	CI 0
	BZ SETDEV
	JMP FAIL		; too far for a BNZ
SETDEV:	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0			; device slot 0: the cartridge
	PARB 0			; host slot 0
	PARB 1			; to read
	PAYS PATH,256
	PI FNDO
	CI 0
	BZ IMAGE
	JMP FAIL

; ---- MOUNT_IMAGE, sent by hand so the bar can be drawn ---------
IMAGE:	CLR
	DCI VCELL
	ST
	AT 0,3
	INK CVAL1
	PRINT LOADING
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2
	PARB 0			; device slot 0
	PARB 1			; to read
	DCI FNACKSQ		; the sequence number, as FNGO
	LM			; makes it: the cart's last plus 1
	INC
	BNZ SEQ1
	LIS 1			; never 0
SEQ1:	DCI VSEQ
	ST
	DCI FNREG+FR_SEQ
	ST			; send it
WAIT:	PI BAR			; draw what has come so far
	DCI VSEQ
	LM
	LR 11,A
	DCI FNACKSQ
	LM
	XS 11			; answered?
	BNZ WAIT
	PI BAR			; the bar's last cells
	PI FNACK		; and was it an ACK?
	CI 0
	BNZ FAILB

	DCI FNBSTAT		; the cart has it all: 2
	LM
	CI FNB_RDY
	BZ ASK
FAILB:	JMP FAIL

; ---- wait for START, then boot ---------------------------------
ASK:	AT 0,6
	INK CVAL3
	PRINT PRESS
ASK1:	PI INPAN
	LR A,0
	NI BSTART
	BZ ASK1

	DCI FNREG+FR_BLOK	; arm the swap: BOOTLOCK
	LI FN_BLKM
	ST
	DCI STUBSRC		; copy the stub into RAM
	XDC
	DCI STUB
	LI STUBLEN
	LR 0,A
	PI MOVE
	JMP STUB		; and run it there

; The stub runs from RAM because the swap replaces this whole
; cartridge: one store to FNSWAP, and the next fetch comes from
; the new image; JMP 0 restarts the BIOS, which starts it.
STUBSRC: DCI FNSWAP
	ST			; any value
	JMP 00000H
STUBLEN	EQU $-STUBSRC

FAIL:	PI FNACK		; why: the JMP lost A
	LR 0,A
	AT 0,8
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ----------------------------------------------------------------
; BAR -- fill the bar to $FC07's per cent: a cell for every 5.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
BAR:	ENTER
	DCI FNBPCT
	LM			; 0-100
	CLR
	LR 11,A			; r11 = cells = per cent / 5
	DCI FNBPCT
	LM
BAR1:	AI 256-5		; carry: there were 5 to take
	BNC BAR2
	LR 10,A
	LR A,11
	INC
	LR 11,A
	LR A,10
	BR BAR1
BAR2:	DCI VCELL		; cells drawn already
	LM
	XS 11
	BZ BARX			; no more to draw
	LR A,11
	DCI VCELL
	ST
	LR 0,A			; fill that many from column 0
	LI DORGX
	LR 1,A
	LI DORGY+4*DCELLH
	LR 2,A
	INK CVAL3
	PI DFILLR
BARX:	LEAVE

TITLE:	DB "FUJIBOOT",0
PATH:	DB "/hello.bin",0
LOADING: DB "LOADING",0
PRESS:	DB "PRESS START TO BOOT",0
NOGOOD:	DB "FAILED: ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## Keeping a Score

An app key is a small file the FujiNet keeps for a program, on its SD card, named by a creator number, an application and a key. This program keeps one byte, a score, in app key CF76h/2/1.

At the start it opens the key for reading, `OPEN_APPKEY` with a six-byte payload (the creator, low byte first, the application, the key and the mode, 0), and reads it with `READ_APPKEY`. Push the plunger to add a point; START opens the key again with mode 1 and writes the score with `WRITE_APPKEY`. Turn the console off and on, or press RESET, and the score is still there.

![appkey: a score being kept.](images/channelf-programmers-guide-appkey.png)  
*appkey: a score being kept.*
![...and after RESET: still there.](images/channelf-programmers-guide-appkey2.png)  
*...and after RESET: still there.*

*appkey.asm*

```asm
; ----------------------------------------------------------------
; appkey.asm -- keep a high score on the FujiNet's SD card.
;
; An app key is a small file the FujiNet keeps for a program,
; named by a creator number, an app and a key. This reads app key
; CF76h/2/1 at the start; push the plunger to add a point, and
; press START to save the score. Turn the console off and on (or
; press RESET): the score is still there.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VSCORE	EQU VARS		; the score, 0-255
VPREV	EQU VARS+1		; the controller, last time round
VPPAN	EQU VARS+2		; the buttons, last time round

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	AT 0,7
	PRINT HELP1
	AT 0,8
	PRINT HELP2
	CLR
	DCI VSCORE
	ST
	DCI VPREV
	ST
	DCI VPPAN
	ST
	PI FNCHK
	BZ LOAD
	JMP FAIL

; ---- read the key: OPEN_APPKEY to read, then READ_APPKEY -------
LOAD:	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI KEYRD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN		; creator, app, key, mode 0: read
	PI FNDO
	CI 0
	BNZ FAILB
	REQ DEV_FUJI,FUJI_READ_APPKEY,0
	PI FNDO			; 2 bytes of length, then the key
	CI 0
	BNZ FAILB
	DCI FNREPLY
	LM			; the length's low byte: 0, none
	CI 0
	BZ SHOW
	DCI FNREPLY+2
	LM			; the score: the key's first byte
	DCI VSCORE
	ST
	BR SHOW
FAILB:	JMP FAIL

; ---- the score, and the loop -----------------------------------
SHOW:	PI SCORE
LOOP:	PI INRT			; push: a point more
	LR A,0
	LR 11,A
	DCI VPREV
	LM
	COM
	NS 11
	NI CPUSH
	LR A,11
	DCI VPREV
	ST
	BZ LOOP2
	DCI VSCORE
	LM
	INC
	BZ LOOP2		; 255 is the most
	DCI VSCORE
	ST
	PI SCORE

LOOP2:	PI INPAN		; START: save it
	LR A,0
	LR 11,A
	DCI VPPAN
	LM
	COM
	NS 11
	NI BSTART
	LR A,11
	DCI VPPAN
	ST
	BZ LOOP
	JMP SAVE

; ---- write the key: OPEN_APPKEY to write, then WRITE_APPKEY ----
SAVE:	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI KEYWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN		; mode 1: write
	PI FNDO
	CI 0
	BNZ FAILB
	REQ DEV_FUJI,FUJI_WRITE_APPKEY,0
	DCI VSCORE
	XDC
	LIS 1
	LR 0,A
	PI FNTXN		; one byte: the score
	PI FNDO
	CI 0
	BNZ FAILB
	AT 0,5
	INK CVAL3
	PRINT SAVED
	JMP LOOP

FAIL:	PI FNACK		; why: the JMP lost A
	LR 0,A
	AT 0,5
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ----------------------------------------------------------------
; SCORE -- draw "HIGH SCORE" and the score on row 3.
;   Clobbers: A, r0-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
SCORE:	ENTER
	AT 0,3
	LI DCOLS
	LR 0,A
	PI DCLRR
	AT 0,3
	INK CVAL1
	PRINT HIGH
	DCI VSCORE
	LM
	LR 0,A
	INK CVAL3
	PI PRDEC
	LEAVE

; the app key: creator CF76h (low byte first), app 2, key 1, mode
KEYRD:	DB 076H,0CFH,2,1,0,0	; mode 0: read
KEYWR:	DB 076H,0CFH,2,1,1,0	; mode 1: write

TITLE:	DB "APP KEY CF76/2/1",0
HIGH:	DB "HIGH SCORE ",0
HELP1:	DB "PUSH: A POINT MORE",0
HELP2:	DB "START: SAVE IT",0
SAVED:	DB "SAVED",0
NOGOOD:	DB "FAILED: ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## The Time of Day

The Channel F has no clock, but the FujiNet does: `APETIME_GETTIME` on the clock device, $45, answers six bytes, day, month, year less 2000, hour, minute and second.

First it asks `APETIME_GET_GENERAL` for the FujiNet's time zone, as text. Then it asks the time once a second, and knows when a second has passed from the cartridge's 60 Hz tick at $FC0E: it keeps the tick's low byte, and asks again once it has moved on by 60. The tick is two bytes, low first; read the high byte, the low, and the high again, and read again if the two highs differ.

![clock: the FujiNet's date and time.](images/channelf-programmers-guide-clock.png)  
*clock: the FujiNet's date and time.*

*clock.asm*

```asm
; ----------------------------------------------------------------
; clock.asm -- the FujiNet's date and time, once a second.
;
; APETIME_GETTIME answers six bytes: day, month, year less 2000,
; hour, minute, second. The console has no clock of its own; the
; cart's 60 Hz tick at $FC0E says when a second has gone by, and
; then the program asks again.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VLAST	EQU VARS		; the tick's low byte, last time
VUPD	EQU VARS+1		; times the clock has been drawn
VTIME	EQU VARS+2		; 6 bytes: the time, kept

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	CLR
	DCI VUPD
	ST
	PI FNCHK
	BZ ZONE
	JMP FAIL

; ---- the time zone, once: APETIME_GET_GENERAL ------------------
ZONE:	REQ DEV_CLOCK,APETIME_GET_GENERAL,0
	PI FNDO
	CI 0
	BNZ FAILB
	AT 0,8
	INK CVAL1
	PRINT ZLABEL
	PRINT FNREPLY		; the zone, as text

; ---- ask the time, draw it, wait for the next second -----------
TICK:	REQ DEV_CLOCK,APETIME_GETTIME,1
	PARB 0			; the FujiNet's own zone
	PI FNDO
	CI 0
	BNZ FAILB
	DCI FNREPLY		; keep it: drawing uses DC0
	XDC
	DCI VTIME
	LIS 6
	LR 0,A
	PI MOVE
	PI DRAW
	DCI VUPD
	LM
	INC
	DCI VUPD
	ST

	PI TICKLO		; now wait a second: 60 ticks
	DCI VLAST
	ST
WAIT:	PI TICKLO
	LR 11,A
	DCI VLAST
	LM
	COM
	INC			; A = -last
	AS 11			; now - last: a byte's difference
	AI 256-60		; carry: 60 or more
	BNC WAIT
	BR TICK
FAILB:	JMP FAIL

FAIL:	PI FNACK
	LR 0,A
	AT 0,8
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ----------------------------------------------------------------
; TICKLO -- the cart's 60 Hz count, low byte, read safely: high,
;   low, high again, and again if the high byte moved.
;   Out: A = the low byte.
;   Clobbers: A, r9, r10, DC0.
; ----------------------------------------------------------------
TICKLO:	DCI FNTICK+1
	LM			; high
	LR 9,A
	DCI FNTICK
	LM			; low
	LR 10,A
	LM			; high again: DC0 is on FNTICK+1
	XS 9
	BNZ TICKLO		; it moved: read again
	LR A,10
	POP

; ----------------------------------------------------------------
; DRAW -- the date on row 3, the time on row 5, from VTIME.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
DRAW:	ENTER
	AT 0,3
	LI DCOLS
	LR 0,A
	PI DCLRR
	AT 0,5
	LI DCOLS
	LR 0,A
	PI DCLRR

	AT 4,3			; 20 DEC 2026
	INK CVAL3
	DCI VTIME		; the day
	LM
	LR 0,A
	PI PRDEC2
	PRINT SPACE
	DCI VTIME+1		; the month: its name, 4 bytes a
	LM			; name in MONTHS
	AI 0FFH			; 1-12 to 0-11
	SL 1
	SL 1			; x 4
	DCI MONTHS
	ADC
	PI DSTR
	PRINT CENT		; 20
	DCI VTIME+2		; and the year in the century
	LM
	LR 0,A
	PI PRDEC2

	AT 7,5			; 03:54:12
	DCI VTIME+3
	LM
	LR 0,A
	PI PRDEC2
	PRINT COLON
	DCI VTIME+4
	LM
	LR 0,A
	PI PRDEC2
	PRINT COLON
	DCI VTIME+5
	LM
	LR 0,A
	PI PRDEC2
	LEAVE

MONTHS:	DB "JAN",0,"FEB",0,"MAR",0,"APR",0
	DB "MAY",0,"JUN",0,"JUL",0,"AUG",0
	DB "SEP",0,"OCT",0,"NOV",0,"DEC",0
TITLE:	DB "FUJINET CLOCK",0
ZLABEL:	DB "ZONE ",0
SPACE:	DB " ",0
CENT:	DB " 20",0
COLON:	DB ":",0
NOGOOD:	DB "FAILED: ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
```

## Bigger Than 16K

A FujiNet program may be the usual 16K and then up to six pages of 8K, 64K in all. One page at a time appears at $4800-$67FF: a store of any value to $FD80 plus the page's number selects it, and the very next fetch comes from it.

This image is 16K and two pages. Each page begins with an id byte and a routine that hands back a string of its own; the program selects each, reads its id, calls into it, and then selects a page the image does not have, which reads $FF. Last, it draws the tick each second. Build a banked image with `-r 0x800-0x87ff` to `p2bin`, and check it with `checkrom.py --banked`.

![fujibank: both pages found, a page that is not there reads FFh, and the tick counting.](images/channelf-programmers-guide-fujibank.png)  
*fujibank: both pages found, a page that is not there reads FFh, and the tick counting.*

*fujibank.asm*

```asm
; ----------------------------------------------------------------
; fujibank.asm -- a program bigger than 16K: pages, and the tick.
;
; The image is the usual 16K and then two 8K pages. One store to
; FNBANK+n puts page n in the window at $4800-$67FF, and the next
; fetch comes from it. Each page starts with an id byte and a
; routine that hands back a string of its own. A page the image
; does not have reads FFh. Last, the cart's 60 Hz tick, drawn
; each second, and the seconds it has counted. After
; fujinet-firmware's pico/channelf/testrom/fujibank.asm (GPL-3.0).
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VSECS	EQU VARS		; seconds counted
VLAST	EQU VARS+1		; the tick's low byte, then
VHEX	EQU VARS+4		; 4 hex digits and a NUL

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	PI FNCHK
	BZ PAGES
	AT 0,2
	INK CVAL2
	PRINT NOCART
	JMP STOP

; ---- page 0: select it, read its id, run its code --------------
PAGES:	DCI FNBANK+0
	ST			; any value selects page 0
	AT 0,2
	INK CVAL1
	PRINT PID
	DCI FN_WIN
	LM			; its id: A0h
	LR 0,A
	PI PRHEX
	PRINT SPACE
	INK CVAL3
	PI 04802H		; the page's routine: DC0 = its
	PI DSTR			; string, drawn after the id

; ---- page 1, the same ------------------------------------------
	DCI FNBANK+1
	ST
	AT 0,3
	INK CVAL1
	PRINT PID
	DCI FN_WIN
	LM			; A1h
	LR 0,A
	PI PRHEX
	PRINT SPACE
	INK CVAL3
	PI 04802H
	PI DSTR

; ---- page 2 is not in the image: the window reads FFh ----------
	DCI FNBANK+2
	ST
	AT 0,4
	INK CVAL1
	PRINT PNONE
	DCI FN_WIN
	LM
	LR 0,A
	INK CVAL2
	PI PRHEX
	DCI FNBANK+1		; back to a page that is there
	ST

; ---- the tick, live, and a second for each 60 of it ------------
	AT 0,6
	INK CVAL1
	PRINT LTICK
	AT 0,7
	PRINT LSECS
	CLR
	DCI VSECS
	ST
	PI TICKLO
	DCI VLAST
	ST
TLOOP:	PI TICKLO		; a second since the last one?
	LR 11,A
	DCI VLAST
	LM
	COM
	INC
	AS 11			; now - last
	AI 256-60		; carry: 60 ticks or more
	BNC TLOOP
	DCI VLAST		; the next second starts 60 on
	LM
	AI 60
	DCI VLAST
	ST
	DCI VSECS
	LM
	INC
	DCI VSECS
	ST

	PI TICKRD		; the whole tick, in hex
	LI 4
	LR 0,A
	LI DORGX+8*DCELLW
	LR 1,A
	LI DORGY+6*DCELLH
	LR 2,A
	PI DCLRR
	LI DORGX+8*DCELLW
	LR 1,A
	LI DORGY+6*DCELLH
	LR 2,A
	INK CVAL3
	PRINT VHEX
	LI 3			; and the seconds
	LR 0,A
	LI DORGX+8*DCELLW
	LR 1,A
	LI DORGY+7*DCELLH
	LR 2,A
	PI DCLRR
	LI DORGX+8*DCELLW
	LR 1,A
	LI DORGY+7*DCELLH
	LR 2,A
	DCI VSECS
	LM
	LR 0,A
	PI PRDEC
	JMP TLOOP
STOP:	BR STOP

; ----------------------------------------------------------------
; TICKLO -- the cart's 60 Hz count, low byte, read safely: high,
;   low, high again, and again if the high byte moved.
;   Out: A = the low byte.
;   Clobbers: A, r9, r10, DC0.
; ----------------------------------------------------------------
TICKLO:	DCI FNTICK+1
	LM
	LR 9,A
	DCI FNTICK
	LM
	LR 10,A
	LM
	XS 9
	BNZ TICKLO
	LR A,10
	POP

; ----------------------------------------------------------------
; TICKRD -- the whole tick as 4 hex digits at VHEX.
;   Clobbers: A, r0, r9, r10, DC0.
; ----------------------------------------------------------------
TICKRD:	ENTER
TICKR1:	DCI FNTICK+1
	LM
	LR 9,A
	DCI FNTICK
	LM
	LR 10,A
	LM
	XS 9
	BNZ TICKR1
	LR A,9			; high byte first
	LR 0,A
	DCI VHEX
	PI DHEXS
	LR A,10
	LR 0,A
	DCI VHEX+2
	PI DHEXS
	LEAVE

TITLE:	DB "FUJIBANK",0
NOCART:	DB "NO FUJINET CART",0
PID:	DB "PAGE ID ",0
PNONE:	DB "NO PAGE 2: ",0
SPACE:	DB " ",0
LTICK:	DB "TICK",0
LSECS:	DB "SECONDS",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"

; ---- page 0: image offset $4000, served at $4800 ---------------
	ORG 04800H
	DB 0A0H, 05FH		; its id, and the id inverted
P0ENT:	DCI P0STR		; at $4802: hand back its string
	POP
P0STR:	DB "PAGE 0 RAN",0
	ORG 04800H+FN_PGSZ-1
	DB 0A0H			; fill the page to 8K

; ---- page 1: image offset $6000, also served at $4800 ----------
	ORG 06800H
	PHASE 04800H		; assembled to run at $4800
	DB 0A1H, 05EH
P1ENT:	DCI P1STR
	POP
P1STR:	DB "PAGE 1 RAN",0
	DEPHASE
	ORG 06800H+FN_PGSZ-1
	DB 0A1H

	END
```

## The Command Reference

This part is every command the FujiNet answers the Channel F: what each one takes, what it gives back, how it fails, and an example of its use. The list is the FujiNet firmware's own, read from its source at `0688d54c1`; the guide's `tools/cmdcheck.py` checks that nothing is missing and nothing extra.

### How to read a card

**The head** gives the command's name, its code on the green chip, the device it is sent to, NPARAM, and how many bytes the request and its reply take.

**Parameters, in order** are what follow the command on the TX page. Each one goes as its size, one byte, and then its value, low byte first: the library's `PARB` sends a one-byte parameter as 1 and the byte. A parameter's range is what the FujiNet accepts.

**Data after the parameters** is the request's own data, after the last parameter, as it goes, with no size byte.

**Reply** is what the FujiNet answers, at $F800 where the cartridge puts it, with the length at $FC04-$FC05. ACK alone means the command was done and has nothing to say.

**Fails** lists what makes the FujiNet answer NAK, or not answer.

**On the Channel F** is anything this cartridge changes: the request may be at most 320 bytes, and the reply 1K.

**Example** is a fragment of a program, written with the guide's library. Each one was put into a small program of its own (`ref/skel.asm`), assembled, and run on the rig against a FujiNet, in the order of this reference, on a fresh memory card. **In the rig** is what it got back there.

### The devices

| Device | Is |
|---|---|
| $70 | the FujiNet itself: WiFi, hosts, folders, mounting and booting, app keys, and     Base64, hashing and QR codes |
| $71-$78 | the network devices N1: to N8:, each a connection to a URL |
| $45 | the clock |
| $31-$38 | the disk drives, D1: to D8:, each the image in a device slot |
| $40 | the printer |
| $50 | the modem |

## The FujiNet, Device $70

Device $70 is the FujiNet as a whole: the commands that CONFIG is made of, and the services a program may want along the way. Its commands come in families, which this section keeps together.

### The adapter and WiFi

#### FUJI_DEVICE_READY (00h)

Device `70h`, NPARAM 0. A test: 512 bytes of A.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 512 | 512 bytes of 41h, A |

> **On the Channel F:** FNRXL gives the length: 512 is more than a byte.

*Example*

```asm
; FUJI_DEVICE_READY: a round trip with no other effect, answered
; with 512 A's: proof of the whole path, mailbox to FujiNet.
	REQ DEV_FUJI,FUJI_DEVICE_READY,0
	PI FNDO
	CI 0
	BNZ DRDONE
	PI FNRXL	; r1:r0 = 512, 0200h
	LR A,1
	DCI VARS
	ST		; keep both: AT uses r1
	LR A,0
	ST
	AT 0,2
	DCI VARS
	LM
	LR 0,A
	PI PRHEX	; the high byte, 02
	DCI VARS+1
	LM
	LR 0,A
	PI PRHEX	; then the low, 00
DRDONE:
```

*In the rig: *

#### FUJI_STATUS (53h)

Device `70h`, NPARAM 1. The FujiNet's status: four zeros.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | kind | ignored (the RS-232 handler that reads it is not reached) (any) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | zeros |

> **On the Channel F:** The parameter may be left out. The RS-232 code that would answer kind 1 with each drive's mount time is never reached: the shared handler takes the command.

*Example*

```asm
; FUJI_STATUS: always four zero bytes on this build.
	REQ DEV_FUJI,FUJI_STATUS,1
	PARB 1		; mount times? not answered
	PI FNDO
```

*In the rig: *

#### FUJI_RESET (FFh)

Device `70h`, NPARAM 0. Restart the FujiNet.

Parameters: none.

Reply: none: the FujiNet restarts at once, without an ACK.

Fails: never answers: the request always ends with no reply.

> **On the Channel F:** The cart reports the request as unanswered (FNERR 1, no link, or 2, timed out). The console, the cart and your program carry on; the link bit, bit 0 of $FC01, comes back when the FujiNet has started again. RS-232's own handler, which would ACK first, is never reached: the shared handler takes the command.

*Example*

```asm
; FUJI_RESET: restart the FujiNet. It does not answer: the request
; ends "no link" or "timed out", and here that means it worked.
	REQ DEV_FUJI,FUJI_RESET,0
	PI FNDO		; A = FNE_NOL or FNE_TMO
	DCI VARS
	ST		; keep the code
	AT 0,2
	PRINT RSSENT
	DCI VARS
	LM
	LR 0,A
	PI PRHEX	; 01: the link dropped
	JMP NEXT
RSSENT:	DB "RESET SENT, CODE ",0
```

*In the rig: no answer: the FujiNet restarts*

#### FUJI_GET_ADAPTERCONFIG (E8h)

Device `70h`, NPARAM 0. The network settings, as numbers.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 33 | ssid: the network's name, NUL-padded; NOT CONNECTED when it has none |
| 33 | 64 | hostname: the FujiNet's name on the network, NUL-padded |
| 97 | 4 | localIP: its address, one byte a number |
| 101 | 4 | gateway |
| 105 | 4 | netmask |
| 109 | 4 | dnsIP |
| 113 | 6 | macAddress |
| 119 | 6 | bssid: the access point's MAC address |
| 125 | 15 | fn_version: the firmware's version, NUL-padded |

> **On the Channel F:** Not connected, the SSID reads NOT CONNECTED and the addresses are zero.

*Example*

```asm
; FUJI_GET_ADAPTERCONFIG: the FujiNet's address, from the four
; bytes at offset 97, drawn as decimal numbers with dots.
	REQ DEV_FUJI,FUJI_GET_ADAPTERCONFIG,0
	PI FNDO
	CI 0
	BNZ ACDONE
	AT 0,2
	CLR
	DCI VARS
	ST		; VARS = which number, 0-3
ACNUM:	DCI VARS
	LM
	DCI FNREPLY+97	; localIP
	ADC		; DC0 = localIP + which
	LM
	LR 0,A
	PI PRDEC	; the number, in decimal
	DCI VARS
	LM
	INC
	DCI VARS
	ST		; on to the next
	CI 4
	BZ ACDONE
	PRINT ACDOT
	BR ACNUM
ACDONE:	JMP NEXT
ACDOT:	DB ".",0
```

*In the rig: *

#### FUJI_GET_ADAPTERCONFIG_EXTENDED (C4h)

Device `70h`, NPARAM 0. The network settings, with text forms.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 33 | ssid: the network's name, NUL-padded; NOT CONNECTED when it has none |
| 33 | 64 | hostname: the FujiNet's name on the network, NUL-padded |
| 97 | 4 | localIP: its address, one byte a number |
| 101 | 4 | gateway |
| 105 | 4 | netmask |
| 109 | 4 | dnsIP |
| 113 | 6 | macAddress |
| 119 | 6 | bssid: the access point's MAC address |
| 125 | 15 | fn_version: the firmware's version, NUL-padded |
| 140 | 16 | sLocalIP: the address as text, NUL-padded |
| 156 | 16 | sGateway |
| 172 | 16 | sNetmask |
| 188 | 16 | sDnsIP |
| 204 | 18 | sMacAddress: 6 hex pairs with colons |
| 222 | 18 | sBssid |

> **On the Channel F:** The text fields are NUL-terminated, so DSTR can draw them straight from the reply window. The firmware's version, 15 bytes at 125, has no NUL when it fills them; it is followed by the address.

*Example*

```asm
; FUJI_GET_ADAPTERCONFIG_EXTENDED: the network the FujiNet is on,
; its address and its firmware, all as text.
	REQ DEV_FUJI,FUJI_GET_ADAPTERCONFIG_EXTENDED,0
	PI FNDO		; A = 0: here it is
	CI 0
	BNZ ACFAIL
	AT 0,2
	PRINT FNREPLY	; the SSID, at offset 0
	AT 0,3
	PRINT FNREPLY+140	; the address, as text
	AT 0,4
	PRINT FNREPLY+125	; the firmware's version
ACFAIL:
```

*In the rig: *

#### FUJI_GET_WIFI_ENABLED (EAh)

Device `70h`, NPARAM 0. Is the FujiNet's WiFi on?.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | 1 if WiFi is enabled in the FujiNet's settings, else 0 |

*Example*

```asm
; FUJI_GET_WIFI_ENABLED: 1 if the radio is on.
	REQ DEV_FUJI,FUJI_GET_WIFI_ENABLED,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC	; 1 on, 0 off
```

*In the rig: *

#### FUJI_GET_WIFISTATUS (FAh)

Device `70h`, NPARAM 0. Is the FujiNet on its network?.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | 3 when connected, 6 when not |

> **On the Channel F:** What to poll while a join is under way, once a second or so.

*Example*

```asm
; FUJI_GET_WIFISTATUS: is the FujiNet on its WiFi network?
	REQ DEV_FUJI,FUJI_GET_WIFISTATUS,0
	PI FNDO
	CI 0
	BNZ WSFAIL
	DCI FNREPLY
	LM		; 3: connected; 6: not
	CI 3
	BNZ WSFAIL
	AT 0,2
	PRINT WSUP
	JMP NEXT
WSFAIL:	AT 0,2
	PRINT WSDOWN
	JMP NEXT
WSUP:	DB "CONNECTED",0
WSDOWN:	DB "NOT CONNECTED",0
```

*In the rig: *

#### FUJI_SCAN_NETWORKS (FDh)

Device `70h`, NPARAM 0. Scan for WiFi networks.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | how many networks the scan found |

> **On the Channel F:** A scan takes a few seconds; the cart waits up to 5 for any FujiNet command.

*Example*

```asm
; FUJI_SCAN_NETWORKS: how many networks are in range.
	REQ DEV_FUJI,FUJI_SCAN_NETWORKS,0
	PI FNDO		; it answers when the scan is done
	CI 0
	BNZ SNDONE
	AT 0,2
	DCI FNREPLY
	LM		; the count
	LR 0,A
	PI PRDEC
	PRINT SNFOUND
SNDONE:	JMP NEXT
SNFOUND: DB " NETWORKS",0
```

*In the rig: *

#### FUJI_GET_SCAN_RESULT (FCh)

Device `70h`, NPARAM 1. One network the last scan found.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | index | which network, counting from 0 (0 to the count less 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 33 | ssid, NUL-padded |
| 33 | 1 | rssi: the signal in dBm, as a signed byte (-41 is stronger than -70) |

Fails: NAK when the index is not below SCAN_NETWORKS' count.

*Example*

```asm
; FUJI_GET_SCAN_RESULT: the name and strength of the first network
; SCAN_NETWORKS found.
	REQ DEV_FUJI,FUJI_SCAN_NETWORKS,0 ; scan first
	PI FNDO
	REQ DEV_FUJI,FUJI_GET_SCAN_RESULT,1
	PARB 0		; the first, numbered from 0
	PI FNDO
	CI 0
	BNZ SRDONE
	AT 0,2
	PRINT FNREPLY	; its name
	AT 0,3
	PRINT SRSIG
	DCI FNREPLY+33
	LM		; strength: dBm, below zero
	COM
	INC		; made positive
	LR 0,A
	PI PRDEC
	PRINT SRDBM
SRDONE:	JMP NEXT
SRSIG:	DB "SIGNAL -",0
SRDBM:	DB " DBM",0
```

*In the rig: *

#### FUJI_GET_SSID (FEh)

Device `70h`, NPARAM 0. The WiFi network the FujiNet joins.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 33 | ssid, NUL-padded |
| 33 | 64 | password, NUL-padded, in clear |

*Example*

```asm
; FUJI_GET_SSID: the network the FujiNet is set to join.
	REQ DEV_FUJI,FUJI_GET_SSID,0
	PI FNDO
	CI 0
	BNZ GSDONE
	AT 0,2
	PRINT FNREPLY	; the name; the password is at +33
GSDONE:
```

*In the rig: *

#### FUJI_SET_SSID (FBh)

Device `70h`, NPARAM 0. Join a WiFi network and keep it.

Parameters: none.

Data after the parameters, 97 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | 33 | ssid, NUL-padded |
| 33 | 64 | password, NUL-padded |

Reply: an ACK, with no data.

Fails: NAK when the payload is not exactly 97 bytes; NAK when the FujiNet cannot join.

> **On the Channel F:** No parameter: the RS-232 handler that wanted one is not reached. Check the join with GET_WIFISTATUS: an ACK means the FujiNet took the settings.

*Example*

```asm
; FUJI_SET_SSID: join KITCHEN-2G. The name and password go as one
; 97-byte block: 33 bytes of name, 64 of password, NUL-padded.
	REQ DEV_FUJI,FUJI_SET_SSID,0
	PAYS SSNAME,33
	PAYS SSPASS,64
	PI FNDO		; A = 0: joined, and saved
	CI 0
	BNZ SSFAIL
	AT 0,2
	PRINT SSOK
	JMP NEXT
SSFAIL:	AT 0,2
	PRINT SSNO
	JMP NEXT
SSNAME:	DB "KITCHEN-2G",0
SSPASS:	DB "VIDEOCART",0
SSOK:	DB "JOINED",0
SSNO:	DB "COULD NOT JOIN",0
```

*In the rig: *

### Hosts

#### FUJI_READ_HOST_SLOTS (F4h)

Device `70h`, NPARAM 0. The eight host slots' names.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 32 | host slot 0's name, NUL-padded (empty: no host) |
| 32 | 32 | host slot 1 |
| ... | 32 | and so on to slot 7, at 224 |

> **On the Channel F:** A name of exactly 32 characters has no NUL: draw at most 32.

*Example*

```asm
; FUJI_READ_HOST_SLOTS: the first two hosts, 32 bytes apart.
	REQ DEV_FUJI,FUJI_READ_HOST_SLOTS,0
	PI FNDO
	CI 0
	BNZ HSDONE
	AT 0,2
	PRINT FNREPLY	; host slot 0
	AT 0,3
	PRINT FNREPLY+32	; host slot 1
HSDONE:
```

*In the rig: *

#### FUJI_WRITE_HOST_SLOTS (F3h)

Device `70h`, NPARAM 0. Set all eight host slots.

Parameters: none.

Data after the parameters, 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | 32 | host slot 0's name, NUL-padded |
| ... | 32 | and so on to slot 7, at 224 |

Reply: an ACK, with no data.

Fails: NAK when the payload is not exactly 256 bytes.

> **On the Channel F:** The reply window holds still until the next request is sent, so the unchanged slots can be streamed straight from it. A slot whose name changes has its disks unmounted; every slot is unmounted as a host. The FujiNet saves the table.

*Example*

```asm
; FUJI_WRITE_HOST_SLOTS: rename host slot 2 to MYSERVER. The table
; goes whole, so the other slots are sent back as READ_HOST_SLOTS
; gave them.
	REQ DEV_FUJI,FUJI_READ_HOST_SLOTS,0
	PI FNDO
	REQ DEV_FUJI,FUJI_WRITE_HOST_SLOTS,0
	DCI FNREPLY	; slots 0 and 1, as they were
	XDC
	LI 64
	LR 0,A
	PI FNTXN
	PAYS WHNAME,32	; slot 2, the new name
	DCI FNREPLY+96	; slots 3 to 7, as they were
	XDC
	LI 160
	LR 0,A
	PI FNTXN
	PI FNDO
	JMP NEXT
WHNAME:	DB "MYSERVER",0
```

*In the rig: *

#### FUJI_MOUNT_HOST (F9h)

Device `70h`, NPARAM 1. Connect a host slot's host.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | host slot | which of the eight host slots, counting from 0 (0-7) |

Reply: an ACK, with no data.

Fails: NAK when the slot is out of range or its host cannot be reached.

> **On the Channel F:** Needed before OPEN_DIRECTORY or a mount. Mounting a mounted host is harmless.

*Example*

```asm
; FUJI_MOUNT_HOST: connect host slot 1 (the second) before reading
; its folders or mounting a file from it.
	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 1		; host slot 1, counting from 0
	PI FNDO
	CI 0		; 0: mounted; FNE_NAK: no such host
	BNZ MHFAIL
	AT 0,2
	PRINT MHOK
	JMP NEXT
MHFAIL:	AT 0,2
	PRINT MHNO
	JMP NEXT
MHOK:	DB "HOST 1 MOUNTED",0
MHNO:	DB "NO HOST 1",0
```

*In the rig: *

#### FUJI_UNMOUNT_HOST (E6h)

Device `70h`, NPARAM 1. Disconnect a host slot's host.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | host slot | which of the eight host slots, counting from 0 (0-7) |

Reply: an ACK, with no data.

Fails: NAK when the slot is out of range or not mounted.

> **On the Channel F:** Unmounts the disks mounted from it too.

*Example*

```asm
; FUJI_UNMOUNT_HOST: mount host slot 1, then let it go.
	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 1
	PI FNDO
	REQ DEV_FUJI,FUJI_UNMOUNT_HOST,1
	PARB 1		; host slot 1
	PI FNDO
```

*In the rig: *

#### FUJI_GET_HOST_PREFIX (E0h)

Device `70h`, NPARAM 1. A host slot's current folder.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | host slot | which of the eight host slots, counting from 0 (0-7) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 256 | the prefix and a NUL; the bytes after the NUL are not cleared |

Fails: NAK when the slot is out of range.

*Example*

```asm
; FUJI_GET_HOST_PREFIX: set host slot 1's folder, then read it
; back.
	REQ DEV_FUJI,FUJI_SET_HOST_PREFIX,1
	PARB 1
	PAYS GHDOCS,256
	PI FNDO
	REQ DEV_FUJI,FUJI_GET_HOST_PREFIX,1
	PARB 1		; host slot 1
	PI FNDO
	AT 0,2
	PRINT FNREPLY
	JMP NEXT
GHDOCS:	DB "/docs",0
```

*In the rig: *

#### FUJI_SET_HOST_PREFIX (E1h)

Device `70h`, NPARAM 1. Set a host slot's current folder.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | host slot | which of the eight host slots, counting from 0 (0-7) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the prefix, NUL-terminated |

Reply: an ACK, with no data.

Fails: NAK when the slot is out of range.

> **On the Channel F:** Send the NUL: the FujiNet copies what it is sent over what its buffer held, so a prefix sent without one runs on into the last one.

*Example*

```asm
; FUJI_SET_HOST_PREFIX: paths on host slot 1 are now under /docs.
	REQ DEV_FUJI,FUJI_SET_HOST_PREFIX,1
	PARB 1		; host slot 1
	PAYS SHDOCS,256	; padded: the NUL matters
	PI FNDO
	JMP NEXT
SHDOCS:	DB "/docs",0
```

*In the rig: *

### Folders

#### FUJI_OPEN_DIRECTORY (F7h)

Device `70h`, NPARAM 1. Open a folder on a host to list it.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | host slot | which of the eight host slots, counting from 0 (0-7) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the path, NUL-terminated; a trailing / is dropped |
| n | m | optionally, a pattern such as *.BIN, NUL-terminated |

Reply: an ACK, with no data.

Fails: NAK when the slot is out of range or the folder cannot be opened.

> **On the Channel F:** One folder is open at a time: opening another closes the first. Pad the path to 256 bytes (PAYS ...,256) or send just its bytes and a NUL: both work.

*Example*

```asm
; FUJI_OPEN_DIRECTORY: open the SD card's top folder, after
; MOUNT_HOST. A pattern may follow the path's NUL:
; "/",0,"*.TXT",0.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	CI 0
	BNZ ODFAIL
	AT 0,2
	PRINT ODOK
ODFAIL:	JMP NEXT
ROOT:	DB "/",0
ODOK:	DB "FOLDER OPEN",0
```

*In the rig: *

#### FUJI_READ_DIR_ENTRY (F6h)

Device `70h`, NPARAM 2. The next name in the open folder.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | length | how many bytes to send back: the name is cut to fit, NUL included (1-255) |
| 2 | 1 | flags | 0: the name; 80h: 12 bytes of details first; C0h + n: block mode, n entries a group (see the notes) (0, 80h, C0h-FFh) |

Reply: exactly length bytes, NUL-padded: the name, ending in / for a folder; or 7Fh 7Fh at the end of the folder. With flags 80h, 12 bytes first: modified time (6: year less 1970, month, day, hour, minute, second), size (4, low first), flags (1: bit 0 folder, bit 1 name cut), media type (1).

Fails: NAK when no folder is open.

> **On the Channel F:** Never read past 7Fh 7Fh: a fujinet-pc SD host then gives .. over and over. Block mode (C0h+n) answers length x 256 bytes of grouped entries, header 'MF'; with length 4 that is the whole 1K reply window.

*Example*

```asm
; FUJI_READ_DIR_ENTRY: the SD card's top folder's first name, up
; to 22 characters, the most a row of the screen holds.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	REQ DEV_FUJI,FUJI_READ_DIR_ENTRY,2
	PARB 23		; 22 characters and a NUL
	PARB 0		; just the name
	PI FNDO
	CI 0
	BNZ REDONE
	PI FNEOF	; 7Fh 7Fh: the end of the folder
	BZ REDONE
	AT 0,2
	PRINT FNREPLY	; a folder's name ends in /
REDONE:	JMP NEXT
ROOT:	DB "/",0
```

*In the rig: *

#### FUJI_GET_DIRECTORY_POSITION (E5h)

Device `70h`, NPARAM 0. Where the open folder has got to.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 2 | the next entry's number, low byte first |

Fails: NAK when no folder is open.

*Example*

```asm
; FUJI_GET_DIRECTORY_POSITION: after one READ_DIR_ENTRY, it is 1.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	REQ DEV_FUJI,FUJI_READ_DIR_ENTRY,2
	PARB 23
	PARB 0
	PI FNDO
	REQ DEV_FUJI,FUJI_GET_DIRECTORY_POSITION,0
	PI FNDO
	CI 0
	BNZ GPDONE
	AT 0,2
	DCI FNREPLY
	LM		; the low byte
	LR 0,A
	PI PRDEC
GPDONE:	JMP NEXT
ROOT:	DB "/",0
```

*In the rig: *

#### FUJI_SET_DIRECTORY_POSITION (E4h)

Device `70h`, NPARAM 1. Go to an entry of the open folder.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | position | the entry, counting from 0, low byte first (0 to the count less 1) |

Reply: an ACK, with no data.

Fails: NAK when no folder is open, or past its end.

> **On the Channel F:** A folder just opened is already at 0: on an empty folder, seeking 0 NAKs. Seek once a page, not once a row.

*Example*

```asm
; FUJI_SET_DIRECTORY_POSITION: skip to the second entry (number
; 1), as a page of a long folder does; then read it.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	REQ DEV_FUJI,FUJI_SET_DIRECTORY_POSITION,1
	PARW 1		; entry 1, counting from 0
	PI FNDO
	CI 0
	BNZ SPDONE
	REQ DEV_FUJI,FUJI_READ_DIR_ENTRY,2
	PARB 23
	PARB 0
	PI FNDO
	AT 0,2
	PRINT FNREPLY
SPDONE:	JMP NEXT
ROOT:	DB "/",0
```

*In the rig: *

#### FUJI_CLOSE_DIRECTORY (F5h)

Device `70h`, NPARAM 0. Close the open folder.

Parameters: none.

Reply: an ACK, with no data.

> **On the Channel F:** ACKed even when no folder is open.

*Example*

```asm
; FUJI_CLOSE_DIRECTORY: open the SD card's top folder, and close
; it.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	REQ DEV_FUJI,FUJI_CLOSE_DIRECTORY,0
	PI FNDO
	JMP NEXT
ROOT:	DB "/",0
```

*In the rig: *

### Device slots, mounting and booting

#### FUJI_READ_DEVICE_SLOTS (F2h)

Device `70h`, NPARAM 0. What the eight device slots hold.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | slot 0: its host slot (FFh: none) |
| 1 | 1 | slot 0: mode, 1 read or 2 write, plus 40h when mounted |
| 2 | 36 | slot 0: the file's name, without its folder, NUL-padded |
| 38 | 38 | slot 1, laid out the same |
| ... | 38 | and so on to slot 7, at 266 |

> **On the Channel F:** Eight slots of 38 bytes: 304 in all, inside the 1K reply window.

*Example*

```asm
; FUJI_READ_DEVICE_SLOTS: set device slot 0, then read the table
; back and draw slot 0's file name.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0		; device slot 0
	PARB 0		; host slot 0
	PARB 1		; read
	PAYS RDPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_READ_DEVICE_SLOTS,0
	PI FNDO
	CI 0
	BNZ RDDONE
	AT 0,2
	PRINT FNREPLY+2	; slot 0's name
RDDONE:	JMP NEXT
RDPATH:	DB "/docs/readme.txt",0
```

*In the rig: *

#### FUJI_WRITE_DEVICE_SLOTS (F1h)

Device `70h`, NPARAM 0. Set all eight device slots.

Parameters: none.

Data after the parameters, 304 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | 38 | slot 0: host, mode, name, as READ_DEVICE_SLOTS |
| ... | 38 | and so on to slot 7, at 266 |

Reply: an ACK, with no data.

Fails: NAK when the payload is not exactly 304 bytes.

> **On the Channel F:** Sets each slot's host slot and mode. The names in the table are not used: a slot keeps its file (see Findings), so put a file in a slot with SET_DEVICE_FULLPATH. 304 bytes fit the cart's 320-byte TX buffer. The FujiNet saves the table.

*Example*

```asm
; FUJI_WRITE_DEVICE_SLOTS: device slot 1 holds /hello.txt, to
; read; make it read and write. The table goes whole: the rest
; goes back as READ_DEVICE_SLOTS gave it.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 1		; device slot 1
	PARB 0		; host slot 0
	PARB 1		; read
	PAYS WDPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_READ_DEVICE_SLOTS,0
	PI FNDO
	REQ DEV_FUJI,FUJI_WRITE_DEVICE_SLOTS,0
	DCI FNREPLY	; slot 0, as it was
	XDC
	LI 38
	LR 0,A
	PI FNTXN
	CLR
	LR 0,A
	PI FNTXB	; slot 1: host slot 0
	LIS 2
	LR 0,A
	PI FNTXB	; slot 1: mode 2, read and write
	DCI FNREPLY+40	; slot 1's name, and slots 2-7
	XDC
	LI 200		; 264 bytes: in two runs,
	LR 0,A		; as FNTXN sends 256 at most
	PI FNTXN
	LI 64
	LR 0,A
	PI FNTXN	; DC1 kept its place
	PI FNDO
	JMP NEXT
WDPATH:	DB "/hello.txt",0
```

*In the rig: *

#### FUJI_SET_DEVICE_FULLPATH (E2h)

Device `70h`, NPARAM 3. Put a file in a device slot.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | device slot | which of the eight device slots, counting from 0 (0-7) |
| 2 | 1 | host slot | which of the eight host slots, counting from 0 (0-7) |
| 3 | 1 | mode | 1 to read, 2 to read and write (1, 2) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the file's path on the host, NUL-terminated |

Reply: an ACK, with no data.

Fails: NAK when either slot is out of range.

> **On the Channel F:** On the Channel F, device slot 0 is the cartridge: a ROM image put there and mounted goes to the cart. An empty path empties the slot. The FujiNet saves it.

*Example*

```asm
; FUJI_SET_DEVICE_FULLPATH: device slot 0 is the file /hello.bin
; on host slot 0, to read. MOUNT_IMAGE then mounts it.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0		; device slot 0
	PARB 0		; host slot 0
	PARB 1		; read
	PAYS SFPATH,256
	PI FNDO
	JMP NEXT
SFPATH:	DB "/hello.bin",0
```

*In the rig: *

#### FUJI_GET_DEVICE_FULLPATH (DAh)

Device `70h`, NPARAM 1. The file in a device slot.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | device slot | which of the eight device slots, counting from 0 (0-7) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 256 | the path, NUL-padded |

Fails: NAK when the slot is out of range.

*Example*

```asm
; FUJI_GET_DEVICE_FULLPATH: set device slot 0, then read it back.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0
	PARB 0
	PARB 1
	PAYS GFPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_GET_DEVICE_FULLPATH,1
	PARB 0		; device slot 0
	PI FNDO
	AT 0,2
	PRINT FNREPLY
	JMP NEXT
GFPATH:	DB "/hello.bin",0
```

*In the rig: *

#### FUJI_MOUNT_IMAGE (F8h)

Device `70h`, NPARAM 2. Mount the file in a device slot.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | device slot | which of the eight device slots, counting from 0 (0-7) |
| 2 | 1 | mode | 1 to read, 2 to read and write (1, 2) |

Reply: an ACK, with no data.

Fails: NAK when the slot is out of range, its host not mounted, or the file cannot be opened or is not a disk or ROM it knows.

> **On the Channel F:** A Channel F image (a name ending .bin or .chf that starts with 55h) on device slot 0 is streamed to the cart before the ACK: watch $FC06 (1 while it comes, 2 ready, 80h failed) and $FC07 (per cent). The cart allows 60 seconds for it. Chapter 13 boots it.

*Example*

```asm
; FUJI_MOUNT_IMAGE: mount device slot 0's file. A Channel F image
; goes to the cart, which says how it went at $FC06.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0
	PARB 0
	PARB 1
	PAYS MIPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2
	PARB 0		; device slot 0
	PARB 1		; read
	PI FNDO
	AT 0,2
	PRINT MISTATE
	DCI FNBSTAT
	LM		; 2: the image is all on the cart
	LR 0,A
	PI PRHEX
	JMP NEXT
MIPATH:	DB "/hello.bin",0
MISTATE: DB "BOOT STATE ",0
```

*In the rig: *

#### FUJI_UNMOUNT_IMAGE (E9h)

Device `70h`, NPARAM 1. Empty a device slot's drive.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | device slot | which of the eight device slots, counting from 0 (0-7) |

Reply: an ACK, with no data.

Fails: NAK when the slot is out of range.

> **On the Channel F:** ACKed for an empty slot too. The FujiNet saves the change.

*Example*

```asm
; FUJI_UNMOUNT_IMAGE: unmount device slot 1 and forget its file.
	REQ DEV_FUJI,FUJI_UNMOUNT_IMAGE,1
	PARB 1		; device slot 1
	PI FNDO
```

*In the rig: *

#### FUJI_MOUNT_ALL (D7h)

Device `70h`, NPARAM 0. Mount every device slot's file.

Parameters: none.

Reply: an ACK, with no data.

Fails: NAK when a slot's file cannot be mounted.

> **On the Channel F:** Each slot's host is mounted first. Slot 0's file goes to the cart as MOUNT_IMAGE's would, but the cart allows MOUNT_ALL only 5 seconds, not MOUNT_IMAGE's 60: mount a cartridge image with MOUNT_IMAGE.

*Example*

```asm
; FUJI_MOUNT_ALL: mount whatever the device slots hold.
	REQ DEV_FUJI,FUJI_MOUNT_ALL,0
	PI FNDO
```

*In the rig: *

#### FUJI_SET_BOOT_MODE (D6h)

Device `70h`, NPARAM 1. Choose what the FujiNet boots.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | 0 CONFIG's disk, 1 mount-and-boot, 2 the lobby, 3 a HiSIO boot disk (0-3) |

Reply: an ACK, with no data.

> **On the Channel F:** For computers that boot a disk from the FujiNet. The Channel F's CONFIG is in the cart and needs none of this; the FujiNet ACKs whatever it makes of it.

*Example*

```asm
; FUJI_SET_BOOT_MODE: boot mode 0, CONFIG.
	REQ DEV_FUJI,FUJI_SET_BOOT_MODE,1
	PARB 0
	PI FNDO
```

*In the rig: *

#### FUJI_CONFIG_BOOT (D9h)

Device `70h`, NPARAM 1. Keep or drop CONFIG's boot disk.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | keep | 0: unmount device slot 0 if it holds no host's file; 1: nothing (0, 1) |

Reply: an ACK, with no data.

> **On the Channel F:** For computers that boot CONFIG from the FujiNet. The Channel F's CONFIG never sends it: its CONFIG is in the cart.

*Example*

```asm
; FUJI_CONFIG_BOOT: 0 drops CONFIG's boot disk from device slot 0.
	REQ DEV_FUJI,FUJI_CONFIG_BOOT,1
	PARB 0
	PI FNDO
```

*In the rig: *

#### FUJI_NEW_DISK (E7h)

Device `70h`, NPARAM 0. Make a blank disk image.

Parameters: none.

Data after the parameters, 262 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | 2 | sectors, low byte first |
| 2 | 2 | bytes a sector, low byte first |
| 4 | 1 | host slot |
| 5 | 1 | device slot |
| 6 | 256 | the file's path, NUL-padded |

Reply: an ACK, with no data.

Fails: NAK when the payload is not 262 bytes (or 263, the MSX form), a slot is out of range, the name is empty, or the file exists.

> **On the Channel F:** The device slot is set to the new file, to write; MOUNT_IMAGE mounts it. A name ending .imd makes an IMD image, anything else a raw one. The 263-byte form (host, device, type, 4-byte count of 512-byte blocks, name) makes a formatted MSX disk.

*Example*

```asm
; FUJI_NEW_DISK: a blank disk of 720 sectors of 128 bytes,
; /blank.img on the SD card, for device slot 1.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0
	DCI NDHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; the six bytes before the name
	PAYS NDNAME,256
	PI FNDO
	JMP NEXT
NDHEAD:	DB 0D0H,002H	; 720 sectors, low byte first
	DB 080H,000H	; of 128 bytes
	DB 0,1		; host slot 0, device slot 1
NDNAME:	DB "/blank.img",0
```

*In the rig: *

#### FUJI_COPY_FILE (D8h)

Device `70h`, NPARAM 2. Copy a file from one host to another.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | from | the host slot copied from, counting from 1 (1-8) |
| 2 | 1 | to | the host slot copied to, counting from 1 (1-8) |

Data after the parameters, up to 316 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | source path, a |, the destination path; a destination ending / gets the source's name |

Reply: an ACK, with no data.

Fails: NAK when a slot is 0 or out of range, there is no |, or either file cannot be opened.

> **On the Channel F:** Counts host slots from 1, unlike every other command. Send the spec at its own length: padding NULs would end up in the destination's name. Two paths and the | must fit 316 bytes. The cart waits up to 60 seconds.

*Example*

```asm
; FUJI_COPY_FILE: copy /hello.txt from the SD card (host slot 1,
; counting from 1) to /docs/ on the TNFS host (slot 2).
	REQ DEV_FUJI,FUJI_COPY_FILE,2
	PARB 1		; from host slot 1: SD
	PARB 2		; to host slot 2
	DCI CFSPEC
	XDC
	PI FNTXS	; exactly its length, no NUL
	PI FNDO		; the ACK comes when it is copied
	JMP NEXT
CFSPEC:	DB "/hello.txt|/docs/",0
```

*In the rig: *

### App keys

#### FUJI_OPEN_APPKEY (DCh)

Device `70h`, NPARAM 0. Choose an app key to read or write.

Parameters: none.

Data after the parameters, 6 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | 2 | creator, low byte first: not 0 |
| 2 | 1 | app |
| 3 | 1 | key |
| 4 | 1 | mode: 0 read, 1 write, 2 read (up to 256) |
| 5 | 1 | 0 |

Reply: an ACK, with no data.

Fails: NAK when the payload is not 6 bytes, the creator is 0, or there is no SD card.

> **On the Channel F:** Six bytes of payload, no parameters. The key is the file /FujiNet/<creator><app><key>.key on the FujiNet's SD card, in hex: creator CF76h, app 1, key 1 is cf760101.key.

*Example*

```asm
; FUJI_OPEN_APPKEY: app key CF76h/1/1, to write.

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; creator, app, key, mode
	PI FNDO
	JMP NEXT

AKWR:	DB 076H,0CFH	; creator CF76h, low byte first
	DB 1,1		; app 1, key 1
	DB 1,0		; mode 1, write; and a 0
AKRD:	DB 076H,0CFH,1,1	; the same key
	DB 0,0		; mode 0, read
AKDATA:	DB "HI 1976",0
```

*In the rig: *

#### FUJI_WRITE_APPKEY (DEh)

Device `70h`, NPARAM 0. Save an app key.

Parameters: none.

Data after the parameters, up to 64 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the key's bytes; more than 64 are cut |

Reply: an ACK, with no data.

Fails: NAK when no key is open to write, or there is no SD card.

> **On the Channel F:** Open the key to write first, every time: writing closes it. The key is the file /FujiNet/<creator><app><key>.key on the FujiNet's SD card, in hex: creator CF76h, app 1, key 1 is cf760101.key.

*Example*

```asm
; FUJI_WRITE_APPKEY: save HI 1976 as app key CF76h/1/1.

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; creator, app, key, mode
	PI FNDO

	REQ DEV_FUJI,FUJI_WRITE_APPKEY,0
	DCI AKDATA
	XDC
	PI FNTXS	; the key's 7 bytes
	PI FNDO
	JMP NEXT

AKWR:	DB 076H,0CFH	; creator CF76h, low byte first
	DB 1,1		; app 1, key 1
	DB 1,0		; mode 1, write; and a 0
AKRD:	DB 076H,0CFH,1,1	; the same key
	DB 0,0		; mode 0, read
AKDATA:	DB "HI 1976",0
```

*In the rig: *

#### FUJI_READ_APPKEY (DDh)

Device `70h`, NPARAM 0. Read an app key.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 2 | the key's length, low byte first (0: none) |
| 2 | length | the key's bytes, up to 64 |

> **On the Channel F:** An empty reply (length 0) when the key does not exist or was not opened to read. The 2-byte length is RS-232's own: other FujiNets send just the bytes.

*Example*

```asm
; FUJI_READ_APPKEY: save HI 1976, open the key again to read, and
; draw what comes back after its 2-byte length.

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; creator, app, key, mode
	PI FNDO

	REQ DEV_FUJI,FUJI_WRITE_APPKEY,0
	DCI AKDATA
	XDC
	PI FNTXS	; the key's 7 bytes
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKRD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PI FNDO

	REQ DEV_FUJI,FUJI_READ_APPKEY,0
	PI FNDO
	AT 0,2
	PRINT FNREPLY+2
	JMP NEXT

AKWR:	DB 076H,0CFH	; creator CF76h, low byte first
	DB 1,1		; app 1, key 1
	DB 1,0		; mode 1, write; and a 0
AKRD:	DB 076H,0CFH,1,1	; the same key
	DB 0,0		; mode 0, read
AKDATA:	DB "HI 1976",0
```

*In the rig: *

#### FUJI_CLOSE_APPKEY (DBh)

Device `70h`, NPARAM 0. Forget the open app key.

Parameters: none.

Reply: an ACK, with no data.

> **On the Channel F:** READ and WRITE close the file themselves; this forgets the key.

*Example*

```asm
; FUJI_CLOSE_APPKEY: open a key, then close it unused.

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; creator, app, key, mode
	PI FNDO

	REQ DEV_FUJI,FUJI_CLOSE_APPKEY,0
	PI FNDO
	JMP NEXT

AKWR:	DB 076H,0CFH	; creator CF76h, low byte first
	DB 1,1		; app 1, key 1
	DB 1,0		; mode 1, write; and a 0
AKRD:	DB 076H,0CFH,1,1	; the same key
	DB 0,0		; mode 0, read
AKDATA:	DB "HI 1976",0
```

*In the rig: *

### Random numbers

#### FUJI_RANDOM_NUMBER (D3h)

Device `70h`, NPARAM 0. A random number.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | a 32-bit random number, low byte first |

> **On the Channel F:** From the ESP32's hardware generator: better than any the F8 can make.

*Example*

```asm
; FUJI_RANDOM_NUMBER: four random bytes, drawn in hex.
	REQ DEV_FUJI,FUJI_RANDOM_NUMBER,0
	PI FNDO
	AT 0,2
	DCI FNREPLY+3	; the high byte first
	LM
	LR 0,A
	PI PRHEX
	DCI FNREPLY+2
	LM
	LR 0,A
	PI PRHEX
```

*In the rig: *

#### FUJI_GENERATE_GUID (BBh)

Device `70h`, NPARAM 0. A new random GUID.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 37 | a version 4 GUID, 8-4-4-4-12 lower-case hex digits and hyphens, and a NUL |

*Example*

```asm
; FUJI_GENERATE_GUID: 36 characters, two rows: copy the first 18
; into RAM with a NUL after them, then draw the rest from the
; reply.
	REQ DEV_FUJI,FUJI_GENERATE_GUID,0
	PI FNDO
	DCI FNREPLY
	XDC
	DCI BUF
	LI 18
	LR 0,A
	PI MOVE		; DC0 is left at BUF+18
	CLR
	ST		; end the copy
	AT 0,2
	PRINT BUF
	AT 0,3
	PRINT FNREPLY+18
```

*In the rig: *

### Base64

#### FUJI_BASE64_ENCODE_INPUT (D0h)

Device `70h`, NPARAM 1. Add bytes to be Base64-encoded.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many bytes of payload follow (1-65535 (on the Channel F, up to 318)) |

Data after the parameters, length bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | length | the bytes |

Reply: an ACK, with no data.

Fails: NAK when the length is 0.

> **On the Channel F:** The FujiNet keeps one Base64 buffer for both directions: INPUT adds to it, COMPUTE turns it over, OUTPUT takes from its front. Empty it by reading all of it. The length must match what follows; the cart's TX buffer holds 320 bytes, 2 of them this parameter's, so send long data in pieces.

*Example*

```asm
; FUJI_BASE64_ENCODE_INPUT: hand over FUJINET to be encoded.

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_INPUT,1
	PARW 7		; seven bytes
	DCI B64TXT
	XDC
	PI FNTXS	; FUJINET, no NUL
	PI FNDO
	JMP NEXT
B64TXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_BASE64_ENCODE_COMPUTE (CFh)

Device `70h`, NPARAM 0. Encode what was handed over.

Parameters: none.

Reply: an ACK, with no data.

> **On the Channel F:** The buffer now holds the encoding. Answered before the work is done.

*Example*

```asm
; FUJI_BASE64_ENCODE_COMPUTE: encode FUJINET.

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_INPUT,1
	PARW 7		; seven bytes
	DCI B64TXT
	XDC
	PI FNTXS	; FUJINET, no NUL
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_COMPUTE,0
	PI FNDO
	JMP NEXT
B64TXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_BASE64_ENCODE_LENGTH (CEh)

Device `70h`, NPARAM 0. How long the encoding is.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | the buffer's length, low byte first |

> **On the Channel F:** 13, not 12: the encoding ends with an LF, and has one after every 72 characters.

*Example*

```asm
; FUJI_BASE64_ENCODE_LENGTH: FUJINET encodes to 12 characters and
; an LF: 13.

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_INPUT,1
	PARW 7		; seven bytes
	DCI B64TXT
	XDC
	PI FNTXS	; FUJINET, no NUL
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_COMPUTE,0
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_LENGTH,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM		; the low byte of four
	LR 0,A
	PI PRDEC
	JMP NEXT
B64TXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_BASE64_ENCODE_OUTPUT (CDh)

Device `70h`, NPARAM 1. Take encoded characters.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many characters to take (1 to ENCODE_LENGTH's count) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | length | the characters, removed from the buffer |

Fails: NAK when the length is 0 or more than the buffer holds.

> **On the Channel F:** The text ends with an LF, and has one every 72 characters: DSTR draws an LF as ?. A reply over 1K is cut: take at most 1024 at a time.

*Example*

```asm
; FUJI_BASE64_ENCODE_OUTPUT: encode FUJINET and draw the result.

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_INPUT,1
	PARW 7		; seven bytes
	DCI B64TXT
	XDC
	PI FNTXS	; FUJINET, no NUL
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_COMPUTE,0
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_ENCODE_OUTPUT,1
	PARW 13		; all of it, its LF too
	PI FNDO
	DCI FNREPLY	; the 12 characters, without
	XDC		; the LF, into RAM to draw
	DCI BUF
	LI 12
	LR 0,A
	PI MOVE
	CLR
	ST		; and a NUL
	AT 0,2
	PRINT BUF
	JMP NEXT
B64TXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_BASE64_DECODE_INPUT (CCh)

Device `70h`, NPARAM 1. Add Base64 text to be decoded.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many bytes of payload follow (1-65535 (on the Channel F, up to 318)) |

Data after the parameters, length bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | length | Base64 text |

Reply: an ACK, with no data.

Fails: NAK when the length is 0.

> **On the Channel F:** The FujiNet keeps one Base64 buffer for both directions: INPUT adds to it, COMPUTE turns it over, OUTPUT takes from its front. Empty it by reading all of it.

*Example*

```asm
; FUJI_BASE64_DECODE_INPUT: hand over RlVKSU5FVA== to be decoded.

	REQ DEV_FUJI,FUJI_BASE64_DECODE_INPUT,1
	PARW 12
	DCI B64ENC
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
B64ENC:	DB "RlVKSU5FVA==",0
```

*In the rig: *

#### FUJI_BASE64_DECODE_COMPUTE (CBh)

Device `70h`, NPARAM 0. Decode what was handed over.

Parameters: none.

Reply: an ACK, with no data.

Fails: NAK when the text is not Base64.

*Example*

```asm
; FUJI_BASE64_DECODE_COMPUTE: decode RlVKSU5FVA==.

	REQ DEV_FUJI,FUJI_BASE64_DECODE_INPUT,1
	PARW 12
	DCI B64ENC
	XDC
	PI FNTXS
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_DECODE_COMPUTE,0
	PI FNDO
	JMP NEXT
B64ENC:	DB "RlVKSU5FVA==",0
```

*In the rig: *

#### FUJI_BASE64_DECODE_LENGTH (CAh)

Device `70h`, NPARAM 0. How long the decoded bytes are.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | the buffer's length, low byte first |

*Example*

```asm
; FUJI_BASE64_DECODE_LENGTH: RlVKSU5FVA== decodes to 7 bytes.

	REQ DEV_FUJI,FUJI_BASE64_DECODE_INPUT,1
	PARW 12
	DCI B64ENC
	XDC
	PI FNTXS
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_DECODE_COMPUTE,0
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_DECODE_LENGTH,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
	JMP NEXT
B64ENC:	DB "RlVKSU5FVA==",0
```

*In the rig: *

#### FUJI_BASE64_DECODE_OUTPUT (C9h)

Device `70h`, NPARAM 1. Take decoded bytes.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many bytes to take (1 to DECODE_LENGTH's count) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | length | the bytes, removed from the buffer |

Fails: NAK when the length is 0 or more than the buffer holds.

> **On the Channel F:** The cart fills the reply window past the reply with zeros, so a text reply can be drawn as it stands.

*Example*

```asm
; FUJI_BASE64_DECODE_OUTPUT: decode RlVKSU5FVA== and draw it.

	REQ DEV_FUJI,FUJI_BASE64_DECODE_INPUT,1
	PARW 12
	DCI B64ENC
	XDC
	PI FNTXS
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_DECODE_COMPUTE,0
	PI FNDO

	REQ DEV_FUJI,FUJI_BASE64_DECODE_OUTPUT,1
	PARW 7
	PI FNDO
	AT 0,2
	PRINT FNREPLY	; zeros follow a reply: no NUL needed
	JMP NEXT
B64ENC:	DB "RlVKSU5FVA==",0
```

*In the rig: *

### Hashes

#### FUJI_HASH_INPUT (C8h)

Device `70h`, NPARAM 1. Add bytes to be hashed.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many bytes of payload follow (1-65535 (on the Channel F, up to 318)) |

Data after the parameters, length bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | length | the bytes |

Reply: an ACK, with no data.

Fails: NAK when the length is 0.

> **On the Channel F:** Input adds up until COMPUTE (which then clears it) or HASH_CLEAR.

*Example*

```asm
; FUJI_HASH_INPUT: hand over FUJINET to be hashed.

	REQ DEV_FUJI,FUJI_HASH_INPUT,1
	PARW 7
	DCI HTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO
	JMP NEXT
HTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_HASH_COMPUTE (C7h)

Device `70h`, NPARAM 1. Hash the input, then clear it.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | algorithm | 0 MD5, 1 SHA-1, 2 SHA-256, 3 SHA-512, 4 SHA-224, 5 SHA-384 (0-5) |

Reply: an ACK, with no data.

> **On the Channel F:** The digest waits for HASH_OUTPUT; the input is cleared.

*Example*

```asm
; FUJI_HASH_COMPUTE: SHA-1 of FUJINET.

	REQ DEV_FUJI,FUJI_HASH_INPUT,1
	PARW 7
	DCI HTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_HASH_COMPUTE,1
	PARB 1		; 1: SHA-1
	PI FNDO
	JMP NEXT
HTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_HASH_COMPUTE_NO_CLEAR (C3h)

Device `70h`, NPARAM 1. Hash the input, and keep it.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | algorithm | 0 MD5, 1 SHA-1, 2 SHA-256, 3 SHA-512, 4 SHA-224, 5 SHA-384 (0-5) |

Reply: an ACK, with no data.

*Example*

```asm
; FUJI_HASH_COMPUTE_NO_CLEAR: SHA-1 of FUJINET, keeping FUJINET to
; add to or hash another way.

	REQ DEV_FUJI,FUJI_HASH_INPUT,1
	PARW 7
	DCI HTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_HASH_COMPUTE_NO_CLEAR,1
	PARB 1		; SHA-1
	PI FNDO
	JMP NEXT
HTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_HASH_LENGTH (C6h)

Device `70h`, NPARAM 1. How long the digest is.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | form | 1: hex digits as text; anything else: the bytes (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | the digest's length in that form |

*Example*

```asm
; FUJI_HASH_LENGTH: a SHA-1 digest is 40 hex digits as text.

	REQ DEV_FUJI,FUJI_HASH_INPUT,1
	PARW 7
	DCI HTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_HASH_COMPUTE,1
	PARB 1		; 1: SHA-1
	PI FNDO

	REQ DEV_FUJI,FUJI_HASH_LENGTH,1
	PARB 1		; as hex text
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
	JMP NEXT
HTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_HASH_OUTPUT (C5h)

Device `70h`, NPARAM 1. The digest.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | form | 1: hex digits as text; anything else: the bytes (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the digest: n bytes, or 2n hex digits (lower case) with no NUL |

*Example*

```asm
; FUJI_HASH_OUTPUT: SHA-1 of FUJINET as 40 hex digits, two rows:
; copy the first 20 to RAM with a NUL, then draw the rest.

	REQ DEV_FUJI,FUJI_HASH_INPUT,1
	PARW 7
	DCI HTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_HASH_COMPUTE,1
	PARB 1		; 1: SHA-1
	PI FNDO

	REQ DEV_FUJI,FUJI_HASH_OUTPUT,1
	PARB 1		; as hex text
	PI FNDO
	DCI FNREPLY
	XDC
	DCI BUF
	LI 20
	LR 0,A
	PI MOVE
	CLR
	ST
	AT 0,2
	PRINT BUF
	AT 0,3
	PRINT FNREPLY+20
	JMP NEXT
HTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_HASH_CLEAR (C2h)

Device `70h`, NPARAM 0. Throw away the hash input.

Parameters: none.

Reply: an ACK, with no data.

*Example*

```asm
; FUJI_HASH_CLEAR: start a new hash.
	REQ DEV_FUJI,FUJI_HASH_CLEAR,0
	PI FNDO
```

*In the rig: *

### QR codes

#### FUJI_QRCODE_INPUT (BCh)

Device `70h`, NPARAM 1. Add text for a QR code.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many bytes of payload follow (1-65535 (on the Channel F, up to 318)) |

Data after the parameters, length bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | length | the text |

Reply: an ACK, with no data.

Fails: NAK when the length is 0.

> **On the Channel F:** Input adds up until ENCODE, which clears it.

*Example*

```asm
; FUJI_QRCODE_INPUT: hand over FUJINET for a QR code.

	REQ DEV_FUJI,FUJI_QRCODE_INPUT,1
	PARW 7
	DCI QTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO
	JMP NEXT
QTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_QRCODE_ENCODE (BDh)

Device `70h`, NPARAM 3. Make the QR code.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | version | the code's size: version n is 4n+17 squares a side (1-40) |
| 2 | 1 | correction | 0 L, 1 M, 2 Q, 3 H (0-3) |
| 3 | 1 | shorten | 1: shorten a URL with the FujiNet's own service first (0, 1) |

Reply: an ACK, with no data.

Fails: NAK when the text does not fit the version; all three parameters must be sent: fujinet-pc stops with fewer.

> **On the Channel F:** The code is kept, one byte a square (form 0), for LENGTH and OUTPUT.

*Example*

```asm
; FUJI_QRCODE_ENCODE: FUJINET as a version 1 code, 21 x 21.

	REQ DEV_FUJI,FUJI_QRCODE_INPUT,1
	PARW 7
	DCI QTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_ENCODE,3
	PARB 1		; version 1: 21 x 21
	PARB 0		; error correction L
	PARB 0		; no URL shortening
	PI FNDO
	JMP NEXT
QTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_QRCODE_LENGTH (BEh)

Device `70h`, NPARAM 1. How long the QR code is, in a form.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | form | 0 a byte a square, 1 ANSI text, 2 bitmap rows, 3 SVG, 4 ATASCII, 5 PETSCII (0-5) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | the length in that form, low byte first |

> **On the Channel F:** Asking for a new form redraws the code in it; OUTPUT then sends that. The bitmap (form 2) is a byte giving the side, then each row in ceil(side/8) bytes, the leftmost square in bit 7, 1 dark.

*Example*

```asm
; FUJI_QRCODE_LENGTH: version 1 as a bitmap: its size, then 21
; rows of 3 bytes: 64.

	REQ DEV_FUJI,FUJI_QRCODE_INPUT,1
	PARW 7
	DCI QTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_ENCODE,3
	PARB 1		; version 1: 21 x 21
	PARB 0		; error correction L
	PARB 0		; no URL shortening
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_LENGTH,1
	PARB 2		; 2: a bitmap, eight squares a byte
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
	JMP NEXT
QTXT:	DB "FUJINET",0
```

*In the rig: *

#### FUJI_QRCODE_OUTPUT (BFh)

Device `70h`, NPARAM 1. Take the QR code.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | length | how many bytes to take (1 to LENGTH's count) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | length | the code in the form LENGTH chose, removed as it is sent |

Fails: NAK when the length is 0 or more than is left.

*Example*

```asm
; FUJI_QRCODE_OUTPUT: the bitmap's side, then its top row's first
; byte, in hex.

	REQ DEV_FUJI,FUJI_QRCODE_INPUT,1
	PARW 7
	DCI QTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_ENCODE,3
	PARB 1		; version 1: 21 x 21
	PARB 0		; error correction L
	PARB 0		; no URL shortening
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_LENGTH,1
	PARB 2
	PI FNDO
	REQ DEV_FUJI,FUJI_QRCODE_OUTPUT,1
	PARW 64		; all of it: 1 + 21 rows of 3
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM		; 15h: 21 squares a side
	LR 0,A
	PI PRHEX
	AT 0,3
	DCI FNREPLY+1
	LM		; FEh: seven dark, one light
	LR 0,A
	PI PRHEX
	JMP NEXT
QTXT:	DB "FUJINET",0
```

*In the rig: *

## The Network, Devices $71 to $78

Each of the eight network devices, N1: to N8: at $71 to $78, is one connection, opened to a URL: a TCP or UDP socket, a web page, a file on a TNFS, FTP or SMB server. A program opens one, reads and writes it, asks its status, and closes it. The examples use N1:, $71.

### Opening, reading, writing

#### NET_OPEN (4Fh)

Device `71h-78h`, NPARAM 2. Open a network channel.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | 4 read; 8 write; 12 read and write; 6 a folder; for HTTP, 4 GET, 5 DELETE, 8 PUT, 9 DELETE with headers, 12 GET with headers, 13 POST, 14 PUT with headers (4-14) |
| 2 | 1 | translation | 0 none; 1 CR, 2 LF, 3 CR LF end of line; 4 PETSCII (0-4) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the devicespec, N: and a URL, ended by a NUL (or CR LF) |

Reply: an ACK, with no data.

Fails: NAK when the devicespec is not a URL, its scheme is unknown, or the connection fails: NET_STATUS then says why.

> **On the Channel F:** The cart waits up to 90 seconds for an OPEN: the connection is made before the ACK. Schemes include TCP, UDP, HTTP, HTTPS, TNFS, FTP, SMB, NFS, SSH, TELNET, WS and SD.

*Example*

```asm
; NET_OPEN: open a web page on N1: to read.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	CI 0
	BNZ NODONE
	AT 0,2
	PRINT NOOK
NODONE:	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
NOOK:	DB "OPEN",0
```

*In the rig: *

#### NET_STATUS (53h)

Device `71h-78h`, NPARAM 0. What a network channel has waiting.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 2 | bytes waiting, low byte first (at most 65535) |
| 2 | 1 | 1 while connected; an HTTP request already answered reads 0 |
| 3 | 1 | the error: 1 all well, 136 end of file, else why (see the notes) |

> **On the Channel F:** Error codes: 1 success, 136 end of file, 138 timeout, 144 general, 165 bad devicespec, 170 not found, 200 refused, 201 unreachable, 207 not connected, 213 JSON would not parse.

*Example*

```asm
; NET_STATUS: how many bytes the page has, and whether all is
; well.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	CI 0
	BNZ NSDONE
	AT 0,2
	DCI FNREPLY
	LM		; bytes waiting, low byte
	LR 0,A
	PI PRDEC
	PRINT NSWAIT
NSDONE:	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
NSWAIT:	DB " BYTES WAITING",0
```

*In the rig: *

#### NET_READ (52h)

Device `71h-78h`, NPARAM 1. Read from a network channel.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | count | how many bytes to read (1-65535 (on the Channel F, up to 1024)) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | n | up to count bytes |

Fails: NAK when count is 0, nothing is open, or the stream has ended.

> **On the Channel F:** Ask NET_STATUS how many bytes are waiting and read no more: the reply window is 1K. HTTP sends its request on the first STATUS or READ, so the first may take seconds; the cart allows 90.

*Example*

```asm
; NET_READ: open a page, ask how much there is, and read it.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	REQ DEV_N1,NET_READ,1
	PARW 18		; HELLO FROM THE WEB, not its LF
	PI FNDO
	CI 0
	BNZ NRDONE
	AT 0,2
	PRINT FNREPLY
NRDONE:	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
```

*In the rig: *

#### NET_WRITE (57h)

Device `71h-78h`, NPARAM 1. Write to a network channel.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | count | how many bytes follow (0-65535 (on the Channel F, up to 318)) |

Data after the parameters, count bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | count | the bytes |

Reply: an ACK, with no data.

Fails: NAK when nothing is open or the write fails; count 0 ACKs if a channel is open.

> **On the Channel F:** The TX buffer is 320 bytes, 2 of them this parameter's: send more in pieces.

*Example*

```asm
; NET_WRITE: send a line to the rig's TCP server.

	REQ DEV_N1,NET_OPEN,2
	PARB 12		; read and write
	PARB 0
	PAYS CURL,256
	PI FNDO

	REQ DEV_N1,NET_WRITE,1
	PARW 7		; HELLO, CR, LF
	DCI NWLINE
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
CURL:	DB "N:TCP://127.0.0.1:7000/",0
NWLINE:	DB "HELLO",0DH,0AH,0
```

*In the rig: *

#### NET_CLOSE (43h)

Device `71h-78h`, NPARAM 0. Close a network channel.

Parameters: none.

Reply: an ACK, with no data.

Fails: NAK when the close fails (a write that cannot be committed): the channel keeps failing until the next OPEN.

> **On the Channel F:** Closing a write channel commits it (an HTTP PUT or POST is sent here), so the cart allows 90 seconds.

*Example*

```asm
; NET_CLOSE: open a page, and close it.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	REQ DEV_N1,NET_CLOSE,0
	PI FNDO
	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
```

*In the rig: *

### JSON and XML

#### NET_SET_PARSER (FCh)

Device `71h-78h`, NPARAM 1. Choose how a channel is parsed.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | parser | 0 none, 1 JSON, 2 HTML, 3 XML, 4 an image made a screen (0-4) |

Reply: an ACK, with no data.

Fails: NAK for an unknown parser.

> **On the Channel F:** Two parameters, 0 then the parser, are also understood. After a QUERY, a new parser parses that value.

*Example*

```asm
; NET_SET_PARSER: read N1: as JSON.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS JURL,256
	PI FNDO

	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1		; 1: JSON
	PI FNDO
	JMP NEXT
JURL:	DB "N:HTTP://127.0.0.1:8080/data.json",0
```

*In the rig: *

#### NET_PARSE (50h)

Device `71h-78h`, NPARAM 0. Parse what a channel has read.

Parameters: none.

Reply: an ACK, with no data.

Fails: NAK when nothing is open, or the document will not parse (NET_STATUS: 213).

> **On the Channel F:** Choose the parser with NET_SET_PARSER first. Send NET_STATUS before PARSE: the first STATUS fetches an HTTP document and the cart allows it 90 seconds, while PARSE gets 5; a PARSE that has to fetch a slow page first times out.

*Example*

```asm
; NET_PARSE: read a JSON document so it can be queried.

	REQ DEV_N1,NET_OPEN,2
	PARB 4
	PARB 0
	PAYS JURL,256
	PI FNDO
	REQ DEV_N1,NET_STATUS,0	; fetch it: 90 seconds
	PI FNDO
	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1		; 1: the JSON parser
	PI FNDO
	REQ DEV_N1,NET_PARSE,0
	PI FNDO

	JMP NEXT
JURL:	DB "N:HTTP://127.0.0.1:8080/data.json",0
```

*In the rig: *

#### NET_QUERY (51h)

Device `71h-78h`, NPARAM 0. Pick a value out of the parsed document.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the query: for JSON a path such as /a/b/0; for XML and HTML, an XPath or CSS selector |

Reply: an ACK, with no data.

Fails: NAK when nothing is parsed or the query is bad.

> **On the Channel F:** Send the query at its exact length: on RS-232 the FujiNet keeps every byte, so padding NULs become part of it and nothing matches. Read the value with NET_STATUS and NET_READ.

*Example*

```asm
; NET_QUERY: the console's model from the JSON document, then
; read.

	REQ DEV_N1,NET_OPEN,2
	PARB 4
	PARB 0
	PAYS JURL,256
	PI FNDO
	REQ DEV_N1,NET_STATUS,0	; fetch it: 90 seconds
	PI FNDO
	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1		; 1: the JSON parser
	PI FNDO
	REQ DEV_N1,NET_PARSE,0
	PI FNDO

	REQ DEV_N1,NET_QUERY,0
	DCI NQPATH
	XDC
	PI FNTXS	; its exact length: no NULs
	PI FNDO
	CI 0
	BNZ NQDONE

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	REQ DEV_N1,NET_READ,1
	PARW 9		; Channel F
	PI FNDO
	AT 0,2
	PRINT FNREPLY
NQDONE:	JMP NEXT
JURL:	DB "N:HTTP://127.0.0.1:8080/data.json",0
NQPATH:	DB "/console/model",0
```

*In the rig: the subject is followed by STATUS and READ*

### Settings

#### NET_SET_PARAMETER (FBh)

Device `71h-78h`, NPARAM 2. A parser's query flags or line ending.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | what | 0: query flags; 1: the line ending after a value (0, 1) |
| 2 | 1 | value | flags (bits 0-2 character remapping, bit 4 plain ASCII output), or the line-ending byte (0-255) |

Reply: an ACK, with no data.

Fails: NAK when nothing is open, or the flags are not allowed.

*Example*

```asm
; NET_SET_PARAMETER: end queried values with a NUL, ready to draw.

	REQ DEV_N1,NET_OPEN,2
	PARB 4
	PARB 0
	PAYS JURL,256
	PI FNDO
	REQ DEV_N1,NET_STATUS,0	; fetch it: 90 seconds
	PI FNDO
	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1		; 1: the JSON parser
	PI FNDO
	REQ DEV_N1,NET_PARSE,0
	PI FNDO

	REQ DEV_N1,NET_SET_PARAMETER,2
	PARB 1		; 1: the line ending
	PARB 0		; a NUL
	PI FNDO
	JMP NEXT
JURL:	DB "N:HTTP://127.0.0.1:8080/data.json",0
```

*In the rig: *

#### NET_TRANSLATION (54h)

Device `71h-78h`, NPARAM 2. End-of-line translation for the next OPEN.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | unused | sent but not read: it must be there (0) |
| 2 | 1 | translation | 0 none, 1 CR, 2 LF, 3 CR LF, 4 PETSCII; FFh: none, whatever OPEN asks (0-4, FFh) |

Reply: an ACK, with no data.

> **On the Channel F:** Takes effect at the next OPEN, added to OPEN's own. With one parameter, fujinet-pc stops.

*Example*

```asm
; NET_TRANSLATION: lines from N1: end in CR from now on.
	REQ DEV_N1,NET_TRANSLATION,2
	PARB 0		; unused, but it must be sent
	PARB 1		; 1: CR
	PI FNDO
```

*In the rig: *

#### NET_SET_EOL (4Ch)

Device `71h-78h`, NPARAM 0. The line ending a channel uses.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the line ending's bytes; none: back to CR LF |

Reply: an ACK, with no data.

*Example*

```asm
; NET_SET_EOL: lines end in a CR on this TCP channel.

	REQ DEV_N1,NET_OPEN,2
	PARB 12		; read and write
	PARB 0
	PAYS CURL,256
	PI FNDO

	REQ DEV_N1,NET_SET_EOL,0
	LI 0DH
	LR 0,A
	PI FNTXB	; one byte: CR
	PI FNDO
	JMP NEXT
CURL:	DB "N:TCP://127.0.0.1:7000/",0
```

*In the rig: *

#### NET_SET_INT_RATE (5Ah)

Device `71h-78h`, NPARAM 1. How often a channel signals.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | ms | the interval in milliseconds (1-255) |

Reply: an ACK, with no data.

> **On the Channel F:** Paces the RS-232 PROCEED line, which the cart does not carry: harmless, and of no use here. Poll NET_STATUS instead.

*Example*

```asm
; NET_SET_INT_RATE: signal every 100 ms.
	REQ DEV_N1,NET_SET_INT_RATE,1
	PARB 100
	PI FNDO
```

*In the rig: *

#### NET_SET_HTTP_MODE (4Dh)

Device `71h-78h`, NPARAM 2. What an HTTP channel's reads and writes do.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | unused | sent but not read: it must be there (0) |
| 2 | 1 | mode | 0 the body; 1 collect these response headers (write their names); 2 read the collected headers; 3 write request headers; 4 write POST data (0-4) |

Reply: an ACK, with no data.

Fails: NAK when the channel is not HTTP, or for an unknown mode.

> **On the Channel F:** With one parameter, fujinet-pc stops.

*Example*

```asm
; NET_SET_HTTP_MODE: open with headers, then set one to send.
	REQ DEV_N1,NET_OPEN,2
	PARB 12		; GET, with headers
	PARB 0
	PAYS HURL,256
	PI FNDO
	REQ DEV_N1,NET_SET_HTTP_MODE,2
	PARB 0		; unused, but it must be sent
	PARB 3		; 3: writes are headers to send
	PI FNDO
	JMP NEXT
HURL:	DB "N:HTTP://127.0.0.1:8080/headers",0
```

*In the rig: *

#### NET_USERNAME (FDh)

Device `71h-78h`, NPARAM 0. The user name for the next OPEN.

Parameters: none.

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the name, NUL-terminated |

Reply: an ACK, with no data.

> **On the Channel F:** Kept for this device's next OPEN (FTP, SMB, SSH, HTTP basic).

*Example*

```asm
; NET_USERNAME: log in as FAIRCHILD.
	REQ DEV_N1,NET_USERNAME,0
	PAYS UNAME,256
	PI FNDO
	JMP NEXT
UNAME:	DB "FAIRCHILD",0
```

*In the rig: *

#### NET_PASSWORD (FEh)

Device `71h-78h`, NPARAM 0. The password for the next OPEN.

Parameters: none.

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the password, NUL-terminated |

Reply: an ACK, with no data.

*Example*

```asm
; NET_PASSWORD: and the password.
	REQ DEV_N1,NET_PASSWORD,0
	PAYS UPASS,256
	PI FNDO
	JMP NEXT
UPASS:	DB "VIDEOCART",0
```

*In the rig: *

#### NET_SET_DESTINATION (44h)

Device `71h-78h`, NPARAM 0. Where a UDP channel sends.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | a prefix, a colon, the host, a colon, the port, and a NUL: N:host:port |

Reply: an ACK, with no data.

Fails: NAK when the channel is not UDP, or there are not two colons.

> **On the Channel F:** The host is what lies between the first colon and the last, so host:port alone is refused. Send the NUL: fujinet-pc reads up to one.

*Example*

```asm
; NET_SET_DESTINATION: the channel listens on 7002; send its
; datagrams to the rig's server on 7001.

	REQ DEV_N1,NET_OPEN,2
	PARB 12
	PARB 0
	PAYS UURL,256
	PI FNDO

	REQ DEV_N1,NET_SET_DESTINATION,0
	PAYS SDDEST,17	; with its NUL
	PI FNDO
	REQ DEV_N1,NET_WRITE,1	; and send one
	PARW 4
	DCI SDPING
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
UURL:	DB "N:UDP://127.0.0.1:7002/",0
SDDEST:	DB "N:127.0.0.1:7001",0
SDPING:	DB "PING",0
```

*In the rig: *

### Files and folders

#### NET_SEEK (25h)

Device `71h-78h`, NPARAM 1. Move in a file.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 4 | offset | the byte to go to, from the start, low byte first (0 and up) |

Reply: an ACK, with no data.

Fails: NAK when nothing is open or the channel cannot seek.

*Example*

```asm
; NET_SEEK: skip the first two bytes of a file on the TNFS host.

	REQ DEV_N1,NET_OPEN,2
	PARB 4		; read
	PARB 0
	PAYS TURL,256
	PI FNDO

	REQ DEV_N1,NET_SEEK,1
	LIS 2
	LR 0,A
	CLR
	LR 1,A
	LR 2,A
	LR 3,A
	PI FNPL		; offset 2, four bytes
	PI FNDO
	JMP NEXT
TURL:	DB "N:TNFS://localhost/docs/readme.txt",0
```

*In the rig: *

#### NET_TELL (26h)

Device `71h-78h`, NPARAM 0. Where in a file the channel is.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 4 | the position, low byte first |

> **On the Channel F:** With nothing open the four bytes are not set to anything: open first.

*Example*

```asm
; NET_TELL: after reading five bytes, the channel is at 5.

	REQ DEV_N1,NET_OPEN,2
	PARB 4		; read
	PARB 0
	PAYS TURL,256
	PI FNDO

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	REQ DEV_N1,NET_READ,1
	PARW 5
	PI FNDO
	REQ DEV_N1,NET_TELL,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
	JMP NEXT
TURL:	DB "N:TNFS://localhost/docs/readme.txt",0
```

*In the rig: *

#### NET_GETCWD (30h)

Device `71h-78h`, NPARAM 0. A channel's current folder.

Parameters: none.

Reply: the prefix as text, no NUL.

> **On the Channel F:** A devicespec without a scheme (N:file.txt) is taken from here.

*Example*

```asm
; NET_GETCWD: change N1:'s folder, then read it back.
	REQ DEV_N1,NET_CHDIR,0
	PAYS GCDIR,256
	PI FNDO
	REQ DEV_N1,NET_GETCWD,0
	PI FNDO
	AT 0,2
	PRINT FNREPLY	; no NUL, but zeros follow
	JMP NEXT
GCDIR:	DB "N:TNFS://localhost/docs/",0
```

*In the rig: *

#### NET_CHDIR (2Ch)

Device `71h-78h`, NPARAM 0. Change a channel's current folder.

Parameters: none.

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | a URL to start again from; /path to keep the host; a name to go down; .. to go up; N: alone to clear it |

Reply: an ACK, with no data.

*Example*

```asm
; NET_CHDIR: N1:'s files are now in /docs on the TNFS host.
	REQ DEV_N1,NET_CHDIR,0
	PAYS CDDIR,256
	PI FNDO
	JMP NEXT
CDDIR:	DB "N:TNFS://localhost/docs/",0
```

*In the rig: *

#### NET_RENAME (20h)

Device `71h-78h`, NPARAM 2. Rename a file.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | as NET_OPEN's: 4, or 6 for a folder (4, 6) |
| 2 | 1 | unused | sent but not read; it must be there (0) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the file's URL, a comma, its new name |

Reply: an ACK, with no data.

Fails: NAK when the file is not there or the protocol cannot rename.

> **On the Channel F:** A one-off: the device opens the URL, does this and closes it again, and an open channel on it is closed too. Both parameters must be sent: with one, fujinet-pc stops.

*Example*

```asm
; NET_RENAME: readme.txt becomes notes.txt on the TNFS host.
	REQ DEV_N1,NET_RENAME,2
	PARB 4
	PARB 0
	PAYS RNSPEC,256
	PI FNDO
	JMP NEXT
RNSPEC:	DB "N:TNFS://localhost/docs/readme.txt,notes.txt",0
```

*In the rig: *

#### NET_DELETE (21h)

Device `71h-78h`, NPARAM 2. Delete a file.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | as NET_OPEN's: 4, or 6 for a folder (4, 6) |
| 2 | 1 | unused | sent but not read; it must be there (0) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the devicespec, N: and a URL, ended by a NUL (or CR LF) |

Reply: an ACK, with no data.

Fails: NAK when the file is not there or the protocol cannot delete.

> **On the Channel F:** A one-off: the device opens the URL, does this and closes it again, and an open channel on it is closed too. Both parameters must be sent: with one, fujinet-pc stops.

*Example*

```asm
; NET_DELETE: remove readme.txt from the TNFS host.
	REQ DEV_N1,NET_DELETE,2
	PARB 4
	PARB 0
	PAYS DLSPEC,256
	PI FNDO
	JMP NEXT
DLSPEC:	DB "N:TNFS://localhost/docs/readme.txt",0
```

*In the rig: *

#### NET_LOCK (23h)

Device `71h-78h`, NPARAM 2. Make a file read-only.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | as NET_OPEN's: 4, or 6 for a folder (4, 6) |
| 2 | 1 | unused | sent but not read; it must be there (0) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the devicespec, N: and a URL, ended by a NUL (or CR LF) |

Reply: an ACK, with no data.

Fails: NAK when the protocol cannot lock (SD and HTTP cannot); no answer within the cart's 5 seconds when the server does not answer.

> **On the Channel F:** A one-off: the device opens the URL, does this and closes it again, and an open channel on it is closed too. Both parameters must be sent: with one, fujinet-pc stops. TNFS locks by CHMOD 444. A server that ignores CHMOD keeps the FujiNet retrying for about 13 seconds; the cart gives up after 5, and the requests sent while the FujiNet is busy are lost too (see Findings).

*Example*

```asm
; NET_LOCK: lock readme.txt on the TNFS host. TNFS locks with a
; CHMOD, which the rig's server does not answer: see the notes.
	REQ DEV_N1,NET_LOCK,2
	PARB 4
	PARB 0
	PAYS LKSPEC,256
	PI FNDO
	JMP NEXT
LKSPEC:	DB "N:TNFS://localhost/docs/readme.txt",0
```

*In the rig: the rig's tnfsd does not answer CHMOD: the cart times out*

#### NET_UNLOCK (24h)

Device `71h-78h`, NPARAM 2. Make a file writable again.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | as NET_OPEN's: 4, or 6 for a folder (4, 6) |
| 2 | 1 | unused | sent but not read; it must be there (0) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the devicespec, N: and a URL, ended by a NUL (or CR LF) |

Reply: an ACK, with no data.

Fails: as NET_LOCK.

> **On the Channel F:** A one-off: the device opens the URL, does this and closes it again, and an open channel on it is closed too. Both parameters must be sent: with one, fujinet-pc stops. TNFS unlocks by CHMOD 644; see NET_LOCK.

*Example*

```asm
; NET_UNLOCK: as NET_LOCK: on TNFS a CHMOD, which the rig's server
; does not answer.
	REQ DEV_N1,NET_UNLOCK,2
	PARB 4
	PARB 0
	PAYS ULSPEC,256
	PI FNDO
	JMP NEXT
ULSPEC:	DB "N:TNFS://localhost/docs/readme.txt",0
```

*In the rig: the rig's tnfsd does not answer CHMOD: the cart times out*

#### NET_MKDIR (2Ah)

Device `71h-78h`, NPARAM 2. Make a folder.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | as NET_OPEN's: 4, or 6 for a folder (4, 6) |
| 2 | 1 | unused | sent but not read; it must be there (0) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the devicespec, N: and a URL, ended by a NUL (or CR LF) |

Reply: an ACK, with no data.

Fails: NAK when the folder cannot be made.

> **On the Channel F:** A one-off: the device opens the URL, does this and closes it again, and an open channel on it is closed too. Both parameters must be sent: with one, fujinet-pc stops.

*Example*

```asm
; NET_MKDIR: a folder called saves on the TNFS host.
	REQ DEV_N1,NET_MKDIR,2
	PARB 4
	PARB 0
	PAYS MKSPEC,256
	PI FNDO
	JMP NEXT
MKSPEC:	DB "N:TNFS://localhost/saves",0
```

*In the rig: *

#### NET_RMDIR (2Bh)

Device `71h-78h`, NPARAM 2. Remove a folder.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | mode | as NET_OPEN's: 4, or 6 for a folder (4, 6) |
| 2 | 1 | unused | sent but not read; it must be there (0) |

Data after the parameters, up to 256 bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the devicespec, N: and a URL, ended by a NUL (or CR LF) |

Reply: an ACK, with no data.

Fails: NAK when the folder is not there or not empty.

> **On the Channel F:** A one-off: the device opens the URL, does this and closes it again, and an open channel on it is closed too. Both parameters must be sent: with one, fujinet-pc stops.

*Example*

```asm
; NET_RMDIR: make a folder, then remove it.
	REQ DEV_N1,NET_MKDIR,2
	PARB 4
	PARB 0
	PAYS RMSPEC,256
	PI FNDO
	REQ DEV_N1,NET_RMDIR,2
	PARB 4
	PARB 0
	PAYS RMSPEC,256
	PI FNDO
	JMP NEXT
RMSPEC:	DB "N:TNFS://localhost/saves",0
```

*In the rig: *

### Being a server

#### NET_ACCEPT (41h)

Device `71h-78h`, NPARAM 0. Answer a call to a listening channel.

Parameters: none.

Reply: an ACK, with no data.

Fails: NAK when the channel is not TCP, or no call is waiting.

> **On the Channel F:** Open N:TCP://:port/ to listen; NET_STATUS's connected byte is 1 while a call waits. Then read and write as on any channel.

*Example*

```asm
; NET_ACCEPT: listen on port 6502, wait for a call, and take it.

	REQ DEV_N1,NET_OPEN,2
	PARB 12
	PARB 0
	PAYS LURL,256	; listen on port 6502
	PI FNDO
NAWAIT:	REQ DEV_N1,NET_STATUS,0
	PI FNDO
	DCI FNREPLY+2
	LM		; 1 when a call is waiting
	CI 0
	BZ NAWAIT

	REQ DEV_N1,NET_ACCEPT,0
	PI FNDO
	JMP NEXT
LURL:	DB "N:TCP://:6502/",0
```

*In the rig: *

#### NET_GET_REMOTE (72h)

Device `71h-78h`, NPARAM 0. Who sent the last UDP datagram.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 256 | the sender as address:port, then 9Bh (Atari's end of line), then a NUL; the rest is not cleared |

Fails: NAK when the channel is not UDP.

> **On the Channel F:** The text ends with a 9Bh, on every computer: DSTR draws it as ?. A UDP channel listens on the port it sends to: N:UDP://host:7002/ binds 7002 too, so use NET_SET_DESTINATION to send elsewhere.

*Example*

```asm
; NET_GET_REMOTE: send a datagram to the rig's UDP server on port
; 7001, read its answer, and ask where it came from.

	REQ DEV_N1,NET_OPEN,2
	PARB 12
	PARB 0
	PAYS UURL,256
	PI FNDO

	REQ DEV_N1,NET_SET_DESTINATION,0
	PAYS GRDEST,17	; with its NUL
	PI FNDO
	REQ DEV_N1,NET_WRITE,1
	PARW 4
	DCI GRPING
	XDC
	PI FNTXS
	PI FNDO
GRWAIT:	REQ DEV_N1,NET_STATUS,0
	PI FNDO
	DCI FNREPLY
	LM		; bytes waiting
	CI 0
	BZ GRWAIT
	REQ DEV_N1,NET_READ,1
	PARW 10		; ECHO: PING
	PI FNDO
	REQ DEV_N1,NET_GET_REMOTE,0
	PI FNDO
	AT 0,2
	PRINT FNREPLY
	JMP NEXT
UURL:	DB "N:UDP://127.0.0.1:7002/",0
GRPING:	DB "PING",0
GRDEST:	DB "N:127.0.0.1:7001",0
```

*In the rig: *

#### NET_CLOSE_CLIENT (63h)

Device `71h-78h`, NPARAM 0. Hang up an answered call.

Parameters: none.

Reply: an ACK, with no data.

Fails: NAK when the channel is not TCP.

*Example*

```asm
; NET_CLOSE_CLIENT: take a call, then hang up; still listening.

	REQ DEV_N1,NET_OPEN,2
	PARB 12
	PARB 0
	PAYS LURL,256	; listen on port 6502
	PI FNDO
NAWAIT:	REQ DEV_N1,NET_STATUS,0
	PI FNDO
	DCI FNREPLY+2
	LM		; 1 when a call is waiting
	CI 0
	BZ NAWAIT

	REQ DEV_N1,NET_ACCEPT,0
	PI FNDO
	REQ DEV_N1,NET_CLOSE_CLIENT,0
	PI FNDO
	JMP NEXT
LURL:	DB "N:TCP://:6502/",0
```

*In the rig: *

## The Clock, Device $45

The FujiNet keeps the time from the network, and gives it in the forms the computers it serves want. On the Channel F, which has no clock of its own, any of them will do; the general form ($47) and the ISO strings are the easiest to use.

### Other commands

#### APETIME_GETTZTIME (9Ah)

Device `45h`, NPARAM 0. The time in the other zone.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | day, 1-31 |
| 1 | 1 | month, 1-12 |
| 2 | 1 | year less 2000 |
| 3 | 1 | hour, 0-23 |
| 4 | 1 | minute |
| 5 | 1 | second |

> **On the Channel F:** APETIME_GETTIME's layout, always in the other zone.

*Example*

```asm
; APETIME_GETTZTIME: the time in the zone APETIME_SETTZ chose (the
; FujiNet's own until one is set), as HH:MM.
	REQ DEV_CLOCK,APETIME_GETTZTIME,0
	PI FNDO

	AT 0,2
	DCI FNREPLY+3
	LM		; the hour
	LR 0,A
	PI PRDEC2
	PRINT CLCOLON
	DCI FNREPLY+4
	LM		; the minute
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLCOLON: DB ":",0
```

*In the rig: *

#### APETIME_GETTIME (93h)

Device `45h`, NPARAM 1. The time, six bytes.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | day, 1-31 |
| 1 | 1 | month, 1-12 |
| 2 | 1 | year less 2000 |
| 3 | 1 | hour, 0-23 |
| 4 | 1 | minute |
| 5 | 1 | second |

*Example*

```asm
; APETIME_GETTIME: the FujiNet's time, as HH:MM.
	REQ DEV_CLOCK,APETIME_GETTIME,1
	PARB 0		; the FujiNet's own zone
	PI FNDO

	AT 0,2
	DCI FNREPLY+3
	LM		; the hour
	LR 0,A
	PI PRDEC2
	PRINT CLCOLON
	DCI FNREPLY+4
	LM		; the minute
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLCOLON: DB ":",0
```

*In the rig: *

#### APETIME_SETTZ_ALT2 (54h)

Device `45h`, NPARAM 1. The time, seven bytes.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | century: 20 |
| 1 | 1 | year in the century |
| 2 | 1 | month, 1-12 |
| 3 | 1 | day |
| 4 | 1 | hour, 0-23 |
| 5 | 1 | minute |
| 6 | 1 | second |

> **On the Channel F:** The name is another bus's: there, a write sets the zone. On RS-232, with one command space, the read wins, and this is the plainest time there is.

*Example*

```asm
; APETIME_SETTZ_ALT2: on RS-232 this reads the time, with the
; century: HH:MM from bytes 4 and 5.
	REQ DEV_CLOCK,APETIME_SETTZ_ALT2,1
	PARB 0
	PI FNDO

	AT 0,2
	DCI FNREPLY+4
	LM		; the hour
	LR 0,A
	PI PRDEC2
	PRINT CLCOLON
	DCI FNREPLY+5
	LM		; the minute
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLCOLON: DB ":",0
```

*In the rig: *

#### APETIME_GET_SIMPLE_HUNDREDTHS (4Dh)

Device `45h`, NPARAM 1. The time, with hundredths.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | century: 20 |
| 1 | 1 | year in the century |
| 2 | 1 | month, 1-12 |
| 3 | 1 | day |
| 4 | 1 | hour, 0-23 |
| 5 | 1 | minute |
| 6 | 1 | second |
| 7 | 1 | hundredths of a second |

*Example*

```asm
; APETIME_GET_SIMPLE_HUNDREDTHS: seconds and hundredths, SS.HH.
	REQ DEV_CLOCK,APETIME_GET_SIMPLE_HUNDREDTHS,1
	PARB 0
	PI FNDO
	AT 0,2
	DCI FNREPLY+6
	LM		; seconds
	LR 0,A
	PI PRDEC2
	PRINT CLDOT
	DCI FNREPLY+7
	LM		; hundredths
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLDOT:	DB ".",0
```

*In the rig: *

#### APETIME_GET_PRODOS (50h)

Device `45h`, NPARAM 1. The time in ProDOS's packing.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 2 | the date: day in bits 0-4, month 5-8, year (2 digits) 9-15, low byte first |
| 2 | 1 | minute |
| 3 | 1 | hour |

*Example*

```asm
; APETIME_GET_PRODOS: ProDOS keeps the hour and minute whole.
	REQ DEV_CLOCK,APETIME_GET_PRODOS,1
	PARB 0
	PI FNDO

	AT 0,2
	DCI FNREPLY+3
	LM		; the hour
	LR 0,A
	PI PRDEC2
	PRINT CLCOLON
	DCI FNREPLY+2
	LM		; the minute
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLCOLON: DB ":",0
```

*In the rig: *

#### APETIME_GET_SOS (53h)

Device `45h`, NPARAM 1. The time as SOS's text.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 19 | YYYYMMDD0HHMMSS000 and a NUL |

*Example*

```asm
; APETIME_GET_SOS: YYYYMMDD0HHMMSS000, as text.
	REQ DEV_CLOCK,APETIME_GET_SOS,1
	PARB 0
	PI FNDO
	AT 0,2
	PRINT FNREPLY
```

*In the rig: *

#### APETIME_GET_ISO_LOCAL (49h)

Device `45h`, NPARAM 1. The time as ISO 8601 text.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 25 | YYYY-MM-DDTHH:MM:SS+HHMM, the zone's offset, and a NUL |

*Example*

```asm
; APETIME_GET_ISO_LOCAL: 2026-12-19T21:40:00+0000, as text.
	REQ DEV_CLOCK,APETIME_GET_ISO_LOCAL,1
	PARB 0
	PI FNDO
	AT 0,2
	PRINT FNREPLY	; 24 characters: one runs off
```

*In the rig: *

#### APETIME_GET_ISO_UTC (5Ah)

Device `45h`, NPARAM 0 or 1. The time in UTC as ISO 8601 text.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | zone | optional: 1 for the zone APETIME_SETTZ set; else, or left out, the FujiNet's own (0, 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 25 | YYYY-MM-DDTHH:MM:SS+0000 and a NUL |

> **On the Channel F:** The parameter is read but changes nothing: UTC is UTC.

*Example*

```asm
; APETIME_GET_ISO_UTC: the same, in UTC: the offset is +0000.
	REQ DEV_CLOCK,APETIME_GET_ISO_UTC,0
	PI FNDO
	AT 0,2
	PRINT FNREPLY
```

*In the rig: *

#### APETIME_GET_GENERAL (47h)

Device `45h`, NPARAM 0. The FujiNet's time zone.

Parameters: none.

Reply: the zone as text and a NUL; UTC when none is set.

> **On the Channel F:** APETIME_GETTZ_LEN gives the length first, NUL included.

*Example*

```asm
; APETIME_GET_GENERAL: the FujiNet's zone, as a POSIX TZ string.
	REQ DEV_CLOCK,APETIME_GET_GENERAL,0
	PI FNDO
	AT 0,2
	PRINT FNREPLY
```

*In the rig: *

#### APETIME_GETTZ_LEN (4Ch)

Device `45h`, NPARAM 0. How long the time zone's text is.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | APETIME_GET_GENERAL's length, NUL included |

*Example*

```asm
; APETIME_GETTZ_LEN: UTC and its NUL: 4.
	REQ DEV_CLOCK,APETIME_GETTZ_LEN,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
```

*In the rig: *

#### APETIME_SETTZ (99h)

Device `45h`, NPARAM 0. Set the other time zone.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | a POSIX TZ string such as EST5EDT; a NUL ends it |

Reply: an ACK, with no data.

Fails: NAK when there is no payload.

> **On the Channel F:** Not saved. A string with a control character is ignored, but still ACKed.

*Example*

```asm
; APETIME_SETTZ: the other zone is US Eastern, for this session.
	REQ DEV_CLOCK,APETIME_SETTZ,0
	DCI STZONE
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
STZONE:	DB "EST5EDT",0
```

*In the rig: *

#### APETIME_SETTZ_ALT (74h)

Device `45h`, NPARAM 0. Set the FujiNet's time zone.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | a POSIX TZ string; a NUL ends it |

Reply: an ACK, with no data.

Fails: NAK when there is no payload.

> **On the Channel F:** Saved in the FujiNet's settings. A string with a control character is ignored, but still ACKed.

*Example*

```asm
; APETIME_SETTZ_ALT: the FujiNet's own zone is US Central, saved.
	REQ DEV_CLOCK,APETIME_SETTZ_ALT,0
	DCI SAZONE
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
SAZONE:	DB "CST6CDT",0
```

*In the rig: *

## The Disks, Devices $31 to $38

Each disk drive is the image mounted in one of the FujiNet's device slots, read and written by the sector. The Channel F has no disk system, but a program can keep its own data on an image this way.

### Other commands

#### DISK_READ (52h)

Device `31h-38h`, NPARAM 1. Read a sector.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | sector | the sector, counting from 0, low byte first (1, 2 or 4 bytes) (0 to the disk's count less 1) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the sector: as many bytes as the disk's sectors have |

Fails: NAK when no disk is mounted or the sector is past the end.

> **On the Channel F:** Disk n is device 30h+n: device slot 0 is disk 1, 31h. On the Channel F device slot 0 is the cartridge's, so these examples use slot 1, disk 2, 32h. A raw image (.img) has 512-byte sectors, too many for the cart's 320-byte TX buffer to write; the examples use an IMD image, 2002 sectors of 128.

*Example*

```asm
; DISK_READ: make and mount a blank IMD disk, and read sector 0;
; the first three tracks of a blank are E5h.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_READ,1	; disk 2
	PARW 0		; sector 0
	PI FNDO
	PI FNRXL	; r0: 128
	AT 0,2
	PI PRDEC
	PRINT DRBYTES
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image

DRBYTES: DB " BYTES",0
```

*In the rig: *

#### DISK_PUT (50h)

Device `31h-38h`, NPARAM 1. Write a sector (without verify).

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | sector | the sector, counting from 0, low byte first (1, 2 or 4 bytes) (0 to the disk's count less 1) |

Data after the parameters, a sector bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | exactly as many bytes as the sector holds |

Reply: an ACK, with no data.

Fails: as DISK_WRITE.

> **On the Channel F:** Disk n is device 30h+n: device slot 0 is disk 1, 31h. On the Channel F device slot 0 is the cartridge's, so these examples use slot 1, disk 2, 32h. A raw image (.img) has 512-byte sectors, too many for the cart's 320-byte TX buffer to write; the examples use an IMD image, 2002 sectors of 128.

*Example*

```asm
; DISK_PUT: as DISK_WRITE; the FujiNet does the same for both.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_PUT,1
	PARW 1
	DCI DKDATA
	XDC
	LI 128
	LR 0,A
	PI FNTXN
	PI FNDO
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image

DKDATA:	DB "CHANNEL F SECTOR ",0
	DB 110 DUP 0
```

*In the rig: *

#### DISK_WRITE (57h)

Device `31h-38h`, NPARAM 1. Write a sector.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | sector | the sector, counting from 0, low byte first (1, 2 or 4 bytes) (0 to the disk's count less 1) |

Data after the parameters, a sector bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | exactly as many bytes as the sector holds |

Reply: an ACK, with no data.

Fails: NAK when no disk is mounted, it is read-only, or the sector is past the end.

> **On the Channel F:** Disk n is device 30h+n: device slot 0 is disk 1, 31h. On the Channel F device slot 0 is the cartridge's, so these examples use slot 1, disk 2, 32h. A raw image (.img) has 512-byte sectors, too many for the cart's 320-byte TX buffer to write; the examples use an IMD image, 2002 sectors of 128. A short payload is not refused: the FujiNet writes what came and zeros after it, and ACKs.

*Example*

```asm
; DISK_WRITE: write 128 bytes to sector 1 of a new disk.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_WRITE,1
	PARW 1		; sector 1
	DCI DKDATA	; 128 bytes
	XDC
	LI 128
	LR 0,A
	PI FNTXN
	PI FNDO
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image

DKDATA:	DB "CHANNEL F SECTOR ",0
	DB 110 DUP 0
```

*In the rig: *

#### DISK_STATUS (53h)

Device `31h-38h`, NPARAM 0 or 1. A disk's status, as an Atari drive's.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | kind | optional, and ignored (any) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | drive: 08h write-protected, 20h double density, 40h double-sided, 80h 26 sectors a track |
| 1 | 1 | controller, inverted: BFh when write-protected, else FFh |
| 2 | 1 | E0h, a format timeout |
| 3 | 1 | 0 |

> **On the Channel F:** Disk n is device 30h+n: device slot 0 is disk 1, 31h. On the Channel F device slot 0 is the cartridge's, so these examples use slot 1, disk 2, 32h. A raw image (.img) has 512-byte sectors, too many for the cart's 320-byte TX buffer to write; the examples use an IMD image, 2002 sectors of 128. Answered with no disk mounted too.

*Example*

```asm
; DISK_STATUS: four bytes, the first the drive's flags.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_STATUS,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRHEX
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image
```

*In the rig: *

#### DISK_FORMAT (21h)

Device `31h-38h`, NPARAM 0. Format a disk: refused.

Parameters: none.

Reply: an ACK, with no data.

Fails: always NAK.

> **On the Channel F:** Make a blank disk with FUJI_NEW_DISK instead.

*Example*

```asm
; DISK_FORMAT: nothing on RS-232 formats an image: a NAK.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_FORMAT,0
	PI FNDO
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image
```

*In the rig: *

#### DISK_FORMAT_MEDIUM (22h)

Device `31h-38h`, NPARAM 0. Format in medium density: refused.

Parameters: none.

Reply: an ACK, with no data.

Fails: always NAK.

*Example*

```asm
; DISK_FORMAT_MEDIUM: refused, as DISK_FORMAT.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_FORMAT_MEDIUM,0
	PI FNDO
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image
```

*In the rig: *

#### DISK_PERCOM_READ (4Eh)

Device `31h-38h`, NPARAM 0. A disk's geometry, as a PERCOM block.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | tracks |
| 1 | 1 | step rate: 1 |
| 2 | 2 | sectors a track, high byte first |
| 4 | 1 | sides less 1 |
| 5 | 1 | density: 0 FM, 4 MFM |
| 6 | 2 | bytes a sector, high byte first |
| 8 | 1 | FFh: drive present |
| 9 | 3 | unused |

Fails: NAK when no disk is mounted.

> **On the Channel F:** Disk n is device 30h+n: device slot 0 is disk 1, 31h. On the Channel F device slot 0 is the cartridge's, so these examples use slot 1, disk 2, 32h. A raw image (.img) has 512-byte sectors, too many for the cart's 320-byte TX buffer to write; the examples use an IMD image, 2002 sectors of 128.

*Example*

```asm
; DISK_PERCOM_READ: the blank disk's tracks, from byte 0.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_PERCOM_READ,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM		; tracks
	LR 0,A
	PI PRDEC
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image
```

*In the rig: *

## The Printer, Device $40

The FujiNet's printer turns what it is sent into a printout, a file the FujiNet keeps rather than paper. The printer emulated, and so the file's form, is chosen in the FujiNet's settings.

### Other commands

#### PRINTER_PUT (50h)

Device `40h`, NPARAM 0. Print (graphics form).

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the bytes to print |

Reply: an ACK, with no data.

Fails: NAK when there is no payload.

*Example*

```asm
; PRINTER_PUT: the same as PRINTER_WRITE here.
	REQ DEV_PRINTER,PRINTER_PUT,0
	DCI PPLINE
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
PPLINE:	DB "CHANNEL F",0DH,0
```

*In the rig: *

#### PRINTER_WRITE (57h)

Device `40h`, NPARAM 0. Print.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | the bytes to print; CR ends a line |

Reply: an ACK, with no data.

Fails: NAK when there is no payload.

> **On the Channel F:** fujinet-pc's file printer adds the output to the file paper on its SD card (as the rig showed). With the printer turned off in its settings the FujiNet answers nothing at all, and the cart gives up after 5 seconds.

*Example*

```asm
; PRINTER_WRITE: print a line on the FujiNet's printer.
	REQ DEV_PRINTER,PRINTER_WRITE,0
	DCI PWLINE
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
PWLINE:	DB "HELLO FROM THE CHANNEL F",0DH,0
```

*In the rig: *

#### PRINTER_STATUS (53h)

Device `40h`, NPARAM 1. The printer's status.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | kind | any value: it must be sent (any) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | 0 |
| 1 | 1 | the last write's aux byte: never set on RS-232, so whatever the FujiNet's memory held |
| 2 | 1 | 5, a timeout |
| 3 | 1 | 0 |

Fails: NAK when the parameter is missing.

*Example*

```asm
; PRINTER_STATUS: four bytes, as an Atari printer's.
	REQ DEV_PRINTER,PRINTER_STATUS,1
	PARB 0
	PI FNDO
```

*In the rig: *

## The Modem, Device $50

The FujiNet's modem is a Hayes modem on the network: AT commands dial a host and port, and from then on the connection is a stream of bytes.

### Other commands

#### MODEM_CONTROL (41h)

Device `50h`, NPARAM 0. Modem control lines: accepted, ignored.

Parameters: none.

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked. See the modem notes: its data does not reach the cart.

*Example*

```asm
; MODEM_CONTROL: ACKed; the lines' handling is switched off.
	REQ DEV_MODEM,MODEM_CONTROL,0
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_CONFIGURE (42h)

Device `50h`, NPARAM 0. Modem settings: sets 9600 baud.

Parameters: none.

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_CONFIGURE: ACKed; the modem goes to 9600 baud.
	REQ DEV_MODEM,MODEM_CONFIGURE,0
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_SET_DUMP (44h)

Device `50h`, NPARAM 1. Record the modem's traffic.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | on | 1 to record, 0 to stop (0, 1) |

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_SET_DUMP: start recording.
	REQ DEV_MODEM,MODEM_SET_DUMP,1
	PARB 1
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_LISTEN (4Ch)

Device `50h`, NPARAM 1. Answer calls on a TCP port.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 2 | port | the TCP port (1-65535) |

Reply: an ACK, with no data.

Fails: port 0 answers NAK and then ACK: two replies to one request.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_LISTEN: take calls on port 6503.
	REQ DEV_MODEM,MODEM_LISTEN,1
	PARW 6503
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_UNLISTEN (4Dh)

Device `50h`, NPARAM 0. Stop answering calls.

Parameters: none.

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_UNLISTEN: stop listening, and hang up.
	REQ DEV_MODEM,MODEM_UNLISTEN,0
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_BAUDRATELOCK (4Eh)

Device `50h`, NPARAM 2. Fix the modem's speed.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | lock | 1 to lock, 0 to free (0, 1) |
| 2 | 2 | baud | the speed (300-19200) |

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_BAUDRATELOCK: hold the modem at 2400 baud.
	REQ DEV_MODEM,MODEM_BAUDRATELOCK,2
	PARB 1		; lock
	PARW 2400
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_AUTOANSWER (4Fh)

Device `50h`, NPARAM 1. Answer calls by itself.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | on | 1 on, 0 off (0, 1) |

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_AUTOANSWER: pick up calls without ATA.
	REQ DEV_MODEM,MODEM_AUTOANSWER,1
	PARB 1
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_STATUS (53h)

Device `50h`, NPARAM 1. The modem's lines.

| No. | Size | Name | Meaning and range |
|---|---|---|---|
| 1 | 1 | kind | any value: it must be sent (any) |

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 1 | 0 |
| 1 | 1 | C0h connected (DSR), 0Ch connected (CTS), 01h data or a call waiting |

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_STATUS: two bytes; the second has the lines.
	REQ DEV_MODEM,MODEM_STATUS,1
	PARB 0
	PI FNDO
	AT 0,2
	DCI FNREPLY+1
	LM
	LR 0,A
	PI PRHEX
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_WRITE (57h)

Device `50h`, NPARAM 0. Send to the modem.

Parameters: none.

Data after the parameters, n bytes:

| Offset | Size | Field |
|---|---|---|
| 0 | n | an AT command ending CR, or data when connected |

Reply: an ACK, with no data.

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked.

*Example*

```asm
; MODEM_WRITE: an AT command, in the modem's command mode.
	REQ DEV_MODEM,MODEM_WRITE,0
	DCI MWCMD
	XDC
	PI FNTXS
	PI FNDO
	JMP NEXT
MWCMD:	DB "AT",0DH,0
```

*In the rig: the reply goes out raw: the cart times out*

#### MODEM_STREAM (58h)

Device `50h`, NPARAM 0. Put the modem in its data mode.

Parameters: none.

Reply, at `$F800`:

| Offset | Size | Field |
|---|---|---|
| 0 | 9 | an Atari's POKEY registers $D200-$D208 for the speed |

> **On the Channel F:** On RS-232 the FujiNet sends the modem's replies as raw bytes on its port, not as FujiBus packets: the cart never sees an answer, and each request ends after 5 seconds with FNERR 2, timed out. The FujiNet still does what it is asked. Also changes the FujiNet's own serial speed for the bus: see the modem notes.

*Example*

```asm
; MODEM_STREAM: nine bytes, POKEY's settings for its speed.
	REQ DEV_MODEM,MODEM_STREAM,0
	PI FNDO
```

*In the rig: the reply goes out raw: the cart times out*

## Appendix A: The Mailbox at a Glance

| Address | Is |
|---|---|
| $F800-$FBFF | the reply, up to 1K |
| $FC00 | ACKSEQ: the last request answered |
| $FC01 | bit 0 the link is up, bit 1 busy |
| $FC02 | the last request's mailbox error (below) |
| $FC03 | $06 ACK, $15 NAK |
| $FC04-$FC05 | the reply's length, low first |
| $FC06 | boot state: 0 idle, 1 receiving, 2 ready, $80 failed |
| $FC07 | boot progress, 0-100 |
| $FC08 | boot error (below) |
| $FC09-$FC0A | `FN` |
| $FC0B | protocol version, 2 |
| $FC0E-$FC0F | the 60 Hz tick, low first: read high, low, high, and again if the highs     differ |
| $FD00+n | a store sets register n (below) |
| $FD80+n | a store selects page n at $4800 |
| $FDFE | a store swaps in the staged program (after BOOTLOCK) |
| $FF00-$FFFF | a store adds a byte to the request |

| Register | Is |
|---|---|
| $00 | device |
| $01 | command |
| $02 | NPARAM |
| $05 | any value: the request's bytes start again |
| $06 | which slice of the reply $F800 shows: always 0 here, the reply is one slice |
| $10 | SEQ: sends the request |
| $11 | $B5: arms the staged program for the swap (BOOTLOCK) |
| $12, $13 | $B5 to $12, then $4A to $13: the cartridge chip restarts into its BOOTSEL     loader |

| $FC02 | Mailbox error |
|---|---|
| 0 | none: the FujiNet answered |
| 1 | no link to the FujiNet |
| 2 | the FujiNet did not answer in time, or not all of it |
| 3 | the answer was damaged |
| 4 | the request or the answer was too big for the cartridge's buffers |

| $FC08 | Boot error |
|---|---|
| 1 | the image is too big: over 16K and not 16K and whole pages |
| 2 | it arrived cut short |
| 3 | it has pages but no `FUJI` claim, so they could never be selected |
| 4 | the only place it fits is the one being served from |

## Appendix B: The Library

Every routine in `listings/booklib.inc`, from its own comment. "Clobbers" lists what it spoils; a register not named is left alone. The macros are in `bookdefs.inc`.

## Appendix C: The BIOS

The console's BIOS, in its 2K at $0000, starts the cartridge and offers a few routines a program can use. The library uses three.

| Address | Does |
|---|---|
| $00D0 | clears the screen to the value in r3’s bits 7-6, columns 125 and 126 (the     palettes) included |
| $0107 | pushes K, a saved return address, onto the BIOS's stack in r40-r58; r59 is the     stack's pointer. Spoils r7 and the ISAR |
| $011E | pops K back |

### How the BIOS starts a cartridge

At power-on and at RESET the BIOS sets up the console, clears the scratchpad, sets r59 to 40 (the empty stack), and reads $0800. If it holds $55, the BIOS jumps to $0802; the byte at $0801 is skipped. Otherwise it runs its own games.

## Appendix D: The F8 Instructions in This Guide

The instructions every program, example and routine in this guide uses, and no others: the list is made from the guide's own sources by `tools/f8table.py`, the operand forms from MAME's F8 disassembler, and what each does checked against MAME's F8, which ran them all. The flags are OVF, ZERO, CARRY and SIGN; SIGN is set for a result whose bit 7 is 0. In the forms, `r` is r0 to r11, or `S`, `I`, `D` for the register the ISAR points at (left alone, stepped up after, stepped down after).

| Name | Forms | Does |
|---|---|---|
| ..json("/programmers-guide/f8table.json").map(r => (       text(font: f-code, size: 7.8pt, weight: 700, r.mn),       text(font: f-code, size: 7.4pt, r.forms.join(linebreak())),       r.does)).flatten() |  |  |

## Appendix E: Findings

Writing and running this guide's programs and its 118 examples, and the Owner's Manual's screens, turned these up. They are listed for the people who can fix them; where the guide works round one, it says so. The evidence for each, logs and bytes, is in `programmers-guide/FINDINGS.md` and `owners-manual/FINDINGS.md`.

### In the FujiNet's firmware

/ F1: A request with fewer parameters than its command reads stops fujinet-pc: the parameter is read with `at()`, which throws, and nothing catches it. Every request after it fails with no link. Seen for MOUNT_HOST with none; most commands are exposed. Always send every parameter a card lists. / F2: The modem's replies go to the RS-232 port raw, not as FujiBus packets, so a cartridge never gets an answer from any of the ten modem commands; each ends after 5 seconds with error 2, although the FujiNet does the work. / F3: WRITE_DEVICE_SLOTS keeps each slot's host and mode, but not its file name. / F4: The RS-232 build's own handlers for STATUS, RESET and SET_SSID are never reached: STATUS always answers four zeros, RESET restarts without an ACK, SET_SSID takes no parameter. / F5: A NAK never carries data, though some commands try to send it with one. / F6: GET_HOST_PREFIX sends 256 bytes of a buffer filled only up to the prefix's NUL; PRINTER_STATUS's second byte is never set on RS-232. / F7: GET_REMOTE ends its text with $9B, the Atari's end of line, on every machine. / F8: A UDP channel listens on the port it sends to, so it cannot open when that port is in use where the FujiNet runs. / F9: Raw disk images always have 512-byte sectors, too big for the cartridge's 320-byte request; the guide's disk examples use IMD images, with 128. / F10: MODEM_LISTEN with port 0 answers twice. / F11: TNFS lock and unlock are a CHMOD, which some servers ignore; the FujiNet then retries for about 13 seconds. / F12: On RS-232 the clock's command $54 reads the time rather than setting the zone. / F13: Base64 encoding adds a line feed every 72 characters and at the end.

### On the Channel F cartridge

/ C1: The cartridge waits 5 seconds for most commands; some take longer, and when it gives up, the FujiNet is still busy and the next requests are lost. Fetch a document with NET_STATUS (90 seconds) before NET_PARSE (5). / C2: There is no FujiNet firmware for the Channel F board in FujiNet's releases yet, and the board's FujiNet cannot yet update the cartridge chip (firmware issue 2534).

### In CONFIG

/ U1: Renaming a host empties the other host slots: CONFIG sends the host table through its routine for sending a path, which stops at the first NUL. / U2: CONFIG's footers call button 3 MODE and button 2 HOLD, as MAME names them; the console's BIOS, and its panel, have them the other way round. / U3: CONFIG's font draws small a and m alike, and small g and o. / U4: The FujiNet's information is shown only from a folder, not from the host list. / U5: On the keyboard the knob moves only up and down; buttons 1 and 2 move left and right. / U6: CONFIG's library says a path must be padded to 256 bytes; at this firmware a short one works. The guide pads anyway. / U7: All seven Channel F network games read the buttons as CONFIG does (U2), and none has a way back to CONFIG but turning the console off and on.

### In MAME

/ M1: MAME's names for the console's buttons 2 and 3 are swapped (U2). / M2: MAME's FujiNet cartridge answers a request inside the store that sends it, so a progress bar goes from empty to full at once and the tick stands still across a request.

## Index
