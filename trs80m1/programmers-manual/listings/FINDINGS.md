# What the listings turned up

Everything here was seen in the MAME `trs80fn` rig: a stock 1.774 MHz Model I with the Level
II ROM and the FujiNet card, against fujinet-pc built for RS232 from fujinet-firmware
7bcc170ac, on 2026-12-13. None of it has been seen on a real card; Rev0 isn't built yet.

## 1. Getting to BASIC with the card plugged in

* With the card's EI on (the default), the Level II ROM sees the FD1771 at 37ECh and boots
  drive 0, which is slot 1. At power-on the card asks the ESP32 for CONFIG in slot 1, so a
  Model I that is switched on lands in CONFIG.
* **To get to Level II BASIC, hold BREAK while you switch on or press RESET.** The ROM skips
  the disk boot and asks MEMORY SIZE?. Held past the moment the prompt appears, BREAK is also
  read as BREAK at the prompt, so MEMORY SIZE? is asked twice (harmless; the second answer
  counts). Held for 0.05 s at power-on, as the BASIC scenarios do, it is asked once.
* With nothing in slot 1 and BREAK not held, the Model I waits forever on a screen of `@`
  (video RAM zeros, never cleared). Hold BREAK and press RESET.
* With the card's EI switched off (CONFIG's K, its DIP switch, or `; switches 5` in the rig),
  the ROM finds no FD1771 and goes straight to MEMORY SIZE?. That also takes the printer port
  away.
* At MEMORY SIZE?, ENTER takes all of memory. TERM and WEBGET want **32511**, which keeps
  7F00h-7FFFh (the top of the stock 16K) free for their USR routine. That works the same with
  or without the card's RAM.
* `PRINT MEM` straight after ENTER gives **48340** with the card's RAM on: 16K plus the card's
  32K at 8000h-FFFFh. The top of memory, `PEEK(16561)+256*PEEK(16562)`, is then 65535. With
  the card's RAM off (`; switches 6`) it gives **15572**. With PROBE in memory it is 47849.

## 2. The pipe, from BASIC

Ports 208-210 (D0h-D2h), from `pico/common/include/fuji_pipe.h`:

| Port | IN | OUT |
|---|---|---|
| 208 D0h | the next byte from the FujiNet (when empty: the last byte again) | a byte to the FujiNet |
| 209 D1h | STATUS: 80h a byte is waiting; 01h hold off (advisory); bits 6-1 = 010110 (2Ch) | CONTROL: 08h FLUSH both ways; 40h+b turn on now; 50h+b turn off at the next reset (b: 1 RAM, 2 EI, 4 RS-232; both saved in the card's flash); 60h the card's info |
| 210 D2h | TICK: +1 each millisecond, wraps at 256 | nothing |
| 211 D3h | nothing | nothing |

* `PRINT INP(209)` with nothing waiting gives **44**. On a Model I with no card the port
  floats at 255, and (255 AND 126) is 126, not 44.
* TICK from BASIC: `PRINT INP(210),INP(210)` reads 162 then 170, because a BASIC statement
  takes several milliseconds.
* CONTROL 60h (`OUT 209,96`) puts five bytes at port 208: `M`, `1`, the saved settings, the
  settings forced off by the DIP switches, and the settings in force. PROBE shows `M1` and 7
  (everything on).
* The pipe needs no pacing from BASIC. The card's queues hold 4096 bytes each way, far more
  than BASIC can fill.

## 3. The RS-232 board, as the card answers it

From `pico/trs80m1/firmware/include/m1_uart.h`. This is the Radio Shack board's TR1602 UART
and BR1941 baud generator at ports 232-235 (E8h-EBh), present when the card's RS-232 setting
is on:

| Port | IN | OUT |
|---|---|---|
| 232 E8h | modem status: always E0h (CTS, DSR and CD all on) | reset the UART |
| 233 E9h | the sense switches: 6Fh (8 bits, no parity, one stop bit) | baud rate: high nibble send, low nibble receive; EEh = 9600 both ways (the default) |
| 234 EAh | status: 80h a byte received (DR); 40h ready to send (THRE); 07h always set | control: stored, otherwise ignored (6Ch = 8N1) |
| 235 EBh | the byte received | a byte to send |

The card hands received bytes on at the baud rate set in E9h, and never overruns the receive
register: the next byte waits until the last one is read.

What the FujiNet modem does with it (fujinet-firmware `lib/device/rs232/modem.cpp`):

* **It takes each burst of bytes as one whole command.**
  * The card passes on what the CPU sent once 5 ms go by with nothing more
    (`FUJI_LINK_MDM_US`), or once it has 64 bytes.
  * Level II BASIC sends one character every 4.6 ms at best: seven literal `OUT 235,n` in a
    row took 32 ms by TICK. In a loop (`OUT 235,ASC(MID$(A$,I,1))`) it manages one every 9 to
    12.6 ms: 227 ms for 18 characters.
  * So `ATDT...`, typed a key at a time or sent from a BASIC loop, reaches the modem as
    eighteen one-letter commands. fujinet-pc's log shows `AT Cmd: A`, `AT Cmd: T`, and so on.
  * TERM and WEBGET send every command with a 24-byte USR routine (`basic/sendstr.asm`). It
    is POKEd in from DATA lines at 7F00h and called as `X=USR(VARPTR(A$))`; Level II keeps the
    USR address at 16526-16527 (408Eh).
  * Commands also need a pause between them, or two arrive as one burst. The listings wait
    with `FOR D=1 TO 200:NEXT` after each command.
* **It answers nothing to a command.** AT, ATI, ATIP, ATNET0 and ATDT return not one byte (AT
  probe in the rig): `cmdOutput` is false while a command runs. There is no OK and no
  CONNECT, so a program dials and waits. WEBGET waits with `FOR D=1 TO 1000:NEXT`, about
  1.5 s.
* **NO CARRIER does come**, when the far end hangs up.
* **`+++` doesn't work.** The escape is compiled out (`#ifdef OBSOLETE` in
  `rs232_handle_modem`). `+++` with a second of quiet on each side, and the `ATH` after it,
  both go down the line as data: the echo server sent both back. The Model I has no way to
  hang up, because the card doesn't pass DTR on (its writes to EAh go nowhere).
