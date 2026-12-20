; NET_RENAME: readme.txt becomes notes.txt on the TNFS host.
	REQ DEV_N1,NET_RENAME,2
	PARB 4
	PARB 0
	PAYS RNSPEC,256
	PI FNDO
	JMP NEXT
RNSPEC:	DB "N:TNFS://localhost/docs/readme.txt,notes.txt",0
