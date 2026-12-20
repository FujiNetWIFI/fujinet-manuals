; FUJI_GET_ADAPTERCONFIG_EXTENDED: the network the FujiNet is on,
; its address and its firmware, all as text.
	REQ DEV_FUJI,FUJI_GET_ADAPTERCONFIG_EXTENDED,0
	PI FNDO		; A = 0: here it is
	CI 0
	BNZ ACFAIL
	AT 0,2
	PRINT FNREPLY	; the SSID, at offset 0
	AT 0,3
	PRINT FNREPLY+140	; the address, as text
	AT 0,4
	PRINT FNREPLY+125	; the firmware's version
ACFAIL:
