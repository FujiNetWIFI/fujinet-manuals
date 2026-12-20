; FUJI_READ_DEVICE_SLOTS: set device slot 0, then read the table
; back and draw slot 0's file name.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0		; device slot 0
	PARB 0		; host slot 0
	PARB 1		; read
	PAYS RDPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_READ_DEVICE_SLOTS,0
	PI FNDO
	CI 0
	BNZ RDDONE
	AT 0,2
	PRINT FNREPLY+2	; slot 0's name
RDDONE:	JMP NEXT
RDPATH:	DB "/docs/readme.txt",0
