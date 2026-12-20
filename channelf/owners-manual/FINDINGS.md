# Owner's Manual: findings

Found while shooting this book's screens on the rig (`tools/shoot.sh`: MAME `chf` with the
FujiNet Videocart grafted from fujinet-firmware 0688d54c1, a private fujinet-pc RS232 from the
same commit, CONFIG from fujinet-config 42d1426, md5 a8d73eac, the same as the firmware's
`pico/roms/config-channelf.bin`). Each is listed for the people who can fix it; the book says
what happens today.

## U1. Renaming a host empties the other host slots

`channelf/src/fujicmd.inc` `CWHOSTS` sends the 256-byte host table with `FNPATH`, which
copies a NUL-terminated string and pads it with NULs. The table is eight NUL-padded 32-byte
names, so only slot 1's name goes out (`SD` and 254 NULs): every rename leaves slots 2-8
empty, the renamed one included.

Evidence: `owners-manual/screens/rename.steps` names empty slot 8 `tnfs.local`; the host
list read back afterwards is `SD` and seven `-- EMPTY --` (screen `rename-done`).
fujinet-pc's log shows READ HOST SLOTS, WRITE HOST SLOTS, READ HOST SLOTS. Fix: send the
256 bytes as they are (one `DCI FNTX`, then 256 `LM`/`ST`), not through `FNPATH`.

## U2. CONFIG's footers name buttons 2 and 3 the other way round

CONFIG (`channelf/src/input.inc`) reads console button bit $02 as HOLD and $04 as MODE, as
MAME's input names have them. The console's own BIOS reads bit $02 as MODE: at Hockey's S?
prompt, $02 brings up M? and $04 does nothing (MAME, sl31253, 2026-12-19). Fairchild's 1976
booklet ("Push 2 to select a game motion. An M? will appear") and the veswiki Port page
agree. So on a real console the footers' `MODE:` means button 3, which is marked HOLD, and
CONFIG's page-down "HOLD" is button 2, marked MODE. The book names buttons by number and
label and says so where it matters.

## U3. Lowercase a and m, and g and o, look the same

CONFIG draws lowercase as its capital squashed into four rows (`tools/mkfont.py`), and
A/M and G/O squash to the same dots: `apps.irata.online` reads `mpps.irmtm.online`,
`diller.org` reads `diller.oro`. This matters most in a password, where the screen is how
you check what you typed.

## U4. Adapter information only from a folder

The twist to the left shows FUJINET INFO from a folder listing only (`browse.inc`), not from
the host list or the WiFi screens.

## U5. On the keyboard, the stick moves only up and down

`edit.inc` moves left and right with buttons 1 and 2 (EV_PGUP/EV_PGDN); tilting the knob left
or right does nothing, though the knob is what a player reaches for.

## U6. No release build and no cart update path for the Channel F board

fujinet-firmware has no `platformio.release-FUJIVERSAL-CHANNELF.ini`, so no FujiNet firmware
for this board is in a release, and `fujiversal-channelf` is still open on issue #2534: the
S3 firmware does not embed the cart's firmware and the pinmap declares no RP2040 RUN/BOOTSEL
pins (the board wires them to S3 IO4/IO5). Until both are done the cart chip can only be
programmed over SWD.

## In the games

Found playing every Channel F game on apps.irata.online through every screen, against servers
built from source (`games/`, `games/NOTES.md` has each one's evidence: shots, logs, source
lines).

- **G1. All seven games swap buttons 2 and 3, as CONFIG does (U2):** each client's
  `input.inc` reads port 0 as `TIME $01, HOLD $02, MODE $04, START $08` (MAME's names). Their
  footers' MODE is button 3 (marked HOLD), their HOLD button 2 (marked MODE).
- **G2. None has a way back to CONFIG;** a power cycle is the only way.
- **Battleship:** titles and win messages cut at 19 letters ("WAITING FOR EVERYON"); the
  four-seat roster cuts bot names ("CLYD BO"); a stray "5" over "E" down the right edge during
  the countdown; an illegal turn of a ship gives only a tone.
- **5 Card Stud:** table names in the lobby come out in squashed lower case, where a reads as
  m; the name is lower-cased before it is sent ("Ace" arrives as `ace`); a short push of the
  plunger while the client polls is lost.
- **Texas Hold'em:** the move list is cut at the screen's edge ("RAISE 30 R").
- **Fujitzee:** table names run into the player count ("AI ROOM - 4 BOO / 6"); the waiting
  room's prompt is cut ("WAITING FOR EVERYONE TO"); the game-over screen lasts the server's
  5 seconds, shorter than the client's ~6-second poll, so it can be missed.
- **FujiBarrage:** the waiting room's foot says "HOLD SETUP", but button 3 (marked HOLD)
  leaves the room; "PEOPLE MAYHE" is cut in the room list.
- **M.U.L.E.:** the name wheel loses short presses made during a redraw.
