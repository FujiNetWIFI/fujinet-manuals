;============================================
; PRINT.INC -- text through the ROM's RST 10h
;============================================
; PRS: the string at HL to its 0; HL after it.
PRS:    LD   A,(HL)
        INC  HL
        OR   A
        RET  Z
        RST  10h
        JR   PRS

; PRN: up to B characters at HL, to a 0.
PRN:    LD   A,(HL)
        OR   A
        RET  Z
        RST  10h
        INC  HL
        DJNZ PRN
        RET
