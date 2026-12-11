# Battleship for the Atari 2600

A 6502 client for the [Battleship server](https://battleship.carr-designs.com/),
running over the FujiNet cartridge mailbox from the 2600 bring-up at
`fujinet-firmware/pico/atari-2600`, in the `?bin=1&v=2` wire format the
Intellivision, Astrocade, Arcadia and Channel F ports share.

**Every board on screen at once, on the cartridge's 36-column kernel.** The
picture is the cartridge's: it writes Omegamatrix's 36-character kernel as
code, with this client's rows as its operands, and serves it as banks the
console runs a frame at a time (`fujinet-firmware` #2641). The board cells
are this client's own glyphs, handed to the cartridge once at the cold start
(#2646). Fourteen rows of thirty-six columns, full names, a fleet for every
seat, and the server's own words.

```sh
make                # build/battleship.bin, 32768 bytes
make run            # in a window (MAME)
make harness        # the MAME harnesses parse
```

`build.sh` needs Macroassembler AS and the firmware tree, and the image needs
firmware with `FN_BLIT_K36`, `FN_BLIT_K36BG` and `FN_BLIT_K36GLYPH`
(`fujinet-firmware` master from bddc0aa42, the Go 2600 desktop from
v0.13.0). On older firmware the first frame jumps into a kernel bank that is
not there.

**Test it in Stella** -- the Go 2600 desktop's core. MAME's TIA mis-draws
this kernel. The MAME harnesses (`make drive`, `drive4`, `frames`, `frames4`,
`sounds`, `resettest`, `resetleave`, with `run.sh` and a MAME that has
`pico/atari-2600/emu/apply.sh` applied) read the cartridge's text model
rather than the picture -- every board cell against the reply window after
every compose, every fleet's pips -- and are kept working.

## The screens

A row has ONE ink and one background on this kernel, so what a board cell is
has to be its SHAPE: open sea is a dot, a miss a cross (a ring on the big
board), a hit solid, your hull an outline, your hit hull solid. A sunk ship's
pip is a cross. The cursor is a crosshair that blinks on the small boards and
four corners on the big one, so it never hides what it is on.

Three or four seats: the family's quadrants, you bottom-left and the others
clockwise from top-left, four small boards -- a character is a column of two
board rows, three pixels by five lines each, seven lines apart.

```
 TURN: YOU       SHOT: HIT!       41    the status: the clock is yours
 >clyd bot ooooo      meg bot ooxoo     names, '>' to move, the fleets
   ..........           ..........      band A: two boards, five rows
   ..........           ..........        of characters, ten board rows
 YOU        ooooo     kirk bot xoooo
   ..........           ..........      band B
 STICK AIMS  FIRE SHOOTS  RESET MENU    the server's prompt, or the keys
```

Two seats -- the AI1 table, the common case -- put the enemy's board BIG on
the left, a cell a whole column pair and a whole row, and yours small on the
right with both fleets under it:

```
 TURN: YOU       SHOT: MISS      230
  clyd bot                    >YOU
  - - - - - - - - - -          ..........   your board, rows 2-6
  - - - - - - - - - -          ..........
  ...                          THEIR FLEET
  - - - o - - - - - -          ooooo
  - - - - - - - - - -          YOUR FLEET
                               ooxoo
  (the server's prompt)
 STICK AIMS  FIRE SHOOTS  RESET MENU
```

At game over the winner's fleet -- v=2 sends it as `myShips[5-9]` -- is drawn
on its board, on the big one as ship segments: bow, middle and stern, across
or down, whole or hit.

Placement is the big board whatever the seat count, your fleet as ship
segments, the one being placed blinking, and the five ships named beside it
with a marker on the current one. Seated at a table before the game, and
waiting for the others' fleets after yours is down, the screen is text: the
server's countdown or prompt, and who is ready or still placing.

## The glyphs

`tools/mkglyphs.py` draws them in ASCII and writes `build/boardglyph.inc`;
the cold start hands all seventy to the cartridge in one `FB_K36GLY`. A
glyph is a seven-pixel layer over a column PAIR and the pair shows the XOR
of its two columns, so a small cell, which uses one column, comes in two
sides, even and odd, and sits beside anything at all.

| codes | what |
|---|---|
| `$80-$9F` | small cells: side*16 + upper*4 + lower, states sea, miss, hull, hit |
| `$A0-$AF` | the small cursor: side*8 + half*4 + the other half's state |
| `$B0-$B3` | fleet pips: side*2 + sunk |
| `$B4-$B9` | big cells: sea, miss, hit, then the same under the cursor |
| `$BA-$C5` | big hulls: down*3 + bow/middle/stern, then the same hit |

Nothing here is a copy. A cell is read out of the gamefield in the reply
window where the server put it and turned into a code the moment it is sent
(`board.inc`); your hulls are worked out from the five placements, as two
sixteen-bit row masks, each time a row of your board is composed.

## Every frame is 262 lines, and none is blank

The frame engine is Fujitzee's (`bsdisp36.inc`, `bscore.inc`): VSYNC, a
timed vblank to a MARK, and the picture on line 40. Work done by the mark
gets its picture; work that is not keeps that frame blank and the picture
waits for the next. A blank frame is a flash, so the work is cut to fit:

- **A reply is composed in STEPS, as many a frame as the vblank has room
  for.** Bank 6 writes the text rows; bank 7 (three or four seats) or 8 (two)
  the boards' rows, a step an eighth of a row: three or four big cells, or
  three or four small ones. Every row is composed whole, every time -- the
  cartridge pads a row with spaces -- so no screen change needs a clear.
- **Each step waits for the room its worst case needs**, measured in Stella
  with an exact counter on the instruction that starts a blank frame and a
  cycle count of every step (`bootprobe` B and P). Five revealed hulls on the
  big board, or five small cells with your hulls worked out first, were more
  than a vblank; that is why a row is eight steps and the hulls' step has the
  fewest cells.
- **A cursor step, a clock tick or a blink is a cell or two**, through
  `FB_TCELL`, never a row. At three live enemies a cursor move clears the old
  cells this frame and lights the new ones the next, through the blink.
- **The roll is one candidate a frame**, only when the vblank has room for
  one, and the overlap test is four compares a ship on the fleet decoded to
  row and column; the screen is composed by bank 9 the frame after the last
  ship lands.

## The banks

Fifteen 2K banks and the fixed half, 32768 bytes; ten are real and the rest
stubs back to bank 0. A bank switch replaces every byte of `$1000-$17FF`, so
each bank carries its own copy of every module it calls; only zero page, the
cartridge's rows, the reply window and the path buffers cross. Banks `$0F`
and up are the kernel's.

| | | bytes |
|---|---|---|
| 0 `bslobby` | the cold start: the kernel on, the colours, the glyphs; the table list | 1986 |
| 1 `bsgame` | the cursor, the blink, the clock, a shot | 1303 |
| 2 `bsnet` | one request, with the picture up, and back | 1506 |
| 3 `bsmenu` | the RESET menu, the help, leaving | 1023 |
| 4 `bsname` | the keyboard and the shared username | 1443 |
| 5 `bsplace` | the roll, the five ships, a move's cells | 1837 |
| 6 `bscomp` | a reply: the class, the cues, the text rows | 2025 |
| 7 `bsquad` | three or four seats' boards | 1676 |
| 8 `bsduo` | two seats' boards | 2017 |
| 9 `bsplscr` | the placement screen | 1297 |

## Controls

| | lobby | placement | in play |
|---|---|---|---|
| stick | -- | move the ship | move the cursor |
| FIRE | ready up (a toggle) | keep the ship where it is, or where you moved it | attack that cell |
| SELECT | poll now | rotate | poll now |
| RESET | | the menu | **the menu: resume, how to play, leave** |

On the table list, FIRE joins, SELECT changes your name, and RIGHT lists the
tables again.

**The placement screen opens on a fleet, not on an empty board.** Five random
legal placements are rolled, the whole fleet is drawn, and the stick moves
whichever ship's turn it is FROM WHERE THE ROLL PUT IT; five presses of FIRE
accept the roll as it stands. That is the family's model -- Channel F,
Arcadia, Astrocade and the shared C clients all do it -- and it is the right
way round: nobody should be made to solve the packing problem from nothing.

Overlaps are checked here now, not left to the server. They have to be, for
the roll to be legal, and the same test refuses a move that would sit on
another hull -- with a tone and `SHIPS CAN'T OVERLAP`, the way `IT WON'T FIT
THERE` refuses one that runs off the edge. What it buys is the round trip it used to
cost: a `/place` the server refused came back as `ENPLFAIL` and all five
ships done again.

RESET is a switch on this console, a bit in a RIOT register the program
reads; it restarts nothing, and what it means is the client's to choose.
LEAVE sends `/leave` and then a fresh `/tables`, so the seat is given up
rather than abandoned.

The placement screen is not reached by pressing anything: the client hands
over when a poll says the phase is placement **and your own status is still
PLACE**. The phase stays at placement until everyone has placed, so testing
the phase alone would drop you back into it the moment you had finished.

A shot at a cell already resolved on every live enemy is refused with a
tone: the server refuses it silently and the turn never passes.

## Sounds

One TIA channel, a script engine that steps once a frame, and the family's
vocabulary: a click for every cursor step (one frame, so auto-repeat does
not drag), rising notes for a choice, a falling swoosh when a shot goes
out, a short low splash for a miss, a longer brighter explosion for a hit,
the explosion and three falling tones for a sinking, three rising tones on
your turn (before the draw: an alert after the fact is not one), a click on
the clock's last seconds, a low buzz for a refused move, and three long
falling tones at game over. The result cue rides the **status edge paired
with `lastAttackPos`**, so an opponent's shot is heard too and a result that
repeats across polls is heard once.

Every bank that steps the cues carries all of their scripts, because a cue
started in one bank goes on playing in the next -- a hit's explosion starts
in the composer and finishes in the game bank -- and only the place bank,
which silences the speaker on the way in, carries just its own four
(`SNDLAST`).

## The name

The shared FujiNet username -- appkey creator 1, app 1, key 0, the slot
every game in the family reads -- goes straight from the appkey reply into
a cartridge path buffer and from there into every URL; it never touches
console RAM. If the slot is empty, or the adapter has no SD card, a
keyboard -- CONFIG's, the cursor position IS the character -- types one
and writes it back. The joined table's id
lives in another path buffer for the same reason: every `/state` poll
repaints the window the listing came from.

## Traps paid for here

- **A step that runs past the mark makes a blank frame, never a long one,**
  because every cell loop has a checkpoint (`FNFCHK`). But a step whose worst
  case is more than the vblank has can never start at all: the room it waits
  for never comes. The two-seat bank sat composing the game-over screen for
  ever until the reveal's steps were cut to three or four cells.
- **The roll stacked ships.** The overlap test subtracted `pos + 100*dir`
  from a cell as if it were the bow's cell, so a down candidate overlapped
  nothing and the server refused the whole `/place`. Fixed by the rectangle
  test, which works in rows and columns.
- **A composing bank must not walk the rows it skips.** Skipping twelve rows
  a test at a time after the status row was the last few hundred cycles of a
  vblank and a blank frame a poll.
- **The kernel draws a glyph's lines on alternate frames,** so a capture of
  two frames across a change is a line-by-line mix of the two pictures. On a
  set it is one frame of it; a checker must allow it.
- **`checkrom.py`'s linear scan has no length for `CPX zp` or `CPY zp`** and
  reads their operand as an opcode: an operand of `$91` is a false STA
  (zp),Y. `build.sh` passes every DB and DW as `--data` from the listings
  (`tools/dataranges.py`), and the one compare that tripped it is written
  another way.
- Everything the 5 Card Stud and Fujitzee ports learned still applies: RAM is
  not cleared by a reset and the cold stub forces a cold entry; the RESET
  switch is a switch; the cartridge's ACKSEQ, path buffers and rows survive a
  console reset; `FNENDR` waits for the cartridge to take a row; throttled is
  not a performance choice, because the server's countdown and move clock are
  wall clock.

## How it is checked

In Stella, by the Go 2600 desktop's session library driven headless
(`bootprobe`), against a local Battleship server in a private network
namespace: a two-seat game and a four-seat game with shots, a game the server
is made to end, the RESET menu, the help and leaving, a cold start with no
name, and placement. Every board cell on screen is decoded from the frames
and compared with the reply (hits, misses, your hulls, the winner's, the
cursor); every frame is counted (262 lines), and every blank frame is caught
by a breakpoint where one starts.

| build gate | |
|---|---|
| `checkdefs.py` | the equates against the firmware header |
| `checkbanks.py` | no bank runs into `$17FD`, where the kernel hands the frame back |
| `mktail.py` | the tail's addresses, from its own listing |
| `checkrom.py` | size, the `FUJI` claim, no RMW or indirect store on the control pages |

## Not here

- **PAL.** The line counts are NTSC.
- **A re-roll.** Every button this console has is spoken for during
  placement -- stick, FIRE, SELECT, RESET.
- **The lobby's handoff** (appkey 3, "join this table"): the table list here
  is this client's own.
