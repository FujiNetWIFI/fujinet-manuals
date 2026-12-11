; hello36.asm -- first contact on the 36-column kernel: the adapter's SSID, IP
; address and firmware version, fourteen rows of thirty-six columns, a colour
; per row, the selection bar, and a band the console moves every frame.
;
; One 2K bank and the fixed half, like every program here; the cartridge
; writes the kernel's code and serves it as banks $10-$1D while it runs.

        CPU     6502
        INCLUDE "vcs.inc"

; ---------------- zero page ----------------
K36PAR  EQU     $81             ; the kernel's frame parity, 0 or 4
SAVSP   EQU     $82             ; S, while the kernel owns it
FRMPH   EQU     $84             ; 1 while a blank frame runs out
APERR   EQU     $8C             ; what went wrong, if anything
KVOFF   EQU     $8D             ; SHOWKV's reply offset
BANDP1  EQU     $90             ; the band's playfield: the kernel reads
BANDP2  EQU     $91             ;   these two bytes every frame
BANDN   EQU     $92             ; frames since the band last moved

        INCLUDE "fujinet.inc"
        INCLUDE "devdefs.inc"

AC_SSID EQU     0               ; GET_ADAPTERCONFIG_EXTENDED, as fujitest.asm
AC_VER  EQU     125
AC_SIP  EQU     140

BANDROW EQU     12              ; the band's row
BANDCOL EQU     $C6             ; green, under a black playfield mask

        ORG     $1000

; ---------------- cold start ----------------
START:  ldx     #$FF
        txs
        lda     #0
CLRLP:  sta     $00,x           ; $00-$7F is the TIA, $80-$FF is RAM
        dex
        bne     CLRLP
        sta     $00
        lda     #2
        sta     VBLANK
        jsr     DINIT
        jsr     FNCHK           ; the tail's cold stub has opened the gate
        beq     GOTCART
NOCART: jsr     NEWFRM          ; nothing to draw with: blank frames, in sync
NOC1:   jsr     FNFCHK
        jmp     NOC1

GOTCART:
        jsr     NEWFRM          ; the frame clock, from here on
        lda     #$FF            ; the band starts closed: all mask
        sta     BANDP1
        sta     BANDP2
        lda     #BANDROW
        ldx     #BANDP1
        ldy     #BANDCOL
        jsr     K36ON           ; waits for the cartridge to write the kernel
        lda     #13
        ldx     #$42            ; the last row on red
        jsr     K36BG

; ---------------- the rows ----------------
        ldx     #0
ROWLP:  lda     ROWTAB,x        ; row, colour, string
        bmi     ROWEND
        pha
        lda     ROWTAB+2,x
        sta     FNPTRL
        lda     ROWTAB+3,x
        sta     FNPTRH
        lda     ROWTAB+1,x
        stx     APERR           ; borrowed: the table index
        tax
        pla
        jsr     K36STR
        lda     APERR
        clc
        adc     #4
        tax
        bne     ROWLP
ROWEND:

; ---------------- the transaction, with frames ----------------
        lda     #0
        sta     APERR
        lda     #FNDEVF
        sta     FNDEV
        lda     #FNCADPX
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        jsr     K36GO
        sta     APERR
        bne     FAILED
        jsr     FNACK
        sta     APERR
        bne     FAILED

        lda     #(TSSID)&$FF
        sta     FNPTRL
        lda     #(TSSID)>>8
        sta     FNPTRH
        lda     #2
        ldx     #AC_SSID
        jsr     SHOWKV
        lda     #(TIP)&$FF
        sta     FNPTRL
        lda     #(TIP)>>8
        sta     FNPTRH
        lda     #3
        ldx     #AC_SIP
        jsr     SHOWKV
        lda     #(TVER)&$FF
        sta     FNPTRL
        lda     #(TVER)>>8
        sta     FNPTRH
        lda     #4
        ldx     #AC_VER
        jsr     SHOWKV
        jmp     DLRUN           ; inside the frame NEWFRM started

