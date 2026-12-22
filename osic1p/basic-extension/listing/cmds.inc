;=====================================================================
; CMDS.INC -- the N-commands.
;
; Channels 1-7 are the FujiNet's network units N1-N7. N8 is the
; filesystem commands' own (the Apple extension's channel 0): NCD,
; NCAT/NDIR/NCATALOG, NMKDIR, NRMDIR, NDEL, NTYPE, NLOAD, NSAVE/NPUT all
; run there, so NCD's prefix holds for all of them and no channel of
; yours is borrowed.
;
; Nothing prints while TXBUF or RXBUF holds something still needed:
; with DISK!"IO ,0A" every character also goes to the printer, which
; talks to the FujiNet itself.
;=====================================================================

FSUNIT      = 8
NET_BASE    = $70
STATUS_OK   = 1
STATUS_EOF  = 136
NOT_FOUND   = 170
WMAX        = TXMAX - 8         ; data bytes in one WRITE (247)
LINEMAX     = 80

.segment "BSS"
unit:       .res 1
ntrans:     .res 1
st_avail:   .res 2
st_conn:    .res 1
st_err:     .res 1
o_mode:     .res 1
o_trans:    .res 1
want:       .res 1
left:       .res 2
chunk_n:    .res 1
chunk_i:    .res 1
line_n:     .res 1
entries:    .res 2
dirlong:    .res 1
last_ch:    .res 1
rd_n:       .res 1
rd_i:       .res 1
hdr:        .res 6
hdr_i:      .res 1
failed:     .res 1
name_n:     .res 1
size_s:     .res 1
size_n:     .res 1
LINE        = TOKBUF            ; a listing line (no arguments then)
CHUNK       = STRB              ; what a READ brought, copied out

.segment "CODE"

; fb_new for the network unit in `unit`: X = command, Y = descriptor.
net_new:
        lda unit
        clc
        adc #NET_BASE
        jmp fb_new

; fb_call: carry -> ERR #F; NAK -> ERR #E.
call_ack:
        jsr fb_call
        bcs @none
        bne @nak
        rts
@none:  jmp err_nofn
@nak:   jmp err_io

; String slot X onto the packet: ERR #7 when it won't fit.
fb_slot:
        lda strlen,x
        clc
        adc tx_len
        bcs @long
        lda strlen,x
        beq @done
        pha
        lda slot_lo,x
        sta fb_src
        lda slot_hi,x
        sta fb_src+1
        pla
        jmp fb_data
@done:  rts
@long:  jmp err_syntax

.segment "RODATA"
slot_lo: .byte <STRA, <STRB
slot_hi: .byte >STRA, >STRB

.segment "CODE"

; STATUS of `unit`: st_avail, st_conn, st_err.
net_status:
        ldx #'S'
        ldy #0
        jsr net_new
        jsr call_ack
        lda fb_len
        cmp #4
        bcc @short
        lda RXBUF+6
        sta st_avail
        lda RXBUF+7
        sta st_avail+1
        lda RXBUF+8
        sta st_conn
        lda RXBUF+9
        sta st_err
        sta last_fn
        rts
@short: jmp err_io

; The same, but no error: carry set when there was no answer.
net_status_soft:
        lda #0
        sta st_err
        sta st_avail
        sta st_avail+1
        sta st_conn
        ldx #'S'
        ldy #0
        jsr net_new
        jsr fb_call
        bcs @done
        lda RXBUF+8
        sta st_conn
        lda RXBUF+9
        sta st_err
        sta last_fn
        clc
@done:  rts

; CLOSE `unit`, no error.
net_close:
        ldx #'C'
        ldy #0
        jsr net_new
        jmp fb_call

; Carry set when string slot 0 names nothing: empty, or only N: or Nn:.
; (The FujiNet aborts on a spec that comes to nothing with no prefix set:
; its devicespec fix-up takes substr(length()-1) of an empty string.)
spec_empty:
        ldx #0
        lda strlen
        beq @empty
        lda STRA
        jsr upcase
        cmp #'N'
        bne @some
        inx
@digit: cpx strlen
        beq @some               ; "N" alone: a name
        lda STRA,x
        cmp #':'
        beq @colon
        cmp #'0'
        bcc @some
        cmp #'9'+1
        bcs @some
        inx
        bne @digit
@colon: inx
        cpx strlen
        beq @empty
@some:  clc
        rts
@empty: sec
        rts

