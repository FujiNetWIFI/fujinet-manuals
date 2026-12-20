# Findings: writing and running the Programmer's Guide's code

What the book's programs and its 118 Command Reference examples turned up, at
fujinet-firmware 0688d54c1 (RS-232 build: fujinet-pc in the rig) and fujinet-config
42d1426 (channelf). Each has its evidence: a rig run (`make check`, `make refcheck`;
logs in `build/ref/NAME/run/` and `listings/build/run/NAME/`) or, where marked
**source**, a reading of the code only. Nothing here is fixed.

## In the firmware

**F1. A missing parameter stops fujinet-pc.** The shared handlers read
`packet.param(n)`, which is `_params.at(n)`; with fewer parameters it throws
`std::out_of_range`, nothing catches it, and fujinet-pc ends. Every later request
then fails with "no link". Seen for FUJI_MOUNT_HOST with none and NET_TRANSLATION
with one:

    CF: dev:70 cmd:f9 dlen:-1
    terminate called after throwing an instance of 'std::out_of_range'
      what():  vector::_M_range_check: __n (which is 0) >= this->size() (which is 0)

**Source:** the same applies to every handler that reads a parameter without
checking `paramCount()`: most of the FujiNet device's, NET_TRANSLATION and
NET_SET_HTTP_MODE (they read parameter 1, so two must be sent), the six NET file
commands (they read parameter 1 and never use it), FUJI_QRCODE_ENCODE (three),
MODEM_SET_DUMP, MODEM_LISTEN, MODEM_AUTOANSWER, MODEM_STATUS, MODEM_BAUDRATELOCK. On
an ESP32 the same throw may reset the FujiNet.

**F2. The modem never answers a FujiBus cart.** On RS-232, `systemBus::sendReplyPacket`
writes the modem device's replies raw to the port (`if (source == _modemDev->id())
{ _port->write(data, length); return; }`), not as FujiBus packets. The cart never sees
an ACK, so each of the ten modem commands ends after the cart's 5 seconds with FNERR 2.
The FujiNet still runs them (`fujinet.log`: `Modem cmd: STATUS`). **Source:**
MODEM_STREAM also calls `SYSTEM_BUS.setBaudrate()`: harmless over BoIP; on a cart's
USB link, not tried.

**F3. FUJI_WRITE_DEVICE_SLOTS drops the file names.** `FujiMediaConfig::reset(fname,
hostslot, mode)` (lib/fuji/FujiMediaConfig.cpp) sets the host slot and mode and never
copies `fname`. Rig: a table giving device slot 1 the name `hello.txt` left no
`[Mount2]` in fnconfig.ini; with the file set first by SET_DEVICE_FULLPATH, the
table's mode 2 arrived (`mode=w`) and the path stayed.

**F4. Dead RS-232 code.** `rs232Fuji::rs232_process` asks the shared `processCommand`
first, which takes every command in the shared table, so its own cases for those
never run. FUJI_STATUS always answers four zeros (rig: `00000000` with parameter 1;
the RS-232 mount-time answer is unreachable); FUJI_RESET restarts without an ACK (rig:
no reply, FNERR 1); FUJI_SET_SSID needs no parameter (rig: ACK with none). Only
FUJI_DEVICE_READY reaches its RS-232 case.

**F5. A NAK never carries data.** `sendReplyPacket` attaches data only to an ACK
(`if (ack && data)`), so the data FUJI_GET_SCAN_RESULT, FUJI_GET_DEVICE_FULLPATH and
NET_GET_REMOTE pass with an error is dropped. **Source.**

**F6. Uncleared buffers sent or used.**
- FUJI_GET_HOST_PREFIX sends all 256 bytes of a stack buffer filled only up to the
  prefix's NUL. Rig: `2F646F637300000035...`: `/docs`, NULs, then a stray 35h.
- PRINTER_STATUS's second byte, `_lastaux1`, is never set on RS-232. Rig: `00690500`.
- **Source:** NET_TELL with nothing open sends an uninitialised `offset`.
- **Source:** FUJI_SET_HOST_PREFIX copies the payload over a buffer it never clears,
  so a prefix sent without its NUL runs on into what was there.
- **Source:** NET_SET_DESTINATION builds a `std::string` from the payload up to a NUL;
  a payload without one is read past its end.

**F7. NET_GET_REMOTE ends its text with 9Bh**, Atari's end of line, on every bus.
Rig: `127.0.0.1:7001` then 9Bh. The rest of the 256 bytes is not cleared.

**F8. A UDP channel listens on the port it sends to.** `NetworkProtocolUDP::open`
binds the URL's port locally (`udp.begin(port)`), so `N:UDP://127.0.0.1:7001/` NAKs
when anything already holds 7001 (rig: beside the fixture on 7001). NET_SET_DESTINATION
wants `prefix:host:port`, the host between the first and last colon: `127.0.0.1:7001`
NAKs, `N:127.0.0.1:7001` and a NUL ACKs.

