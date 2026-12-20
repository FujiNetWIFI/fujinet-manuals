; FUJI_SET_HOST_PREFIX: paths on host slot 1 are now under /docs.
	REQ DEV_FUJI,FUJI_SET_HOST_PREFIX,1
	PARB 1		; host slot 1
	PAYS SHDOCS,256	; padded: the NUL matters
	PI FNDO
	JMP NEXT
SHDOCS:	DB "/docs",0
