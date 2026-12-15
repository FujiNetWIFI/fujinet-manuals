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

```
MEMORY SIZE?
RADIO SHACK LEVEL II BASIC
READY
>_
```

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

```
10 REM PROBE: IS THE FUJINET CARD THERE?
20 S=INP(209):PRINT "PORT 209 SAYS";S
30 IF (S AND 126)<>44 THEN PRINT "NO FUJINET CARD.":END
40 PRINT "THE FUJINET CARD IS THERE."
50 PRINT "PORT 210 COUNTS MILLISECONDS:";
60 FOR I=1 TO 5:PRINT INP(210);:FOR D=1 TO 50:NEXT:NEXT:PRINT
70 OUT 209,96:FOR I=0 TO 4
80 IF INP(209)<128 THEN 80
90 C(I)=INP(208):NEXT
100 PRINT "THE CARD CALLS ITSELF ";CHR$(C(0));CHR$(C(1))
110 PRINT "SWITCHED ON:";C(4);"(1 RAM, 2 EI, 4 RS-232)"
120 PRINT "MEMORY FREE:";MEM
```

```
PORT 209 SAYS 44
THE FUJINET CARD IS THERE.
PORT 210 COUNTS MILLISECONDS: 28  146  7  124  241
THE CARD CALLS ITSELF M1
SWITCHED ON: 7 (1 RAM, 2 EI, 4 RS-232)
MEMORY FREE: 47849
READY
>_
```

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

```
MEMORY SIZE?
RADIO SHACK LEVEL II BASIC
READY
>OUT 209,66
READY
>_
```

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

```
10 REM FUJIBUS: ASK THE FUJINET WHAT TIME IT IS
20 DIM P(5),R(99):FOR I=0 TO 5:READ P(I):NEXT
30 DATA 69,73,6,0,0,0
40 S=0:FOR I=0 TO 5:S=S+P(I):IF S>255 THEN S=S-255
50 NEXT:P(4)=S
60 OUT 209,8:OUT 208,192
70 FOR I=0 TO 5:B=P(I):GOSUB 300:NEXT:OUT 208,192
80 GOSUB 400:IF B<>192 THEN 80
90 N=0
100 GOSUB 400:IF B=192 THEN IF N=0 THEN 100 ELSE 200
110 IF B=219 THEN GOSUB 400:IF B=220 THEN B=192 ELSE B=219
120 R(N)=B:N=N+1:GOTO 100
200 IF R(1)<>6 THEN PRINT "THE FUJINET SAID NO.":END
210 PRINT "THE FUJINET SAYS IT IS ";
220 FOR I=6 TO N-1:IF R(I)>0 THEN PRINT CHR$(R(I));
230 NEXT:PRINT:END
300 IF B=192 THEN OUT 208,219:B=220 ELSE IF B=219 THEN OUT 208,219:B=221
310 OUT 208,B:RETURN
400 T=0
410 IF INP(209)<128 THEN T=T+1:IF T<500 THEN 410 ELSE PRINT "NO ANSWER.":END
420 B=INP(208):RETURN
```

```
THE FUJINET SAYS IT IS 2026-12-13T21:12:40+0000
READY
>_
```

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

```
10 REM TERM: A TERMINAL ON THE FUJINET MODEM
15 CLEAR 200
20 FOR I=0 TO 23:READ B:POKE 32512+I,B:NEXT
30 POKE 16526,0:POKE 16527,127
40 OUT 232,0:OUT 233,238:OUT 234,108
50 INPUT "HOST";H$:INPUT "PORT";P$
60 A$="ATNET0"+CHR$(13):GOSUB 300
70 A$="ATDT"+H$+":"+P$+CHR$(13):GOSUB 300
80 PRINT "DIALLED. TYPE AWAY, BREAK TO STOP."
90 K$=INKEY$:IF K$<>"" THEN OUT 235,ASC(K$)
100 IF (INP(234) AND 128)=0 THEN 90
110 C=INP(235):IF C<>10 THEN PRINT CHR$(C);
120 GOTO 90
300 X=USR(VARPTR(A$)):FOR D=1 TO 200:NEXT:RETURN
400 DATA 205,127,10,70,35,94,35,86,4,5,200,219
410 DATA 234,230,64,40,250,26,211,235,19,16,244,201
```

