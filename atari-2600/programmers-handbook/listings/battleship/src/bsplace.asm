; bsplace.asm -- bank 5: put your five ships on the water.
;
; The five placements are staged in console RAM -- five bytes at SHIPS, each
; pos + 100*dir, the server's own encoding -- and sent when all five are
; down, through BANKNET like every request. The board is the BIG one -- a
; cell a column pair and a row -- whatever the seat count, because it is the
; only board on this screen, and its hulls are ship segments: a bow, a
; middle, a stern, across or down. The ship whose turn it is blinks.
;
; A RANDOM LEGAL FLEET IS ROLLED FIRST AND THEN ADJUSTED, which is what every
; sibling does and is the right way round: the player is never made to solve
; the packing problem from an empty board, the whole fleet is on the board
; before a finger moves, and five presses accept the roll as it stands. The
; stick moves the ship whose turn it is FROM WHERE THE ROLL PUT IT.
;
; THE ROLL IS ONE CANDIDATE A FRAME, in the vblank hook, not a loop in
; PENTRY. A candidate costs up to about 1,650 cycles -- the hunt has to walk
; every hull already down -- and a whole fleet is thousands more than a
; vblank has. Spread, the worst frame is one candidate; a fleet takes about
; ten frames to land, which is a sixth of a second. Then the screen is
; composed, a step at a time as the composer does it, and nothing reads the
; stick until it is up.
;
; A MOVE IS A FEW CELLS, NOT A SCREEN. The cells the ship was drawn on and
; the cells it is drawn on now are redrawn through FB_TCELL, as many a frame
; as there is room for (PWORK) -- each one worked out from the five
; placements as it is sent, so a move that arrives while the last is still
; being drawn only queues another pass.
;
; Bounds AND overlaps are checked here. Bounds always were -- a hull running
; off the edge is a thing the player can see going wrong. Overlaps used to be
; left to the server, which cost a refusal, a round trip, and all five ships
; redone; the roll has to know about them anyway, so the same test refuses a
; move that would sit on another hull, with a tone, for free.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKPLC
BSHASUI EQU     0               ; your own board only: no player record
BSHASED EQU     0
BSHASNET EQU    0
BSHASCLS EQU    0
BSHASSTR EQU    1
BSHASRPL EQU    0
BSHASDEC EQU    0
BSHASHL EQU     0
BSHASTC EQU     1               ; a move is cells
BSHASBRD EQU    0
BSHASSML EQU    0
BSHASBIG EQU    0
BSHASHUL EQU    0
BSHASCEL EQU    1
SNDFULL EQU     1
SNDLAST EQU     3               ; move, select, place, refused

        INCLUDE "../build/tail.inc"

; PDEC's cells: a placement split into its bow and direction, for PLOAD. The
; game bank's clock cells, which the composer reloads on its next pass -- NOT
; the edge memory at $AE-$B0, which has to survive placement or the first
; poll after it hears a phantom shot.
BSPOS   EQU     BSCLK
BSSEG   EQU     BSTICK
BSPDIR  EQU     BSPOLL
; The roll's own cells, on the same terms. BSSEL is the lobby's list cursor;
; BSERR2 is APICALL's result, which the network bank writes before anything
; reads it again.
BSRNDL  EQU     BSSEL
BSRNDH  EQU     BSERR2
BSCND   EQU     BSTMP2          ; the candidate, pos + 100*dir. CELLNO
                                ;   clobbers BSTMP2 and is called before it
; The redraw's, in the composer's cells (bsdefs.inc): nothing composes while
; this bank is mapped.
BSPEND  EQU     BSHM0L          ; the pending ship as drawn: pos + 100*dir,
                                ;   or $FF where it is not drawn
BSJPOS  EQU     BSHM0H          ; the redraw's walk: its cell,
BSJSEG  EQU     BSHM1L          ;   the cells left,
BSJDIR  EQU     BSHM1H          ;   and the step: 1 across, 10 down
PDIRTY  EQU     BSCMOD2         ; nonzero: the pending ship must be redrawn
BSJPH   EQU     BSREVL          ; the redraw's phase: 0 none, 1 the cells it
                                ;   was on, 2 the cells it is on
