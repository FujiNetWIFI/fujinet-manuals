; NET_STATUS: how many bytes the page has, and whether all is
; well.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	CI 0
	BNZ NSDONE
	AT 0,2
	DCI FNREPLY
	LM		; bytes waiting, low byte
	LR 0,A
	PI PRDEC
	PRINT NSWAIT
NSDONE:	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
NSWAIT:	DB " BYTES WAITING",0
