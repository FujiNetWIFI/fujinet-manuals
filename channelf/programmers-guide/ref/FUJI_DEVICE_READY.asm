; FUJI_DEVICE_READY: a round trip with no other effect, answered
; with 512 A's: proof of the whole path, mailbox to FujiNet.
	REQ DEV_FUJI,FUJI_DEVICE_READY,0
	PI FNDO
	CI 0
	BNZ DRDONE
	PI FNRXL	; r1:r0 = 512, 0200h
	LR A,1
	DCI VARS
	ST		; keep both: AT uses r1
	LR A,0
	ST
	AT 0,2
	DCI VARS
	LM
	LR 0,A
	PI PRHEX	; the high byte, 02
	DCI VARS+1
	LM
	LR 0,A
	PI PRHEX	; then the low, 00
DRDONE:
