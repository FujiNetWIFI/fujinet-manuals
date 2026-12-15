;============================================
; SPECTRANET -- with the card in SpectraNet
; mode: a line to a TCP server and its
; answer back, through SpectraNet's calls
;============================================
        ORG  32768
HLCALL  EQU  3FFAh      ; it in, CALL (HL)
IXCALL  EQU  3FFDh      ; the same, CALL (IX)
SOCKET  EQU  3E00h      ; its jump table
CLOSE   EQU  3E03h
CONNECT EQU  3E0Fh
SEND    EQU  3E12h
RECV    EQU  3E15h
GETHOST EQU  3E27h      ; GETHOSTBYNAME
TCP     EQU  1          ; SOCK_STREAM

START:  LD   A,2
        CALL 1601h      ; print to the screen
        LD   HL,HOST    ; the name to its
        LD   DE,ADDR    ; 4-byte address
        LD   IX,GETHOST
        CALL IXCALL
        JR   C,ERR
        LD   C,TCP
        LD   HL,SOCKET
        CALL HLCALL
        JR   C,ERR
        LD   (FD),A
        LD   DE,ADDR
        LD   BC,8097    ; the port
        LD   HL,CONNECT
        CALL HLCALL
        JR   C,ERR
        LD   A,(FD)
        LD   DE,MSG
        LD   BC,MSGLEN
        LD   HL,SEND
        CALL HLCALL
        JR   C,ERR
        LD   A,(FD)
        LD   DE,BUF
        LD   BC,64      ; up to 64 bytes
        LD   HL,RECV    ; waits for them
        CALL HLCALL
        JR   C,ERR
        LD   HL,BUF     ; BC came
SHOW:   LD   A,(HL)
        CP   10         ; not line feeds
        CALL NZ,10h
        INC  HL
        DEC  BC
        LD   A,B
        OR   C
        JR   NZ,SHOW
        LD   A,(FD)
        LD   HL,CLOSE
        JP   HLCALL     ; and back to BASIC

ERR:    LD   HL,M_ERR
ERR1:   LD   A,(HL)
        RST  10h
        INC  HL
        CP   13
        JR   NZ,ERR1
        RET

HOST:   DEFB "127.0.0.1",0
MSG:    DEFB "hello spectranet",13,10
MSGLEN  EQU  $-MSG
M_ERR:  DEFB "No connection.",13
FD:     DEFB 0
ADDR:   DEFS 4
BUF:    DEFS 64
