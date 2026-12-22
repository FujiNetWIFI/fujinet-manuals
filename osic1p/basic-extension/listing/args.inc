;=====================================================================
; ARGS.INC -- a command's arguments, the BASIC way.
;
; The text after the name splits at commas outside quotes and brackets.
; Each argument goes by the command's template letter (hook.inc):
;
; - a number is any BASIC expression (LEN(A$), BW-1): the argument is
;   crunched with BASIC's own keyword table into TOKBUF, TXTPTR points
;   there, and BASIC's evaluator makes it a byte, as VAL does for a
;   string. At the A* prompt: decimal digits.
; - a variable to set (BW, A$) is found with BASIC's PTRGET, once now to
;   check it and again when it is set (a new variable moves the arrays).
; - a string is a quoted literal, any string expression when it has a $
;   outside quotes (U$, "N:"+H$), else the text as it stands, case kept.
;
; Everything is parsed before anything is sent: a BASIC error here
; (?SN, ?TM, ?FC) leaves no half-done request.
;=====================================================================

MAXARGS = 4
TOKMAX  = 128                   ; a crunched argument (a listing line too)

.segment "BSS"
arg_n:      .res 1
arg_i:      .res 1
arg_start:  .res MAXARGS
arg_len:    .res MAXARGS
num:        .res MAXARGS        ; the numbers, by argument
STRA:       .res 256            ; the first string argument
STRB:       .res 256            ; the second; the read-ahead later
strlen:     .res 2
str_slot:   .res 1
TOKBUF:     .res TOKMAX         ; a crunched argument; a listing line
tok_end:    .res 1
tok_y:      .res 1
kw_x:       .res 1
kw_tok:     .res 1
kw_c:       .res 1
depth:      .res 1
quote:      .res 1
split_x:    .res 1
want_type:  .res 1
str_n:      .res 1
val16:      .res 2              ; assign_num's value
s_n:        .res 1              ; assign_str's string: length, address
s_src:      .res 2
var_addr:   .res 2
var_int:    .res 1
desc:       .res 3

.segment "CODE"

; X past spaces, up to cmd_len.
skip_sp:
        cpx cmd_len
        beq :+
        lda CMDLINE,x
        cmp #' '
        bne :+
        inx
        bne skip_sp
:       rts

parse_args:
        lda #0
        sta arg_n
        sta str_slot
        sta strlen
        sta strlen+1
        ldx cmd_arg
        jsr skip_sp
        cpx cmd_len
        bne @arg
        jmp @split
@many:  jmp err_syntax
@arg:   lda arg_n
        cmp #MAXARGS
        bcs @many
        tay
        txa
        sta arg_start,y
        lda #0
        sta depth
        sta quote
@scan:  cpx cmd_len
        beq @end
        lda CMDLINE,x
        ldy quote
        beq @out
        cmp #'"'                ; in quotes: only the closing one counts
        bne @step
        lda #0
        sta quote
        beq @step
@out:   cmp #'"'
        bne :+
        inc quote
        bne @step
:       cmp #'('
        bne :+
        inc depth
        bne @step
:       cmp #')'
        bne :+
        lda depth
        beq @step
        dec depth
        jmp @step
:       cmp #','
        bne @step
        lda depth
        beq @end
@step:    inx
        bne @scan
@end:   stx split_x
        ldy arg_n
        txa
        sec
        sbc arg_start,y
        sta arg_len,y
@trim:  lda arg_len,y           ; no spaces at the end
        beq @trimmed
        clc
        adc arg_start,y
        tax
        lda CMDLINE-1,x
        cmp #' '
        bne @trimmed
        lda arg_len,y
        sec
        sbc #1
        sta arg_len,y
        jmp @trim
@trimmed:
        inc arg_n
        ldx split_x
        cpx cmd_len
        bne :+
        jmp @split
:       inx                     ; past the comma: another argument,
        jsr skip_sp             ; even an empty one
        jmp @arg
@bad:   jmp err_syntax

@split: lda template            ; the template's letters
        sta ptr1
        lda template+1
        sta ptr1+1
        ldy #0
:       lda (ptr1),y
        beq :+
        iny
        bne :-
:       cpy arg_n
        beq @each
        dey                     ; one short is fine if the last may go
        cpy arg_n
        bne @bad
        lda (ptr1),y
        cmp #'o'
        bne @bad
