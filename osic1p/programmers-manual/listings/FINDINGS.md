# What writing the listings found

Found in MAME's `c1pfn` (the card's own bus code grafted into a Challenger 1P) against a
fujinet-pc RS232 build of fujinet-firmware osic1p-dev `ee1087604`, with fujinet-lib's
uncommitted osic1p tree (`~/Workspace/fnlib-osic1p`) and cc65 V2.19 `92fa7cb23`. Every
scenario passes, normal and `--async`. Nothing here was run on a real C1P.

The Programmer's Manual's Appendix B is drawn from F2-F8.

## F1. Reaching BASIC

- At D/C/W/M? press C, then RETURN at MEMORY SIZE? and at TERMINAL WIDTH?.
- BASIC says 31999 BYTES FREE: it finds RAM from $0000 to $7FFF, the 600 board's 8K plus the
  card's 24K.
- SHIFT LOCK must be down to type BASIC.
- In the ROM BASIC, `@` throws away the line being typed and `_` (SHIFT O) rubs out a
  character, so the listings use neither.
- The ROM wraps long lines at the 24-column window.
- A real C1P comes up with junk on the screen and waits for BREAK; MAME's starts at the prompt.

## F2. A POKE to the pipe takes a waiting byte (proven)

- POKETEST asks the card for INFO (six bytes) twice. With one `POKE 49664,0` between the
  request and the count, the count drops from 6 to 5 (screen `b-poketest`).
- The ROM BASIC in `basus03.u11`:
  - PEEK at $B41E is `JSR $B408; LDY #0; LDA ($11),Y`, which makes exactly one read.
  - POKE at $B429 is `JSR $B3FC; TXA; LDY #0; STA ($11),Y; RTS`. The NMOS `STA (zp),Y` reads
    the target address before writing, and with Y=0 that is the target itself.
- The tap shows `R C200 43 pc=B42F` and then `W C200 00 pc=B42F` at the same instant; the 43
  was INFO's 'C'. Each PEEK shows as one `R C200 pc=B423`.
- A POKE to 49665 (CONTROL) dummy-reads STATUS, which takes nothing.
- The fix the programs use: FLUSH first (`POKE 49665,8`), send the whole request, then read.
  Every dummy read then meets an empty pipe, and an empty GETC returns the last byte again and
  takes nothing (`pico/common/include/fuji_pipe.h:88-93`).
- WEBGET's tap shows 69 dummy reads, all reading the stale 00 or C0.
- Nothing can arrive mid-request: the FujiNet answers only after the closing $C0, and that
  POKE's dummy read comes before its write.

## F3. BASIC speed

- BASIC sends a byte about every 18 ms and reads one about every 37 ms, roughly 27 bytes a
  second; READ HOST SLOTS' 264 framed bytes take 9.6 s.
- The pipe holds 4096 bytes each way (`fuji_pipe.h:34`), so a reply always waits for BASIC.
- The `T<300` give-up count was never reached. How long it lasts on a real C1P is not measured.

## F4. CR is not a new line

- The ROM's screen output takes CR back to column 0 with no line feed. WEBGET's first version
  wrote each line over the last ("FUJINET TO A C1P.ER"); it now uses PRINT for a 13 and drops
  the 10.
- cc65's conio is the reverse: LF only moves down a row, so the C programs print `"\r\n"`.
  fujinet-lib's `testing/src/osic1p/console.c` says the same.

## F5. cc65 on the C1P

- There is no stdout `write()`, so the C programs use `cputs` and `cprintf`.
- `clrscr()` must come first: osic1p conio has no constructor and its screen pointer is 0
  until then.
- `osic1p.cfg` puts the stack at `__HIMEM__` = $8000. The programs load at $1000, so they need
  an 8K C1P with the card's RAM on; the loader's `needs` flag turns it on.
- The local cc65 links against the library defoogi built.

## F6. The keyboard

- The asm NETCAT reads keys with the monitor ROM's routine at $FD00, which waits for a key:
  text that arrives while you type shows after RETURN.
- The C NETCAT polls `kbhit()` 40 times per network look. It handled MAME's natural-keyboard
  typing; a real keyboard is untested.
- Scenario trap: `wait "> "` matched the old prompt still on screen, and keys typed during the
  listen time were lost. The scenarios now `sleep` past the listen time.

## F7. Disks and the boot track

- The ROM's D boot reads track 0 from the index: load address high then low, a page count,
  then the pages, and jumps to the address. BOOTDISK's track 0 is 3 + 512 bytes.
- A one-track `.65d` (2304 bytes) mounts and boots; the card accepts 1-80 tracks
  (`lib/media/disk/OSIDisk.cpp:25-31`, `OSIDisk.h:10-11`).
