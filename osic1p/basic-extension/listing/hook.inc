;=====================================================================
; HOOK.INC -- the DOS command hook, the command table, the way out.
;
; install puts JMP hook at $2A84, where every DOS command arrives: typed
; at the A* prompt, or sent by BASIC's DISK!"...". hook does what the
; JMP covered (LDX #0 / STX $2CE5), copies the command line, and looks
; for one of its own names, whole and in any case. Anything else goes on
; to the stock table at $2A89, untouched.
;
; From DISK! a command runs in BASIC's context (one swap of page 0 and
; page 1), so BASIC's own evaluator, PTRGET and string space do the
; arguments, and it leaves the way DISK! itself does. At the A* prompt
; it stays in the DOS's context, with literal arguments only.
;=====================================================================

ERR_SYNTAX  = $07               ; OS-65D: bad command line
ERR_RANGE   = $08               ; OS-65D: bad track number (out of range)
ERR_NOTFND  = $0C               ; OS-65D: name not in the directory
ERR_IO      = $0E               ; new: the FujiNet refused
ERR_NOFN    = $0F               ; new: no FujiNet answered

CMDMAX      = 255

.segment "BSS"
CMDLINE:    .res 256
cmd_len:    .res 1
cmd_arg:    .res 1              ; CMDLINE index after the name
cmd_sp:     .res 1              ; S when hook started (A* mode)
mode:       .res 1              ; 0 the A* prompt, 1 BASIC's DISK!
handler:    .res 2
template:   .res 2
save_txt:   .res 2              ; BASIC's TXTPTR

.segment "CODE"

hook:
        ldx #0                  ; what the JMP covered
        stx K_GETPOS
        tsx
        stx cmd_sp
        lda $0102,x             ; who called $2A84
        ldy #0
        cmp #DISK_RET_HI
        bne :+
        iny
:       sty mode
        jsr zp_save
        ; the line, raw: DISK!'s string is $2CED long; a typed line ends in CR
        ldy #0
@copy:  cpy K_CMDLEN
        beq @copied
        lda ($E1),y
        cmp #$0D
        beq @copied
        sta CMDLINE,y
        iny
        bne @copy
@copied:
        sty cmd_len
        jsr match
        bcc found
        jsr zp_restore
        ldx #0
        jmp K_TABLEWALK

found:
        jsr zp_restore          ; the DOS's page 0 as it was
        lda mode
        beq @astar
        jsr K_SWAP              ; into BASIC's context
        lda #0
        ldy #0
        jsr bzp_set_base
        lda TXTPTR
        sta save_txt
        lda TXTPTR+1
        sta save_txt+1
        jmp @run
@astar: lda #<BZP_DOS
        ldy #>BZP_DOS
        jsr bzp_set_base
@run:   jsr zp_save
        jsr parse_args
        jmp (handler)

; Leaves a command that went well, from any depth.
cmd_done:
        jsr zp_restore
        lda mode
        beq @astar
        lda save_txt
        sta TXTPTR
        lda save_txt+1
        sta TXTPTR+1
        ldx DISK_SAVE_S         ; DISK!'s own way back
        txs
        jmp DISK_TAIL
@astar: ldx cmd_sp
        txs
        rts                     ; to the A* prompt

; An OS-65D error, A = the ERR number: " ERR #E", then BASIC's
; " ERROR IN nn" and TRAP, or back to the A* prompt.
err_dos:
        sta last_err
        jsr zp_restore
        lda mode
        beq @astar
        jsr K_SWAP              ; print it from the DOS's context, as DOS
        lda last_err            ; errors are (never PHA across a swap)
        jsr K_ERRPRT
        jmp B_ERRTAIL           ; swaps back, " ERROR", TRAP
@astar: ldx cmd_sp
        txs
        lda last_err
        jmp K_ERROR

err_syntax:
        lda #ERR_SYNTAX
        bne err_dos
err_range:
        lda #ERR_RANGE
        bne err_dos
err_io:
        lda #ERR_IO
        bne err_dos
err_nofn:
        lda #ERR_NOFN
        bne err_dos

