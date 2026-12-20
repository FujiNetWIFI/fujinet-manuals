#import "lib.typ": *

#let G(game, shot) = S("g-" + game + "-" + shot)
#let controls(..rows) = ftable(columns: (36%, 1fr), size: 8pt, [To], [Do this], ..rows)

#chapter("Playing Network Games", cols: 2, span: 1, label: <games>)[
Seven games on #say[apps.irata.online] are written for this cartridge, and play against
other people on other machines, or against the computer, over the network. Each loads from
CONFIG like any program (#chref(<loading>)), and each talks to its own server, which keeps the
game; your console shows your part of it.
#ix("games")

#ftable(columns: (30%, 1fr),
  [Game], [In CONFIG],
  [Battleship], [#say[Channel F/FUJINET/Battleship.bin]],
  [5 Card Stud], [#say[Channel F/FUJINET/5 Card Stud.bin]],
  [Texas Hold'em], [#say[Channel F/FUJINET/Texas Hold'em.bin]],
  [Fujitzee], [#say[Channel F/FUJINET/Fujitzee.bin]],
  [FujiBarrage], [#say[fujibarrage/channelf/barrage.bin]],
  [FujiBlast], [#say[fujiblast/channelf/fujiblst.bin]],
  [M.U.L.E.], [#say[mule/channelf/mule.bin]],
)

#sect("What all seven have in common")
#lead[The right-hand controller.] Every game reads the right-hand controller only. The knob,
tilted away from you, is "up"; toward you, "down"; the plunger, pushed down, is "fire".

#lead[Buttons 2 and 3.] Like CONFIG, the games name the console's buttons 2 and 3 the other
way round from the console's panel. Where a game's screen says #say[MODE], press button 3,
marked HOLD; where it says #say[HOLD], press button 2, marked MODE. TIME and START are as
marked. The steps in this book give the button to press.
#ix("buttons", sub: "in the games")

#lead[Your name.] The four card and dice games share one name, kept by the FujiNet: the first
of them you play asks for it, and the others remember it. FujiBarrage, FujiBlast and M.U.L.E.
ask each time, with a wheel of letters.

#lead[Getting back to CONFIG.] No game has a way back to CONFIG. RESET starts the game again;
to choose another, turn the console off and on (#chref(<loading>)).

#prelim[These games were played through on the cartridge's firmware in emulation, against
  servers built from the games' own sources, and not against the live servers. What the
  servers offer, the rooms and their names, may differ on the day.]
]

#chapter("Playing Battleship", cols: 2, span: 1, label: <g-battleship>)[
Two to four fleets on one ocean: every shot you fire lands on every other fleet at once, and
the last fleet afloat wins. Empty seats can be the computer's. Five ships each: 5, 4, 3, 3 and
2 squares long.
#ix("Battleship")

#step(1, [Choose a table.], [After your name, the tables are listed with how many of their
  four seats are taken. Tables named #say[AI] come with computer players. Push the plunger to
  sit.], button: c-push, shot: G("battleship", "tables"))

#step(2, [Get ready.], [In the waiting room, push the plunger to say you are ready (and again
  to say you are not). When every seat is ready, the countdown starts. TIME shows the rules.],
  button: c-push, shot: G("battleship", "waiting"))

#step(3, [Place your ships.], [Move each ship with the knob, turn it with button 2, and push
  the plunger to set it; the list at the right shows which is next. TIME shuffles the whole
  fleet into new places.], button: b-mode, shot: G("battleship", "place"))

#step(4, [Fire.], [On your turn, aim with the knob (the square shows at the bottom left) and
  push the plunger. The other fleets are at the left, yours at the right.],
  button: c-push, shot: G("battleship", "your-turn"))

#step(5, [Watch the shots land.], [Your hits are red, misses blue, on every board at once; the
  others' shots land on yours.], shot: G("battleship", "after-shot"))

#step(6, [The last fleet afloat wins.], [The server then sets the table up again. Button 3
  leaves the table.], button: b-hold, shot: G("battleship", "game-over"))

#controls(
  [Move a ship, aim], [tilt the knob],
  [Set a ship, fire, sit, get ready], [push the plunger],
  [Turn a ship], [button 2 (the screen says HOLD)],
  [Shuffle the fleet; the rules], [TIME],
  [Leave the table; at the tables, change your name], [button 3 (the screen says MODE)],
)

At a table for four, the screen splits into four, with each fleet's ships afloat listed at
the right.
]

