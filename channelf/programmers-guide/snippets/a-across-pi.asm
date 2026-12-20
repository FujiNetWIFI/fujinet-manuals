; WRONG: the value meant for SHOWIT does not survive the PI
	LR A,5			; A = the value to show
	PI SHOWIT		; PI leaves the high byte of SHOWIT in A

; RIGHT: pass it in a register, and let the routine fetch it
	LR A,5
	LR 0,A			; r0 = the value
	PI SHOWIT		; SHOWIT starts with LR A,0