BSPTMP  EQU     BSHEND          ; PCOVD's scratch
PCXY    EQU     BSCELL          ; PCELL's cell, as y*16 + x
; THE FLEET, DECODED: each ship's bow as y*16 + x, so asking whether it covers
; a cell is a subtraction and a compare, not a division by ten for every ship
; on every cell. The settle loop's cells: no transaction runs while placing.
DSHIP   EQU     BSPRV0          ; five of them, $94-$98, $FF where unrolled
DPEND   EQU     BSMIN1          ; the pending ship as drawn, likewise
PRROW   EQU     BSTRIES         ; PCELL's row cache: the row, as y*16, or
PRMASK  EQU     BSAVL1          ;   $FF to work it out again; the ships on it
BSPMSG  EQU     BSMODE          ; the status row's message: TMSG's index
PSCRNO  EQU     $FE             ; BSOLDC before the screen is up: no
                                ;   placement is $FE

PSROLL  EQU     30              ; ticks: one candidate of the roll
PSWORK  EQU     16              ; ticks: one cell of a redraw, with its
                                ;   row worked out: about 900 cycles

; The status messages.
PMPLACE EQU     0
PMOFF   EQU     1
PMLAP   EQU     2
PMAGAIN EQU     3

        ORG     $1000

; The seed. FNACKS is the cartridge's sequence echo -- transactions have run
; by the time anyone places, so it differs run to run -- and BSFRAME counts
; how long the lobby took, which is human. INTIM would be the obvious third,
; and is not read here: reading it CLEARS the TIMINT latch the frame engine
; waits on.
PENTRY: jsr     DFRUN
        lda     BSENT
        cmp     #ENPLRUN
        bne     PE0
        jmp     DLOOP           ; the screen is up: place
PE0:    lda     FNACKS
        eor     BSFRAME
        sta     BSRNDL
        lda     FNRPLY+GOMVTIM
        eor     #$A5
        ora     #1              ; an all-zero LFSR never leaves zero
        sta     BSRNDH
        ldx     #NSHIPS-1       ; an empty slate for the roll to fill, a ship
        lda     #$FF            ;   a frame
PE1:    sta     SHIPS,x
        sta     DSHIP,x         ; and nothing decoded
        dex
        bpl     PE1
        sta     BSPEND
        lda     #PSCRNO         ; the screen is not up yet
        sta     BSOLDC
        lda     #0
        sta     BSSHIP
        sta     BSDIR
        sta     BSBLINK
        sta     BSCURX
        sta     BSCURY
        sta     BSLIVE
        sta     PDIRTY
        sta     BSJPH
        sta     SNDPTR          ; whatever cue was playing: this bank has
        sta     AUDV0           ;   only the first four
        lda     #PMPLACE
        ldx     BSENT
        cpx     #ENPLFAIL
        bne     PE2
        lda     #PMAGAIN        ; the server refused the last set
PE2:    sta     BSPMSG
        jmp     DLOOP

; ---------------------------------------------------------------------------
APPVBL: jsr     SNDTICK
        lda     SHIPS+NSHIPS-1  ; the last slot filled is the roll's flag
        cmp     #$FF
        bne     PA0
        jmp     PROLLF
PA0:    lda     BSOLDC          ; the fleet is down: the screen, a frame
        cmp     #PSCRNO         ;   after the last candidate, which is most
        bne     PA0A            ;   of a vblank on its own
        jmp     PRF4
PA0A:   lda     BSILAT          ; drain the latch DFRAME filled in
        ldx     #0
        stx     BSILAT
        sta     BSINP
        and     #IN_RST
        beq     PA1
        lda     #ENMENU
        sta     BSENT
        lda     #BANKMNU
        jmp     BSGOTO
PA1:    lda     BSINP
        and     #INDIRS
        beq     PA2
        jsr     PMOVE
        jmp     PLIT
PA2:    lda     BSINP
        and     #IN_SEL
        beq     PA3
        lda     BSDIR           ; rotate
        eor     #1
        sta     BSDIR
        lda     #SNDMOVE
        jsr     SNDSOFT
        jmp     PLIT
PA3:    lda     BSINP
        and     #IN_FIRE
        beq     PA4
        jsr     PPLACE
        jmp     PWORK
PA4:    inc     BSBLINK         ; the pending ship blinks
        lda     BSBLINK
        and     #BLINKFR-1
        bne     PA5
        inc     PDIRTY
PA5:    jmp     PWORK
; PLIT -- the ship moved: lit at once, wherever the blink was.
PLIT:   lda     #0
        sta     BSBLINK
        inc     PDIRTY
        jmp     PWORK

; ---------------------------------------------------------------------------
; PMOVE -- the stick moved the cursor, and the pending ship with it.
PMOVE:  lda     BSINP
        lsr     a
        bcc     PM1             ; up
        lda     BSCURY
        beq     PM4
        dec     BSCURY
        jmp     PM4