```
>RUN
HOST? 127.0.0.1
PORT? 8147
DIALLED. TYPE AWAY, BREAK TO STOP.
HELLO FROM A TRS-80
```

```
;=====================================================================
; SENDSTR.ASM -- a USR routine for Level II BASIC: send the string
; whose VARPTR is the USR argument out of the RS-232 board, all of it
; in one burst. TERM and WEBGET POKE these 24 bytes in at 7F00h from
; their DATA lines.
;
;   X=USR(VARPTR(A$))
;
; Why: the FujiNet modem takes each burst of bytes as a whole command,
; and BASIC is too slow to send "ATDT..." as one.
;=====================================================================

        ORG     7F00h

        CALL    0A7Fh           ; the ROM: USR's argument into HL
        LD      B,(HL)          ; A$'s descriptor: its length,
        INC     HL
        LD      E,(HL)          ; then where its characters are
        INC     HL
        LD      D,(HL)
        INC     B
        DEC     B
        RET     Z               ; an empty string sends nothing
NEXT:   IN      A,(0EAh)        ; the UART's status: wait until its
        AND     40h             ; transmitter can take a byte
        JR      Z,NEXT
        LD      A,(DE)
        OUT     (0EBh),A        ; and send it
        INC     DE
        DJNZ    NEXT
        RET
```

## 6. A web page from BASIC

```
10 REM WEBGET: A WEB PAGE THROUGH THE FUJINET MODEM
15 CLEAR 300
20 FOR I=0 TO 23:READ B:POKE 32512+I,B:NEXT
30 POKE 16526,0:POKE 16527,127
40 OUT 232,0:OUT 233,238:OUT 234,108
50 INPUT "HOST";H$:INPUT "PORT";P$:INPUT "PAGE";G$
60 C$=CHR$(13):L$=C$+CHR$(10)
70 A$="ATNET0"+C$:GOSUB 300
80 A$="ATDT"+H$+":"+P$+C$:GOSUB 300
90 FOR D=1 TO 1000:NEXT
100 A$="GET "+G$+" HTTP/1.0"+L$+"HOST: "+H$+L$+L$:GOSUB 300
110 T=0
120 IF (INP(234) AND 128)=0 THEN T=T+1:IF T<300 THEN 120 ELSE END
130 C=INP(235):T=0:IF C<>10 THEN PRINT CHR$(C);
140 GOTO 120
300 X=USR(VARPTR(A$)):FOR D=1 TO 200:NEXT:RETURN
400 DATA 205,127,10,70,35,94,35,86,4,5,200,219
410 DATA 234,230,64,40,250,26,211,235,19,16,244,201
```

```
PORT? 8146
PAGE? /FNTEST.TXT
HTTP/1.0 200 OK
SERVER: SIMPLEHTTP/0.6 PYTHON/3.14.10
DATE: SUN, 13 DEC 2026 21:12:37 GMT
CONTENT-TYPE: TEXT/PLAIN
CONTENT-LENGTH: 27
LAST-MODIFIED: SUN, 13 DEC 2026 21:12:35 GMT

FUJINET MODEL I FNTEST OK
NO CARRIER
READY
>_
```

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

