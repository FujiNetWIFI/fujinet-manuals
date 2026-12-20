; ----------------------------------------------------------------
; booklib.inc -- the routines every program in this book shares.
;
; FujiNet Programmer's Guide for the Fairchild Channel F. GPL-3.0.
; The routines between ">>> CONFIG" and "<<< CONFIG" are
; fujinet-config's channelf/src (commit 42d1426), instruction for
; instruction: the code that runs CONFIG, its comments shortened.
; tools/vendorcheck.py compares them. The rest is the book's own.
;
; Include it after the program, then font.inc, then the "FUJI"
; claim. Its macros (ENTER, LEAVE, AT, INK, PRINT) are in
; bookdefs.inc, which a program includes first: AS must meet a
; macro before its first use.
;
; THE RULES:
;   - A routine reached by PI cannot PI another unless it
;     starts ENTER and ends LEAVE: the F8 keeps one return
;     address.
;   - PI and JMP put the target's high byte in A: nothing
;     travels in A into a routine. Results come back in A or
;     in registers.
;   - FNDO owns r9. ENTER and LEAVE clobber r7 and r10.
;   - DSTR, DCLRR and DFILLR clobber r0 and r4-r8: keep
;     counters in RAM.
; ----------------------------------------------------------------

; >>> CONFIG fujidisp.inc DPAL-DSTRZ
; ----------------------------------------------------------------
; DPAL -- set the palette of all 64 rows (from CONFIG).
;   In: r3 = column 125's value, r4 = column 126's: PALnA, PALnB.
;   Run it after a clear: the BIOS's clear paints 125-126 too.
;   Clobbers: A, r2, r5, r8.
; ----------------------------------------------------------------
DPAL:	CLR
	LR 2,A
DPALLP:	LR A,3
	COM
	OUTS 1
	LR A,2
	COM
	NI 3FH
	LR 8,A
	INS 5
	NI 0C0H
	AS 8
	OUTS 5
	LI 125
	COM
	OUTS 4
	LI 60H
	OUTS 0
	LI 50H
	OUTS 0
	LIS 4
	LR 5,A
DPALD1:	DS 5
	BNZ DPALD1

	LR A,4
	COM
	OUTS 1
	LI 126
	COM
	OUTS 4
	LI 60H
	OUTS 0
	LI 50H
	OUTS 0
	LIS 4
	LR 5,A
DPALD2:	DS 5
	BNZ DPALD2

	LR A,2
	INC
	LR 2,A
	CI 63
	BP DPALLP
	POP

; ----------------------------------------------------------------
; DPLOT -- plot one dot (from CONFIG).
;   In: r1 = column, r2 = row, r3 = value.
;   Keeps port 5's sound bits as they were.
;   Clobbers: A, r8.
; ----------------------------------------------------------------
DPLOT:	LR A,3
	COM
	OUTS 1
	LR A,2
	COM
	NI 3FH
	LR 8,A
	INS 5
	NI 0C0H			; keep the sound bits
	AS 8
	OUTS 5
	LR A,1
	COM
	OUTS 4
	LI 60H
	OUTS 0			; strobe high
	LI 50H
	OUTS 0			; strobe low: the dot is written
	LIS 4
	LR 8,A
DPDLY:	DS 8
	BNZ DPDLY
	POP

; ----------------------------------------------------------------
; DSTR -- draw a NUL-terminated string (from CONFIG).
;   In: DC0 = the string; r1 = left column, r2 = top row, in dots;
;   r3 = value. Out: r1 past the last cell; r2 and r3 kept;
;   DC0 past the NUL. Anything outside $20-$7F draws as '?'.
;   Clobbers: A, r0, r4-r8, DC0, DC1.
; ----------------------------------------------------------------
DSTR:	LR A,3
	COM
	OUTS 1			; one value for the whole string

DSTRLP:	LM			; A = char, DC0++
	CI 0
	BZ DSTRZ

	CI 1FH
	BP DSBAD		; A <= $1F
	CI FNTLST
	BM DSBAD		; A > $7F
	BR DSOK
DSBAD:	LI 3FH			; '?'
DSOK:	AI 0E0H			; the glyph's number
	LR 0,A

	XDC			; park the string pointer in DC1
	DCI FNTR0
	LR A,0
	ADC			; DC0 = FNTR0 + glyph
	LIS 5
	LR 7,A			; 5 rows
	CLR
	LR 6,A			; row within the cell

DSROW:	LM			; this row's 3 bits; DC0++
	SL 4
	SL 1			; bit 2 -> bit 7
	LR 5,A
	LI FNTCNT-1
	ADC			; the next row table

	LR A,2
	AS 6
	COM
	NI 3FH
	LR 8,A
	INS 5
	NI 0C0H
	AS 8
	OUTS 5			; the row, sound kept

	LR A,1
	LR 4,A			; r4 = running column
	LIS 3
	LR 8,A			; 3 dots a row

DSPIX:	LR A,5
	OI 0			; set the flags from A
	BP DSSKIP		; bit 7 clear: no dot
	LR A,4
	COM
	OUTS 4
	LI 60H
	OUTS 0
	LI 50H
	OUTS 0
	LIS 4
	LR 0,A
DSDLY:	DS 0
	BNZ DSDLY

DSSKIP:	LR A,5
	SL 1
	LR 5,A
	LR A,4
	INC
	LR 4,A
	DS 8
	BNZ DSPIX

	LR A,6
	INC
	LR 6,A
	DS 7
	BNZ DSROW

	XDC			; the string pointer back
	LR A,1
	AI DCELLW
	LR 1,A
	BR DSTRLP

DSTRZ:	POP
; <<< CONFIG

; >>> CONFIG fujidisp.inc DHEXS-DLYX
; DHEXS DLYX
; ----------------------------------------------------------------
; DHEXS -- r0 as two hex digits and a NUL, at DC0 (from CONFIG).
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
DHEXS:	LR A,0
	SR 4
	AI 030H			; '0'
	CI 039H
	BP DHEXS1		; a digit
	AI 007H			; else on to 'A'
DHEXS1:	ST
	LR A,0
	NI 0FH
	AI 030H
	CI 039H
	BP DHEXS2
	AI 007H
DHEXS2:	ST
	CLR
	ST
	POP

; ----------------------------------------------------------------
; DCLRR, DFILLR -- clear a band of cells, or fill it (CONFIG).
;   In: r0 = cells wide; r1 = left column, r2 = top row, in dots;
;   for DFILLR, r3 = value. A band is a cell, 6 dots, tall. Text
;   only sets dots: clear before you redraw.
;   Clobbers: A, r0, r2, r4-r8.
; ----------------------------------------------------------------
DFILLR:	LR A,3
	BR DCLRC
DCLRR:	LI CVAL0
DCLRC:	COM
	OUTS 1			; one value for the whole band
	LR A,0
	SL 1
	SL 1			; cells * 4 = dots wide
	LR 4,A
	LIS DCELLH
	LR 7,A
DCLR1:	LR A,2
	COM
	NI 3FH
	LR 8,A
	INS 5
	NI 0C0H
	AS 8
	OUTS 5			; the row, sound kept
	LR A,1
	LR 5,A			; running column
	LR A,4
	LR 6,A			; dots left in this row
DCLR2:	LR A,5
	COM
	OUTS 4
	LI 60H
	OUTS 0
	LI 50H
	OUTS 0
	LIS 4
	LR 0,A
DCLR3:	DS 0
	BNZ DCLR3
	LR A,5
	INC
	LR 5,A
	DS 6
	BNZ DCLR2
	LR A,2
	INC
	LR 2,A
	DS 7
	BNZ DCLR1
	POP

