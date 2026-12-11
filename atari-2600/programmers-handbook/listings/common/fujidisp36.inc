; fujidisp36.inc -- the 36-column display: 14 rows of 36 characters, a colour
; per row, for the handbook's programs.
;
; The kernel is Omegamatrix's "36 Character Kernel (redux)" (AtariAge, 2021),
; used with his permission. Its glyphs are the immediate operands of unrolled
; code, so the CARTRIDGE writes that code from the text it is sent and serves
; it as banks K36BK0 up (fujinet-firmware pico/atari-2600/firmware/src/
; vcs_k36.c). This file is the console's half: the frame, the blanking, the
; players' set-up, and the jump in. It follows fujinet-config's
; atari-2600/src/fujidisp36.inc, without CONFIG's sound and screens.
;
; Every character is drawn on alternate frames, half of each row's pairs per
; frame, so K36PAR picks which frame's code runs and where the missiles go.
;
; A client defines, before it includes this file:
;   K36PAR, SAVSP, FRMPH   three zero-page cells (parity, saved S, frame phase)
;   APPVBL                 the per-frame hook, called while the screen is blank
;   KGO                    in its fixed tail: TAX / STA FNRSEL+FH_BANK,X /
;                          JMP $1000. It cannot live in the bank: the select
;                          changes the bank under the next fetch.
; and includes it LAST in the bank: it claims $17FD, where the kernel returns.

VBTIME  EQU     43              ; TIM64T from line 3 to the end of line 39
VBTMIN  EQU     9               ; its last stretch: the mark that ends a
                                ;   frame's work is this much short of it
BLKT    EQU     17              ; T1024T from the mark to a blank frame's end
OSL36   EQU     23              ; overscan lines after the kernel; 262 in all

K36P1X  EQU     64              ; his P1_POSITION
K36MX   EQU     143             ; his M0_POS; the odd frame's missiles are 4 on

; ---------------- K36ON: the cartridge renders for this kernel ----------------
; A = the band's row ($FF for none), X = the zero-page address of its PF1 byte
; (PF2 is the next), Y = its background colour. Waits, through blank frames,
; until the cartridge has written the kernel: until then bank K36BK0 is open
; bus. Call NEWFRM once first, so the frames have a clock.
K36ON:  sta     FNRSEL+FH_BSH
        stx     FNRSEL+FH_BDL
        sty     FNRSEL+FH_BCNT
        lda     #1
        sta     FNRSEL+FH_BSL
        lda     #FB_K36
        ; falls through

; ---------------- K36BLT: fire blit A, wait for it to land ----------------
; The arguments are already stored. There is one blit slot and no queue, so
; nothing fires again until BLITGEN moves. Keeps Y.
K36BLT: ldx     FNBGEN
        sta     FNRSEL+FH_BGO
K36BW:  jsr     FNFCHK
        cpx     FNBGEN
        beq     K36BW
        rts

; ---------------- K36BG: row A's background (or K36BAR's) = X ----------------
K36BG:  sta     FNRSEL+FH_BDL
        stx     FNRSEL+FH_BCNT
        lda     #FB_K36BG
        jmp     K36BLT

; ---------------- K36STR: the string at FNPTRL/H into row A, in colour X ----------------
; Up to 36 characters; the cartridge pads the row with spaces. Colour 0 keeps
; the row's colour. Waits for the row to land.
K36STR: sta     FNRSEL+FH_TROW
        ldy     #0
K36S1:  lda     (FNPTRL),y
        beq     K36S2
        sta     FNRSEL+FH_TCHR
        iny
        cpy     #K36COL
        bne     K36S1
K36S2:  txa
        ; falls through

; ---------------- K36END: render the composed row in colour A ----------------
; TEXTGEN's bit 7 flips when the row has landed: one row slot, no queue.
K36END: ldx     FNBTXG
        sta     FNRSEL+FH_TEND
K36EW:  jsr     FNFCHK
        txa
        eor     FNBTXG
        bpl     K36EW
        rts

; ---------------- K36GO: FNGO, with frames ----------------
; Commit SEQ = ACKSEQ + 1, then poll ACKSEQ through FNFCHK until it matches or
; about nine seconds pass, so the television keeps its sync. A = FNE*, as FNGO.
K36GO:  lda     FNACKS
        clc
        adc     #1
        bne     K36G1
        lda     #1              ; 0 is reserved as "never used"
K36G1:  sta     FNSEQ
        ldx     #FR_SEQ
        jsr     FNRW
        lda     #5
        sta     FNCNT
K36G2:  ldy     #0
K36G3:  ldx     #0
K36G4:  jsr     FNFCHK
        lda     FNACKS
        cmp     FNSEQ
        beq     K36G5
        dex
        bne     K36G4
        dey
        bne     K36G3
        dec     FNCNT
        bne     K36G2
        lda     #FNEWAIT
        rts
K36G5:  lda     FNERR
        rts

