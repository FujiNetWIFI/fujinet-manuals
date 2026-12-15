;=====================================================================
; BOOTDISK.S -- the smallest disk of your own: track 0 and nothing
; more. The monitor ROM's D reads track 0 from its index: two bytes
; of address (high first), a count of pages, then the pages, which it
; puts at that address and runs. mkboot.py writes the three bytes.
;=====================================================================

        .include "screen.inc"

FLOPOT  = $C002                 ; PIA port B: lines to the drive

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        lda #$FF                ; lift the head: we're done with it
        sta FLOPOT
        jsr scr_init
        jsr scr_print
        .byte "HELLO FROM TRACK 0.", 13, 13
        .byte "THIS WHOLE DISK IS", 13
        .byte "ONE TRACK, AND THIS", 13
        .byte "PROGRAM IS ALL OF IT.", 0
        jmp halt
