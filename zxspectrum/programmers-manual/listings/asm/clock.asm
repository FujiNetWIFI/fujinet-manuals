;============================================
; CLOCK -- an Interface 2 cartridge that asks
; the FujiNet the time, once a second
;============================================
        ORG  0
        DI
        JP   START
        DEFS 38h-$,0FFh
        EI              ; IM 1: wakes the HALT
        RET
        DEFS 66h-$,0FFh
        RETN

START:  LD   SP,8000h
        IM   1
        CALL CLS
        LD   HL,M_HEAD
        CALL PRS
        LD   BC,FN_PAGEB
        LD   A,FN_MAIL  ; the mailbox: 2000h
        OUT  (C),A
        LD   BC,FN_CTRL
        LD   A,1        ; the window in
        OUT  (C),A
        EI
TICK:   LD   A,45h      ; the clock device:
        LD   E,'I'      ; local time, ISO 8601
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        JR   NZ,NOANS
        LD   DE,0200h   ; row 2, column 0
        CALL AT
        LD   HL,FN_REPLY
        LD   A,(FN_RLEN)
        LD   B,A
        CALL PRN
PAUSE:  LD   B,50       ; a second of frames
WAIT:   HALT
        DJNZ WAIT
        JR   TICK

NOANS:  LD   DE,0200h
        CALL AT
        LD   HL,M_NOANS
        CALL PRS
        JR   PAUSE

M_HEAD: DEFB "FujiNet clock",0
M_NOANS: DEFB "No answer.",0

        INCLUDE "fnzx.inc"
        INCLUDE "cartscr.inc"
FONT:   INCLUDE "font.inc"
        IF   $ > 2000h
        ERROR "code past 2000h"
        ENDIF
