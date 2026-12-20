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
