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

```basic
10 REM PROBE: FIND THE FUJINET CARD
20 D=49664:S=49665
30 IF (PEEK(S) AND 126)<>44 THEN PRINT "NO CARD":END
40 PRINT "FUJINET CARD FOUND"
50 POKE S,8:POKE S,96:REM FLUSH, THEN INFO
60 FOR I=1 TO 6:T=0
70 IF PEEK(S)>127 THEN 100
80 T=T+1:IF T<200 THEN 70
90 PRINT "NO ANSWER":END
100 B(I)=PEEK(D):NEXT
110 PRINT "ID ";CHR$(B(1));CHR$(B(2))
120 N$(0)="RAM 2000":N$(1)="RAM 4000"
130 N$(2)="RAM 6000":N$(3)="FLOPPY"
140 M=1:FOR J=0 TO 3:A$="OFF"
150 IF B(5) AND M THEN A$="ON"
160 IF B(4) AND M THEN A$=A$+" (DIP)"
170 IF (B(3) AND M)=0 THEN IF A$="ON" THEN A$="ON*"
180 PRINT N$(J);"  ";A$:M=M*2:NEXT
190 L$="24X24":IF B(6) AND 1 THEN L$="48X12"
200 IF B(6) AND 4 THEN L$="32X28"
210 IF B(6) AND 2 THEN L$=L$+" COLOR"
220 PRINT "SCREEN ";L$
```

```
FUJINET CARD FOUND
ID C1
RAM 2000  ON
RAM 4000  ON
RAM 6000  ON
FLOPPY  ON
SCREEN 24X24

OK
_
```

### Program 2: POKETEST

BASIC's POKE is `STA ($11),Y` with Y=0: on an NMOS 6502 it reads its target first. A POKE
to $C200 takes a waiting byte:

```basic
10 REM POKETEST: DOES A POKE EAT A REPLY BYTE?
20 D=49664:S=49665
30 FOR K=0 TO 1
40 POKE S,8:POKE S,96:REM FLUSH, THEN INFO
50 FOR I=1 TO 100:NEXT
60 IF K=1 THEN POKE D,0
70 N=0
80 IF PEEK(S)<128 THEN 100
90 X=PEEK(D):N=N+1:GOTO 80
100 PRINT "POKES";K;"  BYTES";N
110 NEXT
```

```
POKES 0   BYTES 6
POKES 1   BYTES 5

OK
_
```

The cure: FLUSH (`POKE 49665,8`), send the whole request, then read.

### Program 3: FUJIBUS (the host slots, by hand)

```basic
10 REM FUJIBUS: THE HOST SLOTS, BY HAND
20 DIM P(80),R(300):D=49664:S=49665
30 REM FUJI DEVICE (112), READ HOST SLOTS (244)
40 P(0)=112:P(1)=244:P(5)=0:L=6:GOSUB 1000
50 IF E OR R(1)<>6 THEN PRINT "NO GOOD REPLY":END
60 FOR H=0 TO 7:H$=""
70 FOR C=0 TO 31:B=R(6+H*32+C)
80 IF B>0 THEN H$=H$+CHR$(B)
90 NEXT C:IF H$="" THEN H$="(EMPTY)"
100 PRINT H+1;H$:NEXT H
110 END
1000 REM SEND P(0) TO P(L-1); REPLY IN R(0) TO R(N-1)
1010 P(2)=L:P(3)=0:P(4)=0:C=0
1020 FOR I=0 TO L-1:C=C+P(I)
1030 IF C>255 THEN C=C-255
1040 NEXT:P(4)=C
1050 POKE S,8:POKE D,192:REM FLUSH, THEN SLIP'S END
1060 FOR I=0 TO L-1:B=P(I)
1070 IF B=192 THEN POKE D,219:B=220
1080 IF B=219 THEN POKE D,219:B=221
1090 POKE D,B:NEXT:POKE D,192
1100 E=0:N=0
1110 GOSUB 1200:IF E THEN RETURN
1120 IF B<>192 THEN 1110
1130 GOSUB 1200:IF E THEN RETURN
1140 IF B=192 THEN IF N=0 THEN 1130
1150 IF B=192 THEN RETURN
1160 IF B=219 THEN GOSUB 1200:B=192-27*(B=221)
1170 R(N)=B:N=N+1:GOTO 1130
1200 REM ONE BYTE INTO B, OR E=1 AFTER A WHILE
1210 T=0
1220 IF PEEK(S)>127 THEN B=PEEK(D):RETURN
1230 T=T+1:IF T<300 THEN 1220
1240 E=1:RETURN
```

```
 1 SD
 2 fujinet.online
 3 apps.irata.online
 4 fujinet.diller.org
 5 (EMPTY)
 6 (EMPTY)
 7 (EMPTY)
 8 (EMPTY)

OK
_
```

### Program 4: WEBGET

OPEN $4F (descriptor 2: mode 4 read, translation 0; data the address), STATUS $53 (reply:
bytes waiting, connected, error), READ $52 (descriptor 5: how many), CLOSE $43.

