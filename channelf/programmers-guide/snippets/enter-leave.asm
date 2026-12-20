; OUTER calls INNER, so OUTER saves its own return address first
OUTER:	ENTER			; push PC1 on the BIOS's K stack
	PI INNER		; PC1 = here; INNER returns with POP
	LIS 1			; A = OUTER's result
	LEAVE			; pop it back, carrying A across

INNER:	CLR			; a leaf: it calls nothing,
	POP			; so a plain POP returns
