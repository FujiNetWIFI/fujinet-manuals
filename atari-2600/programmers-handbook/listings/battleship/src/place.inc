; place.inc -- what the place bank and the placement screen's bank share: a
; cell of your board as a glyph, the room test, the status row.
;
; CODE, inside the ORG. Wants the fleet decoded (bsplace.asm's DSHIP and
; DPEND, in zero page, which is why it survives the switch between the two).

; PCELL -- the code for cell A (y*16 + x) of your board: the pending ship
; where it is drawn (BSPEND), every other placed ship, or open sea.
;
; Only the ships that reach the cell's row are asked, and which those are is
; worked out once a row (PROWM) and kept until the row or the fleet changes:
; five ships asked about each of ten cells was most of a frame a row.
PCELL:  sta     PCXY
        and     #$F0
        cmp     PRROW
        beq     PCL0
        jsr     PROWM
PCL0:   lda     PRMASK
        sta     BSTMP
        bpl     PCL1
        lda     BSPEND          ; the pending ship
        ldy     #0
        cmp     #BRDCELL
        bcc     PCLP
        iny
PCLP:   lda     DPEND
        ldx     BSSHIP
        jsr     PCOVD
        bpl     PCLH
PCL1:   ldx     #NSHIPS-1
PCL2:   lda     PMBIT,x
        and     BSTMP
        beq     PCL3            ; not on this row
        ldy     #0
        lda     SHIPS,x
        cmp     #BRDCELL
        bcc     PCL2A
        iny
PCL2A:  lda     DSHIP,x
        jsr     PCOVD
        bpl     PCLH
PCL3:   dex
        bpl     PCL2
        lda     #GLBWAT
        rts
PCLH:   clc
        adc     #GLBHULL
        rts

; PROWM -- PRMASK = the ships that reach row A (y*16): bit s for ship s,
; drawn where it is placed, and bit 7 for the pending one, drawn where it is
; drawn. The ship being placed is never asked where SHIPS has it.
PROWM:  sta     PRROW
        lda     #0
        sta     PRMASK
        ldx     #NSHIPS-1
PRM1:   txa
        cmp     BSSHIP
        beq     PRM3
        lda     SHIPS,x
        cmp     #$FF
        beq     PRM3            ; not rolled yet
        ldy     #0
        cmp     #BRDCELL
        bcc     PRM2
        iny
PRM2:   lda     DSHIP,x
        jsr     PRTCH
        bcs     PRM3            ; it does not reach this row
        lda     PMBIT,x
        ora     PRMASK
        sta     PRMASK
PRM3:   dex
        bpl     PRM1
        lda     BSPEND
        cmp     #$FF
        beq     PRMX            ; the pending ship is not drawn
        ldy     #0
        cmp     #BRDCELL
        bcc     PRM4
        iny
PRM4:   ldx     BSSHIP
        lda     DPEND
        jsr     PRTCH
        bcs     PRMX
        lda     PRMASK
        ora     #$80
        sta     PRMASK
PRMX:   rts

; PRTCH -- does ship X, its bow at A (y*16 + x), across (Y = 0) or down (Y =
; 1), reach row PRROW? C CLEAR if it does. Keeps X.
PRTCH:  and     #$F0
        sta     BSPTMP
        lda     PRROW
        sec
        sbc     BSPTMP          ; (y - y0) * 16
        bcc     PRTN            ; above its bow
        cpy     #0
        beq     PRTA
        lsr     a               ; down: y - y0 under its length
        lsr     a
        lsr     a
        lsr     a
        cmp     SHPSIZ,x
        rts                     ; C clear if under: inverted below
PRTA:   cmp     #1              ; across: the bow's own row. C clear if so
        rts
PRTN:   sec                     ; C set: does not reach
        rts

PMBIT:  DB      1, 2, 4, 8, 16

; PCOVD -- does ship X, its bow at A (y*16 + x), across (Y = 0) or down (Y =
; 1), cover cell PCXY? A = down*3 + part (0 the bow, 1 the middle, 2 the
; stern), or $FF if not, with N to match. Keeps X.
;
; PCXY - bow is (y - y0)*16 + (x - x0). Across it covers the cell when that
; is under its length: another row is at least 16 - 9 = 7 away, and a ship is
; at most five. Down, when the low nibble is 0 -- the same column -- and the
; high one is under its length.
PCOVD:  sta     BSPTMP
        lda     PCXY
        sec
        sbc     BSPTMP
        bcc     PCVN            ; before the bow
        dey
        beq     PCVDN
        cmp     SHPSIZ,x        ; across
        bcs     PCVN
        ldy     #0
        beq     PCVP            ; always
PCVDN:  tay                     ; down
        and     #$0F
        bne     PCVN            ; another column
        tya
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     SHPSIZ,x
        bcs     PCVN
        ldy     #3
PCVP:   sty     BSPTMP          ; down * 3
        tay
        beq     PCV0            ; the first segment: the bow
        iny
        tya
        cmp     SHPSIZ,x
        lda     #1
        bcc     PCV1            ; not the last: the middle
        lda     #2
PCV1:   clc
        adc     BSPTMP
        rts
PCV0:   lda     BSPTMP
        rts
PCVN:   lda     #$FF
        rts

; PROOM -- is there room for A ticks before the mark? C set if so. See the
; composer's CDROOM for why TIMINT is read first.
PROOM:  sta     BSTMP
        bit     TIMINT
        bmi     PRNO
        lda     INTIM
        cmp     #VBTIM+1
        bcs     PRWRAP
        cmp     BSTMP
        rts
PRWRAP: lda     #0
        sta     TIM1T
PRNO:   clc
        rts

; PSTAT -- the status row: message A, in gold.
PSTAT:  sta     BSPMSG
        tax
        lda     TMSGL,x
        ldy     TMSGH,x
        tax
        lda     #CGOLD
        sta     BSINK
        lda     #RSTAT
        jsr     FNROWA
        lda     #' '
        jsr     FNCHR
        jsr     FNSTRP
        jsr     FNENDR
        lda     #CWHITE
        sta     BSINK
        rts

; The classic five, longest first, matching the server's myShips[] order.
SHPSIZ: DB      5, 4, 3, 3, 2
TMSGL:  DB      (TPLACE)&$FF, (TOFF)&$FF, (TLAP)&$FF, (TAGAIN)&$FF
TMSGH:  DB      (TPLACE)>>8, (TOFF)>>8, (TLAP)>>8, (TAGAIN)>>8
TPLACE: DB      "PLACE YOUR FLEET",0
TOFF:   DB      "IT WON'T FIT THERE",0
TLAP:   DB      "SHIPS CAN'T OVERLAP",0
TAGAIN: DB      "REFUSED: PLACE AGAIN",0

