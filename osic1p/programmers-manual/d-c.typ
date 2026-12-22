// D. C WITH FUJINET-LIB
#import "lib.typ": *

#section("D", "C with fujinet-lib")

#sub[Introduction]

fujinet-lib is the FujiNet project's C library: the same calls on every computer a FujiNet
serves, so a program written for one can be built for another. Its osic1p target speaks to
the card's pipe, keeping to the rule of one read in its own code, and builds with cc65. This
section's three programs are a NETCAT that watches the keyboard and the network at once, a
reader that has the FujiNet pick fields out of a JSON document, and a mounter that does what
CONFIG does.#ix("fujinet-lib")#ix("C")

#sub[Building]

The programs build with cc65's cl65 against the library's osic1p build. From the listings'
make file:

#lstfile(L("c/Makefile"), from: "CC ", to: "all:", size: 8.6pt)

They load at \$1000 and run up to the stack, which cc65's osic1p map puts at \$8000: so they
need a C1P with all 8K of its own and the card's memory on. Each becomes a boot disk with
#tt("mk65d.py boot"), as in Section C, with #tt("--load 0x1000 --needs-ram").

This edition used the osic1p target from fujinet-lib's work in progress, before it joined a
release: the branch osic1p-dev of github.com/tschak909/fujinet-lib. The disks are
NETCATC.65D, WEATHER.65D and MOUNTER.65D in OSI/MANUAL/ on APPS.IRATA.ONLINE.

#sub[Three things to know about cc65 on the C1P]

+ *Clear the screen first.* cc65's osic1p console has no start-up code: its screen pointer is
  0 until #tt("clrscr()"), and printing before then writes over page zero, where the C stack
  pointer lives.
+ *A new line is two characters.* The console's line feed only moves down a row; a carriage
  return goes to the start. So the programs print #tt("\"\\r\\n\"").
+ *Print with the console.* There is no standard output to #tt("printf") to: the programs use
  #tt("cputs") and #tt("cprintf").

#part("NETCAT in C")

#program("Program 8: NETCAT.C", "c/netcat.c", size: 8.6pt)

#scr("c-netcat", "NETCAT in C", width: 3.0in)

#tt("kbhit()") looks at the keyboard without waiting, forty times for each look at the
network, so text from the far end shows while you type. Its server and its line ends are the
assembly NETCAT's.#ix("NETCAT")

#part("A JSON reader")

Many services answer in JSON. The C1P never has to read it: the FujiNet fetches the document,
parses it itself, and answers queries for single fields as plain text.#ix("JSON")

#program("Program 9: WEATHER.C", "c/weather.c", size: 8.6pt)

#scr("c-weather", "Fields picked out of a JSON document", width: 3.0in)

The document is this Manual's own WEATHER.JSON, on GitHub: a C string holds the small
letters GitHub's paths need. Section B reads the same document in FujiNet BASIC.

#tt("network_json_parse") has the FujiNet read and parse the whole reply. Each
#tt("network_json_query") then asks for one field by its path: #tt("/now/temp"), or
#tt("/days/0/day") for the first day's name.

The library sends 256 bytes of query whatever its length, so the program copies each query
into a buffer of that size first: a shorter one would send whatever follows it in memory
(Appendix F-2).

#part("A mounter")

#program("Program 10: MOUNTER.C", "c/mounter.c", size: 8.6pt)

#scr("c-mounter", "MOUNTER puts OS65D33.65D in drive B", width: 3.0in)

These are CONFIG's own steps, through fujinet-lib's FujiNet calls: read the host slots, mount
a host, open a directory and read its entries, set a drive slot's path, mount the image, and
read the drive slots back. Slot 2 is the C1P's drive B.#ix("mounting")

Here the microSD card holds three of the DOS disks in a folder osi/, copied from
APPS.IRATA.ONLINE's OSI/DOS/ as the _Users Manual_ shows. MOUNTER shows only the first nine
entries of a folder, so it can't page on to OSI/ in APPS.IRATA.ONLINE's long top folder.