; A BASIC error, X = its code (?SN, ?OM...): BASIC prints it, TRAP sees
; it. At the A* prompt it is ERR #7.
basic_error:
        lda mode
        beq err_syntax
        stx err_code
        jsr zp_restore
        ldx err_code
        jmp B_ERROR

.segment "BSS"
err_code:   .res 1

.segment "CODE"

; Carry clear: the line at CMDLINE names a command of ours; handler,
; template and cmd_arg are set.
match:
        ldx #0
@space:    cpx cmd_len
        beq @none
        lda CMDLINE,x
        cmp #' '
        bne @word
        inx
        bne @space
@word:  stx @start+1
        lda #<cmd_table
        sta ptr0
        lda #>cmd_table
        sta ptr0+1
@entry: ldy #0
        lda (ptr0),y
        beq @none               ; the table's end
@start: ldx #0
@cmp:   cpx cmd_len
        beq @skip
        lda CMDLINE,x
        jsr upcase
        sta @char+1
        lda (ptr0),y
        and #$7F
@char:  cmp #0
        bne @skip
        lda (ptr0),y
        bmi @last
        iny
        inx
        bne @cmp
@last:  inx                     ; the name ends: a delimiter must follow
        cpx cmd_len
        beq @found
        lda CMDLINE,x
        cmp #' '
        beq @found
        cmp #','
        beq @found
        cmp #'"'
        beq @found
@skip:  ldy #0                  ; past the name...
:       lda (ptr0),y
        iny
        asl a
        bcc :-
        iny                     ; ...its handler...
        iny
:       lda (ptr0),y            ; ...and its template
        iny
        cmp #0
        bne :-
        tya
        clc
        adc ptr0
        sta ptr0
        bcc @entry
        inc ptr0+1
        bne @entry
@none:  sec
        rts
@found: stx cmd_arg
        ldy #0                  ; find the handler after the name
:       lda (ptr0),y
        iny
        asl a
        bcc :-
        lda (ptr0),y
        sta handler
        iny
        lda (ptr0),y
        sta handler+1
        iny
        tya
        clc
        adc ptr0
        sta template
        lda ptr0+1
        adc #0
        sta template+1
        clc
        rts

; The commands. Templates, one letter an argument:
;   c channel 1-7          C channel 0-7 (0: the filesystem commands')
;   n a number 0-255       v a numeric variable to set
;   $ a string variable to set
;   s a string (a spec, data, a query, a name...)
;   o a string that may be left out (last only)
.macro cmd name, addr, args
        .repeat .strlen(name)-1, i
        .byte .strat(name, i)
        .endrepeat
        .byte .strat(name, .strlen(name)-1) | $80
        .word addr
        .byte args, 0
.endmacro

.segment "RODATA"
cmd_table:
        cmd "NOPEN",      c_nopen,      "csnn"
        cmd "NCLOSE",     c_nclose,     "c"
        cmd "NSTATUS",    c_nstatus,    "cvvv"
        cmd "NREAD",      c_nread,      "c$n"
        cmd "NWRITE",     c_nwrite,     "csn"
        cmd "NJSONPARSE", c_njsonparse, "c"
        cmd "NJSONQUERY", c_njsonquery, "c$s"
        cmd "NACCEPT",    c_naccept,    "c"
        cmd "NLOGIN",     c_nlogin,     "Css"
        cmd "NHTTPMODE",  c_nhttpmode,  "cn"
        cmd "NCD",        c_ncd,        "s"
        cmd "NCATALOG",   c_ncatalog,   "o"
        cmd "NCAT",       c_ncat,       "o"
        cmd "NDIR",       c_ncat,       "o"
        cmd "NMKDIR",     c_nmkdir,     "s"
        cmd "NRMDIR",     c_nrmdir,     "s"
        cmd "NDEL",       c_ndel,       "s"
        cmd "NTYPE",      c_ntype,      "s"
        cmd "NTRANS",     c_ntrans,     "Cn"
        cmd "NLOAD",      c_nload,      "s"
        cmd "NSAVE",      c_nsave,      "s"
        cmd "NPUT",       c_nsave,      "s"
        .byte 0
