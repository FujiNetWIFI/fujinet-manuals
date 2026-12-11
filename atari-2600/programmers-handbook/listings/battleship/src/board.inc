; board.inc -- what a board cell is, as one of this client's glyphs.
;
; CODE, included inside the ORG by the banks that draw a board: the two layout
; composers (every cell of every board, after a poll) and the game bank (the
; cursor's cell, when the stick moves or the blink turns).
;
; Nothing here is a copy. A cell is read out of the gamefield in the reply
; window, where the server put it, and turned into a code the moment it is
; sent; the hulls are worked out from the five placements each time they are
; wanted. There is no board in console RAM, because there is no RAM for one.
;
; The two shapes, from src/bsdefs.inc:
;
;   SMALL: one character is a column of two board rows, upper and lower, and
;          a board is ten characters by five rows. The four-seat boards, and
;          your own beside the big one.
;   BIG:   one board cell is a whole column pair and a whole row, and a board
;          is twenty columns by ten rows. The two-seat target board.
;
; The gamefield's values are 0 open sea, 1 a hit, 2 a miss. Your hulls are not
; in it: they are the five placements in myShips.
;
; The guards: BSHASBRD the common part, BSHASSML a small cell, BSHASBIG a big
; one, BSHASHUL the hulls for whichever of those two the bank has.

        IF      BSHASBRD
; GFPTR -- FNPTRL/H = player X's gamefield in the reply window. In play only:
; before the gamefields exist a record is ten bytes and there is none.
GFPTR:  jsr     PLRECP
        lda     FNPTRL
        clc
        adc     #PLFIELD
        sta     FNPTRL
        bcc     GFP1
        inc     FNPTRH
GFP1:   rts

; The gamefield's value as a small state, and as a big one.
GFST:   DB      SWATER, SHIT, SMISS, SWATER
BGST:   DB      0, 2, 1, 0
R20:    DB      0, 20, 40, 60, 80

        IFDEF   BSHASSLT
; Slots: the quadrant layout's board for each player -- you bottom-left, the
; others clockwise from top-left -- and the player on each board. Opt-in: a
; bank that wants them defines BSHASSLT.
SLOTMAP: DB     SLBL, SLTL, SLTR, SLBR
PLOFSL: DB      1, 2, 0, 3
; Where slot S's board is: its first row and its first column.
SLROW:  DB      RBRDA, RBRDA, RBRDB, RBRDB
SLCOL:  DB      CBRDL, CBRDR, CBRDL, CBRDR
        ENDIF
        ENDIF

        IF      BSHASSML
; SCELL -- the code for small cell BSIDX (0-9) of glyph row BSTMP2 (0-4) of
; the gamefield at FNPTRL/H: board rows 2r and 2r + 1 in one character.
;
; BSTMP holds the hull bits -- bit 0 the upper row's, bit 1 the lower's --
; and is used up. BSCMOD2 is $FF, or the half the cursor's crosshair is in (0
; upper, 1 lower). A board starts on an even column, so cell x is on side
; x & 1. Returns A. Clobbers X and Y.
SCELL:  ldy     BSTMP2
        lda     R20,y
        clc
        adc     BSIDX
        tay
        lda     (FNPTRL),y
        tax
        lsr     BSTMP           ; the upper row's hull, into C
        lda     GFST,x
        bne     SCL1            ; a hit or a miss shows whatever is under it
        bcc     SCL1
        lda     #SHULL
SCL1:   asl     a
        asl     a
        sta     BSCELL          ; upper * 4
        tya
        clc
        adc     #BRDDIM
        tay
        lda     (FNPTRL),y
        tax
        lsr     BSTMP           ; the lower row's
        lda     GFST,x
        bne     SCL2
        bcc     SCL2
        lda     #SHULL
SCL2:   ora     BSCELL          ; upper * 4 + lower
        ldx     BSCMOD2
        bmi     SCL5
; The crosshair in half X, and the other half as it is.
        beq     SCL3            ; in the upper: the other is the lower
        lsr     a
        lsr     a               ; in the lower: the other is the upper
        ora     #4
        bne     SCL4            ; always
SCL3:   and     #3
SCL4:   tay
        lda     BSIDX
        lsr     a               ; the side, into C
        tya
        bcc     SCL4A
        ora     #8
SCL4A:  ora     #GLSCUR
        rts
SCL5:   tay
        lda     BSIDX
        lsr     a
        tya
        bcc     SCL6
        ora     #$10
SCL6:   ora     #GLSMALL
        rts
        ENDIF

        IF      BSHASBIG
