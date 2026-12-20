; Is the byte in r0 below 100?  CI computes 100 - A: the carry
; is set when 100 >= A, unsigned, and Z when they are equal.
	LR A,0
	CI 99
	BC BELOW		; 99 >= r0: r0 is below 100
	BR NOTBELOW

; Two registers: add r1 to the complement of r0. The sum is
; r1 - r0 - 1, and the carry is set exactly when r1 > r0,
; for every value of both (negating r0 instead fails at 0).
	LR A,0
	COM			; A = 255 - r0
	AS 1			; A = r1 - r0 - 1
	BC R1BIG		; r1 > r0
