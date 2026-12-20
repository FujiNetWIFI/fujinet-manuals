; ----------------------------------------------------------------
; bookdefs.inc -- the numbers every program in this book uses.
;
; FujiNet Programmer's Guide for the Fairchild Channel F. GPL-3.0,
; as
; fujinet-firmware and fujinet-config, whose names and values
; these are:
; the mailbox from fujinet-firmware
; pico/channelf/firmware/include/
; fuji_mailbox.h (via testrom/fujilib.inc) and the command codes
; from
; include/fujiCommandID.h, both at commit 0688d54c1.
; tools/defcheck.py checks every value here against those sources.
; ----------------------------------------------------------------

; --- the cart's painted status page ($FC00): read it ---
FNACKSQ	EQU 0FC00H		; = SEQ when the reply is ready
FNSTATE	EQU 0FC01H		; bit 0 link up, bit 1 busy
FNERR	EQU 0FC02H		; FNE_* of the last transaction
FNRCMD	EQU 0FC03H		; 06h ACK, 15h NAK
FNRXLO	EQU 0FC04H		; reply length, low byte
FNRXHI	EQU 0FC05H		;   and high byte
FNBSTAT	EQU 0FC06H		; boot state, FNB_*
FNBPCT	EQU 0FC07H		; boot progress, 0-100
FNBERR	EQU 0FC08H		; why a boot failed
FNMAG0	EQU 0FC09H		; 'F'
FNMAG1	EQU 0FC0AH		; 'N'
FNPVER	EQU 0FC0BH		; protocol: 2 = pages and the tick
FNTICK	EQU 0FC0EH		; 60 Hz count, low byte first

FNREPLY	EQU 0F800H		; the reply, read in place
FNRSIZE	EQU 0400H		; at most 1K of it

; --- the cart's registers ($FD00): write them ---
FNREG	EQU 0FD00H		; store at FNREG+n: register n
FR_DEV	EQU 000H		; the FujiBus device
FR_CMD	EQU 001H		; the command
FR_NPAR	EQU 002H		; how many parameters
FR_DRST	EQU 005H		; any value: TX starts again
FR_SEQ	EQU 010H		; the sequence number: sends it
FR_BLOK	EQU 011H		; FN_BLKM here arms a boot
FN_BLKM	EQU 0B5H		; the BOOTLOCK value
FNBANK	EQU 0FD80H		; store at +n: page n at $4800
FNSWAP	EQU 0FDFEH		; a store: serve the staged image
FNTX	EQU 0FF00H		; a store here adds a TX byte

; --- memory ---
FN_ROM_BASE EQU 00800H		; where a cartridge starts
FN_ROM_CLAIM EQU 03FFCH		; "FUJI" here keeps the mailbox
FN_WIN	EQU 04800H		; the 8K page window
FN_PGSZ	EQU 02000H		; 8K

; --- boot states (FNBSTAT) and errors (FNERR) ---
FNB_IDL	EQU 0			; nothing staged
FNB_XFR	EQU 1			; an image is arriving
FNB_RDY	EQU 2			; it is all here
FNB_FAIL EQU 080H		; it failed: FNBERR says why
FNE_OK	EQU 0			; the FujiNet answered
FNE_NOL	EQU 1			; no link to the FujiNet
FNE_TMO	EQU 2			; it did not answer in time
FNE_BAD	EQU 3			; a malformed request or reply
FNE_BIG	EQU 4			; too big for the mailbox
FNE_NAK	EQU 0EEH		; FNDO's: the FujiNet said NAK

; --- FujiBus devices ---
DEV_FUJI EQU 070H		; the FujiNet itself
DEV_N1	EQU 071H		; N1: (N2: is 72h, ...)
DEV_N8	EQU 078H		;   ... up to N8:
DEV_CLOCK EQU 045H		; the clock
DEV_PRINTER EQU 040H		; the printer
DEV_DISK1 EQU 031H		; disk 1 (2 is 32h, ... 8 38h)
DEV_MODEM EQU 050H		; the modem

; --- the console ---
BCLRSCR	EQU 000D0H		; BIOS: clear to r3's value
PUSHK	EQU 00107H		; BIOS: push K (r40-r58)
POPK	EQU 0011EH		; BIOS: pop K back
BTIME	EQU 001H		; console button 1, TIME
BMODE	EQU 002H		; button 2, MODE
BHOLD	EQU 004H		; button 3, HOLD
BSTART	EQU 008H		; button 4, START
CRIGHT	EQU 001H		; hand-controller: knob right
CLEFT	EQU 002H		;   left
CBACK	EQU 004H		;   back (toward you)
CFWD	EQU 008H		;   forward (away from you)
CTWL	EQU 010H		;   twisted counter-clockwise
CTWR	EQU 020H		;   twisted clockwise
CPULL	EQU 040H		;   pulled up
CPUSH	EQU 080H		;   pushed down

; --- the screen: pixel values (the colour is the row palette's)
; ---
CVAL0	EQU 000H		; the ground
CVAL1	EQU 040H		; blue, in palettes 1-3
CVAL2	EQU 080H		; red
CVAL3	EQU 0C0H		; green
PAL0A	EQU CVAL0		; palette 0: black, white text
PAL0B	EQU CVAL0
PAL1A	EQU CVAL2		; palette 1: light blue ground
PAL1B	EQU CVAL0
PAL2A	EQU CVAL0		; palette 2: light grey ground
PAL2B	EQU CVAL2
PAL3A	EQU CVAL2		; palette 3: light green ground
PAL3B	EQU CVAL2
DORGX	EQU 4			; the visible area's left column
DORGY	EQU 4			;   and top row
DCELLW	EQU 4			; a text cell: 4 dots wide
DCELLH	EQU 6			;   and 6 tall
DCOLS	EQU 23			; 23 cells across
DROWS	EQU 9			; 9 rows down

; --- the book's RAM, in the cart's 30K at $8000 ---
LBHEX	EQU 08000H		; library: 2 hex digits, NUL
LBDEC	EQU 08004H		; library: 4 bytes, decimal + NUL
VARS	EQU 08080H		; a program's variables start here
BUF	EQU 08100H		; and its buffers here
RESULT	EQU 0F700H		; the reference skeleton's record

; --- macros: ENTER and LEAVE (from CONFIG's f8call.inc, 42d1426)
; ---
; ENTER pushes the return address (PC1, via K) on the BIOS's K
; stack, 9 deep;
; LEAVE pops it and returns, carrying A across the pop in r10.
ENTER	MACRO
	LR K,P
	PI PUSHK
	ENDM

LEAVE	MACRO
	LR 10,A
	PI POPK
	LR A,10
	PK
	ENDM

; --- macros: text shorthand (the book's own) ---
; AT col,row   put the text cursor at a cell: r1 and r2 in dots
; INK value    the pixel value text is drawn in: r3
; PRINT label  draw the NUL-terminated string at label
AT	MACRO COL,ROW
	LI DORGX+(COL)*DCELLW
	LR 1,A
	LI DORGY+(ROW)*DCELLH
	LR 2,A
	ENDM

INK	MACRO VAL
	LI VAL
	LR 3,A
	ENDM

PRINT	MACRO STR
	DCI STR
	PI DSTR
	ENDM

; --- macros: requests (the book's own) ---
; REQ dev,cmd,n   start a request with n parameters (FNBEG)
; PARB v          a one-byte parameter, v
; PARW v          a two-byte parameter, v (low byte first)
; PAYS s,w the string at s as payload, NUL-padded to w bytes
REQ	MACRO DEV,CMD,NPAR
	LI DEV
	LR 0,A
	LI CMD
	LR 1,A
	LI NPAR
	LR 2,A
	PI FNBEG
	ENDM

PARB	MACRO VAL
	LI VAL
	LR 0,A
	PI FNPB
	ENDM

PARW	MACRO VAL
	LI (VAL)&0FFH
	LR 0,A
	LI (VAL)>>8
	LR 1,A
	PI FNPW
	ENDM

PAYS	MACRO STR,WIDTH
	DCI STR
	XDC
	LI (WIDTH)&0FFH
	LR 0,A
	PI FNFIX
	ENDM

; --- commands of the FujiNet, device 70h ---
FUJI_RESET			EQU 0FFH
FUJI_GET_ADAPTERCONFIG		EQU 0E8H
FUJI_GET_ADAPTERCONFIG_EXTENDED	EQU 0C4H
FUJI_GET_SCAN_RESULT		EQU 0FCH
FUJI_SCAN_NETWORKS		EQU 0FDH
FUJI_SET_SSID			EQU 0FBH
FUJI_GET_SSID			EQU 0FEH
FUJI_READ_HOST_SLOTS		EQU 0F4H
FUJI_READ_DEVICE_SLOTS		EQU 0F2H
FUJI_WRITE_DEVICE_SLOTS		EQU 0F1H
FUJI_WRITE_HOST_SLOTS		EQU 0F3H
FUJI_GET_WIFI_ENABLED		EQU 0EAH
FUJI_GET_WIFISTATUS		EQU 0FAH
FUJI_MOUNT_HOST			EQU 0F9H
FUJI_OPEN_DIRECTORY		EQU 0F7H
FUJI_CLOSE_DIRECTORY		EQU 0F5H
FUJI_READ_DIR_ENTRY		EQU 0F6H
FUJI_SET_DIRECTORY_POSITION	EQU 0E4H
FUJI_SET_DEVICE_FULLPATH	EQU 0E2H
FUJI_GET_DEVICE_FULLPATH	EQU 0DAH
FUJI_MOUNT_IMAGE		EQU 0F8H
FUJI_UNMOUNT_HOST		EQU 0E6H
FUJI_UNMOUNT_IMAGE		EQU 0E9H
FUJI_RANDOM_NUMBER		EQU 0D3H
FUJI_SET_BOOT_MODE		EQU 0D6H
FUJI_MOUNT_ALL			EQU 0D7H
FUJI_GET_HOST_PREFIX		EQU 0E0H
FUJI_SET_HOST_PREFIX		EQU 0E1H
FUJI_COPY_FILE			EQU 0D8H
FUJI_NEW_DISK			EQU 0E7H
FUJI_GENERATE_GUID		EQU 0BBH
FUJI_STATUS			EQU 053H
FUJI_GET_DIRECTORY_POSITION	EQU 0E5H
FUJI_CONFIG_BOOT		EQU 0D9H
FUJI_BASE64_ENCODE_INPUT	EQU 0D0H
FUJI_BASE64_ENCODE_COMPUTE	EQU 0CFH
FUJI_BASE64_ENCODE_LENGTH	EQU 0CEH
FUJI_BASE64_ENCODE_OUTPUT	EQU 0CDH
FUJI_BASE64_DECODE_INPUT	EQU 0CCH
FUJI_BASE64_DECODE_COMPUTE	EQU 0CBH
FUJI_BASE64_DECODE_LENGTH	EQU 0CAH
FUJI_BASE64_DECODE_OUTPUT	EQU 0C9H
FUJI_HASH_INPUT			EQU 0C8H
FUJI_HASH_COMPUTE		EQU 0C7H
FUJI_HASH_COMPUTE_NO_CLEAR	EQU 0C3H
FUJI_HASH_LENGTH		EQU 0C6H
FUJI_HASH_OUTPUT		EQU 0C5H
FUJI_HASH_CLEAR			EQU 0C2H
FUJI_QRCODE_INPUT		EQU 0BCH
FUJI_QRCODE_ENCODE		EQU 0BDH
FUJI_QRCODE_LENGTH		EQU 0BEH
FUJI_QRCODE_OUTPUT		EQU 0BFH
FUJI_OPEN_APPKEY		EQU 0DCH
FUJI_CLOSE_APPKEY		EQU 0DBH
FUJI_READ_APPKEY		EQU 0DDH
FUJI_WRITE_APPKEY		EQU 0DEH
FUJI_DEVICE_READY		EQU 000H

; --- commands of the network devices N1:-N8:, 71h-78h ---
NET_OPEN			EQU 04FH
NET_CLOSE			EQU 043H
NET_READ			EQU 052H
NET_WRITE			EQU 057H
NET_STATUS			EQU 053H
NET_PARSE			EQU 050H
NET_QUERY			EQU 051H
NET_SET_PARAMETER		EQU 0FBH
NET_SET_PARSER			EQU 0FCH
NET_TRANSLATION			EQU 054H
NET_SET_EOL			EQU 04CH
NET_SET_INT_RATE		EQU 05AH
NET_SEEK			EQU 025H
NET_TELL			EQU 026H
NET_GETCWD			EQU 030H
NET_CHDIR			EQU 02CH
NET_USERNAME			EQU 0FDH
NET_PASSWORD			EQU 0FEH
NET_RENAME			EQU 020H
NET_DELETE			EQU 021H
NET_LOCK			EQU 023H
NET_UNLOCK			EQU 024H
NET_MKDIR			EQU 02AH
NET_RMDIR			EQU 02BH
NET_ACCEPT			EQU 041H
NET_CLOSE_CLIENT		EQU 063H
NET_SET_HTTP_MODE		EQU 04DH
NET_GET_REMOTE			EQU 072H
NET_SET_DESTINATION		EQU 044H

; --- commands of the clock, device 45h ---
APETIME_GETTZTIME		EQU 09AH
APETIME_GETTIME			EQU 093H
APETIME_SETTZ_ALT2		EQU 054H
APETIME_GET_SIMPLE_HUNDREDTHS	EQU 04DH
APETIME_GET_PRODOS		EQU 050H
APETIME_GET_SOS			EQU 053H
APETIME_GET_ISO_LOCAL		EQU 049H
APETIME_GET_ISO_UTC		EQU 05AH
APETIME_GET_GENERAL		EQU 047H
APETIME_GETTZ_LEN		EQU 04CH
APETIME_SETTZ			EQU 099H
APETIME_SETTZ_ALT		EQU 074H

; --- commands of the disks, devices 31h-38h ---
DISK_READ			EQU 052H
DISK_PUT			EQU 050H
DISK_WRITE			EQU 057H
DISK_STATUS			EQU 053H
DISK_FORMAT			EQU 021H
DISK_FORMAT_MEDIUM		EQU 022H
DISK_PERCOM_READ		EQU 04EH

; --- commands of the printer, device 40h ---
PRINTER_PUT			EQU 050H
PRINTER_WRITE			EQU 057H
PRINTER_STATUS			EQU 053H

; --- commands of the modem, device 50h ---
MODEM_CONTROL			EQU 041H
MODEM_CONFIGURE			EQU 042H
MODEM_SET_DUMP			EQU 044H
MODEM_LISTEN			EQU 04CH
MODEM_UNLISTEN			EQU 04DH
MODEM_BAUDRATELOCK		EQU 04EH
MODEM_AUTOANSWER		EQU 04FH
MODEM_STATUS			EQU 053H
MODEM_WRITE			EQU 057H
MODEM_STREAM			EQU 058H
