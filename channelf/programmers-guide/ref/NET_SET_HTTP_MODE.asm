; NET_SET_HTTP_MODE: open with headers, then set one to send.
	REQ DEV_N1,NET_OPEN,2
	PARB 12		; GET, with headers
	PARB 0
	PAYS HURL,256
	PI FNDO
	REQ DEV_N1,NET_SET_HTTP_MODE,2
	PARB 0		; unused, but it must be sent
	PARB 3		; 3: writes are headers to send
	PI FNDO
	JMP NEXT
HURL:	DB "N:HTTP://127.0.0.1:8080/headers",0
