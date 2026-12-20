; r2:r3 += r0:r1 (high:low). LR leaves the flags alone, so the
; low byte's carry is still there for LNK.
	LR A,3
	AS 1			; the low bytes; carry out in C
	LR 3,A
	LR A,2
	LNK			; add that carry...
	AS 0			; ...then the high bytes
	LR 2,A			; (a carry out of LNK is lost here:
				;  test it before the AS if it matters)
