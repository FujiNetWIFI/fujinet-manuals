#import "lib.typ": *

#chapter("Turning It On: CONFIG", cols: 2, span: 1, label: <config>)[
Every time the console is turned on with the FujiNet cartridge in it, the cartridge gives the
console a program of its own, called CONFIG. CONFIG is where you join your network, choose a
host, find a program and load it. It needs no Videocart and no setting up.
#ix("CONFIG")

#step(1, [Turn on the TV and the console.], [Tune the TV as you would for any Videocart.
  CONFIG's screen appears within a few seconds; you do not need to press RESET.],
  shot: S("hosts"))

#step(2, [If you see NO NETWORK LINK,], [the FujiNet has not yet joined a WiFi network.
  Turn to #chref(<wifi>) to join one; it is needed only once. Button 3, HOLD, skips it:
  the memory card still works without a network.],
  button: b-hold, shot: S("wifi-nolink"))

#step(3, [If you see FUJINET HOSTS,], [the FujiNet is on your network and ready. Turn to
  #chref(<hosts>).])

#sect("What the colors mean")
CONFIG draws its titles in green, the list in green or blue, and the line at the foot of the
screen, which says what the buttons do, in blue. Red means something wants your attention:
the arrow, a warning, or an error.

#sect("If the screen says NO FUJINET CART")
CONFIG could not find the cartridge's mailbox. Turn the console off, take the cartridge out
and put it in again firmly, and turn the console on.
#ix("NO FUJINET CART")

#sect("If the screen says ERR")
CONFIG stopped because the FujiNet refused something or did not answer. Note the numbers
after #say[ERR], turn the console off and on, and see #chref(<trouble>).
#ix("ERR")
]