; OPEN `unit`: A = mode, X = translation, spec = string slot 0. A refusal
; closes the channel and is ERR #C (not found) or ERR #E. No spec: ERR #7,
; but a directory (mode 6) lists the prefix (N:*).
open_unit:
        sta o_mode
        stx o_trans
        ldx #'O'
        ldy #2
        jsr net_new
        lda o_mode
        jsr fb_byte
        lda o_trans
        jsr fb_byte
        jsr spec_empty
        bcc @spec
        lda o_mode
        cmp #6
        beq :+
        jmp err_syntax
:       lda #'N'
        jsr fb_byte
        lda #':'
        jsr fb_byte
        lda #'*'
        jsr fb_byte
        jmp @send
@spec:  ldx #0
        jsr fb_slot
@send:  jsr fb_call
        bcs @none
        bne @refused
        rts
@none:  jmp err_nofn
@refused:
        jsr net_status_soft     ; why
        jsr net_close
        lda st_err
        cmp #NOT_FOUND
        bne @other
        lda #ERR_NOTFND
        jmp err_dos
@other:    jmp err_io

; want = min(A, st_avail); Z when it is 0.
clamp_avail:
        sta want
        lda st_avail+1
        bne @keep
        lda st_avail
        cmp want
        bcs @keep
        sta want
@keep:  lda want
        rts

; READ `want` bytes; the payload's length in A (fb_len), at RXBUF+6.
net_read:
        ldx #'R'
        ldy #5
        jsr net_new
        lda want
        jsr fb_byte
        lda #0
        jsr fb_byte
        jsr call_ack
        lda fb_len+1
        bne @clamp
        lda fb_len
        cmp want
        bcc @inrange
@clamp: lda want
@inrange:    cmp #0                  ; Z when nothing came
        rts

; The READ payload (A bytes) into CHUNK; chunk_n = A.
take_chunk:
        sta chunk_n
        tax
        beq @done
        ldy #0
:       lda RXBUF+6,y
        sta CHUNK,y
        iny
        dex
        bne :-
@done:  lda #0
        sta chunk_i
        rts

