; NET_MKDIR: a folder called saves on the TNFS host.
	REQ DEV_N1,NET_MKDIR,2
	PARB 4
	PARB 0
	PAYS MKSPEC,256
	PI FNDO
	JMP NEXT
MKSPEC:	DB "N:TNFS://localhost/saves",0