; ----------------------------------------------------------------
; DELAYMS -- wait about r3 x 11 ms (from CONFIG).
;   For pacing a loop, not for timing: the cart's tick is the
;   clock (the fujibank program).
;   Clobbers: A, r3, r4, r5.
; ----------------------------------------------------------------
DELAYMS: LR A,3
	CI 0
	BZ DLYX
DLY1:	LI 200
	LR 4,A
DLY2:	LIS 3
	LR 5,A
DLY3:	DS 5
	BNZ DLY3
	DS 4
	BNZ DLY2
	DS 3
	BNZ DLY1
DLYX:	POP
; <<< CONFIG

; ===== the screen: the book's own ===============================

; ----------------------------------------------------------------
; CLS -- clear the screen, in palette 2.
;   A light grey ground; CVAL1 blue, CVAL2 red, CVAL3 green.
;   Clobbers: A, r2-r5, r7, r8, r10.
; ----------------------------------------------------------------
CLS:	ENTER
	INK CVAL0
	PI BCLRSCR		; the BIOS clears to r3's value
	LI PAL2A
	LR 3,A
	LI PAL2B
	LR 4,A
	PI DPAL
	LEAVE

; ----------------------------------------------------------------
; PRHEX -- draw r0 as two hex digits.
;   In: r0; r1, r2 and r3 as DSTR. Out: r1 past them.
;   Clobbers: A, r0, r4-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
PRHEX:	ENTER
	DCI LBHEX
	PI DHEXS
	DCI LBHEX
	PI DSTR
	LEAVE

; ----------------------------------------------------------------
; DDECS, DDEC2 -- r0 as decimal digits and a NUL, at DC0.
;   DDECS: 0-255, no leading zeros. DDEC2: 0-99, two digits.
;   Clobbers: A, r0, r4, r5, DC0.
; ----------------------------------------------------------------
DDECS:	CLR
	LR 4,A			; r4 = hundreds
DDH:	LR A,0
	AI 256-100		; carry: r0 >= 100
	BNC DDT
	LR 0,A
	LR A,4
	INC
	LR 4,A
	BR DDH
DDT:	CLR
	LR 5,A			; r5 = tens
DDT1:	LR A,0
	AI 256-10		; carry: r0 >= 10
	BNC DDOUT
	LR 0,A
	LR A,5
	INC
	LR 5,A
	BR DDT1
DDOUT:	LR A,4
	CI 0
	BZ DDNOH		; no hundreds digit
	AI '0'
	ST
	LR A,5
	BR DDTEN		; then the tens, even 0
DDNOH:	LR A,5
	CI 0
	BZ DDONE		; no tens digit either
DDTEN:	AI '0'
	ST
DDONE:	LR A,0
	AI '0'
	ST			; the ones, always
	CLR
	ST
	POP

DDEC2:	CLR
	LR 5,A			; r5 = tens
DD21:	LR A,0
	AI 256-10
	BNC DD22
	LR 0,A
	LR A,5
	INC
	LR 5,A
	BR DD21
DD22:	LR A,5
	AI '0'
	ST
	LR A,0
	AI '0'
	ST
	CLR
	ST
	POP

; ----------------------------------------------------------------
; PRDEC, PRDEC2 -- draw r0 in decimal, as DDECS or as DDEC2.
;   In: r0; r1, r2 and r3 as DSTR. Out: r1 past the digits.
;   Clobbers: A, r0, r4-r8, r10, DC0, DC1.
; ----------------------------------------------------------------
PRDEC:	ENTER
	DCI LBDEC
	PI DDECS
	DCI LBDEC
	PI DSTR
	LEAVE

PRDEC2:	ENTER
	DCI LBDEC
	PI DDEC2
	DCI LBDEC
	PI DSTR
	LEAVE

; ===== buttons and hand-controllers: the book's own =============
; The buttons and controllers are read on the ports the screen
; writes: write 0 first, read, and complement, and a 1 bit means
; pressed.

