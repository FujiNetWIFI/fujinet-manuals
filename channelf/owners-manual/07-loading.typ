#import "lib.typ": *

#chapter("Loading a Program", cols: 2, span: 1, label: <loading>)[
Any file you can see in CONFIG can be loaded into the console, as if it were a Videocart
you had just put in. The FujiNet copies it into the cartridge, and the console starts it.
#ix("loading a program")

#step(1, [Move the arrow to the file.], [Here it is Battleship, in
  #say[Channel F/FUJINET/] on #say[apps.irata.online] (#chref(<hosts>)).],
  shot: S("fujinet-folder"))

#step(2, [Push the plunger down.], [CONFIG shows the file's name and a bar that fills as the
  program arrives. When it is full, the line at the foot says #say[DO NOT POWER OFF]: the
  cartridge is changing over to the new program.],
  button: c-push, shot: S("booting"))

#step(3, [The program starts.], [Battleship begins by asking your name. From here on, the
  program is in charge; its own chapter tells you how to play it.],
  shot: S("battleship-title"))

#sect("Videocarts")
#say[Channel F/] on #say[apps.irata.online] holds the Videocarts themselves, as files. They
load the same way, and then behave exactly as the real cartridge would: the console's own
#say[G?] appears, and the Selector Control buttons choose the game.
#ix("Videocarts")

#grid(columns: (1fr, 1fr), column-gutter: 10pt,
  scrfig(S("dodge-pick"), [Choosing Dodge It.], width: 1.75in),
  scrfig(S("dodge-title"), [Dodge It, loaded: G?], width: 1.75in))

#sect("FujiNet programs")
The programs in #say[FUJINET/], and the games in their own folders on the same server, are
written for this cartridge: they keep using the network while you play. A FujiNet program
can be far bigger than any Videocart: up to 64K, where the biggest Videocart holds 6K.
#ix("FujiNet programs")

#sect("Getting back to CONFIG")
The Channel F has no way to ask a cartridge for its first program back: RESET only starts
the loaded program again. To come back to CONFIG, turn the console off and on again. If the
cartridge also has USB power, unplug that too, or press the cartridge's own RESET before you
turn the console back on.
#ix("CONFIG", sub: "getting back to")

#prelim[What a press of the cartridge's RESET does while the console is still running has not
  been tried on a console. Turning the console off and on again is always safe.]
]
