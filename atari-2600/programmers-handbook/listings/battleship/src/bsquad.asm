; bsquad.asm -- bank 7: the quadrants' rows -- three or four seats.
;
; Entered from bank 6 with the status and the keys composed (ENLAYOUT). It
; composes rows 1-12: a names row over each band of two boards, and the
; boards, the family's quadrants -- you bottom-left, the others clockwise
; from top-left. A board is ten small cells across and five rows down, two
; board rows a character (board.inc). Then the frame goes back to the game
; bank.
;
;   row 1       the names over band A: a marker, the name, the fleet
;   rows 2-6    band A: two boards
;   row 7       the names over band B
;   rows 8-12   band B
;
; A step is an eighth of a row's room -- three or four cells of a board, or
; a names half -- as many a frame as the vblank has room for.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKQD
BSHASUI EQU     1
BSHASED EQU     0
BSHASNET EQU    0
BSHASCLS EQU    0
BSHASSTR EQU    1
BSHASRPL EQU    1
BSHASDEC EQU    0
BSHASHL EQU     0
BSHASTC EQU     0
BSHASBRD EQU    1
BSHASSML EQU    1
BSHASBIG EQU    0
BSHASHUL EQU    1               ; your hulls, and the winner's at game over
BSHASRPP EQU    1
BSHASSLT EQU    1
CMPMARK EQU     1
CMPPIPS EQU     1
CMPSROW EQU     1
CMPPR   EQU     0
SNDFULL EQU     1
SNDLAST EQU     11              ; it steps whatever cue the reply started

        INCLUDE "../build/tail.inc"

QDONE   EQU     8*RFOOT         ; the step after row 12's
QHALF   EQU     BSPRV0          ; the half a step is, 0 left and 1 right,
QPART   EQU     BSMIN0          ;   and which of its cells, 0 the first: the
                                ;   settle loop's cells, dead outside a
                                ;   transaction, because a row of cells
                                ;   clobbers every scratch cell it has
; Ticks a step needs before it may start, from Stella's count (bootprobe
; P): five small cells, with your hulls worked out first, up to about 1,500
; cycles; a names half about 900. Rounded up: the cost of being wrong is a
; frame that stays blank.
CSSMALL EQU     26
CSLAB   EQU     18

        ORG     $1000

QENTRY: jsr     DFRUN
        lda     #8*RLABA
        sta     BSREDRW
QLOOP:  jsr     DFRAME
        lda     BSREDRW
        cmp     #QDONE
        bcc     QLOOP
        lda     #ENGRUN
        sta     BSENT
        lda     #BANKGAM
        jmp     BSGOTO

; APPVBL -- steps, while there is room.
APPVBL: jsr     SNDTICK
QA1:    lda     BSREDRW
        cmp     #QDONE
        bcs     QAX
        and     #7
        tay                     ; the step in the row
        lda     BSREDRW
        lsr     a
        lsr     a
        lsr     a
        tax                     ; the row
        cpy     #6
        bcs     QA3             ; steps 6 and 7: nothing
        lda     #CSSMALL
        cpx     #RLABA
        beq     QA2
        cpx     #RLABB
        bne     QA2A
QA2:    cpy     #0              ; a names row: steps 0 and 3
        beq     QA2B
        cpy     #3
        bne     QA3
QA2B:   lda     #CSLAB
QA2A:   jsr     CDROOM
        bcc     QAX
        lda     BSREDRW
        and     #7
        tay
        lda     BSREDRW
        lsr     a
        lsr     a
        lsr     a
        tax
        jsr     L4STEP
QA3:    inc     BSREDRW
        jmp     QA1
QAX:    rts

; ---------------------------------------------------------------------------
; THE STEPS: rows 1 and 7 are names, rows 2-6 and 8-12 are boards, each in
; two halves. Quarters 2 and 3 of a row are nothing.
L4STEP: stx     BSCIX           ; the row
        ldx     #0              ; the half: steps 0-2 left, 3-5 right
        tya
        cmp     #3
        bcc     L4S1
        sbc     #3              ; C is set
        inx
L4S1:   stx     QHALF
        sta     QPART           ; and which cells of it: 0-2, 3-6, 7-9
        tya
        bne     L4S3
        ldx     BSCIX
        txa
        jsr     FNROWA          ; the first step opens the row
L4S3:   ldx     BSCIX
        lda     #SLTL           ; the band's left slot
        cpx     #RLABB
        bcc     L4S4
        lda     #SLBL
L4S4:   ora     QHALF           ; the half picks the side
        sta     BSCELL          ; the slot
        cpx     #RLABA
        beq     L4LABQ
        cpx     #RLABB
        bne     L4BRD
L4LABQ: lda     QPART
        bne     L4X             ; a names half is one step
        jmp     L4LAB
; A board row: five cells of glyph row r of slot BSCELL's board.
L4BRD:  txa
        ldx     BSCELL
        sec
        sbc     SLROW,x
        sta     BSTMP2
        lda     QPART
        bne     L4B2
        lda     #CBRDL          ; the first five, from two columns in...
        ldx     QHALF
        beq     L4B1
        lda     #CBRDR-K36COL/2 ; ...or from column 18 to 22
L4B1:   jsr     FNSPC
L4B2:   ldy     QPART           ; cells 0-2, 3-6 or 7-9: the hulls are
        lda     QFROM,y         ;   worked out in the first, which is why
        sta     BSIDX           ;   it has the fewest
        lda     QTO,y
        sta     SREND
        ldx     BSCELL
        lda     PLOFSL,x
        jsr     SROW            ; the cells, or as many spaces
        lda     QPART
        cmp     #2
        bne     L4X
        lda     QHALF
        bne     L4B3
        lda     #K36COL/2-CBRDL-BRDDIM
        jmp     FNSPC           ; the left half ends where the right starts
L4B3:   jmp     FNENDR          ; the right half ends the row
L4X:    rts

QFROM:  DB      0, 3, 7
QTO:    DB      3, 7, BRDDIM

; A names row half: marker, name, fleet.
L4LAB:  lda     QHALF
        beq     L4L1
        lda     #3              ; right: from column 18 to the marker at 21
        jsr     FNSPC
        jmp     L4L2
L4L1:   lda     #' '
        jsr     FNCHR
L4L2:   ldx     BSCELL
        lda     PLOFSL,x
        cmp     BSPCNT
        bcs     L4L9            ; nobody there
        sta     BSIDX
        tax
        jsr     GLMARK
        jsr     FNCHR
        ldx     BSIDX
        jsr     PNAME8
        lda     #' '
        jsr     FNCHR
        ldx     BSIDX
        lda     #1              ; the pips start on an odd column
        jsr     GPIPS
        lda     QHALF
        bne     L4L8
        lda     #2
        jmp     FNSPC
L4L8:   jmp     FNENDR
L4L9:   lda     QHALF
        bne     L4L8
        lda     #K36COL/2-1
        jmp     FNSPC

        INCLUDE "bslib.inc"
        INCLUDE "state.inc"
        INCLUDE "board.inc"
        INCLUDE "compose.inc"
        INCLUDE "sound.inc"
        INCLUDE "bsdisp36.inc"

        END
