; compose.inc -- what the three composing banks share: the room test, a
; player's marker, name and fleet, a row of small cells, the server's prompt.
;
; CODE, inside the ORG. The guards say which parts a bank carries: CMPMARK the
; marker and the name, CMPPIPS the fleet, CMPSROW a row of small cells,
; CMPPR the prompt.

; CDROOM -- is there room for A ticks before the mark? C set if so.
;
; TIMINT is tested BEFORE INTIM is read, because reading INTIM clears the
; latch DFRUN waits on, and clearing it past zero loses the mark: the timer
; free-runs, the latch is not set again until it wraps 256 ticks later, and
; the frame runs 213 scanlines on with no VSYNC. So the read is checked too:
; more than the timer was loaded with is a wrap. The latch it cleared is set
; again, and there is no room.
CDROOM: sta     BSTMP
        bit     TIMINT
        bmi     CDRNO
        lda     INTIM
        cmp     #VBTIM+1
        bcs     CDRWRAP
        cmp     BSTMP
        rts
CDRWRAP: lda    #0
        sta     TIM1T           ; expires at once: the latch is set again
CDRNO:  clc
        rts

; Player i's bit, in BSLIVE.
PLRBIT: DB      1, 2, 4, 8

        IF      CMPMARK
; GLMARK -- A = player X's marker: '*' ready in the lobby, 'X' out of it,
; '>' the player to move (and at game over the winner), else a space.
GLMARK: stx     BSTMP
        jsr     PLRECP
        ldy     #PLSTAT         ; LBSTAT and PLSTAT are both offset 9
        lda     (FNPTRL),y
        ldx     BSCLASS
        bne     GLM1
        cmp     #PSREADY
        bne     GLMSP
        lda     #'*'
        rts
GLM1:   cmp     #PSDEFT
        bne     GLM2
        lda     #'X'
        rts
GLM2:   lda     BSTMP
        cmp     BSACT
        bne     GLMSP
        lda     #'>'
        rts
GLMSP:  lda     #' '
        rts

; PNAME8 -- player X's name in eight columns, YOU for you.
PNAME8: txa
        bne     PN81
        ldx     #(TYOU8)&$FF
        ldy     #(TYOU8)>>8
        jmp     FNSTRP
PN81:   jsr     PLRECP
        ldx     #NAMEMAX
        jmp     FNRPLP

TYOU8:  DB      "YOU     ",0
        ENDIF

        IF      CMPPIPS
; GPIPS -- player X's fleet as five pips, the first on side A (0 an even
; column, 1 an odd one): afloat, or sunk. Five spaces before play, when the
; records carry no fleet.
GPIPS:  sta     BSTMP           ; the side
        lda     BSCLASS
        cmp     #CLPLAY
        bcc     GPX
        jsr     PLRECP
        ldy     #PLSHIPS
GP1:    lda     (FNPTRL),y
        cmp     #1              ; C set: afloat
        lda     #GLPIP+1        ; sunk...
        bcc     GP2
        lda     #GLPIP          ; ...or afloat
GP2:    ldx     BSTMP
        beq     GP3
        ora     #2              ; the odd side
GP3:    jsr     FNCHR
        lda     BSTMP
        eor     #1
        sta     BSTMP
        iny
        cpy     #PLSHIPS+NSHIPS
        bne     GP1
        rts
GPX:    lda     #NSHIPS
        jmp     FNSPC
        ENDIF

        IF      CMPSROW
; SROW -- small cells BSIDX .. SREND - 1 of glyph row BSTMP2 of player A's
; board, or spaces if nobody is there. Your board shows your hulls, and the
; winner's does at game over; a live enemy's shows the cursor, in the blink's
; lit half.
;
; A row may come in two calls, 0-4 then 5-9: the hulls are worked out on the
; first, as two sixteen-bit masks, and each cell shifts its bit out, so the
; second finds the rest of them where the first left them. Nothing else may
; touch BSHM* between the two.
SREND   EQU     BSRXL1          ; the column to stop at. The settle loop's
SRCUR   EQU     BSPRV1          ;   cells: a compose never runs inside a
SRHALF  EQU     BSRXL0          ;   transaction. The cursor's column, $FF for
                                ;   none, and its half

