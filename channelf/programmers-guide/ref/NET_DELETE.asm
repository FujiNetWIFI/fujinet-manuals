; NET_DELETE: remove readme.txt from the TNFS host.
	REQ DEV_N1,NET_DELETE,2
	PARB 4
	PARB 0
	PAYS DLSPEC,256
	PI FNDO
	JMP NEXT
DLSPEC:	DB "N:TNFS://localhost/docs/readme.txt",0
