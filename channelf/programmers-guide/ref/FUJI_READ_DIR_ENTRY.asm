; FUJI_READ_DIR_ENTRY: the SD card's top folder's first name, up
; to 22 characters, the most a row of the screen holds.

	REQ DEV_FUJI,FUJI_MOUNT_HOST,1 ; host slot 0, the SD card
	PARB 0
	PI FNDO

	REQ DEV_FUJI,FUJI_OPEN_DIRECTORY,1
	PARB 0
	PAYS ROOT,256	; "/", NUL-padded
	PI FNDO

	REQ DEV_FUJI,FUJI_READ_DIR_ENTRY,2
	PARB 23		; 22 characters and a NUL
	PARB 0		; just the name
	PI FNDO
	CI 0
	BNZ REDONE
	PI FNEOF	; 7Fh 7Fh: the end of the folder
	BZ REDONE
	AT 0,2
	PRINT FNREPLY	; a folder's name ends in /
REDONE:	JMP NEXT
ROOT:	DB "/",0
