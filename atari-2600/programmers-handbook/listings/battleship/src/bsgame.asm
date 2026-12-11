; bsgame.asm -- bank 1: the game.
;
; The bank the program sits in whenever it is not talking or composing. The
; screen is the composer's (bank 6), redrawn when a reply lands; what changes
; here is a cell or two at a time, through FB_TCELL -- the cursor as the stick
; moves it and as it blinks, and the clock's three digits as they tick.
;
; Three rules from the sibling clients, each learned somewhere else:
;
;   * A shot lands on EVERY live enemy at once, so the cursor is drawn on
;     every live enemy board and the shot is refused, with a tone, at a cell
;     already resolved on all of them -- the server refuses it silently and
;     the turn never passes.
;   * The result cue rides the STATUS edge paired with lastAttackPos, so an
;     opponent's shot is heard too and a result that repeats across polls is
;     heard once. (That is the composer's: it is decided as a reply lands.)
;   * The turn cue rides activePlayer's edge, and PRVAC advances on every
;     poll including the lobby's, so the lobby-to-play transition is caught
;     by the same comparison as any other turn change.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKGAM
BSHASUI EQU     1               ; player records: the shot's target check
BSHASED EQU     0
BSHASNET EQU    0               ; BANKNET polls for it
BSHASCLS EQU    1
BSHASSTR EQU    0               ; BANKCMP composes for it
BSHASRPL EQU    0
BSHASDEC EQU    0
BSHASHL EQU     0
BSHASTC EQU     1               ; the cursor and the clock are cells
BSHASBRD EQU    1
BSHASSML EQU    1
BSHASBIG EQU    1
BSHASHUL EQU    0
BSHASCEL EQU    1
BSHASSLT EQU    1
SNDFULL EQU     1
SNDLAST EQU     5               ; ...and the shot and the clock

        INCLUDE "../build/tail.inc"

        ORG     $1000

; ---------------------------------------------------------------------------
; Two ways in. ENGRUN is from the composer, with the screen composed. ENGCOLD
; is from the lobby, with a table just joined and nothing known: the screen
; is blanked and the first frame polls -- retrieving the state IS the join.
GENTRY: jsr     DFRUN
        lda     BSENT
        cmp     #ENGCOLD
        bne     GRUN
        lda     #0
        sta     BSPOLL
        sta     BSMODE
        sta     BSLIVE
        sta     BSCLK
        sta     BSERR2
        sta     SNDPTR
        sta     AUDV0
        sta     BSBLINK
        lda     #4
        sta     BSCURX
        sta     BSCURY
        lda     #$FF
        sta     BSPRVAC
        sta     BSPRVST
        sta     BSPRVLP
        sta     BSCLASS
        lda     #RQSTATE
        sta     BSREQ2
        lda     #CWHITE
        sta     BSINK
        jsr     FNCLS
GRUN:   jmp     DLOOP

; ---------------------------------------------------------------------------
; The per-frame hook.
APPVBL: jsr     SNDTICK
        lda     BSILAT          ; drain the latch DFRAME filled in
        ldx     #0
        stx     BSILAT
        sta     BSINP
        and     #IN_RST
        beq     GA1
        lda     #ENMENU
        sta     BSENT
        lda     #BANKMNU
        jmp     BSGOTO
GA1:    lda     BSINP
        and     #IN_SEL
        beq     GA2
        lda     #0              ; poll now
        sta     BSPOLL
GA2:    lda     BSCLASS
        cmp     #CLPLAY
        bne     GA5
        lda     BSLIVE
        beq     GA6             ; defeated, or watching: no cursor, no shot
        lda     BSINP
        and     #INDIRS
        beq     GA3
        jsr     GMOVE
        jmp     GA6             ; a step and a shot are not one frame's work
GA3:    lda     BSINP
        and     #IN_FIRE
        beq     GA4
        jsr     GFIRE
        jmp     GA6
GA4:    jsr     GBLINK
        jmp     GA6
GA5:    lda     BSCLASS         ; the lobby: FIRE readies (a toggle)
        bne     GA6
        lda     BSINP
        and     #IN_FIRE
        beq     GA6
        lda     #RQREADY
        sta     BSREQ2
        lda     #0
        sta     BSPOLL
        lda     #SNDSEL
        jsr     SNDFIRE
GA6:    jsr     GCLOCK
; The poll clock stops AT zero and the switch is taken here, inside the
; vblank: the network bank finishes this frame. The test comes before the
; decrement, or a due poll would wrap the clock to 255.
        lda     BSPOLL
        beq     GA7
        dec     BSPOLL
        rts
GA7:    lda     #ENFETCH
        sta     BSENT
        lda     #BANKNET
        jmp     BSGOTO

; ---------------------------------------------------------------------------
; GMOVE -- the stick moved the cursor: off every live board, step, back on,
; lit -- a press shows within a frame, whatever the blink was doing.
GMOVE:  lda     #$FF
        jsr     GCURS           ; off
        lda     BSINP
        lsr     a
        bcc     GM1             ; up
        lda     BSCURY
        beq     GM4
        dec     BSCURY
        jmp     GM4
GM1:    lsr     a
        bcc     GM2             ; down
        lda     BSCURY
        cmp     #BRDDIM-1
        bcs     GM4
        inc     BSCURY
        jmp     GM4
GM2:    lsr     a
        bcc     GM3             ; left
        lda     BSCURX
        beq     GM4
        dec     BSCURX
        jmp     GM4
GM3:    lda     BSCURX          ; right
        cmp     #BRDDIM-1
        bcs     GM4
        inc     BSCURX
GM4:    lda     #SNDMOVE
        jsr     SNDSOFT         ; never over a hit
        lda     BSMODE
        bne     GM5
        sta     BSBLINK         ; two seats: the big board's corners, at once
        jmp     GCURS
; Quadrants: the new cells lit NEXT frame, by the blink -- at three live
; enemies, off and on in one vblank was six cells and a blank frame.
GM5:    lda     #$FF            ; GBLINK takes it to 0: lit, and drawn
        sta     BSBLINK
        rts

; GBLINK -- the small boards' cursor blinks, so it never hides a cell for
; long; the big board's has corners of its own and stays put.
GBLINK: inc     BSBLINK
        lda     BSBLINK
        and     #BLINKFR-1
        bne     GBL9
        lda     BSMODE
        beq     GBL9
        lda     #0              ; lit or dark as the blink says
        jmp     GCURS
GBL9:   rts

; GCURS -- the cursor's cell on every live enemy board, lit if A is zero and
; the blink is in its lit half, plain otherwise. Its two cells are the
; composer's hull masks, which nothing needs outside a compose.
GCPLN   EQU     BSHM0L          ; nonzero: plain, whatever the blink says
GCPLR   EQU     BSHM0H          ; the board's player

GCURS:  sta     GCPLN
        ldx     #1
GC1:    cpx     BSPCNT
        bcs     GC9
        stx     GCPLR
        lda     SLTBIT,x
        and     BSLIVE
        beq     GC8
        jsr     GFPTR
        lda     BSMODE
        bne     GCSM
; Two seats: the big board, a cell a pair and a row. The cursor is its
; corners, and it does not blink.
        lda     #$FF
        ldx     GCPLN
        bne     GCB1
        lda     #0
GCB1:   sta     BSCMOD2
        lda     #$FF
        sta     BSREVL
        jsr     CELLNO
        jsr     BCELL
        pha
        lda     BSCURX
        asl     a               ; a cell is a pair; the carry is clear
        adc     #CBIG
        tay
        lda     BSCURY
        clc
        adc     #RBIG
        tax
        pla
        jsr     TCELL
        jmp     GC8
; Quadrants: the small boards, two rows a character. Lit, the crosshair is in
; the cursor's half and the other half is as it is.
GCSM:   lda     #$FF
        ldx     GCPLN
        bne     GCS1
        lda     BSBLINK
        and     #BLINKFR
        bne     GCS0            ; the dark half
        lda     BSCURY
        and     #1
        bpl     GCS1            ; always: the half, 0 or 1
GCS0:   lda     #$FF
GCS1:   sta     BSCMOD2
        lda     BSCURY
        lsr     a
        sta     BSTMP2          ; the glyph row
        lda     BSCURX
        sta     BSIDX
        lda     #0              ; no hulls on an enemy board
        sta     BSTMP
        jsr     SCELL
        pha
        ldx     GCPLR
        lda     SLOTMAP,x
        tax
        lda     SLCOL,x
        clc
        adc     BSCURX
        tay
        lda     SLROW,x
        clc
        adc     BSTMP2
        tax
        pla
        jsr     TCELL
GC8:    ldx     GCPLR
        inx
        bne     GC1             ; always
GC9:    rts

SLTBIT: DB      1, 2, 4, 8

; ---------------------------------------------------------------------------
; GFIRE -- FIRE in play: stage /attack at the cursor, if it is your turn and
; the cell is still unresolved on at least one live enemy.
GFIRE:  lda     BSACT
        bne     GFERR
        jsr     CELLNO
        sta     BSTMP2
        ldx     #1
GF1:    cpx     BSPCNT
        bcs     GFERR           ; nowhere it would land: refuse it
        stx     BSIDX
        lda     SLTBIT,x
        and     BSLIVE
        beq     GF2             ; defeated or watching: not a target
        jsr     GFPTR
        ldy     BSTMP2
        lda     (FNPTRL),y
        beq     GFOK            ; open sea here: it lands
GF2:    ldx     BSIDX
        inx
        jmp     GF1
GFOK:   lda     #RQATTCK
        sta     BSREQ2
        lda     #0
        sta     BSPOLL
        lda     #SNDSHOT
        jmp     SNDFIRE
GFERR:  lda     #SNDERR
        jmp     SNDFIRE

; ---------------------------------------------------------------------------
; GCLOCK -- the move clock, counted down locally a second at a time from the
; server's moveTime (already net of a round trip), ticking in its last
; seconds, and polling when it runs out: the server has moved on by then and
; a client that waited for a button would never learn.
GCLOCK: lda     BSCLASS
        cmp     #CLPLAY
        bne     GCKX
        lda     BSCLK
        beq     GCKX
        dec     BSTICK
        bne     GCKX
        lda     #60
        sta     BSTICK
        dec     BSCLK
        lda     BSACT
        bne     GCKX            ; only your own clock shows
        jsr     GCLKDR
        lda     BSCLK
        beq     GCK0
        cmp     #6
        bcs     GCKX
        lda     #SNDCLK
        jmp     SNDFIRE
GCK0:   sta     BSPOLL
GCKX:   rts

; GCLKDR -- the three clock digits at the end of the status row, a cell
; each through FB_TCELL: the only part of the row a second changes, and the
; composer that draws the rest lives in another bank.
GCLKDR: lda     BSCLK
        ldx     #0
GCD1:   cmp     #100
        bcc     GCD2
        sbc     #100
        inx
        bne     GCD1
GCD2:   pha
        txa
        beq     GCD2A
        clc
        adc     #'0'
        jmp     GCD2B
GCD2A:  lda     #' '            ; no leading zero
GCD2B:  ldy     #CCLOCK
        jsr     GCDCEL
        pla
        ldx     #0
GCD3:   cmp     #10
        bcc     GCD4
        sbc     #10
        inx
        bne     GCD3
GCD4:   pha
        txa
        clc
        adc     #'0'
        ldy     #CCLOCK+1
        jsr     GCDCEL
        pla
        clc
        adc     #'0'
        ldy     #CCLOCK+2
GCDCEL: ldx     #RSTAT
        jmp     TCELL

        INCLUDE "bslib.inc"
        INCLUDE "state.inc"
        INCLUDE "board.inc"
        INCLUDE "sound.inc"
        INCLUDE "bsdisp36.inc"

        END