PM1:    lsr     a
        bcc     PM2             ; down
        lda     BSCURY
        cmp     #BRDDIM-1
        bcs     PM4
        inc     BSCURY
        jmp     PM4
PM2:    lsr     a
        bcc     PM3             ; left
        lda     BSCURX
        beq     PM4
        dec     BSCURX
        jmp     PM4
PM3:    lda     BSCURX          ; right
        cmp     #BRDDIM-1
        bcs     PM4
        inc     BSCURX
PM4:    lda     #SNDMOVE
        jmp     SNDSOFT

; ---------------------------------------------------------------------------
; PPLACE -- stage the current ship, and send them all once the last is down.
PPLACE: jsr     FITS
        bne     PBAD            ; off the edge: leave it where it was
        jsr     PCAND
        sta     BSCND
        jsr     POVL
        bne     PBADO           ; on another hull: likewise
        lda     BSCND
        ldx     BSSHIP
        sta     SHIPS,x
; The ship is drawn now as any placed one is, and in the blink's dark half it
; was not drawn at all: the next redraw starts from its cells.
        sta     BSOLDC
        jsr     PDCD            ; keeps X
        sta     DSHIP,x
        lda     #$FF            ; the fleet changed: the row cache goes
        sta     PRROW
        inx
        cpx     #NSHIPS
        bcs     PSEND
        txa
        pha
        lda     #' '            ; the marker off the last ship...
        jsr     PMARK
        pla
        sta     BSSHIP
        lda     #'>'            ; ...and onto this one
        jsr     PMARK
        jsr     PLOAD           ; the next ship, where the roll put it
        lda     #SNDPLC
        jsr     SNDFIRE
        inc     PDIRTY
        lda     BSPMSG
        beq     PPX
        lda     #PMPLACE        ; a refusal on the status row is answered
        jmp     PSTAT
PPX:    rts

PSEND:  lda     #SNDSEL
        jsr     SNDFIRE
        lda     #RQPLACE
        sta     BSREQ2
        lda     #ENFETCH
        sta     BSENT
        lda     #BANKNET
        jmp     BSGOTO

PBADO:  lda     #PMLAP
        bne     PBADS           ; always
PBAD:   lda     #PMOFF
PBADS:  pha
        lda     #SNDERR
        jsr     SNDFIRE
        pla
        jmp     PSTAT

; PMARK -- character A in the panel's marker column, on ship BSSHIP's row.
PMARK:  pha
        ldx     BSSHIP
        lda     PMROW,x
        tax
        pla
        ldy     #CPANEL
        jmp     TCELL

PMROW:  DB      RBIG, RBIG+1, RBIG+2, RBIG+3, RBIG+4

; FITS -- Z set if the current ship fits on the board from the cursor.
FITS:   ldx     BSSHIP
        lda     SHPSIZ,x
        clc
        adc     #$FF            ; length - 1, the last segment's offset
        ldx     BSDIR
        bne     FIT1
        clc
        adc     BSCURX
        jmp     FIT2
FIT1:   clc
        adc     BSCURY
FIT2:   cmp     #BRDDIM
        bcs     FITNO
        lda     #0
        rts
FITNO:  lda     #1
        rts

; PCAND -- A = the cursor as pos + 100*dir, the server's own encoding.
PCAND:  jsr     CELLNO          ; A = y*10 + x; clobbers BSTMP2
        ldx     BSDIR
        beq     PCA1
        clc
        adc     #BRDCELL
PCA1:   rts

; PDEC -- start a hull walk: BSPOS = pos and BSPDIR = dir from A, which is
; pos + 100*dir, and BSSEG = the length of ship X.
PDEC:   ldy     #0
        cmp     #BRDCELL
        bcc     PDC1
        sbc     #BRDCELL        ; the compare left C set
        ldy     #1
PDC1:   sty     BSPDIR
        sta     BSPOS
        lda     SHPSIZ,x
        sta     BSSEG
        rts

; ---------------------------------------------------------------------------
; POVL -- Z set if the candidate -- ship BSSHIP at the cursor in direction
; BSDIR -- is clear of every OTHER placed ship.
;
; No occupancy map: a hundred bytes is most of this console's RAM. A ship is
; one row or one column, a rectangle, so two of them overlap exactly when
; their column ranges overlap and their row ranges do -- four compares a
; ship, out of the fleet as decoded (DSHIP). Walking every hull cell by cell
; and asking whether the candidate covered it made a candidate most of a
; vblank.
POXH    EQU     BSCMOD          ; the candidate's last column
POYH    EQU     BSCELL          ;   and last row

