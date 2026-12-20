#import "lib.typ": *

#chapter("No Console? FujiNet Go Channel F", cols: 2, span: 1, label: <go>)[
FujiNet Go Channel F is a Channel F and a FujiNet cartridge in one program, for a computer
running Linux, Windows or macOS. It starts in CONFIG, as the cartridge does, and loads and
plays the same programs from the same hosts, so it is a way to try everything in this book
before a cartridge is in your hands. It is free: its releases are at
#say[github.com/FujiNetWIFI/fujinet-go-channelf-desktop].
#ix("FujiNet Go")

#sect("The console's controls on a keyboard")
#ftable(columns: (36%, 1fr),
  [The console's], [On the computer],
  [Buttons 1 TIME, 2 MODE, 3 HOLD, 4 START], [the keys 1, 2, 3, 4],
  [RESET], [F1],
  [Turning the console off and on], [Escape (Reset to CONFIG)],
  [Right controller: the knob], [the arrow keys],
  [Twist left, twist right], [Z, X],
  [Pull up, push down], [C, Space],
)
Game controllers work too, and every control can be given another key. The Controllers
window (F9) draws both hand-controllers and the console's buttons, and shows what is held.

#sect("Videocarts")
The program brings no copy of the console's own built-in program, so FujiNet programs run but
Videocarts do not, until you import your console's BIOS with #say[Import BIOS…] (a file such
as #say[sl31253.rom]). Videocarts that carry memory or switch banks of their own, such as
Maze, Hangman and Chess, cannot be loaded through the FujiNet cartridge, on the program or on
a console.
#ix("Videocarts", sub: "that cannot be loaded")
]
