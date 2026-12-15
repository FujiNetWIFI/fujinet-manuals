;=====================================================================
; SENDSTR.ASM -- a USR routine for Level II BASIC: send the string
; whose VARPTR is the USR argument out of the RS-232 board, all of it
; in one burst. TERM and WEBGET POKE these 24 bytes in at 7F00h from
; their DATA lines.
;
;   X=USR(VARPTR(A$))
;
; Why: the FujiNet modem takes each burst of bytes as a whole command,
; and BASIC is too slow to send "ATDT..." as one.
;=====================================================================

        ORG     7F00h

        CALL    0A7Fh           ; the ROM: USR's argument into HL
        LD      B,(HL)          ; A$'s descriptor: its length,
        INC     HL
        LD      E,(HL)          ; then where its characters are
        INC     HL
        LD      D,(HL)
        INC     B
        DEC     B
        RET     Z               ; an empty string sends nothing
NEXT:   IN      A,(0EAh)        ; the UART's status: wait until its
        AND     40h             ; transmitter can take a byte
        JR      Z,NEXT
        LD      A,(DE)
        OUT     (0EBh),A        ; and send it
        INC     DE
        DJNZ    NEXT
        RET