```basic
10 REM WEBGET: READ A WEB PAGE OVER FUJIBUS
20 DIM P(80),R(600):D=49664:S=49665
30 U$="N1:HTTPS://APPS.IRATA.ONLINE/OSI/MANUAL/HELLO.TXT"
40 REM OPEN N1 (113,79): READ (4), AS IT IS (0)
50 P(0)=113:P(1)=79:P(5)=2:P(6)=4:P(7)=0
60 FOR I=1 TO LEN(U$):P(7+I)=ASC(MID$(U$,I,1))
70 NEXT:L=8+LEN(U$):GOSUB 1000
80 IF E OR R(1)<>6 THEN PRINT "OPEN FAILED":END
90 REM STATUS (83) UNTIL BYTES ARE WAITING
100 FOR K=1 TO 20:P(1)=83:P(5)=0:L=6:GOSUB 1000
110 W=R(6)+256*R(7):IF W>0 THEN 140
120 FOR I=1 TO 200:NEXT:NEXT K
130 PRINT "NOTHING CAME":GOTO 220
140 REM READ (82) W BYTES: ONE 16-BIT PARAMETER
150 IF W>512 THEN W=512
160 P(1)=82:P(5)=5:P(6)=W-256*INT(W/256)
170 P(7)=INT(W/256):L=8:GOSUB 1000
180 FOR I=6 TO N-1:B=R(I)
190 IF B=13 THEN PRINT
200 IF B>31 THEN PRINT CHR$(B);
210 NEXT
220 P(1)=67:P(5)=0:L=6:GOSUB 1000:REM CLOSE
230 END
1000 REM SEND P(0) TO P(L-1); REPLY IN R(0) TO R(N-1)
1010 P(2)=L:P(3)=0:P(4)=0:C=0
1020 FOR I=0 TO L-1:C=C+P(I)
1030 IF C>255 THEN C=C-255
1040 NEXT:P(4)=C
1050 POKE S,8:POKE D,192:REM FLUSH, THEN SLIP'S END
1060 FOR I=0 TO L-1:B=P(I)
1070 IF B=192 THEN POKE D,219:B=220
1080 IF B=219 THEN POKE D,219:B=221
1090 POKE D,B:NEXT:POKE D,192
1100 E=0:N=0
1110 GOSUB 1200:IF E THEN RETURN
1120 IF B<>192 THEN 1110
1130 GOSUB 1200:IF E THEN RETURN
1140 IF B=192 THEN IF N=0 THEN 1130
1150 IF B=192 THEN RETURN
1160 IF B=219 THEN GOSUB 1200:B=192-27*(B=221)
1170 R(N)=B:N=N+1:GOTO 1130
1200 REM ONE BYTE INTO B, OR E=1 AFTER A WHILE
1210 T=0
1220 IF PEEK(S)>127 THEN B=PEEK(D):RETURN
1230 T=T+1:IF T<300 THEN 1220
1240 E=1:RETURN
```

```
HELLO FROM THE WEB.
THIS PAGE CAME OVER
FUJINET TO A C1P.

OK
_
```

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

```basic
10 REM WEATHER, IN FUJINET BASIC FOR OS-65D 3.3
20 U$="N:HTTPS://APPS.IRATA.ONLINE/OSI/MANUAL/WEATHER.JSON"
30 DISK!"NOPEN 1,U$,4,0"
40 DISK!"NJSONPARSE 1"
50 DISK!"NJSONQUERY 1,P$,/PLACE"
60 DISK!"NJSONQUERY 1,S$,/NOW/SKY"
70 DISK!"NJSONQUERY 1,T$,/NOW/TEMP"
80 PRINT P$:PRINT "NOW ";S$;", ";T$;" F"
90 FOR I=0 TO 2:Q$="/DAYS/"+MID$(STR$(I),2)+"/"
100 R$=Q$+"DAY":DISK!"NJSONQUERY 1,D$,R$"
110 R$=Q$+"SKY":DISK!"NJSONQUERY 1,K$,R$"
120 R$=Q$+"HIGH":DISK!"NJSONQUERY 1,H$,R$"
130 R$=Q$+"LOW":DISK!"NJSONQUERY 1,L$,R$"
140 PRINT D$;" ";K$;" ";H$;"/";L$
150 NEXT
160 DISK!"NCLOSE 1"
```

```
Fort Worth, Texas
NOW Clear, 71 F
Monday Sunny 75/52
Tuesday Rain 68/49
Wednesday Clouds 70/51

Ok
```

All in capitals, as the C1P types: the FujiNet finds JSON's names whatever their case
(`/NOW/TEMP` finds `now`/`temp`), but a web path cares, so this `WEATHER.JSON` is the copy on
`APPS.IRATA.ONLINE`, whose folders are in capitals.

## C. 6502 assembly language

ca65/ld65 at $2000 with `c1p.cfg`; `mk65d.py boot` (tschak909/fujinet-firmware `osic1p-dev`,
`pico/osic1p/tools`) puts the card's loader `boot.s` (`pico/osic1p/client`) in track 0 and
the program after it. Boot it from slot 1. The disks are in `OSI/MANUAL/` on
`APPS.IRATA.ONLINE`: `FUJIINFO.65D`, `NETCAT.65D`, `NETCATC.65D`, `WEATHER.65D`,
`MOUNTER.65D`, `BOOTDISK.65D`, `INDEX.65D`.

