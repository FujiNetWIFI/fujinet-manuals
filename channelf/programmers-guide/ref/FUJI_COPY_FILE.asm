; FUJI_COPY_FILE: copy /hello.txt from the SD card (host slot 1,
; counting from 1) to /docs/ on the TNFS host (slot 2).
	REQ DEV_FUJI,FUJI_COPY_FILE,2
	PARB 1		; from host slot 1: SD
	PARB 2		; to host slot 2
	DCI CFSPEC
	XDC
	PI FNTXS	; exactly its length, no NUL
	PI FNDO		; the ACK comes when it is copied
	JMP NEXT
CFSPEC:	DB "/hello.txt|/docs/",0
