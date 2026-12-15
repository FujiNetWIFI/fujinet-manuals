;============================================
; CARTSCR.INC -- a cartridge's own printing:
; no ROM is there to do it
;============================================
CCOL    EQU  7F00h      ; the print position
CROW    EQU  7F01h

; CLS: the screen white, the position 0,0.
CLS:    LD   HL,4000h
        LD   DE,4001h
        LD   BC,1800h
        LD   (HL),0
        LDIR            ; no dots
        LD   (HL),38h   ; black on white
        LD   BC,2FFh
        LDIR
        LD   DE,0
; AT: the position to row D, column E.
AT:     LD   (CCOL),DE
        RET

; PRC: the character in A at the position.
PRC:    PUSH HL
        PUSH DE
        PUSH BC
        SUB  20h
        LD   L,A
        LD   H,0
        ADD  HL,HL
        ADD  HL,HL
        ADD  HL,HL
        LD   DE,FONT
        ADD  HL,DE
        EX   DE,HL      ; DE: its 8 rows
        LD   HL,(CCOL)  ; H row, L column
        LD   A,H
        AND  18h        ; the screen's third
        OR   40h
        LD   B,A
        LD   A,H
        AND  7          ; the row in it
        RRCA
        RRCA
        RRCA
        OR   L
        LD   L,A
        LD   H,B        ; HL: its top byte
        LD   B,8
PRC1:   LD   A,(DE)
        LD   (HL),A
        INC  DE
        INC  H          ; the next row down
        DJNZ PRC1
        LD   HL,CCOL
        INC  (HL)
        POP  BC
        POP  DE
        POP  HL
        RET

; PRS: the string at HL to its 0.
PRS:    LD   A,(HL)
        INC  HL
        OR   A
        RET  Z
        CALL PRC
        JR   PRS

; PRN: B characters at HL.
PRN:    LD   A,(HL)
        CALL PRC
        INC  HL
        DJNZ PRN
        RET