```asm
;=====================================================================
; PIPE.INC -- the card's pipe to the FujiNet, at $C200.
;
;   $C200  read: the next byte from the FujiNet (GETC)
;          write: a byte to the FujiNet (PUTC)
;   $C201  read: STATUS. Bit 7: a byte is waiting. Bit 0: the way out
;          is full. Bits 6-1 are always 010110 ($2C): the card's mark.
;          write: CONTROL. $08 empties the pipe both ways (FLUSH).
;   $C202  read: TICK, a count that goes up 1000 times a second
;
; A read of $C200 takes a byte away, so the pipe is only ever read
; with LDA or BIT absolute, and written with STA absolute. An NMOS
; 6502 makes a stray read of the address in STA abs,X, STA (zp),Y,
; and an indexed read that crosses a page; a stray read of $C200
; loses a byte.
;
;   pipe_find  carry clear when the card answers; the pipe is emptied
;   pipe_put   send A. Keeps X and Y
;   pipe_get   A = the next byte, carry clear; carry set when none
;              came in PIPE_WAIT ms. Keeps Y
;=====================================================================

PIPE_DATA   = $C200
PIPE_STATUS = $C201
PIPE_TICK   = $C202
ST_AVAIL    = $80
ST_MARK     = $2C
ST_MARKMASK = $7E
ST_FULL     = $01
CTL_FLUSH   = $08
PIPE_WAIT   = 3000

.segment "ZEROPAGE"
waitms: .res 2                  ; milliseconds left
lastms: .res 1                  ; TICK when last looked at
gone:   .res 1                  ; milliseconds since then

.segment "CODE"

pipe_find:
        lda PIPE_STATUS
        and #ST_MARKMASK
        cmp #ST_MARK
        bne @none
        lda #CTL_FLUSH
        sta PIPE_STATUS
        clc
        rts
@none:  sec
        rts

pipe_put:
        pha
@full:  lda PIPE_STATUS
        and #ST_FULL
        bne @full
        pla
        sta PIPE_DATA
        rts

pipe_get:
        lda #<PIPE_WAIT
        sta waitms
        lda #>PIPE_WAIT
        sta waitms+1
        lda PIPE_TICK
        sta lastms
@poll:  lda PIPE_STATUS
        bmi @have
        lda PIPE_TICK           ; has a millisecond gone by?
        cmp lastms
        beq @poll
        tax
        sec
        sbc lastms              ; how many
        stx lastms
        sta gone
        lda waitms
        sec
        sbc gone
        sta waitms
        lda waitms+1
        sbc #0
        sta waitms+1
        bcs @poll               ; time left
        sec
        rts
@have:  lda PIPE_DATA
        clc
        rts
```

```asm
;=====================================================================
; FUJIBUS.INC -- FujiBus requests over the pipe.
;
; A packet is a 6-byte head, then its parameters and data:
;   device, command, length (16 bits, the whole packet), checksum,
;   descriptor (what parameters follow: 0 none, 1-4 that many bytes,
;   5 one 16-bit number).
; The checksum adds every byte, each carry added back in, with the
; checksum byte taken as 0. The packet goes SLIP-framed: $C0 at each
; end, a $C0 inside sent as $DB $DC and a $DB as $DB $DD. The reply
; comes back the same way; its command byte is ACK ($06) or NAK ($15).
;
;   bus_new   start a packet: A = device, X = command, Y = descriptor
;   bus_byte  add A to it. Keeps X and Y
;   bus_text  add the 0-ended text at (txt), not the 0
;   bus_call  send it and take the reply, asking up to 3 times. Carry
;             set: no good reply. Carry clear: Z set on ACK; the reply's
;             data is at REPLY+6 and replen is its length
;=====================================================================

SLIP_END  = $C0
SLIP_ESC  = $DB
SLIP_EEND = $DC
SLIP_EESC = $DD
ACK       = $06
TRIES     = 3
REPLY_PAGES = 4                 ; the reply buffer holds 1K

.segment "ZEROPAGE"
rptr:   .res 2                  ; where the next reply byte goes
replen: .res 2
bysave: .res 1

.segment "BSS"
PACKET: .res 256
REPLY:  .res REPLY_PAGES * 256
paklen: .res 1
tries:  .res 1
sum:    .res 1

.segment "CODE"

bus_new:
        sta PACKET
        stx PACKET+1
        sty PACKET+5
        lda #6
        sta paklen
        rts

bus_byte:
        sty bysave
        ldy paklen
        sta PACKET,y
        inc paklen
        ldy bysave
        rts

bus_text:
        ldy #0
@next:  lda (txt),y
        beq @done
        jsr bus_byte
        iny
        bne @next
@done:  rts

; Length and checksum into the head, then out it goes, framed.
bus_send:
        lda paklen
        sta PACKET+2
        lda #0
        sta PACKET+3
        sta PACKET+4
        ldy #0
@add:   clc
        adc PACKET,y
        adc #0                  ; the carry, added back in
        iny
        cpy paklen
        bne @add
        sta PACKET+4
        lda #SLIP_END
        jsr pipe_put
        ldy #0
@byte:  lda PACKET,y
        cmp #SLIP_END
        bne @notend
        lda #SLIP_ESC
        jsr pipe_put
        lda #SLIP_EEND
        bne @put
@notend: cmp #SLIP_ESC
        bne @put
        jsr pipe_put
        lda #SLIP_EESC
@put:   jsr pipe_put
        iny
        cpy paklen
        bne @byte
        lda #SLIP_END
        jmp pipe_put

; One frame into REPLY, replen long. Carry set if nothing came in
; time or the frame was too long.
bus_recv:
@hunt:  jsr pipe_get
        bcs @fail
        cmp #SLIP_END
        bne @hunt               ; anything before the frame
        lda #<REPLY
        sta rptr
        lda #>REPLY
        sta rptr+1
        lda #0
        sta replen
        sta replen+1
@next:  jsr pipe_get
        bcs @fail
        cmp #SLIP_END
        bne @data
        lda replen
        ora replen+1
        beq @next               ; two ENDs in a row
        clc
        rts
@data:  cmp #SLIP_ESC
        bne @keep
        jsr pipe_get
        bcs @fail
        cmp #SLIP_EEND
        bne @wasesc
        lda #SLIP_END
        bne @keep
@wasesc: lda #SLIP_ESC
@keep:  ldy #0
        sta (rptr),y
        inc rptr
        bne @count
        inc rptr+1
@count: inc replen
        bne @room
        inc replen+1
@room:  lda replen+1
        cmp #REPLY_PAGES
        bcc @next
@fail:  sec
        rts

; Is REPLY a good answer to PACKET? Its length field, its device and
; its checksum. Carry clear when it is.
bus_check:
        lda replen+1
        bne @big
        lda replen
        cmp #6
        bcc @bad
@big:   lda REPLY+2
        cmp replen
        bne @bad
        lda REPLY+3
        cmp replen+1
        bne @bad
        lda REPLY
        cmp PACKET
        bne @bad
        lda REPLY+4
        sta sum
        lda #0
        sta REPLY+4
        lda #<REPLY
        sta rptr
        lda #>REPLY
        sta rptr+1
        ldx replen+1            ; whole pages first
        ldy #0
        lda #0
@page:  cpx #0
        beq @rest
@pbyte: clc
        adc (rptr),y
        adc #0
        iny
        bne @pbyte
        inc rptr+1
        dex
        jmp @page
@rest:  cpy replen
        beq @done
        clc
        adc (rptr),y
        adc #0
        iny
        jmp @rest
@done:  cmp sum
        bne @bad
        clc
        rts
@bad:   sec
        rts

bus_call:
        lda #TRIES
        sta tries
@try:   jsr bus_send
        jsr bus_recv
        bcs @again
        jsr bus_check
        bcc @good
@again: lda #CTL_FLUSH          ; start clean, and ask again
        sta PIPE_STATUS
        dec tries
        bne @try
        sec
        rts
@good:  sec                     ; the data's length: less the head
        lda replen
        sbc #6
        sta replen
        lda replen+1
        sbc #0
        sta replen+1
        lda REPLY+1
        cmp #ACK                ; Z: ACK
        clc
        rts
```

