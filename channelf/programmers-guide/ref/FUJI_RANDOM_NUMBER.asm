; FUJI_RANDOM_NUMBER: four random bytes, drawn in hex.
	REQ DEV_FUJI,FUJI_RANDOM_NUMBER,0
	PI FNDO
	AT 0,2
	DCI FNREPLY+3	; the high byte first
	LM
	LR 0,A
	PI PRHEX
	DCI FNREPLY+2
	LM
	LR 0,A
	PI PRHEX
