; NET_UNLOCK: as NET_LOCK: on TNFS a CHMOD, which the rig's server
; does not answer.
	REQ DEV_N1,NET_UNLOCK,2
	PARB 4
	PARB 0
	PAYS ULSPEC,256
	PI FNDO
	JMP NEXT
ULSPEC:	DB "N:TNFS://localhost/docs/readme.txt",0