`screen.inc` (printing into the 24x24 window) is in `listings/asm/`.

### Program 6: FUJIINFO

```asm
;=====================================================================
; FUJIINFO.S -- what the card and its FujiNet say about themselves.
;
; 1 the card's own INFO: CONTROL $60, then six bytes come back:
;   'C', '1', the settings saved, those a DIP switch holds off, those
;   in force now, and CONFIG's screen choice
; 2 the FujiNet's adapter config (FUJI $70, command $C4): WiFi
;   network, host name, address, firmware version
;=====================================================================

        .include "screen.inc"
        .include "pipe.inc"
        .include "fujibus.inc"

FUJI     = $70                  ; the FujiNet's own device
CTL_INFO = $60
GET_CFG  = $C4                  ; GET ADAPTER CONFIG EXTENDED
; where the fields sit in its reply
CFG_SSID = 0                    ; 33 bytes
CFG_HOST = 33                   ; 64
CFG_VER  = 125                  ; 15
CFG_IP   = 140                  ; 16, as text
CFG_MAC  = 204                  ; 18, as text

.segment "BSS"
info:   .res 6

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        jsr scr_init
        jsr scr_print
        .byte "FUJIINFO", 13, 13, 0
        jsr pipe_find
        bcc :+
        jsr scr_print
        .byte "NO CARD ANSWERS.", 0
        jmp halt

:       lda #CTL_INFO
        sta PIPE_STATUS
        ldy #0
@info:  jsr pipe_get
        bcs @noinfo
        sta info,y
        iny
        cpy #6
        bne @info
        jsr scr_print
        .byte "CARD     ", 0
        lda info
        jsr scr_putc
        lda info+1
        jsr scr_putc
        jsr scr_print
        .byte 13, "RAM      ", 0
        ldx #0                  ; the three 8K blocks, $2000 up
@ram:   lda rambit,x
        and info+4
        beq @off
        lda rampage,x
        jsr scr_hex
        jsr scr_print
        .byte "00 ", 0
@off:   inx
        cpx #3
        bne @ram
        jsr scr_print
        .byte 13, "FLOPPY   ", 0
        lda info+4
        and #$08
        bne @fon
        jsr scr_print
        .byte "OFF", 13, 0
        jmp @net
@fon:   jsr scr_print
        .byte "ON", 13, 0
        jmp @net
@noinfo: jsr scr_print
        .byte "NO INFO", 13, 0

@net:   lda #FUJI
        ldx #GET_CFG
        ldy #0
        jsr bus_new
        jsr bus_call
        bcs @nonet
        beq :+
@nonet: jsr scr_print
        .byte "NO REPLY FROM FUJINET", 0
        jmp halt

:       jsr scr_print
        .byte 13, "WIFI     ", 0
        lda #CFG_SSID
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, "NAME     ", 0
        lda #CFG_HOST
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, "ADDRESS  ", 0
        lda #CFG_IP
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, "MAC      ", 0
        lda #CFG_MAC
        ldx #2                  ; the first and last parts
        jsr field
        jsr scr_print
        .byte "...", 0
        lda #CFG_MAC + 15
        ldx #2
        jsr field
        jsr scr_print
        .byte 13, "VERSION  ", 0
        lda #CFG_VER
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, 13, "FUJIINFO DONE", 0
        jmp halt

; Print up to X bytes of the reply's field at offset A.
field:  clc
        adc #<(REPLY + 6)
        sta txt
        lda #>(REPLY + 6)
        adc #0
        sta txt+1
        jmp scr_field

rambit: .byte $01, $02, $04
rampage: .byte $20, $40, $60
```

```
FUJIINFO

CARD     C1
RAM      2000 4000 6000

FLOPPY   ON

WIFI     HOME-NETWORK
NAME     FujiNet
ADDRESS  192.168.1.42
MAC      24...80
VERSION  v1.6-ee1087604

FUJIINFO DONE
```

### Program 7: NETCAT

