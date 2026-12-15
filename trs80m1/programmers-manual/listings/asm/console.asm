;=====================================================================
; CONSOLE.ASM -- the screen and keyboard, through the Level II ROM, so
; a program works booted on its own or as a /CMD under a DOS.
;
;   CLS      clear the screen         CONOUT  print A
;   CRLF     start a new line         PHEX    print A as two hex digits
;   PRINT    print the 0-ended string that follows the CALL
;   PSTR     print the 0-ended string at HL
;   PNSTR    print up to B bytes at HL, stopping at a 0
;   PFIELD   the same, then spaces to make B in all
;   KEYSCAN  A = the key being pressed, or 0 (BREAK is 01h)
;   GETLINE  read a line into HL, at most B keys; B = how many,
;            carry set if BREAK was pressed
;   EXIT     back to the DOS; with none, stop here
;=====================================================================

ROMKEY  EQU     002Bh           ; scan the keyboard: A = key or 0
ROMOUT  EQU     0033h           ; display A
ROMLINE EQU     0040h           ; read a line: HL buffer, B its size
ROMCLS  EQU     01C9h           ; clear the screen, cursor home
DOSRET  EQU     402Dh           ; a DOS's way back; JP 5000h with none

CLS:    PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    ROMCLS
        JR      POPALL

CONOUT: PUSH    BC
        PUSH    DE
        PUSH    HL
        CALL    ROMOUT
POPALL: POP     HL
        POP     DE
        POP     BC
        RET

KEYSCAN: PUSH   BC
        PUSH    DE
        PUSH    HL
        CALL    ROMKEY
        JR      POPALL

GETLINE: PUSH   DE
        PUSH    HL
        CALL    ROMLINE
        POP     HL
        POP     DE
        RET

CRLF:   LD      A,0Dh
        JR      CONOUT

PRINT:  EX      (SP),HL
PRINT1: LD      A,(HL)
        INC     HL
        OR      A
        JR      Z,PRINT2
        CALL    CONOUT
        JR      PRINT1
PRINT2: EX      (SP),HL
        RET

PSTR:   LD      A,(HL)
        OR      A
        RET     Z
        CALL    CONOUT
        INC     HL
        JR      PSTR

PNSTR:  LD      A,(HL)
        OR      A
        RET     Z
        CALL    CONOUT
        INC     HL
        DJNZ    PNSTR
        RET

PFIELD: LD      A,(HL)
        OR      A
        JR      Z,PFIEL1
        CALL    CONOUT
        INC     HL
        DJNZ    PFIELD
        RET
PFIEL1: LD      A,' '
        CALL    CONOUT
        DJNZ    PFIEL1
        RET

PHEX:   PUSH    AF
        RRCA
        RRCA
        RRCA
        RRCA
        CALL    PHEX1
        POP     AF
PHEX1:  AND     0Fh
        ADD     A,'0'
        CP      '9'+1
        JR      C,PHEX2
        ADD     A,7
PHEX2:  JR      CONOUT

; A DOS puts its own way back in place of the ROM's JP 5000h.
EXIT:   LD      HL,(DOSRET+1)
        LD      DE,5000h
        OR      A
        SBC     HL,DE
        JP      NZ,DOSRET
        CALL    PRINT
        DEFB    13,"PRESS RESET.",0
EXIT1:  JR      EXIT1           ; (HALT would be taken as a RESET)
