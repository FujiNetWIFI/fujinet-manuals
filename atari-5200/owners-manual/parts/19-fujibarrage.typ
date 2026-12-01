#import "../lib.typ": *

= FujiBarrage

An artillery game for up to ten tanks over FujiNet. Take turns setting your
gun’s angle and power and firing over the hills; the last tank standing wins
the round. Damage and kills earn money, and between rounds you spend it in the
shop on bigger guns and better defences. Robots take any seat a person does
not, and the other people may be on any FujiNet machine.

#shots(("bar-field", [Your turn]), ("bar-shop", [The shop]), w: 1.72in)

== Quick Start

#steps(
  [*Load it.* In the Game Lobby choose *FujiBarrage* and a room
   (Section 11): you go straight to its waiting room. Or load it from the
   browser: host *apps.irata.online*, folder *fujibarrage* #into
   *atari5200*, *barrage.a52* -- a 128K Super Cart.],
  [*The title.* Press the bottom button (#scr("PRESS FIRE")).],
  [*Your name.* If FujiNet does not know it yet:
   #scr("WHAT'S YOUR NAME?"). Push the stick up and down to choose a letter,
   and press the button or push right to take it; push left to take one
   back. The keypad’s digits type themselves. Press #START when you are
   done.],
  [*A room.* #scr("PICK A ROOM") lists the rooms, with how many people are in
   each and which round it is playing. Choose with the stick and press the
   button.],
  [*The waiting room.* The first person in is the #scr("HOST"), and presses
   the button to start; the robots fill the empty seats
   (#scr("FIRE STARTS (BOTS FILL)  0 SETTINGS")). #kp(0) shows the room’s
   settings.],
  [*The shop.* Before each round: move with the stick, press the button to
   buy, push left to sell, and press #START when you are done. The shop
   closes after 45 seconds.],
  [*Your turn.* #scr("YOUR TURN!") Push the stick left and right to swing the
   gun, up and down for more or less power, and press the button to fire.
   The top of the screen shows whose turn it is, their #scr("ANGLE"),
   #scr("POWER") and energy (#scr("E")), the weapon, the wind, and the
   seconds left.],
)

#controls(title: [FujiBarrage], w: 1.05in,
  [#stick("lr")], [The gun’s angle. Hold to swing faster.],
  [#stick("ud")], [Power.],
  [#BOTTOM], [Fire. In the shop, buy; on the items line, use; in the waiting
    room, start.],
  [#TOP], [The next weapon. In the settings, the next page.],
  [#HASH], [On your turn, the items line: the stick picks one of the items
    you own, the bottom button uses it. With none, it beeps.],
  [#START], [Done, in the shop and the defence window.],
  [#kp(0)], [The waiting room’s settings.],
  [#PAUSE], [Sound off and on.],
  [#STAR], [Close the items line; otherwise leave the room
    (#scr("BACK TO THE ROOMS")).],
)

== Quick Reference

#tbl((0.9in, 1fr),
  th[], th[How it goes],
  [*A round*], [Everyone takes turns, with 30 seconds to fire, until one tank
    is left: it wins the round. A game is ten rounds unless the host sets
    another number. The tank that won the most rounds wins the game
    (#scr("WINS THE GAME!")); a tie goes to the higher score.],
  [*Money*], [You earn it by damaging and destroying tanks. Spend it in the
    shop between rounds (#scr("NOT ENOUGH CASH") when you cannot).],
  [*Defences*], [If anyone owns a defence computer, each round opens with 30
    seconds to set up shields, parachutes, batteries and the impact fuse
    (#scr("SET UP DEFENCES, START: DONE")).],
  [*Moving*], [Fuel drives your tank along the ground, from the items line
    (#scr("DRIVE <>  FUEL")).],
)

#shot("bar-aims", [Another tank aims: its name, angle, power and weapon are
  along the top], w: 2.0in)

=== The Shop

*33 weapons*: missiles and nukes, MIRVs that split in the air, napalm,
rollers that run down the hills, drills and moles that dig, dirt to bury a
tank, and lasers. *Items*: shields and deflectors, parachutes against a fall,
fuel, guidance (it asks for a target: the stick, then the button), batteries,
and the defence computer. Each line shows the price, how many come in a
bundle, and how many you own.

=== The Rooms

#tbl((1.05in, 1fr),
  th[Room], th[What is different],
  [*OPEN RANGE*], [The plain game.],
  [*BOUNCE HOUSE*], [Rubber walls: shots bounce off the sides.],
  [*WRAPAROUND*], [A shot off one side comes back on the other.],
  [*MAYHEM*], [Erratic walls and changing wind, and everyone fires at
    once.],
  [*PEOPLE ONLY*, *PEOPLE MAYHEM*], [No robots: a game needs two people to
    start.],
)

The host can change the room’s settings in the waiting room: #kp(0) shows
them, #TOP turns their three pages -- *FIELD* (the sky, the land, wind and
gravity), *WALLS* and *GAME* (tanks, rounds, the turn timer, cash, and
more) -- the stick up and down picks one, left and right change it.