```asm
;=====================================================================
; NETCAT.S -- a line terminal on a TCP connection.
;
; Opens N1 on the address below, shows what comes in, then takes a
; line from the keyboard and sends it with CR LF. After each line it
; listens a while for the answer. An empty line hangs up.
;
; tcpbin.com's port 4242 sends back each line it gets. Its lines end
; in LF, the C1P's in CR LF, so N1 opens with translation 2: the
; FujiNet turns CR LF into LF going out, and LF into CR LF coming back.
;
; The keyboard is read with the monitor ROM's own routine at $FD00,
; which waits for a key, so nothing new shows while you type: it
; shows after the next RETURN.
;=====================================================================

        .include "screen.inc"
        .include "pipe.inc"
        .include "fujibus.inc"

NET1    = $71                   ; network device 1: N1
OPEN    = 'O'
CLOSE   = 'C'
READ    = 'R'
WRITE   = 'W'
STATUS  = 'S'
KEYIN   = $FD00                 ; the ROM: A = the next key
RUBOUT  = $5F                   ; SHIFT O on the C1P
LISTEN  = 1500                  ; ms to listen after each line
MAXLINE = 60

.segment "ZEROPAGE"
avail:  .res 2
heard:  .res 2                  ; ms listened so far
then:   .res 1                  ; TICK at the last look
keylen: .res 1

.segment "BSS"
keyline: .res MAXLINE + 2

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        jsr scr_init
        jsr scr_print
        .byte "NETCAT", 13, 0
        jsr pipe_find
        bcc :+
        jsr scr_print
        .byte "NO CARD ANSWERS.", 0
        jmp halt

:       lda #NET1               ; OPEN: mode 12 (read and write),
        ldx #OPEN               ; translation 2 (LF), the address
        ldy #2
        jsr bus_new
        lda #12
        jsr bus_byte
        lda #2
        jsr bus_byte
        lda #<address
        sta txt
        lda #>address
        sta txt+1
        jsr bus_text
        jsr bus_call
        bcs @nogo
        beq :+
@nogo:  jsr scr_print
        .byte "CAN'T CONNECT.", 0
        jmp halt
:       jsr scr_print
        .byte "CONNECTED.", 13, 0

@chat:  jsr listen
        bcs @gone
        jsr scr_print
        .byte "> ", 0
        jsr getline
        lda keylen
        beq @hangup
        lda #NET1               ; WRITE: one 16-bit parameter, the
        ldx #WRITE              ; length, then the bytes
        ldy #5
        jsr bus_new
        lda keylen
        jsr bus_byte
        lda #0
        jsr bus_byte
        ldx #0
@copy:  lda keyline,x
        jsr bus_byte
        inx
        cpx keylen
        bne @copy
        jsr bus_call
        bcc @chat
        jsr scr_print
        .byte "SEND FAILED.", 13, 0
        jmp @chat

@gone:  jsr scr_print
        .byte 13, "THE OTHER END HUNG UP.", 0
        jmp @close
@hangup: jsr scr_print
        .byte "HANGING UP.", 0
@close: lda #NET1
        ldx #CLOSE
        ldy #0
        jsr bus_new
        jsr bus_call
        jsr scr_print
        .byte 13, "NETCAT DONE", 0
        jmp halt

; Show what arrives in the next LISTEN ms. Carry set when the other
; end has closed and nothing is left to read.
listen: lda #0
        sta heard
        sta heard+1
        lda PIPE_TICK
        sta then
@look:  lda #NET1               ; STATUS: bytes waiting (16 bits),
        ldx #STATUS             ; connected, error
        ldy #0
        jsr bus_new
        jsr bus_call
        bcs @wait
        lda REPLY+6
        sta avail
        lda REPLY+7
        sta avail+1
        ora avail
        bne @read
        lda REPLY+8             ; nothing waiting: still connected?
        bne @wait
        sec
        rts
@read:  lda avail+1             ; at most 512 at a time
        cmp #2
        bcc :+
        lda #0
        sta avail
        lda #2
        sta avail+1
:       lda #NET1               ; READ: one 16-bit parameter
        ldx #READ
        ldy #5
        jsr bus_new
        lda avail
        jsr bus_byte
        lda avail+1
        jsr bus_byte
        jsr bus_call
        bcs @wait
        jsr show
@wait:  lda PIPE_TICK           ; add the ms gone by to heard
        tax
        sec
        sbc then
        stx then
        clc
        adc heard
        sta heard
        bcc :+
        inc heard+1
:       lda heard+1
        cmp #>LISTEN
        bcc @look
        bne @done
        lda heard
        cmp #<LISTEN
        bcc @look
@done:  clc
        rts

; Print the reply's data: CR starts a new line, LF is dropped.
show:   lda #<(REPLY + 6)
        sta txt
        lda #>(REPLY + 6)
        sta txt+1
@next:  lda replen
        ora replen+1
        beq @done
        ldy #0
        lda (txt),y
        cmp #$0A
        beq @skip
        jsr scr_putc
@skip:  inc txt
        bne :+
        inc txt+1
:       lda replen
        bne :+
        dec replen+1
:       dec replen
        jmp @next
@done:  rts

; A line from the keyboard into keyline, keylen long, CR LF on the end
; when it isn't empty (counted in keylen: they go too).
getline:
        lda #0
        sta keylen
@key:   jsr KEYIN
        cmp #$0D
        beq @end
        cmp #RUBOUT
        beq @rub
        ldx keylen
        cpx #MAXLINE
        beq @key                ; full: only RETURN or RUB OUT now
        sta keyline,x
        inc keylen
        jsr scr_putc
        jmp @key
@rub:   ldx keylen
        beq @key
        dec keylen
        dec col                 ; back over it on the screen
        ldy col
        lda #' '
        sta (line),y
        jmp @key
@end:   jsr scr_putc            ; to the next line
        ldx keylen
        beq @none
        lda #$0D
        sta keyline,x
        lda #$0A
        sta keyline+1,x
        inc keylen
        inc keylen
@none:  rts

address: .byte "N1:TCP://TCPBIN.COM:4242", 0
```

