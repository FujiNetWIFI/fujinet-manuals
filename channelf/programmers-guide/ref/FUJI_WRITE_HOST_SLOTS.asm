; FUJI_WRITE_HOST_SLOTS: rename host slot 2 to MYSERVER. The table
; goes whole, so the other slots are sent back as READ_HOST_SLOTS
; gave them.
	REQ DEV_FUJI,FUJI_READ_HOST_SLOTS,0
	PI FNDO
	REQ DEV_FUJI,FUJI_WRITE_HOST_SLOTS,0
	DCI FNREPLY	; slots 0 and 1, as they were
	XDC
	LI 64
	LR 0,A
	PI FNTXN
	PAYS WHNAME,32	; slot 2, the new name
	DCI FNREPLY+96	; slots 3 to 7, as they were
	XDC
	LI 160
	LR 0,A
	PI FNTXN
	PI FNDO
	JMP NEXT
WHNAME:	DB "MYSERVER",0
