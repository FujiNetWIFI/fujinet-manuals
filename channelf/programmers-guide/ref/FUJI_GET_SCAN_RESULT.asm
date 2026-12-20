; FUJI_GET_SCAN_RESULT: the name and strength of the first network
; SCAN_NETWORKS found.
	REQ DEV_FUJI,FUJI_SCAN_NETWORKS,0 ; scan first
	PI FNDO
	REQ DEV_FUJI,FUJI_GET_SCAN_RESULT,1
	PARB 0		; the first, numbered from 0
	PI FNDO
	CI 0
	BNZ SRDONE
	AT 0,2
	PRINT FNREPLY	; its name
	AT 0,3
	PRINT SRSIG
	DCI FNREPLY+33
	LM		; strength: dBm, below zero
	COM
	INC		; made positive
	LR 0,A
	PI PRDEC
	PRINT SRDBM
SRDONE:	JMP NEXT
SRSIG:	DB "SIGNAL -",0
SRDBM:	DB " DBM",0
