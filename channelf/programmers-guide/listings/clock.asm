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
