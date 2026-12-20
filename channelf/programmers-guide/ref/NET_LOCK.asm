; NET_LOCK: lock readme.txt on the TNFS host. TNFS locks with a
; CHMOD, which the rig's server does not answer: see the notes.
	REQ DEV_N1,NET_LOCK,2
	PARB 4
	PARB 0
	PAYS LKSPEC,256
	PI FNDO
	JMP NEXT
LKSPEC:	DB "N:TNFS://localhost/docs/readme.txt",0