**F9. Raw disk images have 512-byte sectors, whatever NEW_DISK said.** `RawDisk`
always uses 512; NEW_DISK's sector size only sizes the file (rig: a "720 x 128" raw
disk read back 512-byte sectors). A DISK_WRITE payload shorter than the sector is not
refused: `transaction_get` returns what came, the rest is written as zeros and ACKed
(**source**). The cart's 320-byte TX buffer cannot carry a 512-byte sector; the book
uses IMD images, which NEW_DISK makes only as IBM 3740 disks, 2002 sectors of 128
(**source**).

**F10. MODEM_LISTEN with port 0 answers twice**: `transaction_error()`, then it carries
on to `transaction_success()`. **Source.**

**F11. TNFS lock and unlock are CHMOD, which the rig's tnfsd ignores.** NET_LOCK and
NET_UNLOCK then keep the FujiNet retrying for about 13 seconds (`TNFS chmod file:
"/docs/readme.txt", 444`, then `Timeout after 2000 milliseconds. Retrying` five times).

**F12. APETIME_SETTZ_ALT2 (54h) reads the time on RS-232.** `fujiClock::run_command`
tries the read list first, which has 54h (the simple 7-byte time); its set-the-zone
meaning is reached only on buses with separate read and write commands. Rig: 54h
answered `141A0C14...`, century 20, year 26.

**F13. Base64 encoding adds line feeds**: one after every 72 characters and one at the
end, counted in ENCODE_LENGTH. Rig: FUJINET encodes to 13 bytes, `RlVKSU5FVA==` and LF.

## On the Channel F cart

**C1. Five seconds for most commands.** fujimail's `txn_timeout` allows 60 s for
FUJI_MOUNT_IMAGE and FUJI_COPY_FILE, 90 s for a network OPEN, CLOSE, STATUS and READ,
and 5 s for everything else. Some of the rest can take longer: FUJI_MOUNT_ALL pushing a
cartridge image, NET_PARSE when it must fetch the document (the book fetches with
NET_STATUS first), NET file commands on a slow or silent server (F11). When the cart
gives up the FujiNet is still busy, and requests sent meanwhile are lost. Rig: NET_LOCK,
then GET_WIFISTATUS, GET_ADAPTERCONFIG, GET_WIFISTATUS: all four ended FNERR 2, and
fujinet.log shows the last three were never processed.

**C2. The TX buffer is 320 bytes**: every payload and its parameters must fit.

## In the book's sources

**B1. MAME's console-button names are swapped** (`HOLD (Button 2)` is bit 1, `MODE
(Button 3)` bit 2). The BIOS reads bit 1 as MODE (button 2) and bit 2 as HOLD (button
3), as the panel is labelled; bookdefs.inc and the rig follow the console.
fujinet-config's channelf input.inc follows MAME, so CONFIG's "back" is the button
labelled HOLD.

**B2. CONFIG's font draws lower-case a and m alike, and g and o alike** (besides 0/O,
5/S). The rig's screen reader folds those pairs.

**B3. The test library is out of date in one place.** fw `testrom/fujilib.inc` (and
CONFIG's fujilib.inc) say OPEN_DIRECTORY and SET_DEVICE_FULLPATH need the path padded
to 256 and that a short one fails. At 0688d54c1 a short one works (rig: OPEN_DIRECTORY
with the 1-byte path `/`, ACK; READ_DIR_ENTRY then gave `docs/`). The book pads anyway.

## In the rig (not the firmware)

**R1. MAME runs a transaction inside one store**, so MOUNT_IMAGE's progress bar goes
from nothing to full at once, and the cart's tick stands still during a transaction.
fujiboot's bar is drawn the way a real cart needs.

**R2. fujinet-pc restarts after FUJI_RESET only under run-fujinet** (exit 75); the rig
runs it that way.