SROW:   cmp     BSPCNT
        bcc     SRW1
        lda     SREND           ; nobody: that many spaces
        sec
        sbc     BSIDX
        jmp     FNSPC
SRW1:   pha
        tax
        jsr     GFPTR
        pla
        tax                     ; the player
; The hulls, on the first call: yours, or the winner's at game over, or none.
        lda     BSIDX
        bne     SRW3            ; the second call: the masks are as left
        lda     BSIDX           ; zero
        sta     BSHM0L
        sta     BSHM0H
        sta     BSHM1L
        sta     BSHM1H
        txa
        pha
        beq     SRW2            ; yours: X = 0
        cmp     BSACT
        bne     SRW2X
        lda     BSCLASS
        cmp     #CLOVER
        bne     SRW2X           ; not the winner, or not over
        ldx     #NSHIPS         ; the winner's
SRW2:   jsr     HMASK
SRW2X:  pla
        tax
; The cursor: its column and half, on a live enemy, lit.
SRW3:   lda     #$FF
        sta     SRCUR
        lda     PLRBIT,x
        and     BSLIVE
        beq     SRW4
        lda     BSBLINK
        and     #BLINKFR
        bne     SRW4            ; the dark half
        lda     BSCURY
        lsr     a
        cmp     BSTMP2
        bne     SRW4
        lda     BSCURX
        sta     SRCUR
        lda     BSCURY
        and     #1
        sta     SRHALF
; The cells. Inline, because ten of them are most of a vblank: the upper
; cell's index in Y, the lower ten on.
SRW4:   ldy     BSTMP2
        lda     R20,y
        clc
        adc     BSIDX
        tay
SRN1:   lda     BSIDX
        cmp     SRCUR
        beq     SRNC            ; the cursor's: the long way
        lda     (FNPTRL),y
        tax
        lsr     BSHM0H
        ror     BSHM0L          ; the upper hull, into C
        lda     GFST,x
        bne     SRN2            ; a hit or a miss shows whatever is under it
        bcc     SRN2
        lda     #SHULL
SRN2:   asl     a
        asl     a               ; upper * 4, and C is clear
        sta     BSCELL
        tya
        adc     #BRDDIM
        tay
        lda     (FNPTRL),y
        tax
        lsr     BSHM1H
        ror     BSHM1L          ; the lower's
        lda     GFST,x
        bne     SRN3
        bcc     SRN3
        lda     #SHULL
SRN3:   ora     BSCELL
        ldx     BSIDX
        ora     SIDE16,x        ; GLSMALL, and the side
        sta     FNRSEL+FH_TCHR
        tya
        sec
        sbc     #BRDDIM-1       ; the next column's upper cell
        tay
SRN4:   bit     TIMINT          ; a checkpoint a cell: a step that runs past
        bpl     SRN5            ;   the mark makes a blank frame, never a
        jsr     FNFCHK          ;   long one
SRN5:   inc     BSIDX
        lda     BSIDX
        cmp     SREND
        bne     SRN1
        rts
; The cursor's cell, through SCELL: its two hull bits, and the crosshair.
SRNC:   lda     #0
        lsr     BSHM1H
        ror     BSHM1L
        rol     a
        lsr     BSHM0H
        ror     BSHM0L
        rol     a               ; bit 0 the upper, bit 1 the lower
        sta     BSTMP
        lda     SRHALF
        sta     BSCMOD2
        tya
        pha
        jsr     SCELL
        sta     FNRSEL+FH_TCHR
        pla
        clc
        adc     #1
        tay
        jmp     SRN4

; GLSMALL, and the side of the pair the column is on.
SIDE16: DB      GLSMALL, GLSMALL+$10, GLSMALL, GLSMALL+$10, GLSMALL
        DB      GLSMALL+$10, GLSMALL, GLSMALL+$10, GLSMALL, GLSMALL+$10
        ENDIF

        IF      CMPPR
; GPRMPT -- the server's prompt, all 33 of it.
GPRMPT: ldx     #GOPRMPT
        ldy     #33
        jmp     FNRPLA
        ENDIF
