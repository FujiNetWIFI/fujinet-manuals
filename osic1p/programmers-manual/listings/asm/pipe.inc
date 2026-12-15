;=====================================================================
; PIPE.INC -- the card's pipe to the FujiNet, at $C200.
;
;   $C200  read: the next byte from the FujiNet (GETC)
;          write: a byte to the FujiNet (PUTC)
;   $C201  read: STATUS. Bit 7: a byte is waiting. Bit 0: the way out
;          is full. Bits 6-1 are always 010110 ($2C): the card's mark.
;          write: CONTROL. $08 empties the pipe both ways (FLUSH).
;   $C202  read: TICK, a count that goes up 1000 times a second
;
; A read of $C200 takes a byte away, so the pipe is only ever read
; with LDA or BIT absolute, and written with STA absolute. An NMOS
; 6502 makes a stray read of the address in STA abs,X, STA (zp),Y,
; and an indexed read that crosses a page; a stray read of $C200
; loses a byte.
;
;   pipe_find  carry clear when the card answers; the pipe is emptied
;   pipe_put   send A. Keeps X and Y
;   pipe_get   A = the next byte, carry clear; carry set when none
;              came in PIPE_WAIT ms. Keeps Y
;=====================================================================

PIPE_DATA   = $C200
PIPE_STATUS = $C201
PIPE_TICK   = $C202
ST_AVAIL    = $80
ST_MARK     = $2C
ST_MARKMASK = $7E
ST_FULL     = $01
CTL_FLUSH   = $08
PIPE_WAIT   = 3000

.segment "ZEROPAGE"
waitms: .res 2                  ; milliseconds left
lastms: .res 1                  ; TICK when last looked at
gone:   .res 1                  ; milliseconds since then

.segment "CODE"

pipe_find:
        lda PIPE_STATUS
        and #ST_MARKMASK
        cmp #ST_MARK
        bne @none
        lda #CTL_FLUSH
        sta PIPE_STATUS
        clc
        rts
@none:  sec
        rts

pipe_put:
        pha
@full:  lda PIPE_STATUS
        and #ST_FULL
        bne @full
        pla
        sta PIPE_DATA
        rts

pipe_get:
        lda #<PIPE_WAIT
        sta waitms
        lda #>PIPE_WAIT
        sta waitms+1
        lda PIPE_TICK
        sta lastms
@poll:  lda PIPE_STATUS
        bmi @have
        lda PIPE_TICK           ; has a millisecond gone by?
        cmp lastms
        beq @poll
        tax
        sec
        sbc lastms              ; how many
        stx lastms
        sta gone
        lda waitms
        sec
        sbc gone
        sta waitms
        lda waitms+1
        sbc #0
        sta waitms+1
        bcs @poll               ; time left
        sec
        rts
@have:  lda PIPE_DATA
        clc
        rts
