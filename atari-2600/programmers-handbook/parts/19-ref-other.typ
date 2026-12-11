#import "../lib.typ": *
= Command Reference: Disk, Printer, Clock, Modem

The mailbox is a transport, not a translator: whatever byte goes into the DEVICE register goes on the wire. Beyond the FUJI and network devices, the RS232 build answers four more --- disks, a printer, a clock and a Hayes-style modem. Only the clock is exercised by a program in this handbook; the others are reachable capability, documented as such, their behaviour transcribed from the RS232 handlers.

#sect[Disk --- devices `$31`--`$38`]

Eight disk devices, `$31` plus the drive number. On this build every sector is 512 bytes and the offset is `sector` × 512. Read and write name the sector in the first parameter; without it the command is a NAK.

#cmd("DISK_READ / DISK_WRITE / DISK_PUT", code: "$52 / $57 / $50", dev: "$31", nparam: "1",
  params: [the sector number, as one two-byte parameter],
  payload: [WRITE and PUT: 512 bytes], reply: [READ: 512 bytes; WRITE and PUT: ACK],
  asm: "        lda     #DSKDEV         ; disk 1
        sta     FNDEV
        lda     #$52            ; READ
        sta     FNCMD
        lda     #1
        sta     FNNPR
        jsr     FNBEG
        lda     SECLO
        ldx     SECHI
        jsr     FNPW
        jsr     FNGO
; 512 bytes at FNRPLY, one slice",
  bas: " dev = DSKDEV
 cmd = $52
 npar = 1
 gosub fnbeg
 FNTX = 2
 FNTX = seclo
 FNTX = sechi
 gosub fngo",
  [With no image mounted, READ answers NAK.])

#cmd("DISK_STATUS", code: "$53", dev: "$31", nparam: "0",
  reply: [4 bytes: the drive status (density, sides, write protect), the controller status inverted, `$E0`, 0],
  [A real status now: the first edition's build sent `$53` into the write path. A parameter, if sent, is ignored.])

#cmd("DISK_PERCOM_READ / DISK_FORMAT / FORMAT_MEDIUM", code: "$4E / $21 / $22", dev: "$31", nparam: "0",
  reply: [PERCOM_READ: a 12-byte geometry block, worked out from the mounted image; the FORMATs: NAK],
  [PERCOM_READ answers NAK with no image mounted. Nothing on this bus formats an image, so both FORMATs refuse; `PERCOM_WRITE` (`$4F`) is gone.])

#sect[Printer --- device `$40`]

#cmd("PRINTER_WRITE / PRINTER_PUT / PRINTER_STATUS", code: "$57 / $50 / $53", dev: "$40", nparam: "0 / 0 / 1",
  params: [STATUS: byte, request type, required (without it, a NAK) but ignored],
  payload: [WRITE and PUT: the bytes to print, fewer than 255],
  reply: [WRITE and PUT: ACK; STATUS: 4 bytes],
  asm: "        lda     #PRNDEV
        sta     FNDEV
        lda     #$57            ; WRITE
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        ldy     #0
P1:     lda     LINE,y
        beq     P2
        sta     FNTX
        iny
        bne     P1
P2:     jsr     FNGO",
  bas: " dev = PRNDEV
 cmd = $57
 npar = 0
 gosub fnbeg
 for l = 0 to line_length - 1
 FNTX = line[l]
 next
 gosub fngo",
  [Output goes to a paper file on the adapter, retrieved through its web interface, in whatever printer emulation is configured: the Atari printers, the Epsons, the Heathkit H-25 and the rest. A disabled printer does not reply at all, and the cartridge reports a timeout.])

#sect[Clock --- device `$45`]

Present when APETime is enabled in the adapter's configuration, which it is by default. Reads come in many formats, and every text answer ends in a NUL; a parameter of 1 on a read selects the alternate zone set by `SETTZ`.

#cmd("GETTIME / GET_ISO_LOCAL / GET_ISO_UTC", code: "$93 / $49 'I' / $5A 'Z'", dev: "$45", nparam: "0",
  params: [optional byte: 1 = the alternate zone],
  reply: [GETTIME: 7 bytes, binary; the ISO forms: `2026-09-15T20:45:31+0000` and a NUL],
  asm: "        lda     #CLKDEV
        sta     FNDEV
        lda     #CKISOL
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG
        jsr     FNGO
        lda     #3              ; the date, ten characters
        ldx     #0
        ldy     #10
        jsr     FNRRPL",
  bas: " dev = CLKDEV
 cmd = CKISOL
 npar = 0
 gosub fnbeg
 gosub fngo
 FNH_TROW = 3
 for l = 0 to 9
 FNH_TCHR = FNRPLY[l]
 next
 gosub fnend",
  [Section 13 shows both. The other formats: `GET_PRODOS` (`$50`, 4 bytes), `GET_SOS` (`$53`, text), `GET_SIMPLE_HUNDREDTHS` (`$4D`, 8 bytes), `GET_GENERAL` (`$47`, the zone string), `GETTZ_LEN` (`$4C`), and `GETTZTIME` (`$9A`).])

#cmd("SETTZ", code: "$99", dev: "$45", nparam: "0",
  payload: [a POSIX zone string, such as `CST6CDT`],
  reply: [ACK],
  [Sets the zone the local-time reads use; an empty string is a NAK. `SETTZ_ALT` (`$74`) and `SETTZ_ALT2` (`$54`) set the alternate zone the reads select with a parameter of 1.])

#sect[Modem --- device `$50`]

A Hayes-style virtual modem that dials TCP instead of phone lines: `ATDT host:port` opens a socket, `ATNET1` runs the session through telnet negotiation. Ten packet commands configure and poll it; the character stream itself is unframed. Reachable but unexercised on this console.

#cmd("MODEM_STATUS / MODEM_WRITE / MODEM_STREAM", code: "$53 / $57 / $58", dev: "$50", nparam: "1 / 0 / 0",
  params: [STATUS: byte, ignored but required],
  payload: [WRITE: an AT command line, or data once connected],
  reply: [STATUS: 2 bytes, the second carrying the handshake bits (`$CD` connected with data, `$CC` connected idle, `$00` idle); WRITE: ACK; STREAM: a 9-byte baud table],
  [The other seven --- `CONTROL` `$41`, `CONFIGURE` `$42`, `SET_DUMP` `$44`, `LISTEN` `$4C`, `UNLISTEN` `$4D`, `BAUDRATELOCK` `$4E`, `AUTOANSWER` `$4F` --- configure the virtual modem. Disabled in the configuration, it does not reply.])
