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
