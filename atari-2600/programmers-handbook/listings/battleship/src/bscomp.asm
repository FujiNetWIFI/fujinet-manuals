; bscomp.asm -- bank 6: put a reply on the screen -- the part that is words.
;
; Entered from the network bank with a fresh reply in the window (ENGAME), or
; from the menu with the screen overwritten (ENRESUME). It decides what
; changed -- the class, the layout, the cues -- and composes the rows that are
; text: the status on row 0 and the keys on row 13, or the whole of a text
; screen (seated in the lobby, waiting for the fleets). The boards' rows are
; the layout's own bank's (bsquad.asm, bsduo.asm), which it hands on to.
;
; A row a STEP, as many a frame as the vblank has room for, and every row
; composed whole, every time -- the cartridge pads a row to 36 columns with
; spaces -- so no screen change ever needs a clear first, and content that
; shrank cannot leave anything behind. The cartridge holds a row it has been
; sent part of, and nothing else sends one while a composing bank runs.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKCMP
BSHASUI EQU     1
BSHASED EQU     0
BSHASNET EQU    0
BSHASCLS EQU    0
BSHASSTR EQU    1
BSHASRPL EQU    1
BSHASDEC EQU    1
BSHASHL EQU     0
BSHASTC EQU     0
BSHASBRD EQU    0
BSHASSML EQU    0
BSHASBIG EQU    0
BSHASHUL EQU    0
BSHASRPP EQU    1
CMPMARK EQU     1               ; the seats on the text screens
CMPPIPS EQU     0
CMPSROW EQU     0
CMPPR   EQU     1
SNDFULL EQU     1               ; it fires the result cues and steps them
SNDLAST EQU     11              ; every cue

        INCLUDE "../build/tail.inc"

; Ticks of the timer a row of text needs before it may start: its worst case
; in Stella (bootprobe P), the status row about 1,350 cycles and the keys
; 1,500, rounded up -- the cost of being wrong is a frame that stays blank.
CSTEXT  EQU     26

        ORG     $1000

CENTRY: jsr     DFRUN
        lda     BSENT
        cmp     #ENRESUME
        beq     CRES
; ENGAME: back from a poll. A failed poll leaves the reply window alone, so
; the screen still shows the last good one; only the status row says.
        lda     BSERR2
        beq     CGOOD
        jsr     GFAIL
        jmp     CBACK
CRES:   lda     #0
        sta     BSERR2
CGOOD:  jsr     GSETUP
        lda     #0
        sta     BSREDRW
CLOOP:  jsr     DFRAME
        lda     BSREDRW
        cmp     #K36ROW
        bcc     CLOOP
; The words are up. A game's boards are the layout's own bank's.
        lda     BSCLASS
        cmp     #CLPLAY
        bcc     CBACK
        lda     #ENLAYOUT
        sta     BSENT
        lda     #BANKQD
        ldx     BSMODE
        bne     CGO
        lda     #BANKDUO
        bne     CGO             ; always
CBACK:  lda     #ENGRUN
        sta     BSENT
        lda     #BANKGAM
CGO:    jmp     BSGOTO

; ---------------------------------------------------------------------------
; APPVBL -- rows, while there is room. In play only rows 0 and 13 are this
; bank's; the others are free here.
APPVBL: jsr     SNDTICK         ; a cue begun here, or before, keeps playing
CA1:    ldx     BSREDRW
        cpx     #K36ROW
        bcs     CAX
        lda     BSCLASS
        cmp     #CLPLAY
        bcc     CA2             ; a text screen: every row
        cpx     #RSTAT
        beq     CA2
        cpx     #RFOOT
        beq     CA2
        ldy     #RFOOT          ; the boards' rows are not this bank's:
        lda     BSMODE          ;   straight on to row 13 -- or at two seats
        bne     CA1A            ;   to row 12, the prompt, and row 1 is the
        cpx     #RLABA          ;   names. Walking the rows to skip them
        beq     CA2             ;   cost a blank frame
        cpx     #RPRMPT
        beq     CA2
        bcs     CA1A
        ldy     #RPRMPT
CA1A:   sty     BSREDRW
        jmp     CA1
CA2:    lda     #CSTEXT
        jsr     CDROOM
        bcc     CAX
        ldx     BSREDRW
        jsr     TROW
CA3:    inc     BSREDRW
        jmp     CA1
CAX:    rts

