// C. CONFIG AND DISKS (1978: "Cassette Storage" to "Onwards To New Projects")
#import "lib.typ": *

#section("C", "CONFIG and disks")

CONFIG is the FujiNet's own program for the computer. It starts each time you switch the
computer on and press #key("D"), and it is how you tell the FujiNet which network to join,
where your disk images are, and which of them go in drives A to D. When you are done,
#ESC puts the disks in the drives and boots the computer from drive A.#ix("CONFIG")

Every CONFIG screen has the same parts: a title line with the network's name, a heading for
the list below it, the list with a bar (#tt(">")) at the line you are on, and two or three
lines of keys at the bottom.

#part("Joining your network")

The first time the FujiNet starts it knows no network, so CONFIG first looks for the networks
around it and lists them, strongest first (#figref(<fig-wifi>)).#ix("WiFi")

+ Move the bar to your network with #key("U") and #key("D"), and press #RETURN. If yours is
  not there, press #key("R") to look again, or choose \<ENTER A NAME\> and type its name.
+ Type the network's password. CONFIG shows a star for each letter (#figref(<fig-pass>)).
  #RUBOUT rubs out a mistake. Press #RETURN.
+ CONFIG says CONNECTING TO and the network's name, and after a few seconds shows the host
  slots. The card's status light turns white, and stays white from now on whenever the
  FujiNet is on the network.

#scr2("wifi-list", "The networks CONFIG found", "wifi-password", "The password, as stars",
  la: <fig-wifi>, lb: <fig-pass>)

To see what the FujiNet knows about the network, press #key("C") on the host or drive slots
(#figref(<fig-info>)). The screen shows the network's name (SSID), the FujiNet's host name
and its address on your network (IP), the router (GATE), the name server (DNS), the network
mask, the FujiNet's own hardware address (MAC), the router's (BSSID), and the versions of the
FujiNet's firmware (FW), of CONFIG (CFG) and of the library CONFIG was built with (LIB).
#key("S") chooses another network, #key("R") joins this one again, and any other key goes
back.#ix("WiFi", sub: "information")

#scr("wifi-info", "What the FujiNet knows about the network", width: 3.1in, label: <fig-info>)

#part("Host slots")

A host is a place where disk images live: the microSD card in the card (SD), or a server
anywhere on the network. CONFIG keeps eight host slots (#figref(<fig-hosts2>)). Some may
hold servers already: fujinet.online is run by the FujiNet project, and others by owners who
share their collections. APPS.IRATA.ONLINE, in slot 3, has the disks this Manual uses: see
"Where the disks are".#ix("host slots")

- #key("1") to #key("8"), or #key("U") and #key("D"), move the bar.
- #RETURN opens the host under the bar, to choose a disk image from it.
- #key("E") edits the host under the bar. Type the server's name and press #RETURN, or type
  SD for the microSD card (#figref(<fig-edit>)). #ESC leaves it as it was.
- #key("P") goes to the drive slots, #key("C") to the network screen, #key("K") to the card's
  settings.
- #ESC mounts the drives and boots the computer from drive A (see "Booting").

#scr2("hosts", "The eight host slots", "host-edit", "Naming slot 5",
  la: <fig-hosts2>, lb: <fig-edit>)

The servers in the host slots speak TNFS, a small file protocol the FujiNet project uses so
that a little computer can read files from a big one. Anyone can run one: the server program
runs on a PC, a Mac, or a Raspberry Pi.#ix("TNFS")

#part("Where the disks are")

A new microSD card is empty. The disks this Manual uses are on APPS.IRATA.ONLINE, the server
in host slot 3, in its folder OSI/ (#figref(<fig-osi>)), beside the network games for the
C1P:#ix("APPS.IRATA.ONLINE")#ix("disks, where they are")

- *#"OSI/DOS/"* holds the DOSes (#figref(<fig-dos>)): OS65D31.65D, OS65D32.65D and OS65D33.65D,
  OS-65D 3.1, 3.2 and 3.3 for the C1P; TUTOR5.65D, OS-65D 3.3's tutorial disk five;
  OS65D33-FUJINET.65D, OS-65D 3.3 with FujiNet BASIC; PICODOS.65D, PICO-DOS 1.1; and
  CPM65.65D, CP/M-65.
- *#"OSI/MANUAL/"* holds the _Programmers Manual_'s programs, a disk each.

The OS-65D and PICO-DOS disks are Ohio Scientific's, as the osiweb.org and Mark's Lab
(osi.marks-lab.com) archives keep them, from the copy at
github.com/douggilliland/Retro-Computers; Ohio Scientific's rights in them stay with their
owners. CP/M-65 is David Given's (github.com/davidgiven/cpm65), from the disks of the osiemu
emulator. FujiNet BASIC is the FujiNet project's (github.com/FujiNetWIFI/fujinet-osi).

A server's disks are for reading: put them in a drive read-only. To change one, copy it to
the microSD card first (see "A Copy").

#part("Choosing a disk image")

Opening a host shows its folders and files (#figref(<fig-root>)). Folders end in a slash;
disk images for the card end in .65D. A host may hold more than one page: APPS.IRATA.ONLINE's
top folder holds a folder for each computer the FujiNet serves, and OSI/ is on its second
page (#figref(<fig-page2>)).#ix(".65D")#ix("file browser")

- #key("U") and #key("D") move the bar; #key(",") and #key(".") show the page before or
  after, when a folder holds more than fits.
- #RETURN opens the folder under the bar, or chooses the disk image.
- #key("B") goes back up a folder.
- #key("F") sets a filter: a pattern of the names to show. A star stands for any letters and
  a question mark for any one letter, so OS65D\* shows every name that starts OS65D. Capitals
  and small letters are the same (#figref(<fig-filter>)). The filter is for files: folders
  always show, and it stays on in the folders you open. A filter of nothing shows them all
  again.#ix("filter")
- #key("N") makes a new disk image here, and #key("C") copies the one under the bar
  elsewhere: see "New Disks and Copies".
- #ESC goes back to the host slots.

#scr2("browse-root", "APPS.IRATA.ONLINE's top folder", "browse-page2",
  "Its second page (.), the bar on OSI/", la: <fig-root>, lb: <fig-page2>)
#scr2("browse-osi", "OSI/: the DOSes, this Manual's programs, the games", "browse-dos",
  "OSI/DOS/", la: <fig-osi>, lb: <fig-dos>)
#scr2("filter", "Typing a filter in OSI/DOS/", "filtered-pick", "Only what matches OS65D*",
  la: <fig-filter>)

#part("Putting a disk in a drive")

When you choose a disk image, CONFIG asks which drive slot to put it in (#figref(<fig-slot>))
and shows the image's size.#ix("drive slots")

+ Move the bar to a slot, or press its number.
+ Press #RETURN (or #key("R")) to put the disk in read-only, so nothing can change it; or
  #key("W") to put it in read-write, so the computer can save to it. #key("E") empties the
  slot instead.
+ CONFIG puts the disk in and goes back to the folder, so you can choose another for the next
  slot. #ESC goes back to the host slots.

#scr("pick-slot", "Which slot for OS65D33.65D?", width: 3.1in, label: <fig-slot>)

The FujiNet has eight drive slots. *Slots 1 to 4 are the computer's drives A to D,* the four
drives OS-65D, PICO-DOS and CP/M can choose, and CONFIG shows each one's letter beside its
number. In OS-65D, SE C at the A\* prompt, or DISK!"SE C" in BASIC, turns to drive C. The
other four slots are kept for programs that read disk images through the card themselves; the
computer's DOS does not see them.

#warning[Put the master copy of a disk in read-only. Use read-write only for a disk you mean
to change: a working copy.]

#part("Drive slots")

#key("P") on the host slots shows the drive slots (#figref(<fig-drives>)): each slot's mode
(R/O or R/W) and the disk in it. The line under the list shows where the disk under the bar
came from.

- #key("R") and #key("W") change the disk under the bar to read-only or read-write.
- #key("E") ejects the disk under the bar; #key("X") ejects them all.
- #key("P") goes back to the host slots. #ESC boots.

#scr("drives-mounted", "OS-65D 3.3 in drive A, read-only", width: 3.1in, label: <fig-drives>)

#part("Booting")

Press #ESC on the host or drive slots. CONFIG mounts each disk, shows OK beside each one, and
boots the computer from drive A (#figref(<fig-booting>)). The disk in drive A takes over,
exactly as from a mini-floppy: here, OS-65D 3.3 and its prompt A\* (#figref(<fig-os65d>)).
#ix("booting")

#scr2("booting", "Mounting the drives, then booting", "os65d", "OS-65D 3.3 from drive A",
  la: <fig-booting>, lb: <fig-os65d>)

From then on, #BREAK and #key("D") boot drive A again, without CONFIG. To get back to CONFIG,
switch the computer off and on: the card asks the FujiNet for CONFIG each time the computer
is switched on, and CONFIG puts your disks back when you leave it.#ix("BREAK")

#part("New disks and copies")

#sub[A new disk]

In a folder you can save to (on the microSD card, or a server that allows it), press
#key("N"). CONFIG asks for the new disk's name; type it and press #RETURN (#figref(<fig-new>)).
CONFIG adds .65D itself. Then choose the drive slot for it and press #RETURN: CONFIG makes the
disk and puts it in that slot, read-write.#ix("new disk")

#scr2("new-name", "Naming a new disk", "new-slot", "Its drive slot",
  la: <fig-new>)

A new disk is 40 tracks, 90K, and as blank as a new diskette was: a DOS must prepare it before
it can be used. OS-65D 3.2's DISKETTE COPIER fills it with a whole copy of the disk in drive A
(see "Other Disks" below).

#sub[A copy]

To copy a disk image, put the bar on it and press #key("C"). CONFIG asks which host to copy
it to (#figref(<fig-copyhost>)); choose one and press #RETURN, open the folder to copy into,
and press #key("C") there (#figref(<fig-copydest>)). CONFIG copies it, under the same name,
and comes back to the folder you started from. #ESC stops the copy before it starts. Here
OS65D31.65D goes from APPS.IRATA.ONLINE's OSI/DOS/ onto the microSD card.#ix("copy")

#scr2("copy-host", "Copy OS65D31.65D to which host?", "copy-dest",
  "The microSD card: C copies it here", la: <fig-copyhost>, lb: <fig-copydest>)

#part("The card's settings")

#key("K") on the host slots, the drive slots or the network screen shows the card's own
settings (#figref(<fig-card>)). The card keeps them in its own memory, so they hold when the
power is off.#ix("card settings")

#scr2("card", "The card's settings", "card-off", "RAM 6000-7FFF off from the next reset",
  la: <fig-card>, lb: <fig-cardoff>)

Move the bar to a line with #key("U"), #key("D") or its number, and press #RETURN to change
it:

- *1 to 3: RAM.* The card's three blocks of 8K. A block turned on answers at once. A block
  turned off goes quiet at the next reset, so CONFIG never pulls its own memory out from under
  itself; until then the screen shows OFF\* (#figref(<fig-cardoff>)). DIP means the switch on
  the card is holding the block off.
- *4: Floppy drives.* The card's drives A to D, on and off the same way.
- *5: Layout.* How CONFIG and your programs lay out the screen: 24X24 (every C1P), 48X12 (a
  Series II), or 32X28 (the Superboard III's screen).
- *6: Color.* On for a 630 color board. NONE means CONFIG sees no 630.

Below the list, CONFIG says whether it sees a 630 color board, and what it sees of a 610:
RAM, DISK, both, NONE SEEN, or UNKNOWN. It can only look where the card is quiet, so with all
the card's parts on it says UNKNOWN.#ix("610")#ix("630")

#sub[Choosing a layout]

A layout your screen can't show would leave you unable to read the way back, so CONFIG shows
each new layout and asks KEEP THIS? (#figref(<fig-keep>)). Press #RETURN to keep it. Press
#ESC, or wait eight seconds, and the old layout comes back by itself. The card remembers the
layout, and programs that know the card read it from there.#ix("screen layouts")

#scr2("keep", "KEEP THIS? in 48X12", "card48", "The settings in 48X12",
  la: <fig-keep>)

#scr("hosts48", "The host slots in 48X12: the network's name and address in the heading",
  width: 3.1in)

#part("Diskette storage techniques")

The 1978 Users Manual taught you to keep programs on cassette. The card keeps them on disks,
and a disk image on the microSD card or a server is safe from a stretched tape. This part
saves a BASIC program under OS-65D 3.1, the version with the friendliest start, then loads it
back.#ix("saving a program")#ix("OS-65D")

#sub[A working disk]

Never save to a master disk. First make a working copy:

+ Copy OS65D31.65D from APPS.IRATA.ONLINE's OSI/DOS/ onto the microSD card, as "A Copy"
  above shows.
+ Open SD, choose OS65D31.65D, and press #key("W") for drive slot 1: read-write.
+ Press #key("P") to check: slot 1 shows R/W OS65D31.65D (#figref(<fig-rw>)).
+ Press #ESC. The computer boots OS-65D 3.1 and its BASIC EXECUTIVE (#figref(<fig-bexec>)).

#scr2("save-drives", "The working copy, read-write in drive A", "bexec", "OS-65D 3.1's BASIC Executive",
  la: <fig-rw>, lb: <fig-bexec>)

#sub[Making a file]

OS-65D keeps each program in a named file, and a file must be made before a program can be
put in it.

+ At FUNCTION? type #tt("UNLOCK") and #RETURN. OS-65D says SYSTEM OPEN, then OK: you are in
  BASIC, with the disk's utilities to hand.
+ Type #tt("RUN\"CREATE\"") and #RETURN. The file creation utility asks for a password: type
  #tt("PASS") and #RETURN.
+ FILE NAME? Type #tt("HELLO") and #RETURN.
+ FIRST TRACK OF FILE? Type #tt("33") and #RETURN. (Tracks 33 to 39 are free on this disk:
  the directory, below, shows what is used.)
+ NUMBER OF TRACKS IN FILE? Type #tt("2") and #RETURN. A BASIC program needs two tracks or
  more: with one, OS-65D's PUT answers ERR \#D, past the end of the file.
+ 8 PAGES PER TRACK. IS THIS OK? (#figref(<fig-create>)) Type #tt("Y") and #RETURN. The
  utility marks out the two tracks on the disk, and says OK.

#sub[Recording a program]

+ Type #tt("NEW") and #RETURN, to clear the utility away.
+ Type your program; here, one line: #tt("10 PRINT \"FUJINET SAVED ME!\"").
+ Type #tt("DISK!\"PUT HELLO\"") and #RETURN. OS-65D writes the program into the file and
  says OK (#figref(<fig-put>)).
+ To see it on the disk, type #tt("RUN\"DIR\"") and #RETURN, then #tt("N") and #RETURN for the
  screen rather than a printer. HELLO is at the end of the list, on tracks 33 to 34
  (#figref(<fig-dir>)).

#scr2("create", "Making the file HELLO", "put", "The program PUT in it",
  la: <fig-create>, lb: <fig-put>)

#sub[Playing back a program]

+ Press #BREAK, then #key("D"). OS-65D 3.1 boots again from the same disk, which is still in
  drive A.
+ At FUNCTION? type #tt("UNLOCK") and #RETURN.
+ Type #tt("DISK!\"LOAD HELLO\"") and #RETURN, then #tt("LIST"). There is your program.
+ Type #tt("RUN"). The computer prints FUJINET SAVED ME! (#figref(<fig-reload>)).

#scr2("dir", "The directory: HELLO on tracks 33 to 34", "reload", "Loaded and run after a reset",
  la: <fig-dir>, lb: <fig-reload>)

The working copy is now a disk image on the microSD card with your program in it. You can
copy it to a server, give it to a friend, or keep it for next time: it will still be there.

#part("Other disks")

The card's drives answer like the 610's, so the disks made for the 610 run from them as they
are. These, all in OSI/DOS/ on APPS.IRATA.ONLINE, were tried in the emulator:#ix("DOS")

- *OS-65D 3.1* starts at its BASIC Executive, as above.
- *OS-65D 3.2* starts at a menu (#figref(<fig-32>)): (1) DISKETTE COPIER copies the whole disk
  in drive A onto the disk in drive B, track by track, which is how to fill a new disk.
- *OS-65D 3.3* starts at its command prompt, A\*. TUTOR5.65D, its tutorial disk five,
  starts at a menu.
- *OS-65D 3.3 with FujiNet BASIC* (OS65D33-FUJINET.65D) is tutorial disk five with network
  commands for its BASIC. It needs the card's memory on, and says FUJINET BASIC 1.0 as it
  starts. The _Programmers Manual_ shows a program, and the _OS-65D FujiNet BASIC Users
  Manual_ has every command.
- *PICO-DOS 1.1* asks MEMORY SIZE? and TERMINAL WIDTH? as BASIC does.
- *CP/M-65* starts at A\>, and DIR lists its disk (#figref(<fig-cpm>)). It writes across the
  whole of video memory, so on a television its left edge may be off the screen.

#scr("os65d32", "OS-65D 3.2's menu", width: 3.1in, label: <fig-32>)

#scr("cpm65", "CP/M-65 and DIR: the whole of video memory", width: 3.1in, whole: true,
  label: <fig-cpm>)

Disk images for the card are .65D files: 40 tracks of the mini-floppy as the drive's head
reads them. Images in other forms (.OS5 for instance) convert with the tool mk65d.py, in the
card's firmware at github.com/tschak909/fujinet-firmware, branch osic1p-dev, in
pico/osic1p/tools.#ix(".65D")

#part("Onwards to new projects")

This is the end of the formal portion of the Manual. The FujiNet does much more than disks:
it reaches servers, reads web pages, and talks to other computers, for programs that ask it.
The companion _Programmers Manual_ shows how, in BASIC, in 6502 assembly language, and in C.
