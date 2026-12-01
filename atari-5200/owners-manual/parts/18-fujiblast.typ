#import "../lib.typ": *

= FujiBlast

A bomb-maze game for two to four players over FujiNet. Walk the maze, drop
bombs to blast the blocks and each other, and pick up what the blocks were
hiding. The last bomber standing wins the round. The others may be on any
FujiNet machine -- an Atari computer, an Apple, a PC, an Intellivision -- and
the house’s robots fill the seats in the robot rooms.

#shots(("fb-arena", [In the maze]), ("fb-results", [The end of a round]),
  w: 1.72in)

== Quick Start

#steps(
  [*Load it.* In the Game Lobby choose *FujiBlast* and a room (Section 11).
   Or load it from the browser: host *apps.irata.online*, folder *fujiblast*
   #into *atari-5200*, *fujiblst.a52*.],
  [*The title.* Press the bottom button (#scr("PRESS FIRE")).],
  [*Your name.* If FujiNet does not know it yet: #scr("WHAT IS YOUR NAME?").
   Push the stick up and down to choose a letter and press the button to add
   it; choose the arrow at the end of the letters when you are done.],
  [*A room.* #scr("PICK A ROOM") lists the rooms, with how many of the four
   seats are taken and whether a game is #scr("PLAYING"). *1 BOT*, *2 BOTS*
   and *3 BOTS* seat robots with you; *HUMANS ONLY* waits for people. Choose
   with the stick and press the button (#scr("JOINING")). From the Lobby you
   go straight in.],
  [*The waiting room.* The first person in is the #scr("HOST"). The host
   chooses how many rounds with the stick, left and right
   (#scr("ROUNDS:")), and presses the button or #START when everyone is in
   (#scr("PRESS FIRE TO START")). Everyone else sees
   #scr("WAITING FOR THE HOST TO START").],
  [*Play.* Walk with the stick; press a button to drop a bomb. Stand clear
   until it goes off.],
)

#controls(title: [FujiBlast], w: 1.05in,
  [#stick("udlr")], [Walk. On the name and room screens, choose.],
  [#BOTTOM or #TOP], [Drop a bomb. With the Glove, press again while standing
    on your own bomb to throw it.],
  [#START], [Start the game (the host); join; go on.],
  [#HASH or #PAUSE], [Sound off and on.],
  [#STAR], [Leave the room or the game, for the list of rooms. At the title,
    back to the FujiNet menu.],
)

== Quick Reference

#tbl((0.9in, 1fr),
  th[], th[How it goes],
  [*A round*], [Lasts up to three minutes. Each bomber starts with one bomb
    at a time and a blast two squares long. A bomb goes off after two and a
    half seconds; its flames run along the passages, and stop at the first
    block in each direction, blasting it. Flames that reach a bomber knock
    them out; flames that reach another bomb set it off too.],
  [*Winning*], [The last bomber standing wins the round and a trophy. If the
    last two go together, the round is a #scr("DRAW"). After the rounds the
    host chose (one to nine; three to start with), whoever has the most
    trophies wins. A tie goes to #scr("SUDDEN DEATH").],
  [*Duds*], [Once in a while a bomb is a dud and fizzles. Touching it might
    set it off again.],
)

=== Power-Ups

A blasted block sometimes leaves a power-up behind. Walk over it to take it.

#tbl((0.9in, 1fr),
  th[Power-up], th[What it does],
  [*Fire*], [A longer blast, up to eight squares.],
  [*Bomb Up*], [One more bomb at a time, up to eight.],
  [*Speed*], [You walk faster.],
  [*Kick*], [Walk into a bomb and it slides away.],
  [*Glove*], [Press the button again while standing on your own bomb to throw
    it three squares.],
)

#shot("fb-room", [The waiting room: you are the host, with three robots;
  #scr("ROUNDS: 3") and #scr("PRESS FIRE TO START")], w: 2.0in)

=== Tips

- Never drop a bomb where you cannot walk round a corner from it.
- Blast the blocks near you first: the power-ups are under them.
- Count your opponents’ bombs: a bomber with Bomb Up can trap you between
  two.
