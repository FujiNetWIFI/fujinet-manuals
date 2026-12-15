;=====================================================================
; FUJIINFO.ASM -- what the FujiNet knows: its network, its eight host
; slots and its eight drive slots, on one screen. Three FujiBus
; commands to device 70h, the FujiNet itself, none with parameters:
;
;   C4h GET_ADAPTERCONFIG_EXTENDED  240 bytes: the network's name at 0,
;       the firmware version at 125, the IP address as text at 140, the
;       MAC address as text at 204
;   F4h READ_HOST_SLOTS             8 x 32 bytes, each a 0-ended name
;   F2h READ_DEVICE_SLOTS           8 x 38 bytes: the host slot, the
;       mode (1 read, 2 write, 40h mounted), the file's name
;=====================================================================

        ORG     5200h

FUJI    EQU     70h             ; the FujiNet device
RXMAX   EQU     600

START:  DI
        LD      SP,STACK
        CALL    CLS
        CALL    PINIT
        JR      NC,START1
        CALL    PRINT
        DEFB    "NO FUJINET CARD AT D0H.",13,0
        JP      EXIT
START1: CALL    PFLUSH

        LD      C,0C4h          ; the network
        CALL    ASKFUJI
        CALL    PRINT
        DEFB    "NETWORK  ",0
        LD      HL,RXBUF+6
        LD      B,23
        CALL    PFIELD
        CALL    PRINT
        DEFB    "ADDRESS  ",0
        LD      HL,RXBUF+6+140
        LD      B,16
        CALL    PNSTR
        CALL    PRINT
        DEFB    13,"FIRMWARE ",0
        LD      HL,RXBUF+6+125
        LD      B,23
        CALL    PFIELD
        CALL    PRINT
        DEFB    "MAC      ",0
        LD      HL,RXBUF+6+204
        LD      B,18
        CALL    PNSTR

        LD      C,0F4h          ; the host slots, 32 bytes each
        CALL    ASKFUJI
        CALL    PRINT
        DEFB    13,13,"HOST SLOTS",13,0
        LD      DE,32
        LD      IX,HOST
        CALL    COLUMNS

        LD      C,0F2h          ; the drive slots, 38 bytes each
        CALL    ASKFUJI
        CALL    PRINT
        DEFB    13,"DRIVE SLOTS",13,0
        LD      DE,38
        LD      IX,DRIVE
        CALL    COLUMNS
        JP      EXIT

; Eight slots of DE bytes from RXBUF+6, as two columns of four: slots
; 1-4 down the left, 5-8 down the right. IX prints one, at HL.
COLUMNS: LD     HL,RXBUF+6
        LD      C,'1'
COLUM1: CALL    ONESLOT         ; slot n on the left...
        PUSH    HL
        LD      B,4             ; ...slot n+4 on the right
COLUM2: ADD     HL,DE
        DJNZ    COLUM2
        LD      A,C
        ADD     A,4
        LD      C,A
        CALL    ONESLOT
        LD      A,C
        SUB     4
        LD      C,A
        POP     HL
        ADD     HL,DE
        CALL    CRLF
        INC     C
        LD      A,C
        CP      '5'
        JR      NZ,COLUM1
        RET

; "n " and the slot at HL, in a 31-character field; keeps BC DE HL.
ONESLOT: PUSH   BC
        PUSH    DE
        PUSH    HL
        LD      A,C
        CALL    CONOUT
        LD      A,' '
        CALL    CONOUT
        CALL    JPIX
        POP     HL
        POP     DE
        POP     BC
        RET
JPIX:   JP      (IX)

; A host slot: its name, or nothing.
HOST:   LD      B,29
        JP      PFIELD

; A drive slot: "R/O NAME", "R/W NAME" or "EMPTY".
DRIVE:  INC     HL              ; past the host slot
        LD      E,(HL)          ; the mode
        INC     HL
        LD      A,(HL)
        OR      A
        JR      NZ,DRIVE1
        LD      HL,NOTHING
        LD      B,29
        JP      PFIELD
DRIVE1: LD      A,'R'
        CALL    CONOUT
        LD      A,'/'
        CALL    CONOUT
        LD      A,E
        AND     2
        LD      A,'W'
        JR      NZ,DRIVE2
        LD      A,'O'
DRIVE2: CALL    CONOUT
        LD      A,' '
        CALL    CONOUT
        LD      B,25
        JP      PFIELD

; FujiNet command C, no params; returns once the FujiNet replies.
ASKFUJI: LD     A,FUJI
        LD      B,0
        CALL    FBNEW
        CALL    FBCALL
        RET     NC
        CALL    PRINT
        DEFB    "THE FUJINET DIDN'T ANSWER.",13,0
        JP      EXIT

NOTHING: DEFB   "EMPTY",0

        INCLUDE "console.asm"
        INCLUDE "fnpipe.asm"
        INCLUDE "fujibus.asm"

TXBUF:  DEFS    64
RXBUF:  DEFS    RXMAX+8
        DEFS    128
STACK:
