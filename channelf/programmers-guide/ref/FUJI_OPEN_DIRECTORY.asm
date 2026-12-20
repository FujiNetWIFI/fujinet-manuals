; FUJI_OPEN_DIRECTORY: open the SD card's top folder, after
; MOUNT_HOST. A pattern may follow the path's NUL:
; "/",0,"*.TXT",0.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	CI 0
	BNZ ODFAIL
	AT 0,2
	PRINT ODOK
ODFAIL:	JMP NEXT
ROOT:	DB "/",0
ODOK:	DB "FOLDER OPEN",0