; BCELL -- the code for big cell A (y*10 + x) of the gamefield at FNPTRL/H.
; BSCMOD2 is 0 if the cursor is on it and $FF if not; BSREVL says whose hulls
; show -- 0 yours, 5 the winner's -- or $FF for none. Returns A. Clobbers X
; and Y.
BCELL:  tay
        lda     (FNPTRL),y
        tax
        lda     BGST,x          ; 0 water, 1 miss, 2 hit
        ldx     BSCMOD2
        bmi     BCL1
        clc
        adc     #GLBCUR
        rts
BCL1:
        IF      BSHASHUL
        ldx     BSREVL
        bmi     BCL3
        cmp     #1
        beq     BCL3            ; a miss is never on a hull
        pha
        tya                     ; the cell
        jsr     BHULL
        tay
        pla
        cpy     #$FF
        beq     BCL3            ; open sea: no ship there
        cmp     #2              ; a hit? Into C
        tya
        bcs     BCL2
        adc     #GLBHULL        ; C is clear
        rts
BCL2:   adc     #GLBHHIT-1      ; C is set
        rts
        ENDIF
BCL3:   clc
        adc     #GLBWAT
        rts
        ENDIF

        IF      BSHASHUL
; ---------------------------------------------------------------------------
; Hulls, from the five placements at reply offset GIMYSHP + X: X = 0 for
; yours, 5 for the winner's, which v=2 sends at game over. A placement is
; pos + 100*dir, the server's own encoding: across from pos, or down. No
; division and no tables of quotients: a ship is at most five cells, so
; walking it is cheaper in bytes than knowing its row.

; BHULL's row cache, in the settle loop's cells: a compose never runs inside
; a transaction. The bank that composes sets BHROW to $FF when it is entered.
BHROW   EQU     BSMIN0          ; the row, as y*16
BHMASK  EQU     BSPRV0          ; the ships that reach it, bit 0 the first
BHENDS  EQU     BSMIN1          ; where the five end

; Ship lengths, indexed as the placements are: yours, then the winner's; and
; how far below the bow a down ship's stern is.
SHPSZ10: DB     5, 4, 3, 3, 2, 5, 4, 3, 3, 2
LEN10M1: DB     40, 30, 20, 20, 10, 40, 30, 20, 20, 10

        IF      BSHASBIG
; BHULL -- which of them covers cell A, as a hull glyph's offset: down*3 +
; part, part 0 the bow, 1 the middle, 2 the stern. $FF if none does. Clobbers
; X, Y, BSTMP and BSHEND.
;
; In y*16 + x, out of DIVMOD: the cell less a bow is (y - y0)*16 + (x - x0).
; Across, a ship covers the cell when that is under its length -- another
; row is at least 16 - 9 = 7 away, and a ship is at most five. Down, when the
; low nibble is 0, the same column, and the high one is under its length.
; Dividing by ten for each down ship on each cell cost the game-over reveal
; more than a frame a step.
BHULL:  tay
        lda     DIVMOD,y
        sta     BSCELL          ; the cell, as y*16 + x
        and     #$F0
        cmp     BHROW           ; the ships that reach this row: worked out
        beq     BHU0            ;   once a row, not asked of every cell
        jsr     BHRM
BHU0:   txa
        clc
        adc     #NSHIPS
        sta     BHENDS
        lda     BHMASK
        sta     BSTMP
BHU1:   lsr     BSTMP
        bcc     BHUN            ; this one does not reach the row
        lda     FNRPLY+GIMYSHP,x
        ldy     #0
        cmp     #BRDCELL
        bcc     BHU2
        sbc     #BRDCELL        ; C is set
        iny
