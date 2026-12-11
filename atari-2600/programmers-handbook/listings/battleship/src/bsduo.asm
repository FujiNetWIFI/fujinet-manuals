; bsduo.asm -- bank 8: two seats' rows.
;
; Entered from bank 6 with the text rows composed (ENLAYOUT). It composes
; rows 2-11: the enemy's board BIG on the left -- a cell a column
; pair and a row, so it is twenty columns by ten rows -- and yours small on
; the right, two board rows a character, with the fleets under it. Then the
; frame goes back to the game bank.
;
;   rows 2-11   the target board, cols 2-21; yours on rows 2-6 from col 24,
;               the fleets on rows 8-11
;
; Rows 1 and 12 -- the enemy's name and YOU, and the server's prompt -- are
; text, and bank 6's.
;
; A step is an eighth of a row's room: three or four big cells, or five small
; ones, as many a frame as the vblank has room for.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKDUO
BSHASUI EQU     1
BSHASED EQU     0
BSHASNET EQU    0
BSHASCLS EQU    0
BSHASSTR EQU    1
BSHASRPL EQU    0
BSHASDEC EQU    0
BSHASHL EQU     0
BSHASTC EQU     0
BSHASBRD EQU    1
BSHASSML EQU    1
BSHASBIG EQU    1
BSHASHUL EQU    1               ; your hulls, and the winner's at game over
CMPMARK EQU     0               ; rows 1 and 12 are bank 6's
CMPPIPS EQU     1
CMPSROW EQU     1
CMPPR   EQU     0
SNDFULL EQU     1
SNDLAST EQU     11              ; it steps whatever cue the reply started

        INCLUDE "../build/tail.inc"

DDONE   EQU     8*(RBIG+BRDDIM) ; the step after row 11's
; Ticks a step needs before it may start, from the steps measured in Stella
; (bootprobe P): five big cells are about 890 cycles, 14 ticks; with the
; winner's hulls on them far more; five small cells with your hulls worked out
; first, under 1,000; a row of text under 900. Rounded up: the cost of being
; wrong is a frame that stays blank.
CSBIG   EQU     12
CSBIGHL EQU     28
CSSMALL EQU     28
CSTEXT  EQU     18

        ORG     $1000

DENTRY: jsr     DFRUN
        lda     #$FF            ; nothing in BHULL's row cache yet
        sta     BHROW
        lda     #8*RBIG
        sta     BSREDRW
DLOOP2: jsr     DFRAME
        lda     BSREDRW
        cmp     #DDONE
        bcc     DLOOP2
        lda     #ENGRUN
        sta     BSENT
        lda     #BANKGAM
        jmp     BSGOTO

; APPVBL -- steps, while there is room.
APPVBL: jsr     SNDTICK
DA1:    lda     BSREDRW
        cmp     #DDONE
        bcs     DAX
        jsr     DCOST
        beq     DA3             ; nothing to do in this one
        jsr     CDROOM
        bcc     DAX
        jsr     DROWQ
        jsr     L2STEP
DA3:    inc     BSREDRW
        jmp     DA1
DAX:    rts

; DROWQ -- X = BSREDRW's row, Y = its step in the row, 0-7.
DROWQ:  lda     BSREDRW
        and     #7
        tay
        lda     BSREDRW
        lsr     a
        lsr     a
        lsr     a
        tax
        rts

; DCOST -- A = the ticks step BSREDRW needs, Z set for a step that does
; nothing.
DCOST:  jsr     DROWQ
        cpx     #RBIG
        bcc     DC0
        cpx     #RBIG+BRDDIM
        bcs     DC0
        cpy     #3
        bcs     DC2
        lda     BSCLASS         ; the target board: the winner's hulls cost
        cmp     #CLOVER
        bne     DC1
        lda     BSACT
        cmp     #1
        bne     DC1
        lda     #CSBIGHL
        rts
DC1:    lda     #CSBIG
        rts
DC2:    cpy     #6
        bcs     DC0             ; steps 6 and 7: nothing
        cpx     #RBIG+BRDDIM/2  ; your board, in three steps...
        bcs     DC3
        lda     #CSSMALL
        rts
DC3:    cpy     #3              ; ...or the fleets, in step 3
        bne     DC0
        lda     #CSTEXT
        rts
DC0:    lda     #0
        rts

; ---------------------------------------------------------------------------
; THE STEPS, eight a row. Rows 2-11: the target board in steps 0-2, three,
; three and four cells; your board in steps 3-5, three, four and three, or
; the fleets in step 3.
L2STEP: cpx     #RBIG
        bcc     L2TJ
        cpx     #RBIG+BRDDIM
        bcc     L2B
L2TJ:   jmp     L2T
L2B:    stx     BSCIX
        tya
        bne     L2Q1
