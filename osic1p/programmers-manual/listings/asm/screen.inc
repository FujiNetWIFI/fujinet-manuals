;=====================================================================
; SCREEN.INC -- printing on the C1P's screen, straight into video RAM.
;
; Video RAM is $D000-$D3FF, 32 rows of 32. A TV shows the 24x24 window
; from row 4, column 5 ($D085). Lines past the window's foot start
; again at its top, each blanked as it is reached.
;
;   scr_init   clear the screen, 24x24 layout ($D800 = 0)
;   scr_putc   print A; $0D starts a new line. Keeps X and Y
;   scr_print  print the 0-ended text after the JSR
;   scr_hex    print A as two hex digits
;   scr_dec    print num (16 bits) in decimal, no leading zeros
;   scr_field  print up to X bytes at (txt), stopping at a 0
;   halt       stop here for good, reading the keyboard as the ROM
;              does, so MAME's RESET key still acts
;=====================================================================

SCREEN  = $D000
WINDOW  = $D085                 ; row 4, column 5
VIDMODE = $D800                 ; 0: 24x24 in a 32x32 layout
KEYROW  = $DF00                 ; the keyboard matrix
SCR_COLS = 24
SCR_ROWS = 24

.segment "ZEROPAGE"
line:   .res 2                  ; the start of the current line
col:    .res 1
row:    .res 1
ysave:  .res 1
txt:    .res 2                  ; a pointer for text
num:    .res 2                  ; scr_dec's number
seen:   .res 1                  ; scr_dec: a digit is out

.segment "CODE"

scr_init:
        lda #0
        sta VIDMODE
        lda #<SCREEN
        sta txt
        lda #>SCREEN
        sta txt+1
        ldx #4                  ; four pages of spaces
        ldy #0
        lda #' '
@page:  sta (txt),y
        iny
        bne @page
        inc txt+1
        dex
        bne @page
        lda #<WINDOW
        sta line
        lda #>WINDOW
        sta line+1
        lda #0
        sta col
        sta row
        rts

scr_putc:
        cmp #$0D
        beq scr_newline
        sty ysave
        ldy col
        sta (line),y
        iny
        sty col
        cpy #SCR_COLS           ; carry set: the line is full
        ldy ysave
        bcs scr_newline
        rts

scr_newline:
        pha
        sty ysave
        lda #0
        sta col
        inc row
        lda row
        cmp #SCR_ROWS
        bcc @down
        lda #0                  ; past the foot: back to the top
        sta row
        lda #<WINDOW
        sta line
        lda #>WINDOW
        sta line+1
        jmp @blank
@down:  clc                     ; the next row is 32 bytes on
        lda line
        adc #32
        sta line
        bcc @blank
        inc line+1
@blank: ldy #SCR_COLS - 1
        lda #' '
@clear: sta (line),y
        dey
        bpl @clear
        ldy ysave
        pla
        rts

; The text follows the JSR: its return address points at the byte
; before it. Print up to the 0, then return past it.
scr_print:
        pla
        sta txt
        pla
        sta txt+1
@next:  inc txt
        bne @read
        inc txt+1
@read:  ldy #0
        lda (txt),y
        beq @done
        jsr scr_putc
        jmp @next
@done:  lda txt+1
        pha
        lda txt
        pha
        rts

scr_hex:
        pha
        lsr a
        lsr a
        lsr a
        lsr a
        jsr @digit
        pla
        and #$0F
@digit: cmp #10
        bcc @low
        adc #6                  ; the carry adds the 7th: 'A'-'9'-1
@low:   adc #'0'
        jmp scr_putc

; Decimal by repeated subtraction of 10000, 1000, 100, 10, then 1.
scr_dec:
        ldx #0                  ; which power of ten
        stx seen
@power: ldy #'0'
@sub:   lda num
        sec
        sbc tens_lo,x
        pha
        lda num+1
        sbc tens_hi,x
        bcc @digit              ; it went below zero
        sta num+1
        pla
        sta num
        iny
        jmp @sub
@digit: pla
        cpy #'0'
        bne @print
        lda seen
        bne @print
        cpx #4                  ; a lone zero still prints
        bne @skip
@print: tya
        jsr scr_putc
        sta seen
@skip:  inx
        cpx #5
        bne @power
        rts

tens_lo: .byte <10000, <1000, <100, <10, <1
tens_hi: .byte >10000, >1000, >100, >10, >1

scr_field:
        ldy #0
@next:  lda (txt),y
        beq @done
        jsr scr_putc
        iny
        dex
        bne @next
@done:  rts

halt:   lda KEYROW
        jmp halt