; Z while CTRL+C is down (BASIC's own test, when BASIC is there).
ctrlc:
        lda B_SIGNATURE
        cmp #$29
        bne @nobasic
        jsr B_CTRLC
        cmp #3
        rts
@nobasic:    lda #1
        rts

;---------------------------------------------------------------------
; NOPEN ch,spec,mode,trans
c_nopen:
        lda num
        sta unit
        lda num+2
        ldx num+3
        jsr open_unit
        jmp cmd_done

; NCLOSE ch
c_nclose:
        lda num
        sta unit
        jsr net_close
        bcc :+
        jmp err_nofn
:       jmp cmd_done

; NSTATUS ch,bw,conn,err
c_nstatus:
        lda num
        sta unit
        jsr net_status
        lda #1
        sta arg_i
        lda st_avail
        sta val16
        lda st_avail+1
        sta val16+1
        jsr assign_num
        lda #0
        sta val16+1
        lda #2
        sta arg_i
        lda st_conn
        sta val16
        jsr assign_num
        lda #3
        sta arg_i
        lda st_err
        sta val16
        jsr assign_num
        jmp cmd_done

; NREAD ch,var$,count
c_nread:
        lda num
        sta unit
        jsr net_status
        lda num+2
        jsr clamp_avail
        beq @set                ; A = 0: an empty string
        jsr net_read
@set:   sta s_n
        lda #<(RXBUF+6)
        sta s_src
        lda #>(RXBUF+6)
        sta s_src+1
        lda #1
        sta arg_i
        jsr assign_str
        jmp cmd_done

; NWRITE ch,data$,count
c_nwrite:
        lda num
        sta unit
        lda num+2               ; no more than the string holds
        cmp strlen
        bcc :+
        lda strlen
:       sta left
        lda #<STRA
        sta s_src
        lda #>STRA
        sta s_src+1
@next:  lda left
        beq @done
        cmp #WMAX
        bcc :+
        lda #WMAX
:       sta want
        ldx #'W'
        ldy #5
        jsr net_new
        lda want
        jsr fb_byte
        lda #0
        jsr fb_byte
        lda s_src
        sta fb_src
        lda s_src+1
        sta fb_src+1
        lda want
        jsr fb_data
        lda fb_src
        sta s_src
        lda fb_src+1
        sta s_src+1
        jsr call_ack
        lda left
        sec
        sbc want
        sta left
        jmp @next
@done:  jmp cmd_done

; NJSONPARSE ch
c_njsonparse:
        lda num
        sta unit
        ldx #$FC                ; SET_PARSER JSON: it reads param 1
        ldy #2
        jsr net_new
        lda #1
        jsr fb_byte
        lda #1
        jsr fb_byte
        jsr call_ack
        ldx #'P'
        ldy #0
        jsr net_new
        jsr call_ack
        jmp cmd_done

; NJSONQUERY ch,var$,query
c_njsonquery:
        lda num
        sta unit
        ldx #'Q'
        ldy #0
        jsr net_new
        ldx #0
        jsr fb_slot
        jsr call_ack
        lda #0                  ; the value collects in STRB
        sta s_n
@more:  jsr net_status          ; read all of it, or the next query
        lda #255                ; comes back empty
        jsr clamp_avail
        beq @got
        jsr net_read
        beq @got
        sta chunk_n
        ldy #0
@copy:  ldx s_n                 ; past 255: read, but dropped
        cpx #255
        bcs :+
        lda RXBUF+6,y
        sta STRB,x
        inc s_n
:       iny
        cpy chunk_n
        bne @copy
        jmp @more
@got:   ldx s_n                 ; without its CR LF
        beq @set
        lda STRB-1,x
        cmp #$0D
        beq @drop
        cmp #$0A
        bne @set
@drop:  dec s_n
        jmp @got
@set:   lda #<STRB
        sta s_src
        lda #>STRB
        sta s_src+1
        lda #1
        sta arg_i
        jsr assign_str
        jmp cmd_done

; NACCEPT ch
c_naccept:
        lda num
        sta unit
        ldx #'A'
        ldy #0
        jsr net_new
        jsr call_ack
        jmp cmd_done

; NLOGIN ch,user$,pass$ (channel 0: the filesystem commands')
c_nlogin:
        lda num
        bne :+
        lda #FSUNIT
:       sta unit
        ldx #$FD
        ldy #0
        jsr net_new
        ldx #0
        jsr fb_slot
        jsr call_ack
        ldx #$FE
        ldy #0
        jsr net_new
        ldx #1
        jsr fb_slot
        jsr call_ack
        jmp cmd_done

; NHTTPMODE ch,mode
c_nhttpmode:
        lda num
        sta unit
        ldx #'M'
        ldy #2
        jsr net_new
        lda num+1
        jsr fb_byte
        lda num+1
        jsr fb_byte
        jsr call_ack
        jmp cmd_done

; NTRANS ch,mode: NTYPE's next translation. Nothing is sent.
c_ntrans:
        lda num+1
        cmp #5
        bcc :+
        jmp err_range
:       sta ntrans
        jmp cmd_done

; NCD spec
c_ncd:
        lda #FSUNIT
        sta unit
        ldx #','
        ldy #0
        jsr net_new
        ldx #0
        jsr fb_slot
        jsr call_ack
        jmp cmd_done

; NMKDIR, NRMDIR, NDEL spec
c_nmkdir:
        ldx #'*'
        bne fs_op
c_nrmdir:
        ldx #'+'
        bne fs_op
c_ndel:
        ldx #'!'
fs_op:  stx o_mode
        jsr spec_empty
        bcc :+
        jmp err_syntax
:       ldx o_mode
        lda #FSUNIT
        sta unit
        ldy #2
        jsr net_new
        lda #0
        jsr fb_byte
        lda #0
        jsr fb_byte
        ldx #0
        jsr fb_slot
        jsr call_ack
        jmp cmd_done

;---------------------------------------------------------------------
; NCAT, NDIR [spec]: OS-65D DIR's layout in 24 columns.
; NCATALOG [spec]: the FujiNet's long lines as they come.
c_ncatalog:
        lda #1
        bne dir_list
c_ncat:
        lda #0
dir_list:
        sta dirlong
        lda #FSUNIT
        sta unit
        lda #6                  ; a directory, the long format
        ldx #$80
        jsr open_unit
        jsr K_CRLF
        jsr print
        .byte " -- DIRECTORY --", 13, 10, 13, 10, 0
        lda dirlong
        bne :+
        jsr print
        .byte "FILE NAME          SIZE", 13, 10
        .byte "-----------------------", 13, 10, 0
:       lda #0
        sta entries
        sta entries+1
        sta line_n
@poll:  jsr ctrlc
        beq @stop
        jsr net_status
        lda #255
        jsr clamp_avail
        bne @read
        lda st_err              ; nothing waiting: the end, or not yet?
        cmp #STATUS_OK
        bne @end
        lda st_conn
        beq @end
        bne @poll
@read:  jsr net_read
        beq @end
        jsr take_chunk
@byte:  ldx chunk_i
        cpx chunk_n
        beq @poll
        inc chunk_i
        lda CHUNK,x
        cmp #$0A
        beq @eol
        cmp #$0D
        beq @byte
        ldx line_n
        cpx #LINEMAX
        bcs @byte
        sta LINE,x
        inc line_n
        bne @byte
@eol:   jsr dir_line
        jmp @byte
@end:   jsr dir_line
@stop:  jsr net_close
        jsr K_CRLF
        lda entries
        sta num16
        lda entries+1
        sta num16+1
        lda #' '
        jsr K_OUTCH
        jsr print_dec
        jsr print
        .byte " entries", 13, 10, 0
        jmp cmd_done

; One listing line in LINE (line_n long), printed; line_n = 0 after.
dir_line:
        ldx line_n
        bne :+
        rts
:       ldx #0                  ; nothing below a space (the $9B that
@clean: lda LINE,x              ; splits a long name, CR...)
        and #$7F
        cmp #' '
        bcs :+
        lda #' '
:       sta LINE,x
        inx
        cpx line_n
        bne @clean
@trim:  ldx line_n              ; no spaces at the end
        lda LINE-1,x
        cmp #' '
        bne @trimmed
        dec line_n
        bne @trim
        rts                     ; all spaces
@trimmed:
        inc entries
        bne :+
        inc entries+1
:       lda #<LINE
        sta ptr2
        lda #>LINE
        sta ptr2+1
        lda dirlong
        beq @short
        lda line_n
        jsr print_n
        jmp @eol
@short: lda #0
        sta size_n
        ldx line_n              ; the size: the last word
@word:  dex
        beq @whole
        lda LINE-1,x
        cmp #' '
        bne @word
        stx size_s
        lda line_n
        sec
        sbc size_s
        sta size_n
@name:  lda LINE-1,x            ; the name: what's before it, trimmed
        cmp #' '
        bne @named
        dex
        bne @name
        beq @named
@whole: ldx line_n              ; one word: a name, no size
@named: stx name_n
        txa
        beq :+
        lda LINE-1,x            ; a directory shows no size
        cmp #'/'
        bne :+
        lda #0
        sta size_n
:       lda name_n
        cmp #18
        bcc @fits
        jsr print_n             ; a long name has a line of its own
        lda size_n
        beq @eol
        jsr K_CRLF
        lda #23
        bne @pad
@fits:  jsr print_n
        lda size_n
        beq @eol
        lda #18
        sec
        sbc name_n
        jsr spaces
        lda #5
@pad:   sec                     ; the size, right-aligned
        sbc size_n
        bcc :+
        jsr spaces
:       lda #<LINE
        clc
        adc size_s
        sta ptr2
        lda #>LINE
        adc #0
        sta ptr2+1
        lda size_n
        jsr print_n
@eol:   jsr K_CRLF
        lda #0
        sta line_n
        rts

;---------------------------------------------------------------------
; NTYPE spec: the file to the screen, as it comes. CTRL+C stops it.
; CR, LF or CR LF end a line, whatever NTRANS says.
c_ntype:
        lda #FSUNIT
        sta unit
        lda #4
        ldx ntrans
        jsr open_unit
        lda #0
        sta last_ch
@poll:  jsr ctrlc
        beq @end
        jsr net_status
        lda #255
        jsr clamp_avail
        bne @read
        lda st_err
        cmp #STATUS_OK
        bne @end
        lda st_conn
        beq @end
        bne @poll
@read:  jsr net_read
        beq @end
        jsr take_chunk
@byte:  ldx chunk_i
        cpx chunk_n
        beq @poll
        inc chunk_i
        lda CHUNK,x
        cmp #$0D
        beq @return
        cmp #$0A
        bne @char
        ldx last_ch             ; LF: a new line unless CR just made one
        sta last_ch
        cpx #$0D
        beq @byte
        jsr K_CRLF
        jmp @byte
@return:    sta last_ch
        jsr K_CRLF
        jmp @byte
@char:  sta last_ch
        jsr K_OUTCH
        jmp @byte
@end:   jsr net_close
        lda last_ch
        beq @done
        cmp #$0D
        beq @done
        cmp #$0A
        beq @done
        jsr K_CRLF
@done:  jmp cmd_done

;---------------------------------------------------------------------
; Reading N8 a byte at a time (NLOAD): carry set at the end.
rd_start:
        lda #0
        sta rd_n
        sta rd_i
        rts

rd_byte:
        ldx rd_i
        cpx rd_n
        bcc @have
@poll:  jsr ctrlc
        beq @end
        jsr net_status
        lda #255
        jsr clamp_avail
        bne @read
        lda st_err
        cmp #STATUS_OK
        bne @end
        lda st_conn
        beq @end
        bne @poll
@read:  jsr net_read
        beq @end
        sta rd_n
        tax
        ldy #0
:       lda RXBUF+6,y
        sta CHUNK,y
        iny
        dex
        bne :-
        stx rd_i
@have:  ldx rd_i
        lda CHUNK,x
        inc rd_i
        clc
        rts
@end:   sec
        rts

;---------------------------------------------------------------------
; NLOAD spec: a program as NSAVE (or PUT) wrote it, into the workspace,
; as LOAD then RE B leave it. At the A* prompt or in direct mode only.
c_nload:
        lda mode
        beq @direct
        lda BZ_CURLIN+1         ; BASIC's context: page 0 is BASIC's
        cmp #$FF
        beq @direct
        jmp err_syntax
@direct:
        lda #FSUNIT
        sta unit
        lda #4
        ldx #0
        jsr open_unit
        jsr rd_start
        ldy #0
@hdr:   sty hdr_i
        jsr rd_byte
        bcs @badfile
        ldy hdr_i
        sta hdr,y
        iny
        cpy #6
        bne @hdr
        lda hdr+1               ; PUT's form runs 8 pages lower
        cmp #>WS_HEADER
        bcs :+
        adc #8
        sta hdr+1
        lda hdr+3
        clc
        adc #8
        sta hdr+3
:       lda hdr+1               ; TXTTAB at $3A7F or above
        cmp #>WS_TEXT
        bcc @badfile
        bne :+
        lda hdr
        cmp #<WS_TEXT
        bcc @badfile
:       lda hdr+2               ; VARTAB past it
        cmp hdr
        lda hdr+3
        sbc hdr+1
        bcc @badfile
        ldx #BZ_MEMSIZ          ; and below MEMSIZ: before a byte is
        jsr bzp_get             ; written over the program
        cmp hdr+2
        ldx #BZ_MEMSIZ+1
        jsr bzp_get
        sbc hdr+3
        bcs @fits
        jsr net_close
        ldx #BE_OM
        jmp basic_error
@badfile:
        jsr net_close
        jmp err_io
@fits:  lda #0
        sta failed
        lda #<WS_TEXT           ; the bytes, up to VARTAB
        sta ptr0
        lda #>WS_TEXT
        sta ptr0+1
@load:  lda ptr0
        cmp hdr+2
        lda ptr0+1
        sbc hdr+3
        bcs @loaded
        jsr rd_byte
        bcs @short
        ldy #0
        sta (ptr0),y
        inc ptr0
        bne @load
        inc ptr0+1
        bne @load
@short: inc failed
@loaded:
        jsr net_close
        lda failed
        bne @new
        jsr relink
        bcc @set
@new:   lda #<WS_TEXT           ; it went wrong: an empty program
        sta hdr
        lda #>WS_TEXT
        sta hdr+1
        lda #0
        sta WS_TEXT
        sta WS_TEXT+1
        lda #<(WS_TEXT+2)
        sta hdr+2
        lda #>(WS_TEXT+2)
        sta hdr+3
        inc failed
@set:   jsr set_program
        lda failed
        beq :+
        jmp err_io
:       jmp cmd_done

; Rebuilds the line links from TXTTAB (hdr), every line inside VARTAB
; (hdr+2); VARTAB becomes the end link + 2. Carry set: not a program.
relink:
        lda hdr
        sta ptr0
        lda hdr+1
        sta ptr0+1
@line:  lda ptr0                ; the link itself inside?
        clc
        adc #1
        tax
        lda ptr0+1
        adc #0
        cpx hdr+2
        sbc hdr+3
        bcs @bad
        ldy #0
        lda (ptr0),y
        iny
        ora (ptr0),y
        beq @end                ; 00 00: the end
        lda ptr0                ; the line's text from +4 to its 0
        clc
        adc #4
        sta ptr1
        lda ptr0+1
        adc #0
        sta ptr1+1
@text:  lda ptr1
        cmp hdr+2
        lda ptr1+1
        sbc hdr+3
        bcs @bad
        ldy #0
        lda (ptr1),y
        beq @eol
        inc ptr1
        bne @text
        inc ptr1+1
        bne @text
@eol:   inc ptr1                ; the next line
        bne :+
        inc ptr1+1
:       ldy #0
        lda ptr1
        sta (ptr0),y
        iny
        lda ptr1+1
        sta (ptr0),y
        lda ptr1
        sta ptr0
        lda ptr1+1
        sta ptr0+1
        jmp @line
@end:   lda ptr0
        clc
        adc #2
        sta hdr+2
        lda ptr0+1
        adc #0
        sta hdr+3
        clc
        rts
@bad:   sec
        rts

; The program in hdr (TXTTAB, VARTAB) is the one in memory: the
; workspace header, and BASIC's pointers as after LOAD and CLEAR.
set_program:
        lda hdr
        sta WS_HEADER
        lda hdr+1
        sta WS_HEADER+1
        lda hdr+2
        sta WS_HEADER+2
        lda hdr+3
        sta WS_HEADER+3
        sec                     ; tracks = (VARTAB page - $3A) / 8 + 1
        sbc #>WS_HEADER
        lsr a
        lsr a
        lsr a
        clc
        adc #1
        sta WS_HEADER+4
        lda #0
        sta WS_HEADER+5
        lda hdr
        ldx #BZ_TXTTAB
        jsr bzp_put
        lda hdr+1
        ldx #BZ_TXTTAB+1
        jsr bzp_put
        ldx #BZ_VARTAB          ; VARTAB, ARYTAB, STREND
:       lda hdr+2
        jsr bzp_put
        inx
        lda hdr+3
        jsr bzp_put
        inx
        cpx #BZ_STREND+2
        bne :-
        ldx #BZ_MEMSIZ          ; FRETOP = MEMSIZ: no strings
        jsr bzp_get
        ldx #BZ_FRETOP
        jsr bzp_put
        ldx #BZ_MEMSIZ+1
        jsr bzp_get
        ldx #BZ_FRETOP+1
        jsr bzp_put
        lda #$66                ; no string temporaries
        ldx #BZ_STRTMP
        jsr bzp_put
        lda #0                  ; no CONT
        ldx #BZ_OLDTXT+1
        jsr bzp_put
        lda hdr                 ; DATA from the start
        sec
        sbc #1
        ldx #BZ_DATPTR
        jsr bzp_put
        lda hdr+1
        sbc #0
        ldx #BZ_DATPTR+1
        jmp bzp_put

;---------------------------------------------------------------------
; NSAVE, NPUT spec: the program in memory, the bytes PUT writes (the
; header and the text up to VARTAB, 8 pages lower), without PUT's
; padding to whole tracks.
c_nsave:
        lda #FSUNIT
        sta unit
        lda WS_HEADER+2         ; the length, before the shift
        sec
        sbc #<WS_HEADER
        sta left
        lda WS_HEADER+3
        sbc #>WS_HEADER
        sta left+1
        lda #8
        ldx #0
        jsr open_unit
        ldx #$F8                ; PUT's own shift: header and links
        jsr K_SHIFT
        lda #<WS_HEADER
        sta s_src
        lda #>WS_HEADER
        sta s_src+1
        lda #0
        sta failed
@next:  lda left
        ora left+1
        beq @sent
        lda left+1
        bne @full
        lda left
        cmp #WMAX
        bcc :+
@full:  lda #WMAX
:       sta want
        ldx #'W'
        ldy #5
        jsr net_new
        lda want
        jsr fb_byte
        lda #0
        jsr fb_byte
        lda s_src
        sta fb_src
        lda s_src+1
        sta fb_src+1
        lda want
        jsr fb_data
        lda fb_src
        sta s_src
        lda fb_src+1
        sta s_src+1
        jsr fb_call
        bcs @none
        bne @nak
        lda left
        sec
        sbc want
        sta left
        bcs @next
        dec left+1
        jmp @next
@none:  lda #ERR_NOFN
        .byte $2C
@nak:   lda #ERR_IO
        sta failed
@sent:  ldx #8                  ; and back
        jsr K_SHIFT
        jsr net_close
        lda failed
        beq :+
        jmp err_dos
:       jmp cmd_done
