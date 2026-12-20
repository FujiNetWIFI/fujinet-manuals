; FUJI_SCAN_NETWORKS: how many networks are in range.
	REQ DEV_FUJI,FUJI_SCAN_NETWORKS,0
	PI FNDO		; it answers when the scan is done
	CI 0
	BNZ SNDONE
	AT 0,2
	DCI FNREPLY
	LM		; the count
	LR 0,A
	PI PRDEC
	PRINT SNFOUND
SNDONE:	JMP NEXT
SNFOUND: DB " NETWORKS",0
