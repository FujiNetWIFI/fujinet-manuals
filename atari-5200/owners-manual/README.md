# FujiNet 5200 — Owner's Manual

The user's book for the **FujiNet Atari 5200 cartridge** (second edition,
Rev. B, December 2026): what is in the box, the cartridge's lights, buttons
and sockets, a short picture-book account of how a console that can only
*read* a cartridge gets on the network, putting it in and powering it (with
the four-port console's USB-C warning), the controller in the FujiNet menu
(with a keypad overlay), WiFi and the on-screen keyboard, hosts and the
browser, loading games and which kinds load, copying, INFO and the web
control panel, the Game Lobby, the FujiNet network games (5 Card Stud, Texas
Hold'em, Battleship, Fujitzee, Fujirkle), quick starts and quick references
for M.U.L.E., FujiBlast and FujiBarrage, maintenance and firmware updates, a
Troubleshooting Checklist and a Parts List, with a record page and a Quick
Reference at the back.

It covers the same ground as the [2600 Owner's Manual](../../atari-2600/owners-manual/),
and leaves the technical material to the
[Programmer's Handbook](../programmers-handbook/).

It is typeset after the 1982 *ATARI 5200 Owner's Manual* (archive.org item
`atari-5200-owners-manual-1982`; the scan is too big for this repository),
in the house style the Programmer's Handbook already sets: a 5 × 7 in booklet
on warm paper with a faint graph grid, Helvetica throughout, numbered heads in
blue-violet hung to the left of the text, pictures on lilac bands, bold step
numerals, black key labels lettered in the controller's colours, a keypad
overlay, a Symptom / Probable Cause and Remedy checklist, and black covers
with the rainbow stripe.

## Building

Requires [Typst](https://typst.app) 0.14 or newer.

```sh
make            # -> fujinet-owners-manual-5200.pdf
make watch      # rebuild on save
make preview    # a PNG per page at 110 ppi, into preview/
make check      # quoted screen words in the sources, stranded lines, fonts, pages % 4
make images     # re-render the cartridge, console and controller (numpy, Pillow, git)
make shots      # re-capture every screen (MAME, fujinet-pc, Go, the network)
make check-library  # every file the book names is on apps.irata.online
make library    # list the online folders the book names (TNFS)
make check-library
make wiki       # rebuild the wiki edition's images
```

The book compiles with `--ignore-system-fonts`.

## Fonts

| Font | Use | Source |
|---|---|---|
| Helvetica (Regular, Bold, Oblique, Bold Oblique) | everything | vendored, as the Programmer's Handbook |
| ITC Avant Garde Gothic | the round-zero "5200", the How It Works numerals | same |
| Source Code Pro | file names, `fnconfig.ini` | SIL OFL |

## Pictures

Nothing is photographed; see [FIGURES.md](FIGURES.md).

- **The cartridge** is the hardware repo's own printed shell
  (`fujinet-hardware/ATARI-5200/FujiNet-5200-Rev0/case/FujiNet-5200-Shell.scad`,
  hw #75 and #76, read with `git show`, nothing written there).
  `tools/make_cart.py` has OpenSCAD export its two halves, the RESET plunger
  and the board in place, turns them into the book's frame, and adds what
  shows through the shell: the lights in their windows, the service
  buttons, the USB-C socket and the microSD slot, the screw heads, and a
  label in the 66 × 34 mm recess. The label is the book's own design; none
  is published.
- **The console and the controller** are parametric (`tools/make_a5200.py`):
  a CX5200 four-port with its silver band, slot, vents, storage lid, POWER
  switch and numbered jacks, and a CX52 with its keypad, START / PAUSE /
  RESET, stick and two buttons a side.
- `tools/views.py` names every view and runs `tools/stl2png.py` (from the 2600
  book, taught to report where named model points land), so `figs.typ` hangs
  each label's leader on the part it names.
- **Screens** are MAME captures on the FujiNet cartridge model
  (`~/Workspace/mame-a5200`), walked by `emu/walk.lua`, which waits for each
  screen's own words before the next key and checks the screen before its
  snapshot. CONFIG is the image the firmware bakes in (`tools/unbake.py`);
  the Lobby and the games are the **published** images (`emu/pub.sh`), each
  with only its server address pointed at the bench (`tools/patchurl.py`).
  `emu/bench.sh` runs the book's own fujinet-pc (BoIP 9953, web 8053, run
  dir `~/Workspace/fnpc-5200-owners`, reset to `fnconfig.book.ini` at every
  start; built from fujinet-firmware `origin/master`), the five card-game
  servers on 8791–8795 (FujiNetWIFI/servers `origin/main`), the Lobby on
  8796 (`emu/rooms.sh` posts its rooms), FujiBlast on 8797, FujiBarrage on
  8798 and M.U.L.E. on 8799 (stream 9902), each built from its repo's
  `origin/main`. Never the public servers. M.U.L.E.'s month screens are its
  own offline test scenes (`emu/mule.sh`).

## Intended behaviour, and errata.md

The book describes the cartridge **as it is meant to work**. Where today's
sources do something else — a Lobby join that overwrites host 8, card games
that look for the Lobby on another host, two game ports not yet committed —
the difference is listed in [errata.md](errata.md) with the file and line.

## Sources of truth

| Source | Repo / path | Revision |
|---|---|---|
| CONFIG | `fujinet-config/atari5200`, as baked into the firmware | `7aa38dc` |
| Cartridge firmware, formats, MAME device | `fujinet-firmware/pico/atari-5200` | `b87a37949` (origin/master `689f2242a`) |
| Adapter firmware (hosts, web panel, `fnconfig.ini`, ROM formats) | `fujinet-firmware` | `689f2242a` |
| Hardware, Rev0, and its shell | `fujinet-hardware/ATARI-5200/FujiNet-5200-Rev0` | `462beb1` |
| Game Lobby | `fujinet-lobby` (`clients/`, `server/`) | `7649f88` |
| 5 Card Stud | `fujinet-5cardstud` | `0bc68a1` |
| Texas Hold'em | `th-5200` worktree, uncommitted | `a7b2a80` + changes |
| Battleship | `fujinet-battleship` | `b8eb30a` |
| Fujitzee | `fujinet-fujitzee` | `d148df4` |
| Fujirkle | `fk-5200` worktree, uncommitted | `678f8b0` + changes |
| M.U.L.E. | `fujinet-multiplayer-mule/clients/mekkogx/src/atari5200` | `927c84e` |
| FujiBlast | `fujinet-fujiblast` (`src/atari5200`, `server/`) | `bdeba3a` |
| FujiBarrage | `fujinet-fujibarrage` (`src/atari5200`, `server/`) | `b033666` |
| Card-game servers | FujiNetWIFI/servers `fujinet-game-system` | `f81df83` |
| MAME with the FujiNet cartridge | `mame-a5200` | `533800328a2` + the #2563 graft |
| Online library | `apps.irata.online` (TNFS), listed 2026-12-01 | — |
| The live Lobby's 5200 rooms | `lobby.fujinet.online/view?platform=atari5200`, 2026-12-01 | — |
| Style reference | `../learn/atari-5200-owners-manual-1982/` | — |

FujiNet is not affiliated with Atari. "Atari" and "5200" are trademarks of
their owner; "M.U.L.E." and "RealSports Football" are trademarks of their owners.
