;============================================
; NETCAT -- keys to a TCP server, its answers
; to the screen; BREAK ends it
;============================================
        ORG  32768
N1      EQU  71h        ; the first N: device
FLAGS   EQU  5C3Bh
LAST_K  EQU  5C08h

START:  LD   A,2
        CALL 1601h      ; print to the screen
        CALL FNIN
        LD   A,N1
        LD   E,'O'      ; OPEN
        LD   D,2
        CALL FNCMD
        LD   A,12       ; read and write
        CALL FNBYTE
        LD   A,3        ; CR LF to ENTER
        CALL FNBYTE
        LD   HL,URL
URL1:   LD   A,(HL)
        LD   (FN_TX),A
        INC  HL
        OR   A
        JR   NZ,URL1
        CALL FNCALL
        CALL FNOUT
        JP   NZ,FAIL
        LD   HL,M_OPEN
        CALL PRS

LOOP:   HALT            ; a frame: keys read
        CALL 1F54h      ; BREAK-KEY
        JP   NC,QUIT
        LD   HL,FLAGS
        BIT  5,(HL)     ; a new key?
        JR   Z,POLL
        RES  5,(HL)
        LD   A,(LAST_K)
        CALL SEND
POLL:   CALL FNIN
        LD   A,N1
        LD   E,'S'      ; STATUS
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        JP   NZ,LOST
        LD   A,(FN_REPLY+2)
        OR   A          ; still connected?
        JP   Z,LOST
        LD   DE,(FN_REPLY)
        LD   A,D        ; bytes waiting
        OR   E
        JR   Z,IDLE
        LD   A,D
        OR   A
        JR   Z,READ
        LD   DE,255     ; 255 at most
READ:   LD   A,N1
        LD   E,'R'      ; READ
        LD   D,1
        PUSH DE
        CALL FNCMD
        POP  DE
        CALL FNWORD
        CALL FNCALL
        JP   NZ,LOST
        LD   A,(FN_RLEN)
        OR   A
        JR   Z,IDLE
        PUSH AF         ; how many came
        LD   C,A
        LD   B,0
        LD   HL,FN_REPLY
        LD   DE,BUF
        LDIR
        CALL FNOUT
        POP  BC
        LD   HL,BUF
SHOW:   LD   A,(HL)
        CP   10         ; a line feed: nothing
        CALL NZ,10h
        INC  HL
        DJNZ SHOW
        JR   LOOP
IDLE:   CALL FNOUT
        JR   LOOP

; SEND: the key in A, if it can be sent.
SEND:   CP   13
        JR   Z,SEND1
        CP   32
        RET  C
        CP   128
        RET  NC
SEND1:  PUSH AF
        CALL FNIN
        LD   A,N1
        LD   E,'W'      ; WRITE
        LD   D,1
        CALL FNCMD
        LD   DE,1       ; one byte
        CALL FNWORD
        POP  AF
        LD   (FN_TX),A
        CALL FNCALL
        JP   FNOUT

QUIT:   CALL 1F54h      ; BREAK let go?
        JR   NC,QUIT
        CALL FNIN
        LD   A,N1
        LD   E,'C'      ; CLOSE
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        CALL FNOUT
        LD   HL,M_DONE
        JP   PRS
LOST:   CALL FNOUT
FAIL:   LD   HL,M_FAIL
        JP   PRS

URL:    DEFB "N:TCP://127.0.0.1:8097",0
M_OPEN: DEFB "Connected. BREAK ends.",13,0
M_DONE: DEFB 13,"Closed.",13,0
M_FAIL: DEFB 13,"No connection.",13,0

        INCLUDE "fnzx.inc"
        INCLUDE "print.inc"

BUF:    DEFS 255