FAILED: lda     #2
        sta     FNRSEL+FH_TROW
        ldx     #0
FAIL1:  lda     TFAIL,x
        beq     FAIL2
        sta     FNRSEL+FH_TCHR
        inx
        bne     FAIL1
FAIL2:  lda     APERR
        jsr     FNHEX
        lda     #$46            ; in red
        jsr     K36END
        jmp     DLRUN

; SHOWKV -- row A: the label at FNPTRL/H, then up to 26 bytes of the reply
; from offset X, stopping at a NUL. Cartridge to cartridge, a byte at a time.
SHOWKV: sta     FNRSEL+FH_TROW
        stx     KVOFF
        ldy     #0
SKV1:   lda     (FNPTRL),y
        beq     SKV2
        sta     FNRSEL+FH_TCHR
        iny
        bne     SKV1
SKV2:   ldx     KVOFF
        ldy     #26
SKV3:   lda     FNRPLY,x
        beq     SKV4
        sta     FNRSEL+FH_TCHR
        inx
        dey
        bne     SKV3
SKV4:   lda     #$9E            ; light blue
        jmp     K36END

; ---------------- APPVBL: the band ----------------
; Every fourth frame the black mask opens one more playfield bit from each
; side -- PF1 from bit 7 down, then PF2 from bit 0 up, as the mirrored
; playfield lies -- and half a second after it is open it closes again. The
; kernel reads BANDP1/BANDP2 every frame: the cartridge rewrites no code.
APPVBL: inc     BANDN
        lda     BANDN
        and     #3
        bne     APV9
        lda     BANDP2
        beq     APV2            ; fully open: hold, then close
        lda     BANDP1
        beq     APV1
        lsr     BANDP1
        rts
APV1:   asl     BANDP2
        rts
APV2:   lda     BANDN
        cmp     #$80
        bcc     APV9
        lda     #$FF
        sta     BANDP1
        sta     BANDP2
        lda     #0
        sta     BANDN
APV9:   rts

; ---------------- strings ----------------
; row, colour, string; row $FF ends the table.
ROWTAB: DB      0,$0E
        DW      TTITLE
        DB      6,$1E
        DW      TUPPER
        DB      7,$CE
        DW      TLOWER
        DB      8,$4E
        DW      TSUITS
        DB      9,$0E
        DW      TBAR
        DB      11,$0E
        DW      TBNDL
        DB      13,$0E
        DW      TFOOT
        DB      $FF

TTITLE: DB      "FUJINET VIDEO COMPUTER SYSTEM",0
TUPPER: DB      "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",0
TLOWER: DB      "abcdefghijklmnopqrstuvwxyz.,:;!?()+-",0
TSUITS: DB      "Hearts ",K36HRT," Diamonds ",K36DIA," Clubs ",K36CLB," Spades ",K36SPD,0
TBAR:   DB      ">the bar: the lowest > in column 0",0
TBNDL:  DB      "the band below: PF1 and PF2 from RAM",0
TFOOT:  DB      "fourteen rows of thirty-six",0
TSSID:  DB      "SSID     ",0
TIP:    DB      "IP       ",0
TVER:   DB      "VERSION  ",0
TFAIL:  DB      "FAILED, ERROR ",0

        INCLUDE "fujilib.inc"
        INCLUDE "fujidisp36.inc"

; ---------------- the fixed tail ----------------
; Every bank sees these at the same address. The cold stub reselects bank 0,
; because a reset can find a kernel bank mapped; that is a control-page
; operation, so it opens the gate first.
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

; KGO -- select bank A and run it from $1000: the kernel's way in.
KGO:    tax
        sta     FNRSEL+FH_BANK,x
        jmp     $1000

        ORG     $1FFC
        DW      COLD            ; RESET
        DW      COLD            ; BRK

        END
