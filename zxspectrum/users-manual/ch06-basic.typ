#import "lib.typ": *

#chapter(6, "FujiNet from BASIC", label: <basic>)

Everything CONFIG does can also be done from BASIC, with a family of new statements that
all begin with *%*. They work the same in a program as typed on their own. On a 16K
Spectrum they are the only way to use the FujiNet, since CONFIG needs 48K: switch on and
the card says so, mounts slot 1 and loads it if there is anything there, or else waits for
#BREAK and gives you BASIC (#figref(<start16k>)).
#ix("% statements") #ix("16K Spectrum")

#scr("start16k", [A 16K Spectrum at power on], label: <start16k>, placement: bottom)

#sect("Typing a % statement")
At the start of a line the cursor is #cursor("K"), and a letter key would give a keyword.
So type the *%* first: #SS with #key("5"). The cursor changes to #cursor("L"), and you can
type the rest of the word letter by letter, then anything after it, then #ENTER. For
instance

#typed("%hosts")

is #SS and #key("5"), then #key("H"), #key("O"), #key("S"), #key("T"), #key("S") and #ENTER.

The statements belong to 48 BASIC. On a 128 or a grey +2 they work in 128 BASIC as well.
On a +2A, +2B or +3 choose 48 BASIC from the opening menu first (#figref(<menu-plus3>)):
+3 BASIC checks every line itself before the card can see it, and calls a *%* statement a
mistake.
#ix("48 BASIC") #ix("+3 BASIC")

#scr("menu-plus3", [The +3's menu: choose 48 BASIC], label: <menu-plus3>)

#sect("The FujiNet and its network")
*%info* shows the FujiNet's settings: the Wi-Fi network it is on, its name and addresses,
and its firmware's version (#figref(<pct-info>)). *%wifi* says which network it is on and
whether it is connected, and *%wifi "name","password"* joins another. *%scan* lists the
networks the FujiNet can hear, with their signal strength (#figref(<pct-scan>)).
#ix("%info") #ix("%wifi") #ix("%scan")

#pair(
  scr("pct-info", [%info], width: 0.47 * text-w, label: <pct-info>, placement: none),
  scr("pct-scan", [%scan], width: 0.47 * text-w, label: <pct-scan>, placement: none))

*%time* gives the date and time from the FujiNet's clock, which it sets from the internet,
and *%card* the card's settings as a number (#chref(<settings>)). #figref(<pct-misc>) shows
*%time*, *%wifi* and *%card* one after the other.
#ix("%time") #ix("%card")

#scr("pct-misc", [%time, %wifi and %card], label: <pct-misc>)

#sect("Hosts, folders and slots")
*%hosts* lists the eight host slots, and *%host 4,"fujinet.pl"* puts a server's name in
host slot 4 (#figref(<pct-host>)); use *"SD"* for the microSD card. *%cat* lists a folder:
*%cat 1,"/zx/tapes"* is the folder zx/tapes on host 1 (#figref(<pct-cat>)), *%cat 2* the
top of host 2, and *%cat* on its own the top of host 1.
#ix("%hosts") #ix("%host") #ix("%cat")

#pair(
  scr("pct-host", [%host, then %hosts], width: 0.47 * text-w, label: <pct-host>, placement: none),
  scr("pct-cat", [%cat 1,"/zx/tapes"], width: 0.47 * text-w, label: <pct-cat>, placement: none))

*%mount 1,1,"/zx/tapes/taptest.tap"* puts that file from host 1 into device slot 1, read
only, and *%umount 1* empties slot 1 again. *%devices* lists the device slots
(#figref(<pct-devices>)): each line gives the slot, then the host slot it came from and R
for read only or W for read/write, then the file's name.
#ix("%mount") #ix("%umount") #ix("%devices")

#scr("pct-devices", [%devices, with two slots filled], label: <pct-devices>)

#sect("Loading and leaving")
*%boot* loads what is in slot 1 straight away, just as #BREAK in CONFIG does; *%boot 3*
loads slot 3 instead. *%config* starts CONFIG, as if you had switched off and on.
#ix("%boot") #ix("%config")

*%tapein* makes the tape in slot 1 the one LOAD, VERIFY and MERGE read from, wound to its
start; *%tapein 2* uses slot 2's. Then *LOAD ""* loads from it at once, as in
#figref(<pct-tapein>). This is how to load the second tape of a program that comes on two.
#ix("%tapein") #ix("LOAD")

#scr("pct-tapein", [%tapein, then LOAD ""], label: <pct-tapein>)

#b("%tapeout \"N:SD:///zx/mine.tap\"") sends every SAVE after it into that tape file, on the SD
card, until *%tapeout* on its own closes it. #b("%snapdir \"N:SD:///zx/snaps/\"") chooses the
folder the NMI button's snapshots go in.
#ix("%tapeout") #ix("%snapdir")

#sect("Names on the network")
Statements that read or write a file by itself (*%tapeout*, *%snapdir*, *%aload* and
*%asave*) take the file's full FujiNet name. It starts with *N:*, then how to reach it,
then where it is:

#ztable(columns: (55%, 1fr),
  [Name], [Means],
  [`N:SD:///zx/mine.tap`], [the file zx/mine.tap on the microSD card (note the three
    strokes)],
  [`N:TNFS://fujinet.online/zx/x.tap`], [a file on a FujiNet server],
  [`N:HTTP://example.com/a.scr`], [a file on a web server, to read],
)

#sect("When something goes wrong")
#ix("reports")
The *%* statements report trouble as BASIC does, at the bottom of the screen, with the line
and statement after a comma:

#ztable(columns: (42%, 1fr),
  [Report], [Means],
  [FujiNet not answering], [The card can't reach the FujiNet: is its USB-C lead in?],
  [FujiNet refused], [The FujiNet couldn't do it: an empty host slot, a name it can't
    find, a server that won't answer],
  [No boot image], [*%boot* found nothing in that slot the card could load],
  [The card cannot boot it], [The file isn't a program the card can load, or it needs
    another Spectrum],
  [Not a tape], [*%tapein* was given a slot with no tape in it],
  [B Integer out of range], [A slot or host number not between 1 and 8],
)

#figref(<pct-error>) shows one. A word after *%* that isn't one of these statements is
caught as you type, like any other typing mistake: the line stays at the bottom of the
screen with a flashing #cursor("?") where the mistake is.

#scr("pct-error", [*%boot 4* with slot 4 empty], label: <pct-error>)

#sect("All the statements")
The Programmer's Manual explains the last three, which are for programs.

#ztable(columns: (44%, 1fr),
  [Statement], [Does],
  [%info], [Shows the FujiNet's settings],
  [%wifi], [Shows the network], [%wifi "name","password"], [Joins a network],
  [%scan], [Lists the networks the FujiNet hears],
  [%time], [Shows the date and time],
  [%hosts], [Lists the host slots], [%host n,"name"], [Fills host slot n],
  [%cat \[h\[,"folder"\]\]], [Lists a folder on host h (1)],
  [%devices], [Lists the device slots],
  [%mount d,h,"file"], [Puts a file from host h in device slot d, read only],
  [%umount d], [Empties device slot d],
  [%boot \[d\]], [Loads device slot d (1)],
  [%config], [Starts CONFIG],
  [%card \[n\]], [Shows, or sets, the card's settings],
  [%tapein \[d\]], [LOAD reads the tape in slot d (1)],
  [%tapeout \["file"\]], [SAVE writes into a tape file; on its own, stops],
  [%snapdir "folder"], [Where NMI snapshots go],
  [%lprint], [LPRINT and LLIST print text on the FujiNet (#chref(<printing>))],
  [%aload "file" CODE a], [Loads a file into memory from address a],
  [%asave "file" CODE a,n], [Saves n bytes from address a into a file],
  [%open \#s,"url" #h(0.3em) %close \#s], [Joins stream s to the network],
)