```
;=====================================================================
; FNPIPE.ASM -- the FujiNet card's pipe, at ports D0h-D2h.
;
;   D0h  read: the next byte from the FujiNet   write: a byte to it
;   D1h  read: STATUS                           write: CONTROL
;   D2h  read: TICK, which goes up by one every millisecond
;
; STATUS: bit 7 set when a byte is waiting at D0h; bits 6-1 always
; 010110, the card's signature (2Ch, once bits 7 and 0 are masked
; off); bit 0 set when the card's buffer toward the FujiNet is nearly
; full. Writing 08h to CONTROL empties both directions.
;
;   PINIT   is the card there? Carry set if not.
;   PFLUSH  empty both directions
;   PPUT    send A
;   PGET    receive a byte into A, waiting up to DE milliseconds;
;           carry set if none came
;   PWAIT   wait DE milliseconds
;
; The timeouts count TICK, not instructions, so they mean the same on a
; stock 1.77 MHz Model I and on one with a speed-up kit.
;=====================================================================

PDATA   EQU     0D0h
PSTAT   EQU     0D1h
PCTRL   EQU     0D1h
PTICK   EQU     0D2h

STAVAIL EQU     80h             ; STATUS: a byte is waiting
STSIG   EQU     2Ch             ; STATUS: the signature...
STMASK  EQU     7Eh             ; ...in these bits
STFULL  EQU     01h             ; STATUS: hold off a moment
CTFLUSH EQU     08h             ; CONTROL: empty both directions

PINIT:  IN      A,(PSTAT)
        AND     STMASK
        CP      STSIG
        RET     Z               ; equal: carry is clear
        SCF
        RET

PFLUSH: LD      A,CTFLUSH
        OUT     (PCTRL),A
        RET

; STFULL is advice: give the card a few hundred tries, then send anyway.
PPUT:   PUSH    BC
        LD      C,A
        LD      B,0
PPUT1:  IN      A,(PSTAT)
        AND     STFULL
        JR      Z,PPUT2
        DJNZ    PPUT1
PPUT2:  LD      A,C
        OUT     (PDATA),A
        POP     BC
        RET

PGET:   PUSH    BC
        IN      A,(PTICK)
        LD      B,A             ; B: TICK when we last looked
PGET1:  IN      A,(PSTAT)
        RLCA                    ; STAVAIL into carry
        JR      C,PGET2
        CALL    PSPEND          ; time passes...
        JR      NC,PGET1        ; ...but there is some left
        POP     BC
        RET                     ; carry set: nothing came
PGET2:  IN      A,(PDATA)
        POP     BC
        OR      A               ; carry clear: A is the byte
        RET

PWAIT:  PUSH    BC
        IN      A,(PTICK)
        LD      B,A
PWAIT1: CALL    PSPEND
        JR      C,PWAIT2
        LD      A,D
        OR      E
        JR      NZ,PWAIT1
PWAIT2: POP     BC
        RET

; Takes the milliseconds TICK has moved since B off DE, and moves B on.
; Carry set when DE has run out.
PSPEND: IN      A,(PTICK)
        LD      C,A
        SUB     B               ; A: milliseconds gone by
        LD      B,C
        PUSH    HL
        LD      L,A
        LD      H,0
        EX      DE,HL
        OR      A
        SBC     HL,DE           ; what is left, less what went by
        EX      DE,HL
        POP     HL
        RET
```

## 8. Packets in assembly