BHU2:   sty     BSHEND          ; down? (BSTMP is the row's mask)
        tay
        lda     BSCELL
        sec
        sbc     DIVMOD,y
        bcc     BHUN            ; before its bow
        ldy     BSHEND
        bne     BHUD
        cmp     SHPSZ10,x       ; across
        bcs     BHUN
        ldy     #0
        beq     BHUP            ; always
BHUD:   tay                     ; down
        and     #$0F
        bne     BHUN            ; another column
        tya
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     SHPSZ10,x
        bcs     BHUN
        ldy     #3
; A = the segment, Y = down * 3: the first segment is the bow, the last the
; stern.
BHUP:   sty     BSHEND          ; done with the bound
        tay
        beq     BHUP0
        iny
        tya
        cmp     SHPSZ10,x
        lda     #1
        bcc     BHUP1           ; segment + 1 < length: the middle
        lda     #2
BHUP1:  clc
        adc     BSHEND
        rts
BHUP0:  lda     BSHEND
        rts
BHUN:   inx
        cpx     BHENDS
        bne     BHU1
        lda     #$FF
        rts

; BHRM -- BHMASK = which of the five at GIMYSHP + X reach row A (y*16): bit 0
; the first. BHROW = A. Keeps X.
BHRM:   sta     BHROW
        stx     BHENDS          ; the first, kept
        lda     #0
        sta     BHMASK
        txa
        clc
        adc     #NSHIPS-1
        tax
BHR1:   asl     BHMASK
        lda     FNRPLY+GIMYSHP,x
        cmp     #2*BRDCELL
        bcs     BHR3            ; not a placement
        ldy     #0
        cmp     #BRDCELL
        bcc     BHR2
        sbc     #BRDCELL        ; C is set
        iny
BHR2:   sty     BSTMP           ; down?
        tay
        lda     DIVMOD,y
        and     #$F0
        sta     BSHEND          ; the bow's row
        lda     BHROW
        sec
        sbc     BSHEND          ; (y - y0) * 16
        bcc     BHR3            ; the bow is below this row
        ldy     BSTMP
        bne     BHRD
        cmp     #0              ; across: the bow's own row
        bne     BHR3
        beq     BHR2A           ; always
BHRD:   lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     SHPSZ10,x       ; down: under its length
        bcs     BHR3
BHR2A:  inc     BHMASK
BHR3:   dex
        cpx     BHENDS
        bpl     BHR1
        ldx     BHENDS
        rts

; A cell 0-99 as y*16 + x: its decimal digits, which is to say its BCD.
DIVMOD:
BSX     SET     0
        WHILE   BSX<BRDCELL
        DB      ((BSX/10)<<4)|(BSX#10)
BSX     SET     BSX+1
        ENDM
        ENDIF

        IF      BSHASSML
; HMASK -- their hulls on board rows 2r and 2r + 1, r = BSTMP2, as bits: bit
; x of BSHM0H:BSHM0L is column x of the upper row, of BSHM1H:BSHM1L the
; lower. One pass over the five, walking only the ships that reach those two
; rows. Clobbers X, Y, BSTMP, BSCELL, BSCMOD, BSCMOD2 and BSREVL.
HMSHIP  EQU     BSREVL          ; the ship being walked
HMCNT   EQU     BSCMOD          ;   its cells left
HMSTEP  EQU     BSCMOD2         ;   and the step: 1 across, 10 down

HMASK:  lda     #0
        sta     BSHM0L
        sta     BSHM0H
        sta     BSHM1L
        sta     BSHM1H
        txa
        clc
        adc     #NSHIPS
        sta     BSHEND
        ldy     BSTMP2
        lda     R20,y
        sta     BSTMP           ; the upper row's first cell
HMK1:   lda     FNRPLY+GIMYSHP,x
        cmp     #2*BRDCELL
        bcs     HMKN            ; not a placement at all
        ldy     #1
        cmp     #BRDCELL
        bcc     HMK1A
        sbc     #BRDCELL        ; C is set
        ldy     #BRDDIM
HMK1A:  sta     BSCELL          ; the bow
        sec
        sbc     BSTMP           ; bow - the upper row's first cell
        bcc     HMK1B           ; above: only a down ship can reach in
        cmp     #2*BRDDIM
        bcs     HMKN            ; below both rows: nothing of it here
        bcc     HMK2            ; always
HMK1B:  cpy     #1
        beq     HMKN            ; across, and above: not here
        lda     BSCELL          ; down, from above: its stern above the upper
        clc                     ;   row too? Then nothing of it is here, and
        adc     LEN10M1,x       ;   walking it would cost a few dozen cycles
        cmp     BSTMP           ;   a cell for nothing
        bcc     HMKN
        ldy     #BRDDIM
HMK2:   sty     HMSTEP
        lda     SHPSZ10,x
        sta     HMCNT
        stx     HMSHIP
; Walk it: a cell on either row sets its bit.
HMK3:   lda     BSCELL
        sec
        sbc     BSTMP
        bcc     HMK5            ; above the upper row
        cmp     #2*BRDDIM
        bcs     HMK6            ; below the lower: the rest are too
        ldy     #0
        cmp     #BRDDIM
        bcc     HMK4
        sbc     #BRDDIM         ; C is set
        ldy     #BSHM1L-BSHM0L
HMK4:   tax                     ; the column
        lda     BITLO,x
        ora     BSHM0L,y
        sta     BSHM0L,y
        lda     BITHI,x
        ora     BSHM0H,y
        sta     BSHM0H,y
HMK5:   lda     BSCELL
        clc
        adc     HMSTEP
        sta     BSCELL
        dec     HMCNT
        bne     HMK3
HMK6:   ldx     HMSHIP
HMKN:   inx
        cpx     BSHEND
        bne     HMK1
        rts

; One bit for column x, in a sixteen-bit word.
BITLO:  DB      $01, $02, $04, $08, $10, $20, $40, $80, $00, $00
BITHI:  DB      $00, $00, $00, $00, $00, $00, $00, $00, $01, $02
        ENDIF
        ENDIF