```
NETCAT
CONNECTED.
> HI THERE
HI THERE
> THIS IS A C1P
THIS IS A C1P
>
```

tcpbin.com's port 4242 sends back each line; its lines end in LF, the C1P's (as the FujiNet
sees them) in CR LF. So N1 opens with translation 2 (LF): CR LF going out becomes LF, LF
coming back becomes CR LF. For another service change `address` and the translation: 0
none, 1 CR, 2 LF, 3 CR LF.

## D. C with fujinet-lib

cl65 `-t osic1p -O --start-addr 0x1000` against `r2r/osic1p/fujinet.osic1p.lib`; the programs
need an 8K C1P with the card's RAM on. `clrscr()` first (osic1p conio has no constructor);
`"\r\n"` for a new line; `cputs`/`cprintf`, no stdout.

### Program 8: NETCAT.C

```c
/*
 * NETCAT.C -- a TCP connection on N1 through fujinet-lib: what you
 * type goes out a line at a time, what comes back goes on the screen.
 * An empty line hangs up.
 *
 * tcpbin.com's port 4242 sends back each line it gets. Its lines end
 * in LF, the C1P's in CR LF, so N1 opens with translation 2: the
 * FujiNet turns CR LF into LF going out, and LF into CR LF coming back.
 *
 * cc65's osic1p conio has no constructor: until clrscr() its screen
 * pointer is 0, so clrscr() comes first.
 */
#include <string.h>
#include <conio.h>
#include <fujinet-network.h>

#define PASSES 40     /* keyboard looks between network looks */

static const char spec[] = "N1:TCP://TCPBIN.COM:4242";
static char line[60];
static uint8_t buf[256];

/* What came in: CR starts a line, LF is dropped (conio's LF only
   moves down a row). */
static void show(uint8_t *data, int16_t count)
{
  int16_t i;

  for (i = 0; i < count; i++) {
    if (data[i] == '\r')
      cputs("\r\n");
    else if (data[i] != '\n')
      cputc(data[i]);
  }
}

int main(void)
{
  uint16_t waiting;
  uint8_t connected, error, len = 0, passes = 0;
  char key;

  clrscr();
  cputs("NETCAT IN C\r\n");
  network_init();
  if (network_open(spec, 12, 2) != FN_ERR_OK) {  /* read+write, LF */
    cputs("CAN'T CONNECT.\r\n");
    return 1;
  }
  cputs("CONNECTED.\r\n");

  for (;;) {
    if (kbhit()) {
      key = cgetc();
      if (key == '\r') {
        cputs("\r\n");
        if (!len)
          break;                      /* an empty line hangs up */
        line[len++] = '\r';
        line[len++] = '\n';
        network_write(spec, line, len);
        len = 0;
      } else if (len < sizeof line - 2) {
        line[len++] = key;
        cputc(key);
      }
    }
    /* A network call takes a while, and a key let go meanwhile is
       never seen: look at the keyboard more often than the network. */
    if (++passes < PASSES)
      continue;
    passes = 0;
    if (network_status(spec, &waiting, &connected, &error) != FN_ERR_OK)
      break;
    if (waiting) {
      if (waiting > sizeof buf)
        waiting = sizeof buf;
      show(buf, network_read(spec, buf, waiting));
    }
    else if (!connected) {
      cputs("\r\nTHE OTHER END HUNG UP.");
      break;
    }
  }
  cputs("HANGING UP.\r\n");
  network_close(spec);
  cputs("NETCAT DONE");
  for (;;)
    kbhit();                  /* stop here, still reading the keys */
}
```

```
NETCAT IN C
CONNECTED.
HI FROM C
HI FROM C
```

### Program 9: WEATHER.C

```c
/*
 * WEATHER.C -- fetch a JSON document over HTTPS and let the FujiNet's
 * JSON parser pick fields out of it: the C1P never sees the JSON.
 * The document is this book's own WEATHER.JSON, on GitHub.
 *
 *   OPEN   N1:HTTPS://host/path, mode 4 (read)
 *   PARSE  the FujiNet reads the whole reply and parses it
 *   QUERY  /now/temp, /days/0/day ... each answer is plain text
 */
#include <stdio.h>
#include <string.h>
#include <conio.h>
#include <fujinet-network.h>

static const char url[] = "N1:HTTPS://raw.githubusercontent.com/"
  "FujiNetWIFI/fujinet-manuals/main/osic1p/programmers-manual/"
  "listings/www/WEATHER.JSON";
static char path[24];
static char query[MAX_JSON_QUERY_LEN];  /* fujinet-lib sends all 256 */
static char value[40];

/* One field: the query's answer, or "?" when it has none. */
static const char *field(const char *where)
{
  strcpy(query, where);
  if (network_json_query(url, query, value) <= 0)
    strcpy(value, "?");
  return value;
}

int main(void)
{
  uint8_t day;

  clrscr();
  cputs("WEATHER, BY JSON\r\n\r\n");
  network_init();
  if (network_open(url, 4, 0) != FN_ERR_OK) {      /* 4: read */
    cputs("COULDN'T OPEN IT.\r\n");
    return 1;
  }
  if (network_json_parse(url) != FN_ERR_OK) {
    cputs("THAT ISN'T JSON.\r\n");
    network_close(url);
    return 1;
  }

  cprintf("%s\r\n", field("/place"));
  cprintf("NOW  %s, ", field("/now/sky"));
  cprintf("%s F\r\n", field("/now/temp"));
  cprintf("WIND %s\r\n\r\n", field("/now/wind"));

  for (day = 0; day < 3; day++) {
    sprintf(path, "/days/%u/day", day);
    cprintf("%-11s", field(path));
    sprintf(path, "/days/%u/sky", day);
    cprintf("%-7s", field(path));
    sprintf(path, "/days/%u/high", day);
    cprintf("%s/", field(path));
    sprintf(path, "/days/%u/low", day);
    cprintf("%s\r\n", field(path));
  }
  network_close(url);
  cputs("\r\nWEATHER DONE");
  for (;;)
    kbhit();                  /* stop here, still reading the keys */
}
```

