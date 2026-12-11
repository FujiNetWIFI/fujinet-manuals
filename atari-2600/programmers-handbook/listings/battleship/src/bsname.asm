; bsname.asm -- bank 4: the shared username, and the keyboard that types one.
;
; THE NAME NEVER LANDS IN CONSOLE RAM. It goes from the appkey reply straight
; into a cartridge path buffer, and from there into every URL; the keyboard
; edits a scratch buffer in place and the blit port shows it back. 128 bytes
; of RAM, of which the stack owns the top, cannot spare nine for a string the
; cartridge is already holding.
;
; The slot is the FujiNet lobby's own -- creator 1, app 1, key 0 -- which is
; the same one every game in the family reads. That is the whole point of it:
; type your name once, anywhere, and every client knows it.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"
        INCLUDE "../build/tail.inc"
BSBANK  EQU     BANKNAM
BSHASUI EQU     0
BSHASED EQU     1
BSHASNET EQU    0               ; appkeys are FUJI device calls, not N:
BSHASCLS EQU    1
BSHASSTR EQU    1
BSHASRPL EQU    0
BSHASDEC EQU    0
BSHASHL EQU     1               ; a bar left by the table list comes off
BSHASTC EQU     0
BSHASBRD EQU    0
BSHASSML EQU    0
BSHASBIG EQU    0
BSHASHUL EQU    0

NAMEMIN EQU     2               ; C's get_username(): 2 to 8 characters

; The keyboard is the lobby's and CONFIG's: THE CURSOR POSITION IS THE
; CHARACTER. Thirty-two columns by three rows is 96 cells and ASCII 32..127 is
; 96 characters, so the grid is exactly full with no shift key and no paging:
;
;       ch = 32 + row*32 + col,  and cell 95 ($7F) is the backspace.
;
; Colour is per row on this display, so the cursor cannot be a highlighted
; cell. Its column is shown by a '^' on the row beneath its own, which is why
; the grid is double-spaced. SELECT opens ACCEPT / CANCEL / CLEAR over it, with
; '>' on the selection for the cartridge's own bar.
;
; THE STRING BEING TYPED LIVES IN THE CARTRIDGE, in PBEDIT, the edit scratch,
; and this bank never holds more than the cursor. ACCEPT commits the scratch
; into PBNAME; CANCEL leaves PBNAME as it was, because it was never touched.
; The value row is painted by FB_PATH, since the page the characters go
; through is write-only.
EDROWT  EQU     0               ; title
EDROWV  EQU     1               ; the name so far
EDROWL  EQU     2               ; "LEN n/8"
EDROW0  EQU     4               ; grid row r is EDROW0 + r*2, its caret below
EDGROWS EQU     3
EDGCOLS EQU     32
EDCOL0  EQU     2               ; the grid's first column: 32 of 36, centred
EDROWH  EQU     K36ROW-1        ; the keys
EDDEL   EQU     $7F             ; the last cell: backspace
EDMROW  EQU     5               ; the menu's title row; its items follow
EDMITEMS EQU    3

        ORG     $1000

MENTRY: jsr     DFRUN           ; finish the frame in hand
        lda     #CWHITE
        sta     BSINK
        lda     #0
        sta     EDCOL
        sta     EDROW
        sta     EDMENU
        sta     EDBEEP
        lda     #$FF            ; whatever bar the last screen left comes off
        sta     BSHL
        jsr     HLSYNC
        lda     BSENT
        cmp     #ENEDIT
        beq     NMSEED

; Ask the cartridge's adapter for the shared username.
        jsr     AKREAD
        bne     NMNEW           ; no appkey, or an empty one: type it
        jmp     NMDONE
NMNEW:  lda     #0
        sta     BSNLEN          ; no name: CANCEL has nowhere to go
        sta     EDLEN
        lda     #PBEDIT
        jsr     FNWSEL
        jsr     FNWRST
        jmp     NMKEYS

; From the table list, to change it: the scratch starts as the name.
NMSEED: lda     #PBNAME
        jsr     FNWSEL
        lda     #FP_SEED
        sta     FNRSEL+FH_PATHO
        lda     #PBEDIT
        jsr     FNWSEL
        lda     BSNLEN
        sta     EDLEN
NMKEYS: jsr     EDDRAW
        jmp     DLOOP

; ---------------------------------------------------------------------------
APPVBL: lda     EDBEEP
        beq     NAV0
        dec     EDBEEP
        bne     NAV0
        lda     #0
        sta     AUDV0
; Drain the latch DFRAME filled in.
NAV0:   lda     BSILAT
        ldx     #0
        stx     BSILAT
        sta     BSINP
        lda     EDMENU
        beq     NAV1
        jmp     EMKEY

NAV1:   lda     BSINP
        and     #IN_RIGHT
        beq     NAV2
        lda     EDCOL
        cmp     #EDGCOLS-1
        bcs     NAV9
        inc     EDCOL
        jmp     EDCARE

NAV2:   lda     BSINP
        and     #IN_LEFT
        beq     NAV3
        lda     EDCOL
        beq     NAV9
        dec     EDCOL
        jmp     EDCARE

NAV3:   lda     BSINP
        and     #IN_DOWN
        beq     NAV4
        lda     EDROW
        cmp     #EDGROWS-1
        bcs     NAV9
        jsr     EDCCLR          ; blank the caret row being left
        inc     EDROW
        jmp     EDCARE

NAV4:   lda     BSINP
        and     #IN_UP
        beq     NAV5
        lda     EDROW
        beq     NAV9
        jsr     EDCCLR
        dec     EDROW
        jmp     EDCARE

NAV5:   lda     BSINP
        and     #IN_SEL
        beq     NAV6
        lda     #1              ; ACCEPT / CANCEL / CLEAR
        sta     EDMENU
        lda     #0
        sta     BSSEL
        jmp     EMDRAW

NAV6:   lda     BSINP
        and     #IN_FIRE
        beq     NAV9
        jmp     EDTYPE
NAV9:   rts

; ---------------------------------------------------------------------------
; EDCH -- the character under the cursor, in A.
EDCH:   lda     EDROW
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a               ; row * 32 -- at most 64
        clc
        adc     EDCOL
        adc     #32
        rts

; EDTYPE -- FIRE. Append the character, or back one up. A character a URL
; cannot carry is refused -- the name goes into every request as it stands --
; and so is one past NAMEMAX: a beep, rather than silently dropping it.
EDTYPE: jsr     EDCH
        cmp     #EDDEL
        beq     EDBS
        jsr     EDSAFE
        bcc     EDERR
        ldx     EDLEN
        cpx     #NAMEMAX
        bcs     EDERR
        sta     FNRSEL+FH_PATHC
        inc     EDLEN
        jmp     EDT8
EDBS:   lda     EDLEN
        beq     EDT9            ; already empty; bottoming out is ordinary
        dec     EDLEN
        lda     #FP_POPCH
        sta     FNRSEL+FH_PATHO
EDT8:   jsr     EDVAL
        jmp     EDLENR
EDT9:   rts

; EDERR -- the refusal: a low buzz for eight frames.
EDERR:  lda     #8
        sta     AUDC0
        lda     #28
        sta     AUDF0
        lda     #8
        sta     AUDV0
        sta     EDBEEP
        rts

; EDSAFE -- C set if A may go into a URL as it is: A-Z a-z 0-9 - . _ ~.
EDSAFE: cmp     #'-'
        beq     EDSY
        cmp     #'.'
        beq     EDSY
        cmp     #'_'
        beq     EDSY
        cmp     #'~'
        beq     EDSY
        cmp     #'0'
        bcc     EDSN
        cmp     #'9'+1
        bcc     EDSY
        cmp     #'A'
        bcc     EDSN
        cmp     #'Z'+1
        bcc     EDSY
        cmp     #'a'
        bcc     EDSN
        cmp     #'z'+1
        bcc     EDSY
EDSN:   clc
        rts
EDSY:   sec
        rts

; ---------------------------------------------------------------------------
; EDVAL -- the name row, from the cartridge's own buffer. FB_PATH keeps the
; row's colour, which EDDRAW's FNCLS gave it.
EDVAL:  lda     #0
        ldx     #EDROWV
        ldy     #K36COL
        jsr     FNBARG
        lda     #FB_PATH
        jmp     FNBLIT

; EDLENR -- "LEN n/8", so a full name says why it stopped taking characters.
EDLENR: lda     #EDROWL
        ldx     #(NSLEN)&$FF
        ldy     #(NSLEN)>>8
        jsr     FNROWA
        jsr     FNSTRP
        lda     EDLEN
        ora     #'0'
        jsr     FNCHR
        lda     #'/'
        jsr     FNCHR
        lda     #'0'+NAMEMAX
        jsr     FNCHR
        jmp     FNENDR

; EDGRID -- the grid rows. Drawn once; the cursor never changes them.
EDGRID: lda     #0
        sta     BSIDX           ; the grid row
EDG1:   asl     a
        clc
        adc     #EDROW0
        jsr     FNROWA
        lda     #EDCOL0
        jsr     FNSPC
        lda     BSIDX
        asl     a
        asl     a
        asl     a
        asl     a
        asl     a
        adc     #32             ; the row's first character
        tax
        ldy     #EDGCOLS
EDG2:   txa
        cmp     #EDDEL
        bne     EDG3
        lda     #'<'            ; the backspace cell, drawn as what it does
EDG3:   jsr     FNCHRK
        inx
        dey
        bne     EDG2
        jsr     FNENDR
        inc     BSIDX
        lda     BSIDX
        cmp     #EDGROWS
        bcc     EDG1
        rts

; EDCARE -- the caret under the cursor's column. EDCCLR -- blank the caret
; row the cursor is leaving.
EDCARE: jsr     EDCROW
        lda     EDCOL
        clc
        adc     #EDCOL0
        jsr     FNSPC
        lda     #'^'
        jsr     FNCHR
        jmp     FNENDR
EDCCLR: jsr     EDCROW
        jmp     FNENDR          ; an empty row composes as all spaces
EDCROW: lda     EDROW
        asl     a
        clc
        adc     #EDROW0+1
        jmp     FNROWA

; EDDRAW -- the whole keyboard.
EDDRAW: jsr     FNCLS
        lda     #EDROWT
        ldx     #(NSTITL)&$FF
        ldy     #(NSTITL)>>8
        jsr     FNSROW
        jsr     EDGRID
        jsr     EDCARE
        jsr     EDVAL
        jsr     EDLENR
        lda     #EDROWH
        ldx     #(NSHINT)&$FF
        ldy     #(NSHINT)>>8
        jmp     FNSROW

; ---------------------------------------------------------------------------
; The menu, over the middle of the keyboard: a title and three items, with
; '>' on the selection for the cartridge's bar. LEFT or SELECT again closes
; it.
EMKEY:  lda     BSINP
        and     #IN_UP
        beq     EMK1
        lda     BSSEL
        beq     EMK9
        dec     BSSEL
        jmp     EMDRAW
EMK1:   lda     BSINP
        and     #IN_DOWN
        beq     EMK2
        lda     BSSEL
        cmp     #EDMITEMS-1
        bcs     EMK9
        inc     BSSEL
        jmp     EMDRAW
EMK2:   lda     BSINP
        and     #IN_SEL|IN_LEFT
        bne     EMCLOSE
        lda     BSINP
        and     #IN_FIRE
        beq     EMK9
        lda     BSSEL
        beq     EMOK
        cmp     #1
        beq     EMNO
; CLEAR: empty the scratch, and back to the keyboard.
        lda     #FP_RST
        sta     FNRSEL+FH_PATHO
        lda     #0
        sta     EDLEN
EMCLOSE: lda    #0
        sta     EDMENU
        jmp     EDDRAW
EMK9:   rts

; ACCEPT, but only a name C's get_username() would take: two to eight
; characters. Anything else beeps and stays.
EMOK:   lda     EDLEN
        cmp     #NAMEMIN
        bcc     EMERR
        lda     #PBNAME         ; the scratch becomes the name
        jsr     FNWSEL
        lda     #FP_COMMIT
        sta     FNRSEL+FH_PATHO
        lda     EDLEN
        sta     BSNLEN
        jsr     AKWRITE         ; best effort: the table works without it
        jmp     NMDONE
; CANCEL: the name was never touched. With no name yet there is nothing to go
; back to, so it beeps. The table list is still in the reply window: nothing
; has asked the adapter anything since.
EMNO:   lda     BSNLEN
        beq     EMERR
        lda     #ENLOBBY
        sta     BSENT
        lda     #BANKLOB
        jmp     BSGOTO
EMERR:  jmp     EDERR

EMDRAW: lda     #EDMROW
        ldx     #(NSMENU)&$FF
        ldy     #(NSMENU)>>8
        jsr     FNSROW
        lda     #0
        sta     BSIDX
EMD1:   lda     BSIDX
        clc
        adc     #EDMROW+1
        jsr     FNROWA
        lda     BSIDX
        cmp     BSSEL
        bne     EMD2
        lda     #'>'            ; the cartridge's bar, in column 0
        bne     EMD3            ; always
EMD2:   lda     #' '
EMD3:   jsr     FNCHR
        ldx     BSIDX
        lda     NSITEML,x
        ldy     NSITEMH,x
        tax
        jsr     FNSTRP
        jsr     FNENDR
        inc     BSIDX
        lda     BSIDX
        cmp     #EDMITEMS
        bne     EMD1
        lda     #EDMROW+EDMITEMS+1
        jsr     FNROWA          ; and a blank row under it
        jmp     FNENDR

; ---------------------------------------------------------------------------
; Where the name goes once there is one: the table list.
NMDONE: lda     #ENTABLE
        sta     BSENT
        lda     #BANKNET
        jmp     BSGOTO

; ---------------------------------------------------------------------------
; FNGO -- commit and wait. Returns A = FNE* (0 = the transaction completed).
; NOT in the fixed tail any more: the frame engine took its room, and this
; bank is the only caller. The frames go on, blank, while it spins: without
; that, an appkey call sent no VSYNC for as long as it took.
;
; THE RULE EVERY PORT IN THIS FAMILY LEARNED THE HARD WAY: the next sequence
; number comes from the CART'S OWN persisted ACKSEQ + 1, never from a counter
; in RAM. A console RESET restarts this client and re-zeroes its variables but
; does NOT reset the cartridge -- there is no reset line on the connector at
; all, and the RESET switch is a bit in a RIOT register the cart never sees.
; A program-local counter would restart at 1, collide with a sequence already
; answered, and every later transaction would be dropped in silence.
FNGO:   lda     FNACKS
        clc
        adc     #1
        bne     FNGO1
        lda     #1              ; 0 is reserved as "never used"
FNGO1:  sta     FNSEQ
        ldx     #FR_SEQ
        jsr     FNRW            ; launching it is this single commit
        lda     FNTMO
        sta     FNCNT
FNGO2:  ldy     #0
FNGO3:  ldx     #0
        ; ACKSEQ is published LAST, after the reply, its length and the error
        ; code are all in place, so a match means everything behind it is
        ; already readable.
FNGO4:  jsr     FNFCHK          ; the frames go on, blank, while this spins
        lda     FNACKS
        cmp     FNSEQ
        beq     FNGO5
        dex
        bne     FNGO4
        dey
        bne     FNGO3
        dec     FNCNT
        bne     FNGO2
        lda     #FNEWAIT
        rts
FNGO5:  lda     FNERR
        rts

; AKOPEN -- OPEN_APPKEY with mode A. Returns 0 if the adapter took it.
;
; The payload is a SIX-BYTE PACKED STRUCT and not four parameters:
; AppKeyMixin::appkey_open() does one transaction_get() of sizeof(appkey),
; which is creator as a u16, then app, key, mode and a RESERVED byte. Leave
; that last one off and transaction_get() waits for a byte that never
; arrives -- it reads back as a timeout rather than as a protocol error, which
; is the trap the Intellivision port documents by name.
;
; It also fails outright when the adapter has no SD card, which is not a
; client bug and is why the keyboard is the fallback rather than an error.
AKOPEN: pha                     ; the mode...
        txa
        pha                     ; ...and the key
        lda     #FNDEVF
        sta     FNDEV
        lda     #FCAKOPN
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        lda     #(AKCREAT)&$FF
        sta     FNTX
        lda     #(AKCREAT)>>8
        sta     FNTX
        lda     #AKAPP
        sta     FNTX
        pla
        sta     FNTX            ; the key
        pla
        sta     FNTX            ; the mode
        lda     #0
        sta     FNTX            ; reserved, and not optional
        jsr     FNGO
        bne     AKOX
        jmp     FNACK
AKOX:   rts

; AKREAD -- the shared username into the name buffer. Z set if there was one.
AKREAD: lda     #AKMRD
        ldx     #AKKEY
        jsr     AKOPEN
        bne     AKBAD
        lda     #FNDEVF
        sta     FNDEV
        lda     #FCAKRD
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        jsr     FNGO
        bne     AKBAD
        jsr     FNACK
        bne     AKBAD
; The reply is a length word and then the value.
        lda     FNRPLY+0
        ora     FNRPLY+1
        beq     AKBAD           ; the slot is empty: type one
        lda     #PBNAME
        jsr     FNWSEL
        jsr     FNWRST
; A space is a '+', as the C client sends it: a raw one in the URL ends the
; request.
        ldx     #2
        ldy     #NAMEMAX
AKR1:   lda     FNRPLY,x
        beq     AKR3
        cmp     #' '
        bne     AKR2
        lda     #'+'
AKR2:   sta     FNRSEL+FH_PATHC
        inx
        dey
        bne     AKR1
AKR3:   dex                     ; the length, which a re-edit and AKWRITE want
        dex
        stx     BSNLEN
        txa
        beq     AKBAD           ; nothing before the NUL: type one
        lda     #0
        rts
AKBAD:  lda     #$FF
        rts

; AKWRITE -- keep what was typed. The name is streamed out of the cartridge's
; own buffer, so it never crosses the bus in either direction.
AKWRITE: lda   #AKMWR
        ldx     #AKKEY
        jsr     AKOPEN
        bne     AKWX
        lda     #FNDEVF
        sta     FNDEV
        lda     #FCAKWR
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        lda     BSNLEN
        sta     FNTX            ; the length word, little-endian
        lda     #0
        sta     FNTX
        lda     #PBNAME
        jsr     FNWSEL
        jsr     FNWRAW
        jsr     FNGO
AKWX:   rts


NSTITL: DB      "YOUR NAME",0
NSLEN:  DB      " LEN ",0
NSHINT: DB      "FIRE TYPES   SELECT: OK OR CANCEL",0
NSMENU: DB      "YOUR NAME:",0
NSITEML: DB     (NSOK)&$FF,(NSNO)&$FF,(NSCLR)&$FF
NSITEMH: DB     (NSOK)>>8,(NSNO)>>8,(NSCLR)>>8
NSOK:   DB      "ACCEPT",0
NSNO:   DB      "CANCEL",0
NSCLR:  DB      "CLEAR",0

        INCLUDE "bslib.inc"
        INCLUDE "bsdisp36.inc"

        END
