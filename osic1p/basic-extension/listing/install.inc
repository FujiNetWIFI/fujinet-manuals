;=====================================================================
; INSTALL.INC -- the fixed block at $6400, the installer, the A* line.
;
; BEXEC* line 1 loads the first track (CA 6400=37,1) and runs it
; (GO 6400), only while PEEK(8960) says 32K and nothing is installed.
; install loads the rest from the tracks after it, checks every byte it
; will change is OS-65D V3.3's, lowers the top of memory to $63FF
; ($2300 and BASIC's MEMSIZ, as CHANGE does), and hooks the kernel:
; the DOS command dispatcher, device 4, and the A* line input.
;=====================================================================

.import __BSS_RUN__, __BSS_SIZE__

RES_BASE    = $6400
TOP_PAGE    = >RES_BASE - 1     ; $63
ALINEMAX    = 64

.segment "ENTRY"
        jmp install             ; $6400: GO 6400
last_err:   .byte 0             ; $6403: the last ERR number (PEEK(25603))
last_fn:    .byte 0             ; $6404: the last FujiNet status error code
version:    .byte $10           ; $6405: 1.0

.segment "BSS"
ALINE       = STRB              ; copied to CMDLINE before STRB is used
fn_ok:      .res 1
out_was:    .res 1

.segment "INSTALL"

install:
        lda K_DISPATCH          ; in already? (a second GO 6400)
        cmp #$4C
        bne @fresh
        lda K_DISPATCH+1
        cmp #<hook
        bne @fresh
        lda K_DISPATCH+2
        cmp #>hook
        bne @fresh
        rts
@fresh: lda K_TOPRAM            ; 32K: the card's RAM to $7FFF
        cmp #$7F
        bcs :+
        jsr K_INLINE
        .byte 13, 10, "FUJINET BASIC NEEDS 32K", 13, 10, 0
        rts
:       ldx #0                  ; OS-65D V3.3's bytes where they belong
@sig:   lda sigs,x
        sta @peek+1
        lda sigs+1,x
        sta @peek+2
@peek:  lda $FFFF
        cmp sigs+2,x
        bne @wrong
        inx
        inx
        inx
        cpx #sigs_end-sigs
        bne @sig
        ; the rest, from the tracks after this one: one sector of 8
        ; pages each, at $6C00, $7400
        lda #>RES_BASE + 8
        sta ld_page
@track: lda ld_page
        cmp #>(__BSS_RUN__ - 1) + 1
        bcs @loaded
        sta $FF
        lda #0
        sta $FE
        lda K_TRACK
        sed
        clc
        adc #1
        cld
        jsr K_GOTRACK
        lda #1
        sta K_SECTOR
        jsr K_HEADON
        jsr K_READSEC
        jsr K_HEADOFF
        lda ld_page
        clc
        adc #8
        sta ld_page
        bne @track
@wrong: jsr K_INLINE
        .byte 13, 10, "FUJINET BASIC NEEDS OS-65D V3.3", 13, 10, 0
        rts
@loaded:
        jmp setup

ld_page:    .byte 0             ; not in BSS: the last sector's padding
                                ; lands there

; Each address install changes or calls, and the byte it must hold.
.macro sig addr, value
        .word addr
        .byte value
.endmacro
sigs:   sig $2A84, $A2          ; LDX #0 / STX $2CE5: the hook goes here
        sig $2A87, $E5
        sig $2A6C, $20          ; JSR $2C9B: the A* line input
        sig $2A6D, $9B
        sig $2A70, $2E          ; LDA #>$2E1E
        sig $2A74, $1E          ; LDA #<$2E1E
        sig $2317, $9E          ; device 4: $249F
        sig $2318, $24
        sig $226E, $A2          ; DISK!: LDX # (its stack)
        sig $2271, $A2          ; DISK!: LDX #4 (its tail)
        sig $3280, $A5          ; PUT's shift
        sig $20D7, $20          ; the BASIC error tail
        sig $20DD, $A9          ; CTRL+C
        sig $0284, 'E'          ; BASIC's keywords
sigs_end:

.segment "CODE"

; Everything is loaded: set up and hook in.
setup:
        lda #<__BSS_RUN__       ; BSS to zeros (the last sector spilled
        sta @clr+1              ; into it)
        lda #>__BSS_RUN__
        sta @clr+2
        ldx #<__BSS_SIZE__
        ldy #>__BSS_SIZE__
        inx
        iny
        lda #0
        beq @count
@clr:   sta $FFFF
        inc @clr+1
        bne @count
        inc @clr+2
@count: dex
        bne @clr
        dey
        bne @clr
        lda #<NETWAIT
        sta fb_wait
        lda #>NETWAIT
        sta fb_wait+1

        ; memory: the top page, and BASIC's (still in the DOS's swap area)
        lda #TOP_PAGE
        sta K_TOPRAM
        lda #<BZP_DOS
        ldy #>BZP_DOS
        jsr bzp_set_base
        lda #$FF
        ldx #BZ_MEMSIZ
        jsr bzp_put
        lda #TOP_PAGE
        ldx #BZ_MEMSIZ+1
        jsr bzp_put
        ldx #BZ_FRETOP+1        ; strings no higher
        jsr bzp_get
        cmp #TOP_PAGE+1
        bcc :+
        lda #$FF
        ldx #BZ_FRETOP
        jsr bzp_put
        lda #TOP_PAGE
        ldx #BZ_FRETOP+1
        jsr bzp_put
