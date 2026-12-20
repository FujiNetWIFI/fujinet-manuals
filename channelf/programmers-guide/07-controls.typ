#import "lib.typ": *

#chapter("The Buttons and the Hand-Controllers", cols: 2, span: 1, label: <controls>)[
The console's four buttons and its two hand-controllers are read through the same ports the
picture goes out on. Each read is gated by the last value written to the port: a bit reads 0,
pressed, only when the button is down _and_ the port's latch bit is clear. So every read
first writes 0 to the port, then reads it, then complements the result, after which a 1 is a
button held down. Port 0’s bit 6 must also be clear for the hand-controllers to answer at
all.
#ix("buttons")
#ix("hand-controllers")

#codefile(L("booklib.inc"), from: "INPAN:", before: "INLT:", title: "booklib.inc: INPAN, INRT")

#sect("The console's buttons")
#ftable(columns: (14%, 18%, 1fr),
  [Bit], [Name], [Button],
  [\$01], [#hx("BTIME")], [1, TIME],
  [\$02], [#hx("BMODE")], [2, MODE],
  [\$04], [#hx("BHOLD")], [3, HOLD],
  [\$08], [#hx("BSTART")], [4, START],
)
These are the console's own: its BIOS reads bit \$02 as MODE (Hockey's #hx("M?")) and \$04 as
HOLD. MAME's names for the two are the other way round, and FujiNet's CONFIG followed MAME's,
so its #hx("MODE") is the button marked HOLD (Appendix E). Name buttons in a program by their
number and the console's label, and test on the console's terms. RESET is not a bit: it
restarts the CPU.

#sect("The hand-controllers")
Port 1 is the right-hand controller, port 4 the left. Each gives eight bits:
#ftable(columns: (14%, 18%, 1fr),
  [Bit], [Name], [The knob is],
  [\$01], [#hx("CRIGHT")], [tilted right],
  [\$02], [#hx("CLEFT")], [tilted left],
  [\$04], [#hx("CBACK")], [pulled back, toward the player],
  [\$08], [#hx("CFWD")], [pushed forward, away from the player],
  [\$10], [#hx("CTWL")], [twisted counter-clockwise],
  [\$20], [#hx("CTWR")], [twisted clockwise],
  [\$40], [#hx("CPULL")], [pulled up],
  [\$80], [#hx("CPUSH")], [pushed down: the "fire" button],
)
Tilts combine, so the eight directions are the eight sensible pairs of the first four bits.

#sect("A press, not a hold")
A program usually wants to know that a button has just gone down, not that it is down: keep
last time's bits in RAM, and the new presses are the bits that are set now and were clear
then, #hx("COM") of the old ANDed with the new. CONFIG reads every control this way, so a held
knob moves its arrow one line, not a line a frame.
#ix("edges, of a press")

#prelim[The controllers' bits are as MAME reads them, and as the BIOS's own games use them.
  They have not been checked on a console with the cartridge in.]
]