POVL:   ldx     BSSHIP
        ldy     SHPSIZ,x
        dey                     ; its length - 1
        tya
        ldx     BSCURX
        stx     POXH
        ldx     BSCURY
        stx     POYH
        ldx     BSDIR
        bne     POV1
        clc
        adc     BSCURX          ; across: the columns run on
        sta     POXH
        jmp     POV2
POV1:   clc
        adc     BSCURY          ; down: the rows do
        sta     POYH
POV2:   ldx     #NSHIPS-1
POV3:   txa
        cmp     BSSHIP
        beq     POV9
        lda     SHIPS,x
        cmp     #$FF
        beq     POV9            ; not placed yet: nothing to hit
        ldy     #0
        cmp     #BRDCELL
        bcc     POV4
        iny                     ; down
POV4:   lda     SHPSIZ,x
        sec
        sbc     #1
        sta     BSTMP           ; its length - 1
        lda     DSHIP,x
        and     #$0F
        sta     BSPTMP          ; its first column
        lda     POXH
        cmp     BSPTMP
        bcc     POV9            ; it starts right of the candidate
        lda     BSPTMP
        cpy     #0
        bne     POV5
        clc
        adc     BSTMP           ; across: its last column
POV5:   cmp     BSCURX
        bcc     POV9            ; it ends left of the candidate
        lda     DSHIP,x
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     BSPTMP          ; its first row
        lda     POYH
        cmp     BSPTMP
        bcc     POV9            ; it starts below the candidate
        lda     BSPTMP
        cpy     #0
        beq     POV6
        clc
        adc     BSTMP           ; down: its last row
POV6:   cmp     BSCURY
        bcc     POV9            ; it ends above the candidate
        lda     #1              ; Z clear: they overlap
        rts
POV9:   dex
        bpl     POV3
        lda     #0              ; Z set: clear
        rts

; ---------------------------------------------------------------------------
; PRND -- sixteen bits of Galois LFSR, poly $B400, the Channel F port's.
PRND:   lsr     BSRNDH
        ror     BSRNDL
        bcc     PRN1
        lda     BSRNDH
        eor     #$B4
        sta     BSRNDH
PRN1:   lda     BSRNDL
        rts

; PRND10 -- 0..9, by rejection on four bits: cheaper than a divide, and the
; six rejected values cost a shift each.
PRND10: jsr     PRND
        and     #$0F
        cmp     #BRDDIM
        bcs     PRND10
        rts

; PROLL -- the cursor and the direction, rolled.
PROLL:  jsr     PRND10
        sta     BSCURX
        jsr     PRND10
        sta     BSCURY
        jsr     PRND
        and     #1
        sta     BSDIR
        rts

; PLOAD -- the cursor onto the seeded placement of ship BSSHIP, so the stick
; starts where the roll put it rather than at the origin.
PLOAD:  ldx     BSSHIP
        lda     SHIPS,x
        jsr     PDEC
        lda     BSPDIR
        sta     BSDIR
        lda     BSPOS
        ldx     #$FF
PLD1:   inx
        sec
        sbc     #BRDDIM
        bcs     PLD1
        adc     #BRDDIM         ; C is clear: this adds ten back
        sta     BSCURX
        stx     BSCURY
        rts

; ---------------------------------------------------------------------------
; PROLLF -- ONE candidate for ship BSSHIP, this frame. A miss costs nothing
; but the frame; there is no bound and none is needed, because a ten by ten
; board always has room for the five and the expected wait is two candidates
; a ship. When the last lands the fleet is handed over: the cursor onto the
; first ship, and the screen composed.
PROLLF: lda     #PSROLL         ; only with the room for one: a candidate
        jsr     PROOM           ;   is most of a vblank
        bcc     PRFX
        jsr     PROLL
        jsr     FITS
        bne     PRFX
        jsr     PCAND
        sta     BSCND
        jsr     POVL
        bne     PRFX
        lda     BSCND
        ldx     BSSHIP
        sta     SHIPS,x
        jsr     PDCD            ; keeps X: POVL reads the decoded fleet
        sta     DSHIP,x
        inx
        cpx     #NSHIPS
        bcs     PRFX            ; the last: the next frame hands over
        stx     BSSHIP