The document is this manual's own `listings/www/WEATHER.JSON`, read from GitHub: a C string
holds the small letters GitHub's paths need.

```
WEATHER, BY JSON

Fort Worth, Texas
NOW  Clear, 71 F
WIND S 10 mph

Monday     Sunny  75/52
Tuesday    Rain   68/49
Wednesday  Clouds 70/51

WEATHER DONE
```

### Program 10: MOUNTER.C

```c
/*
 * MOUNTER.C -- put a disk image into a drive the way CONFIG does: pick
 * a host slot, walk its directories by number, choose an image, and
 * mount it in drive slot 2 (the C1P's drive B), read only.
 *
 *   READ_HOST_SLOTS, MOUNT_HOST, OPEN_DIRECTORY, READ_DIR_ENTRY,
 *   CLOSE_DIRECTORY, SET_DEVICE_FULLPATH, MOUNT_IMAGE,
 *   READ_DEVICE_SLOTS
 */
#include <string.h>
#include <conio.h>
#include <fujinet-fuji.h>

#define PAGE 9         /* entries shown, numbered 1-9 */
#define NAMELEN 20     /* as much of a name as a line shows */
#define DRIVE_B 1      /* drive slots count from 0 */

static HostSlot hosts[8];
static DeviceSlot drives[8];
static char names[PAGE][NAMELEN + 1];
static char path[MAX_FILENAME_LEN];   /* fujinet-lib sends all 256 */

/* A key from 1 to top, asked until one comes. */
static uint8_t ask(const char *question, uint8_t top)
{
  char key;

  cputs(question);
  do
    key = cgetc() - '0';
  while (key < 1 || key > top);
  cprintf("%u\r\n", key);
  return key;
}

int main(void)
{
  uint8_t i, count, host, pick;

  clrscr();
  cputs("MOUNTER\r\n");
  if (!fuji_get_host_slots(hosts, 8)) {
    cputs("NO ANSWER.\r\n");
    return 1;
  }
  for (i = 0; i < 8; i++)
    cprintf("%u %.20s\r\n", i + 1, hosts[i]);
  host = ask("HOST SLOT? ", 8) - 1;
  if (!fuji_mount_host_slot(host)) {
    cputs("THAT HOST WON'T ANSWER.\r\n");
    return 1;
  }

  strcpy(path, "/");
  for (;;) {
    if (!fuji_open_directory2(host, path, "")) {
      cputs("NO SUCH DIRECTORY.\r\n");
      return 1;
    }
    for (count = 0; count < PAGE; count++) {
      if (!fuji_read_directory(NAMELEN, 0, names[count]) ||
          names[count][0] == FUJI_DIR_EOF)
        break;
      names[count][NAMELEN] = 0;
    }
    fuji_close_directory();

    cprintf("\r\n%s\r\n", path);
    for (i = 0; i < count; i++)
      cprintf("%u %s\r\n", i + 1, names[i]);
    if (!count)
      return 1;
    pick = ask("WHICH? ", count);
    strcat(path, names[pick - 1]);
    if (path[strlen(path) - 1] != '/')
      break;                          /* a file, not a directory */
  }

  if (!fuji_set_device_filename(FUJI_DISK_MODE_READ, host, DRIVE_B,
                                path) ||
      !fuji_mount_disk_image(DRIVE_B, FUJI_DISK_MODE_READ)) {
    cputs("IT WOULDN'T MOUNT.\r\n");
    return 1;
  }

  fuji_get_device_slots(drives, 8);
  cputs("\r\nDRIVE SLOTS NOW\r\n");
  for (i = 0; i < 2; i++)
    cprintf("%u %.20s\r\n", i + 1,
            drives[i].file[0] ? (char *) drives[i].file : "EMPTY");
  cputs("MOUNTER DONE");
  for (;;)
    kbhit();                  /* stop here, still reading the keys */
}
```

```
1 SD
2 fujinet.online
3 apps.irata.online
4 fujinet.diller.org
5
6
7
8
HOST SLOT? 1

/
1 osi/
WHICH? 1

/osi/
1 cpm65a.65d
2 os65d33.65d
3 picodos.65d
WHICH? 2

DRIVE SLOTS NOW
1 mounter.65d
2 os65d33.65d
MOUNTER DONE
```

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

```asm
;=====================================================================
; BOOTDISK.S -- the smallest disk of your own: track 0 and nothing
; more. The monitor ROM's D reads track 0 from its index: two bytes
; of address (high first), a count of pages, then the pages, which it
; puts at that address and runs. mkboot.py writes the three bytes.
;=====================================================================

        .include "screen.inc"

FLOPOT  = $C002                 ; PIA port B: lines to the drive

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        lda #$FF                ; lift the head: we're done with it
        sta FLOPOT
        jsr scr_init
        jsr scr_print
        .byte "HELLO FROM TRACK 0.", 13, 13
        .byte "THIS WHOLE DISK IS", 13
        .byte "ONE TRACK, AND THIS", 13
        .byte "PROGRAM IS ALL OF IT.", 0
        jmp halt
```

