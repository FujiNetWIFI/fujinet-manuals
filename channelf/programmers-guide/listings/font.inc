; font.inc -- CONFIG's 3x5 font, as fujinet-config channelf/tools/
; mkfont.py (commit 42d1426) generates it. GPL-3.0. Copied, not edited:
; tools/vendorcheck.py regenerates it and compares.
; 3x5 glyphs for $20-$7F in a 4x6 cell.
; Five row-major tables: glyph row n of char c is (FNTR<n> + c - $20),
; so one signed ADC reaches any glyph. Bit 2 = leftmost pixel.
FNTFST	EQU 20H
FNTLST	EQU 7FH
; Glyphs per row table. DSTR steps between tables by FNTCNT-1
; (LM has already advanced DC0 by one), so this MUST stay under
; 128: ADC treats the accumulator as signed.
FNTCNT	EQU 96

FNTR0:
	DB 0,2,5,5,3,5,6,2,1,4,0,0,0,0,0,1
	DB 7,2,7,7,5,7,7,7,7,7,0,0,1,0,4,7
	DB 7,7,6,7,6,7,7,7,5,7,1,5,4,5,6,7
	DB 7,7,7,7,7,5,5,5,5,5,7,3,4,6,2,0
	DB 4,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
	DB 0,0,0,0,0,0,0,0,0,0,0,1,2,4,0,7

FNTR1:
	DB 0,2,5,7,6,1,6,2,2,2,5,2,0,0,0,1
	DB 5,6,1,1,5,4,4,1,5,5,2,2,2,7,2,1
	DB 5,5,5,4,5,4,4,4,5,2,1,5,4,7,5,5
	DB 5,5,5,4,2,5,5,5,5,5,1,2,4,2,5,0
	DB 2,7,7,7,7,7,7,7,5,7,1,5,4,7,7,7
	DB 7,7,7,7,7,5,5,5,5,5,7,2,2,2,3,5

FNTR2:
	DB 0,2,0,5,2,2,7,0,2,2,2,7,0,7,0,2
	DB 5,2,7,7,7,7,7,1,7,7,0,0,4,0,1,3
	DB 7,7,6,4,5,6,6,5,7,2,1,6,4,7,5,5
	DB 7,5,6,7,2,5,5,7,2,7,2,2,2,2,0,0
	DB 0,7,6,4,5,6,6,5,7,2,1,6,4,7,5,5
	DB 7,5,6,7,2,5,5,7,2,7,2,6,2,3,7,5

FNTR3:
	DB 0,0,0,7,3,4,5,0,2,2,5,2,2,0,0,4
	DB 5,2,4,1,1,1,5,1,5,1,2,2,2,7,2,0
	DB 4,5,5,4,5,4,4,5,5,2,5,5,4,5,5,5
	DB 4,7,5,1,2,5,5,7,5,2,4,2,1,2,0,0
	DB 0,5,5,4,5,4,4,5,5,2,5,5,4,5,5,5
	DB 4,7,5,1,2,5,5,7,5,2,4,2,2,2,6,5

FNTR4:
	DB 0,2,0,5,6,5,7,0,1,4,0,0,4,0,2,4
	DB 7,7,7,7,1,7,7,1,7,7,0,4,1,0,4,2
	DB 7,5,6,7,6,7,4,7,5,7,7,5,7,5,5,7
	DB 4,1,5,7,2,7,2,5,5,2,7,3,1,6,0,7
	DB 0,5,6,7,6,7,4,7,5,7,7,5,7,5,5,7
	DB 4,1,5,7,2,7,2,5,5,2,7,1,2,4,0,7

