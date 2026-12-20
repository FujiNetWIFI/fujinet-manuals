; ----------------------------------------------------------------
; adapter.asm -- the FujiNet's network settings, on the screen.
;
; One request, FUJI_GET_ADAPTERCONFIG_EXTENDED, answers 240 bytes:
; the settings as numbers and again as text. The text fields end
; in a NUL, so each is drawn straight from the reply window.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

	ORG FN_ROM_BASE
	DB 055H			; a cartridge
	DB 000H

START:	DI
	PI CLS
	PI FNCHK		; a FujiNet cart?
	BZ ASK
	AT 0,0
	INK CVAL2
	PRINT NOCART
STOP1:	BR STOP1

; ---- ask for the settings --------------------------------------
ASK:	REQ DEV_FUJI,FUJI_GET_ADAPTERCONFIG_EXTENDED,0
	PI FNDO			; A = 0: the reply is in
	CI 0
	BZ SHOW
	LR 0,A			; anything else: say which
	AT 0,0
	INK CVAL2
	PRINT FAILED
	PI PRHEX
STOP2:	BR STOP2

; ---- one line a field: a label in blue, the value in green -----
SHOW:	AT 0,0
	INK CVAL1
	PRINT TITLE
	INK CVAL3
	PRINT FNREPLY+125	; the firmware's version, at 125

	AT 0,2
	INK CVAL1
	PRINT LSSID
	INK CVAL3
	PRINT FNREPLY		; the network's name, at 0

	AT 0,3
	INK CVAL1
	PRINT LHOST
	INK CVAL3
	PRINT FNREPLY+33	; the FujiNet's own name

	AT 0,4
	INK CVAL1
	PRINT LIP
	INK CVAL3
	PRINT FNREPLY+140	; its address, as text

	AT 0,5
	INK CVAL1
	PRINT LMASK
	INK CVAL3
	PRINT FNREPLY+172	; the netmask

	AT 0,6
	INK CVAL1
	PRINT LGATE
	INK CVAL3
	PRINT FNREPLY+156	; the gateway

	AT 0,7
	INK CVAL1
	PRINT LDNS
	INK CVAL3
	PRINT FNREPLY+188	; the name server

	AT 0,8
	INK CVAL1
	PRINT LMAC
	INK CVAL3
	PRINT FNREPLY+204	; the MAC address
STOP3:	BR STOP3

TITLE:	DB "FUJINET ",0
NOCART:	DB "NO FUJINET CART",0
FAILED:	DB "NO ANSWER: ",0
LSSID:	DB "SSID ",0
LHOST:	DB "NAME ",0
LIP:	DB "IP   ",0
LMASK:	DB "MASK ",0
LGATE:	DB "GATE ",0
LDNS:	DB "DNS  ",0
LMAC:	DB "MAC  ",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
