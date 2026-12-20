; ----------------------------------------------------------------
; json.asm -- read a JSON document and pick values out of it.
;
; OPEN the document, and fetch it with NET_STATUS (the cart allows
; STATUS 90 seconds, PARSE only 5). Choose the JSON parser, PARSE
; it, and set its line ending to a NUL, so every value comes back
; ready to draw.
; Then for each line of the table below: NET_QUERY the path, ask
; NET_STATUS how long the value is, and NET_READ it.
; ----------------------------------------------------------------
	CPU F3850
	INCLUDE "bookdefs.inc"

VLEN	EQU VARS		; 2 bytes: a value's length
VPIX	EQU VARS+2		; the row being drawn, in dots

	ORG FN_ROM_BASE
	DB 055H
	DB 000H

START:	DI
	PI CLS
	AT 0,0
	INK CVAL1
	PRINT TITLE
	PI FNCHK
	BZ OPEN
	AT 0,2
	INK CVAL2
	PRINT NOCART
	JMP STOP

; ---- open, parse, and end values with a NUL --------------------
OPEN:	REQ DEV_N1,NET_OPEN,2
	PARB 4			; read: an HTTP GET
	PARB 0
	PAYS URL,256
	PI FNDO
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_STATUS,0
	PI FNDO			; this fetches it: 90 seconds
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_SET_PARSER,1
	PARB 1			; the JSON parser
	PI FNDO
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_PARSE,0
	PI FNDO			; read and parse it all
	CI 0
	BNZ FAILB
	REQ DEV_N1,NET_SET_PARAMETER,2
	PARB 1			; 1: the line ending,
	PARB 0			; a NUL
	PI FNDO
	CI 0
	BZ ASKALL
FAILB:	JMP FAIL		; a BR cannot reach FAIL

; ---- one value a row: draw its label, query, read, draw --------
ASKALL:	LI DORGY+2*DCELLH	; from row 2
	DCI VPIX
	ST
	DCI TABLE
	LR Q,DC			; Q: the next entry of the table

ASK:	LR DC,Q
	LM			; a 0 ends the table
	CI 0
	BZ DONE
	LR DC,Q			; DC0: the entry's label
	LI DORGX
	LR 1,A
	DCI VPIX
	LM
	LR 2,A
	INK CVAL1
	LR DC,Q
	PI DSTR			; the label; DC0 is left past it,
	LR Q,DC			; on the query

	REQ DEV_N1,NET_QUERY,0
	LR DC,Q
	XDC			; DC1: the query
	PI FNTXS		; its exact length: no NULs
	XDC
	LR Q,DC			; past the query: the next entry
	PI FNDO
	CI 0
	BNZ FAILB

	REQ DEV_N1,NET_STATUS,0
	PI FNDO			; bytes waiting: the value
	DCI FNREPLY
	LM
	DCI VLEN
	ST
	REQ DEV_N1,NET_READ,1
	DCI VLEN
	LM
	LR 0,A
	CLR
	LR 1,A
	PI FNPW			; read the value and its NUL
	PI FNDO
	CI 0
	BNZ FAILB

	LI DORGX+8*DCELLW	; the value, at column 8
	LR 1,A
	DCI VPIX
	LM
	LR 2,A
	INK CVAL3
	PRINT FNREPLY
	DCI VPIX
	LM
	AI DCELLH		; the next row
	DCI VPIX
	ST
	JMP ASK

DONE:	REQ DEV_N1,NET_CLOSE,0
	PI FNDO
	BR STOP

FAIL:	PI FNACK		; the JMP lost A: ask again
	LR 0,A
	AT 0,8
	INK CVAL2
	PRINT NOGOOD
	PI PRHEX
STOP:	BR STOP

; ---- the table: a label, then the query, each with a NUL -------
TABLE:	DB "NAME",0,"/name",0
	DB "MAKER",0,"/console/maker",0
	DB "MODEL",0,"/console/model",0
	DB "YEAR",0,"/console/year",0
	DB "GAME",0,"/games/0",0
	DB "PLAYERS",0,"/players",0
	DB 0

TITLE:	DB "JSON DATA.JSON",0
NOGOOD:	DB "FAILED: ",0
NOCART:	DB "NO FUJINET CART",0
URL:	DB "N:HTTP://127.0.0.1:8080/data.json",0

	INCLUDE "booklib.inc"
	INCLUDE "font.inc"

	ORG FN_ROM_BASE+FN_ROM_CLAIM
	DB "FUJI"
	END
