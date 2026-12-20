; NET_SET_EOL: lines end in a CR on this TCP channel.

	REQ DEV_N1,NET_OPEN,2
	PARB 12		; read and write
	PARB 0
	PAYS CURL,256
	PI FNDO

	REQ DEV_N1,NET_SET_EOL,0
	LI 0DH
	LR 0,A
	PI FNTXB	; one byte: CR
	PI FNDO
	JMP NEXT
CURL:	DB "N:TCP://127.0.0.1:7000/",0