- The asm and C disks start with the firmware's loader via `mk65d.py boot`.
- INDEX: PIA $C000 bit 7 reads 0 while the hole passes, and writing 0 to $C002 bit 7 loads the
  head. It measured 200 ms on each of four turns, 300 RPM, at real speed. TICK is 8 bits,
  which is enough for a 200 ms turn.

## F8. What the FujiNet and fujinet-lib hand back

- READ DEVICE SLOTS gives only the basename: drive 2 set to `/osi/os65d33.65d` reads back
  `os65d33.65d` (`fujiDevice.cpp:1663-1667`).
- READ DIRECTORY ENTRY shortens names to `maxlen` by cutting out the middle, e.g.
  `--- Fuji...ard ---` (`util_ellipsize`, `utils.cpp:616-645`, called at
  `fujiDevice.cpp:1001`). A name cut that way can't be opened.
- fujinet-pc's `distfiles/SD/` has an empty placeholder file, which lists like a real file.
- Host names come back in lower case, which the C1P ROM can show.
- Adapter config ($C4) field offsets: SSID 0, host name 33, version 125, address text 140, MAC
  text 204.
- FUJIINFO's screen shows the screenshot build's stand-ins: HOME-NETWORK, FujiNet,
  192.168.1.42 and v1.6-ee1087604.
- **fujinet-lib over-reads the caller's buffer.**
  - `network_json_query_common` sends 256 bytes (`MAX_JSON_QUERY_LEN`) from the query pointer,
    whatever its length (`common/network_json_query.c:11`). The first WEATHER tap showed the
    bytes after "/place" going out: the program's own strings.
  - SET_DEVICE_FULLPATH and OPEN_DIRECTORY likewise send `MAX_FILENAME_LEN` (256) from
    MOUNTER's 128-byte path.
  - The firmware stops at the NUL, so the answers were right. Harmless in a program below
    $8000, but a buffer within 256 bytes of $C000 would read the floppy and pipe registers,
    which act on reads.
  - WEATHER now copies each query into a 256-byte buffer and MOUNTER's path is
    `MAX_FILENAME_LEN`. Both were re-proven in both modes, and the query now goes out as
    `/place` followed by NULs.

## F9. The bytes on the pipe

`make frames` decodes every tap; each listing below is request, then reply:

- FUJIBUS: `C0 70 F4 06 00 6B 00 C0`, then `C0 70 06 06 01 8B 00` + 256 bytes.
- WEBGET:
  - OPEN `C0 71 4F 39 00 8F 02 04 00 "N1:HTTPS://APPS.IRATA.ONLINE/OSI/MANUAL/HELLO.TXT" C0`,
    then ACK `C0 71 06 06 00 7D 00 C0`.
  - STATUS `C0 71 53 06 00 CA 00 C0`, then `… 3D 00 00 01`.
  - READ `C0 71 52 08 00 0E 05 3D 00 C0`, then 61 bytes.
  - CLOSE `C0 71 43 06 00 BA 00 C0`.
- FUJIINFO: CONTROL 08 and 60, then `C0 70 C4 06 00 3B 00 C0` with a 240-byte reply.
- asm NETCAT:
  - OPEN `C0 71 4F 20 00 02 02 0C 02 "N1:TCP://TCPBIN.COM:4242" C0`: mode 12, translation 2.
  - WRITE `C0 71 57 12 00 2C 05 0A 00 "HI THERE\r\n" C0`.
- fujinet-lib sends descriptors 0Ah, 10h, 15h and 0Dh where the book's library sends 02h,
  00h and 05h. It FLUSHes before every call and leaves each reply's closing C0 for the next
  FLUSH.
- MOUNTER: F4, F9, F7, F6 (maxlen 14h), F5, E2, F8 01 01, F2.

## F10. The C1P's line end: CR in fujinet-lib, CR LF in the firmware

Found moving the NETCATs to tcpbin.com:4242 (2026-12-22), which echoes only lines that end in
LF and answers with LF. With N1 opened in translation 2 (LF) and lines ending in CR, the
FujiNet sent `HI FROM C\r` as it was: no echo, and tcpbin hung up 15 s later. The firmware's
RS232 bus gives `busEOL()` = CR LF (fujinet-firmware osic1p-dev `lib/bus/rs232/rs232.h`), and
translation swaps the native EOL for the network's, so only CR LF becomes LF. fujinet-lib's
osic1p target says `FUJI_NATIVE_EOL "\r"`. Both NETCATs now end a line with CR LF and pass
both ways; a received LF arrives as CR LF, which their printing already handles.

## Not tested

- real hardware;
- a 4K C1P;
- the 1.97 MHz speed-up;
- the 48x12 and 32x28 layouts;
- BASIC's `WAIT 49665,128`;
- OS-65D's BASIC with PEEK and POKE (FujiNet BASIC, `basic/weather.bas`, is tested);
- any service beyond tcpbin.com:4242, raw.githubusercontent.com and apps.irata.online.