; ----------------------------------------------------------------
; INPAN, INRT, INLT -- the console's buttons, or a controller.
;   Out: r0, a bit set for each thing pressed: BTIME to BSTART
;   for INPAN; CRIGHT to CPUSH for INRT (the right controller)
;   and INLT (the left).
;   Clobbers: A.
; ----------------------------------------------------------------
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

INLT:	CLR
	OUTS 0
	OUTS 4
	INS 4			; the left one
	COM
	LR 0,A
	POP

; >>> CONFIG fujilib.inc FNCHK-FNTXP
; ===== the mailbox, from CONFIG's fujilib.inc ===================

; ----------------------------------------------------------------
; FNCHK -- is there a FujiNet cart? (from CONFIG)
;   Out: Z set if so.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNCHK:	DCI FNMAG0
	LM
	CI 'F'
	BNZ FNCHKX
	LM			; DC0 is on FNMAG1 now
	CI 'N'
FNCHKX:	POP

; ----------------------------------------------------------------
; FNTXP -- point DC0 at the TX page (from CONFIG).
;   Clobbers: DC0.
; ----------------------------------------------------------------
FNTXP:	DCI FNTX
	POP
; <<< CONFIG

; >>> CONFIG fujilib.inc FNBEG-FNGO2
; ----------------------------------------------------------------
; FNBEG -- start a request (from CONFIG).
;   In: r0 = device, r1 = command, r2 = how many parameters.
;   Out: DC0 on the TX page.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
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