; ---------------------------------------------------------------------------
; GSETUP -- what this reply is: the class and the layout, the clock, the live
; enemies, and the cues, which are decided BEFORE anything is drawn -- the turn
; cue is an alert, and an alert after the fact is not one.
GSETUP: ldx     #CLLOBBY
        lda     BSSTAT
        beq     GSU1
        ldx     #CLPLACE
        cmp     #STPLACE
        beq     GSU1
        ldx     #CLOVER
        cmp     #STOVER
        beq     GSU1
        ldx     #CLPLAY
GSU1:   stx     BSCLASS
        lda     #1              ; quadrants from three seats up
        ldy     BSPCNT
        cpy     #3
        bcs     GSU2
        lda     #0
GSU2:   sta     BSMODE
        lda     FNRPLY+GOMVTIM
        sta     BSCLK
        lda     #60
        sta     BSTICK
        lda     #CWHITE
        sta     BSINK
; The live enemies: the seats a shot of yours reaches. None unless you are
; playing, which is also what turns the cursor off.
        lda     #0
        sta     BSLIVE
        lda     BSCLASS
        cmp     #CLPLAY
        bne     GSU5
        lda     BSMYST
        bne     GSU5            ; defeated or watching
        ldx     #1
GSU3:   cpx     BSPCNT
        bcs     GSU5
        stx     BSIDX
        jsr     PLRECP
        ldy     #PLSTAT
        lda     (FNPTRL),y
        bne     GSU4            ; out of it: a shot does not reach them
        ldx     BSIDX
        lda     PLRBIT,x
        ora     BSLIVE
        sta     BSLIVE
GSU4:   ldx     BSIDX
        inx
        bne     GSU3            ; always
GSU5:   jmp     GEDGES


; ---------------------------------------------------------------------------
; GEDGES -- the cues, on edges only.
GEDGES: lda     BSCLASS
        cmp     #CLPLAY
        bne     GE5
; the result: (status, lastAttackPos) as a pair, because the status repeats
; across polls when nobody has fired since
        lda     BSSTAT
        cmp     #STMISS
        bcc     GE4             ; GAMESTART: no result yet
        cmp     BSPRVST
        bne     GE2
        lda     FNRPLY+GILASTP
        cmp     BSPRVLP
        beq     GE4             ; the same event as last poll
GE2:    lda     BSSTAT
        cmp     #STMISS
        bne     GE3
        lda     #SNDMISS
        jmp     GE3A
GE3:    cmp     #STHIT
        bne     GE3B
        lda     #SNDHIT
        jmp     GE3A
GE3B:   lda     #SNDSUNK
GE3A:   jsr     SNDFIRE
GE4:    lda     FNRPLY+GILASTP
        sta     BSPRVLP
; the turn, last, so it is what is heard when both happen at once
        lda     BSACT
        cmp     BSPRVAC
        beq     GE9
        lda     BSACT
        bne     GE9
        lda     #SNDTURN
        jsr     SNDFIRE
        jmp     GE9
GE5:    cmp     #CLOVER
        bne     GE6
        lda     BSPRVST
        cmp     #STOVER
        beq     GE9
        lda     #SNDOVER
        jsr     SNDFIRE
        jmp     GE9
GE6:    cmp     #CLLOBBY
        bne     GE9
; the countdown: the server's prompt starts with "starting in"
        lda     FNRPLY+GOPRMPT
        cmp     #'s'
        bne     GE7
        cmp     BSPRVLP
        beq     GE8             ; already counting: a tick a poll
        lda     #SNDJOIN
        jsr     SNDFIRE
        jmp     GE7
GE8:    lda     #SNDCLK
        jsr     SNDFIRE
GE7:    lda     FNRPLY+GOPRMPT
        sta     BSPRVLP
GE9:    lda     BSACT
        sta     BSPRVAC
        lda     BSSTAT
        sta     BSPRVST
        rts

; ---------------------------------------------------------------------------
; THE TEXT SCREENS: seated in the lobby, and waiting for the others to place.
;
;   row 0       the status
;   row 2       a heading
;   rows 3-6    the seats
;   row 13      the keys
RSEAT0  EQU     3

TROW:   cpx     #RSTAT
        bne     TR1
        jmp     GSTAT
TR1:    cpx     #RFOOT
        bne     TR2
        jmp     GFOOT
TR2:    lda     BSCLASS
        cmp     #CLPLAY
        bcc     TR2A
        jmp     L2TEXT          ; two seats' names and prompt
TR2A:   txa
        jsr     FNROWA
        cpx     #RSEAT0-1
        bne     TR3
        ldx     #(TSEATS)&$FF
        ldy     #(TSEATS)>>8
        jsr     FNSTRP
        jmp     FNENDR
