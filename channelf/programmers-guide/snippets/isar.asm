; r16 to r23 through the ISAR: LISU picks the bank of eight,
; LISL the register in it; S reads in place, I steps up after.
	LISU 2			; registers 16-23
	LISL 0			; r16
	LR A,I			; A = r16, ISAR -> r17
	LR 0,A
	LR A,S			; A = r17
