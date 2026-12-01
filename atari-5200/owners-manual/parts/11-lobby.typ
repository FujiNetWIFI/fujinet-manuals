#import "../lib.typ": *

= The Game Lobby

The *FujiNet Game Lobby* is a list of every network game that has a table open
right now, on every kind of computer and console FujiNet works with. Pick a
table and the Lobby loads the right game for your 5200 and sends you straight
to it: no hosts, no folders, no table lists.

#shots(("lobby-games", [The games]), ("lobby-tables", [A game’s tables]),
  w: 1.72in)

== Opening the Lobby

On HOST SLOTS, move the bar to *PLAY GAME LOBBY* and press the bottom button
(or #HASH). FujiNet finds the Lobby on *apps.irata.online*, one of the hosts
it comes with, and loads it as it loads any game:

- #scr("FINDING LOBBY HOST...") -- FujiNet looks for apps.irata.online among
  your hosts.
- #scr("ADDING LOBBY HOST...") -- if you have renamed it away, FujiNet puts
  it back in the first #scr("(EMPTY)") host. If all eight are full, it uses
  the eighth.
- Then *LOADING*, titled #scr("GAME LOBBY"), as in Section 8.

You can also load it from the browser: host *apps.irata.online*, folder
*ATARI-5200* #into *FUJINET*, *lobby.a52*.

== Your Name

FujiNet keeps one player name for all of its network games, so you type it
once. The first time, the Lobby asks #scr("Enter your username:") -- two
to eight letters and numbers, turned up on a wheel.

#shot("lobby-name", [Your name], w: 1.9in)

#controls(title: [Typing your name], w: 1.05in,
  [#stick("ud")], [Turn the wheel: A to Z, 0 to 9, a space.],
  [#stick("r") or #BOTTOM], [Take the letter, and go on to the next.],
  [#stick("l"), #TOP, \ #STAR or #RESET], [Rub out a letter.],
  [#HASH or #START], [Done.],
)

The Lobby says #scr("Welcome,") and your name, and every game you play after
that -- through the Lobby or from the browser -- knows it. Press #PAUSE in the
Lobby to change it.

== The Games

#scr("Retrieving Games.."), then the games with a table open, and how many
people are playing each one now (#scr("PLAYERS ONLINE")). Move the bar to a
game and press the bottom button to see its tables.

== The Tables

The game’s tables, with how many seats each has and how many are taken. The
*AI Rooms* and the robot rooms seat you with robot players, which is the best
way to learn a game; the others are for people, from wherever they are
playing -- on a 5200, an Atari computer, an Apple, a PC or anything else
FujiNet plugs into.

Move the bar to a table and press the bottom button. The Lobby says
#scr("Retrieving Server.."), then #scr("Mounting") and the game’s name, and
loads it with its percentage counting up; the cartridge’s red light blinks.
The game starts at the table you chose, with your name. #STAR goes back to the
games.

#controls(title: [In the Lobby], w: 1.05in,
  [#stick("ud") or #kp(2, 8)], [Move the bar. Past the last line, the next
    page; past the first, the one before.],
  [#stick("l") or #kp(4)], [At a game’s tables: back to the games.],
  [#BOTTOM or #HASH], [See a game’s tables; join the table the bar is on.],
  [#TOP, #STAR \ or #RESET], [Back to the games. At the games, back to the
    FujiNet menu.],
  [#START], [Fetch the list again.],
  [#PAUSE], [Change your name.],
  [#kp(0)], [QA mode, for testing new games (#scr("## QA MODE ##")). Press
    it again to leave.],
)

== What Is in the Lobby

Every 5200 network game the FujiNet project keeps is in the Lobby. The
servers open their tables all the time; these are the 5200’s:

#tbl((1.0in, 1fr, 0.55in),
  th[Game], th[Tables], th[Section],
  [5 Card Stud], [AI Room - 2, 4 and 6 bots; The Basement; The Den], [12],
  [Texas Hold’em], [AI Room - 2, 4 and 6 bots; The Basement; The Den], [13],
  [Battleship], [AI - 1 on 1, 2 and 3 Bots; Cape Fuji; High Seas], [14],
  [Fujitzee], [AI Room - 2 and 4 bots; Kitchen Table; The Bar], [15],
  [M.U.L.E.], [Planet IRATA], [17],
  [FujiBlast], [1 BOT, 2 BOTS, 3 BOTS; HUMANS ONLY], [18],
  [FujiBarrage], [OPEN RANGE, BOUNCE HOUSE, WRAPAROUND, MAYHEM; PEOPLE ONLY,
    PEOPLE MAYHEM], [19],
)

The Lobby also lists games this manual does not cover, such as
*RealSports Football* for two players, as they are added.

== Back to the Lobby

Each game has a key that leaves its table -- its section tells you which. At a
game’s list of tables, that key takes you back to the Lobby, ready to choose
again. From the Lobby’s list of games, #STAR goes back to the FujiNet menu, as
does turning the console OFF and ON.

== When Something Goes Wrong

#tbl((1.45in, 1fr),
  th[Screen says], th[What it means],
  [#scr("No games are online.")], [No game has a table open. Press #START
    in a minute.],
  [#scr("Could not query Lobby:")], [The Lobby’s server did not answer.
    Check that FujiNet is on your WiFi (Section 6), then press #START.],
  [#scr("ERROR: Could not get server:")], [The table has closed. Press
    #HASH, and choose another.],
  [#scr("Not a cartridge image"), #scr("Load error")], [The game could not
    be loaded. Press #HASH and try again.],
)
