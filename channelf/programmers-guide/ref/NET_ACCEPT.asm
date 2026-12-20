; NET_ACCEPT: listen on port 6502, wait for a call, and take it.

	REQ DEV_N1,NET_OPEN,2
	PARB 12
	PARB 0
	PAYS LURL,256	; listen on port 6502
	PI FNDO
NAWAIT:	REQ DEV_N1,NET_STATUS,0
	PI FNDO
	DCI FNREPLY+2
	LM		; 1 when a call is waiting
	CI 0
	BZ NAWAIT

	REQ DEV_N1,NET_ACCEPT,0
	PI FNDO
	JMP NEXT
LURL:	DB "N:TCP://:6502/",0
