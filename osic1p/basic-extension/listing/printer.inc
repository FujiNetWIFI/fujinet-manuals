;=====================================================================
; PRINTER.INC -- OS-65D's device 4 (the line printer) is the FujiNet's.
;
; install points device 4's output vector here, so PRINT #4, LIST #4,
; DISK!"IO ,08" (all output) and DISK!"IO ,0A" (the screen too) print on
; the FujiNet printer, as on a C4 with a printer at $F400. A line goes
; to printer device $40 when its LF comes (OS-65D ends lines CR LF), at
; a form feed, or when PRMAX characters have gathered: one record, CR
; and LF in it, as CP/M on the FujiNet prints. A printer turned off in
; the FujiNet's settings never answers, and the card holds every request
; after it for 32 s: the first line waits that out, then device 4 output
; is dropped.
;
; It runs inside any PRINT: no page 0, and it never prints itself.
;=====================================================================

PRMAX   = 64
PRWAIT  = NETWAIT               ; ms

.segment "BSS"
PRLINE:     .res PRMAX
prn_n:      .res 1
prn_ok:     .res 1
prn_wait:   .res 2

.segment "CODE"

; A = the character. May change A, X, Y (the distributor keeps them).
prn_out:
        and #$7F
        ldx prn_n
        sta PRLINE,x
        inx
        stx prn_n
        cmp #$0A
        beq prn_flush
        cmp #$0C
        beq prn_flush
        cpx #PRMAX
        bcs prn_flush
        rts

prn_flush:
        lda prn_ok
        beq @drop
        lda fb_wait
        sta prn_wait
        lda fb_wait+1
        sta prn_wait+1
        lda #<PRWAIT
        sta fb_wait
        lda #>PRWAIT
        sta fb_wait+1
        lda #$40
        ldx #'W'
        ldy #0
        jsr fb_new
        lda #<PRLINE
        sta fb_src
        lda #>PRLINE
        sta fb_src+1
        lda prn_n
        jsr fb_data
        jsr fb_call
        bcc :+
        lda #0                  ; no printer answered: stop asking
        sta prn_ok
:       lda prn_wait
        sta fb_wait
        lda prn_wait+1
        sta fb_wait+1
@drop:  lda #0
        sta prn_n
        rts
