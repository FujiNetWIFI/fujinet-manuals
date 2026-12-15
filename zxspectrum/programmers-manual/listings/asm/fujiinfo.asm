;============================================
; FUJIINFO -- the FujiNet's network settings,
; asked for by hand through the mailbox
;============================================
        ORG  32768

START:  LD   A,2
        CALL 1601h     ; print to the screen
        CALL FNIN
        LD   HL,(FN_MAGIC)
        LD   DE,4E46h   ; "FN"
        OR   A
        SBC  HL,DE
        JR   NZ,NOCARD
        LD   A,70h      ; the FujiNet device:
        LD   E,0C4h     ; its settings
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        JR   NZ,NOANS
        LD   HL,FN_REPLY
        LD   DE,BUF
        LD   BC,240
        LDIR            ; keep it in RAM
        CALL FNOUT
        LD   HL,FIELDS
SHOW:   LD   A,(HL)
        OR   A
        RET  Z          ; back to BASIC
        CALL PRS        ; the field's name
        LD   E,(HL)     ; where it is
        INC  HL
        LD   B,(HL)     ; how long it can be
        INC  HL
        PUSH HL
        LD   HL,BUF
        LD   D,0
        ADD  HL,DE
        CALL PRN
        LD   A,13
        RST  10h
        POP  HL
        JR   SHOW

NOCARD: CALL FNOUT
        LD   HL,M_CARD
        JP   PRS
NOANS:  CALL FNOUT
        LD   HL,M_ANS
        JP   PRS

M_CARD: DEFB "No FujiNet card.",13,0
M_ANS:  DEFB "No answer.",13,0

; name, offset in the answer, length
FIELDS: DEFB "FujiNet  ",0,125,15
        DEFB "SSID     ",0,0,23
        DEFB "Hostname ",0,33,23
        DEFB "IP       ",0,140,16
        DEFB "Gateway  ",0,156,16
        DEFB "DNS      ",0,188,16
        DEFB "Netmask  ",0,172,16
        DEFB "MAC      ",0,204,18
        DEFB 0

        INCLUDE "fnzx.inc"
        INCLUDE "print.inc"

BUF:    DEFS 240
