; NET_GETCWD: change N1:'s folder, then read it back.
	REQ DEV_N1,NET_CHDIR,0
	PAYS GCDIR,256
	PI FNDO
	REQ DEV_N1,NET_GETCWD,0
	PI FNDO
	AT 0,2
	PRINT FNREPLY	; no NUL, but zeros follow
	JMP NEXT
GCDIR:	DB "N:TNFS://localhost/docs/",0
