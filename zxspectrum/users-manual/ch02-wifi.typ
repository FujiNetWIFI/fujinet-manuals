#import "lib.typ": *

#chapter(2, "The keyboard and the network", label: <wifi>)

#sect("Keys in CONFIG")
#ix("keys, in CONFIG")
CONFIG uses the Spectrum's keyboard rather as a typewriter does. There are no keyword
modes and no #cursor("K") cursor: a letter key types that letter, small, and with #CS
held down a capital. #SS with a key types the red symbol on that key, so #SS with #key("P")
types a quotation mark and #SS with #key("Z") a colon. The keys that move about are the
ones with arrows on them:

#ztable(columns: (32%, 1fr),
  [Press], [For],
  [#CS and #key("5")], [LEFT],
  [#CS and #key("6")], [DOWN],
  [#CS and #key("7")], [UP],
  [#CS and #key("8")], [RIGHT],
  [#CS and #key("0")], [DELETE: rubs out the character before the cursor],
  [#CS and #SPACE], [BREAK: back, or stop],
  [#CS and #key("1")], [EDIT: the same as BREAK],
  [#ENTER], [ENTER: open, choose or finish],
)

The last lines of every CONFIG screen say which keys it takes, as in #figref(<first-hosts>):
"ENTER Browse" means that #ENTER opens the host slot the bar is on, and "1-8 Slot" that
the number keys move the bar straight to that slot. CONFIG takes each key once and then
waits for you to let it go, so holding a key down does nothing more.

#sect("Joining the network")
#ix("Wi-Fi")
The first time you switch on, the FujiNet hasn't been told which Wi-Fi network to use, so
CONFIG looks for the networks it can hear and lists them, with how strong each one is.
The number after each name is its signal strength: the smaller the number after the minus
sign, the stronger the signal.

#scr("wifi-scan", [The networks the FujiNet can hear], label: <wifi-scan>)

Move the bar to your network with #CS and #key("6") or #key("7"), and press #ENTER. If
your network doesn't show its name, choose #"<Type a network name>" and type it. #key("R")
looks again, and #BREAK goes on to the host slots without a network.

CONFIG then asks for the network's password, and shows a star for each character you type
(#figref(<wifi-password>)). Type it carefully, capitals and all, and press #ENTER.

#scr("wifi-password", [Typing the network's password], label: <wifi-password>)

The FujiNet tries the network and says so (#figref(<wifi-connect>)). When it has joined, its
light turns white and CONFIG goes on to the host slots. It remembers the network, so the
next time you switch on it joins by itself and CONFIG starts at the host slots.

#scr("wifi-connect", [Joining the network], label: <wifi-connect>)

#sect("Changing the network")
Press #key("C") at the host slots for the FujiNet's information page
(#figref(<info>)): the network it is on, its name and address on that network, and the
version of its firmware and of CONFIG. From there #key("S") lists the networks again, to
choose another, and #key("R") joins the same one again. #key("K") goes to the card's
settings (#chref(<settings>)), and any other key back to the host slots.
#ix("information page")

#scr("info", [The FujiNet's information page], label: <info>)

The bottom line of every CONFIG screen shows the network the FujiNet is on and its
address there, or "WiFi not connected".
