;=====================================================================
; FUJIINFO.S -- what the card and its FujiNet say about themselves.
;
; 1 the card's own INFO: CONTROL $60, then six bytes come back:
;   'C', '1', the settings saved, those a DIP switch holds off, those
;   in force now, and CONFIG's screen choice
; 2 the FujiNet's adapter config (FUJI $70, command $C4): WiFi
;   network, host name, address, firmware version
;=====================================================================

        .include "screen.inc"
        .include "pipe.inc"
        .include "fujibus.inc"

FUJI     = $70                  ; the FujiNet's own device
CTL_INFO = $60
GET_CFG  = $C4                  ; GET ADAPTER CONFIG EXTENDED
; where the fields sit in its reply
CFG_SSID = 0                    ; 33 bytes
CFG_HOST = 33                   ; 64
CFG_VER  = 125                  ; 15
CFG_IP   = 140                  ; 16, as text
CFG_MAC  = 204                  ; 18, as text

.segment "BSS"
info:   .res 6

.segment "STARTUP"

start:  cld
        ldx #$FF
        txs
        jsr scr_init
        jsr scr_print
        .byte "FUJIINFO", 13, 13, 0
        jsr pipe_find
        bcc :+
        jsr scr_print
        .byte "NO CARD ANSWERS.", 0
        jmp halt

:       lda #CTL_INFO
        sta PIPE_STATUS
        ldy #0
@info:  jsr pipe_get
        bcs @noinfo
        sta info,y
        iny
        cpy #6
        bne @info
        jsr scr_print
        .byte "CARD     ", 0
        lda info
        jsr scr_putc
        lda info+1
        jsr scr_putc
        jsr scr_print
        .byte 13, "RAM      ", 0
        ldx #0                  ; the three 8K blocks, $2000 up
@ram:   lda rambit,x
        and info+4
        beq @off
        lda rampage,x
        jsr scr_hex
        jsr scr_print
        .byte "00 ", 0
@off:   inx
        cpx #3
        bne @ram
        jsr scr_print
        .byte 13, "FLOPPY   ", 0
        lda info+4
        and #$08
        bne @fon
        jsr scr_print
        .byte "OFF", 13, 0
        jmp @net
@fon:   jsr scr_print
        .byte "ON", 13, 0
        jmp @net
@noinfo: jsr scr_print
        .byte "NO INFO", 13, 0

@net:   lda #FUJI
        ldx #GET_CFG
        ldy #0
        jsr bus_new
        jsr bus_call
        bcs @nonet
        beq :+
@nonet: jsr scr_print
        .byte "NO REPLY FROM FUJINET", 0
        jmp halt

:       jsr scr_print
        .byte 13, "WIFI     ", 0
        lda #CFG_SSID
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, "NAME     ", 0
        lda #CFG_HOST
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, "ADDRESS  ", 0
        lda #CFG_IP
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, "MAC      ", 0
        lda #CFG_MAC
        ldx #2                  ; the first and last parts
        jsr field
        jsr scr_print
        .byte "...", 0
        lda #CFG_MAC + 15
        ldx #2
        jsr field
        jsr scr_print
        .byte 13, "VERSION  ", 0
        lda #CFG_VER
        ldx #15
        jsr field
        jsr scr_print
        .byte 13, 13, "FUJIINFO DONE", 0
        jmp halt

; Print up to X bytes of the reply's field at offset A.
field:  clc
        adc #<(REPLY + 6)
        sta txt
        lda #>(REPLY + 6)
        adc #0
        sta txt+1
        jmp scr_field

rambit: .byte $01, $02, $04
rampage: .byte $20, $40, $60