TR3:    txa
        sec
        sbc     #RSEAT0
        bcc     TRX             ; above the seats: blank
        cmp     BSPCNT
        bcs     TRX             ; nobody there
        sta     BSIDX
        lda     #' '
        jsr     FNCHR
        lda     #' '
        jsr     FNCHR
        ldx     BSIDX
        jsr     PNAME8          ; YOU, or the name, eight columns
        lda     #3
        jsr     FNSPC
        ldx     BSIDX
        jsr     PLRECP
        ldy     #PLSTAT         ; LBSTAT and PLSTAT are both offset 9
        lda     (FNPTRL),y
        ldx     BSCLASS
        bne     TR4
        cmp     #PSREADY        ; the lobby: ready or not
        bne     TRX
        ldx     #(TRDY)&$FF
        ldy     #(TRDY)>>8
        bne     TR5             ; always
TR4:    ldx     #(TRDY)&$FF     ; the wait: placing, or done
        ldy     #(TRDY)>>8
        cmp     #PSPLACE
        bne     TR5
        ldx     #(TPLC)&$FF
        ldy     #(TPLC)>>8
TR5:    jsr     FNSTRP
TRX:    jmp     FNENDR

; ---------------------------------------------------------------------------
; L2TEXT -- two seats' text rows inside the board's band: row 1, the enemy's
; name over the target board and YOU over yours; row 12, the server's prompt.
L2TEXT: txa
        jsr     FNROWA
        cpx     #RLABA
        bne     L2X1
        lda     #' '
        jsr     FNCHR
        lda     #1
        cmp     BSPCNT
        bcs     L2X9            ; nobody there
        tax
        jsr     GLMARK
        jsr     FNCHR
        ldx     #1
        jsr     PNAME8
        lda     #COWN-10-1
        jsr     FNSPC
        ldx     #0
        jsr     GLMARK
        jsr     FNCHR
        ldx     #(TYOU8)&$FF    ; YOU, and the rest of the row blank
        ldy     #(TYOU8)>>8
        jsr     FNSTRP
        jmp     FNENDR
L2X1:   jsr     GPRMPT
L2X9:   jmp     FNENDR

; ---------------------------------------------------------------------------
; The pieces of text the screens share.

; GSTAT -- the status row, in gold. The server's prompt is empty for the
; whole of play, deliberately, so in play the row is synthesised: whose turn,
; the last shot's result, and your clock. Where the server has something to
; say -- the lobby, the countdown -- its words win.
GSTAT:  lda     #CGOLD
        sta     BSINK
        lda     #RSTAT
        jsr     FNROWA
        lda     #' '
        jsr     FNCHR
        lda     BSCLASS
        bne     GS1
; The lobby: the countdown, or what FIRE does.
        lda     FNRPLY+GOPRMPT
        beq     GSL1
        jsr     GPRMPT
        jmp     GSEND
GSL1:   ldx     #(TREADY)&$FF
        ldy     #(TREADY)>>8
        lda     BSMYST
        cmp     #PSREADY
        bne     GSSTR
        ldx     #(TWAITP)&$FF
        ldy     #(TWAITP)>>8
GSSTR:  jsr     FNSTRP
GSEND:  jsr     FNENDR
        lda     #CWHITE
        sta     BSINK
        rts
GS1:    cmp     #CLPLACE
        bne     GS2
        ldx     #(TWAITS)&$FF
        ldy     #(TWAITS)>>8
        bne     GSSTR           ; always
GS2:    cmp     #CLOVER
        beq     GSOVR
; Play: TURN: <name>, then SHOT: <result>, then the clock.
        ldx     #(TTURN)&$FF
        ldy     #(TTURN)>>8
        jsr     FNSTRP
        ldx     BSACT
        cpx     BSPCNT
        bcs     GS3             ; nobody: the server is between turns
        jsr     PNAME8
        jmp     GS4
GS3:    lda     #NAMEMAX
        jsr     FNSPC
GS4:    lda     #2
        jsr     FNSPC
        ldx     #(TSHOT)&$FF
        ldy     #(TSHOT)>>8
        jsr     FNSTRP
        lda     BSSTAT
        sec
        sbc     #STMISS
        bcc     GS5             ; GAMESTART: no shot yet
        cmp     #3
        bcs     GS5
        tax
        lda     TRESL,x
        ldy     TRESH,x
        tax
        jsr     FNSTRP
        jmp     GS6
