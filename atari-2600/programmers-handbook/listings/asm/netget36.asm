; netget36.asm -- netget on the 36-column kernel, with the picture kept up.
;
; The same four steps as netget.asm -- OPEN, STATUS until the count settles,
; READ, CLOSE -- but none of them is waited for. Each is LAUNCHED in the
; vertical blank, and its answer is looked for once a frame after that, so
; the kernel draws every frame of the round trip. While a step is out the
; cartridge renders no text, so what moves on the screen is the band: a
; notch the 6507 walks along the bar through two zero-page bytes.

        CPU     6502
        INCLUDE "vcs.inc"

; ---------------- zero page ----------------
K36PAR  EQU     $81             ; the kernel's frame parity, 0 or 4
SAVSP   EQU     $82             ; S, while the kernel owns it
FRMPH   EQU     $84             ; 1 while a blank frame runs out
APERR   EQU     $8C             ; what went wrong, if anything
STATE   EQU     $8D             ; the step: an index into STEPS
NAVLO   EQU     $90             ; bytes waiting, from STATUS
NAVHI   EQU     $91
NPRLO   EQU     $92             ; the previous reading
NPRHI   EQU     $93
NTRY    EQU     $94             ; STATUS readings taken
NSRC    EQU     $95             ; the reply cursor
NLEN    EQU     $96             ; bytes READ
NROW    EQU     $97             ; the next text row
TGEN    EQU     $98             ; TEXTGEN when the last row was sent
WAITLO  EQU     $99             ; frames drawn while a step was out
WAITHI  EQU     $9A
STEPLO  EQU     $9B             ; frames this step has been out
STEPHI  EQU     $9C
BANDP1  EQU     $9D             ; the band's playfield
BANDP2  EQU     $9E
BANDX   EQU     $9F             ; the notch's position, 0-15

        INCLUDE "fujinet.inc"
        INCLUDE "netdefs.inc"
        INCLUDE "devdefs.inc"

BANDROW EQU     2
BANDCOL EQU     $C6             ; green, the notch black
NROW0   EQU     4               ; the first row of the page
NROWN   EQU     12              ; one past the last
NTRIES  EQU     30              ; STATUS readings before giving up
STEPMAX EQU     600             ; frames a step may take: ten seconds
COLOK   EQU     $0E
COLERR  EQU     $46

        ORG     $1000

START:  ldx     #$FF
        txs
        lda     #0
CLRLP:  sta     $00,x
        dex
        bne     CLRLP
        sta     $00
        lda     #2
        sta     VBLANK
        jsr     DINIT
        jsr     FNCHK
        beq     GOTCART
NOCART: jsr     NEWFRM
NOC1:   jsr     FNFCHK
        jmp     NOC1

GOTCART:
        jsr     NEWFRM
        lda     #BANDROW
        ldx     #BANDP1
        ldy     #BANDCOL
        jsr     K36ON
        lda     #(TTITLE)&$FF
        sta     FNPTRL
        lda     #(TTITLE)>>8
        sta     FNPTRH
        lda     #0
        ldx     #COLOK
        jsr     K36STR
        lda     #(TURL+2)&$FF   ; the URL, without "N:"
        sta     FNPTRL
        lda     #(TURL+2)>>8
        sta     FNPTRH
        lda     #1
        ldx     #$9E
        jsr     K36STR
        lda     #$FF
        sta     NPRLO
        sta     NPRHI
        lda     #NROW0
        sta     NROW
        jmp     DLRUN           ; STATE 0: OPEN, launched by the next APPVBL

; ---------------- APPVBL: one step of the work per frame ----------------
APPVBL: lda     STATE
        asl     a
        tax
        lda     STEPS+1,x
        pha
        lda     STEPS,x
        pha
        rts                     ; to STEPS[STATE], which returns to DLOOP

STEPS:  DW      SOPEN-1, SWAIT-1, SSTAT-1, SWAIT-1, SREAD-1, SWAIT-1
        DW      SROWS-1, SCLOS-1, SWAIT-1, SDONE-1, SDONE-1
