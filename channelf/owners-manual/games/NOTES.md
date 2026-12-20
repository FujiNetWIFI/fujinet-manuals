# The Channel F games: facts for the Owner's Manual

Every game below was booted from CONFIG in the rig (`shoot-all.sh`): the PUBLISHED image from
the stand-in apps.irata.online (`channelf/build/fixtures/irata`, the real server's files as of
2026-12-19), against a private server built from source by `build-servers.sh`, inside
`unshare -rnm` so nothing reached fujinet.online or carr-designs.com. MAME ran at the console's
own speed (`; throttle`): these games time their polls in frames, and a server answers in
wall-clock time.

Shots are `../screens/g-<game>-<shot>.svg`. Sources are cited as `repo@commit path:line`.

## What is true of all seven

- **Buttons 2 and 3 (finding, all seven clients and CONFIG).** Every client reads port 0 with
  MAME's names: `TIME $01, HOLD $02, MODE $04, START $08` (e.g.
  fujinet-battleship@82279f0 `channelf/src/input.inc:13`, fujinet-fujibarrage@a2dfd95
  `src/channelf/src/input.inc:9`, fujinet-multiplayer-mule@0afd3fa
  `clients/channelf/src/input.inc:8`; M.U.L.E.'s README even gives MAME's keys "1 TIME, 2 HOLD,
  3 MODE, 4 START"). The console's own BIOS reads $02 as MODE (button 2) and $04 as HOLD
  (button 3) (see `../FINDINGS.md` U2). So on a real console:
  - what a game's screen and README call **MODE** (leave, back) is **button 3, marked HOLD**;
  - what they call **HOLD** (turn a ship, standings, settings, sit out) is **button 2, marked
    MODE**;
  - TIME (button 1) and START (button 4) are right.
  The rig presses buttons by their real number (`tools/chfdrive.lua`), and every screen here
  was reached that way: e.g. Battleship's ship turned on button 2 (`place` -> `place-turned`
  in an earlier run), FujiBarrage's settings opened on button 2 and button 3 left the room.
  The book should name buttons by number and console label, and say once that the games'
  own footers use the other names.
- **Getting back to CONFIG.** No client has a way back: none sends a boot-mode or swap command
  (searched all seven trees). The cart has no reset line, so "returning to CONFIG after
  booting a Videocart means power-cycling the cart" (fujinet-firmware@0688d54c1
  `pico/channelf/firmware/src/main.c:4-5`). The console's RESET only restarts the game: the
  BIOS re-enters the booted image at $0802 (`pico/channelf/README.md`, "Banked application
  images"). So: switch the console off (and unplug the cart's USB lead, if it has one), then
  on.
- **The names in the shots:** Battleship and Fujitzee ACE, 5 Card Stud and Hold'em Ace,
  FujiBarrage ACE, FujiBlast ACD, M.U.L.E. A: what the rig managed to type.
- **The name.** The four card games read the FujiNet's shared name (appkey creator 1, app 1,
  key 0), so the keyboard comes up only the first time (fujinet-battleship@82279f0
  `channelf/src/nament.inc:1-17`). The rig's SD card starts empty, so every card game here
  shows its keyboard. FujiBarrage, FujiBlast and M.U.L.E. ask with a letter wheel.