; ----------------------------------------------------------------
; FNGO -- send the request and wait for the answer (CONFIG's).
;   Out: A = FNE_*. The sequence number is the cart's last plus
;   1, never 0: a console RESET restarts the program, not the
;   cart, so a count in RAM would repeat one.
;   Clobbers: A, r9, DC0.
; ----------------------------------------------------------------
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
; <<< CONFIG

; >>> CONFIG fujilib.inc FNRXL-FNTXSX
; ----------------------------------------------------------------
; FNRXL -- the reply's length (from CONFIG).
;   Out: r0 = its low byte, r1 = its high byte.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNRXL:	DCI FNRXLO
	LM
	LR 0,A
	LM
	LR 1,A
	POP

; ----------------------------------------------------------------
; FNPB -- a one-byte parameter (from CONFIG).
;   In: r0. Sends its size, 1, then r0. Points DC0 at the TX
;   page itself, so a DCI since FNBEG does no harm.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNPB:	DCI FNTX
	LIS 1
	ST			; the size
	LR A,0
	ST			; the value
	POP

; ----------------------------------------------------------------
; FNFIX -- a string as payload, NUL-padded (from CONFIG).
;   In: DC1 = the string; r0 = the width (0: 256).
;   Caller: DCI string, XDC, LI width, LR 0,A, PI FNFIX.
;   Clobbers: A, r0, DC0, DC1.
; ----------------------------------------------------------------
FNFIX:	DCI FNTX
FNFX1:	XDC			; DC0 = string, DC1 = TX
	LM
	XDC			; DC0 = TX, DC1 = string+1
	CI 0
	BZ FNFX2		; the end: pad the rest
	ST
	DS 0
	BNZ FNFX1
	POP			; exactly full
FNFX2:	CLR
FNFX3:	ST
	DS 0
	BNZ FNFX3
	POP

; ----------------------------------------------------------------
; FNPATH -- FNFIX at 256 bytes, a path's width (from CONFIG).
;   In: DC1 = the path.
;   Clobbers: A, r0, DC0, DC1.
; ----------------------------------------------------------------
FNPATH:	CLR
	LR 0,A
	JMP FNFIX

; ----------------------------------------------------------------
; FNTXS -- a string as payload, at its own length (CONFIG's).
;   In: DC1 = the string; its NUL is not sent.
;   Clobbers: A, DC0, DC1.
; ----------------------------------------------------------------
FNTXS:	DCI FNTX
FNTXS1:	XDC
	LM
	XDC
	CI 0
	BZ FNTXSX
	ST
	BR FNTXS1
FNTXSX:	POP
; <<< CONFIG

; >>> CONFIG fujilib.inc FNACK-FNEOFX
; ----------------------------------------------------------------
; FNACK -- how the last request went (from CONFIG).
;   Out: A = 0 for an ACK, FNE_NAK for a NAK, else the FNE_*
;   error.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNACK:	DCI FNERR
	LM
	CI 0
	BNZ FNACKX		; no answer: report why
	DCI FNRCMD
	LM
	CI 006H			; ACK?
	BZ FNACKO
	LI 0EEH			; NAK
	POP
FNACKO:	CLR
FNACKX:	POP

; ----------------------------------------------------------------
; FNPW -- a two-byte parameter (from CONFIG).
;   In: r0 = its low byte, r1 = its high byte.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNPW:	DCI FNTX
	LIS 2
	ST
	LR A,0
	ST
	LR A,1
	ST
	POP

; ----------------------------------------------------------------
; FNEOF -- is the reply 7Fh 7Fh, a folder's end? (from CONFIG)
;   Out: Z set if so.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNEOF:	DCI FNREPLY
	LM
	CI 07FH
	BNZ FNEOFX
	LM
	CI 07FH
FNEOFX:	POP
; <<< CONFIG

; ===== the mailbox: the book's own ==============================

; ----------------------------------------------------------------
; FNDO -- send, wait, and say how it went: FNGO and FNACK.
;   Out: A = 0 for an ACK, FNE_NAK for a NAK, else the FNE_*
;   error.
;   Clobbers: A, r9, DC0.
; ----------------------------------------------------------------
FNDO:	DCI FNACKSQ
	LM
	INC
	BNZ FNDO1
	LIS 1
FNDO1:	LR 9,A
	DCI FNREG+FR_SEQ
	ST			; send
FNDO2:	DCI FNACKSQ
	LM
	XS 9
	BNZ FNDO2		; wait for the answer
	DCI FNERR
	LM
	CI 0
	BNZ FNDOX		; no answer: report why
	DCI FNRCMD
	LM
	CI 006H
	BZ FNDOK
	LI FNE_NAK
	POP
FNDOK:	CLR
FNDOX:	POP

; ----------------------------------------------------------------
; FNPL -- a four-byte parameter.
;   In: r0 (its low byte) to r3 (its high byte).
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNPL:	DCI FNTX
	LIS 4
	ST
	LR A,0
	ST
	LR A,1
	ST
	LR A,2
	ST
	LR A,3
	ST
	POP

; ----------------------------------------------------------------
; FNTXB -- one payload byte.
;   In: r0.
;   Clobbers: A, DC0.
; ----------------------------------------------------------------
FNTXB:	DCI FNTX
	LR A,0
	ST
	POP

; ----------------------------------------------------------------
; FNTXN -- bytes as payload, as they are.
;   In: DC1 = the bytes; r0 = how many (0: 256).
;   Caller: DCI data, XDC, LI n, LR 0,A, PI FNTXN.
;   Clobbers: A, r0, DC0, DC1.
; ----------------------------------------------------------------
FNTXN:	DCI FNTX
FNTXN1:	XDC			; DC0 = data, DC1 = TX
	LM
	XDC			; DC0 = TX, DC1 = data+1
	ST
	DS 0
	BNZ FNTXN1
	POP

; ----------------------------------------------------------------
; MOVE -- copy bytes.
;   In: DC1 = from, DC0 = to, r0 = how many (0: 256).
;   Out: DC0 and DC1 just past what they copied.
;   Clobbers: A, r0.
; ----------------------------------------------------------------
MOVE:	XDC			; DC0 = from, DC1 = to
	LM
	XDC			; DC0 = to, DC1 = from+1
	ST
	DS 0
	BNZ MOVE
	POP
