; A 500 Hz tone for about a fifth of a second. Port 5 carries the
; tone in bits 7-6 and the plotter's row in bits 5-0: keep the row,
; as the BIOS's own plotter does.
	INS 5
	NI 03FH			; keep the row
	OI 080H			; tone 2: 500 Hz
	OUTS 5
	LI 18
	LR 3,A
	PI DELAYMS		; about 18 x 11 ms
	INS 5
	NI 03FH			; tone 0: quiet
	OUTS 5
