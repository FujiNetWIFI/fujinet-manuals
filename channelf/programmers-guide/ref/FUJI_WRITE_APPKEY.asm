; FUJI_WRITE_APPKEY: save HI 1976 as app key CF76h/1/1.

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; creator, app, key, mode
	PI FNDO

	REQ DEV_FUJI,FUJI_WRITE_APPKEY,0
	DCI AKDATA
	XDC
	PI FNTXS	; the key's 7 bytes
	PI FNDO
	JMP NEXT

AKWR:	DB 076H,0CFH	; creator CF76h, low byte first
	DB 1,1		; app 1, key 1
	DB 1,0		; mode 1, write; and a 0
AKRD:	DB 076H,0CFH,1,1	; the same key
	DB 0,0		; mode 0, read
AKDATA:	DB "HI 1976",0