:
        ; the hooks
        lda #<hook
        sta K_DISPATCH+1
        lda #>hook
        sta K_DISPATCH+2
        lda #$4C
        sta K_DISPATCH
        lda #<(prn_out-1)
        sta K_OUTVEC4
        lda #>(prn_out-1)
        sta K_OUTVEC4+1
        lda #<aline_in
        sta K_PROMPTIN+1
        lda #>aline_in
        sta K_PROMPTIN+2
        lda #>ALINE
        sta K_PROMPTHI+1
        lda #<ALINE
        sta K_PROMPTLO+1

        lda K_OUTDEV            ; what install prints goes to the screen
        sta out_was
        lda #2
        sta K_OUTDEV
        jsr tv_fix

        ; who answers: the FujiNet
        jsr zp_save
        lda #<2000
        sta fb_wait
        lda #>2000
        sta fb_wait+1
        lda #FSUNIT
        sta unit
        jsr net_status_soft
        lda #0
        rol a
        eor #1
        sta fn_ok
        lda #1                  ; the printer: no asking (one that's off
        sta prn_ok              ; never answers, and the card would hold
                                ; the next request for 32 s)
        lda #<NETWAIT
        sta fb_wait
        lda #>NETWAIT
        sta fb_wait+1

        jsr print
        .byte "FUJINET BASIC 1.0", 13, 10, 0
        lda fn_ok
        bne :+
        jsr print
        .byte "NO FUJINET ANSWERS", 13, 10, 0
:       jsr zp_restore
        lda out_was
        sta K_OUTDEV
        rts

;---------------------------------------------------------------------
; The C1P's TV. V3.3's screen driver comes set for a C2/C4 64-column
; monitor: rows of 64 bytes, 64 columns from $D100, and its mode switches
; (ESC CTRL+T, ESC CTRL+U, which BEXEC* uses to clear the screen) store to
; the C4's $DE00. A C1P's TV shows 24 by 24 from row 4, column 5 of rows of
; 32, or, with $D800 bit 0 set, 48 by 12 from row 2, column 11 of rows of 64.
; Both switches get the layout CONFIG saved (the card's INFO), and store to
; $D800. A driver without the stock values is left alone.
CTL_INFO    = $60               ; CONTROL: the card's settings, 'C' '1' + 4
PREF_48X12  = $01               ; ... in the last of them
DRV_WIN32   = $32F0             ; window: row shift, stride-1, rows-1,
DRV_WIN64   = $32F6             ; columns-1, origin (lo, hi)
DRV_MODE32  = $3525             ; LDY #: CTRL+T's mode byte
DRV_MODE64  = $352F             ; LDY #: CTRL+U's
DRV_MODEREG = $3535             ; STY $DE00

tv_fix:
        lda DRV_WIN32           ; the stock driver?
        cmp #6
        bne @done
        lda DRV_MODEREG+1
        cmp #$DE
        bne @done
        lda #<500
        sta fb_wait
        lda #>500
        sta fb_wait+1
        ldx #0                  ; 24x24 unless CONFIG saved 48x12
        jsr pipe_init
        bcs @set
        lda #CTL_INFO
        sta PIPE_STATUS
        ldy #0
@info:  jsr pipe_get
        bcs @set
        sta TXBUF,y
        iny
        cpy #6
        bne @info
        lda TXBUF
        cmp #'C'
        bne @set
        lda TXBUF+1
        cmp #'1'
        bne @set
        lda TXBUF+5
        and #PREF_48X12
        beq @set
        ldx #6
@set:   txa                     ; $D800: 0 or 1
        beq :+
        lda #1
:       sta DRV_MODE32
        sta DRV_MODE64
        ldy #0
@table: lda tv_windows,x
        sta DRV_WIN32,y
        sta DRV_WIN64,y
        inx
        iny
        cpy #6
        bne @table
        lda #<$D800
        sta DRV_MODEREG
        lda #>$D800
        sta DRV_MODEREG+1
        lda #$1B                ; ESC CTRL+T: the window, $D800, a clear
        jsr K_OUTCH             ; screen
        lda #$14
        jsr K_OUTCH
@done:  rts

tv_windows:
        .byte 5, 31, 23, 23, $85, $D0   ; 24x24 from row 4, column 5
        .byte 6, 63, 11, 47, $8B, $D0   ; 48x12 from row 2, column 11

;---------------------------------------------------------------------
; The A* prompt's line input, as $2C9B but 64 characters into ALINE
; ($2C9B stays: COPIER uses it with its own buffer).
aline_new:
        jsr K_CRLF
aline_in:
        lda #ALINEMAX
        sta K_CMDLEN
        ldx #0
@key:   jsr K_INCHE
        cmp #$5F                ; _ rubs out
        bne @notrub
        dex
        bmi aline_new
        sta ALINE,x
        jsr K_INLINE
        .byte 8, 8, ' ', ' ', 8, 8, 0
        jmp @key
@notrub:
        cmp #$15                ; CTRL+U: start again
        beq aline_new
@store: sta ALINE,x
        cmp #$0D
        beq @done
        inx
        cpx #ALINEMAX
        bne @key
        lda #$0D
        bne @store
@done:  jmp K_CRLF
