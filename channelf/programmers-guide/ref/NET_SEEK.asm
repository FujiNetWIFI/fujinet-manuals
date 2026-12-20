; NET_SEEK: skip the first two bytes of a file on the TNFS host.

	REQ DEV_N1,NET_OPEN,2
	PARB 4		; read
	PARB 0
	PAYS TURL,256
	PI FNDO

	REQ DEV_N1,NET_SEEK,1
	LIS 2
	LR 0,A
	CLR
	LR 1,A
	LR 2,A
	LR 3,A
	PI FNPL		; offset 2, four bytes
	PI FNDO
	JMP NEXT
TURL:	DB "N:TNFS://localhost/docs/readme.txt",0
