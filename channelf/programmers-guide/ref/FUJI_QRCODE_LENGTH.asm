; FUJI_QRCODE_LENGTH: version 1 as a bitmap: its size, then 21
; rows of 3 bytes: 64.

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
	PARB 2		; 2: a bitmap, eight squares a byte
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
	JMP NEXT
QTXT:	DB "FUJINET",0
