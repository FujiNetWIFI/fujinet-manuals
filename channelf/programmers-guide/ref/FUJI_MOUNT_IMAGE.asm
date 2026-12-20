; FUJI_MOUNT_IMAGE: mount device slot 0's file. A Channel F image
; goes to the cart, which says how it went at $FC06.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0
	PARB 0
	PARB 1
	PAYS MIPATH,256
	PI FNDO
	REQ DEV_FUJI,FUJI_MOUNT_IMAGE,2
	PARB 0		; device slot 0
	PARB 1		; read
	PI FNDO
	AT 0,2
	PRINT MISTATE
	DCI FNBSTAT
	LM		; 2: the image is all on the cart
	LR 0,A
	PI PRHEX
	JMP NEXT
MIPATH:	DB "/hello.bin",0
MISTATE: DB "BOOT STATE ",0
