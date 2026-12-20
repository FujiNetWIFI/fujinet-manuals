; BZ FAR would be out of reach (more than 127 bytes):
; branch round a JMP on the opposite condition instead
	LR A,0
	CI 0
	BNZ NEAR		; the opposite of BZ, and near
	JMP FAR			; JMP reaches anywhere (and spoils A)
NEAR:
