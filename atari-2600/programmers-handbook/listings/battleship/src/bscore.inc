; bscore.inc -- the contents of the fixed half.
;
; $1800-$1F1F is the cartridge's mailbox -- the old text planes, reply window, control
; page, TX page, status -- and the cartridge paints it. The client owns
; $1F20-$1FFB, which fuji_mailbox.h calls the fixed tail, plus the vectors.
;
; Everything here has to be at an address that does not move, for three
; different reasons:
;
;   * The store that switches bank is the LAST instruction fetched from the
;     old bank and the very next fetch comes from the new one, so the jump
;     after it cannot live in a bank.
;   * This console has no reset line to the cartridge. The RESET switch
;     restarts the 6507 with whatever bank was last selected still mapped, so
;     a cold stub living in bank 0 would simply not be there when it was
;     needed.
;   * The transport is the same ~140 bytes in every bank that talks, and a
;     bank is 2048 bytes. Here it is one copy all of them can reach.
;
; Included by bstail.asm, which becomes the real client's last 2K. The banks
; do NOT include it: they include build/tail.inc, which tools/mktail.py
; generates from the addresses this file actually assembled to, so there is no
; hand-kept address list to go stale.

; BSGOTO is not a label: bsdefs.inc gives it a fixed address and this ORG is
; what makes that true, so the two cannot drift apart. It must be FIRST in the
; tail, because it is the one address a bank has to know before build/tail.inc
; exists.
        ORG     BSGOTO

; ---------------------------------------------------------------------------
; BSGOTO -- select bank A and enter it at $1000.
;
; RESET THE STACK FIRST. A bank switch is a JUMP and nothing ever returns
; through one, so every switch abandons whatever return addresses were on the
; stack -- and the switches here are taken from inside APPVBL, which DFRAME
; reaches with a JSR. This client leaked two bytes per poll, a poll every ninety
; frames, and after thirty-five of them the stack had grown down out of its
; region and was overwriting the entry code, so a bank dispatched on the low
; byte of a return address.
;
; KGO is the same switch WITHOUT the reset: the display's way into the
; kernel's banks, with S already the kernel's (bsdisp36.inc).
;
; `sta FNRSEL+FH_BANK,x` is the documented-safe indexed form: the base low
; byte is $80 and a bank is below $20, so the index cannot carry and the dummy
; read STA abs,X always performs lands on the same address as the write.
        ldx     #$FF
        txs
KGO:    tax
        sta     FNRSEL+FH_BANK,x
        jmp     $1000
        IF      KGO<>BSGOTO+3
        FATAL   "KGO must be BSGOTO's tax"
        ENDIF

; ---------------------------------------------------------------------------
; The shared transport.
;
; TWO RULES ABOUT THE CONTROL PAGES, both enforced by tools/checkrom.py:
;
;   A register write is TWO stores on this console, not one:
;
;       lda #value
;       sta FNRSEL+reg          ; arm; this store's data is ignored
;       sta FNCMT               ; commit: register `reg` = value
;
;   And never a read-modify-write instruction on the control or TX pages.
;   INC/DEC/ASL/LSR/ROL/ROR absolute are three bus cycles at one address --
;   read, write old, write new -- and the cartridge's "last value before the
;   address changed" sampling has no defined answer in that burst. Only
;   STA/STX/STY, and never an indirect store anywhere.
FNRW:   sta     FNRSEL,x
        sta     FNCMT
        rts

; FNARM and FNCHK live in bank 0, the one caller of each, and FNGO in bank 4:
; the frame engine took their room.

; FNBEG -- begin a transaction described by FNDEV / FNCMD / FNNPR.
; Rewinds the TX stream LAST, so parameters may be appended immediately.
FNBEG:  lda     #16             ; ~9s; longer than the cart's own 5s budget so
        sta     FNTMO           ;   a real timeout is reported as ITS error
        lda     FNDEV
        ldx     #FR_DEV
        jsr     FNRW
        lda     FNCMD
        ldx     #FR_CMD
        jsr     FNRW
        lda     FNNPR
        ldx     #FR_NPAR
        jsr     FNRW
        lda     #0
        ldx     #FR_DRST
        jmp     FNRW

; FNPB -- append a one-byte parameter with value A. The stream is
; NPARAM x { size byte, then that many value bytes } and then the payload.
FNPB:   pha
        lda     #1
        sta     FNTX
        pla
        sta     FNTX
        rts

