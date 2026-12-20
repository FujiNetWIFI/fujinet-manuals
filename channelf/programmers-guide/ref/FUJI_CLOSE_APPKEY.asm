; FUJI_CLOSE_APPKEY: open a key, then close it unused.

	REQ DEV_FUJI,FUJI_OPEN_APPKEY,0
	DCI AKWR
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; creator, app, key, mode
	PI FNDO

	REQ DEV_FUJI,FUJI_CLOSE_APPKEY,0
	PI FNDO
	JMP NEXT

AKWR:	DB 076H,0CFH	; creator CF76h, low byte first
	DB 1,1		; app 1, key 1
	DB 1,0		; mode 1, write; and a 0
AKRD:	DB 076H,0CFH,1,1	; the same key
	DB 0,0		; mode 0, read
AKDATA:	DB "HI 1976",0
