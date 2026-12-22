// G. READING JSON: NJSONPARSE, NJSONQUERY, WHEREAMI
#import "lib.typ": *

#section("G", "Reading JSON")

Most of the web's services answer in JSON: braces, brackets, quoted names and values, easy
for a server and a long job for a 6502. So the 6502 doesn't do it. The FujiNet takes the
whole reply apart itself, and BASIC asks it for one value at a time, by name, as a
string.#ix("JSON")

It is always the same three steps: NOPEN the reply, NJSONPARSE it, then NJSONQUERY each value
you want.

#command("NJSONPARSE", "NJSONPARSE ch")

Reads the JSON on open channel _ch_ and takes it apart, ready for NJSONQUERY. Open the
channel for reading (mode 4) with translation 0 first. Parse once; ask as often as you like.

#errs[ERR \#8 for a channel out of range, ERR \#E refused, ERR \#F no FujiNet.]

#command("NJSONQUERY", "NJSONQUERY ch,v$,query")

Finds one value in the parsed reply and puts it, as a string, in the string variable _v\$_.
The _query_ is a path from the top of the reply, a name after each slash:

#ttable(columns: (1.6in, 1fr),
  [Query], [Finds],
  [/CITY], [the value named city, at the top],
  [/MAIN/TEMP], [temp, inside the object named main],
  [/RESULTS/0/NAME], [name, in the first object of the list named results])

A number counts places in a list, from 0. Every value comes as a string: use #tt("VAL()")
for a number. True and false come as TRUE and FALSE. A value that isn't there comes as an
empty string, so test #tt("LEN(v$)"). A value longer than 255 characters is cut to its first
255 characters.

Most JSON names are in small letters, but the FujiNet matches a name whatever its case:
#tt("/CITY") finds city. So a query can be typed with #SHIFTLOCK down, as the rest of a C1P
program is. The values come as the server sent them, small letters and all.

#errs[ERR \#7 at the A\* prompt, ERR \#8 for a channel out of range, ERR \#E refused, ERR \#F
no FujiNet.]

#part("Where am I?")

#block(breakable: false)[IP-API.COM answers with your network's address and where it is, in
JSON:#ix("IP-API.COM")#ix("WHEREAMI")

#prog("whereami", "Whereami: three values from a JSON service")]

#scr("whereami", "WHEREAMI run", label: <fig-whereami>)

Nine lines: no counting of brackets, no cutting of strings. Any JSON service on the network,
for the weather, the time, the news, or your own, is a few lines of BASIC away.
