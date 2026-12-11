; bsstub.asm -- the filler banks.
;
; The image is (N+1) x 2048 and MAME's cart slot takes only 4K, 8K, 16K and
; 32K, so the step above seven banks is fifteen; ten of them are real and
; banks 10-14 are these.
;
; Nothing ever selects one of these. They are a stub back to bank 0 rather
; than filler bytes so that if something ever does, it lands somewhere with a
; defined meaning instead of executing $FF.

        CPU     6502
        INCLUDE "vcs.inc"
        INCLUDE "fujinet.inc"
        INCLUDE "bsdefs.inc"
BSBANK  EQU     BANKLOB

        ORG     $1000

        lda     #ENCOLD
        sta     BSENT
        lda     #BANKLOB
        jmp     BSGOTO

        END