#chapter("Playing 5 Card Stud", cols: 2, span: 1, label: <g-5cardstud>)[
Five-card stud for up to seven at a table, people and the computer's players. The server
says which moves are open to you each turn, so the foot of the screen always holds exactly
the choices you have.
#ix("5 Card Stud")

#step(1, [Choose a table.], [The game lobby lists the tables; those named #say[ai room] come
  with computer players. Push the plunger to sit.], button: c-push,
  shot: G("5cardstud", "lobby"))

#step(2, [The table.], [The pot and the round are at the top; below, each seat's name, purse
  and cards. Your hole card shows to you; the others' are a red lattice.],
  shot: G("5cardstud", "table"))

#step(3, [Choose a move.], [On your turn the moves open to you are on the foot, the chosen
  one red. Tilt the knob to choose; push the plunger to make it.], button: c-push,
  shot: G("5cardstud", "moves"))

#step(4, [The hand ends.], [The winner and the winning hand scroll along the foot, and the
  next hand is dealt.], shot: G("5cardstud", "result2"))

#controls(
  [Choose a table or a move], [tilt the knob],
  [Sit; make the move], [push the plunger],
  [Leave the table], [button 3 (the screen says MODE)],
)

#note[Hold the plunger down until the screen changes: a short push made while the game is
  talking to the server can be missed.]
]

#chapter("Playing Texas Hold'em", cols: 2, span: 1, label: <g-texasholdem>)[
Hold'em at tables of up to seven, worked like 5 Card Stud: the same lobby, the same moves at
the foot. The five shared cards lie in the top row beside the pot, and each seat shows its
two hole cards and its last move.
#ix("Texas Hold'em")

#step(1, [Sit at a table.], [Choose it with the knob and push the plunger, as in 5 Card
  Stud.], button: c-push, shot: G("texasholdem", "table"))

#step(2, [Your turn.], [The moves are on the foot, and the first is always #say[FOLD]: tilt
  the knob to the move you want before you push the plunger.], button: c-push,
  shot: G("texasholdem", "moves"))

#step(3, [The hand is won,], [at the showdown or when everyone else has folded, and the next
  is dealt.], shot: G("texasholdem", "result"))

#controls(
  [Choose a table or a move], [tilt the knob],
  [Sit; make the move], [push the plunger],
  [Leave the table], [button 3 (the screen says MODE)],
)

#note[A long move list is cut off at the right edge of the screen, so the last move may show
  only in part.]
]

#chapter("Playing Fujitzee", cols: 2, span: 1, label: <g-fujitzee>)[
Five dice, up to three rolls a turn, and a score card to fill in thirteen rounds, against
people or the computer's players.
#ix("Fujitzee")

#step(1, [Choose a table and get ready.], [As in Battleship: the plunger sits and says you
  are ready.], button: c-push, shot: G("fujitzee", "tables"))

#step(2, [Your turn.], [The card is at the top, each open row showing in red what this roll
  would score. #say[ROLL X2] means two rolls are left. Push the plunger to roll.],
  button: c-push, shot: G("fujitzee", "your-turn"))

#step(3, [Keep some dice.], [After a roll, #say[ROLL X1] says one roll is left. Tilt the knob
  to a die and push the plunger to hold it (held dice turn red), then roll the rest again.],
  button: c-push, shot: G("fujitzee", "rolled"))

#step(4, [Take a row.], [Move to a row on the card and push the plunger to score it. The row
  keeps its score, and the turn passes on.], button: c-push, shot: G("fujitzee", "scored"))

#step(5, [See the standings,], [with button 2, at any time.], button: b-mode,
  shot: G("fujitzee", "standings"))

#controls(
  [Move over the card and the dice], [tilt the knob],
  [Roll, hold a die, take a row, get ready], [push the plunger],
  [The standings], [button 2 (the screen says HOLD)],
  [Ask the server now], [TIME],
  [Leave the table], [button 3 (the screen says MODE)],
)

#note[The game-over screen shows for only a few seconds before the table starts again.]
]

#chapter("Playing FujiBarrage", cols: 2, span: 1, label: <g-fujibarrage>)[
Artillery for up to ten tanks on a rolling field: angle, power, wind and a shop full of
weapons. The computer drives the empty tanks in the open rooms.
#ix("FujiBarrage")

#step(1, [Press fire at the title, and give a name.], [Tilt the knob for a letter, push to take
  it, pull to rub it out, START when it is done.], button: c-push,
  shot: G("fujibarrage", "name"))

