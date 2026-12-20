; FUJI_GET_ADAPTERCONFIG: the FujiNet's address, from the four
; bytes at offset 97, drawn as decimal numbers with dots.
	REQ DEV_FUJI,FUJI_GET_ADAPTERCONFIG,0
	PI FNDO
	CI 0
	BNZ ACDONE
	AT 0,2
	CLR
	DCI VARS
	ST		; VARS = which number, 0-3
ACNUM:	DCI VARS
	LM
	DCI FNREPLY+97	; localIP
	ADC		; DC0 = localIP + which
	LM
	LR 0,A
	PI PRDEC	; the number, in decimal
	DCI VARS
	LM
	INC
	DCI VARS
	ST		; on to the next
	CI 4
	BZ ACDONE
	PRINT ACDOT
	BR ACNUM
ACDONE:	JMP NEXT
ACDOT:	DB ".",0
