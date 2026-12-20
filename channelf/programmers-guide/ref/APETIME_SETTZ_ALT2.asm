; APETIME_SETTZ_ALT2: on RS-232 this reads the time, with the
; century: HH:MM from bytes 4 and 5.
	REQ DEV_CLOCK,APETIME_SETTZ_ALT2,1
	PARB 0
	PI FNDO

	AT 0,2
	DCI FNREPLY+4
	LM		; the hour
	LR 0,A
	PI PRDEC2
	PRINT CLCOLON
	DCI FNREPLY+5
	LM		; the minute
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLCOLON: DB ":",0