- **Controllers.** Every client reads only the RIGHT hand-controller (port 1); none reads port
  4 (e.g. fujinet-fujibarrage@a2dfd95 `src/channelf/src/input.inc:7`, "Port 1 is the right
  controller").
- **The stick.** Tilting the knob away is "up", toward you "down" (port 1 bit 3 up, bit 2 down).
  Plunger = push down ($80), pull up = $40, twist = $10 (counter-clockwise) / $20 (clockwise).

## Battleship

- **What:** 2-4 seats; empty seats can be bots. A shot lands on every live opponent at once;
  last fleet afloat wins (help screen, fujinet-battleship@82279f0 `channelf/src/strdata.inc:50-58`).
  Five ships: 5, 4, 3, 3, 2 (README "The rules that are not the board game's").
- **Server here:** FujiNetWIFI/servers@3d20393 `fujinet-game-system/battleship`; tables
  `AI - 1 on 1` (1 bot), `AI - 2 Bots`, `AI - 3 Bots`, `Cape Fuji`, `High Seas` (main.go:326-330).
- **CONFIG path:** `apps.irata.online` > `Channel F/` > `FUJINET/` > `Battleship.bin`.
- **Controls** (`channelf/src/input.inc:80-104`, `lobby.inc:79-95`, `game.inc:191-220`,
  `place.inc:68-122`, `target.inc:60-110`):
  - name keyboard: stick moves the caret over 3 rows of 13, plunger picks; `<` deletes, `>` is
    OK; button 3 deletes; TIME accepts (README "Controls").
  - table list: stick up/down; plunger joins; TIME / button 2 page; button 3 back to the name.
  - waiting room: plunger toggles ready (sends /ready/1 or /ready/0); TIME help; button 3
    leaves the table.
  - placement: stick moves the ship; button 2 turns it (`place.inc:108`, "HOLD rotates");
    TIME reshuffles the whole fleet (`place.inc:117`); plunger sets each ship in turn.
  - your turn: stick aims (the coordinate shows bottom left), plunger fires. Help and leave are
    read between turns, not while aiming (`target.inc:105`, "anything else belongs to the poll
    loop").
- **Screens** (in order):
  - `name` YOUR NAME: the 13 x 3 keyboard, first boot.
  - `tables` CHOOSE A TABLE: five tables, players / 4; FIRE JOINS, MODE=NAME.
  - `waiting` WAITING FOR EVERYONE (cut to 19 letters): you WAITING, the bot READY.
  - `help` HOW TO PLAY: one shot hits every enemy at once.
  - `starting` STARTING IN: both READY, the countdown.
  - `place` PLACE YOUR FIVE SHIPS (cut): your board, the fleet list, the ship being placed
    outlined and red in the list; FIRE=SET HOLD=TRN.
  - `place-turned` the same ship after button 2: turned where that is legal (a turn that
    would overlap or leave the board is refused with a tone, and the picture stays).
  - `your-turn` YOUR TURN - FIRE and the clock: enemy board left, yours right, A0.
  - `after-shot` MISS (the bot's) after your first shot: your hit red at C1, splashes blue.
  - `three-shots` three shots in.
  - `game-over` a win: "YOU ARE THE BEST CO..." (the message varies; cut to 19), the enemy's
    ships crossed out.
  - `again` back in the waiting room after the game.
  - `waiting4` the AI - 3 BOTS table: four seats.
  - `quad` a four-seat game: four quadrants, the roster with ships afloat, A1.
- **How it ends:** last fleet afloat; the server then resets the table to its waiting room
  (the rig ended the game with the server's debug route `/debugEndGame/0`, not a real win).
  Button 3 leaves to the table list.
- **Findings:**
  - B1 Titles and win messages are cut at 19 letters: "WAITING FOR EVERYON", "PLACE YOUR
    FIVE SHI", "YOU ARE THE ULTIMAT" (shots `waiting`, `place`, `game-over`).
  - B2 The four-seat roster cuts bot names: "CLYD BO", "KIRK BO" (`quad`).
  - B3 `starting`: a stray "5" over "E" down the right edge during the countdown.
  - B4 The footers say HOLD=TRN and MODE=OUT; on a console those are buttons 2 and 3, marked
    MODE and HOLD (see above). The help screen also says "HOLD TURNS A SHIP".
  - B5 A turn refused as illegal gives only a tone: in the rig, turning the first ship at the
    left edge did nothing visible.

## 5 Card Stud

- **What:** five-card stud against up to six others; bots fill AI rooms. The server offers the
  legal moves each turn; the result of each hand scrolls along the foot (README "The
  end-of-hand banner").
- **Server here:** servers@3d20393 `fujinet-game-system/5cardstud/server`; tables The
  Basement, The Den, AI Room - 2/4/6 bots (main.go:239-243).
- **CONFIG path:** `apps.irata.online` > `Channel F/` > `FUJINET/` > `5 Card Stud.bin`.
- **Controls** (fujinet-5cardstud@20d00ed `channelf/src/input.inc:80-104`, `lobby.inc:95-110`,
  `game.inc:118-135`, `nament.inc:195-225`):
  - name: CONFIG's keyboard (4 rows of 16 + CASE SPC DEL OK ESC); stick or TIME / button 2
    move along a row; plunger picks; button 3 deletes.
  - GAME LOBBY: stick up/down, plunger sits; button 3 goes back to the name.
  - at the table: the legal moves are on the foot, the selected one red; stick left/right (or
    up/down) moves between them; plunger sends it; button 3 leaves the table.
- **Screens:** `name`, `name-typed` (YOUR NAME with "Ace" typed), `lobby` (GAME LOBBY),
  `table` (POT, round, each seat's name, purse and cards; hole card a red lattice),
  `moves` (your turn: the moves on the foot, FOLD first), `move-picked` (one step right,
  e.g. CALL), `after-move`, `round3` (a later betting round), `folded` (after FOLD, the
  default), `result`/`result2` (the end-of-hand banner, scrolling: "... WON WITH ..."),
  `left` (back in the lobby, after button 3).
- **Findings:**
  - S1 Table names in the lobby come out in the squashed lower case, where a looks like m:
    "ai room - 4 bots" (`lobby`).
  - S2 The name is lower-cased before it is sent: typed "Ace", the server saw `player=ace`
    (servers.log).
  - S3 The rig needed the plunger held until the screen changed: a short press made while the
    client is polling is lost (README "The ready toggle lives in the input path" says it is
    sampled every ~20 ms, but not during the poll itself).

## Texas Hold'em

- **What:** Hold'em against bots or people; copied from 5 Card Stud's client
  (~/.claude memory: texasholdem-channelf-port), the board's five cards in the title row.
- **Server here:** servers@3d20393 `fujinet-game-system/texasholdem/server`; tables The
  Basement, The Den, AI Room - 2/4/6 bots (main.go:287-291).
- **CONFIG path:** `apps.irata.online` > `Channel F/` > `FUJINET/` > `Texas Hold'em.bin`.
- **Controls:** as 5 Card Stud (fujinet-texasHoldEm@48f891d `channelf/src/input.inc:80-104`,
  `game.inc:118-135`). The server offers FOLD first: step right before pressing to stay in.
- **Screens:** the same names as 5 Card Stud (`name` ... `left`). The board's five cards
  sit in the title row beside POT; each seat row is the name (six letters; a big purse eats
  into it, e.g. "CLYD B" + 1000), the purse, two hole cards (a red lattice until shown) and the
  seat's last move (POST, CALL, RAISE, FOLD, CHECK). Your turn puts the moves on the foot,
  FOLD first, the selected one red: "FOLD CALL 20 RAISE 30 R..." (`moves`). A hand that
  everyone else folds ends "HULK BOT WON BY DEFAULT" (`folded`, `result`); `result2` is already
  the next hand, your moves on the foot again.
- **Findings:**
  - H1 The move list is cut at the screen's edge: "RAISE 30 R" (`moves`); README says a
    move that would run off the end is clipped (fujinet-5cardstud README, the footer).

## Fujitzee

- **What:** dice: five dice, up to three rolls, a 4 x 4 score card; 13 rounds; bots in AI rooms.
  "trigger-trigger-trigger-trigger plays a legal if artless game" (fujinet-fujitzee@28d71ba
  `channelf/README.md`, "Controls").
- **Server here:** servers@3d20393 `fujinet-game-system/fujitzee/server`; tables The Bar,
  Kitchen Table, AI Room - 2/4 bots (main.go:297-300).
- **CONFIG path:** `apps.irata.online` > `Channel F/` > `FUJINET/` > `Fujitzee.bin`.
- **Controls** (`channelf/README.md` "Controls"; `channelf/src/game.inc:921-947`):
  stick walks the card and the dice; plunger readies, holds a die, rolls, takes a row;
  button 2 the standings; button 3 leaves; TIME polls now. Your turn starts on ROLL.
- **Screens:** `name` (13 x 3 keyboard; FIRE PICK MODE DEL), `tables` (CHOOSE A TABLE,
  players / 6), `waiting` (WAITING ROOM: you and the AI players, READY), `starting`
  (STARTING IN 2), `your-turn` (R1/13, the 4 x 4 card in blue, what each open row would score
  in red, five dice, ROLL X2 YOUR TURN, the turn clock), `rolled` (ROLL X1), `third-roll`,
  `scored` (the row taken shows its score), `their-turn` (AI CLYD'S TURN: held dice red),
  `standings` (STANDINGS: each player's total; button 2), `round2` (R2/13), `end-a`...`end-e`
  (the server's debug skip to the end: "ACE WON WITH A..." over the finished card; the R99/13
  there is the debug route's, not a real game's), `again` (back in the waiting room), `left`
  (the table list, after button 3).
- **How it ends:** 13 rounds; the winner's line, then the table resets to the waiting room.
- **Findings:**
  - Z1 Table names run into the player count: "AI ROOM - 4 BOO / 6" (`tables`).
  - Z2 The waiting room's prompt is cut: "WAITING FOR EVERYONE TO" (`waiting`), and so is the
    winner's line: "ACE WON WITH A" (`end-e`).
  - Z3 The game-over screen lasts the server's ENDGAME_TIME_LIMIT, 5 s
    (servers@3d20393 `fujitzee/server/gameLogic.go:21`), shorter than the client's ~6 s poll:
    it can be missed entirely (in one rig run it was).
  - Z4 Button 2 (standings) is read only while you wait, and only between polls: a short
    press is easily lost; the rig had to hold it 2.5 s.

## FujiBarrage

- **What:** artillery for up to ten tanks; computer tanks fill the empty seats of the open
  rooms; shop between rounds (fujinet-fujibarrage@a2dfd95 `docs/PORTING.md`, "The Fairchild
  Channel F").
- **Server here:** fujinet-fujibarrage@a2dfd95 `server/cmd/barraged`; rooms OPEN RANGE,
  BOUNCE HOUSE, WRAPAROUND, MAYHEM, PEOPLE ONLY, PEOPLE MAYHEM (its start-up log).
- **CONFIG path:** `apps.irata.online` > `fujibarrage/` > `channelf/` > `barrage.bin`.
- **Controls** (`src/channelf/src/input.inc:14-22`): stick aims (angle and power); push fires;
  twist changes the weapon; pull opens the items line (and rubs out in the name); START is done
  (name, shop, defence window) and starts; button 3 leaves the room; button 2 the settings;
  TIME sound off/on. Name: up/down a letter, push takes it, pull rubs out, START done
  (`p_boot.inc:913-917`). Waiting room: the host's PUSH starts (`p_scr.inc:1414`, "PUSH START").
  Shop: PUSH BUY, < SELL, START (`p_scr.inc:1421`).
- **Screens:** `title` (FUJIBARRAGE FOR FUJINET, PRESS FIRE over a field), `name`, `rooms`
  (PICK A ROOM, x/10), `waiting` (WAITING ROOM: ROOM1, you the host), `settings` (SETTINGS:
  FIELD, button 2), `shop` (SHOP RND 1, CASH 200000, the countdown), `shop-bought` (a Mini
  Nuke bought: x3, cash 190000), `shop-done`, `field` (the field; your HUD: name, A angle,
  P power, E energy; weapon, wind, timer), `field2`, `turn1`...`turn7` (the others' turns,
  their taunts, HIT messages).
- **Findings:**
  - R1 The waiting room's foot says "HOLD SETUP": button 3 (marked HOLD) leaves the room
    instead; the settings are on button 2.
  - R2 "PEOPLE MAYHE" is cut in the room list (`rooms`).

## FujiBlast

- **What:** bombs for 2-4 players in a maze; house bots at blast1-3 (fujiblastd default
  `blast1=1,blast2=2,blast3=3`, `server/cmd/fujiblastd/main.go:11`).
- **Server here:** fujinet-fujiblast@d24a653 `server/cmd/fujiblastd`.
- **CONFIG path:** `apps.irata.online` > `fujiblast/` > `channelf/` > `fujiblst.bin`.
- **Controls** (`src/channelf/src/input.inc:12-18,111-121`): stick walks; push drops a bomb
  (with the glove, on a bomb, throws it: `p_play.inc:617`); START finishes the name, joins,
  starts; button 3 leaves the table; pull rubs out in the name; TIME sound. Waiting room: the
  host's left/right set the rounds, FIRE starts (`p_room.inc:236-265`).
- **Screens:** `title` (FUJIBLAST FOR FUJINET, PRESS FIRE, BOMBS FOR 2-4 PLAYERS), `name`,
  `rooms` (PICK A ROOM: 1 BOT 1/4, 2 BOTS, 3 BOTS, HUMANS ONLY), `rooms-picked`,
  `waiting` (WAITING ROOM: three bots and you, HOST; ROUNDS 3 L/R; FIRE: START),
  `waiting-rounds` (4 rounds), `arena` (the maze, the scoreboard at the right: names, the
  clock, RD 1), `bomb`, `blast`, `play2`...`play7` (rounds 1 and 2).

## M.U.L.E.

- **What:** the 1983 colony game for four; computers take the empty seats when the lobby's
  countdown runs out (fujinet-multiplayer-mule memory: channelf-client).
- **Server here:** fujinet-multiplayer-mule@0afd3fa `cmd/muleserver`; table PLANET IRATA.
- **CONFIG path:** `apps.irata.online` > `mule/` > `channelf/` > `mule.bin`.
- **Controls** (`clients/channelf/README.md` "Playing"; `src/input.inc:11-16`): stick moves
  (and up/down picks a letter in the name); the plunger is "the button"; START ends the turn
  and finishes the name; button 3 leaves the table (in a game it asks first); button 2 sits a
  good out, declaring; pull rubs out in the name; TIME sound.
  Lobby: left/right the species, push ready, button 3 leave ("<> SPECIES PUSH: READY MODE:
  LEAVE").
- **Screens** (the run's shots are timed, every ten seconds with a press of the plunger, so a
  re-run lands each number on much the same phase but not always the same picture):
  `name-empty` (YOUR NAME? with the wheel on A), `name` (the rig's name: just "A"),
  `tables` (CHOOSE A TABLE: PLANET IRATA 0 / 4), `lobby` (M.U.L.E. TOURNAMENT: you and three
  MECHTRON CPUs; "<> SPECIES PUSH: READY MODE: LEAVE"; STARTING IN 16 SECONDS), `species`
  (left/right changed the species to PACKER), `lobby-ready` (READY), then
  `g01` the transport ship landing ("YOU'RE LANDING ON THE PLANET IRATA."),
  `g02` the four colonists, `g03` STATUS SUMMARY R0 ("EVERYONE PUSH TO GO ON"),
  `g04` the ship leaving ("THE SHIP WILL BE BACK IN 12 MONTHS."),
  `g05` LAND GRANT ("PRESS YOUR BUTTON TO SELECT A PLOT."),
  `g06`-`g10` LAND AUCTION R1 (the map; the bidding, "HIGH BID IS $412"; "NO BIDS TENDERED"),
  `g11`-`g12` DEVELOPMENT R1 ("THE COMPUTER IS TAKING HIS TURN"),
  `g13` your development turn ("PRESS YOUR STICK BUTTON TO START"),
  `g14`-`g17` the town (corral, stores; "MONEY EQUALS $1000"),
  `g18`-`g19` PIRATE SHIP ("PIRATES TAKE ALL CRYSTITE!"),
  `g20`-`g22` STATUS / AUCTION R1 SMITHORE ("AUCTION IS OVER"),
  `g23`-`g24` STATUS / AUCTION R1 FOOD, `g25` STATUS R1 ENERGY ("PRODUCTION"),
  `g26`-`g27` AUCTION R1 ENERGY, `g28` STATUS SUMMARY R1 (money, land, goods, total; COLONY),
  `g29` LAND GRANT round 2, `g30` LAND AUCTION R2.
- **Findings:** the name wheel loses presses made while it redraws: the rig's short presses
  typed AAAAA once, and held ones still stopped at "A" (its blinking cursor ends a held press
  early). FujiBlast's wheel lost one step too ("ACD").