```
;=====================================================================
; FUJIBUS.ASM -- FujiBus requests through the pipe (FNPIPE.ASM).
;
; A packet is a six-byte header, then its parameters, then its data:
;
;   +0 device      +1 command     +2 the whole packet's length, two
;   +4 checksum    +5 descriptor     bytes, low byte first
;
; The descriptor says what parameters follow: 0 none, 1 to 4 that many
; one-byte parameters, 5 one two-byte parameter, 6 two of them, 7 one
; four-byte parameter. The checksum adds every byte of the packet, the
; checksum itself counted as 0, and folds each carry back in at the
; bottom.
;
; It travels SLIP-framed: a C0h before and after it, and inside it
; every C0h sent as DBh DCh and every DBh as DBh DDh. The reply is a
; packet too, from the same device, with the command 06h (ACK) or 15h
; (NAK) and whatever the command returns as its data.
;
;   FBNEW   start a packet: A = device, C = command, B = descriptor
;   FBBYTE  add A                 FBWORD  add HL, low byte first
;   FBSTR   add the 0-ended string at HL (not its 0)
;   FBCALL  send it and wait for the reply. Carry set: no good reply
;           after three tries. Carry clear: Z for ACK, with HL at the
;           reply's data and BC its length; NZ for NAK.
;
; The program supplies TXBUF (the packet) and RXBUF (the reply, RXMAX
; bytes).
;=====================================================================

SLEND   EQU     0C0h            ; SLIP: a frame's ends
SLESC   EQU     0DBh            ; SLIP: escape
SLEEND  EQU     0DCh            ; ...then this for a C0h
SLEESC  EQU     0DDh            ; ...or this for a DBh
ACK     EQU     06h
TRIES   EQU     3
REPLYMS EQU     3000            ; how long to wait for each reply byte

FBNEW:  LD      (TXBUF),A
        LD      A,C
        LD      (TXBUF+1),A
        LD      A,B
        LD      (TXBUF+5),A
        PUSH    HL
        LD      HL,TXBUF+6
        LD      (TXEND),HL
        POP     HL
        RET

FBBYTE: PUSH    HL
        LD      HL,(TXEND)
        LD      (HL),A
        INC     HL
        LD      (TXEND),HL
        POP     HL
        RET

FBWORD: LD      A,L
        CALL    FBBYTE
        LD      A,H
        JR      FBBYTE

FBSTR:  LD      A,(HL)
        OR      A
        RET     Z
        CALL    FBBYTE
        INC     HL
        JR      FBSTR

; The checksum of BC bytes at HL, into A.
FBSUM:  PUSH    DE
        LD      D,0
FBSUM1: LD      A,B
        OR      C
        JR      Z,FBSUM2
        LD      A,D
        ADD     A,(HL)
        ADC     A,0             ; the carry, folded back in
        LD      D,A
        INC     HL
        DEC     BC
        JR      FBSUM1
FBSUM2: LD      A,D
        POP     DE
        RET

FBCALL: LD      A,TRIES
        LD      (TRIESLEFT),A
FBCAL1: CALL    FBSEND
        CALL    FBRECV
        CALL    NC,FBCHECK
        JR      NC,FBCAL2
        CALL    PFLUSH          ; lost our place: start clean, ask again
        LD      HL,TRIESLEFT
        DEC     (HL)
        JR      NZ,FBCAL1
        SCF
        RET
FBCAL2: LD      HL,-6           ; the data follows the reply's header
        ADD     HL,BC
        LD      B,H
        LD      C,L
        LD      HL,RXBUF+6
        LD      A,(RXBUF+1)
        CP      ACK             ; Z for ACK; carry clear, as A >= 06h
        RET

; Fills in the length and checksum, then sends TXBUF framed.
FBSEND: LD      HL,(TXEND)
        LD      DE,TXBUF
        OR      A
        SBC     HL,DE
        LD      B,H
        LD      C,L             ; BC: the packet's length
        LD      (TXBUF+2),BC
        XOR     A
        LD      (TXBUF+4),A
        PUSH    BC
        LD      HL,TXBUF
        CALL    FBSUM
        LD      (TXBUF+4),A
        POP     BC
        LD      HL,TXBUF
        LD      A,SLEND
        CALL    PPUT
FBSEN1: LD      A,B
        OR      C
        JR      Z,FBSEN3
        LD      A,(HL)
        CP      SLEND
        JR      NZ,FBSEN2
        LD      A,SLESC
        CALL    PPUT
        LD      A,SLEEND
        JR      FBSEN9
FBSEN2: CP      SLESC
        JR      NZ,FBSEN9
        CALL    PPUT
        LD      A,SLEESC
FBSEN9: CALL    PPUT
        INC     HL
        DEC     BC
        JR      FBSEN1
FBSEN3: LD      A,SLEND
        JP      PPUT

; Gathers one frame into RXBUF, BC its length once unescaped. Carry
; set if the FujiNet goes quiet, or the frame won't fit.
FBRECV: LD      DE,REPLYMS
        CALL    PGET
        RET     C
        CP      SLEND
        JR      NZ,FBRECV       ; whatever came before the frame
        LD      HL,RXBUF
        LD      BC,0
FBREC1: LD      DE,REPLYMS
        CALL    PGET
        RET     C
        CP      SLEND
        JR      NZ,FBREC2
        LD      A,B
        OR      C
        JR      Z,FBREC1        ; an end, then a start: keep going
        RET                     ; carry clear (OR A above)
FBREC2: CP      SLESC
        JR      NZ,FBREC3
        LD      DE,REPLYMS
        CALL    PGET
        RET     C
        CP      SLEEND
        LD      A,SLEND
        JR      Z,FBREC3
        LD      A,SLESC
FBREC3: LD      (HL),A
        INC     HL
        INC     BC
        PUSH    HL
        LD      HL,RXMAX
        OR      A
        SBC     HL,BC
        POP     HL
        JR      NC,FBREC1
        RET                     ; carry set: too long

; Is RXBUF (BC long) a sound reply from the device we asked? Carry set
; if its length field, its device or its checksum is wrong.
FBCHECK: LD     HL,5
        OR      A
        SBC     HL,BC
        CCF
        RET     C               ; shorter than a header
        LD      HL,(RXBUF+2)
        OR      A
        SBC     HL,BC
        SCF
        RET     NZ
        LD      A,(TXBUF)
        LD      HL,RXBUF
        CP      (HL)
        SCF
        RET     NZ
        LD      A,(RXBUF+4)
        LD      D,A
        XOR     A
        LD      (RXBUF+4),A
        PUSH    BC
        LD      HL,RXBUF
        CALL    FBSUM
        POP     BC
        CP      D
        SCF
        RET     NZ
        OR      A
        RET

TXEND:  DEFW    0
TRIESLEFT: DEFB 0
```

