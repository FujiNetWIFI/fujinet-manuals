; NET_CHDIR: N1:'s files are now in /docs on the TNFS host.
	REQ DEV_N1,NET_CHDIR,0
	PAYS CDDIR,256
	PI FNDO
	JMP NEXT
CDDIR:	DB "N:TNFS://localhost/docs/",0
