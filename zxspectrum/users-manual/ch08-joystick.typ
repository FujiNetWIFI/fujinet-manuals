#import "lib.typ": *

#chapter(8, "The joystick", label: <joystick>)
#ix("joystick") #ix("Kempston")

The 9-pin plug on the left-hand side of the card takes a joystick of the Atari kind, with
one fire button: the kind most Spectrum joysticks were. The card makes it a *Kempston*
joystick, the kind more Spectrum games knew than any other. In a game's menu choose
"Kempston" and play.

From BASIC, the joystick is read with *IN 31*. Each direction and the fire button is one
bit of the answer, which is 0 when nothing is pressed:

#ztable(columns: (30%, 1fr),
  [Adds], [When you push],
  [1], [right],
  [2], [left],
  [4], [down],
  [8], [up],
  [16], [fire],
)

So this program shows the joystick's number as you move it:

#bas("10 PRINT AT 0,0;IN 31;\"  \"", "20 GO TO 10")

#figure(de9-face(), caption: [The joystick plug, as you look at the card's side],
  kind: image, supplement: [Figure]) <de9>

#ztable(columns: (16%, 1fr, 16%, 1fr),
  [Pin], [Is], [Pin], [Is],
  [1], [up], [6], [fire],
  [2], [down], [7], [+5 volts, for joysticks that need it],
  [3], [left], [8], [0 volts],
  [4], [right], [5, 9], [not used],
)

If another interface plugged into the card's through-port gives you a Kempston joystick of
its own, two of them would answer at once. Turn the card's off, with its KEMP switch or in its settings
(#chref(<settings>)).
