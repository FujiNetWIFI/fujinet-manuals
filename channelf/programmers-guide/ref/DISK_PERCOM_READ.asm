; DISK_PERCOM_READ: the blank disk's tracks, from byte 0.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0 ; a blank disk...
	DCI DKHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN
	PAYS DKNAME,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2 ; ...mounted
	PARB 1		; device slot 1: disk 2, 32h
	PARB 2		; to read and write
	PI FNDO

	REQ 032H,DISK_PERCOM_READ,0
	PI FNDO
	AT 0,2
	DCI FNREPLY
	LM		; tracks
	LR 0,A
	PI PRDEC
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image