FUJIINFO asks C4H (adapter config: SSID at 0, host name at 33, version at 125, IP text at
140, MAC text at 204, 240 bytes), F4H (host slots, 8 × 32) and F2H (drive slots, 8 × 38:
host slot, mode 1 read 2 write 40H mounted, name):

```
NETWORK  HOME-NETWORK           ADDRESS  192.168.1.42
FIRMWARE V1.6-7BCC170AC         MAC      24:0A:C4:5E:71:80

HOST SLOTS
1 SD                           5 FUJINET.ATARI8BIT.NET
2 FUJINET.ONLINE               6 ATARIONLINE.EU
3 APPS.IRATA.ONLINE            7 FUJINET.PL
4 FUJINET.DILLER.ORG           8 TNFS.ABBUC.SOCIAL

DRIVE SLOTS
1 R/O FUJIINFO.DSK             5 EMPTY
2 R/O LDOS531.DSK              6 EMPTY
3 EMPTY                        7 EMPTY
4 EMPTY                        8 EMPTY

PRESS RESET.
```

The full listing, and the console routines it uses, are in `listings/asm/`.

## 9. The network device

| Code | Command | Parameters, data, reply |
|---|---|---|
| 4FH 'O' | OPEN | mode (4 read, 8 write, 12 both), translation (0); data the device spec, `N1:TCP://HOST:PORT` |
| 57H 'W' | WRITE | count (2 bytes); data the bytes |
| 53H 'S' | STATUS | replies waiting (2), connected, error |
| 52H 'R' | READ | count (2); replies the bytes |
| 43H 'C' | CLOSE | — |

