; bsplscr.asm -- bank 9: the placement screen, composed.
;
; The place bank rolls a fleet one candidate a frame and then hands over here
; (ENPLSCR) with it decoded in zero page; this bank composes the whole screen
; a step at a time -- a step is a quarter of a row, as the composer's are --
; and hands back (ENPLRUN). It is a bank because the place bank came in 44
; bytes over with it.
;
;   row 0       the status
;   row 1       YOUR WATERS
;   rows 2-11   the board in cols 2-21, a cell a pair and a row; the panel
;               from col 23: the five ships on rows 2-6, the keys on 8-11

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKPSC
BSHASUI EQU     0
BSHASED EQU     0
BSHASNET EQU    0
BSHASCLS EQU    0
BSHASSTR EQU    1
BSHASRPL EQU    0
BSHASDEC EQU    0
BSHASHL EQU     0
BSHASTC EQU     0
BSHASBRD EQU    0
BSHASSML EQU    0
BSHASBIG EQU    0
BSHASHUL EQU    0
SNDFULL EQU     1
SNDLAST EQU     3               ; the place bank's cues

        INCLUDE "../build/tail.inc"

; The place bank's cells this bank reads (bsplace.asm).
BSPEND  EQU     BSHM0L
BSPTMP  EQU     BSHEND
PCXY    EQU     BSCELL
DSHIP   EQU     BSPRV0
DPEND   EQU     BSMIN1
PRROW   EQU     BSTRIES
PRMASK  EQU     BSAVL1
BSPMSG  EQU     BSMODE

PSDONE  EQU     4*K36ROW        ; the step after the last
; Ticks a step needs before it may start: three or four big cells (the
; first step of a row also works out which ships reach it), a row of text or
; the panel. Rounded up from Stella's count (bootprobe P): five cells were up
; to 2,140 cycles, past what a vblank has, so a row is three steps of cells.
PSCELL  EQU     28
PSTEXT  EQU     14

        ORG     $1000

SENTRY: jsr     DFRUN
        lda     #0
        sta     BSREDRW
SLOOP:  jsr     DFRAME
        lda     BSREDRW
        cmp     #PSDONE
        bcc     SLOOP
        lda     #ENPLRUN
        sta     BSENT
        lda     #BANKPLC
        jmp     BSGOTO

APPVBL: jsr     SNDTICK

PCOMP:  lda     BSREDRW
        cmp     #PSDONE
        bcs     PCX
        jsr     PSCOST
        jsr     PROOM
        bcc     PCX
        jsr     PSTEPR
        inc     BSREDRW
        jmp     PCOMP
PCX:    rts

; PSROW -- X = BSREDRW's row, Y = its quarter.
PSROW:  lda     BSREDRW
        and     #3
        tay
        lda     BSREDRW
        lsr     a
        lsr     a
        tax
        rts

PSCOST: jsr     PSROW
        cpx     #RBIG
        bcc     PSC2
        cpx     #RBIG+BRDDIM
        bcs     PSC2
        cpy     #3
        bcc     PSC1
        lda     #PSTEXT         ; the panel
        rts
PSC1:   lda     #PSCELL         ; four cells, or three
        rts
PSC2:   cpy     #0
        bne     PSC0
        lda     #PSTEXT
        rts
PSC0:   lda     #0
        rts

PSTEPR: jsr     PSROW
        cpx     #RBIG
        bcc     PSTXT
        cpx     #RBIG+BRDDIM
        bcc     PSBRD
PSTXT:  jmp     PTXT
PSBRD:  stx     BSIDX
        tya
        bne     PSQ1
        txa                     ; quarter 0: open the row, cells 0-2 -- the
        jsr     FNROWA          ;   fewest, because the first cell of a row
        lda     #CBIG           ;   works out which ships reach it
        jsr     FNSPC
        lda     #0
        ldy     #3
        jmp     PBIG5
PSQ1:   cmp     #3
        beq     PSQ2
        ldy     #3              ; quarters 1 and 2: cells 3-5, then 6-9
        lsr     a
        lda     #3
        bcs     PSQ1A
        lda     #6
        iny
