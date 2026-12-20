; DISK_WRITE: write 128 bytes to sector 1 of a new disk.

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

	REQ 032H,DISK_WRITE,1
	PARW 1		; sector 1
	DCI DKDATA	; 128 bytes
	XDC
	LI 128
	LR 0,A
	PI FNTXN
	PI FNDO
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image

DKDATA:	DB "CHANNEL F SECTOR ",0
	DB 110 DUP 0