; Step 0: open the row, two columns in, cells 0-2.
        txa
        jsr     FNROWA
        lda     #CBIG
        jsr     FNSPC
        lda     #0
        ldy     #3
        jmp     BIG5
L2Q1:   cmp     #3
        bcs     L2Q2
; Steps 1 and 2: cells 3-5, then 6-9 and on to the panel's column. A step
; of three or four: five revealed hulls were more than a vblank.
        cmp     #2
        beq     L2Q1A
        lda     #3
        ldy     #3
        jmp     BIG5
L2Q1A:  lda     #6
        ldy     #4
        jsr     BIG5
        lda     #COWN-CBIG-2*BRDDIM
        jmp     FNSPC
; Steps 3-5: your board on rows 2-6, cells 0-2, 3-6 and 7-9 -- the hulls
; are worked out in the first, which is why it has the fewest -- the last
; ending the row; the fleets on 8-11, all in step 3.
L2Q2:   lda     BSCIX
        sec
        sbc     #RBIG
        cmp     #BRDDIM/2
        bcs     L2P0
        sta     BSTMP2
        lda     SRFROM-3,y
        sta     BSIDX
        lda     SRTO-3,y
        sta     SREND
        lda     #0              ; your board
        jsr     SROW
        lda     BSIDX
        cmp     #BRDDIM
        bcc     L2BX
        jmp     FNENDR
L2P0:   cpy     #3
        bne     L2BX            ; the fleets' rows are one step
L2P:    lda     BSCIX
        cmp     #RFLT
        bcc     L2PX
        sbc     #RFLT           ; the carry is set
        tax
        lsr     a
        bcs     L2PIP
        lda     PANL,x          ; the even rows are labels
        ldy     PANH,x
        tax
        jsr     FNSTRP
        jmp     FNENDR
L2PIP:  lda     #1              ; the odd rows are fleets: theirs, then
        cpx     #2              ;   yours. X is 1 or 3
        bcc     L2PIP1
        lda     #0
L2PIP1: tax
        cpx     BSPCNT
        bcs     L2PX
        lda     #0              ; the pips start on an even column
        jsr     GPIPS
L2PX:   jmp     FNENDR

L2BX:   rts

SRFROM: DB      0, 3, 7
SRTO:   DB      3, 7, BRDDIM
PANL:   DB      (TTHEIR)&$FF, 0, (TYOURS)&$FF
PANH:   DB      (TTHEIR)>>8, 0, (TYOURS)>>8

L2T:    rts                     ; rows 1 and 12 are bank 6's

; BIG5 -- Y big cells of the target board's row BSCIX - RBIG, from column A:
; a code and a space each.
BIG5:   sta     BSIDX
        sty     BSCMOD
        clc
        adc     BSCMOD
        sta     BSCMOD          ; where these stop: not BSHEND, which BHULL
                                ;   uses
        ldx     #1
        cpx     BSPCNT
        bcs     BG5E            ; nobody there: ten columns of nothing
        jsr     GFPTR
        lda     #$FF            ; the winner's hulls, at game over
        sta     BSREVL
        lda     BSCLASS
        cmp     #CLOVER
        bne     BG51
        lda     BSACT
        cmp     #1
        bne     BG51
        lda     #NSHIPS
        sta     BSREVL
BG51:   lda     BSCIX
        sec
        sbc     #RBIG
        sta     BSTMP2          ; the board row
        tax
        lda     R10,x
        clc
        adc     BSIDX
        sta     BSCELL          ; the first cell
BG52:   lda     #$FF            ; the cursor's corners, on a live enemy
        ldx     BSLIVE
        cpx     #2
        bcc     BG53
        ldx     BSIDX
        cpx     BSCURX
        bne     BG53
        ldx     BSTMP2
        cpx     BSCURY
        bne     BG53
        lda     #0
BG53:   sta     BSCMOD2
        lda     BSCELL
        pha
        jsr     BCELL
        jsr     FNCHR
        lda     #' '
        jsr     FNCHRK          ; and a checkpoint a cell
        pla
        clc
        adc     #1
        sta     BSCELL
        inc     BSIDX
        lda     BSIDX
        cmp     BSCMOD
        bne     BG52
        rts
BG5E:   lda     #10
        jmp     FNSPC

R10:    DB      0, 10, 20, 30, 40, 50, 60, 70, 80, 90

TTHEIR: DB      "THEIR FLEET",0
TYOURS: DB      "YOUR FLEET",0

        INCLUDE "bslib.inc"
        INCLUDE "state.inc"
        INCLUDE "board.inc"
        INCLUDE "compose.inc"
        INCLUDE "sound.inc"
        INCLUDE "bsdisp36.inc"

        END