```
;=====================================================================
; NETCAT.ASM -- a TCP connection on the FujiNet's network device N1:
; what you type goes out, what comes back goes on the screen. BREAK
; hangs up.
;
; Five FujiBus commands do it all, every one to device 71h (N1:):
;   'O' OPEN    params: mode 12 (read and write), translation 0;
;               data: "N1:TCP://host:port"
;   'W' WRITE   param: the length (two bytes); data: the bytes
;   'S' STATUS  no params; replies bytes waiting (two bytes),
;               connected, error
;   'R' READ    param: how many (two bytes); replies the bytes
;   'C' CLOSE
;=====================================================================

        ORG     5200h

NET1    EQU     71h             ; the network device N1:
RXMAX   EQU     600

START:  DI                      ; the ROM's interrupt vector is EI;RET
        LD      SP,STACK
        CALL    CLS
        CALL    PRINT
        DEFB    "NETCAT FOR THE FUJINET MODEL I CARD",13,0
        CALL    PINIT
        JR      NC,ASK
        CALL    PRINT
        DEFB    "NO FUJINET CARD AT D0H.",13,0
        JP      EXIT

ASK:    CALL    PFLUSH
        CALL    PRINT
        DEFB    "CONNECT TO (HOST:PORT)? ",0
        LD      HL,LINE
        LD      B,60
        CALL    GETLINE
        JP      C,EXIT          ; BREAK
        LD      A,B
        OR      A
        JR      Z,ASK
        LD      (LINELEN),A
        LD      HL,PREFIX       ; SPEC = "N1:TCP://" + the line
        LD      DE,SPEC
        LD      BC,PREFLEN
        LDIR
        LD      HL,LINE
        LD      A,(LINELEN)
        LD      C,A
        LD      B,0
        LDIR
        XOR     A
        LD      (DE),A

        LD      A,NET1          ; OPEN
        LD      C,'O'
        LD      B,2             ; two one-byte params
        CALL    FBNEW
        LD      A,12            ; read and write
        CALL    FBBYTE
        XOR     A               ; no translation
        CALL    FBBYTE
        LD      HL,SPEC
        CALL    FBSTR
        CALL    FBCALL
        JP      C,LOST
        JR      Z,OPENED
        CALL    PRINT
        DEFB    "THE FUJINET COULDN'T OPEN IT.",13,0
        JP      ASK
OPENED: CALL    PRINT
        DEFB    "CONNECTED. BREAK HANGS UP.",13,0

LOOP:   CALL    KEYSCAN
        OR      A
        JR      Z,POLL
        CP      1
        JP      Z,HANGUP        ; BREAK
        LD      (KEY),A
        LD      A,NET1          ; WRITE the key
        LD      C,'W'
        LD      B,5             ; one two-byte param
        CALL    FBNEW
        LD      HL,1
        CALL    FBWORD
        LD      A,(KEY)
        CALL    FBBYTE
        CALL    FBCALL
        JP      C,LOST

POLL:   LD      A,NET1          ; STATUS
        LD      C,'S'
        LD      B,0
        CALL    FBNEW
        CALL    FBCALL
        JP      C,LOST
        LD      E,(HL)          ; bytes waiting
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      A,D
        OR      E
        JR      NZ,READ
        LD      A,(HL)          ; nothing waiting: still connected?
        OR      A
        JR      NZ,LOOP
        CALL    PRINT
        DEFB    13,"THE OTHER END HUNG UP.",13,0
        JR      CLOSE

READ:   LD      HL,256          ; no more than 256 at a time
        OR      A
        SBC     HL,DE
        JR      NC,READ1
        LD      DE,256
READ1:  EX      DE,HL
        LD      A,NET1          ; READ
        LD      C,'R'
        LD      B,5
        CALL    FBNEW
        CALL    FBWORD
        CALL    FBCALL
        JP      C,LOST
        JP      NZ,LOOP
SHOW:   LD      A,B
        OR      C
        JP      Z,LOOP
        LD      A,(HL)
        CP      10              ; the Model I's ENTER already moved down
        CALL    NZ,CONOUT
        INC     HL
        DEC     BC
        JR      SHOW

HANGUP: CALL    PRINT
        DEFB    13,"HANGING UP.",13,0
CLOSE:  LD      A,NET1          ; CLOSE
        LD      C,'C'
        LD      B,0
        CALL    FBNEW
        CALL    FBCALL
        JP      EXIT

LOST:   CALL    PRINT
        DEFB    13,"THE FUJINET STOPPED ANSWERING.",13,0
        JP      EXIT

PREFIX: DEFB    "N1:TCP://"
PREFLEN EQU     $-PREFIX
KEY:    DEFB    0
LINELEN: DEFB   0

        INCLUDE "console.asm"
        INCLUDE "fnpipe.asm"
        INCLUDE "fujibus.asm"

LINE:   DEFS    64
SPEC:   DEFS    80
TXBUF:  DEFS    300
RXBUF:  DEFS    RXMAX+8
        DEFS    128
STACK:
```

```
NETCAT FOR THE FUJINET MODEL I CARD
CONNECT TO (HOST:PORT)? 127.0.0.1:8147
CONNECTED. BREAK HANGS UP.
HELLO FROM Z80
```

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

```c
/*
 * NETCAT.C -- a TCP connection on the FujiNet's N1: through
 * fujinet-lib: what you type goes out, what comes back goes on the
 * screen. BREAK hangs up.
 *
 *   zcc +trs80 -subtype=disk -create-app -lndos netcat.c fujinet.trs80m1.lib
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <conio.h>
#include <fujinet-network.h>

#define BREAK 1
#define PASSES 40     /* keyboard looks between network looks */

static char spec[96] = "N1:TCP://";
static char line[64];
static uint8_t buf[256];

int main(void)
{
  uint16_t waiting;
  uint8_t connected, error;
  int16_t got, i;
  int key;
  char out;
  uint8_t passes = 0;

  clrscr();
  printf("NETCAT IN C FOR THE FUJINET MODEL I CARD\n");
  network_init();
  printf("CONNECT TO (HOST:PORT)? ");
  fgets(line, sizeof line, stdin);
  line[strcspn(line, "\r\n")] = 0;
  strcat(spec, line);

  if (network_open(spec, 12, 0) != FN_ERR_OK) {    /* 12: read and write */
    printf("THE FUJINET COULDN'T OPEN IT.\n");
    return 1;
  }
  printf("CONNECTED. BREAK HANGS UP.\n");

  for (;;) {
    key = getk();
    if (key == BREAK) {
      printf("\nHANGING UP.\n");
      break;
    }
    if (key) {
      out = key;
      network_write(spec, &out, 1);
    }
    /* A network call takes the stock Model I tens of milliseconds, and a
       key pressed and let go meanwhile is never seen: look at the
       keyboard far more often than at the network. */
    if (++passes < PASSES)
      continue;
    passes = 0;
    if (network_status(spec, &waiting, &connected, &error) != FN_ERR_OK)
      break;
    if (waiting) {
      got = network_read(spec, buf, waiting > sizeof buf ? sizeof buf : waiting);
      for (i = 0; i < got; i++)
        if (buf[i] != '\n')            /* the Model I's ENTER already moved down */
          putchar(buf[i] == '\r' ? '\n' : toupper(buf[i]));
    } else if (!connected) {
      printf("\nTHE OTHER END HUNG UP.\n");
      break;
    }
  }
  network_close(spec);
  return 0;
}
```

