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
