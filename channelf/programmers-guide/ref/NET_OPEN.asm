; NET_OPEN: open a web page on N1: to read.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	CI 0
	BNZ NODONE
	AT 0,2
	PRINT NOOK
NODONE:	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
NOOK:	DB "OPEN",0
