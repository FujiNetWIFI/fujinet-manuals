; FUJI_QRCODE_OUTPUT: the bitmap's side, then its top row's first
; byte, in hex.

	REQ DEV_FUJI,FUJI_QRCODE_INPUT,1
	PARW 7
	DCI QTXT
	XDC
	PI FNTXS	; FUJINET
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_ENCODE,3
	PARB 1		; version 1: 21 x 21
	PARB 0		; error correction L
	PARB 0		; no URL shortening
	PI FNDO

	REQ DEV_FUJI,FUJI_QRCODE_LENGTH,1
	PARB 2
	PI FNDO
	REQ DEV_FUJI,FUJI_QRCODE_OUTPUT,1
	PARW 64		; all of it: 1 + 21 rows of 3
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM		; 15h: 21 squares a side
	LR 0,A
	PI PRHEX
	AT 0,3
	DCI FNREPLY+1
	LM		; FEh: seven dark, one light
	LR 0,A
	PI PRHEX
	JMP NEXT
QTXT:	DB "FUJINET",0
