;=====================================================================
; INDEX.S -- how long one turn of drive A takes, timed by the index
; hole through the floppy PIA, and the card's TICK as the clock.
;
; PIA port A ($C000), bit 7, reads 0 while the index hole passes.
; Port B ($C002), bit 7, written 0 loads the head. A real drive turns
; at 300 RPM, 200 ms a turn; the card plays its slots the same way.
;=====================================================================

        .include "screen.inc"
        .include "pipe.inc"

FLOPIN  = $C000                 ; PIA port A: the drive's lines
FLOPOT  = $C002                 ; PIA port B: lines to the drive
TURNS   = 4

.segment "ZEROPAGE"
turn:   .res 1
stamp:  .res 1                  ; TICK at the last hole
span:   .res 1                  ; ms for one turn
total:  .res 2
waited: .res 2                  ; ms waited for an edge

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        jsr scr_init
        jsr scr_print
        .byte "INDEX", 13, 13, 0
        jsr pipe_find
        bcc :+
        jsr scr_print
        .byte "NO CARD ANSWERS.", 0
        jmp halt

:       lda #$7F                ; load the head, drive A, read
        sta FLOPOT
        jsr edge                ; the first hole: from here on
        bcc :+
        jmp @none
:
        lda PIPE_TICK
        sta stamp
        lda #0
        sta total
        sta total+1
        lda #1
        sta turn
@turn:  jsr edge
        bcc :+
        jmp @none
:
        lda PIPE_TICK
        tax
        sec
        sbc stamp
        stx stamp
        sta span
        clc
        adc total
        sta total
        bcc :+
        inc total+1
:       jsr scr_print
        .byte "TURN ", 0
        lda turn
        ora #'0'
        jsr scr_putc
        jsr scr_print
        .byte "  ", 0
        lda span
        sta num
        lda #0
        sta num+1
        jsr scr_dec
        jsr scr_print
        .byte " MS", 13, 0
        inc turn
        lda turn
        cmp #TURNS + 1
        bne @turn

        lda #$FF                ; head up
        sta FLOPOT
        lsr total+1             ; the mean of four: total / 4
        ror total
        lsr total+1
        ror total
        jsr scr_print           ; 60000 ms a minute / ms a turn
        .byte 13, "THAT IS ", 0
        jsr rpm
        jsr scr_dec
        jsr scr_print
        .byte " RPM", 0
        jmp halt

@none:  lda #$FF
        sta FLOPOT
        jsr scr_print
        .byte "NO INDEX. A DISK IN A?", 0
        jmp halt

; Wait for the hole's leading edge: bit 7 high, then low. Carry set
; when none comes in a second.
edge:   lda #0
        sta waited
        sta waited+1
        lda PIPE_TICK
        sta lastms
@out:   jsr clock
        bcs @late
        lda FLOPIN
        bpl @out                ; still in a hole
@in:    jsr clock
        bcs @late
        lda FLOPIN
        bmi @in
        clc
@late:  rts

; Count the ms gone by into waited; carry set past 1000.
clock:  lda PIPE_TICK
        tax
        sec
        sbc lastms
        stx lastms
        clc
        adc waited
        sta waited
        bcc :+
        inc waited+1
:       lda waited+1
        cmp #>1000
        bcc @ok
        bne @over
        lda waited
        cmp #<1000
        bcc @ok
@over:  sec
        rts
@ok:    clc
        rts

; num = 60000 / total, by subtracting total until it won't go.
rpm:    lda #<60000
        sta waited
        lda #>60000
        sta waited+1
        lda #0
        sta num
        sta num+1
@sub:   lda waited
        sec
        sbc total
        tax
        lda waited+1
        sbc total+1
        bcc @done
        sta waited+1
        stx waited
        inc num
        bne @sub
        inc num+1
        jmp @sub
@done:  rts
