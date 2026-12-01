# Owner's Manual — where the sources differ from the book

The manual is written to the **intended** behaviour of the FujiNet 5200
cartridge (Thom's rule for the owner's manuals, set with the 2600's): what the
on-screen hints, the READMEs and the hardware design promise. Every place the
current sources do something else is listed here, with the file and line, so
it can be fixed in the source (or the book changed). Paths are relative to
`~/Workspace`; revisions are in README.md.

Second edition (Rev. B), sources as of **2026-12-01**. Items the first edition
listed (2026-10-30) keep their numbers; resolved ones are at the end.

## CONFIG (`fujinet-config/atari5200`, `7aa38dc`, as baked into fujinet-firmware `689f2242a`)

| # | Source | It does | The book says | Fix |
|---|---|---|---|---|
| C2 | `atari5200/fujiin.c:13,15`, `atari5200/README.md:48` | Calls `TRIG0` the "top fire" and `SKSTAT` bit 3 the "lower fire". `TRIG0` is the **bottom** button (MAME's a5200 inputs; the 1982 Owner's Manual: "the bottom buttons are the fire buttons") | Bottom button = `#` = open; top button = `*` = back (§5): what the code does | Comments and README only |
| C3 | `atari5200/fujiedit.c:38-45` | The keyboard holds `$20`–`$5F`; CASE lowers A–Z only, so `` ` { \| } ~ `` cannot be typed | Says so, and points to the web panel and `fnconfig.ini` (§6, §10) | Add a row for `$60`–`$7E` |
| C4 | `atari5200/st_lobby.c:50` | PLAY GAME LOBBY now loads `apps.irata.online:/ATARI-5200/FUJINET/lobby.a52` (`constants.h:40-41`, #395). If apps.irata.online is in no host and all eight are full, it overwrites host 8 | Host 8 documented (§11) | — |
| C5 | `atari5200/fujiraw.c:59-62` | A FujiNet refusal (NAK) leaves ERR at 0, so it shows as `ERROR 00` | Not mentioned | Show NAK as its own code |
| C6 | `atari5200/st_copy.c:1-11` | Copies one file; a game's `.CFG` sidecar is not copied with it | Says so (§9) | — |

## The cartridge and its firmware (`fujinet-firmware` `689f2242a`; `pico/atari-5200` last changed `b87a37949`, #2566)

| # | Source | It does | The book says |
|---|---|---|---|
| F1 | `lib/media/rom/Atari5200ROM.h:17`, `lib/device/rs232/RS232ROMFormats.h:21-32` | ROMFactory (#2318) claims only `.a52` for the 5200. A `.bin` or `.rom` is offered to the other consoles' formats first (a 2600 or Intellivision size may claim it); `.car` is claimed by none (CONFIG: `?NOT A CARTRIDGE IMAGE`). A `.car` header inside an `.a52`, and a `.cfg` sibling, are still honoured (`Atari5200ROM.cpp:14-41`) | "5200 games end in .A52; rename .BIN, .ROM or .CAR" (§8, §21) |
| F2 | `pico/atari-5200/firmware/src/fuji_cart.c:2-3` | No reset line: a console power cycle is the only way back to CONFIG | Documented as the way back (§5, §8, §21) |
| F3 | `pico/atari-5200/firmware/src/fuji_cart.c:85`; `src/fujinet.c:68-69` (#2566) | The red light blinks (~4 Hz) while an image streams in, stays on once it is handed over, off at power-off | "Game light": blinking while loading, then on (§2, §8) |
| F4 | `data/webui/config/` | Still no `fujiversal-atari5200.yaml` (only `BUILD_RS232.yaml`, `fujiversal-o2.yaml`); the web panel falls back to the RS232 one | Web control panel described generally (§10) |
| F5 | `include/pinmap/fujiversal-atari5200.h:25-27` | microSD card-detect (IO42) still unused ("until its polarity is confirmed") | — |
| F6 | `pico/atari-5200/firmware/include/a52_cart.h:42` | Still calls pin 26's sense a "12 V-safe divider"; Rev0's pin 26 is 5 V (hardware README Firmware follow-ups). The pinmap's PROVISIONAL note is fixed | — |
| F7 | `lib/hardware/fnPicoUpdater.h:4-17`; `build_firmwarezip.py:91` (#2535) | One `fujinet-FUJIVERSAL-ATARI5200-<ver>.zip` updates both chips: the flasher writes the ESP32, the next boot pushes the cart image over PICOBOOT. A flasher run erases NVS, and may replace `/fnconfig.ini` in flash with the zip's filesystem image; the SD copy (`lib/config/fnc_save.cpp:268-271`) is loaded first at boot (`fnc_load.cpp:47-52`) | §20: one file, the FujiNet Flasher, "can clear the settings kept inside the cartridge"; the card's copy restores them. **Verify on a Rev0** which settings survive a flasher run with no card |

## The Game Lobby (`fujinet-lobby` `7649f88`; published `apps.irata.online:/ATARI-5200/FUJINET/lobby.a52`, md5 `35469ec6…`)

| # | Source | It does | The book says |
|---|---|---|---|
| L1 | `clients/src/main.c:854-864` | Joining a table reuses a host that already holds the game's host; otherwise it **overwrites host 8**, not the first `(EMPTY)` one | Not mentioned |
| L2 | `clients/src/main.c:1013-1027` | `*`, the top button or RESET at the list of games goes straight to CONFIG, without asking (the MSX build asks) | "back to the FujiNet menu" (§11) |
| L3 | `ec.tnfs.io:/atari5200/fbs.a52` | Is **5 Card Stud** (md5 `87d826bc…`, the same as `fcs.a52` and irata's `Five Card Stud.a52`); the real Battleship is `0a0d3ad3…`. The live Lobby's 5200 Battleship tables point there, so they start 5 Card Stud | Battleship's tables in the Lobby (§11, §14) |
| L4 | `fcs-5200/src/atari5200/util.c:116-135`; `bs-5200/src/atari5200/fujinet.c:109-166`; `fujinet-fujitzee/src/atari5200/fujinet.c:160-181`; Hold'em's published image | The card games' quit looks for the Lobby on **ec.tnfs.io** (`/atari5200/lobby.a52`, an older build, md5 `99773db0…`), not CONFIG's apps.irata.online. Only if ec.tnfs.io is already in a host (a Lobby join puts it in host 8) does it work; otherwise 5 Card Stud, Hold'em and Fujitzee say `LOBBY NOT AVAILABLE` and go to CONFIG, and Battleship says `ADD EC.TNFS.IO IN CONFIG` and stays at its table list | "leave the game, for the Lobby" (§12–15); §21 row for `LOBBY NOT AVAILABLE` |
| L5 | live Lobby, `lobby.fujinet.online/view?platform=atari5200` (2026-12-01) | Card-game clients are served from `ec.tnfs.io:/atari5200/`, M.U.L.E., FujiBlast, FujiBarrage and RS Football from apps.irata.online; Fujirkle is not listed | Table in §11 |

## The games

| # | Source | It does | The book says |
|---|---|---|---|
| G1 | `th-5200` (branch `add-atari5200` = `a7b2a80`, 11 files uncommitted) | The Texas Hold'em 5200 port is still not committed anywhere; the published `/ATARI-5200/FUJINET/Texas Hold'em.a52` (md5 `cebfb2ab…`, rebuilt 2026-11-30 with the stick fix) was built from this tree | Full section (§13) |
| G2 | `fk-5200` (`678f8b0`, 8 files uncommitted) | The Fujirkle 5200 port is uncommitted, **not published**, and not in the Lobby | Section with a "not yet in the library" note (§16) |
| G3 | `bs-5200/src/screens.c:353-354`, `src/atari5200/fujinet.c:108-166` | `5` at the table list tries the Lobby; when it is missing, Battleship stays at its table list (see L4) | "leaves Battleship for the Lobby" (§14) |
| G4 | `bs-5200/src/atari5200/vars.h:78`; `fujinet-multiplayer-mule/clients/mekkogx/Makefile:634` (`BACK_KEY_NAME "LOWER FIRE"`); `fujinet-fujitzee/src/atari5200/osk.c:93-94`; `fk-5200/src/atari5200/vars.h:107-116`; every port's `input.c` header | The ports call `TRIG0` "top fire" and `SKSTAT` "lower fire", so hints such as `press LOWER FIRE to rotate` and M.U.L.E.'s `LOWER FIRE RUBS OUT` name what is physically the **top** button | Describes the physical buttons; §14 notes the screen's wording |
| G8 | `fujinet-fujitzee/src/atari5200/input.c:97-114` | Each game maps the keypad differently (Fujitzee `1`/top = help, `PAUSE`/`*` = menu; 5 Card Stud `PAUSE` = help; Hold'em `PAUSE` = menu; Battleship `RESET` = nothing) | Each section has its own chart; the Quick Reference summarises |
| M1 | `fujinet-multiplayer-mule` `927c84e`, `clients/mekkogx/src/main.c:240-247` | The title shows for ~0.75 s and needs no press; from the Lobby the table list is skipped; `*` in the colony room leaves at once (in a game it asks) | As the code (§17) |
| B1 | `fujinet-fujiblast` `bdeba3a`: `src/screens.c:147`; `src/atari/plat.c:49-53` | The waiting room's footer says `ESC: LEAVE    M: SOUND` on the 5200 (no ESC or M: `*` leaves, `#`/PAUSE is sound). The title says `*: LOBBY`, but `*` there goes to CONFIG (`fuji_a5200_config()`). The room list has no way out | "`*`: leave … At the title, back to the FujiNet menu" (§18); the waiting-room picture shows the footer as it is |
| R1 | `fujinet-fujibarrage` `b033666`: `README.md:150-151`; `src/layout.h:181-287` | The README's 5200 table says "Top button: Shoot, Lower button: Next weapon" (the code's names); physically the **bottom** button shoots and the top one is the next weapon (`src/atari5200/input.c`). The 5200 defines no `QUIT_HINT`: the title and the room list have no way back to CONFIG | The physical buttons (§19) |
| R2 | `fujinet-fujibarrage` `src/play.c:613-621` | `#` with no items owned plays the error cue and opens nothing | "With none, it beeps" (§19) |

## Hardware (`fujinet-hardware`, `ATARI-5200/FujiNet-5200-Rev0`, `462beb1`)

| # | Source | It does | The book says |
|---|---|---|---|
| H1 | `case/FujiNet-5200-Shell.scad` (hw #75, #76) | The shell exists: two printed halves and a RESET plunger, 114 × 104.5 × 19.8 mm, a 66 × 34 × 0.4 mm label recess, open light windows (Ø3.0 status, Ø2.0 game), a microSD finger notch, seven M3 × 16 countersunk screws. No label artwork is published | Renders made from the shell's own STLs (`tools/make_cart.py`); the label is the book's own design |
| H3 | `README.md:183-186` | The original four-port (CA018087) feeds the cart from VR1, a 0.5 A 78M05 shared with the console; a WiFi burst can pull it into current limit. The universal boards (CA020108, CA021374) feed the cart from the adapter | **WARNING** in §1 and §4, Quick Reference: every four-port console uses a USB-C charger (an owner cannot easily tell the two four-port boards apart) |
| H4 | `README.md:280-282` | Power-on race: USB-C before the console avoids it | "Plug the charger in before you turn the console on" (§4) |
| H5 | `case/case-spec.md:98-110` | Five VERIFY items remain for the shell (slot, prongs, edge depth, height, orientation); the v2 fit gauge's result is not recorded | Drawn as designed |

**To verify on a built Rev0** (the board was verified in a real 5200 on
2026-11-30; none of these is recorded yet): what RESET (SW1) does in the
middle of a game (the book: restart the cartridge, then power-cycle); the
microSD card's orientation (the book: contacts first, printed side toward the
label); that the two lights show through the shell's windows; console-only
power on a two-port and a universal four-port; which settings survive a
flasher run without a memory card (F7); the keypad overlay card's size
against a real CX52 (it is drawn, not to scale).

## Resolved since the first edition

| # | Was | Now |
|---|---|---|
| C1 | CONFIG never set `CONSOL` bit 2, so the stick read held down on a real console | Fixed in fujinet-config #411 (`atari5200/fujiin.c:14,36`), baked by fw #2557; the card games, the Lobby, FujiBlast, FujiBarrage and M.U.L.E. all set it. The §19 "joystick does nothing" row is gone |
| C4 (old) | PLAY GAME LOBBY booted `ec.tnfs.io:/atari5200/lobby.a52`, which did not exist | The Lobby is built (fujinet-lobby #30, #39) and published on apps.irata.online (see C4, L1–L5) |
| G5 | Quit tried a Lobby that did not exist | Now finds one, but on ec.tnfs.io only (L4) |
| G6 | No game server listed a 5200 client | servers `f81df83` (2026-11-21) lists them; M.U.L.E., FujiBlast and FujiBarrage list theirs |
| G7 | M.U.L.E.'s published image was built from unpushed commits | Pushed; the published `mule.a52` (md5 `8bd39a89…`) is origin/main `927c84e` |
| H2 | Rev0 not built | Built by JLCPCB and verified in a real 5200 (README Status, 2026-11-30) |
| — | Super Cart bank switches were slow on the real cart (M.U.L.E. black screen) | fw #2563 (O(1) switch); M.U.L.E. and FujiBarrage also switch from RAM. §20 and §21 tell owners of older cartridges to update |

## The bench (not the product)

- Every screen is a capture of the **published** image (fetched over TNFS by
  `emu/pub.sh`) with only its server or Lobby address pointed at the bench
  (`tools/patchurl.py`), against servers archived from each repo's
  origin/main. CONFIG is the bytes baked into firmware `689f2242a`
  (`tools/unbake.py`). Fujirkle, unpublished, is `fk-5200`'s own build.
- M.U.L.E.'s month screens are its offline test mode (the game's
  `screenshots/scenes/*.scen`, run on the published image), so the names and
  numbers are made up.
- The Lobby's join loads from the bench's memory card too fast to catch its
  `Loading` line; the hand-over itself was checked (Lobby → FujiBlast →
  `ROOM BLAST4`, host, `WAITING FOR PLAYERS`).
- Interrupting a load (MAME closed mid-image) left the next CONFIG run with a
  blank host list once; a re-run was clean. Bench only.

## Other manuals

- `atari-5200/programmers-handbook/parts/01-unpack.typ:6` says the ESP32-S3 is
  joined "over a USB cable"; Rev0 is one board (the S3 is the USB host on
  IO19/20, `fujinet-hardware/.../README.md:19`).
