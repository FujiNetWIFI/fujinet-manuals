; ----------------------------------------------------------------
; fujiboot.asm -- load a program from the SD card and run it.
;
; MOUNT_HOST, SET_DEVICE_FULLPATH and MOUNT_IMAGE put /hello.bin
; on device slot 0: the cartridge's. The FujiNet streams the
; image to the cart before it answers, so MOUNT_IMAGE is sent by
; hand here and the cart's per cent ($FC07) drawn as a bar while
; it comes. Then START boots it: arm the swap, copy a seven-byte
; stub into RAM, and run it; the stub swaps the image in and
; restarts the console, whose BIOS starts the new cartridge.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VSEQ	EQU VARS		; MOUNT_IMAGE's sequence number
VCELL	EQU VARS+1		; bar cells drawn so far
STUB	EQU 08800H		; where the stub runs: RAM

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	AT 0,1
	INK CVAL3
	PRINT PATH
	PI FNCHK
	BZ MOUNT
	JMP FAIL

; ---- host slot 0, then its file in device slot 0 ---------------
MOUNT:	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 0			; host slot 0: the SD card
	PI FNDO
	CI 0
	BZ SETDEV
	JMP FAIL		; too far for a BNZ
SETDEV:	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0			; device slot 0: the cartridge
	PARB 0			; host slot 0
	PARB 1			; to read
	PAYS PATH,256
	PI FNDO
	CI 0
	BZ IMAGE
	JMP FAIL

; ---- MOUNT_IMAGE, sent by hand so the bar can be drawn ---------
IMAGE:	CLR
	DCI VCELL
	ST
	AT 0,3
	INK CVAL1
	PRINT LOADING
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2
	PARB 0			; device slot 0
	PARB 1			; to read
	DCI FNACKSQ		; the sequence number, as FNGO
	LM			; makes it: the cart's last plus 1
	INC
	BNZ SEQ1
	LIS 1			; never 0
SEQ1:	DCI VSEQ
	ST
	DCI FNREG+FR_SEQ
	ST			; send it
WAIT:	PI BAR			; draw what has come so far
	DCI VSEQ
	LM
	LR 11,A
	DCI FNACKSQ
	LM
	XS 11			; answered?
	BNZ WAIT
	PI BAR			; the bar's last cells
	PI FNACK		; and was it an ACK?
	CI 0
	BNZ FAILB

	DCI FNBSTAT		; the cart has it all: 2
	LM
	CI FNB_RDY
	BZ ASK
FAILB:	JMP FAIL

; ---- wait for START, then boot ---------------------------------
ASK:	AT 0,6
	INK CVAL3
	PRINT PRESS
ASK1:	PI INPAN
	LR A,0
	NI BSTART
	BZ ASK1

	DCI FNREG+FR_BLOK	; arm the swap: BOOTLOCK
	LI FN_BLKM
	ST
	DCI STUBSRC		; copy the stub into RAM
	XDC
	DCI STUB
	LI STUBLEN
	LR 0,A
	PI MOVE
	JMP STUB		; and run it there

; The stub runs from RAM because the swap replaces this whole
; cartridge: one store to FNSWAP, and the next fetch comes from
; the new image; JMP 0 restarts the BIOS, which starts it.
STUBSRC: DCI FNSWAP
	ST			; any value
	JMP 00000H
STUBLEN	EQU $-STUBSRC

FAIL:	PI FNACK		; why: the JMP lost A
	LR 0,A
	AT 0,8
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ----------------------------------------------------------------
; BAR -- fill the bar to $FC07's per cent: a cell for every 5.
;   Clobbers: A, r0-r8, r10, r11, DC0, DC1.
; ----------------------------------------------------------------
BAR:	ENTER
	DCI FNBPCT
	LM			; 0-100
	CLR
	LR 11,A			; r11 = cells = per cent / 5
	DCI FNBPCT
	LM
BAR1:	AI 256-5		; carry: there were 5 to take
	BNC BAR2
	LR 10,A
	LR A,11
	INC
	LR 11,A
	LR A,10
	BR BAR1
BAR2:	DCI VCELL		; cells drawn already
	LM
	XS 11
	BZ BARX			; no more to draw
	LR A,11
	DCI VCELL
	ST
	LR 0,A			; fill that many from column 0
	LI DORGX
	LR 1,A
	LI DORGY+4*DCELLH
	LR 2,A
	INK CVAL3
	PI DFILLR
BARX:	LEAVE

TITLE:	DB "FUJIBOOT",0
PATH:	DB "/hello.bin",0
LOADING: DB "LOADING",0
PRESS:	DB "PRESS START TO BOOT",0
NOGOOD:	DB "FAILED: ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