```python
#!/usr/bin/env python3
"""mkboot.py PROGRAM.BIN OUT.65d ADDRESS -- a one-track boot disk.

A .65d holds the bytes of each track as the 610's ACIA reads them from
the index, 2304 to a track. The monitor ROM's D reads track 0: the
address to load at (high byte first), the number of 256-byte pages,
then the pages; then it jumps to the address. One track is a whole
disk: the card mounts a .65d of 1 to 80 tracks.
"""
import sys

TRACK = 2304
PAGE = 256


def main():
    if len(sys.argv) != 4:
        sys.exit(__doc__)
    program = open(sys.argv[1], "rb").read()
    address = int(sys.argv[3], 0)
    pages = (len(program) + PAGE - 1) // PAGE
    body = bytes([address >> 8, address & 0xFF, pages])
    body += program + bytes(pages * PAGE - len(program))
    if len(body) > TRACK:
        sys.exit("mkboot: %d bytes won't fit in a track" % len(body))
    open(sys.argv[2], "wb").write(body + bytes(TRACK - len(body)))
    print("%s: %d pages at $%04X" % (sys.argv[2], pages, address))


if __name__ == "__main__":
    main()
```

```
HELLO FROM TRACK 0.

THIS WHOLE DISK IS
ONE TRACK, AND THIS
PROGRAM IS ALL OF IT.
```

### Program 12: INDEX

```asm
;=====================================================================
; INDEX.S -- how long one turn of drive A takes, timed by the index
; hole through the floppy PIA, and the card's TICK as the clock.
;
; PIA port A ($C000), bit 7, reads 0 while the index hole passes.
; Port B ($C002), bit 7, written 0 loads the head. A real drive turns
; at 300 RPM, 200 ms a turn; the card plays its slots the same way.
;=====================================================================

        .include "screen.inc"
        .include "pipe.inc"

FLOPIN  = $C000                 ; PIA port A: the drive's lines
FLOPOT  = $C002                 ; PIA port B: lines to the drive
TURNS   = 4

.segment "ZEROPAGE"
turn:   .res 1
stamp:  .res 1                  ; TICK at the last hole
span:   .res 1                  ; ms for one turn
total:  .res 2
waited: .res 2                  ; ms waited for an edge

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        jsr scr_init
        jsr scr_print
        .byte "INDEX", 13, 13, 0
        jsr pipe_find
        bcc :+
        jsr scr_print
        .byte "NO CARD ANSWERS.", 0
        jmp halt

:       lda #$7F                ; load the head, drive A, read
        sta FLOPOT
        jsr edge                ; the first hole: from here on
        bcc :+
        jmp @none
:
        lda PIPE_TICK
        sta stamp
        lda #0
        sta total
        sta total+1
        lda #1
        sta turn
@turn:  jsr edge
        bcc :+
        jmp @none
:
        lda PIPE_TICK
        tax
        sec
        sbc stamp
        stx stamp
        sta span
        clc
        adc total
        sta total
        bcc :+
        inc total+1
:       jsr scr_print
        .byte "TURN ", 0
        lda turn
        ora #'0'
        jsr scr_putc
        jsr scr_print
        .byte "  ", 0
        lda span
        sta num
        lda #0
        sta num+1
        jsr scr_dec
        jsr scr_print
        .byte " MS", 13, 0
        inc turn
        lda turn
        cmp #TURNS + 1
        bne @turn

        lda #$FF                ; head up
        sta FLOPOT
        lsr total+1             ; the mean of four: total / 4
        ror total
        lsr total+1
        ror total
        jsr scr_print           ; 60000 ms a minute / ms a turn
        .byte 13, "THAT IS ", 0
        jsr rpm
        jsr scr_dec
        jsr scr_print
        .byte " RPM", 0
        jmp halt

@none:  lda #$FF
        sta FLOPOT
        jsr scr_print
        .byte "NO INDEX. A DISK IN A?", 0
        jmp halt

; Wait for the hole's leading edge: bit 7 high, then low. Carry set
; when none comes in a second.
edge:   lda #0
        sta waited
        sta waited+1
        lda PIPE_TICK
        sta lastms
@out:   jsr clock
        bcs @late
        lda FLOPIN
        bpl @out                ; still in a hole
@in:    jsr clock
        bcs @late
        lda FLOPIN
        bmi @in
        clc
@late:  rts

; Count the ms gone by into waited; carry set past 1000.
clock:  lda PIPE_TICK
        tax
        sec
        sbc lastms
        stx lastms
        clc
        adc waited
        sta waited
        bcc :+
        inc waited+1
:       lda waited+1
        cmp #>1000
        bcc @ok
        bne @over
        lda waited
        cmp #<1000
        bcc @ok
@over:  sec
        rts
@ok:    clc
        rts

; num = 60000 / total, by subtracting total until it won't go.
rpm:    lda #<60000
        sta waited
        lda #>60000
        sta waited+1
        lda #0
        sta num
        sta num+1
@sub:   lda waited
        sec
        sbc total
        tax
        lda waited+1
        sbc total+1
        bcc @done
        sta waited+1
        stx waited
        inc num
        bne @sub
        inc num+1
        jmp @sub
@done:  rts
```

```
INDEX

TURN 1  200 MS
TURN 2  200 MS
TURN 3  200 MS
TURN 4  200 MS

THAT IS 300 RPM
```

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