GS5:    lda     #4
        jsr     FNSPC
; The clock, at CCLOCK: the game bank ticks these three cells.
GS6:    lda     #CCLOCK-1-6-NAMEMAX-2-6-4
        jsr     FNSPC
        lda     BSACT
        bne     GSEND           ; only your own clock shows
        lda     BSCLK
        jsr     DEC3
        jmp     GSEND
GSOVR:  ldx     BSACT
        bne     GSOV1
        ldx     #(TWIN)&$FF
        ldy     #(TWIN)>>8
        jmp     GSSTR
GSOV1:  cpx     BSPCNT
        bcs     GSOV2
        jsr     PNAMET
        ldx     #(TWINS)&$FF
        ldy     #(TWINS)>>8
        jmp     GSSTR
GSOV2:  ldx     #(TOVER)&$FF
        ldy     #(TOVER)>>8
        jmp     GSSTR

TRESL:  DB      (TMISS)&$FF, (THIT)&$FF, (TSUNK)&$FF
TRESH:  DB      (TMISS)>>8, (THIT)>>8, (TSUNK)>>8

; GFOOT -- the keys, or at game over and in the quadrants the server's
; prompt if it has one, on row 13.
GFOOT:  lda     #RFOOT
        jsr     FNROWA
        lda     #' '
        jsr     FNCHR
        lda     BSCLASS
        cmp     #CLOVER
        bne     GF0
        lda     FNRPLY+GOPRMPT
        beq     GF0
        lda     BSMODE
        beq     GF0             ; two seats have a prompt row of their own
        jsr     GPRMPT
        jmp     FNENDR
GF0:    ldx     BSCLASS
        lda     TFOOTL,x
        ldy     TFOOTH,x
        cpx     #CLPLAY
        bne     GF1
        ldx     BSLIVE
        bne     GF1
        lda     #(TFWAT)&$FF    ; out of it, or watching
        ldy     #(TFWAT)>>8
GF1:    tax
        jsr     FNSTRP
        jmp     FNENDR

TFOOTL: DB      (TFLOB)&$FF, (TFPLC)&$FF, (TFPLAY)&$FF, (TFPLC)&$FF
TFOOTH: DB      (TFLOB)>>8, (TFPLC)>>8, (TFPLAY)>>8, (TFPLC)>>8

; GFAIL -- the status row says the poll failed and where.
GFAIL:  lda     #CGOLD
        sta     BSINK
        lda     #RSTAT
        jsr     FNROWA
        ldx     #(TNETER)&$FF
        ldy     #(TNETER)>>8
        jsr     FNSTRP
        lda     BSSTEP
        clc
        adc     #'0'
        jsr     FNCHR
        lda     #' '
        jsr     FNCHR
        lda     BSERR
        jsr     DEC3
        jmp     GSEND

; PNAMET -- player X's name, as long as it is: no padding after it.
PNAMET: jsr     PLRECP
        ldy     #NAMEMAX
PNT1:   dey                     ; the last character that is not a space
        bmi     PNT9
        lda     (FNPTRL),y
        cmp     #' '+1
        bcc     PNT1
        iny
        tya
        tax
        jmp     FNRPLP
PNT9:   rts

; ---------------------------------------------------------------------------
TSEATS: DB      " AT THE TABLE",0
TRDY:   DB      "READY",0
TPLC:   DB      "PLACING",0
TTURN:  DB      "TURN: ",0
TSHOT:  DB      "SHOT: ",0
TMISS:  DB      "MISS",0
THIT:   DB      "HIT!",0
TSUNK:  DB      "SUNK",0
TREADY: DB      "PRESS FIRE WHEN YOU ARE READY",0
TWAITP: DB      "READY. WAITING FOR THE OTHERS",0
TWAITS: DB      "WAITING FOR THE OTHER FLEETS",0
TWIN:   DB      "YOU WIN!",0
TWINS:  DB      " WINS!",0
TOVER:  DB      "GAME OVER",0
TNETER: DB      " NET ERROR ",0
TFLOB:  DB      "FIRE READY  SELECT POLL  RESET MENU",0
TFPLC:  DB      "SELECT POLL  RESET MENU",0
TFPLAY: DB      "STICK AIMS  FIRE SHOOTS  RESET MENU",0
TFWAT:  DB      "WATCHING  RESET MENU",0

        INCLUDE "bslib.inc"
        INCLUDE "state.inc"
        INCLUDE "compose.inc"
        INCLUDE "sound.inc"
        INCLUDE "bsdisp36.inc"

        END