@each:  lda #0
        sta arg_i
@loop:  ldy arg_i
        cpy arg_n
        beq @done
        lda (ptr1),y
        cmp #'c'
        beq @chan
        cmp #'C'
        beq @chan0
        cmp #'n'
        beq @number
        cmp #'v'
        beq @nvar
        cmp #'$'
        beq @svar
        jsr get_string          ; s, o
        jmp @next
@chan:  jsr eval_byte
        cmp #1
        bcc @range
        cmp #8
        bcs @range
        bcc @store
@chan0: jsr eval_byte
        cmp #8
        bcs @range
        bcc @store
@number:
        jsr eval_byte
@store: ldy arg_i
        sta num,y
        jmp @next
@nvar:  lda #0
        jsr check_var
        jmp @next
@svar:  lda #$FF
        jsr check_var
@next:  inc arg_i
        jmp @loop
@done:  rts
@range: jmp err_range

; Argument arg_i as a byte in A.
eval_byte:
        ldy arg_i
        lda arg_len,y
        beq @bad
        lda mode
        beq @digits
        jsr crunch_arg
        jsr B_GETBYTE           ; X = the byte; then the char after it
        jsr CHRGOT
        cmp #0
        bne @syntax
        txa
        rts
@syntax:    ldx #BE_SN
        jmp basic_error
@bad:   jmp err_syntax
@digits:                        ; the A* prompt: decimal only
        ldx arg_start,y
        lda arg_len,y
        clc
        adc arg_start,y
        sta tok_end
        lda #0
        sta val16
        sta val16+1
@dig:   lda CMDLINE,x
        sec
        sbc #'0'
        cmp #10
        bcs @bad
        sta kw_c
        lda val16               ; val16 = val16 * 10 + digit
        cmp #26
        bcs @big
        asl a
        sta kw_x
        asl a
        asl a
        adc kw_x                ; (carry clear: at most 250)
        adc kw_c
        bcs @big
        sta val16
        inx
        cpx tok_end
        bne @dig
        lda val16
        rts
@big:   jmp err_range

; Checks argument arg_i names a variable of type A (0 number, $FF string).
check_var:
        sta want_type
        lda mode
        beq @bad                ; the A* prompt has no variables
        ldy arg_i
        lda arg_len,y
        beq @bad
        jsr crunch_arg
        jsr B_PTRGET
        jsr CHRGOT
        cmp #0
        bne @syntax
        lda VALTYP
        cmp want_type
        bne @mismatch
        rts
@bad:   jmp err_syntax
@syntax:    ldx #BE_SN
        jmp basic_error
@mismatch:    ldx #BE_TM
        jmp basic_error

; Argument arg_i into string slot str_slot (STRA, then STRB).
get_string:
        ldy arg_i
        lda mode
        beq @literal
        jsr has_dollar
        bcc @literal
        jsr crunch_arg          ; a string expression
        jsr B_EVAL
        jsr B_CHKSTR
        jsr CHRGOT
        cmp #0
        bne @syntax
        jsr B_FREESTR           ; A = length, $6F/$70 = the text
        sta str_n
        jsr slot_ptr
        ldy #0
:       cpy str_n
        beq @set
        lda ($6F),y
        sta (ptr0),y
        iny
        bne :-
@set:   lda str_n
        jmp @len
@syntax:    ldx #BE_SN
        jmp basic_error
@literal:
        ldy arg_i
        ldx arg_start,y
        lda arg_len,y
        sta str_n
        jsr slot_ptr
        lda str_n
        beq @len
        lda CMDLINE,x
        cmp #'"'
        bne @copy
        lda str_n               ; "...": the closing quote is last
        cmp #2
        bcc @bad
        txa
        clc
        adc str_n
        tay
        lda CMDLINE-1,y
        cmp #'"'
        bne @bad
        inx
        dec str_n
        dec str_n
@copy:  ldy #0
:       cpy str_n
        beq @copied
        lda CMDLINE,x
        sta (ptr0),y
        inx
        iny
        bne :-
@copied:
        lda str_n
@len:   ldx str_slot
        sta strlen,x
        inc str_slot
        rts
@bad:   jmp err_syntax

; ptr0 = string slot str_slot.
slot_ptr:
        lda str_slot
        bne :+
        lda #<STRA
        sta ptr0
        lda #>STRA
        sta ptr0+1
        rts