ST_OPEN EQU     0
ST_STAT EQU     2
ST_READ EQU     4
ST_ROWS EQU     6
ST_CLOS EQU     7
ST_DONE EQU     9

; ---------------- the launches ----------------
SOPEN:  lda     #NETDEV
        sta     FNDEV
        lda     #NCOPEN
        sta     FNCMD
        lda     #2
        sta     FNNPR
        jsr     FNBEG
        lda     #NMHTTPG
        jsr     FNPB
        lda     #NTRNONE
        jsr     FNPB
        ldy     #0
SOP1:   lda     TURL,y
        beq     LAUNCH
        sta     FNTX
        iny
        bne     SOP1

SSTAT:  lda     #NETDEV
        sta     FNDEV
        lda     #NCSTAT
        sta     FNCMD
        lda     #2
        sta     FNNPR
        jsr     FNBEG
        lda     #0
        jsr     FNPB
        lda     #0
        jsr     FNPB
        jmp     LAUNCH

; READ takes ONE two-byte parameter, the count: what is waiting, at most 255.
SREAD:  lda     #NETDEV
        sta     FNDEV
        lda     #NCREAD
        sta     FNCMD
        lda     #1
        sta     FNNPR
        jsr     FNBEG
        lda     NAVLO
        ldx     NAVHI
        beq     SRD1
        lda     #255
SRD1:   sta     NLEN
        ldx     #0
        jsr     FNPW
        jmp     LAUNCH

SCLOS:  lda     #NETDEV
        sta     FNDEV
        lda     #NCCLOSE
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        ; falls through

; LAUNCH -- commit SEQ = ACKSEQ + 1 and move to the wait. Nothing waits here.
LAUNCH: lda     FNACKS
        clc
        adc     #1
        bne     LCH1
        lda     #1
LCH1:   sta     FNSEQ
        ldx     #FR_SEQ
        jsr     FNRW
        lda     #0
        sta     STEPLO
        sta     STEPHI
        inc     STATE
        rts

; ---------------- SWAIT: once a frame, has the answer come? ----------------
SWAIT:  lda     FNACKS
        cmp     FNSEQ
        beq     SWT2
        inc     WAITLO          ; not yet: count the frame, and carry on
        bne     SWT1
        inc     WAITHI
SWT1:   inc     STEPLO
        bne     SWT0
        inc     STEPHI
SWT0:   lda     STEPHI
        cmp     #(STEPMAX)>>8
        bcc     SWT9
        lda     STEPLO
        cmp     #(STEPMAX)&$FF
        bcc     SWT9
        lda     #FNEWAIT
        jmp     FAIL
SWT9:   jmp     BAND
SWT2:   lda     FNERR
        bne     SWTF
        jsr     FNACK
        beq     SWT3
SWTF:   jmp     FAIL
SWT3:   inc     STATE           ; answered: the step's own follow-up
        lda     STATE
        cmp     #ST_STAT+2
        beq     GOTSTAT
        cmp     #ST_READ+2
        beq     GOTREAD
        rts

; Two readings that agree, and not zero: settled. Otherwise read again.
GOTSTAT:
        lda     FNRPLY+NSAVLO
        sta     NAVLO
        lda     FNRPLY+NSAVHI
        sta     NAVHI
        cmp     NPRHI
        bne     GST1
        lda     NAVLO
        cmp     NPRLO
        bne     GST1
        ora     NAVHI
        bne     GST9            ; on to READ
GST1:   lda     NAVLO
        sta     NPRLO
        lda     NAVHI
        sta     NPRHI
        lda     #ST_STAT
        sta     STATE
        inc     NTRY
        lda     NTRY
        cmp     #NTRIES
        bcc     GST9
        lda     #FNEWAIT
        jmp     FAIL
GST9:   rts

GOTREAD:
        lda     FNRXLO          ; what came back, which may be less
        sta     NLEN
        lda     #0
        sta     NSRC
        lda     FNBTXG          ; as if a row had just landed
        eor     #$80
        sta     TGEN
        rts

