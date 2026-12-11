; bslobby.asm -- bank 0: the cold start and the table list.
;
; Bank 0 by construction: the cold stub in the fixed tail sends the console
; here, because it is the only bank whose number the stub can know before
; anything has run.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"

BSBANK  EQU     BANKLOB
BSHASUI EQU     0               ; it lists tables, not player records
BSHASED EQU     1               ; it writes the joined table's id into a
                                ;   cartridge path buffer
BSHASNET EQU    0               ; BANKNET fetches for it
BSHASCLS EQU    1
BSHASSTR EQU    1
BSHASRPL EQU    1
BSHASDEC EQU    0
BSHASHL EQU     1               ; the selection bar
BSHASTC EQU     0
BSHASBRD EQU    0
BSHASSML EQU    0
BSHASBIG EQU    0
BSHASHUL EQU    0

        INCLUDE "../build/tail.inc"

RLTITL  EQU     0
RLIST0  EQU     2               ; the tables: rows 2-9
RLHINT  EQU     13

        ORG     $1000

; ---------------------------------------------------------------------------
LENTRY: lda     BSENT
        cmp     #ENLOBBY
        bne     LCOLD
        jmp     LLIST

; ---------------------------------------------------------------------------
; The cold start proper. The stub in the tail does only what has to be done
; from an address every bank can see -- the arming pair and the bank switch --
; because the tail is 220 bytes and the shared transport and the frame engine
; want all but a handful of them.
;
; EVERY TIA REGISTER IS CLEARED, not just RAM: RESMP1's power-on state on
; real silicon is undefined, and set it locks a missile to its player -- an
; emulator starts it at zero and would never show the difference.
LCOLD:  sei
        cld
        ldx     #$FF
        txs
        lda     #0
LCL1:   sta     $00,x           ; $00-$7F is the TIA, $80-$FF is RAM
        dex
        bne     LCL1
        sta     $00
        lda     #2
        sta     VBLANK
; THE CARTRIDGE'S ACKSEQ SURVIVES A CONSOLE RESET and the RAM just cleared did
; not. FNENDR skips its wait for the cart to take a row while a transaction is
; out -- ACKSEQ != FNSEQ -- so a zeroed FNSEQ would read as one out forever,
; and every row this program composed would go unwaited.
        lda     FNACKS
        sta     FNSEQ

        jsr     FNCHK
        beq     LGOT
; No cartridge means no character generator either, so there is nothing to say
; it with. A red screen is the whole message.
        lda     #CRED
        sta     COLUBK
        lda     #0
        sta     VBLANK
LHALT:  jmp     LHALT

; THE CARTRIDGE'S PATH BUFFERS SURVIVE A CONSOLE RESET -- there is no reset
; line on this connector and the cart never sees the switch -- so a client
; that assumes they are empty comes back from a RESET with the last session's
; player name still in its URLs. Empty all four and leave a known one
; selected.
LGOT:   ldx     #FP_SEL3
LCL2:   txa
        sta     FNRSEL+FH_PATHO
        lda     #FP_RST
        sta     FNRSEL+FH_PATHO
        dex
        cpx     #FP_SEL0-1
        bne     LCL2

; The cartridge draws for the 36-column kernel from here on, and keeps it on
; across every bank switch, so this is the only bank that turns it on, lays
; the colours or loads the glyphs. A RESET comes back through here too;
; turning it on again keeps what it had, and the colours and glyphs are
; simply sent again.
        jsr     DINIT
        jsr     K36ON
        jsr     LPAGE
        jsr     LGLYPH
        lda     #$FF            ; LPAGE put every row's own colour back
        sta     BSHL
        sta     BSHLA
        lda     #CWHITE
        sta     BSINK
        jsr     FNCLS
        lda     #ENNAME
        sta     BSENT
        lda     #BANKNAM
        jmp     BSGOTO

; K36ON -- the cartridge renders for the 36-column kernel. No band.
;
; The first turn-on writes all fourteen banks of kernel code before the cart
; answers, and a kernel bank selected before then is open bus: the console
; would jump into nothing. So the wait does not stop at FNBLIT's 256 polls; it
; runs on, in blank frames, for a second and more.
K36ON:  lda     #1
        sta     FNRSEL+FH_BSL
        lda     #$FF
        sta     FNRSEL+FH_BSH
        lda     FNBGEN
        sta     BSGEN
        lda     #FB_K36
        sta     FNRSEL+FH_BGO
        ldx     #0
        ldy     #0
K36W1:  lda     FNBGEN
        cmp     BSGEN
        bne     K36W9
        jsr     FNFCHK          ; keeps X and Y
        dex
        bne     K36W1
        dey
        bne     K36W1
K36W9:  rts

; LPAGE -- every row's background: the sea, and a lighter strip for the
; status on row 0. They are the cartridge's from here on, and the selection
; bar is a row background moved by HLSYNC.
LPAGE:  lda     #0
        sta     BSIDX
LPG1:   ldx     BSIDX
        ldy     #CBG
        txa
        bne     LPG2
        ldy     #CSTATB
LPG2:   lda     #0
        jsr     FNBARG
        lda     #FB_K36BG
        jsr     FNBLIT
        inc     BSIDX
        lda     BSIDX
        cmp     #K36ROW
        bcc     LPG1
        lda     #0
        ldx     #K36BAR
        ldy     #CCURSOR
        jsr     FNBARG
        lda     #FB_K36BG
        jmp     FNBLIT

; LGLYPH -- hand the cartridge this client's board glyphs, from this bank.
; They are its until the kernel goes off, like the colours.
LGLYPH: lda     #(GLYTAB)&$FF
        sta     FNRSEL+FH_BSL
        lda     #(GLYTAB)>>8
        sta     FNRSEL+FH_BSH
        lda     #K36USER
        sta     FNRSEL+FH_BDL
        lda     #BANKLOB
        sta     FNRSEL+FH_BDH
        lda     #NGLYPH
        sta     FNRSEL+FH_BCNT
        lda     #FB_K36GLY
        jmp     FNBLIT

; ---------------------------------------------------------------------------
; ENLOBBY: back from a /tables fetch, with the listing in the window.
; THE ROWS SURVIVE A BANK SWITCH. Coming back here from a table without
; clearing would leave the game's rows showing under the list.
LLIST:  jsr     DFRUN           ; finish the frame the switch interrupted
        lda     #0
        sta     BSSEL
        lda     #CWHITE
        sta     BSINK
        jsr     FNCLS
        jsr     LDRAW
        jsr     LHLSET
        jmp     DLOOP

; ---------------------------------------------------------------------------
APPVBL: lda     BSILAT          ; drain the latch DFRAME filled in
        ldx     #0
        stx     BSILAT
        sta     BSINP
        and     #IN_RIGHT|IN_RST
        beq     LAV1
        lda     #ENTABLE        ; list again
        sta     BSENT
        jsr     LHLOFF
        lda     #BANKNET
        jmp     BSGOTO
LAV1:   lda     BSINP
        and     #IN_SEL
        beq     LAV2
        lda     #ENEDIT         ; change the name
        sta     BSENT
        jsr     LHLOFF
        lda     #BANKNAM
        jmp     BSGOTO
LAV2:   lda     BSCNT
        beq     LAVR            ; an empty server: nothing to choose
        lda     BSINP
        and     #IN_UP
        beq     LAV3
        lda     BSSEL
        beq     LAVR
        dec     BSSEL
        jmp     LHLSET
LAV3:   lda     BSINP
        and     #IN_DOWN
        beq     LAV4
        lda     BSSEL
        clc
        adc     #1
        cmp     BSCNT
        bcs     LAVR
        sta     BSSEL
        jmp     LHLSET
LAV4:   lda     BSINP
        and     #IN_FIRE
        beq     LAVR
        jmp     LJOIN
LAVR:   rts

; LHLSET -- the bar on the selected table, or on nothing.
LHLSET: lda     #$FF
        ldx     BSCNT
        beq     LHL1
        lda     BSSEL
        clc
        adc     #RLIST0
LHL1:   sta     BSHL
        jmp     HLSYNC

; LHLOFF -- take the bar off: row backgrounds are the cartridge's, and the
; next screen does not want this one's.
LHLOFF: lda     #$FF
        sta     BSHL
        jmp     HLSYNC

; ---------------------------------------------------------------------------
; LJOIN -- take the selected table's id into path buffer 0 and sit down.
;
; This is one of exactly two strings this client copies out of a reply, and it
; goes into the CARTRIDGE, not into console RAM: it has to survive every
; /state poll after it, and each poll repaints the window it came from.
;
; The field is fixed-width and space-padded, so it is pushed up to its NUL and
; never through it -- padding in the middle of a URL corrupts the request.
; Joining a table is not a call: retrieving the state for one IS the join,
; and that is the game bank's first poll.
LJOIN:  jsr     LHLOFF
        lda     #PBTABLE
        jsr     FNWSEL
        jsr     FNWRST
        jsr     LTBPTR          ; FNPTRL/H -> the record
        ldy     #TBID
        ldx     #9
LJ1:    lda     (FNPTRL),y
        beq     LJ2
        cmp     #' '
        beq     LJ2
        sta     FNRSEL+FH_PATHC
        iny
        dex
        bne     LJ1
LJ2:    lda     #ENGCOLD
        sta     BSENT
        lda     #BANKGAM
        jmp     BSGOTO

; LTBPTR -- FNPTRL/H points at table BSSEL's record; LTBPTR2 at table
; BSIDX's, for the row being drawn.
;
; The records start at offset ONE, after the count byte, and are 36 bytes
; apart -- so the eighth one is past 256 and this has to be a pointer.
LTBPTR: ldx     BSSEL
        jmp     LTB0
LTBPTR2: ldx    BSIDX
LTB0:   lda     #(FNRPLY+1)&$FF
        sta     FNPTRL
        lda     #(FNRPLY+1)>>8
        sta     FNPTRH
        cpx     #0
        beq     LTB2
LTB1:   lda     FNPTRL
        clc
        adc     #TBSTRID
        sta     FNPTRL
        bcc     LTB1A
        inc     FNPTRH
LTB1A:  dex
        bne     LTB1
LTB2:   rts

; ---------------------------------------------------------------------------
; LDRAW -- the whole lobby, once: the cursor is a row background after this,
; so moving it redraws nothing.
LDRAW:  lda     #RLTITL
        ldx     #(LSTITL)&$FF
        ldy     #(LSTITL)>>8
        jsr     FNSROW
        lda     BSCNT
        bne     LD1
; An empty list is a real answer, not a failure. Say so and offer the retry.
        lda     #RLIST0
        ldx     #(LSNONE)&$FF
        ldy     #(LSNONE)>>8
        jsr     FNSROW
        jmp     LDFOOT

; A row is the table's name, all twenty of it, and the seats the server
; pre-formats as the literal "cur / max".
LD1:    lda     #0
        sta     BSIDX
LD2:    lda     BSIDX
        cmp     BSCNT
        bcs     LDFOOT
        clc
        adc     #RLIST0
        jsr     FNROWA
        lda     #' '
        jsr     FNCHR
        jsr     LTBPTR2
        ldy     #TBNAME
        ldx     #20
        jsr     LDFLD
        lda     #2
        jsr     FNSPC
        jsr     LTBPTR2
        ldy     #TBPLYRS
        ldx     #5
        jsr     LDFLD
        jsr     FNENDR
        inc     BSIDX
        jmp     LD2

LDFOOT: lda     #RLHINT
        ldx     #(LSFOOT)&$FF
        ldy     #(LSFOOT)>>8
        jmp     FNSROW

; LDFLD -- X bytes of the record at FNPTRL/H from offset Y into the row,
; stopping at NUL and padding the rest. A frame-engine checkpoint a byte:
; eight rows of twenty-eight characters run well past the mark.
LDFLD:  lda     (FNPTRL),y
        beq     LDF2
        jsr     FNCHRK
        iny
        dex
        bne     LDFLD
        rts
LDF2:   lda     #' '
        jsr     FNCHRK
        dex
        bne     LDF2
        rts

LSTITL: DB      "BATTLESHIP: PICK A TABLE",0
LSNONE: DB      "NO TABLES. RIGHT LOOKS AGAIN",0
LSFOOT: DB      "FIRE JOINS  SELECT NAME  RIGHT LIST",0

        INCLUDE "bslib.inc"
        INCLUDE "state.inc"

; The board's glyphs, which LGLYPH hands to the cartridge. ONE copy, in this
; bank: the cartridge keeps them, so no other bank carries them.
        INCLUDE "../build/boardglyph.inc"
        IF      GLYEND-GLYTAB<>NGLYPH*K36GLEN
        FATAL   "boardglyph.inc is not NGLYPH glyphs"
        ENDIF

        INCLUDE "bsdisp36.inc"

        END
