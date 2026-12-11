#import "../lib.typ": *
= Battleship

Battleship is a complete networked game for the Video Computer System: a 6502 client for the FujiNet Battleship server, in the binary wire format (`?bin=1&v=2`) the Intellivision, Astrocade, Arcadia and Channel F clients share. Every board at the table on screen at once, on the 36-column kernel, with the boards' cells drawn as the client's own glyphs; full names, a fleet for every seat, the server's own words; a table list, a placement screen that rolls you a fleet, and a menu on the RESET switch. It is 32K: ten banks of code and the fixed half. This section is the program as it is in fujinet-battleship `2f8bed3`, its sources copied into `listings/battleship/`.

#shot("bs-lobby", w: 2.6in, caption: [The table list, against a local Battleship server in Stella.])

#sect[The screens]

A row on this kernel has one ink and one background, so what a board cell _is_ has to be its shape: open sea is a dot, a miss a cross, a hit solid, your own hull an outline, a hit on it solid. The cursor is a crosshair that blinks on the small boards, and four corners on the big one, so it never hides what is under it.

Two seats --- the AI table, the common case --- put the enemy's board big on the left, a cell a whole column pair and a whole row, and yours small on the right with both fleets under it:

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

Three or four seats share the screen in quadrants, you bottom left and the others clockwise from top left. A small board's character is a column of _two_ board rows, three pixels by five lines each, seven lines apart, so a board is five rows of text:

```
 TURN: YOU       SHOT: HIT!       41    the status: the clock is yours
 >clyd bot ooooo      meg bot ooxoo     names, '>' to move, the fleets
   ..........           ..........      band A: two boards, five rows
   ..........           ..........        of characters, ten board rows
 YOU        ooooo     kirk bot xoooo
   ..........           ..........      band B
 STICK AIMS  FIRE SHOOTS  RESET MENU    the server's prompt, or the keys
```

#fig(grid(columns: 2, column-gutter: 8pt,
  box(stroke: 0.6pt + ink, image("../images/screens/bs-game.png", width: 1.9in)),
  box(stroke: 0.6pt + ink, image("../images/screens/bs-quad.png", width: 1.9in))),
  caption: [Two seats against one bot, just after the bot's hit on your board, and four seats against three, in Stella.])

#sect[The glyphs]

`tools/mkglyphs.py` draws the board's glyphs as ASCII pictures and writes them out as `build/boardglyph.inc`; the cold start hands all seventy to the cartridge in one `FB_K36GL` blit (Section 6). A small cell uses one column of a pair, so it comes in two _sides_, even and odd, and the pair's XOR lets it sit beside anything in the other column.

#tbl((auto, 1fr),
  th[Codes], th[What],
  [`$80`--`$9F`], [small cells: side × 16 + upper × 4 + lower, each half sea, miss, hull or hit],
  [`$A0`--`$AF`], [the small cursor: side × 8 + which half × 4 + the other half's state],
  [`$B0`--`$B3`], [fleet pips: side × 2 + sunk],
  [`$B4`--`$B9`], [big cells: sea, miss, hit, then the same under the cursor],
  [`$BA`--`$C5`], [big hulls: across or down, bow, middle or stern, whole then hit])

Nothing is copied. A cell is read out of the game field in the reply window where the server put it and turned into a code as it is sent (`board.inc`); your hulls are worked out from the five placements, as two sixteen-bit row masks, each time a row of your board is composed.

#sect[Controls]

#tbl((auto, 1fr, 1fr, 1fr),
  th[], th[Lobby], th[Placement], th[In play],
  [stick], [---], [move the ship], [move the cursor],
  [FIRE], [ready up (a toggle)], [keep the ship where it is], [attack that cell],
  [SELECT], [poll now], [rotate], [poll now],
  [RESET], [---], [the menu], [the menu: resume, how to play, leave])

On the table list FIRE joins, SELECT changes your name and right lists the tables again. RESET is a switch the program reads; LEAVE sends `/leave` and then a fresh `/tables`, so the seat is given up rather than abandoned.

#sect[Ten banks and a tail]

Fifteen 2K banks and the fixed half, 32,768 bytes. Ten banks are real and the rest are stubs back to bank 0, because banks `$0F` and up belong to the 36-column kernel while it is on (Section 14). A bank switch replaces every byte of `$1000`--`$17FF`, so each bank carries its own copy of every module it calls; only zero page, the cartridge's rows, the reply window and the path buffers cross.

