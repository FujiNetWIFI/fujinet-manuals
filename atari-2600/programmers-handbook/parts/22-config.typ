#import "../lib.typ": *
= CONFIG

CONFIG is the cartridge's own program: baked into the cartridge firmware, served the instant the console starts fetching, because at power-up there is no network and nothing to load one from. It is the other real client, and it lives in `fujinet-config/atari-2600`, standalone: the shared CONFIG core assumes a keyboard, four device slots and kilobytes of buffers, and this console has a joystick, one device slot and 128 bytes. Feature parity with the Intellivision's --- WiFi setup, host slots, browsing, copy, the Game Lobby and boot --- on a console with no text mode at all, through the 36-column kernel of Section 6. This section is CONFIG as it is in fujinet-config `fbb9f30`, its sources copied into `listings/config/`.

#sect[Seven screens, seven banks]

#tbl((auto, auto, 1fr),
  th[Bank], th[Screen], th[Keys],
  [0], [host slots], [up and down move, FIRE mounts and browses (on GAME LOBBY, boots the Lobby), SELECT the menu],
  [1], [browser], [up and down move, left and right page, left at page 0 goes up a directory, FIRE descends or boots, SELECT the menu],
  [2], [adapter info, and the copy], [FIRE or SELECT back; the copy returns by itself, or on FIRE],
  [3], [keyboard], [the stick moves the grid, FIRE types, SELECT the menu],
  [4], [WiFi], [up and down move, FIRE picks a network, SELECT skips],
  [5], [boot], [a progress bar; FIRE dismisses a failure],
  [6], [action menu], [up and down move, FIRE chooses, SELECT closes])

Seven 2K banks and the fixed half are a 16K image; each bank carries its own copy of the library, and the fixed tail holds the trampoline, the cold stub, the sound and the frame engine, with eight bytes to spare.

#fig(grid(columns: 2, column-gutter: 8pt,
  box(stroke: 0.6pt + ink, image("../images/screens/config-hosts.png", width: 1.9in)),
  box(stroke: 0.6pt + ink, image("../images/screens/config-browse.png", width: 1.9in))),
  caption: [The host slots, with GAME LOBBY under them, and the browser, in Stella.])

#sect[What a row can say]

Every screen is on the 36-column kernel, and colour is by row. Each row takes its colour from its bank's table, `RCOLTB`, as the render store's attribute. The cartridge colours the title strip, and draws the selection bar behind the lowest row with a `>` in column 0, so a list's cursor is two `FB_TCELL`s and no screen ever says where its bar is; an open menu's `>`, lower down, wins. A name too long for its row scrolls: rest the cursor on it and, after about a second, the full name bounces through the row, pausing at each end.

SELECT opens an action menu: the hosts menu carries INFO, RENAME and WIFI; the browser's UP DIR, FILTER, INFO, COPY and COPY HERE; the keyboard's ACCEPT, CANCEL and CLEAR. The Lobby needs no menu: it is a GAME LOBBY row under the eight slots, and boots `ec.tnfs.io/atari2600/lobby36.a26`.

#sect[Almost nothing lives in console RAM]

The working directory, the filter, a pending copy's source path and the text being typed are all 256-byte strings, and all four of the cartridge's path buffers are in use:

#tbl((auto, 1fr),
  th[Buffer], th[Holds],
  [0], [the working directory --- and the SSID, during WiFi setup],
  [1], [the directory filter --- and the passphrase, during WiFi setup],
  [2], [a pending copy's source path, which has to survive browsing to a destination],
  [3], [the edit scratch: what the keyboard is typing into, so that cancelling an edit is possible at all])

Buffers 0 and 1 double up because WiFi setup happens before anything is mounted. `SEED` copies the selected buffer into the scratch to begin an edit, `COMMIT` copies it back on accept, and cancel is neither. The cold start empties all four, since they survive a restart. The console holds a cursor and a handful of flags.

The cartridge's path buffer 0 already holds the full path of the thing to boot: the browser appends the filename before it leaves, so the boot screen needs no argument, and on failure `POP` drops the filename and puts the browser back where it was.

#sect[The keyboard]

Thirty-two columns by three rows is 96 cells, and ASCII 32 to 127 is 96 characters, so the cursor position _is_ the character: `ch = 32 + row × 32 + col`, with the last cell as backspace. No shift key, no paging. The cursor is a `^` on the line under its row, because colour is per row and one cell can't be picked out. What has been typed is shown through a PATH blit, the only way to see a buffer the console cannot read back.

#shot("config-keys", w: 2.6in, caption: [CONFIG's keyboard, renaming a host slot.])

#sect[The boot screen]

The boot screen's progress bar is the kernel's band. The cartridge can't rebuild kernel code while the image is being pushed --- a transaction is out --- so the bar is a playfield mask the 6507 keeps in two zero-page bytes and opens from both sides as BOOT_PCT rises. The boot ends with a sound cue, C, E, G, C; the cue is BOOTLOCK's gap, and the swap waits for it to finish. CONFIG's stub then clears the TIA and RAM after the swap, so a game starts as at power-on (Section 12).

#sect[Building and baking]

```
cd fujinet-config/atari-2600
make            # build/config.bin, 16384 bytes
```

Its build fails a bank that grows past `$17FF` (by asking `p2bin` how many bytes landed in the mailbox's half) and prints every bank's headroom. To put a new CONFIG into the cartridge firmware, bake it with the firmware's own script, which records where the image came from:

```
cd fujinet-firmware/pico/atari-2600
FUJI_CLIENT=.../build/config.bin \
FUJI_CLIENT_ORIGIN="fujinet-config atari-2600 at fbb9f30" \
  ./build-cart.sh --bake
```

That writes `firmware/baked/fujiconfigrom.h`, which a firmware pull request carries; FujiNet Go 2600 takes the same file into its Stella.
