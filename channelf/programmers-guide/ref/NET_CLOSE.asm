; NET_CLOSE: open a page, and close it.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	REQ DEV_N1,NET_CLOSE,0
	PI FNDO
	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