* **Send ATNET0 first.** Without it the modem talks telnet (option negotiation ahead of the
  data), which a web server or a raw echo service won't want.
* **The card holds 256 received bytes, and the modem doesn't wait for it.**
  * A reply arrives from the ESP32 in one burst, and whatever won't fit in the card's 256-byte
    ring is dropped. Reading faster doesn't help, because the card hands bytes on at the baud
    rate.
  * WEBGET of a 1080-byte page printed the headers (180 bytes) and the first 76 bytes of the
    page, and never saw NO CARRIER.
  * Typing to a host that echoes is fine; pages and BBS screens over 256 bytes are cut.
    FNTEST.TXT is fine at 217 bytes with headers.
* Two Level II BASIC limits met on the way:
  * INPUT stops a string at a colon (`?EXTRA IGNORED` for `127.0.0.1:8147`), so TERM and
    WEBGET ask for HOST and PORT separately.
  * The default string space is 50 bytes, which gave `?OS ERROR` while building the GET
    request; hence `CLEAR 300`.

## 4. FujiBus on the pipe

**Packet layout:**

* Fields in order: device, command, length (two bytes, low byte first, counting the whole
  packet), checksum, descriptor, then any parameters, then any data.
* SLIP framing: C0h at each end; a C0h inside is sent as DBh DCh, and a DBh as DBh DDh.
* Checksum: add every byte, counting the checksum byte as 0, and fold each carry back in at
  the bottom. In BASIC: `S=S+P(I):IF S>255 THEN S=S-255`.
* Descriptor, low three bits: 0 none; 1-4 that many one-byte parameters; 5 one two-byte; 6
  two two-byte; 7 one four-byte. Bit 7 set means another descriptor byte follows.
* The reply comes from the same device, with command 06h (ACK) or 15h (NAK), descriptor 0,
  then the data.

**Devices** on the RS232 build: FUJINET 70h, NETWORK 71h-78h, CLOCK 45h, PRINTER 40h, MODEM
(SERIAL) 50h and DISK 31h-38h. CP/M (5Ah) is not registered. `tools/cmdcheck.py --list` lists
every command each device dispatches: 118 in all (FUJINET 57, NETWORK 29, CLOCK 12, MODEM 10,
DISK 7, PRINTER 3).

The frames below were captured on port 208 by the scenarios' `tap` step; `frames.py` decodes
them. `>` is the Model I's packet and `<` the reply.

