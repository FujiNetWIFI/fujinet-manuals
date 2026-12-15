;=====================================================================
; FUJIBUS.INC -- FujiBus requests over the pipe.
;
; A packet is a 6-byte head, then its parameters and data:
;   device, command, length (16 bits, the whole packet), checksum,
;   descriptor (what parameters follow: 0 none, 1-4 that many bytes,
;   5 one 16-bit number).
; The checksum adds every byte, each carry added back in, with the
; checksum byte taken as 0. The packet goes SLIP-framed: $C0 at each
; end, a $C0 inside sent as $DB $DC and a $DB as $DB $DD. The reply
; comes back the same way; its command byte is ACK ($06) or NAK ($15).
;
;   bus_new   start a packet: A = device, X = command, Y = descriptor
;   bus_byte  add A to it. Keeps X and Y
;   bus_text  add the 0-ended text at (txt), not the 0
;   bus_call  send it and take the reply, asking up to 3 times. Carry
;             set: no good reply. Carry clear: Z set on ACK; the reply's
;             data is at REPLY+6 and replen is its length
;=====================================================================

SLIP_END  = $C0
SLIP_ESC  = $DB
SLIP_EEND = $DC
SLIP_EESC = $DD
ACK       = $06
TRIES     = 3
REPLY_PAGES = 4                 ; the reply buffer holds 1K

.segment "ZEROPAGE"
rptr:   .res 2                  ; where the next reply byte goes
replen: .res 2
bysave: .res 1

.segment "BSS"
PACKET: .res 256
REPLY:  .res REPLY_PAGES * 256
paklen: .res 1
tries:  .res 1
sum:    .res 1

.segment "CODE"

bus_new:
        sta PACKET
        stx PACKET+1
        sty PACKET+5
        lda #6
        sta paklen
        rts

bus_byte:
        sty bysave
        ldy paklen
        sta PACKET,y
        inc paklen
        ldy bysave
        rts

bus_text:
        ldy #0
@next:  lda (txt),y
        beq @done
        jsr bus_byte
        iny
        bne @next
@done:  rts

; Length and checksum into the head, then out it goes, framed.
bus_send:
        lda paklen
        sta PACKET+2
        lda #0
        sta PACKET+3
        sta PACKET+4
        ldy #0
@add:   clc
        adc PACKET,y
        adc #0                  ; the carry, added back in
        iny
        cpy paklen
        bne @add
        sta PACKET+4
        lda #SLIP_END
        jsr pipe_put
        ldy #0
@byte:  lda PACKET,y
        cmp #SLIP_END
        bne @notend
        lda #SLIP_ESC
        jsr pipe_put
        lda #SLIP_EEND
        bne @put
@notend: cmp #SLIP_ESC
        bne @put
        jsr pipe_put
        lda #SLIP_EESC
@put:   jsr pipe_put
        iny
        cpy paklen
        bne @byte
        lda #SLIP_END
        jmp pipe_put

; One frame into REPLY, replen long. Carry set if nothing came in
; time or the frame was too long.
bus_recv:
@hunt:  jsr pipe_get
        bcs @fail
        cmp #SLIP_END
        bne @hunt               ; anything before the frame
        lda #<REPLY
        sta rptr
        lda #>REPLY
        sta rptr+1
        lda #0
        sta replen
        sta replen+1
@next:  jsr pipe_get
        bcs @fail
        cmp #SLIP_END
        bne @data
        lda replen
        ora replen+1
        beq @next               ; two ENDs in a row
        clc
        rts
@data:  cmp #SLIP_ESC
        bne @keep
        jsr pipe_get
        bcs @fail
        cmp #SLIP_EEND
        bne @wasesc
        lda #SLIP_END
        bne @keep
@wasesc: lda #SLIP_ESC
@keep:  ldy #0
        sta (rptr),y
        inc rptr
        bne @count
        inc rptr+1
@count: inc replen
        bne @room
        inc replen+1
@room:  lda replen+1
        cmp #REPLY_PAGES
        bcc @next
@fail:  sec
        rts

; Is REPLY a good answer to PACKET? Its length field, its device and
; its checksum. Carry clear when it is.
bus_check:
        lda replen+1
        bne @big
        lda replen
        cmp #6
        bcc @bad
@big:   lda REPLY+2
        cmp replen
        bne @bad
        lda REPLY+3
        cmp replen+1
        bne @bad
        lda REPLY
        cmp PACKET
        bne @bad
        lda REPLY+4
        sta sum
        lda #0
        sta REPLY+4
        lda #<REPLY
        sta rptr
        lda #>REPLY
        sta rptr+1
        ldx replen+1            ; whole pages first
        ldy #0
        lda #0
@page:  cpx #0
        beq @rest
@pbyte: clc
        adc (rptr),y
        adc #0
        iny
        bne @pbyte
        inc rptr+1
        dex
        jmp @page
@rest:  cpy replen
        beq @done
        clc
        adc (rptr),y
        adc #0
        iny
        jmp @rest
@done:  cmp sum
        bne @bad
        clc
        rts
@bad:   sec
        rts

bus_call:
        lda #TRIES
        sta tries
@try:   jsr bus_send
        jsr bus_recv
        bcs @again
        jsr bus_check
        bcc @good
@again: lda #CTL_FLUSH          ; start clean, and ask again
        sta PIPE_STATUS
        dec tries
        bne @try
        sec
        rts
@good:  sec                     ; the data's length: less the head
        lda replen
        sbc #6
        sta replen
        lda replen+1
        sbc #0
        sta replen+1
        lda REPLY+1
        cmp #ACK                ; Z: ACK
        clc
        rts
