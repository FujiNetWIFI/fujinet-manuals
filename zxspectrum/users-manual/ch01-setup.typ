#import "lib.typ": *

#chapter(1, "The card and setting it up")

This booklet has been written for two kinds of people. First, those who have a ZX Spectrum
and have never used a FujiNet, and who would like to know what it is before they plug
anything in. Second, those who have used a FujiNet on another computer and want to know
what is different about the Spectrum. If you are in the second group you may skim the
first three chapters; the rest is about what only the Spectrum's card does.
#ix("FujiNet")

FujiNet is a small computer of its own that sits beside your Spectrum and joins it to the
world. It talks to your home's Wi-Fi network, it keeps a microSD card, and it can reach
servers on the internet that are full of Spectrum programs. To the Spectrum it looks like
a cartridge, a tape recorder, a printer and a joystick interface, all at once. You choose
what to load on a screen called *CONFIG*, and the Spectrum loads it in a moment instead of
five minutes.
#ix("CONFIG")

The card plugs on to the edge connector at the back of the Spectrum, where the ZX Printer
or an Interface 1 would go, and it lies flat on the table behind the computer. Its other
end is an edge connector too, so anything you used to plug into the Spectrum can be
plugged into the back of the card instead.
#ix("through-port")

#fig(IMG("card-hero"), [The FujiNet card. The black socket at the front slides on to the
  Spectrum's edge connector.], width: 92%, label: <hero>)

#sect("Which Spectrum?")
#ix("models")
The card works with every Spectrum Sinclair and Amstrad made: the 16K and 48K, the
Spectrum+, the 128, the grey +2, and the black +2A, +2B and +3. It also knows the Spanish
128 made by Investronica. The card finds out which machine it is on by itself when you
switch on; you don't have to tell it.

On a 16K Spectrum there is no room for CONFIG, so you use the FujiNet from BASIC instead,
with the *%* statements that #chref(<basic>) describes. Everything else in this book works
on every model.

#maychange[The card's case has so far been measured against the 48K and the Spectrum+
  only. The 128, +2, +2A, +2B and +3 have their edge connectors in different cases, and the
  card's fit on them has not been tried.]

#sect("What you need")
#ix("what you need")
Apart from the card and your Spectrum with its own power supply and television, you will
need:

1. A USB-C power supply of the kind a phone uses, giving 5 volts, and its lead. The card
  takes no power from the Spectrum; it has its own.
2. One of the two leads that came with your Spectrum, about 75 cm long with a 3.5 mm jack
  plug at each end. It joins the card's EAR socket to the Spectrum's, and only a few
  programs need it (#chref(<loading>) says which).
3. A Wi-Fi network you can join, and its password.
4. If you like, a microSD card. The FujiNet can read and write programs on it; without one
  it uses servers on the internet.
5. If you like, a joystick of the Atari kind, with a 9-pin plug.

#sect("Plugging it all together")
#ix("plugging in")
#warning[Never plug the card on or pull it off while the Spectrum or the card has power. Take
  the plug out of the Spectrum's 9V DC socket and the lead out of the card's USB-C socket
  first.]

Put the Spectrum on the table with its keyboard towards you. The card goes behind it, the
right way up (the side with the two round buttons on top), with its black socket facing
the Spectrum. Line the socket up with the edge connector, which you can see through the
slot in the back of the Spectrum's case, and push the card gently forward until it stops.
The socket has a small plastic key in it which fits the slot in the Spectrum's edge
connector, so it will only go on the right way. If it won't go, don't force it: check that
it is the right way up and square to the Spectrum.
#ix("key, in the socket")

#figure(setup-drawing(), caption: [How it all plugs together, seen from above.],
  kind: image, supplement: [Figure]) <setup>

Now plug the leads in as #figref(<setup>) shows:

1. The USB-C lead goes into the socket on the left-hand side of the card, and its power
  supply into the mains.
