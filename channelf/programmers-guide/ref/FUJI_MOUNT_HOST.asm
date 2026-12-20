; FUJI_MOUNT_HOST: connect host slot 1 (the second) before reading
; its folders or mounting a file from it.
	REQ DEV_FUJI,FUJI_MOUNT_HOST,1
	PARB 1		; host slot 1, counting from 0
	PI FNDO
	CI 0		; 0: mounted; FNE_NAK: no such host
	BNZ MHFAIL
	AT 0,2
	PRINT MHOK
	JMP NEXT
MHFAIL:	AT 0,2
	PRINT MHNO
	JMP NEXT
MHOK:	DB "HOST 1 MOUNTED",0
MHNO:	DB "NO HOST 1",0
