; NET_TELL: after reading five bytes, the channel is at 5.

	REQ DEV_N1,NET_OPEN,2
	PARB 4		; read
	PARB 0
	PAYS TURL,256
	PI FNDO

	REQ DEV_N1,NET_STATUS,0
	PI FNDO

	REQ DEV_N1,NET_READ,1
	PARW 5
	PI FNDO
	REQ DEV_N1,NET_TELL,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM
	LR 0,A
	PI PRDEC
	JMP NEXT
TURL:	DB "N:TNFS://localhost/docs/readme.txt",0