**FUJIBUS (BASIC): the clock's GET_ISO_LOCAL**

```
> C0 45 49 06 00 94 00 C0
< C0 45 06 1F 00 37 00 "2026-12-13T21:04:03+0000" 00 C0
```

The rig's timezone is UTC. The reply's data is the text followed by its 0.

**FUJIINFO (asm)**

```
> C0 70 C4 06 00 3B 00 C0     GET_ADAPTERCONFIG_EXTENDED
< C0 70 06 F6 00 9D 00 ...    240 bytes: SSID at 0, host name at 33, fn_version at 125, IP text at 140, MAC text at 204
> C0 70 F4 06 00 6B 00 C0     READ_HOST_SLOTS
< C0 70 06 06 01 8F 00 ...    256 bytes: 8 x 32 ("SD", "fujinet.online", ...)
> C0 70 F2 06 00 69 00 C0     READ_DEVICE_SLOTS
< C0 70 06 36 01 .. 00 ...    304 bytes: 8 x 38 (host slot, mode, name[36])
```

The adapter config's layout, as field[size] offset:

| Field | Offset | Field | Offset |
|---|---|---|---|
| ssid[33] | 0 | fn_version[15] | 125 |
| hostname[64] | 33 | sLocalIP[16] | 140 |
| localIP[4] | 97 | sGateway[16] | 156 |
| gateway[4] | 101 | sNetmask[16] | 172 |
| netmask[4] | 105 | sDnsIP[16] | 188 |
| dnsIP[4] | 109 | sMacAddress[18] | 204 |
| mac[6] | 113 | sBssid[18] | 222 |
| bssid[6] | 119 | (total) | 240 bytes |

Drive slot mode bits: 01h read, 02h write, 40h mounted (LDOS mounted in slot 2 shows 41h).
Under fujinet-pc the host name is the PC's and the version reads `v1.6-3f6f67d*`.

**NETCAT (asm), each command once**

```
> C0 71 4F 1F 00 ED 02 0C 00 "N1:TCP://127.0.0.1:8147" C0    OPEN mode 12, translation 0
< C0 71 06 06 00 7D 00 C0
> C0 71 53 06 00 CA 00 C0                                      STATUS
< C0 71 06 0A 00 83 00 00 00 01 01 C0    waiting 0000, connected 1, error 1
> C0 71 57 09 00 20 05 01 00 48 C0                             WRITE 1 byte, "H"
< C0 71 06 06 00 7D 00 C0
> C0 71 52 08 00 D1 05 01 00 C0                                READ 1
< C0 71 06 07 00 C6 00 48 C0                                   "H"
> C0 71 43 06 00 BA 00 C0                                      CLOSE
< C0 71 06 06 00 7D 00 C0
```

**NETCAT (C, fujinet-lib)** sends the same commands. The library writes FLUSH (`OUT 209,8`)
before every call, and its descriptors carry two extra bits (errata L1):

```
> C0 71 4F 1F 00 F5 0A 0C 00 "N1:TCP://127.0.0.1:8147" C0    OPEN (descriptor 0Ah)
> C0 71 53 06 00 DA 10 C0                                      STATUS (descriptor 10h)
> C0 71 57 09 00 28 0D 01 00 48 C0                             WRITE (descriptor 0Dh)
> C0 71 52 08 00 E1 15 01 00 C0                                READ (descriptor 15h)
```

**WEATHER (C)**

```
> C0 71 4F 2D 00 FE 0A 04 00 "N1:HTTP://127.0.0.1:8146/WEATHER.JSON" C0    OPEN mode 4
> C0 71 FC 08 00 7A 02 01 01 C0                         SET_PARSER (channel mode) 1 1: JSON
> C0 71 50 06 00 C7 00 C0                               PARSE
> C0 71 51 06 01 CC 08 "/place" 00 ...249 more bytes    QUERY, always 256 bytes (errata L2)
> C0 71 53 06 00 DA 10 C0                               STATUS
< C0 71 06 0A 00 95 00 13 00 00 01                      19 bytes waiting
> C0 71 52 08 00 F3 15 13 00 C0                         READ 19
< C0 71 06 19 00 CD 00 "Fort Worth, Texas" 0D 0A        the value, ended with CR LF
```

