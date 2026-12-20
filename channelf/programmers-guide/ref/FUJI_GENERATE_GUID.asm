; FUJI_GENERATE_GUID: 36 characters, two rows: copy the first 18
; into RAM with a NUL after them, then draw the rest from the
; reply.
	REQ DEV_FUJI,FUJI_GENERATE_GUID,0
	PI FNDO
	DCI FNREPLY
	XDC
	DCI BUF
	LI 18
	LR 0,A
	PI MOVE		; DC0 is left at BUF+18
	CLR
	ST		; end the copy
	AT 0,2
	PRINT BUF
	AT 0,3
	PRINT FNREPLY+18