#tbl((auto, auto, 1fr, auto),
  th[Bank], th[Source], th[What it does], th[Bytes],
  [0], [`bslobby`], [the cold start: the kernel on, the colours, the glyphs; the table list], [1,986],
  [1], [`bsgame`], [the cursor, the blink, the clock, a shot], [1,303],
  [2], [`bsnet`], [one request, with the picture up, and back], [1,506],
  [3], [`bsmenu`], [the RESET menu, the help, leaving], [1,023],
  [4], [`bsname`], [the keyboard and the shared username], [1,443],
  [5], [`bsplace`], [the roll, the five ships, a move's cells], [1,837],
  [6], [`bscomp`], [a reply: its class, the cues, the text rows], [2,025],
  [7], [`bsquad`], [three or four seats' boards], [1,676],
  [8], [`bsduo`], [two seats' boards], [2,017],
  [9], [`bsplscr`], [the placement screen], [1,297])

The tail holds what every bank calls: the trampoline and `KGO` (Section 14), the transport, the text primitives and the frame engine, in all but eight of its 220 bytes. `tools/mktail.py` writes the equates the banks use for them from the tail's own listing.

#sect[Where to carry on]

A bank switch is a jump, so "what to do next" is data: an entry code in a zero-page cell, `BSENT`, set before every switch, on which every bank's entry point dispatches.

#excerpt-at("bsdefs.inc: the entry codes", "listings/battleship/src/bsdefs.inc", "ENCOLD  EQU", to: "; ---------------- requests", size: 6.5pt)

#sect[The zero page]

Every cell is named, and cells that are never live at the same time share an address, with the bank or the moment that owns each written beside it:

#excerpt-at("bsdefs.inc: the client's cells", "listings/battleship/src/bsdefs.inc", "INRPT   EQU", n: 36, size: 6.1pt)

#sect[The transport]

`APICALL` is a whole round trip: close the last request's connection, open this one, STATUS until enough has arrived and two readings agree, READ, and check the reply's length against what its header implies. A failure after the READ doesn't close: the window may still be showing the last good reply, and the next request's close retires the connection.

#excerpt-at("net.inc: the whole round trip", "listings/battleship/src/net.inc", "APICALL: sta", to: "APRD1:", size: 6.3pt)

Every step of it goes through `NPGO`, which launches the transaction and draws a frame per poll. It draws one frame before its first look, because in emulation the cartridge answers inside the commit, and without that frame every step of a transaction and the setup of the next piled into one overscan.

#sect[The URL]

The server's url, the table's id and the player's name live in the cartridge's path buffers, and `BLDURL` streams a request into the TX page from them and from ROM, a character at a time; none of it is in RAM.

#excerpt-at("url.inc: the query string from the path buffers", "listings/battleship/src/url.inc", "BUQ:    ldx", to: "UTABLS:", size: 6.5pt)

#tbl((auto, 1fr),
  th[Request], th[URL],
  [`/tables`], [`N:<endpoint>tables?bin=1`],
  [`/state`], [`N:<endpoint>state?table=<id>&player=<name>&bin=1&v=2`],
  [`/ready`], [the same with `ready`; a bare `/ready` toggles],
  [`/place`], [`place/P,P,P,P,P`, five placements, each `pos + 100 × dir`],
  [`/attack`], [`attack/P`, a cell 0--99],
  [`/leave`], [`leave`])

Every request but `/tables` answers the same state record, so a staged move _replaces_ the next `/state` poll: its reply is the next state.

#sect[The state record]

The reply stays in the window, and `state.inc` turns a player's index into a pointer into it. Before anything reads it, `VALID8` checks the length against what the header implies --- the table list any length; the lobby 59 + 10 per player; placement 49; play 49 + 115 per player --- because a short reply would leave the fixed offsets reading stale bytes out of a window that is never cleared. Four players' records are 509 bytes: the 512-byte window holds them all, and the second slice is never needed.

#sect[Every frame is 262 lines, and none is blank]

The frame engine is Section 6's: `VSYNC`, a timed blank to a mark, and the picture on line 40. Work done by the mark gets its picture; work that isn't keeps that frame blank, and a blank frame is a flash. So a reply is composed in _steps_, as many a frame as the blank has room for, each an eighth of a row --- three or four big cells, or three or four small ones --- and each step waits for the room its worst case needs.

#excerpt-at("compose.inc: is there room?", "listings/battleship/src/compose.inc", "CDROOM: sta", to: "; Player i's bit", size: 6.5pt)

#excerpt-at("bsduo.asm: steps, while there is room", "listings/battleship/src/bsduo.asm", "; APPVBL -- steps, while there is room.", to: "; DROWQ", size: 6.5pt)

The costs were measured in Stella, with a cycle count of every step and a breakpoint on the instruction that starts a blank frame. No step may ask for more than about 28 timer ticks: at the point the composer runs, about 30 are left, and a step that asks for more never starts at all. The game-over screen once sat composing forever for exactly that reason, until the reveal's steps were cut to three or four cells. A cursor move, a clock tick or a blink is a cell or two through `FB_TCELL`, never a row.

#sect[Placement]

#shot("bs-place", w: 2.6in, caption: [The placement screen: the rolled fleet on the big board, the five ships named beside it.])

The placement screen opens on a fleet, not on an empty board. Five random legal placements are rolled, one candidate a frame and only when the blank has room for one, and the stick moves each ship in turn from where the roll put it; five presses of FIRE accept the roll as it stands. The overlap test is four compares a ship on the fleet decoded to rows and columns. It refuses a move that would sit on another hull, with a tone and `SHIPS CAN'T OVERLAP`, so a refused `/place` round trip never happens.

#sect[Sound]

One TIA channel and a script engine that steps once a frame: a click for every cursor step, rising notes for a choice, a swoosh when a shot goes out, a splash for a miss, an explosion for a hit, falling tones for a sinking, three rising tones on your turn and three long falling ones at game over. The result cue rides the edge of the status paired with the last attack's position, so an opponent's shot is heard too and a result that repeats across polls is heard once. Every bank that steps the cues carries all of their scripts, because a cue started in one bank goes on playing in the next.

#sect[How it is checked]

In Stella, by FujiNet Go 2600's session library driven headless, against a local Battleship server in a private network namespace: a two-seat and a four-seat game with shots, a game the server is made to end, the RESET menu, help and leaving, a cold start with no name, and placement. Every board cell on screen is decoded from the frames and compared with the reply, every frame is counted, and every blank frame is caught by a breakpoint where one starts.

#tbl((auto, 1fr),
  th[Build gate], th[What it checks],
  [`checkdefs.py`], [the equates against the firmware header],
  [`checkbanks.py`], [no bank runs past `$17FF`, or into `$17FD`, where the kernel hands the frame back],
  [`mktail.py`], [the tail's addresses, from its own listing; no tail past `$1FFB`],
  [`checkrom.py`], [size, the claim, no RMW or indirect store on the control pages; every `DB` and `DW` passed as `--data`, from the listings, by `tools/dataranges.py`])

#sect[Traps paid for here]

- *A step whose worst case is more than the blank has can never start.* Every cell loop has a checkpoint, so a step that runs past the mark makes a blank frame, never a long one; but the room it waits for never comes.
- *The old roll stacked ships.* Its overlap test subtracted `pos + 100 × dir` from a cell as if it were the bow's, so a ship placed down overlapped nothing, and the server refused the whole `/place`. The rectangle test works in rows and columns.
- *A composing bank must not walk the rows it skips.* Skipping twelve rows one test at a time cost the last few hundred cycles of a blank, and a blank frame a poll.
- *The kernel draws a glyph's lines on alternate frames,* so two frames captured across a change are a line-by-line mix of two pictures. A checker allows for it.
- *`checkrom.py`'s scan has no length for `CPX zp` and `CPY zp`,* and reads their operand as an opcode: an operand of `$91` is a false indirect store. `build.sh` passes the data, and the one compare that tripped it is written another way.
- *Stella draws the kernel's pairs on an even eight-pixel pitch from pixel 8,* so the board grid is uniform on screen whatever the generator's comments say about odd offsets.
- Everything the 5 Card Stud and Fujitzee ports learned still applies: RAM survives a restart, so the cold stub forces a cold entry; the RESET switch is a switch; the cartridge's ACKSEQ, path buffers and rows survive the program; throttled is not a performance choice, because the server's countdown and move clock are wall-clock time.