The value ends with the Model I's end of line, CR LF (`FUJI_NATIVE_EOL`).

**MOUNTER (C)**

```
> C0 70 F4 06 00 7B 10 C0                       READ_HOST_SLOTS
> C0 70 F9 07 00 72 01 00 C0                    MOUNT_HOST 0
> C0 70 F7 07 01 A8 09 00 "/" 00 ...255 bytes   OPEN_DIRECTORY host 0: path, 0, filter
> C0 70 F6 08 00 A5 12 24 00 C0                 READ_DIR_ENTRY maxlen 36
< C0 70 06 2A 00 26 00 "run/" 00 ...            a directory name ends in /
> C0 70 F5 06 00 6C 00 C0                       CLOSE_DIRECTORY
> C0 70 E2 09 01 57 0B 02 00 01 "/trs80/newdos80.dsk" 00 ...    SET_DEVICE_FULLPATH slot 2, host 0, mode 1
> C0 70 F8 08 00 76 02 02 01 C0                 MOUNT_IMAGE slot 2, mode 1
> C0 70 F2 06 00 79 10 C0                       READ_DEVICE_SLOTS
```

The end of a directory is an entry whose first byte is 7Fh.

**TERM and WEBGET (BASIC): the RS-232 board's bytes**

```
out "ATNET0\r" "ATDT127.0.0.1:8146\r" "GET /FNTEST.TXT HTTP/1.0\r\nHOST: 127.0.0.1\r\n\r\n"
in  "HTTP/1.0 200 OK\r\nServer: SimpleHTTP/0.6 ...\r\n\r\nFUJINET MODEL I FNTEST OK\r\nNO CARRIER\r\n"
```

## 5. Z80 assembly

* Assemble with z88dk's assembler: `z88dk-z80asm -b -o NAME.bin NAME.asm` (INCLUDE finds the
  library files beside it).