PRFX:   rts
PRF4:   lda     #0
        sta     BSSHIP
        jsr     PLOAD
        jsr     PDCALL
        jsr     PPEND           ; what the compose will draw
        sta     BSPEND
        sta     BSOLDC
        jsr     PDCD
        sta     DPEND
        lda     #$FF
        sta     PRROW
        lda     #ENPLSCR        ; the screen is another bank's
        sta     BSENT
        lda     #BANKPSC
        jmp     BSGOTO

; ---------------------------------------------------------------------------
; PPEND -- A = the pending ship as it is to be drawn: the cursor as pos +
; 100*dir in the blink's lit half if it fits, $FF otherwise.
PPEND:  lda     BSBLINK
        and     #BLINKFR
        bne     PPN9
        jsr     FITS
        bne     PPN9
        jmp     PCAND
PPN9:   lda     #$FF
        rts

; PWORK -- redraw the pending ship, a cell at a time, while there is room: the
; cells it was drawn on, then the cells it is drawn on now. Up to five each,
; whatever its length -- the old one may have been another ship's -- and a
; cell past the board is skipped.
PWORK:  lda     #PSWORK
        jsr     PROOM
        bcc     PWX
        lda     BSJPH
        bne     PW2
        lda     PDIRTY
        beq     PWX             ; nothing to do
        lda     #0
        sta     PDIRTY
        jsr     PPEND
        ldx     BSOLDC
        sta     BSOLDC
        sta     BSPEND
        jsr     PDCD            ; keeps X
        sta     DPEND
        lda     #$FF            ; the pending ship moved: the row cache goes
        sta     PRROW
        txa
        ldy     #1
        jsr     PJSTART
        jmp     PWORK
PW2:    jsr     PJCELL
        jmp     PWORK
PWX:    rts

; PJSTART -- the redraw's walk over the placement in A, as phase Y; straight
; on to the next phase if there is nothing there. The walk is in y*16 + x.
PJSTART: cmp    #$FF
        beq     PJS3
        sty     BSJPH
        ldx     #1
        cmp     #BRDCELL
        bcc     PJS1
        sbc     #BRDCELL        ; C is set
        ldx     #$10
PJS1:   stx     BSJDIR
        jsr     PDCD0
        sta     BSJPOS
        lda     #NSHIPS
        sta     BSJSEG
        rts
PJS3:   cpy     #2
        bcs     PJS9            ; the last phase: done
        iny
        lda     BSPEND
        jmp     PJSTART
PJS9:   lda     #0
        sta     BSJPH
        rts

; PJCELL -- one cell of the walk: redrawn as it is now, then the next. A walk
; across stops at its row's end and one down at the board's bottom.
PJCELL: lda     BSJPOS
        jsr     PCELL
        pha
        lda     BSJPOS
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     #RBIG
        tax                     ; the row
        lda     BSJPOS
        and     #$0F
        asl     a               ; a cell is a pair; C is clear
        adc     #CBIG
        tay
        pla
        jsr     TCELL
        dec     BSJSEG
        beq     PJC8
        lda     BSJPOS
        clc
        adc     BSJDIR
        sta     BSJPOS
        cmp     #BRDDIM*$10
        bcs     PJC8            ; down: off the bottom
        and     #$0F
        cmp     #BRDDIM
        bcc     PJC9            ; across: still on the row
PJC8:   ldy     BSJPH
        lda     #$FF
        jmp     PJS3
PJC9:   rts

; PDCALL -- the whole fleet, decoded. PDCD -- one placement, pos + 100*dir,
; to its bow's y*16 + x; $FF stays $FF. PDCD0 -- a cell 0-99 likewise. They
; keep X.
PDCALL: ldx     #NSHIPS-1
PDA1:   lda     SHIPS,x
        jsr     PDCD
        sta     DSHIP,x
        dex
        bpl     PDA1
        rts
PDCD:   cmp     #$FF
        beq     PDX
        cmp     #BRDCELL
        bcc     PDCD0
        sbc     #BRDCELL        ; C is set
PDCD0:  ldy     #0
PDD1:   cmp     #BRDDIM
        bcc     PDD2
        sbc     #BRDDIM         ; C is set
        iny
        bne     PDD1            ; always
PDD2:   sta     BSPTMP
        tya
        asl     a
        asl     a
        asl     a
        asl     a
        ora     BSPTMP
PDX:    rts

        INCLUDE "place.inc"
        INCLUDE "bslib.inc"
        INCLUDE "state.inc"
        INCLUDE "sound.inc"
        INCLUDE "bsdisp36.inc"

        END
