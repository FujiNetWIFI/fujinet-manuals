;=====================================================================
; UTIL.INC -- page 0 save, printing, BASIC's page 0 from either context.
;=====================================================================

.segment "ZEROPAGE"
ptr0:   .res 2                  ; the resident's pointers: $F0-$F5,
ptr1:   .res 2                  ; saved and given back around each
ptr2:   .res 2                  ; command (nothing else keeps them)
ZPSIZE  = 6

.segment "BSS"
zpsave: .res ZPSIZE
num16:  .res 2                  ; print_dec's number
digits: .res 5

.segment "CODE"

zp_save:
        ldx #ZPSIZE-1
:       lda ptr0,x
        sta zpsave,x
        dex
        bpl :-
        rts

zp_restore:
        ldx #ZPSIZE-1
:       lda zpsave,x
        sta ptr0,x
        dex
        bpl :-
        rts

; Prints the 0-ended string after the JSR. Keeps X and Y.
print:
        pla
        sta ptr2
        pla
        sta ptr2+1
        tya
        pha
        ldy #0
@next:  inc ptr2
        bne :+
        inc ptr2+1
:       lda (ptr2),y
        beq @done
        jsr K_OUTCH
        jmp @next
@done:  pla
        tay
        lda ptr2+1
        pha
        lda ptr2
        pha
        rts

; Prints A bytes from (ptr2). Keeps X.
print_n:
        sta @count+1
        ldy #0
@next:
@count: cpy #0
        beq @done
        lda (ptr2),y
        jsr K_OUTCH
        iny
        bne @next
@done:  rts

; Prints A spaces.
spaces:
        tay
        beq @done
        lda #' '
:       jsr K_OUTCH
        dey
        bne :-
@done:  rts

; num16 in decimal, no leading zeros; A = the digits printed.
print_dec:
        ldy #0                  ; digits found
        ldx #4
@digit: lda #0
        sta digits,x
@sub:   lda num16
        sec
        sbc dec_lo,x
        pha
        lda num16+1
        sbc dec_hi,x
        bcc @less
        sta num16+1
        pla
        sta num16
        inc digits,x
        bne @sub
@less:  pla
        dex
        bpl @digit
        ldx #4                  ; skip leading zeros, keep the last
@skip:  lda digits,x
        bne @out
        dex
        bne @skip
@out:   lda digits,x
        ora #'0'
        jsr K_OUTCH
        iny
        dex
        bpl @out
        tya
        rts

.segment "RODATA"
dec_lo: .byte <1, <10, <100, <1000, <10000
dec_hi: .byte >1, >10, >100, >1000, >10000

.segment "CODE"

; BASIC's page 0 from either context: X = offset. bzp_base is $0000
; while BASIC runs, $2F79 while the DOS does.
bzp_get:
@lda:   lda $FFFF,x
        rts
bzp_put:
@sta:   sta $FFFF,x
        rts
bzp_set_base:                   ; A/Y = base
        sta bzp_get+1
        sta bzp_put+1
        sty bzp_get+2
        sty bzp_put+2
        rts

; Uppercase A.
upcase:
        cmp #'a'
        bcc :+
        cmp #'z'+1
        bcs :+
        and #$DF
:       rts
