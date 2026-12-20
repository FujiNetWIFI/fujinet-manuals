; FUJI_SET_DEVICE_FULLPATH: device slot 0 is the file /hello.bin
; on host slot 0, to read. MOUNT_IMAGE then mounts it.
	REQ DEV_FUJI,FUJI_SET_DEVICE_FULLPATH,3
	PARB 0		; device slot 0
	PARB 0		; host slot 0
	PARB 1		; read
	PAYS SFPATH,256
	PI FNDO
	JMP NEXT
SFPATH:	DB "/hello.bin",0
