; NET_SET_PARSER: read N1: as JSON.

	REQ DEV_N1,NET_OPEN,2	; N1:
	PARB 4		; mode 4: read (HTTP GET)
	PARB 0		; no end-of-line translation
	PAYS JURL,256
	PI FNDO

	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1		; 1: JSON
	PI FNDO
	JMP NEXT
JURL:	DB "N:HTTP://127.0.0.1:8080/data.json",0
