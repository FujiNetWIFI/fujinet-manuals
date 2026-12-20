; APETIME_GETTZTIME: the time in the zone APETIME_SETTZ chose (the
; FujiNet's own until one is set), as HH:MM.
	REQ DEV_CLOCK,APETIME_GETTZTIME,0
	PI FNDO

	AT 0,2
	DCI FNREPLY+3
	LM		; the hour
	LR 0,A
	PI PRDEC2
	PRINT CLCOLON
	DCI FNREPLY+4
	LM		; the minute
	LR 0,A
	PI PRDEC2
	JMP NEXT
CLCOLON: DB ":",0
