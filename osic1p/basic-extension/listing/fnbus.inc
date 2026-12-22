;=====================================================================
; FNBUS.INC -- FujiBus (FEP-004) over the C1P card's pipe at $C200.
;
; From fujinet-firmware pico/osic1p/client/{pipe,fnbus}.inc, changed for
; a resident that runs inside any PRINT (device 4): no page 0 at all,
; self-modified addresses instead; a reply wait the caller sets; a
; timed-out request is not sent again (an OPEN or a WRITE must not run
; twice), only a damaged reply is.
;
; An NMOS 6502 reads the target of STA abs,X and of an indexed read that
; crosses a page, so the pipe is only ever read with LDA abs and written
; with STA abs: a stray read of the data port loses a byte.
;
;   fb_new    start a packet: A = device, X = command, Y = descriptor
;   fb_byte   append A; keeps X and Y
;   fb_data   append A bytes from fb_src (fb_src moves past them)
;   fb_call   send it, wait for the reply. Carry set: no FujiNet
;             answered (fb_why: 1 no card, 2 no reply, 3 bad replies).
;             Carry clear: Z on ACK, payload at RXBUF+6, fb_len long.
; Descriptor bytes: 0 none, 1-4 that many u8 params, 5 one u16.
;=====================================================================

PIPE_DATA   = $C200             ; GETC / PUTC
PIPE_STATUS = $C201             ; STATUS / CONTROL
PIPE_TICK   = $C202             ; 1 kHz
ST_SIG      = $2C
ST_SIGMASK  = $7E
ST_TXFULL   = $01
CTL_FLUSH   = $08

SLEND       = $C0
SLESC       = $DB
SLEEND      = $DC
SLEESC      = $DD
ACK         = $06
FBTRIES     = 3
TXMAX       = 255               ; tx_len is a byte
RXMAX       = 261               ; a READ of 255 bytes, with the header
NETWAIT     = 33000             ; ms for a reply: past the card's own 30 s
                                ; wait plus 2 s, so the 6502 never gives up
                                ; on a request the card still holds

.segment "BSS"
TXBUF:      .res 256
RXBUF:      .res RXMAX
tx_len:     .res 1
fb_try:     .res 1
fb_sum:     .res 1
fb_len:     .res 2
fb_why:     .res 1
fb_wait:    .res 2              ; ms to wait for each byte of a reply
fb_src:     .res 2
wait_ms:    .res 2
last_tick:  .res 1
tick_delta: .res 1
fb_ysave:   .res 1

.segment "CODE"

; Carry clear when the card answers; its pipe is flushed.
pipe_init:
        lda PIPE_STATUS
        and #ST_SIGMASK
        cmp #ST_SIG
        bne @none
        lda #CTL_FLUSH
        sta PIPE_STATUS
        clc
        rts
@none:  sec
        rts

; Sends A; keeps X and Y.
pipe_put:
        pha
@full:  lda PIPE_STATUS
        and #ST_TXFULL
        bne @full
        pla
        sta PIPE_DATA
        rts

; A = the next byte; carry set after fb_wait ms with none. Keeps Y.
pipe_get:
        lda fb_wait
        sta wait_ms
        lda fb_wait+1
        sta wait_ms+1
        lda PIPE_TICK
        sta last_tick
@poll:  lda PIPE_STATUS
        bmi @have
        lda PIPE_TICK
        cmp last_tick
        beq @poll
        tax
        sec
        sbc last_tick           ; the milliseconds gone by
        stx last_tick
        sta tick_delta
        lda wait_ms
        sec
        sbc tick_delta
        sta wait_ms
        lda wait_ms+1
        sbc #0
        sta wait_ms+1
        bcs @poll
        sec                     ; time is up
        rts
@have:  lda PIPE_DATA
        clc
        rts

fb_new:
        sta TXBUF
        stx TXBUF+1
        sty TXBUF+5
        lda #0
        sta TXBUF+2
        sta TXBUF+3
        sta TXBUF+4
        lda #6
        sta tx_len
        rts

fb_byte:
        sty fb_ysave
        ldy tx_len
        sta TXBUF,y
        inc tx_len
        ldy fb_ysave
        rts

; A bytes from fb_src.
fb_data:
        tax
        beq @done
        lda fb_src
        sta @from+1
        lda fb_src+1
        sta @from+2
@next:
@from:  lda $FFFF
        jsr fb_byte
        inc @from+1
        bne :+
        inc @from+2
