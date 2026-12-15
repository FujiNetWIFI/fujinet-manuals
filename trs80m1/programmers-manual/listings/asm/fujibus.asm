;=====================================================================
; FUJIBUS.ASM -- FujiBus requests through the pipe (FNPIPE.ASM).
;
; A packet is a six-byte header, then its parameters, then its data:
;
;   +0 device      +1 command     +2 the whole packet's length, two
;   +4 checksum    +5 descriptor     bytes, low byte first
;
; The descriptor says what parameters follow: 0 none, 1 to 4 that many
; one-byte parameters, 5 one two-byte parameter, 6 two of them, 7 one
; four-byte parameter. The checksum adds every byte of the packet, the
; checksum itself counted as 0, and folds each carry back in at the
; bottom.
;
; It travels SLIP-framed: a C0h before and after it, and inside it
; every C0h sent as DBh DCh and every DBh as DBh DDh. The reply is a
; packet too, from the same device, with the command 06h (ACK) or 15h
; (NAK) and whatever the command returns as its data.
;
;   FBNEW   start a packet: A = device, C = command, B = descriptor
;   FBBYTE  add A                 FBWORD  add HL, low byte first
;   FBSTR   add the 0-ended string at HL (not its 0)
;   FBCALL  send it and wait for the reply. Carry set: no good reply
;           after three tries. Carry clear: Z for ACK, with HL at the
;           reply's data and BC its length; NZ for NAK.
;
; The program supplies TXBUF (the packet) and RXBUF (the reply, RXMAX
; bytes).
;=====================================================================

SLEND   EQU     0C0h            ; SLIP: a frame's ends
SLESC   EQU     0DBh            ; SLIP: escape
SLEEND  EQU     0DCh            ; ...then this for a C0h
SLEESC  EQU     0DDh            ; ...or this for a DBh
ACK     EQU     06h
TRIES   EQU     3
REPLYMS EQU     3000            ; how long to wait for each reply byte

FBNEW:  LD      (TXBUF),A
        LD      A,C
        LD      (TXBUF+1),A
        LD      A,B
        LD      (TXBUF+5),A
        PUSH    HL
        LD      HL,TXBUF+6
        LD      (TXEND),HL
        POP     HL
        RET

FBBYTE: PUSH    HL
        LD      HL,(TXEND)
        LD      (HL),A
        INC     HL
        LD      (TXEND),HL
        POP     HL
        RET

FBWORD: LD      A,L
        CALL    FBBYTE
        LD      A,H
        JR      FBBYTE

FBSTR:  LD      A,(HL)
        OR      A
        RET     Z
        CALL    FBBYTE
        INC     HL
        JR      FBSTR

; The checksum of BC bytes at HL, into A.
FBSUM:  PUSH    DE
        LD      D,0
FBSUM1: LD      A,B
        OR      C
        JR      Z,FBSUM2
        LD      A,D
        ADD     A,(HL)
        ADC     A,0             ; the carry, folded back in
        LD      D,A
        INC     HL
        DEC     BC
        JR      FBSUM1
FBSUM2: LD      A,D
        POP     DE
        RET

FBCALL: LD      A,TRIES
        LD      (TRIESLEFT),A
FBCAL1: CALL    FBSEND
        CALL    FBRECV
        CALL    NC,FBCHECK
        JR      NC,FBCAL2
        CALL    PFLUSH          ; lost our place: start clean, ask again
        LD      HL,TRIESLEFT
        DEC     (HL)
        JR      NZ,FBCAL1
        SCF
        RET
FBCAL2: LD      HL,-6           ; the data follows the reply's header
        ADD     HL,BC
        LD      B,H
        LD      C,L
        LD      HL,RXBUF+6
        LD      A,(RXBUF+1)
        CP      ACK             ; Z for ACK; carry clear, as A >= 06h
        RET

; Fills in the length and checksum, then sends TXBUF framed.
FBSEND: LD      HL,(TXEND)
        LD      DE,TXBUF
        OR      A
        SBC     HL,DE
        LD      B,H
        LD      C,L             ; BC: the packet's length
        LD      (TXBUF+2),BC
        XOR     A
        LD      (TXBUF+4),A
        PUSH    BC
        LD      HL,TXBUF
        CALL    FBSUM
        LD      (TXBUF+4),A
        POP     BC
        LD      HL,TXBUF
        LD      A,SLEND
        CALL    PPUT
FBSEN1: LD      A,B
        OR      C
        JR      Z,FBSEN3
        LD      A,(HL)
        CP      SLEND
        JR      NZ,FBSEN2
        LD      A,SLESC
        CALL    PPUT
        LD      A,SLEEND
        JR      FBSEN9
FBSEN2: CP      SLESC
        JR      NZ,FBSEN9
        CALL    PPUT
        LD      A,SLEESC
FBSEN9: CALL    PPUT
        INC     HL
        DEC     BC
        JR      FBSEN1
FBSEN3: LD      A,SLEND
        JP      PPUT

; Gathers one frame into RXBUF, BC its length once unescaped. Carry
; set if the FujiNet goes quiet, or the frame won't fit.
FBRECV: LD      DE,REPLYMS
        CALL    PGET
        RET     C
        CP      SLEND
        JR      NZ,FBRECV       ; whatever came before the frame
        LD      HL,RXBUF
        LD      BC,0
FBREC1: LD      DE,REPLYMS
        CALL    PGET
        RET     C
        CP      SLEND
        JR      NZ,FBREC2
        LD      A,B
        OR      C
        JR      Z,FBREC1        ; an end, then a start: keep going
        RET                     ; carry clear (OR A above)
FBREC2: CP      SLESC
        JR      NZ,FBREC3
        LD      DE,REPLYMS
        CALL    PGET
        RET     C
        CP      SLEEND
        LD      A,SLEND
        JR      Z,FBREC3
        LD      A,SLESC
FBREC3: LD      (HL),A
        INC     HL
        INC     BC
        PUSH    HL
        LD      HL,RXMAX
        OR      A
        SBC     HL,BC
        POP     HL
        JR      NC,FBREC1
        RET                     ; carry set: too long

; Is RXBUF (BC long) a sound reply from the device we asked? Carry set
; if its length field, its device or its checksum is wrong.
FBCHECK: LD     HL,5
        OR      A
        SBC     HL,BC
        CCF
        RET     C               ; shorter than a header
        LD      HL,(RXBUF+2)
        OR      A
        SBC     HL,BC
        SCF
        RET     NZ
        LD      A,(TXBUF)
        LD      HL,RXBUF
        CP      (HL)
        SCF
        RET     NZ
        LD      A,(RXBUF+4)
        LD      D,A
        XOR     A
        LD      (RXBUF+4),A
        PUSH    BC
        LD      HL,RXBUF
        CALL    FBSUM
        POP     BC
        CP      D
        SCF
        RET     NZ
        OR      A
        RET

TXEND:  DEFW    0
TRIESLEFT: DEFB 0
