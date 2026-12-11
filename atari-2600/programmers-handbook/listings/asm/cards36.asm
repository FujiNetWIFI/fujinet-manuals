; cards36.asm -- client glyphs on the 36-column kernel: ten glyphs, handed to
; the cartridge in one blit, draw playing cards in the text rows.
;
; The glyphs are in this program's own ROM (cards.inc). FB_K36GL copies them
; into the cartridge's kernel font at codes $80-$89; after that a card is two
; characters in a row's text, like any other.

        CPU     6502
        INCLUDE "vcs.inc"

; ---------------- zero page ----------------
K36PAR  EQU     $81             ; the kernel's frame parity, 0 or 4
SAVSP   EQU     $82             ; S, while the kernel owns it
FRMPH   EQU     $84             ; 1 while a blank frame runs out
ROWIX   EQU     $8C             ; the row table's index

        INCLUDE "fujinet.inc"
        INCLUDE "devdefs.inc"

; The codes cards.inc fills, from K36USER up.
CBACK   EQU     $80
CTEN    EQU     $81
CJACK   EQU     $82
CQUEEN  EQU     $83
CKING   EQU     $84
CACE    EQU     $85
PSPADE  EQU     $86
PHEART  EQU     $87
PDIAM   EQU     $88
PCLUB   EQU     $89
NGLYPH  EQU     10

FELT    EQU     $C2             ; the card rows' background

        ORG     $1000

START:  ldx     #$FF
        txs
        lda     #0
CLRLP:  sta     $00,x
        dex
        bne     CLRLP
        sta     $00
        lda     #2
        sta     VBLANK
        jsr     DINIT
        jsr     FNCHK
        beq     GOTCART
NOCART: jsr     NEWFRM
NOC1:   jsr     FNFCHK
        jmp     NOC1

GOTCART:
        jsr     NEWFRM
        lda     #$FF            ; no band
        ldx     #0
        ldy     #0
        jsr     K36ON

; ---------------- the glyphs: one blit ----------------
; src is the table's address as the console sees it; below $1800 it is read
; from the bank in dst's high byte. dst's low byte is the first code.
        lda     #(CARDGLY)&$FF
        sta     FNRSEL+FH_BSL
        lda     #(CARDGLY)>>8
        sta     FNRSEL+FH_BSH
        lda     #CBACK
        sta     FNRSEL+FH_BDL
        lda     #0              ; bank 0
        sta     FNRSEL+FH_BDH
        lda     #NGLYPH
        sta     FNRSEL+FH_BCNT
        lda     #FB_K36GL
        jsr     K36BLT

; ---------------- the felt ----------------
        lda     #3
        ldx     #FELT
        jsr     K36BG
        lda     #6
        ldx     #FELT
        jsr     K36BG
        lda     #9
        ldx     #FELT
        jsr     K36BG

; ---------------- the rows ----------------
        ldx     #0
ROWLP:  lda     ROWTAB,x
        bmi     ROWEND
        pha
        lda     ROWTAB+2,x
        sta     FNPTRL
        lda     ROWTAB+3,x
        sta     FNPTRH
        lda     ROWTAB+1,x
        stx     ROWIX
        tax
        pla
        jsr     K36STR
        lda     ROWIX
        clc
        adc     #4
        tax
        bne     ROWLP
ROWEND: jmp     DLRUN

APPVBL: rts

; ---------------- the rows ----------------
; row, colour, string; row $FF ends it. A card is a face in an even column
; and a pip in the odd column after it.
ROWTAB: DB      0,$0E
        DW      TTITLE
        DB      2,$0E
        DW      TROYAL
        DB      3,$0E
        DW      TFLUSH
        DB      5,$0E
        DW      TACES
        DB      6,$0E
        DW      TFOUR
        DB      8,$0E
        DW      TBACKS
        DB      9,$0E
        DW      TFACED
        DB      11,$0E
        DW      TXOR
        DB      12,$0E
        DW      TUNLD
        DB      $FF

TTITLE: DB      "CARDS36: ten glyphs, one blit",0
TROYAL: DB      "a royal flush",0
TFLUSH: DB      "  ",CTEN,PSPADE,"  ",CJACK,PSPADE,"  ",CQUEEN,PSPADE,"  ",CKING,PSPADE,"  ",CACE,PSPADE,0
TACES:  DB      "the same faces, any suit",0
TFOUR:  DB      "  ",CACE,PHEART,"  ",CACE,PDIAM,"  ",CACE,PCLUB,"  ",CACE,PSPADE,0
TBACKS: DB      "a hole card, face down",0
TFACED: DB      "  ",CBACK," ","  ",CKING,PHEART,0
TXOR:   DB      "a pair draws the XOR of its columns",0
TUNLD:  DB      "codes not loaded draw ",$9F,0

        INCLUDE "cards.inc"
        IF      CARDEND-CARDGLY<>NGLYPH*K36GLEN
        FATAL   "cards.inc is not NGLYPH glyphs"
        ENDIF

        INCLUDE "fujilib.inc"
        INCLUDE "fujidisp36.inc"

; ---------------- the fixed tail ----------------
        ORG     FNTAIL
COLD:   sei
        cld
        lda     #FNAM1
        sta     FNRSEL+FH_ARM1
        lda     #FNAM2
        sta     FNRSEL+FH_ARM2
        lda     #0
        sta     FNRSEL+FH_BANK
        jmp     START

KGO:    tax
        sta     FNRSEL+FH_BANK,x
        jmp     $1000

        ORG     $1FFC
        DW      COLD
        DW      COLD

        END
