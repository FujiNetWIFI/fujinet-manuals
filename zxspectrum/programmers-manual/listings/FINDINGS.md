# Findings

What the two ZX Spectrum books found while their screens were captured and their programs
proven, December 2026. The rig is the card's own firmware in MAME (fujinet-firmware
`pico/zxspectrum`, the dev tree `~/Workspace/fn-zx` on 5ea66825d with uncommitted work) on a
fujinet-pc RS232 built from that tree with `FUJI_EOL="\r"` and `../../../tools/fn-shot.patch`.

None of these is fixed here: the books only report them. F-numbers come from the programs,
U-numbers from the User's Manual's screens.

`make check` (2026-12-15): 11 programs x 48K, 128K, +3 x full speed, real speed: 66 of 66
PASS (`build/results.txt`). Host load 150-270 throughout.

## Firmware and library

**F1. A tape booted on a +3 ends "Drive not ready, 10:3".** Any tape booted from slot 1,
even a lone `RET` or `10 PRINT`, ends with that report on the +3 instead of "0 OK": the +3
Loader tries drive A first, and MAME's drive A is empty. The 48K and 128K say "0 OK". Not
compared with a stock +3 loading a real cassette, so it may be the +3's own behaviour.

**F2. A loop that keeps calling the card loses key presses.** While the card's window is in,
the frame interrupt goes to the card's own 0038h handler (IM1H in its ROM), which only
returns, so the ROM's keyboard scan misses that frame; fujinet-lib doesn't disable
interrupts around a call. `c/netcat.c` without a HALT lost a key in 3 of 10 runs
("HELLO FUINET", "HELLO FUJINT"); with one `intrinsic_halt()` a loop, none in 13.
`asm/netcat.asm` HALTs for the same reason. FRAMES probably stops counting too: not checked.
The book tells programs to HALT once a loop.

**F3. BASIC can't tell a closed stream from a quiet one.** `INKEY$ #4` returns "" for both.
`INPUT #4` at the end of a page stops with "8 End of file" and leaves the stream open;
`%close #4` afterwards answers "0 OK" (checked).

**F4. LAST_K gives letters when a program is run from its tape loader**, without forcing L
mode, so `asm/netcat.asm` doesn't set it. Not tried from a line typed in K mode.

**F5. A tape booted on a +3 runs in +3 BASIC**, where `%` statements aren't the card's, so
the BASIC listings load from 48 BASIC on every model (`%tapein 2`, `LOAD ""`). Machine code
and C boot through 128 BASIC's Tape Loader and the +3 Loader without trouble.

**F6. `fuji_read_directory()` puts its end marker (7Fh) in byte 1**, as CONFIG's
`select_file.c` says in a comment; fujinet-lib's header doesn't.

**F7. `fuji_mount_disk_image()` on slot 1 returns only after the whole image has gone to
the card.** A 6.6K tape is quick; how near a 128K snapshot comes to the library's ~92 s
budget wasn't measured (see lib #337).

**U1. CONFIG's "Put it in which slot?" runs past column 32.** "Size: 4260 bytes  2026-12-"
is cut at the screen's edge (`screens/slot-pick.txt`): the date wants its own line or a
shorter form.

**U2. The NMI menu's "Save snapshot" fails without a `zx` folder on the SD.** The default
`%snapdir` is `N:SD:///zx/`; on an SD with no `/zx` the menu says "Not saved" and the card
makes no folder. The User's Manual tells readers to make one.

**U3. CONFIG's information page shows no CONFIG version of its own**, only
"CONFIG:   lib v5.1.2-dev" (`screens/info.txt`).

**U4. `%boot` on an empty slot reports "FujiNet refused"**, not the ROM's own "No boot
image": the FujiNet refuses MOUNT_IMAGE before the card is asked. The User's Manual's
reports table describes both.

**U5. The NMI button does nothing over a cartridge.** The cartridge is at 0000h-3FFFh, so
the NMI runs its own 0066h, as on an Interface 2. Probably intended; the User's Manual says
so.

## Tools and rigs

**F8. Tool traps.**
- z88dk-z80asm rejects `IP` as a label, and wants single-quoted characters (`'O'`, not
  `"O"`).
- zcc needs `-lfujinet.zxspectrum.lib`; without `.lib` it says "file not found:
  fujinet.zxspectrum".
- z88dk's `getk()` returns 10 for ENTER, and its console prints 13 as a carriage return
  only; `c/netcat.c` maps both.

**F9. Rig traps.**
- z88dk's 64-column console reads as `?` where 8x8 text is left on the screen, so the C
  programs clear the screen first.
- In 48 BASIC a letter typed in K mode is the whole keyword: type `j""` for `LOAD ""`, `V`
  for `CLS`, `B2` for `BORDER 2`.
- The 128K and +3 menus need `menu 3` before `%` statements.

**U6. Screenshot traps** (`../../tools/shoot.sh`).
- fujinet-pc's DummyWiFi associates at start-up whenever fnconfig.ini has an SSID, so the
  Wi-Fi screens need `; ini WiFi SSID` (empty) as well as `FN_SHOT_WIFI=1`.
- `%info` uses GET_ADAPTERCONFIG (not extended), whose binary fields the shot patch had to
  fill too; `fn-shot.patch` now does.
- CONFIG never writes the border, and BORDCR isn't always what the ULA shows: the shot step
  takes the border from a write tap on the ULA's port.
- The FujiNet's printout outlives fujinet-pc; run.sh clears it, and the shot rig fetches it
  before fujinet-pc goes.