PSQ1A:  jsr     PBIG5
        lda     BSTMP2          ; past cell 9?
        and     #$0F
        cmp     #BRDDIM
        bcc     PSTX
        lda     #' '            ; the last: on to the panel
        jmp     FNCHR
PSQ2:   lda     BSIDX           ; quarter 3: the panel, and the row ends
        sec
        sbc     #RBIG
        cmp     #NSHIPS
        bcs     PSQ3
        sta     BSTMP2          ; a ship: the marker, the name, the length
        cmp     BSSHIP
        bne     PSQ2B
        lda     #'>'
        bne     PSQ2A           ; always
PSQ2B:  lda     #' '
PSQ2A:  jsr     FNCHR
        ldx     BSTMP2
        lda     SHPNL,x
        ldy     SHPNH,x
        tax
        jsr     FNSTRP
        ldx     BSTMP2
        lda     #K36COL-CPANEL-2   ; the length in the last column
        sec
        sbc     SHPNLEN,x
        jsr     FNSPC
        ldx     BSTMP2
        lda     SHPSIZ,x
        ora     #'0'
        jsr     FNCHR
        jmp     FNENDR
PSQ3:   sbc     #NSHIPS+1       ; C is set: rows 8-11 are the keys
        bcc     PSQ9
        tax
        lda     #' '
        jsr     FNCHR
        lda     PKEYL,x
        ldy     PKEYH,x
        tax
        jsr     FNSTRP
PSQ9:   jmp     FNENDR
PSTX:   rts

; The text rows.
PTXT:   cpy     #0
        bne     PSTX
        cpx     #RSTAT
        bne     PTX3
        lda     BSPMSG
        jmp     PSTAT
PTX3:   txa
        jsr     FNROWA
        cpx     #1
        bne     PTX4
        ldx     #(TWATER)&$FF
        ldy     #(TWATER)>>8
        jsr     FNSTRP
PTX4:   jmp     FNENDR

; PBIG5 -- Y cells of board row BSIDX - RBIG from column A: a code and a
; space each.
PBIG5:  sty     BSCMOD
        sta     BSTMP2
        lda     BSIDX
        sec
        sbc     #RBIG
        asl     a
        asl     a
        asl     a
        asl     a
        ora     BSTMP2
        sta     BSTMP2          ; the first cell, as y*16 + x
        clc
        adc     BSCMOD
        sta     BSCMOD          ; where these stop
PB53:   lda     BSTMP2
        jsr     PCELL
        jsr     FNCHR
        lda     #' '
        jsr     FNCHRK          ; and a checkpoint a cell
        inc     BSTMP2
        lda     BSTMP2
        cmp     BSCMOD
        bne     PB53
        rts

SHPNL:  DB      (TSH0)&$FF, (TSH1)&$FF, (TSH2)&$FF, (TSH3)&$FF, (TSH4)&$FF
SHPNH:  DB      (TSH0)>>8, (TSH1)>>8, (TSH2)>>8, (TSH3)>>8, (TSH4)>>8
SHPNLEN: DB     7, 10, 7, 9, 9
TSH0:   DB      "CARRIER",0
TSH1:   DB      "BATTLESHIP",0
TSH2:   DB      "CRUISER",0
TSH3:   DB      "SUBMARINE",0
TSH4:   DB      "DESTROYER",0
PKEYL:  DB      (TK0)&$FF, (TK1)&$FF, (TK2)&$FF, (TK3)&$FF
PKEYH:  DB      (TK0)>>8, (TK1)>>8, (TK2)>>8, (TK3)>>8
TK0:    DB      "STICK MOVES",0
TK1:    DB      "SELECT TURNS",0
TK2:    DB      "FIRE PLACES",0
TK3:    DB      "RESET MENU",0
TWATER: DB      " YOUR WATERS",0

        INCLUDE "place.inc"
        INCLUDE "bslib.inc"
        INCLUDE "sound.inc"
        INCLUDE "bsdisp36.inc"

        END