```
NETCAT IN C FOR THE FUJINET MODEL I CARD
CONNECT TO (HOST:PORT)? 127.0.0.1:8147
CONNECTED. BREAK HANGS UP.
HELLO FROM C
```

## 11. JSON and disks in C

```json
{
  "place": "Fort Worth, Texas",
  "now": { "temp": 71, "sky": "Clear", "wind": "S 10 mph" },
  "days": [
    { "day": "Monday",    "high": 75, "low": 52, "sky": "Sunny" },
    { "day": "Tuesday",   "high": 68, "low": 49, "sky": "Rain" },
    { "day": "Wednesday", "high": 70, "low": 51, "sky": "Clouds" }
  ]
}
```

```c
/*
 * WEATHER.C -- fetch a JSON document over HTTP and let the FujiNet's
 * JSON parser pick fields out of it: the Model I never sees the JSON.
 *
 *   OPEN   N1:HTTP://host/path, mode 4 (read)
 *   PARSE  the FujiNet reads the whole reply and parses it
 *   QUERY  /now/temp, /days/0/day ... each answer is plain text
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <conio.h>
#include <fujinet-network.h>

static char url[96] = "N1:HTTP://";
static char line[64];
static char query[32];
static char value[64];

/* One field: the query's answer, or "?" when it has none, in upper
   case: a stock Model I has no lower case to show. */
static const char *field(const char *path)
{
  char *ch;

  if (network_json_query(url, path, value) <= 0)
    strcpy(value, "?");
  for (ch = value; *ch; ch++)
    *ch = toupper(*ch);
  return value;
}

int main(void)
{
  uint8_t day;

  clrscr();
  printf("WEATHER: JSON, PARSED BY THE FUJINET\n");
  network_init();
  printf("FROM (HOST/PATH)? ");
  fgets(line, sizeof line, stdin);
  line[strcspn(line, "\r\n")] = 0;
  strcat(url, line);

  if (network_open(url, 4, 0) != FN_ERR_OK) {      /* 4: read */
    printf("THE FUJINET COULDN'T OPEN IT.\n");
    return 1;
  }
  if (network_json_parse(url) != FN_ERR_OK) {
    printf("THAT ISN'T JSON.\n");
    network_close(url);
    return 1;
  }

  printf("\n%s\n", field("/place"));
  printf("NOW:  %s, ", field("/now/sky"));
  printf("%s DEGREES, ", field("/now/temp"));
  printf("WIND %s\n\n", field("/now/wind"));

  for (day = 0; day < 3; day++) {
    sprintf(query, "/days/%u/day", day);
    printf("%-10s", field(query));
    sprintf(query, "/days/%u/sky", day);
    printf("%-8s", field(query));
    sprintf(query, "/days/%u/high", day);
    printf("HIGH %s  ", field(query));
    sprintf(query, "/days/%u/low", day);
    printf("LOW %s\n", field(query));
  }
  network_close(url);
  printf("\nWEATHER DONE.\n");
  return 0;
}
```

```
WEATHER: JSON, PARSED BY THE FUJINET
FROM (HOST/PATH)? 127.0.0.1:8146/WEATHER.JSON

FORT WORTH, TEXAS
NOW:  CLEAR, 71 DEGREES, WIND S 10 MPH

MONDAY    SUNNY   HIGH 75  LOW 52
TUESDAY   RAIN    HIGH 68  LOW 49
WEDNESDAY CLOUDS  HIGH 70  LOW 51

WEATHER DONE.
```

