;=====================================================================
; OS65D.INC -- the OS-65D V3.3 kernel and BASIC addresses FujiNet BASIC
; uses. Labels are from Ed's disassemblies (refs/disasm, tools/fetch.sh);
; the C1P system disk matches them byte for byte here.
;=====================================================================

; ---- kernel ----------------------------------------------------------
K_TOPRAM    = $2300     ; highest RAM page (PEEK(8960))
K_OUTVEC4   = $2317     ; device 4 (line printer) output vector, addr-1
K_INDEV     = $2321     ; input device bits
K_OUTDEV    = $2322     ; output device bits
K_INCHE     = $2340     ; input a character from the keyboard, echoed
K_OUTCH     = $2343     ; output A to the selected devices; keeps X, Y
K_TRACK     = $265D     ; current track, BCD
K_SECTOR    = $265E     ; sector to read
K_HEADON    = $2754     ; load the head
K_HEADOFF   = $2761     ; unload the head
K_GOTRACK   = $26BC     ; go to track A (BCD)
K_READSEC   = $2967     ; read sector K_SECTOR to ($FE)
K_ERROR     = $2A4B     ; DOS error A: " ERR #n", then the error vector
K_DISPATCH  = $2A84     ; process a DOS command (the hook goes here)
K_TABLEWALK = $2A89     ; ... its command table walk, X = 0
K_PROMPTIN  = $2A6C     ; A* prompt: JSR $2C9B (line input)
K_PROMPTHI  = $2A6F     ; A* prompt: LDA #>$2E1E
K_PROMPTLO  = $2A73     ; A* prompt: LDA #<$2E1E
K_ERRPRT    = $2AC4     ; print " ERR #" and A's low nibble; resets I/O
K_LINEIN    = $2C9B     ; the A* line input (COPIER calls it too)
K_GETPOS    = $2CE5     ; GETCHAR's index (operand of LDY #)
K_CMDLEN    = $2CED     ; GETCHAR's limit (operand of CPY #)
K_SWAP      = $2CF7     ; swap page 0 and page 1 with $2F79/$3079
K_CRLF      = $2D6A     ; print CR LF
K_INLINE    = $2D73     ; print the 0-ended string after the JSR
K_SHIFT     = $3280     ; X=$F8: workspace to its disk form; X=8: back
BZP_DOS     = $2F79     ; BASIC's page 0 while the DOS runs
WS_HEADER   = $3A79     ; workspace header: TXTTAB, VARTAB, tracks, 0
WS_TEXT     = $3A7F     ; program text with no buffers

; DISK! (BASIC $2253): JSR $2A84 at $2268 pushes $226A; the A* prompt's
; JSR $2A84 at $2A77 pushes $2A79.
DISK_RET_HI = $22
DISK_SAVE_S = $226F     ; DISK!'s stack level (operand of LDX #)
DISK_TAIL   = $2271     ; header -> TXTTAB/VARTAB, RTS to BASIC

; ---- BASIC (RAM, $0200-$22FF) -----------------------------------------
B_SIGNATURE = $0200     ; $29 while BASIC is in memory
B_KEYWORDS  = $0284     ; keyword table, last letter | $80, 0 at the end
B_ERROR     = $044E     ; X = error code: "?xx ERROR"
B_STORENUM  = $09C3     ; FAC to the variable at VARPNT (N: integer)
B_EVAL      = $0CCD     ; evaluate the expression at TXTPTR
B_CHKSTR    = $0CBE     ; a string, else ?TM
B_PTRGET    = $0F2E     ; variable at TXTPTR: A/Y = its value
B_STRSPACE  = $1301     ; A bytes of string space: FAC = descriptor
B_STRCOPY   = $1502     ; A bytes from X/Y to the new string
B_FREESTR   = $1520     ; the string result: A = length, X/Y = data
B_GETBYTE   = $1618     ; evaluate to a byte in X, A = the next char
B_FLOAT     = $1B44     ; FAC = $AF/$B0 (hi/lo), X = $90, C = positive
B_ERRTAIL   = $20D7     ; overlay: back to BASIC, " ERROR", TRAP
B_CTRLC     = $20DD     ; overlay: A = 3 while CTRL+C is down

CHRGET      = $C0
CHRGOT      = $C6
TXTPTR      = $C7
VALTYP      = $0E       ; $FF string, 0 number
INTFLG      = $0F       ; $80 integer
VARPNT      = $96
FAC_LEN     = $AE       ; string descriptor in FAC: length, address
FAC_HI      = $AF
FAC_LO      = $B0

; BASIC's page 0, as offsets (BASIC context $00xx, DOS context $2F79+xx)
BZ_STRTMP   = $63       ; string temporaries pointer, $66 when empty
BZ_TXTTAB   = $78
BZ_VARTAB   = $7A
BZ_ARYTAB   = $7C
BZ_STREND   = $7E
BZ_FRETOP   = $80
BZ_MEMSIZ   = $84
BZ_CURLIN   = $86       ; $87 = $FF in direct mode
BZ_OLDTXT   = $8A       ; $8B = 0: no CONT
BZ_DATPTR   = $8E

BE_SN       = $02
BE_FC       = $08
BE_OM       = $0C
BE_TM       = $18
