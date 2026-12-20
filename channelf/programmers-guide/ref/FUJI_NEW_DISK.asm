; FUJI_NEW_DISK: a blank disk of 720 sectors of 128 bytes,
; /blank.img on the SD card, for device slot 1.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_NEW_DISK,0
	DCI NDHEAD
	XDC
	LIS 6
	LR 0,A
	PI FNTXN	; the six bytes before the name
	PAYS NDNAME,256
	PI FNDO
	JMP NEXT
NDHEAD:	DB 0D0H,002H	; 720 sectors, low byte first
	DB 080H,000H	; of 128 bytes
	DB 0,1		; host slot 0, device slot 1
NDNAME:	DB "/blank.img",0
