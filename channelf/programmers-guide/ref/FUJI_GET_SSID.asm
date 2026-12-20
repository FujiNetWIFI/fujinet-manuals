; FUJI_GET_SSID: the network the FujiNet is set to join.
	REQ DEV_FUJI,FUJI_GET_SSID,0
	PI FNDO
	CI 0
	BNZ GSDONE
	AT 0,2
	PRINT FNREPLY	; the name; the password is at +33
GSDONE:
