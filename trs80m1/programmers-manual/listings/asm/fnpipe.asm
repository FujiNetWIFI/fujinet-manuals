;=====================================================================
; FNPIPE.ASM -- the FujiNet card's pipe, at ports D0h-D2h.
;
;   D0h  read: the next byte from the FujiNet   write: a byte to it
;   D1h  read: STATUS                           write: CONTROL
;   D2h  read: TICK, which goes up by one every millisecond
;
; STATUS: bit 7 set when a byte is waiting at D0h; bits 6-1 always
; 010110, the card's signature (2Ch, once bits 7 and 0 are masked
; off); bit 0 set when the card's buffer toward the FujiNet is nearly
; full. Writing 08h to CONTROL empties both directions.
;
;   PINIT   is the card there? Carry set if not.
;   PFLUSH  empty both directions
;   PPUT    send A
;   PGET    receive a byte into A, waiting up to DE milliseconds;
;           carry set if none came
;   PWAIT   wait DE milliseconds
;
; The timeouts count TICK, not instructions, so they mean the same on a
; stock 1.77 MHz Model I and on one with a speed-up kit.
;=====================================================================

PDATA   EQU     0D0h
PSTAT   EQU     0D1h
PCTRL   EQU     0D1h
PTICK   EQU     0D2h

STAVAIL EQU     80h             ; STATUS: a byte is waiting
STSIG   EQU     2Ch             ; STATUS: the signature...
STMASK  EQU     7Eh             ; ...in these bits
STFULL  EQU     01h             ; STATUS: hold off a moment
CTFLUSH EQU     08h             ; CONTROL: empty both directions

PINIT:  IN      A,(PSTAT)
        AND     STMASK
        CP      STSIG
        RET     Z               ; equal: carry is clear
        SCF
        RET

PFLUSH: LD      A,CTFLUSH
        OUT     (PCTRL),A
        RET

; STFULL is advice: give the card a few hundred tries, then send anyway.
PPUT:   PUSH    BC
        LD      C,A
        LD      B,0
PPUT1:  IN      A,(PSTAT)
        AND     STFULL
        JR      Z,PPUT2
        DJNZ    PPUT1
PPUT2:  LD      A,C
        OUT     (PDATA),A
        POP     BC
        RET

PGET:   PUSH    BC
        IN      A,(PTICK)
        LD      B,A             ; B: TICK when we last looked
PGET1:  IN      A,(PSTAT)
        RLCA                    ; STAVAIL into carry
        JR      C,PGET2
        CALL    PSPEND          ; time passes...
        JR      NC,PGET1        ; ...but there is some left
        POP     BC
        RET                     ; carry set: nothing came
PGET2:  IN      A,(PDATA)
        POP     BC
        OR      A               ; carry clear: A is the byte
        RET

PWAIT:  PUSH    BC
        IN      A,(PTICK)
        LD      B,A
PWAIT1: CALL    PSPEND
        JR      C,PWAIT2
        LD      A,D
        OR      E
        JR      NZ,PWAIT1
PWAIT2: POP     BC
        RET

; Takes the milliseconds TICK has moved since B off DE, and moves B on.
; Carry set when DE has run out.
PSPEND: IN      A,(PTICK)
        LD      C,A
        SUB     B               ; A: milliseconds gone by
        LD      B,C
        PUSH    HL
        LD      L,A
        LD      H,0
        EX      DE,HL
        OR      A
        SBC     HL,DE           ; what is left, less what went by
        EX      DE,HL
        POP     HL
        RET
