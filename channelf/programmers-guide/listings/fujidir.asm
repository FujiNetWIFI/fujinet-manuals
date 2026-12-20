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