; ---------------- SROWS: one line of the page per frame ----------------
; The last row must have landed before the next is begun: one row slot.
SROWS:  lda     FNBTXG
        eor     TGEN
        bpl     SRW9            ; still rendering
        lda     NSRC
        cmp     NLEN
        bcs     SRWEND
        lda     NROW
        cmp     #NROWN
        bcs     SRWEND
        sta     FNRSEL+FH_TROW
        ldy     #0
        ldx     NSRC
SRW1:   cpx     NLEN
        bcs     SRW3
        lda     FNRPLY,x
        inx
        cmp     #$0A            ; LF ends the line
        beq     SRW3
        cmp     #$0D            ; CR is skipped
        beq     SRW1
        sta     FNRSEL+FH_TCHR
        iny
        cpy     #K36COL
        bcc     SRW1
SRW3:   stx     NSRC
        inc     NROW
        lda     FNBTXG
        sta     TGEN
        lda     #COLOK
        sta     FNRSEL+FH_TEND
SRW9:   rts
SRWEND: lda     #ST_CLOS
        sta     STATE
        rts

; ---------------- SDONE: the footer, once ----------------
SDONE:  lda     STATE
        cmp     #ST_DONE+1
        beq     SDN9
        inc     STATE           ; never again
        lda     #13
        sta     FNRSEL+FH_TROW
        ldx     #0
SDN1:   lda     TDONE,x
        beq     SDN2
        sta     FNRSEL+FH_TCHR
        inx
        bne     SDN1
SDN2:   lda     WAITHI
        jsr     FNHEX
        lda     WAITLO
        jsr     FNHEX
        ldx     #0
SDN3:   lda     TDONE2,x
        beq     SDN4
        sta     FNRSEL+FH_TCHR
        inx
        bne     SDN3
SDN4:   lda     #$1E
        sta     FNRSEL+FH_TEND
SDN9:   lda     #0              ; the bar, whole
        sta     BANDP1
        sta     BANDP2
        rts

; ---------------- FAIL: A = the error; say which step ----------------
FAIL:   sta     APERR
        lda     #3
        sta     FNRSEL+FH_TROW
        ldx     #0
FL1:    lda     TFAIL,x
        beq     FL2
        sta     FNRSEL+FH_TCHR
        inx
        bne     FL1
FL2:    lda     APERR
        jsr     FNHEX
        lda     #' '
        sta     FNRSEL+FH_TCHR
        lda     STATE
        jsr     FNHEX
        lda     #COLERR
        sta     FNRSEL+FH_TEND
        lda     #ST_DONE+1
        sta     STATE
        rts

; ---------------- BAND: the notch walks while a step is out ----------------
; Every other waiting frame. PF1 is drawn from bit 7 at the left, PF2 from
; bit 0; the playfield is mirrored, so the right half walks the other way.
BAND:   lda     WAITLO
        and     #1
        bne     BND9
        inc     BANDX
        lda     BANDX
        and     #15
        sta     BANDX
        tax
        lda     #0
        sta     BANDP1
        sta     BANDP2
        cpx     #8
        bcs     BND2
        lda     PF1BIT,x
        sta     BANDP1
        rts
BND2:   lda     PF2BIT-8,x
        sta     BANDP2
BND9:   rts

PF1BIT: DB      $80,$40,$20,$10,$08,$04,$02,$01
PF2BIT: DB      $01,$02,$04,$08,$10,$20,$40,$80

TTITLE: DB      "NETGET36: the picture stays up",0
TURL:   DB      "N:http://127.0.0.1:8765/hello36.txt",0
TFAIL:  DB      "failed: error, step ",0
TDONE:  DB      "done: $",0
TDONE2: DB      " frames out, all drawn",0

        INCLUDE "fujilib.inc"
        INCLUDE "fujidisp36.inc"

; ---------------- the fixed tail ----------------
        ORG     FNTAIL
COLD:   sei
        cld
        lda     #FNAM1
        sta     FNRSEL+FH_ARM1
        lda     #FNAM2
        sta     FNRSEL+FH_ARM2
        lda     #0
        sta     FNRSEL+FH_BANK
        jmp     START

KGO:    tax
        sta     FNRSEL+FH_BANK,x
        jmp     $1000

        ORG     $1FFC
        DW      COLD
        DW      COLD

        END
