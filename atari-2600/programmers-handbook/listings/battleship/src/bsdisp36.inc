; bsdisp36.inc -- the 36-column display: 14 rows of 36 characters.
;
; The kernel is Omegamatrix's "36 Character Kernel (redux)" (AtariAge, 2021),
; used with his permission. Its glyphs are the immediate operands of unrolled
; code, so the CARTRIDGE writes that code from the text rows it is sent and
; serves it as banks K36BK0 up (firmware vcs_k36.c). This file does what his
; bank 0 does -- the players' set-up -- and jumps in through KGO; the kernel
; comes back at $17FD, which this file claims, so it must be the bank's LAST
; include.
;
; Every character is drawn on alternate frames, half of each row's pairs per
; frame, so K36PAR picks which frame's code runs and where the missiles go.
;
; A FORK of Fujitzee's fzdisp36.inc, itself 5 Card Stud's cdisp36.inc, itself
; a fork of fujinet-config's fujidisp36.inc (CONFIG #420). CONFIG runs frames
; forever from DLOOP; this client draws ONE frame at a time from DFRAME,
; because the bank that polls keeps the picture up by calling it while it
; waits (net.inc's NFRAME). So the frame ends in the tail's NEWFRM and
; returns, and the players are positioned in the stretch the mark keeps
; before the picture rather than in NEWFRM, which is in the fixed tail and
; has no room for them. The line count is CONFIG's: the picture starts on
; line 40 of 262.
;
; And Fujitzee's INPUT LATCH: DFRAME scans the stick in every bank, so a
; press made while a bank that does not act on input is mapped -- the
; network bank, the composer -- is still there when one that does comes back.
;
; Wants from the bank: APPVBL. From the tail: KGO, NEWFRM, FNFCHK. From
; bslib.inc: INREPT.

K36P1X  EQU     64              ; his P1_POSITION
K36MX   EQU     143             ; his M0_POS; the odd frame's missiles are 4 on
OSL36   EQU     23              ; overscan lines after the kernel; 262 in all

        IF      BSBANK=BANKLOB
; ---------------- DINIT: the TIA set-up every frame shares ----------------
; Three close copies of each player, no vertical delay, and PF0 as a black
; border down both edges -- over the left one, where the kernel's HMOVE on
; every line combs. Once, at the cold start: nothing else touches these.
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
        ENDIF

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

; ---------------- DLOOP: draw frames, forever ----------------
DLOOP:  jsr     DFRAME
        jmp     DLOOP

; ---------------- DFRAME: draw ONE frame, then return ----------------
; Returns in the next frame's blanking, with NEWFRM's clock running to the
; mark: what the caller does before its next DFRAME is that frame's work.
;
; A JSR into this is safe despite the kernel owning S: the return address is
; pushed before SAVSP takes S, and nothing pushes again until DLBACK has put
; it back.
DFRAME: inc     BSFRAME
; THE INPUT SCAN IS HERE, NOT IN THE HOOK. DFRAME runs in every bank that
; draws -- including the network bank, which calls it once per wait while a
; transaction is in flight, and the composer, which calls it while it fills
; the rows in. Scanning in the hooks instead left input dead for up to
; twenty-four frames after every poll. Newly-pressed bits are OR'd into a
; latch, and whichever hook cares drains it.
        jsr     INREPT
        ora     BSILAT
        sta     BSILAT
        jsr     APPVBL

; ---------------- DFRUN: finish this frame, without the hook ----------------
; Where a bank entered from another bank's hook carries on, so the frame the
; switch interrupted is still 262 lines. A bank entered between frames may
; call it too: it draws the frame with no hook, which loses nothing.

; Done by the mark? Then wait it out and draw. Not done -- or a blank frame is
; still running out -- then FNFCHK carries the frames on blank until the clock
; is fresh. TIMINT and never INTIM: past zero the timer free-runs and a polled
; INTIM walks over the one cycle it reads zero on.
DFRUN:  bit     TIMINT
        bmi     DFBLK           ; the work ran past the mark
        lda     FRMPH
        beq     DFWT
DFBLK:  jsr     FNFCHK
        jmp     DFRUN
DFWT:   bit     TIMINT
        bpl     DFWT
        lda     #VBTMIN
        sta     TIM64T

; His VBLANK set-up, in the 576 cycles the mark keeps: P1, then the missiles
; by parity, then the motions every kernel line's HMOVE applies. Four lines.
; The carry KPOS leaves is part of his sum.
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
DFWT2:  bit     TIMINT
        bpl     DFWT2
        sta     WSYNC
        lda     #0
        sta     VBLANK

; The picture. S is the kernel's: its PHA/PHP clear the missiles through it,
; and both frames' first push is ENAM1's. The return address goes to SAVSP and
; nothing may JSR until DLBACK puts it back.
        sta     WSYNC
        tsx
        stx     SAVSP
        ldx     #ENAM1
        txs
        lda     #K36BK0
        ldy     K36PAR
        beq     DFK1
        lda     #K36BK0+K36NBK
DFK1:   jmp     KGO             ; the kernel comes back at $17FD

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
        jmp     NEWFRM          ; its RTS is DFRAME's

; The kernel's last bank selects this bank back from $17FA, so the next fetch
; is $17FD of this one.
        IF      * > K36BACK
        FATAL   "the bank runs into $17FD, where the kernel comes back"
        ENDIF
        ORG     K36BACK
        jmp     DLBACK
