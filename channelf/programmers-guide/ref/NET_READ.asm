; NET_READ: open a page, ask how much there is, and read it.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS URL,256
	PI FNDO

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	REQ DEV_N1,NET_READ,1
	PARW 18		; HELLO FROM THE WEB, not its LF
	PI FNDO
	CI 0
	BNZ NRDONE
	AT 0,2
	PRINT FNREPLY
NRDONE:	JMP NEXT
URL:	DB "N:HTTP://127.0.0.1:8080/hello.txt",0
