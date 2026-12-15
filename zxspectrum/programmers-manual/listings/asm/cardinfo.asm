;============================================
; CARDINFO -- the card's own news from the
; mailbox, and one of its own commands
;============================================
        ORG  32768
C_ARG   EQU  FN_REG+14h ; arguments 0-7
C_CMD   EQU  FN_REG+1Ch ; the card command
C_SEQ   EQU  FN_REG+1Dh ; writing it: send
C_ACK   EQU  2423h      ; the SEQ it did
C_ERR   EQU  2424h      ; 0: it did it
MODEL   EQU  2420h      ; 1 48K, 2 128K, 3 +3
SETS    EQU  2430h      ; its settings
FORCED  EQU  2431h      ; those held off

START:  LD   A,2
        CALL 1601h      ; print to the screen
        CALL FNIN
        LD   HL,(FN_MAGIC)
        LD   DE,4E46h   ; "FN"
        OR   A
        SBC  HL,DE
        JR   NZ,NOCARD
        LD   A,(MODEL)
        LD   (V_MOD),A
        XOR  A          ; SETTINGS: turn on
        LD   (C_ARG),A  ; nothing, and turn
        LD   (C_ARG+1),A ; nothing off
        LD   A,2
        LD   (C_CMD),A
        LD   A,(C_ACK)
        INC  A
        LD   E,A
        LD   (C_SEQ),A  ; send it
        LD   BC,0
WAIT:   LD   A,(C_ACK)
        CP   E
        JR   Z,DONE
        DEC  BC
        LD   A,B
        OR   C
        JR   NZ,WAIT
        DEC  A          ; FFh: no answer
        JR   DONE1
DONE:   LD   A,(C_ERR)
DONE1:  LD   (V_ERR),A
        LD   A,(SETS)
        LD   (V_SETS),A
        LD   A,(FORCED)
        LD   (V_FORC),A
        CALL FNOUT
        LD   HL,M_MOD
        LD   A,(V_MOD)
        CALL SHOW
        LD   A,(V_SETS)
        CALL SHOW
        LD   A,(V_FORC)
        CALL SHOW
        LD   A,(V_ERR)
; SHOW: the text at HL, then A in decimal.
SHOW:   PUSH AF
        CALL PRS
        POP  AF
        PUSH HL
        CALL 2D28h      ; STACK-A
        CALL 2DE3h      ; PRINT-FP
        LD   A,13
        RST  10h
        POP  HL
        RET

NOCARD: CALL FNOUT
        LD   HL,M_CARD
        JP   PRS

M_MOD:  DEFB "Model         ",0
        DEFB "Settings      ",0
        DEFB "Forced off    ",0
        DEFB "SETTINGS said ",0
M_CARD: DEFB "No FujiNet card.",13,0
V_MOD:  DEFB 0
V_SETS: DEFB 0
V_FORC: DEFB 0
V_ERR:  DEFB 0

        INCLUDE "fnzx.inc"
        INCLUDE "print.inc"
