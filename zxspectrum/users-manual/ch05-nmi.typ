#import "lib.typ": *

#chapter(5, "The NMI button", label: <nmi>)

The left-hand round button on top of the card is the NMI button. NMI stands for
_non-maskable interrupt_: a tap on the Z80's shoulder that no program can ignore. Whatever
the Spectrum is doing, a press of the button stops it where it is and puts the FujiNet's
menu on the screen (#figref(<nmi-menu>)).
#ix("NMI button") #ix("NMI menu")

#pair(placement: bottom,
  scr("nmitest", [A program running], width: 0.47 * text-w, label: <nmitest>, placement: none),
  scr("nmi-menu", [The same, after the NMI button], width: 0.47 * text-w, label: <nmi-menu>, placement: none))

The program is held exactly where it stopped, its picture and all; the menu has a screen of
its own. Press a number key:

#ztable(columns: (8%, 32%, 1fr),
  [Key], [Menu item], [What it does],
  [1], [Return], [Back to the program, which carries on as if nothing had happened.],
  [2], [Save snapshot], [Saves the program, as it stands, as a snapshot file (below).],
  [3], [Reset to BASIC], [Leaves the program and starts the Spectrum afresh in BASIC.],
  [4], [Reset to CONFIG], [Leaves the program and starts CONFIG, as at power on.],
  [5], [Rewind the tape], [Winds the tape in slot 1 back to its start, then returns.],
  [6], [CONFIG, then return], [Runs CONFIG over the program; #BREAK in CONFIG goes back to
    it (below).],
)

#sect("Saving a snapshot")
#ix("snapshots", sub: "saving")
Press #key("2") and the card writes the whole of the Spectrum's memory, and everything the
Z80 was holding, into a snapshot file. It shows where it put it (#figref(<nmi-saved>)); press
#key("1") to go back to the program. The first snapshot is called SNAP001.SNA, the next
SNAP002.SNA, and so on, in the folder *zx* on the SD card. Load one later by putting it in
slot 1, like any other snapshot.

#scr("nmi-saved", [The snapshot saved], label: <nmi-saved>)

The folder must be there: if your SD card has no folder called *zx*, the card says "Not
saved". Make one on a computer, or tell the card to use another folder with the
*%snapdir* statement (#chref(<basic>)). On a 128, +2, +2A, +2B or +3 the snapshot holds all
128K, unless the program has locked the machine into 48K mode.

#maychange[Snapshots are among the things being redesigned (#chref(<loading>)); how they are
  saved may change too.]

#sect("CONFIG, then return")
#ix("CONFIG", sub: "from the NMI menu")
Item #key("6") is for when you are in the middle of something and want to change a slot, put
another tape in or check the network, without losing your place. The card keeps the
program's memory to one side, runs CONFIG, and when you press #BREAK puts everything back
and carries on. The hints at the bottom say "B Boot slot 1  BREAK Back" to remind you
(#figref(<nmi-config>)): #key("B") leaves the program for good and loads slot 1 instead.

#scr("nmi-config", [CONFIG over a running program], label: <nmi-config>)

This needs CONFIG, so it works on a Spectrum with 48K or more.

#sect("When the button is not the FujiNet's")
The button is for programs loaded through the card and for BASIC. A cartridge
(#chref(<loading>)) has the button to itself, as on an Interface 2. In SpectraNet mode the
button is SpectraNet's: a press gives SpectraNet's own menu, and holding it down for two
seconds goes back to FujiNet's CONFIG (#chref(<settings>)).