; ---------------- DINIT: the TIA set-up every frame shares ----------------
; Three close copies of each player, no vertical delay, and PF0 as a black
; border over the left edge, where the kernel's HMOVE on every line combs.
DINIT:  lda     #0
        sta     VDELP0
        sta     VDELP1
        sta     GRP0
        sta     GRP1
        sta     PF1
        sta     PF2
        sta     COLUPF
        sta     COLUBK
        lda     #$30
        sta     PF0
        lda     #$03
        sta     NUSIZ0
        sta     NUSIZ1
        lda     #$05            ; ball 1 clock, playfield in front, reflected
        sta     CTRLPF
        rts

; ---------------- KPOS: put object X (1 P1, 2 M0, 3 M1) at pixel A ----------------
; His Positioning. The divide loop must not cross a page, and the HMxx store
; must be the absolute,X form for its fifth cycle.
        IF      ((*+3)&$FF)>=$FC
        DS      4
        ENDIF
KPOS:   sec
        sta     WSYNC
KPOS1:  sbc     #15
        bcs     KPOS1
        IF      (KPOS1>>8)<>((KPOS1+3)>>8)
        FATAL   "KPOS's divide loop crosses a page"
        ENDIF
        eor     #7
        asl     a
        asl     a
        asl     a
        asl     a
        DB      $9D,HMP0,$00    ; sta HMP0,x, absolute
        sta     RESP0,x
        rts

; ---------------- NEWFRM: VSYNC, the blanking, and this frame's set-up ----------------
NEWFRM: sta     WSYNC
        lda     #2
        sta     VSYNC
        sta     WSYNC
        sta     WSYNC
        sta     WSYNC
        lda     #0
        sta     VSYNC
        lda     #2
        sta     VBLANK
        lda     #VBTIME-VBTMIN
        sta     TIM64T

; His VBLANK set-up: P1, then the missiles by parity, then the motions every
; kernel line's HMOVE applies. The carry KPOS leaves is part of his sum. X and
; Y are kept, because FNFCHK promises its callers that.
        txa
        pha
        tya
        pha
        lda     #K36P1X
        ldx     #1
        jsr     KPOS
        lda     K36PAR
        eor     #4
        and     #4
        sta     K36PAR
        adc     #K36MX-1
        tay
        inx
        jsr     KPOS            ; M0
        tya
        inx
        jsr     KPOS            ; M1
        sta     WSYNC
        sta     HMOVE
        lda     #$60            ; HMP0: LEFT74_14
        sta     HMP0
        lda     #$C0            ; HMM0, HMM1: LEFT74_4
        sta     HMM0
        sta     HMM1
        asl     a               ; HMP1: RIGHT_8
        sta     HMP1
        pla
        tay
        pla
        tax
        rts

; ---------------- FNFCHK: frames through long work ----------------
; Call it often from anything that can run past the mark. At the mark the
; frame turns blank and its end is timed; at the end, NEWFRM. Keeps X and Y.
FNFCHK: bit     TIMINT
        bpl     FNFC9
        lsr     FRMPH           ; the blank frame is over
        bcs     NEWFRM
        inc     FRMPH
        lda     #BLKT
        sta     T1024T
FNFC9:  rts

; ---------------- DLOOP: draw frames, forever ----------------
; APPVBL is the client's per-frame hook, called while the screen is still
; blanked. Work that runs past the mark makes a blank frame, not a long one.
DLOOP:  jsr     NEWFRM
        jsr     APPVBL
DLRUN:  bit     TIMINT
        bmi     DLBLK           ; the work ran past the mark
        lda     FRMPH
        beq     DLWT
DLBLK:  jsr     FNFCHK
        jmp     DLRUN
DLWT:   bit     TIMINT
        bpl     DLWT
        lda     #VBTMIN
        sta     TIM64T
DLVB:   bit     TIMINT
        bpl     DLVB
        sta     WSYNC
        lda     #0
        sta     VBLANK

; The picture. S is the kernel's: its PHA/PHP clear the missiles through it, and
; both frames' first push is ENAM1's. His demo starts the odd frame on ENAM0,
; which leaves M1 on for its first lines. The return address goes to SAVSP and
; nothing may JSR until DLBACK puts it back.
        sta     WSYNC
        tsx
        stx     SAVSP
        ldx     #ENAM1
        txs
        lda     #K36BK0
        ldy     K36PAR
        beq     DLK1
        lda     #K36BK0+K36NBK
DLK1:   jmp     KGO             ; the kernel comes back at $17FD

; ---------------- DLBACK: the bottom edge and the overscan ----------------
DLBACK: ldx     SAVSP
        txs
        sta     WSYNC
        lda     #0
        sta     COLUBK
        lda     #2
        sta     VBLANK
        ldx     #OSL36
OSLP:   sta     WSYNC
        dex
        bne     OSLP
        jmp     DLOOP

; The kernel's last bank selects this bank back from $17FA, so the next fetch
; is $17FD of this one.
        IF      * > K36BACK
        FATAL   "the bank runs into $17FD, where the kernel comes back"
        ENDIF
        ORG     K36BACK
        jmp     DLBACK
