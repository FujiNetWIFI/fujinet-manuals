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
