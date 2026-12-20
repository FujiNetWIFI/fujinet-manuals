#import "lib.typ": *

#chapter("The Buttons and the Hand-Controller in CONFIG", span: 3, label: <controls>)[
#place(top + left, scope: "parent", float: true, clearance: 16pt,
  panel(legend: ("PAGE UP", "PAGE DOWN", "BACK", "SELECT"), width: 100%))

CONFIG is worked with the console's four Selector Control buttons and the right-hand
Hand-Controller, much as the built-in games are. The strip above shows what each button does
in CONFIG.
#ix("buttons")

#lead[Button 1, TIME,] turns back a page of a list. On the keyboard it moves the cursor left.

#lead[Button 2, MODE,] turns to the next page. On the keyboard it moves the cursor right.

#lead[Button 3, HOLD,] goes back: up a folder, from a folder to the host list, or out of a
screen. On the host list it renames the host under the arrow, and on the keyboard it rubs out
the last letter.

#lead[Button 4, START,] chooses the line under the arrow, the same as pushing the plunger.

#lead[RESET] starts CONFIG again from the top.
#ix("RESET")

#sect("A word about the screen's own labels")
The line at the foot of CONFIG's screens names button 3 #say[MODE], as in
#say[FIRE:OPEN MODE:UP]. Whenever the screen says #say[MODE], press button 3, the one marked
HOLD. (The emulator CONFIG was written on names the buttons that way; a real console's panel
does not.) #say[FIRE] is the plunger.
#ix("buttons", sub: "MODE and HOLD")

#colbreak()
#sect("The Hand-Controller")
Only the right-hand controller works in CONFIG. Hold it upright, the knob on top.

#grid(columns: (0.55in, 1fr), column-gutter: 6pt, row-gutter: 10pt, align: (center, left),
  ctl(action: "up", width: 0.32in), [#lead[Forward and backward.] Tilting the knob away from
    you moves the arrow up a line; toward you, down a line.],
  ctl(action: "push", width: 0.32in), [#lead[Push the plunger down] to choose: open a
    host or a folder, load a file, pick a letter.],
  ctl(action: "twist-left", width: 0.32in), [#lead[Twist the knob to the left] in a folder
    to see the FujiNet's own information (#chref(<info>)).],
  ctl(action: "twist-right", width: 0.32in), [#lead[Twist the knob to the right] on a file
    to copy it to another host (#chref(<copy>)).],
)

Pulling the plunger up, and tilting the knob left or right, do nothing in CONFIG. Each
press, tilt or twist counts once; hold it and nothing repeats.
#ix("hand-controller")
]