#step(2, [Pick a room.], [Rooms named for people only wait for people; the others fill with
  the computer's tanks.], button: c-push, shot: G("fujibarrage", "rooms"))

#step(3, [The waiting room.], [The first one in is the host, and starts the game with the
  plunger. Button 2 shows the room's settings; button 3 leaves.], button: b-mode,
  shot: G("fujibarrage", "waiting"))

#step(4, [Shop.], [Before each round, push to buy the weapon under the arrow, tilt left to sell,
  START when you are done.], button: b-start, shot: G("fujibarrage", "shop"))

#step(5, [Aim and fire.], [On each turn the foot shows whose it is: the tank's name, its angle
  (#say[A]), power (#say[P]) and energy (#say[E]), its weapon, the wind and the time left. On
  yours, tilt the knob to set the angle and power, twist it to change weapon, push to fire.],
  button: c-push, shot: G("fujibarrage", "turn1"))

#controls(
  [Aim: angle and power], [tilt the knob],
  [Fire; buy], [push the plunger],
  [Change weapon], [twist the knob],
  [Items (shields and such)], [pull the plunger up],
  [Done (name, shop, defence)], [START],
  [The room's settings], [button 2],
  [Leave the room], [button 3],
  [Sound off and on], [TIME],
)

#note[The waiting room's foot says #say[HOLD SETUP]: on a console the settings are button 2,
  and button 3, marked HOLD, leaves the room.]
]

#chapter("Playing FujiBlast", cols: 2, span: 1, label: <g-fujiblast>)[
Bombs in a maze for two to four players: blast the walls, the bonuses and each other, and be
the last one standing. Rooms come with one, two or three of the computer's bombers.
#ix("FujiBlast")

#step(1, [Press fire, and give a name.], [The letter wheel works as in FujiBarrage: tilt for a
  letter, push to take it, pull to rub out, START when done.], button: c-push,
  shot: G("fujiblast", "title"))

#step(2, [Pick a room.], [The count shows how many of the four places are taken.],
  button: c-push, shot: G("fujiblast", "rooms"))

#step(3, [The waiting room.], [The host chooses the number of rounds, tilting the knob left
  and right, and starts with the plunger.], button: c-push,
  shot: G("fujiblast", "waiting-rounds"))

#step(4, [Play.], [Walk the maze with the knob and push the plunger to drop a bomb. The
  scoreboard is at the right: the players, the clock and the round.], button: c-push,
  shot: G("fujiblast", "arena"))

#step(5, [Stand clear.], [A bomb blasts along its row and column, through bonuses and anyone
  standing there.], shot: G("fujiblast", "blast"))

#controls(
  [Walk], [tilt the knob],
  [Drop a bomb (with the glove, throw one)], [push the plunger],
  [Finish the name; join], [START],
  [Start the game (the host)], [push the plunger],
  [Leave the table], [button 3],
  [Sound off and on], [TIME],
)
]

#chapter("Playing M.U.L.E.", cols: 2, span: 1, label: <g-mule>)[
The colony game for four: land on planet Irata, claim plots, outfit your M.U.L.E.s, and buy
and sell food, energy and smithore at auction. The computer takes any seat no one has filled
when the lobby's countdown runs out.
#ix("M.U.L.E.")

#step(1, [Give a name,], [with the letter wheel: tilt for a letter, push to take it, START to
  end.], button: b-start, shot: G("mule", "name"))

#step(2, [Choose the table and your species.], [In the tournament lobby, tilt the knob left
  and right to change species, push the plunger when you are ready. Button 3 leaves.],
  button: c-push, shot: G("mule", "species"))

#step(3, [The status summary.], [Each round begins with every colonist's money, land and
  goods. Everyone pushes the plunger to go on.], button: c-push, shot: G("mule", "g03"))

#step(4, [The land grant.], [A cursor runs over the map; push the plunger to claim the plot
  under it.], button: c-push, shot: G("mule", "g05"))

#step(5, [Development.], [Walk your colonist to the town, outfit a M.U.L.E., and lead it to
  your plot. START ends your turn.], button: b-start, shot: G("mule", "g13"))

#step(6, [The auctions.], [Buyers and sellers move up and down the scale with the knob; where
  they meet, goods change hands.], shot: G("mule", "g26"))

#controls(
  [Move; up and down a letter], [tilt the knob],
  [The button: claim, outfit, take a letter], [push the plunger],
  [End your turn; finish the name], [START],
  [Sit a good out while declaring], [button 2],
  [Leave the table (in a game, it asks first)], [button 3],
  [Sound off and on], [TIME],
)
]
