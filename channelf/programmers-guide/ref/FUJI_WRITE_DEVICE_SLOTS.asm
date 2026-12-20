; FUJI_WRITE_DEVICE_SLOTS: device slot 1 holds /hello.txt, to
; read; make it read and write. The table goes whole: the rest
; goes back as READ_DEVICE_SLOTS gave it.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 1		; device slot 1
	PARB 0		; host slot 0
	PARB 1		; read
	PAYS WDPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_READ_DEVICE_SLOTS,0
	PI FNDO
	REQ DEV_FUJI,FUJI_WRITE_DEVICE_SLOTS,0
	DCI FNREPLY	; slot 0, as it was
	XDC
	LI 38
	LR 0,A
	PI FNTXN
	CLR
	LR 0,A
	PI FNTXB	; slot 1: host slot 0
	LIS 2
	LR 0,A
	PI FNTXB	; slot 1: mode 2, read and write
	DCI FNREPLY+40	; slot 1's name, and slots 2-7
	XDC
	LI 200		; 264 bytes: in two runs,
	LR 0,A		; as FNTXN sends 256 at most
	PI FNTXN
	LI 64
	LR 0,A
	PI FNTXN	; DC1 kept its place
	PI FNDO
	JMP NEXT
WDPATH:	DB "/hello.txt",0
