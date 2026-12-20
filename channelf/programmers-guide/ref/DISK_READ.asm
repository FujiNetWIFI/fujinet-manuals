; DISK_READ: make and mount a blank IMD disk, and read sector 0;
; the first three tracks of a blank are E5h.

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

	REQ 032H,DISK_READ,1	; disk 2
	PARW 0		; sector 0
	PI FNDO
	PI FNRXL	; r0: 128
	AT 0,2
	PI PRDEC
	PRINT DRBYTES
	JMP NEXT

DKHEAD:	DB 0D2H,007H,080H,000H	; 2002 x 128
	DB 0,1		; host 0, device slot 1
DKNAME:	DB "/disk.imd",0	; an IMD image

DRBYTES: DB " BYTES",0
