; ----------------------------------------------------------------
; skel.asm -- wraps one Command Reference example into a
; cartridge, so the
; rig (tools/refrun.sh) can run it. Not printed in the book.
;
; @EXAMPLE@ and @NAME@ are filled in by refrun.sh. The example
; runs from
; row 2 of the screen, in green; it may JMP NEXT to finish (it
; must, when
; data follows its code). REQ loads r1 and r2, the text cursor, so
; an
; example says AT before it prints anything after a request. Then
; this
; records the cart's status page and the head of the reply at
; RESULT for
; the rig to read:
;   RESULT+00h  5Ah when the example has finished
;   RESULT+10h  the status page, $FC00-$FC0F
;   RESULT+20h  the first 96 bytes of the reply window
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

SKGO:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT SKNAME
	PI FNCHK
	BZ SKRUN
	JMP NEXT
SKRUN:	AT 0,2
	INK CVAL3

	INCLUDE "@EXAMPLE@"

NEXT:	DCI 0FC00H		; the status page
	XDC
	DCI RESULT+010H
	LI 16
	LR 0,A
	PI SKCOPY
	DCI FNREPLY		; the reply's head
	XDC
	DCI RESULT+020H
	LI 96
	LR 0,A
	PI SKCOPY
	AT 0,8
	INK CVAL1
	PRINT SKDONE
	DCI RESULT
	LI 05AH
	ST			; done: last, after the screen
SKSTOP:	BR SKSTOP

; SKCOPY -- r0 bytes from DC1 to DC0. Clobbers A, r0, DC0, DC1.
SKCOPY:	XDC
	LM
	XDC
	ST
	DS 0
	BNZ SKCOPY
	POP

SKNAME:	DB "@NAME@",0
SKDONE:	DB "DONE",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