```c
/*
 * MOUNTER.C -- put a disk image into a drive the way CONFIG does: pick a
 * host slot, walk its directories by number, choose an image and a
 * drive, mount it. Nothing is typed but numbers, which matters on a
 * Model I that has no lower case and a host whose names do.
 *
 *   READ_HOST_SLOTS, MOUNT_HOST, OPEN_DIRECTORY, READ_DIR_ENTRY,
 *   CLOSE_DIRECTORY, SET_DEVICE_FULLPATH, MOUNT_IMAGE, READ_DEVICE_SLOTS
 */
#include <stdio.h>
#include <string.h>
#include <ctype.h>
#include <conio.h>
#include <fujinet-fuji.h>

#define PAGE 9         /* entries shown, numbered 1-9 */
#define NAMELEN 36

static HostSlot hosts[8];
static DeviceSlot drives[8];
static char names[PAGE][NAMELEN + 1];
static char path[128];
static char answer[8];

/* Prints a name from the FujiNet in upper case: a stock Model I has no
   lower case to show. */
static void show(const char *name)
{
  while (*name)
    putchar(toupper(*name++));
}

/* A number from the keyboard, 0 if it isn't one between 1 and top. */
static uint8_t ask(const char *question, uint8_t top)
{
  uint8_t pick;

  printf("%s", question);
  fgets(answer, sizeof answer, stdin);
  pick = answer[0] - '0';
  return pick >= 1 && pick <= top ? pick : 0;
}

int main(void)
{
  uint8_t i, count, host, pick, drive;

  clrscr();
  printf("MOUNTER\n");
  if (!fuji_get_host_slots(hosts, 8)) {
    printf("THE FUJINET DIDN'T ANSWER.\n");
    return 1;
  }
  for (i = 0; i < 8; i++) {
    printf("%u ", i + 1);
    show((char *) hosts[i]);
    putchar('\n');
  }
  while (!(host = ask("HOST SLOT (1-8)? ", 8)))
    ;
  host--;
  if (!fuji_mount_host_slot(host)) {
    printf("THAT HOST WON'T ANSWER.\n");
    return 1;
  }

  strcpy(path, "/");
  for (;;) {
    if (!fuji_open_directory2(host, path, "")) {
      printf("NO SUCH DIRECTORY.\n");
      return 1;
    }
    for (count = 0; count < PAGE; count++) {
      if (!fuji_read_directory(NAMELEN, 0, names[count]) ||
          names[count][0] == FUJI_DIR_EOF)
        break;
      names[count][NAMELEN] = 0;
    }
    fuji_close_directory();

    printf("\n");
    show(path);
    putchar('\n');
    for (i = 0; i < count; i++) {
      printf("%u ", i + 1);
      show(names[i]);
      putchar('\n');
    }
    if (!count)
      return 1;
    while (!(pick = ask("WHICH? ", count)))
      ;
    strcat(path, names[pick - 1]);
    if (path[strlen(path) - 1] != '/')
      break;                          /* a file, not a directory */
  }

  while (!(drive = ask("INTO WHICH DRIVE SLOT (1-8)? ", 8)))
    ;
  drive--;
  if (!fuji_set_device_filename(1, host, drive, path) ||   /* 1: read only */
      !fuji_mount_disk_image(drive, 1)) {
    printf("IT WOULDN'T MOUNT.\n");
    return 1;
  }

  fuji_get_device_slots(drives, 8);
  printf("\nDRIVE SLOTS NOW\n");
  for (i = 0; i < 4; i++) {
    printf("%u ", i + 1);
    show(drives[i].file[0] ? (char *) drives[i].file : "EMPTY");
    putchar('\n');
  }
  printf("MOUNTER DONE.\n");
  return 0;
}
```

```
WHICH? 2

/TRS80/
1 LDOS531.DSK
2 NEWDOS80.DSK
3 TRSDOS23.DSK
WHICH? 2
INTO WHICH DRIVE SLOT (1-8)? 3

DRIVE SLOTS NOW
1 MOUNTER.DSK
2 EMPTY
3 NEWDOS80.DSK
4 EMPTY
MOUNTER DONE.
```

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