:       dex
        bne @next
        lda @from+1
        sta fb_src
        lda @from+2
        sta fb_src+1
@done:  rts

; Fills in length and checksum, then sends TXBUF SLIP-framed.
fb_send:
        lda tx_len
        sta TXBUF+2
        lda #0
        sta TXBUF+3
        sta TXBUF+4
        ldy #0
@sum:   clc
        adc TXBUF,y
        adc #0                  ; the carry folded back in
        iny
        cpy tx_len
        bne @sum
        sta TXBUF+4
        lda #SLEND
        jsr pipe_put
        ldy #0
@byte:  lda TXBUF,y
        cmp #SLEND
        bne @esc
        lda #SLESC
        jsr pipe_put
        lda #SLEEND
        jmp @out
@esc:   cmp #SLESC
        bne @out
        jsr pipe_put
        lda #SLEESC
@out:   jsr pipe_put
        iny
        cpy tx_len
        bne @byte
        lda #SLEND
        jmp pipe_put

; One SLIP frame into RXBUF, fb_len long. Carry set on a timeout
; (fb_why 2) or an overlong frame (fb_why 3).
fb_recv:
        lda #2
        sta fb_why
@hunt:  jsr pipe_get
        bcs @fail
        cmp #SLEND
        bne @hunt               ; noise before the frame
        lda #<RXBUF
        sta @store+1
        lda #>RXBUF
        sta @store+2
        lda #0
        sta fb_len
        sta fb_len+1
@next:  jsr pipe_get
        bcs @fail
        cmp #SLEND
        bne @data
        lda fb_len
        ora fb_len+1
        beq @next               ; back-to-back ENDs
        clc
        rts
@data:  cmp #SLESC
        bne @room
        jsr pipe_get
        bcs @fail
        cmp #SLEEND
        bne @isesc
        lda #SLEND
        bne @room
@isesc: lda #SLESC
@room:  ldx fb_len+1            ; room for it?
        cpx #>RXMAX
        bcc @store
        ldx fb_len
        cpx #<RXMAX
        bcs @long
@store: sta $FFFF
        inc @store+1
        bne :+
        inc @store+2
:       inc fb_len
        bne @next
        inc fb_len+1
        bne @next
@long:  lda #3
        sta fb_why
@fail:  sec
        rts

; The reply in RXBUF: its length field, its device, its checksum.
fb_check:
        lda fb_len+1
        bne @long
        lda fb_len
        cmp #6
        bcc @bad
@long:  lda RXBUF+2
        cmp fb_len
        bne @bad
        lda RXBUF+3
        cmp fb_len+1
        bne @bad
        lda RXBUF
        cmp TXBUF
        bne @bad
        lda RXBUF+4
        sta fb_sum
        lda #0
        sta RXBUF+4
        lda #<RXBUF
        sta @get+1
        lda #>RXBUF
        sta @get+2
        lda fb_len              ; count down fb_len bytes
        sta wait_ms
        lda fb_len+1
        sta wait_ms+1
        lda #0
@sum:   ldx wait_ms
        bne @add
        ldx wait_ms+1
        beq @end
        dec wait_ms+1
@add:   dec wait_ms
        clc
@get:   adc $FFFF
        adc #0
        inc @get+1
        bne @sum
        inc @get+2
        bne @sum
@end:   cmp fb_sum
        bne @bad
        clc
        rts
@bad:   sec
        rts

fb_call:
        lda #1
        sta fb_why
        jsr pipe_init           ; the card there? flushes what's stale
        bcs @fail
        lda #FBTRIES
        sta fb_try
@try:   jsr fb_send
        jsr fb_recv
        bcs @nogood
        jsr fb_check
        bcc @good
        lda #3
        sta fb_why
@again: lda #CTL_FLUSH          ; resynchronize, then ask again
        sta PIPE_STATUS
        dec fb_try
        bne @try
@fail:  sec
        rts
@nogood:
        lda fb_why
        cmp #3
        beq @again              ; damaged: ask again
        lda #CTL_FLUSH          ; no reply: never twice
        sta PIPE_STATUS
        sec
        rts
@good:  sec                     ; the payload's length
        lda fb_len
        sbc #6
        sta fb_len
        lda fb_len+1
        sbc #0
        sta fb_len+1
        lda RXBUF+1
        cmp #ACK
        clc                     ; Z still from the compare
        rts
