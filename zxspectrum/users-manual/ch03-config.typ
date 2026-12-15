#import "lib.typ": *

#chapter(3, "CONFIG: hosts, files and drive slots", label: <config>)

CONFIG keeps two lists. The _host slots_ are the places programs come from, and the _device
slots_ (drive slots) are where you put the programs you have chosen, as you would put a
tape in a recorder. The first device slot is the one the Spectrum loads from when you
leave CONFIG; the other seven hold things for later.
#ix("host slots") #ix("device slots")

#sect("Host slots")
A host is either the microSD card in the card's slot, which CONFIG calls *SD*, or a FujiNet
file server on the internet. There are several of these, run by people who look after
collections of programs for the FujiNet; the list in #figref(<first-hosts>) shows two of
them, fujinet.online and apps.irata.online. A host slot holds the server's name.
#ix("TNFS server") #ix("SD card")

To put a host in a slot, press its number, or move the bar to it, and press #key("E"). CONFIG
asks for the host's name (#figref(<edit-host>)): type the server's name, or *SD* for the
microSD card, and press #ENTER. #BREAK leaves the slot as it was.

#scr("edit-host", [Naming host slot 4], label: <edit-host>)

#sect("Looking through a host")
#ix("browsing")
Move the bar to a host slot and press #ENTER. CONFIG opens the host and lists what is at
its top level (#figref(<browse-root>)). A name ending in "/" is a folder: move the bar to it
and press #ENTER to look inside. LEFT (#CS and #key("5")) goes back up a level. When a
folder holds more than one screen of names, "more >" at the bottom says so: #SS with
#key("T") (the key marked ">") shows the next screen, and #SS with #key("R") ("<") the one
before. #BREAK goes back to the host slots.

#pair(
  scr("browse-root", [The top of the SD card], width: 0.47 * text-w, label: <browse-root>, placement: none),
  scr("browse-tapes", [A folder of tapes], width: 0.47 * text-w, label: <browse-tapes>, placement: none))

The title bar shows which host and folder you are in, as "SD:/zx/tapes/".

#sect("Filtering the list")
#ix("filter")
In a big folder it helps to see only some of the names. Press #key("F") and CONFIG asks
"Only:" (#figref(<filter>)). Type a pattern: `*` stands for any number of characters and
`?` for any one, and capitals and small letters count as the same. `*.tap` shows only the
tapes, `m*` only the names starting with m. Press #ENTER, and the title bar shows the
pattern (#figref(<filtered>)).

#pair(
  scr("filter", [Typing a pattern], width: 0.47 * text-w, label: <filter>, placement: none),
  scr("filtered", [Only the tapes], width: 0.47 * text-w, label: <filtered>, placement: none))

The pattern stays until you go back to the host slots. To see everything again sooner,
press #key("F"), rub the pattern out with DELETE, and press #ENTER.

#sect("Putting a program in a slot")
#ix("mounting")
Move the bar to the program and press #ENTER. CONFIG shows the file's name and size, and
the eight device slots, and asks which slot to put it in (#figref(<slot-pick>)).

#scr("slot-pick", [Which slot?], label: <slot-pick>)

Move the bar to a slot, or press its number, and press #ENTER. The program goes into that
slot _read only_: the Spectrum can load it but not change it. Press #key("W") instead of
#ENTER to put it in _read/write_, which a program that saves its own files needs. #key("E")
empties the slot, and #BREAK goes back to the list without changing anything.
#ix("read only") #ix("read/write")

To load a program straight away, put it in slot 1.

#sect("The device slots")
From the host slots, RIGHT (#CS and #key("8")) shows the device slots on their own
(#figref(<devices-one>)). Each line shows "R/O" for read only or "R/W" for read/write, then
the file's name; the line under the list shows the whole name of the one the bar is on,
host and folder too. #key("E") empties the slot the bar is on and #key("X") empties them all;
#key("R") and #key("W") make it read only or read/write. LEFT goes back to the host slots.

#scr("devices-one", [A tape in slot 1], label: <devices-one>)

#sect("Loading")
#ix("booting")
When slot 1 holds what you want, press #BREAK, at the host slots or the device slots. CONFIG
shows "Booting Slot 1" while the card fetches the program from the FujiNet
(#figref(<booting>)), and a moment later the Spectrum starts again and runs it. The next
chapter says what happens for each kind of program.

#scr("booting", [Fetching the program for slot 1], label: <booting>)

If slot 1 is empty, #BREAK gives you BASIC instead. If the card can't run what is in it,
CONFIG says why, with *FAIL* beside the slot (#figref(<need128>) shows a 128K snapshot put in
a 48K Spectrum). Press any key to go back.

#scr("need128", [A program for a different Spectrum], label: <need128>)

#sect("Copying a file")
#ix("copying files")
CONFIG can copy a file from one host to another, from a server on to your microSD card,
say. Find the file, move the bar to it, and press #key("C"). CONFIG asks which host to copy
it to (#figref(<copy-host>)); choose one with #ENTER. Then find the folder it should go in,
just as when looking through a host, and press #key("C") there. The line above the keys
reminds you which file you are copying (#figref(<copy-dest>)). CONFIG copies it and goes
back to where you started. #BREAK at either step gives up the copy.

#pair(
  scr("copy-host", [Copy to which host?], width: 0.47 * text-w, label: <copy-host>, placement: none),
  scr("copy-dest", [Choosing the folder], width: 0.47 * text-w, label: <copy-dest>, placement: none))

You can only copy on to a host you may write to, which usually means the SD card.
