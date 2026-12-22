;=====================================================================
; NETCAT.S -- a line terminal on a TCP connection.
;
; Opens N1 on the address below, shows what comes in, then takes a
; line from the keyboard and sends it with CR LF. After each line it
; listens a while for the answer. An empty line hangs up.
;
; tcpbin.com's port 4242 sends back each line it gets. Its lines end
; in LF, the C1P's in CR LF, so N1 opens with translation 2: the
; FujiNet turns CR LF into LF going out, and LF into CR LF coming back.
;
; The keyboard is read with the monitor ROM's own routine at $FD00,
; which waits for a key, so nothing new shows while you type: it
; shows after the next RETURN.
;=====================================================================

        .include "screen.inc"
        .include "pipe.inc"
        .include "fujibus.inc"

NET1    = $71                   ; network device 1: N1
OPEN    = 'O'
CLOSE   = 'C'
READ    = 'R'
WRITE   = 'W'
STATUS  = 'S'
KEYIN   = $FD00                 ; the ROM: A = the next key
RUBOUT  = $5F                   ; SHIFT O on the C1P
LISTEN  = 1500                  ; ms to listen after each line
MAXLINE = 60

.segment "ZEROPAGE"
avail:  .res 2
heard:  .res 2                  ; ms listened so far
then:   .res 1                  ; TICK at the last look
keylen: .res 1

.segment "BSS"
keyline: .res MAXLINE + 2

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        jsr scr_init
        jsr scr_print
        .byte "NETCAT", 13, 0
        jsr pipe_find
        bcc :+
        jsr scr_print
        .byte "NO CARD ANSWERS.", 0
        jmp halt

:       lda #NET1               ; OPEN: mode 12 (read and write),
        ldx #OPEN               ; translation 2 (LF), the address
        ldy #2
        jsr bus_new
        lda #12
        jsr bus_byte
        lda #2
        jsr bus_byte
        lda #<address
        sta txt
        lda #>address
        sta txt+1
        jsr bus_text
        jsr bus_call
        bcs @nogo
        beq :+
@nogo:  jsr scr_print
        .byte "CAN'T CONNECT.", 0
        jmp halt
:       jsr scr_print
        .byte "CONNECTED.", 13, 0

@chat:  jsr listen
        bcs @gone
        jsr scr_print
        .byte "> ", 0
        jsr getline
        lda keylen
        beq @hangup
        lda #NET1               ; WRITE: one 16-bit parameter, the
        ldx #WRITE              ; length, then the bytes
        ldy #5
        jsr bus_new
        lda keylen
        jsr bus_byte
        lda #0
        jsr bus_byte
        ldx #0
@copy:  lda keyline,x
        jsr bus_byte
        inx
        cpx keylen
        bne @copy
        jsr bus_call
        bcc @chat
        jsr scr_print
        .byte "SEND FAILED.", 13, 0
        jmp @chat

@gone:  jsr scr_print
        .byte 13, "THE OTHER END HUNG UP.", 0
        jmp @close
@hangup: jsr scr_print
        .byte "HANGING UP.", 0
@close: lda #NET1
        ldx #CLOSE
        ldy #0
        jsr bus_new
        jsr bus_call
        jsr scr_print
        .byte 13, "NETCAT DONE", 0
        jmp halt

; Show what arrives in the next LISTEN ms. Carry set when the other
; end has closed and nothing is left to read.
listen: lda #0
        sta heard
        sta heard+1
        lda PIPE_TICK
        sta then
@look:  lda #NET1               ; STATUS: bytes waiting (16 bits),
        ldx #STATUS             ; connected, error
        ldy #0
        jsr bus_new
        jsr bus_call
        bcs @wait
        lda REPLY+6
        sta avail
        lda REPLY+7
        sta avail+1
        ora avail
        bne @read
        lda REPLY+8             ; nothing waiting: still connected?
        bne @wait
        sec
        rts
@read:  lda avail+1             ; at most 512 at a time
        cmp #2
        bcc :+
        lda #0
        sta avail
        lda #2
        sta avail+1
:       lda #NET1               ; READ: one 16-bit parameter
        ldx #READ
        ldy #5
        jsr bus_new
        lda avail
        jsr bus_byte
        lda avail+1
        jsr bus_byte
        jsr bus_call
        bcs @wait
        jsr show
@wait:  lda PIPE_TICK           ; add the ms gone by to heard
        tax
        sec
        sbc then
        stx then
        clc
        adc heard
        sta heard
        bcc :+
        inc heard+1
:       lda heard+1
        cmp #>LISTEN
        bcc @look
        bne @done
        lda heard
        cmp #<LISTEN
        bcc @look
@done:  clc
        rts

; Print the reply's data: CR starts a new line, LF is dropped.
show:   lda #<(REPLY + 6)
        sta txt
        lda #>(REPLY + 6)
        sta txt+1
@next:  lda replen
        ora replen+1
        beq @done
        ldy #0
        lda (txt),y
        cmp #$0A
        beq @skip
        jsr scr_putc
@skip:  inc txt
        bne :+
        inc txt+1
:       lda replen
        bne :+
        dec replen+1
:       dec replen
        jmp @next
@done:  rts

; A line from the keyboard into keyline, keylen long, CR LF on the end
; when it isn't empty (counted in keylen: they go too).
getline:
        lda #0
        sta keylen
@key:   jsr KEYIN
        cmp #$0D
        beq @end
        cmp #RUBOUT
        beq @rub
        ldx keylen
        cpx #MAXLINE
        beq @key                ; full: only RETURN or RUB OUT now
        sta keyline,x
        inc keylen
        jsr scr_putc
        jmp @key
@rub:   ldx keylen
        beq @key
        dec keylen
        dec col                 ; back over it on the screen
        ldy col
        lda #' '
        sta (line),y
        jmp @key
@end:   jsr scr_putc            ; to the next line
        ldx keylen
        beq @none
        lda #$0D
        sta keyline,x
        lda #$0A
        sta keyline+1,x
        inc keylen
        inc keylen
@none:  rts

address: .byte "N1:TCP://TCPBIN.COM:4242", 0
