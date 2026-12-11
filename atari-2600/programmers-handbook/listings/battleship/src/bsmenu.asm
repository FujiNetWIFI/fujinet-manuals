; bsmenu.asm -- bank 3: the in-game menu and the help screen.
;
; Reached by the RESET switch during a game. The 2600 has one button and four
; directions and no keypad; the stick aims and FIRE shoots, SELECT polls,
; and RESET is the only labelled button going spare. It is a SWITCH on this
; console, SWCHB bit 0, which the program reads: it restarts nothing, and what
; it means is the client's to choose. RESET again backs out of here, for the
; same reason a door opens both ways.
;
; LEAVE sends /leave and then a fresh /tables, so the seat is GIVEN UP rather
; than abandoned. An abandoned seat is held by the server until its clock runs
; out, and everyone else at the table waits for it.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKMNU
BSHASUI EQU     0               ; no player record is read here
BSHASED EQU     0
BSHASNET EQU    0               ; /leave is BANKNET's, like every request
BSHASCLS EQU    1
BSHASSTR EQU    1
BSHASRPL EQU    0
BSHASDEC EQU    0
BSHASHL EQU     1               ; the selection bar
BSHASTC EQU     0
BSHASBRD EQU    0
BSHASSML EQU    0
BSHASBIG EQU    0
BSHASHUL EQU    0

        INCLUDE "../build/tail.inc"

RMTITL  EQU     0
RMITEM0 EQU     4               ; the items: rows 4, 6 and 8
NMITEMS EQU     3
RMHELP0 EQU     2               ; the help: rows 2-12

MIRES   EQU     0               ; resume
MIHELP  EQU     1               ; how to play
MILEAVE EQU     2               ; leave the table

        ORG     $1000

; Entered from another bank's hook: finish that frame, then draw.
MENTRY: jsr     DFRUN
        lda     #0
        sta     BSSEL
        sta     BSMHELP
        sta     AUDV0           ; whatever cue was playing
        sta     SNDPTR
        jsr     MDRAW
        jmp     DLOOP

; MDRAW -- the whole menu, with the bar on the item. Moving the bar after this
; redraws nothing.
MDRAW:  lda     #CWHITE
        sta     BSINK
        jsr     FNCLS
        lda     #RMTITL
        ldx     #(MSTITL)&$FF
        ldy     #(MSTITL)>>8
        jsr     FNSROW
        lda     #0
        sta     BSIDX
MD1:    lda     BSIDX
        asl     a
        tax
        lda     MITEMS+0,x
        ldy     MITEMS+1,x
        tax
        lda     BSIDX
        asl     a
        clc
        adc     #RMITEM0
        jsr     FNSROW
        inc     BSIDX
        lda     BSIDX
        cmp     #NMITEMS
        bne     MD1
; MSEL -- the bar on item BSSEL.
MSEL:   lda     BSSEL
        asl     a
        clc
        adc     #RMITEM0
        sta     BSHL
        jmp     HLSYNC

; MHELP -- the help page, which any press closes.
MHELP:  lda     #$FF            ; no bar on the help
        sta     BSHL
        jsr     HLSYNC
        jsr     FNCLS
        lda     #RMTITL
        ldx     #(MSHELPT)&$FF
        ldy     #(MSHELPT)>>8
        jsr     FNSROW
        lda     #0
        sta     BSIDX
MHL1:   lda     BSIDX
        asl     a
        tax
        lda     MHELPL+0,x
        ldy     MHELPL+1,x
        tax
        lda     BSIDX
        clc
        adc     #RMHELP0
        jsr     FNSROW
        inc     BSIDX
        lda     BSIDX
        cmp     #NHELPL
        bne     MHL1
        rts

; ---------------------------------------------------------------------------
APPVBL: lda     BSILAT          ; drain the latch DFRAME filled in
        ldx     #0
        stx     BSILAT
        sta     BSINP
; The help screen swallows everything but a button, which closes it.
        lda     BSMHELP
        beq     MAV0
        lda     BSINP
        and     #IN_FIRE|IN_RST|IN_SEL
        beq     MAVR
        lda     #0
        sta     BSMHELP
        jmp     MDRAW
MAV0:   lda     BSINP
        and     #IN_UP
        beq     MAV1
        lda     BSSEL
        beq     MAVR
        dec     BSSEL
        jmp     MSEL
MAV1:   lda     BSINP
        and     #IN_DOWN
        beq     MAV2
        lda     BSSEL
        cmp     #NMITEMS-1
        bcs     MAVR
        inc     BSSEL
        jmp     MSEL
MAV2:   lda     BSINP
        and     #IN_RST         ; RESET again backs out, as it came in
        bne     MRESUME
        lda     BSINP
        and     #IN_FIRE
        beq     MAVR
        lda     BSSEL
        cmp     #MIHELP
        beq     MAHELP
        cmp     #MILEAVE
        beq     MLEAVE
; Resuming is a full recompose, because the menu has overwritten every row
; the game was using -- the rows are the cartridge's and survive a bank
; switch. The composer puts the last reply back, and the poll clock is left
; at zero so the first frame back fetches a fresh one.
MRESUME: jsr    MHLOFF
        lda     #ENRESUME
        sta     BSENT
        lda     #0
        sta     BSERR2          ; resuming is not a failed poll
        sta     BSPOLL
        lda     #BANKCMP
        jmp     BSGOTO
MAVR:   rts

MAHELP: lda     #1
        sta     BSMHELP
        jmp     MHELP

; Leaving is a request, and requests live in BANKNET. It sends /leave and goes
; on to the lobby whatever the server says: the seat is given up either way,
; and a client that refused to leave because the link hiccuped would be stuck.
MLEAVE: jsr     MHLOFF
        lda     #ENLEAVE
        sta     BSENT
        lda     #BANKNET
        jmp     BSGOTO

MHLOFF: lda     #$FF
        sta     BSHL
        jmp     HLSYNC

MSTITL: DB      "GAME MENU",0
MITEMS: DW      MSRES, MSHLP, MSLEAVE
MSRES:  DB      "RESUME",0
MSHLP:  DB      "HOW TO PLAY",0
MSLEAVE: DB     "LEAVE THE TABLE",0

; It exists for one sentence above all: A SHOT LANDS ON EVERY ENEMY AT ONCE.
; That is the rule this game does not share with the board game, and nothing
; on the play screen can teach it.
MSHELPT: DB     "HOW TO PLAY",0
NHELPL  EQU     11
MHELPL: DW      MH0, MH1, MH2, MH3, MH4, MH5, MH6, MH7, MH8, MH9, MH10
MH0:    DB      "PLACE FIVE SHIPS, THEN TAKE TURNS.",0
MH1:    DB      "ONE SHOT LANDS ON EVERY ENEMY AT",0
MH2:    DB      "ONCE. LAST FLEET AFLOAT WINS.",0
MH3:    DB      0
MH4:    DB      "STICK AIMS, FIRE SHOOTS.",0
MH5:    DB      "SELECT TURNS A SHIP, OR POLLS.",0
MH6:    DB      "RESET OPENS THIS MENU.",0
MH7:    DB      0
MH8:    DB      "BOX  YOUR SHIP     DOT  OPEN SEA",0
MH9:    DB      "SOLID  A HIT       CROSS  A MISS",0
MH10:   DB      "ANY BUTTON GOES BACK",0

        INCLUDE "bslib.inc"
        INCLUDE "state.inc"
        INCLUDE "bsdisp36.inc"

        END
