;============================================
; FNZX.INC -- the FujiNet card's mailbox
;============================================
FN_PAGEB EQU  293Bh     ; the page at 2000h
FN_CTRL  EQU  2A3Bh     ; 1: the window in
FN_MAIL  EQU  48h       ; the mailbox's page
FN_REPLY EQU  2000h     ; the answer
FN_ACK   EQU  2400h     ; the SEQ answered
FN_ERR   EQU  2402h     ; 0: it answered
FN_RCMD  EQU  2403h     ; 06h: it said ACK
FN_RLEN  EQU  2404h     ; the answer's length
FN_MAGIC EQU  2409h     ; "FN"
FN_REG   EQU  2500h     ; +n: register n
FN_TX    EQU  2700h     ; the request's bytes

; FNIN: the window in, interrupts off.
FNIN:   DI
        LD   BC,FN_PAGEB
        LD   A,FN_MAIL
        OUT  (C),A
        LD   BC,FN_CTRL
        LD   A,1
        OUT  (C),A
        RET

; FNOUT: the ROM back, interrupts on.
; Keeps the flags.
FNOUT:  LD   BC,FN_CTRL
        LD   A,0
        OUT  (C),A
        EI
        RET

; FNCMD: a request to device A, command
; E, with D parameters to follow.
FNCMD:  LD   HL,FN_REG+5
        LD   (HL),0     ; reg 5: TX restarts
        LD   L,0
        LD   (HL),A     ; reg 0: the device
        INC  L
        LD   (HL),E     ; reg 1: the command
        INC  L
        LD   (HL),D     ; reg 2: parameters
        RET

; FNBYTE: a parameter of one byte, A.
FNBYTE: LD   HL,FN_TX
        LD   (HL),1
        LD   (HL),A
        RET

; FNWORD: a parameter of two bytes, DE.
FNWORD: LD   HL,FN_TX
        LD   (HL),2
        LD   (HL),E
        LD   (HL),D
        RET

; FNCALL: send it and wait, up to 90 s.
; Z: an ACK, the answer at FN_REPLY.
FNCALL: LD   A,(FN_ACK)
        INC  A
        JR   NZ,FNC1
        INC  A          ; SEQ is never 0
FNC1:   LD   (FN_REG+10h),A
        LD   E,A
        LD   D,100      ; 100 x 0.9 s
        LD   BC,0
FNC2:   LD   A,(FN_ACK)
        CP   E
        JR   Z,FNC3
        DEC  BC
        LD   A,B
        OR   C
        JR   NZ,FNC2
        DEC  D
        JR   NZ,FNC2
        INC  D          ; NZ: no answer
        RET
FNC3:   LD   A,(FN_ERR)
        OR   A
        RET  NZ
        LD   A,(FN_RCMD)
        CP   06h
        RET
