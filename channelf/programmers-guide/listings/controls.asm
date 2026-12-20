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
