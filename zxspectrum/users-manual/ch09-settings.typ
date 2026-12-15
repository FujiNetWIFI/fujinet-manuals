#import "lib.typ": *

#chapter(9, "The card's settings, its switches, and SpectraNet", label: <settings>)

#sect("Settings")
#ix("card settings")
The card does four things that you can turn off, if another interface does them instead or
you would rather it didn't. Press #key("K") at CONFIG's host slots, or on its information
page, for the card's settings (#figref(<card>)).

#scr("card", [The card's settings], label: <card>, placement: bottom)

#ztable(columns: (34%, 1fr),
  [Setting], [When it is on],
  [% statements], [The *%* statements work in BASIC (#chref(<basic>)).],
  [ZX Printer port], [The card answers as a ZX Printer (#chref(<printing>)).],
  [Kempston joystick], [The card's joystick plug is a Kempston joystick (#chref(<joystick>)).],
  [SpectraNet], [At the next power on, the card becomes a SpectraNet (below).],
)

Move the bar with UP and DOWN (#CS and #key("7") or #key("6")) and press #ENTER to turn a
setting on or off; #BREAK goes back. The card keeps its settings while it is switched off.
They start with all but SpectraNet on. A setting shown as "Forced off" is held off by one of
the card's switches, below; CONFIG can't turn it on.

From BASIC, *%card* shows the settings as a number, adding 1 for the *%* statements, 2 for
the ZX Printer, 4 for the joystick and 8 for SpectraNet, and *%card 5* (say) sets them: here
the *%* statements and the joystick on, the rest off.
#ix("%card")

#sect("The switches") <switches>
#ix("switches")
The little window on top of the card shows three slide switches, numbered on the card. Set
them with the Spectrum switched off.

#ztable(columns: (14%, 16%, 1fr),
  [Switch], [Marked], [When it is on],
  [1], [+3], [The card takes over the second ROM of a +2A, +2B or +3 even if it doesn't know
    the machine's ROM. Leave it off unless your +2A, +2B or +3 has a ROM other than
    Amstrad's own and the card won't start on it.],
  [2], [OFF], [The card leaves the Spectrum entirely alone, as if it weren't there. The
    through-port still works, so whatever is plugged in behind the card works too.],
  [3], [KEMP], [The card's Kempston joystick is off (its setting shows "Forced off").],
)

#sect("SpectraNet")
#ix("SpectraNet")
SpectraNet is an Ethernet interface for the Spectrum, designed by Dylan Smith, with a large
family of programs of its own. The card can be a SpectraNet: it runs SpectraNet's own
firmware and answers the Spectrum exactly as SpectraNet's hardware would, but reaches the
network through the FujiNet instead of through a cable. Programs written for SpectraNet then
work, and SpectraNet's own *%* statements with them.

Turn the SpectraNet setting on, and switch the Spectrum off and on. Instead of CONFIG,
SpectraNet starts, shows the address the FujiNet has on your network, and leaves you in
BASIC (#figref(<sn-boot>)).

#scr("sn-boot", [SpectraNet starting on the card], label: <sn-boot>)

From there, SpectraNet's statements reach SpectraNet's kind of file server, TNFS, which is
the kind FujiNet servers are too. #b("%mount 0,\"tnfs://fujinet.online/\"") makes a server
SpectraNet's drive 0, *%cat* lists it, and *%tapein "name.tap"* puts a tape from it where
*LOAD ""* finds it. #figref(<sn-cat>) shows *%cat* on a small server. SpectraNet's own
documentation tells the rest.

#scr("sn-cat", [SpectraNet's %cat of a TNFS server], label: <sn-cat>)

While the card is a SpectraNet, FujiNet's CONFIG and FujiNet's own *%* statements aren't
there, and the NMI button is SpectraNet's. To get back to FujiNet, hold the NMI button down
for two seconds: CONFIG starts, and the card stays a FujiNet until the Spectrum is switched
off. To stay with FujiNet for good, turn the SpectraNet setting off in CONFIG.

#maychange[SpectraNet sends each piece of a file as one message, and the card can pass on
  only about 360 bytes in one. Saving files on a server from SpectraNet may fail for now;
  loading is not affected.]