:       lda #<STRB
        sta ptr0
        lda #>STRB
        sta ptr0+1
        rts

; Carry set when argument Y has a $ outside quotes.
has_dollar:
        ldx arg_start,y
        lda arg_len,y
        clc
        adc arg_start,y
        sta tok_end
        lda #0
        sta quote
@next:  cpx tok_end
        beq @absent
        lda CMDLINE,x
        inx
        cmp #'"'
        bne :+
        lda quote
        eor #1
        sta quote
        jmp @next
:       cmp #'$'
        bne @next
        lda quote
        bne @next
        sec
        rts
@absent:    clc
        rts

; Argument arg_i crunched into TOKBUF, 0-ended, and TXTPTR on it: BASIC's
; cruncher only works in page 0, so this one walks the keyword table
; itself (LIST, NEW, ATN are off there until BEXEC* turns them on).
crunch_arg:
        ldy arg_i
        lda arg_len,y           ; room for it, crunched (never longer)
        cmp #TOKMAX
        bcc :+
        jmp err_syntax
:       lda arg_start,y
        tax
        clc
        adc arg_len,y
        sta tok_end
        ldy #0
@next:  cpx tok_end
        beq @done
        lda CMDLINE,x
        cmp #'"'
        bne @notq
@quoted:     sta TOKBUF,y            ; a string as it stands
        iny
        inx
        cpx tok_end
        beq @done
        lda CMDLINE,x
        cmp #'"'
        bne @quoted
        sta TOKBUF,y
        iny
        inx
        jmp @next
@notq:  cmp #' '
        beq @copy
        cmp #'0'
        bcc @keyword
        cmp #';'+1
        bcc @copy
@keyword:    sty tok_y
        jsr keyword
        ldy tok_y
        bcc @emit
        lda CMDLINE,x
        jsr upcase
@copy:  inx
@emit:  sta TOKBUF,y
        iny
        jmp @next
@done:  lda #0
        sta TOKBUF,y
        lda #<TOKBUF
        sta TXTPTR
        lda #>TOKBUF
        sta TXTPTR+1
        rts

; A keyword at CMDLINE,X (up to tok_end)? Carry clear: A = its token, X
; past it. Carry set: X as it was.
keyword:
        stx kw_x
        lda #<B_KEYWORDS
        sta ptr0
        lda #>B_KEYWORDS
        sta ptr0+1
        lda #$80
        sta kw_tok
@entry: ldy #0
        lda (ptr0),y
        beq @none
        ldx kw_x
@cmp:   cpx tok_end
        beq @skip
        lda CMDLINE,x
        jsr upcase
        sta kw_c
        lda (ptr0),y
        and #$7F
        cmp kw_c
        bne @skip
        lda (ptr0),y
        bmi @hit
        iny
        inx
        bne @cmp
@hit:   inx
        lda kw_tok
        clc
        rts
@skip:  ldy #0
:       lda (ptr0),y
        iny
        asl a
        bcc :-
        tya
        clc
        adc ptr0
        sta ptr0
        bcc :+
        inc ptr0+1
:       inc kw_tok
        jmp @entry
@none:  ldx kw_x
        sec
        rts

; Sets the numeric variable of argument arg_i to val16 (unsigned).
assign_num:
        jsr crunch_arg
        jsr B_PTRGET
        sta var_addr
        sty var_addr+1
        lda INTFLG
        sta var_int
        lda val16+1
        sta FAC_HI
        lda val16
        sta FAC_LO
        ldx #$90
        sec
        jsr B_FLOAT
        lda var_addr
        sta VARPNT
        lda var_addr+1
        sta VARPNT+1
        lda var_int             ; N: an integer variable
        jmp B_STORENUM

; Sets the string variable of argument arg_i to s_n bytes at s_src.
assign_str:
        lda s_n
        jsr B_STRSPACE          ; may collect garbage, may ?OM
        lda s_n
        ldx s_src
        ldy s_src+1
        jsr B_STRCOPY
        lda FAC_LEN
        sta desc
        lda FAC_HI
        sta desc+1
        lda FAC_LO
        sta desc+2
        jsr crunch_arg
        jsr B_PTRGET            ; A/Y = its descriptor
        sta ptr0
        sty ptr0+1
        ldy #2
:       lda desc,y
        sta (ptr0),y
        dey
        bpl :-
        rts