* Programs ORG at 5200h, where LDOS's user memory starts. The firmware's `mkjv1.py` makes both
  a boot disk (`boot`, behind the card's boot sector) and a /CMD (`cmd`) from one binary.
* Booted from slot 1 there is no DOS: 402Dh still holds the ROM's JP 5000h, and the programs
  say PRESS RESET. Under LDOS, `JP 402Dh` returns to LDOS Ready.
* Put `DI` first, booted or not. The ROM's interrupt vector at 4012h is EI;RET and the card's
  INT\* is a level (the firmware's own `boot.asm` says so).
* The ROM's display routine (0033h) folds lower case to upper. FUJIINFO prints the SSID
  "Dummy Cafe" through it and the screen shows DUMMY CAFE.
* ROM 0040h reads a line: HL is the buffer and B its size; B comes back as the count, with
  carry set on BREAK.
* ROM 002Bh scans the keyboard: A is the key or 0, and BREAK is 01h.
* Both work when booted from slot 1, before BASIC is set up.

## 6. C, z88dk and fujinet-lib

* **Library:** fujinet-lib for the Model I exists only on its main branch (lib #324; not in
  5.1.1).
  * `make trs80m1` in a checkout builds `r2r/trs80m1/fujinet.trs80m1.lib` in 2 seconds with
    a local z88dk.
  * It needs PATH to include `$Z88DK/bin` and `ZCCCFG=$Z88DK/lib/config`.
* **Compile:** `zcc +trs80 -subtype=disk -D__TRS80M1__ -I$FNLIB/include -create-app -o
  build/NAME NAME.c -lndos -l$FNLIB/r2r/trs80m1/fujinet.trs80m1.lib`
  * `-D__TRS80M1__` is required; without it the build fails with `Unknown
    FUJI_BUS_CALL_ARGS`.
  * The library must be given as `-l` with its full path and `.lib`; z88dk rejects a bare
    `.lib` argument as an unknown file type.
  * The output `NAME.cmd` is a /CMD; `mkjv1.py cmdboot` makes a boot disk from it.
* **A fujinet-lib call takes a stock Model I 30-50 ms.**
  * By the tap's timestamps: four STATUS calls in about 200 ms.
  * That is long enough to miss a key pressed and released in between. MAME's natural
    keyboard holds a key for 50 ms, and C NETCAT lost every other letter.
  * NETCAT now checks the keyboard 40 times for every network check, and its scenario types
    at one key per 0.1 s.
* **z88dk's console, as linked here, writes lower case straight into video RAM.**
  * MAME's Model I video RAM keeps all 8 bits, so it shows there; a stock Model I's video RAM
    doesn't keep bit 6, so it can't.
  * The C programs upper-case anything that came from the network (`toupper`).
* **Returning from `main`:** z88dk's startup restores the entry stack and does RET.
  * Under a DOS that is the way back.
  * Booted from slot 1 there is no return address, so a C program booted alone should not
    return. The scenarios check its screen before then.
* The C programs are 8-8.5K (32-33 sectors); the assembly ones are about 2K.

## 7. LDOS, case, and the rig

* **/CMDs under LDOS 5.3.1:** run with MAME's quickload once LDOS was up, with 402Dh pushed as
  the return address LDOS would leave.
  * Both NETCAT (asm, which exits with `JP 402Dh`) and WEATHER (C, which exits with RET)
    return to LDOS Ready.
  * Copying a /CMD onto an LDOS disk image needs a host tool; none was at hand to try.
* LDOS 5.3.1 rejects 12/13/26 at Date ?; 12/13/86 is accepted.
* **Case:** a stock Model I can't type lower case, and fujinet-pc's SD (like most TNFS
  servers) is case-sensitive. That is why MOUNTER picks by number, and why the rig's web file
  is named WEATHER.JSON in capitals so it can be typed.
* **Rig cleanup bug:** the firmware's `run.sh` leaves fujinet-pc running after any scenario
  that starts its web or echo server.
  * Under `set -e`, its cleanup dies on the 143 that `wait` returns for the killed server,
    before it stops fujinet-pc.
  * `rig.sh` patches its own copy with `|| true`.

## Errata: firmware and library oddities found

**Firmware** (fujinet-firmware 7bcc170ac):

* **F1:** The rs232 modem treats each MODEM_WRITE as a whole command line, and the card
  flushes modem bytes after 5 ms of quiet. So a terminal program, or BASIC, sending a key at a
  time never forms a command. A Hayes modem gathers a command up to its CR.
* **F2:** The modem's result codes are suppressed in command mode (`cmdOutput = false` in
  `rs232_write` around `modemCommand()`). No OK, ERROR or CONNECT reach the computer; only NO
  CARRIER (and the answer-mode CONNECT) arrive.
* **F3:** The `+++` escape is inside `#ifdef OBSOLETE`. With DTR not passed on by the card
  either, a Model I can't hang up or get back to command mode.
* **F4:** The card's RS-232 receive ring is 256 bytes, with no flow control back to the
  ESP32. A longer burst (a web page, a BBS screen) is cut (`m1_card.c` modem_rx: "full: the
  modem outran the CPU").
* **F5:** MODEM_SET_DUMP, MODEM_LISTEN, MODEM_BAUDRATELOCK and MODEM_AUTOANSWER read
  `packet.param(0)` (and `param(1)`) without checking `paramCount()`. Found by reading the
  code, not by running it.
* **F6:** READ_DEVICE_SLOTS leaves the tail of the full path after the name's terminating 0
  (`book-asm-fujiinfo-0.dsk` 00 `.dsk`): the name is `strlcpy`d over the longer path.
  Harmless to a reader that stops at the 0.
* **F7:** CLOCK 54h on the flat RS232 bus is the simple-time getter. The write table's
  APETIME_SETTZ_ALT2, also 54h, can't be reached; the code's own comment says so.

**fujinet-lib** (main, 70c98d6 and later):

* **L1:** The library's internal field flags leak into the descriptor byte on the wire:
  FUJI_FIELD_DATA (08h) and FUJI_FIELD_REPLY (10h).
  * Seen as: STATUS 10h, OPEN 0Ah, WRITE 0Dh, READ 15h, OPEN_DIRECTORY 09h,
    SET_DEVICE_FULLPATH 0Bh.
  * The firmware masks the descriptor with 07h, so it works today.
* **L2:** `network_json_query` sends a fixed 256-byte QUERY payload copied from past the end
  of the query string. The tap shows `/place`, a 0, then the program's next string constants.
  The firmware stops at the 0, so the answers are right, but the library reads memory it
  doesn't own.
* **L3:** The library reads a reply only as far as its length field and leaves the closing
  C0h behind; its FLUSH before the next call throws it away. A program that mixes its own pipe
  code with the library's must FLUSH first too.