2. The EAR lead, if you are using it, goes from the card's EAR socket (beside the USB-C
  socket) to the Spectrum's EAR socket.
3. A joystick, if you have one, goes into the 9-pin plug on the left of the card.
4. The Spectrum's own leads, to the television and to its own power supply, go where they
  always did.

#sect("Switching on")
#ix("switching on")
Always switch the card on first, by plugging in its USB-C lead. Its small light shows
white when the FujiNet has joined your Wi-Fi network (the first time, it can't have yet).
Then plug in the Spectrum's power. Instead of the usual "#sym.copyright 1982 Sinclair
Research Ltd" you will see FujiNet's own screen for a moment, and then CONFIG.
#ix("status light")

The very first time, CONFIG asks which Wi-Fi network to join; #chref(<wifi>) shows how. After
that, it shows the list of _host slots_ in #figref(<first-hosts>), and you are ready to
load a program.

#scr("hosts", [CONFIG at power on: the host slots], label: <first-hosts>)

If you would rather have plain BASIC, press #BREAK (#CS and #SPACE together). With nothing
in the first drive slot, BREAK leaves CONFIG for BASIC, and the Spectrum is just as you
know it, with the FujiNet still there for the *%* statements.

#sect("The parts of the card")
#ix("card, parts of")
#figref(<plan>) shows the card from above, as it sits behind the Spectrum, and
#figref(<west>) its left-hand side. You will use the two round buttons and the little
window of switches; the four pin-holes are for mending its firmware, and you need never
touch them otherwise.

#figure(plan-view(IMG("card-plan"), 0.78 * text-w, (
    ("sw_dip", 1, 0, 7), ("sw_nmi", 2, 0, 8), ("sw_zxrst", 3, 0, 8),
    ("sw_reset", 4, 0, 6), ("sw_bootsel", 5, 0, 6), ("sw_s3en", 6, 0, 6),
    ("sw_s3boot", 7, 0, 6), ("led_ws", 8, 0, 6), ("led_rp", 9, 6, 0),
    ((0, -6), 10, 0, 0), ((0, 104), 11, 0, 0), ("microsd", 12, 3, -9),
  )), caption: [The card from above, the Spectrum to the south (the bottom of the
  picture).], kind: image, supplement: [Figure]) <plan>

#marker-key(
  (1, [Switches: +3, OFF and KEMP (#chref(<switches>))]),
  (2, [NMI button: the FujiNet menu (#chref(<nmi>))]),
  (3, [RESET button: resets the Spectrum]),
  (4, [Pin-hole: resets the card and the FujiNet]),
  (5, [Pin-hole: the card's BOOTSEL]),
  (6, [Pin-hole: the FujiNet's reset]),
  (7, [Pin-hole: the FujiNet's BOOT]),
  (8, [Status light: white on Wi-Fi, orange flickers when busy]),
  (9, [Small red light: the card and the FujiNet are talking]),
  (10, [Socket for the Spectrum's edge connector]),
  (11, [Through-port: an edge connector, like the Spectrum's]),
  (12, [microSD card slot, on the right-hand side]),
)

#figure(west-view(0.94 * text-w, ((68.5, 13, 0.42), (50.5, 14, 0.42), (37.5, 15, 0.42))),
  caption: [The card's left-hand side.], kind: image, supplement: [Figure]) <west>

#marker-key(
  (13, [Joystick plug (#chref(<joystick>))]),
  (14, [EAR socket, to the Spectrum's EAR]),
  (15, [USB-C socket: power, and the FujiNet's own updates]),
  cols: 3,
)

The RESET button resets the Spectrum, as the reset button on a Spectrum+ or any later
model does; the 16K and 48K have none. The card keeps its place when you press it: a tape in the first
drive slot is wound back and loaded again from its start, and a cartridge starts again.
Switching the Spectrum off and on, on the other hand, always brings you back to CONFIG.
#ix("RESET button")