; FNPW -- append a two-byte little-endian parameter. A = low, X = high.
FNPW:   pha
        lda     #2
        sta     FNTX
        pla
        sta     FNTX
        txa
        sta     FNTX
        rts

; FNACK -- 0 on success, FNENAK if the server said no.
FNACK:  lda     FNRCMD
        cmp     #$06
        beq     FNACK1
        lda     #FNENAK
        rts
FNACK1: lda     #FNEOK
        rts

; -----------------------------------------------------------------------
; Text, composed by the cartridge. Shared for the same reason the transport
; is: every bank draws.

; FNROWA -- begin composing text row A.
FNROWA: sta     FNRSEL+FH_TROW
        rts

; FNCHR -- append character A to the row being composed.
FNCHR:  sta     FNRSEL+FH_TCHR
        rts

; FNENDR -- render the composed row, in colour BSINK. Keeps X and Y.
;
; It is a frame-engine CHECKPOINT: composing is the long work that runs past
; the mark, and a blank frame has to be timed from the mark, not from whenever
; the work happens to end.
;
; Then it WAITS for the cartridge to take the row: FNBTXG's bit 7 flips once
; it has. The cart has one row buffer, and a next row begun before it has
; copied this one out writes over it -- which happens on a real cart while it
; is rebuilding the kernel's code, and never in MAME, which renders the row on
; the spot. Not while a transaction is out: the cart defers rows until it is
; back, so nothing is composed then. At most 256 polls.
FNENDR: jsr     FNFCHK
        lda     FNBTXG
        sta     BSGEN
        lda     BSINK
        sta     FNRSEL+FH_TEND
        lda     FNACKS
        cmp     FNSEQ
        bne     FNEN9
        lda     #0
        sta     BSGCNT
FNEN1:  lda     FNBTXG
        eor     BSGEN
        bmi     FNEN9
        dec     BSGCNT
        bne     FNEN1
FNEN9:  rts

; FNSPC -- append A spaces.
FNSPC:  tax
FNSPC1: lda     #' '
        sta     FNRSEL+FH_TCHR
        dex
        bne     FNSPC1
        rts

; -----------------------------------------------------------------------
; The frame engine. DFRAME (bsdisp36.inc, in every bank) does the picture;
; these two are shared because the waits in every bank have to keep the frames
; going.

; NEWFRM -- VSYNC and the start of the blanking. The leading WSYNC is the last
; line of the overscan DFRAME just ran. Returns with VBLANK set and the timer
; running to the mark.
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
        lda     #VBTIM-VBTMIN
        sta     TIM64T
        rts

; FNFCHK -- frames through long work. Call it often from anything that can run
; past the mark. At the mark the frame turns blank and its end is timed; at
; the end, NEWFRM. Keeps X and Y. A is lost.
FNFCHK: bit     TIMINT
        bpl     FNFC9
        lsr     FRMPH           ; the blank frame is over
        bcs     NEWFRM
        inc     FRMPH
        lda     #BLKT
        sta     T1024T
FNFC9:  rts

; ---------------------------------------------------------------------------
; BSCOLD -- power-on and RESET.
;
; Deliberately TINY. Everything a cold start has to do -- clear the RAM, turn
; the kernel on, empty the cartridge's four path buffers -- is done by bank 0,
; because the tail is 220 bytes and the transport, the text primitives and the
; frame engine want all but eight of them. All that has to be here is what cannot be anywhere else: the
; arming pair, because banking is a control-page operation and that page
; decodes nothing until an ordered pair of stores carrying two specific values
; arrives, and the bank switch itself.
BSCOLD: sei
        cld
        ldx     #$FF
        txs
; FORCE A COLD ENTRY. This console does not clear its RAM on a reset, so BSENT
; -- the byte that says what the bank being entered should do -- still holds
; whatever the last screen set it to. A reset taken at the keyboard would come
; back into the lobby's WARM path, which redraws a table list out of a reply
; window that is holding a Game, and reads table names out of the middle of a
; player record.
        lda     #ENCOLD
        sta     BSENT
; The first FNFCHK must find the timer expired, so the first blank frame
; starts the engine: the console's RIOT comes up in any state.
        sta     TIM1T
        lda     #FNAM1
        sta     FNRSEL+FH_ARM1
        lda     #FNAM2
        sta     FNRSEL+FH_ARM2
        lda     #BANKLOB
        jmp     BSGOTO

        ORG     $1FFC
        DW      BSCOLD
        DW      BSCOLD
