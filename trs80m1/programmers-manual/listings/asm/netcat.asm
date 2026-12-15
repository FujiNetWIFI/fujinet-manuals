;=====================================================================
; NETCAT.ASM -- a TCP connection on the FujiNet's network device N1:
; what you type goes out, what comes back goes on the screen. BREAK
; hangs up.
;
; Five FujiBus commands do it all, every one to device 71h (N1:):
;   'O' OPEN    params: mode 12 (read and write), translation 0;
;               data: "N1:TCP://host:port"
;   'W' WRITE   param: the length (two bytes); data: the bytes
;   'S' STATUS  no params; replies bytes waiting (two bytes),
;               connected, error
;   'R' READ    param: how many (two bytes); replies the bytes
;   'C' CLOSE
;=====================================================================

        ORG     5200h

NET1    EQU     71h             ; the network device N1:
RXMAX   EQU     600

START:  DI                      ; the ROM's interrupt vector is EI;RET
        LD      SP,STACK
        CALL    CLS
        CALL    PRINT
        DEFB    "NETCAT FOR THE FUJINET MODEL I CARD",13,0
        CALL    PINIT
        JR      NC,ASK
        CALL    PRINT
        DEFB    "NO FUJINET CARD AT D0H.",13,0
        JP      EXIT

ASK:    CALL    PFLUSH
        CALL    PRINT
        DEFB    "CONNECT TO (HOST:PORT)? ",0
        LD      HL,LINE
        LD      B,60
        CALL    GETLINE
        JP      C,EXIT          ; BREAK
        LD      A,B
        OR      A
        JR      Z,ASK
        LD      (LINELEN),A
        LD      HL,PREFIX       ; SPEC = "N1:TCP://" + the line
        LD      DE,SPEC
        LD      BC,PREFLEN
        LDIR
        LD      HL,LINE
        LD      A,(LINELEN)
        LD      C,A
        LD      B,0
        LDIR
        XOR     A
        LD      (DE),A

        LD      A,NET1          ; OPEN
        LD      C,'O'
        LD      B,2             ; two one-byte params
        CALL    FBNEW
        LD      A,12            ; read and write
        CALL    FBBYTE
        XOR     A               ; no translation
        CALL    FBBYTE
        LD      HL,SPEC
        CALL    FBSTR
        CALL    FBCALL
        JP      C,LOST
        JR      Z,OPENED
        CALL    PRINT
        DEFB    "THE FUJINET COULDN'T OPEN IT.",13,0
        JP      ASK
OPENED: CALL    PRINT
        DEFB    "CONNECTED. BREAK HANGS UP.",13,0

LOOP:   CALL    KEYSCAN
        OR      A
        JR      Z,POLL
        CP      1
        JP      Z,HANGUP        ; BREAK
        LD      (KEY),A
        LD      A,NET1          ; WRITE the key
        LD      C,'W'
        LD      B,5             ; one two-byte param
        CALL    FBNEW
        LD      HL,1
        CALL    FBWORD
        LD      A,(KEY)
        CALL    FBBYTE
        CALL    FBCALL
        JP      C,LOST

POLL:   LD      A,NET1          ; STATUS
        LD      C,'S'
        LD      B,0
        CALL    FBNEW
        CALL    FBCALL
        JP      C,LOST
        LD      E,(HL)          ; bytes waiting
        INC     HL
        LD      D,(HL)
        INC     HL
        LD      A,D
        OR      E
        JR      NZ,READ
        LD      A,(HL)          ; nothing waiting: still connected?
        OR      A
        JR      NZ,LOOP
        CALL    PRINT
        DEFB    13,"THE OTHER END HUNG UP.",13,0
        JR      CLOSE

READ:   LD      HL,256          ; no more than 256 at a time
        OR      A
        SBC     HL,DE
        JR      NC,READ1
        LD      DE,256
READ1:  EX      DE,HL
        LD      A,NET1          ; READ
        LD      C,'R'
        LD      B,5
        CALL    FBNEW
        CALL    FBWORD
        CALL    FBCALL
        JP      C,LOST
        JP      NZ,LOOP
SHOW:   LD      A,B
        OR      C
        JP      Z,LOOP
        LD      A,(HL)
        CP      10              ; the Model I's ENTER already moved down
        CALL    NZ,CONOUT
        INC     HL
        DEC     BC
        JR      SHOW

HANGUP: CALL    PRINT
        DEFB    13,"HANGING UP.",13,0
CLOSE:  LD      A,NET1          ; CLOSE
        LD      C,'C'
        LD      B,0
        CALL    FBNEW
        CALL    FBCALL
        JP      EXIT

LOST:   CALL    PRINT
        DEFB    13,"THE FUJINET STOPPED ANSWERING.",13,0
        JP      EXIT

PREFIX: DEFB    "N1:TCP://"
PREFLEN EQU     $-PREFIX
KEY:    DEFB    0
LINELEN: DEFB   0

        INCLUDE "console.asm"
        INCLUDE "fnpipe.asm"
        INCLUDE "fujibus.asm"

LINE:   DEFS    64
SPEC:   DEFS    80
TXBUF:  DEFS    300
RXBUF:  DEFS    RXMAX+8
        DEFS    128
STACK:
