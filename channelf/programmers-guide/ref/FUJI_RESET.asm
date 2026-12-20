; FUJI_RESET: restart the FujiNet. It does not answer: the request
; ends "no link" or "timed out", and here that means it worked.
	REQ DEV_FUJI,FUJI_RESET,0
	PI FNDO		; A = FNE_NOL or FNE_TMO
	DCI VARS
	ST		; keep the code
	AT 0,2
	PRINT RSSENT
	DCI VARS
	LM
	LR 0,A
	PI PRHEX	; 01: the link dropped
	JMP NEXT
RSSENT:	DB "RESET SENT, CODE ",0
