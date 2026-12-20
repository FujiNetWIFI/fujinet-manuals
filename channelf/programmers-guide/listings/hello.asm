; ----------------------------------------------------------------
; hello.asm -- is there a FujiNet in the cartridge slot?
;
; The smallest FujiNet program: it clears the screen, looks for
; the cart's "FN" mark, and says what it found, with the
; mailbox's protocol version and whether the cart can reach the
; FujiNet.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

	ORG FN_ROM_BASE
	DB 055H			; a cart starts 55h, or the BIOS
	DB 000H			; ignores it; it skips this byte

START:	DI			; no interrupts: none are used
	PI CLS			; clear the screen, palette 2

	AT 0,0
	INK CVAL1		; blue
	PRINT TITLE

	PI FNCHK		; "FN" at $FC09? Z is set if so
	BZ FOUND
	AT 0,3
	INK CVAL2		; red
	PRINT NOCART
STOP1:	BR STOP1		; nothing more to do

FOUND:	AT 0,2
	INK CVAL3		; green
	PRINT YES

	AT 0,4
	INK CVAL1
	PRINT PROTO		; r1 is left just past the text
	DCI FNPVER
	LM			; the mailbox's protocol version
	LR 0,A
	PI PRHEX		; drawn where PROTO ended

	AT 0,5
	PRINT LINK
	DCI FNSTATE
	LM			; bit 0: the FujiNet is linked
	NI 001H
	BZ DOWN
	INK CVAL3
	PRINT UP
	BR STOP2
DOWN:	INK CVAL2
	PRINT NOTUP
STOP2:	BR STOP2

TITLE:	DB "HELLO, CHANNEL F",0
NOCART:	DB "NO FUJINET CART",0
YES:	DB "FUJINET CART FOUND",0
PROTO:	DB "PROTOCOL ",0
LINK:	DB "LINK ",0
UP:	DB "UP",0
NOTUP:	DB "DOWN",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"		; this keeps the mailbox alive
	END
