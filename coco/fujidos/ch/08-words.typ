#import "../style.typ": *

#chapter("8. Ask the FujiNet", subs: ("Words Without Tokens",
  "The Clock", "Who Am I?", "String Helpers"))
#ix("FujiNet words", "Reserved words")

#cols2[
A FujiNet knows things your Computer doesn't: the time, its own network
address, how to make up a number nobody has ever used. This chapter is
the FujiDOS words that ask for them — and a set of string helpers for the
network files of the next chapters.

#sect[Words Without Tokens]
#ix("Tokens", "Syntax errors, unexpected")

When you type a BASIC line, each keyword is squeezed into a one-byte
#strong[token]. Color BASIC, Extended BASIC and Disk BASIC between them
use up nearly every token there is, so FujiDOS words aren't tokens: they
stay as the letters you typed, and FujiDOS looks for them as the line
runs. For you that has a few consequences.

#bl[#strong[They are reserved.] #tt("CONFIG=1") isn't an assignment; it is
the #tt("CONFIG") command followed by #tt("=1"), and that's a
#tt("?SN ERROR"). So is #tt("TIME$=\"12:00:00\"") — the FujiDOS words
can be read, never set.]
#bl[#strong[They are found by their first letters.] A variable whose name
merely #emph[starts] with a command word is taken for the command:
#tt("CONFIGURED=5") and #tt("LOBBYIST=3") are syntax errors too. A string
variable has to match up to its #tt("$"), so #tt("IP$") is taken but
#tt("IPX") is free.]
#bl[#strong[#tt("LET") is the way out.] #tt("LET CONFIG=1") is an ordinary
assignment, for any variable that collides with a command word.]
#bl[#strong[#tt("FPRINT ON") needs its space.] #tt("ON") has to be BASIC's
own #tt("ON"), so #tt("FPRINTON") is a syntax error.]

#fig("15", [Reserved words.], vdg("screens/reserved.bin", to: 12))

Command words work anywhere a statement starts — after a line number, a
colon, #tt("THEN") or #tt("ELSE"). Function words work anywhere a value
can go. Neither is ever looked for inside quotes, a #tt("REM") or a
#tt("DATA") line. Appendix B lists them all.

#sect[The Clock]
#ix("TIME$ and DATE$", "Clock")

#stmt("TIME$", syntax: ("TIME$",), errors: [none])[The FujiNet's time, as
#tt("HH:MM:SS") on a 24-hour clock.]

#stmt("DATE$", syntax: ("DATE$",), errors: [none])[The FujiNet's date, as
#tt("YYYY-MM-DD").]

The FujiNet sets its clock from the network, in the time zone chosen in
its web control panel (Coordinated Universal Time until you choose
one). If the FujiNet doesn't answer — on a serial-port ROM, after about a
second and a half — #tt("TIME$") and #tt("DATE$") are #tt("\"\"").

#basbox("10 CLS
20 PRINT @235,DATE$;
30 PRINT @268,TIME$;
40 GOTO 20")

That's a desk clock; press #key("BREAK") to stop it.

#colbreak()

#sect[Who Am I?]
#ix("IP$", "GUID$")

#stmt("IP$", syntax: ("IP$",), errors: [none])[The FujiNet's IP address on
your network, such as #tt("192.168.1.50"). #tt("\"\"") if it has none
yet or doesn't answer.]

#stmt("GUID$", syntax: ("GUID$",), errors: [none])[A new GUID — a 36-character
identifier, different every time, and different from every other one
anyone will ever make. #tt("\"\"") if the FujiNet doesn't answer.]

A GUID is a handy name for something your program creates: a game, a
message, an entry in an online scoreboard. It is in lower case, which a
32-column screen shows in inverse video:

#fig("16", [IP\$, TIME\$, DATE\$ and GUID\$.], vdg("screens/words-net.bin", to: 13))

#tt("FINFO") (Chapter 3) prints the rest of what the FujiNet knows about
its network.

#sect[String Helpers]
#ix("String functions", "UCASE$", "LCASE$", "TRIM$", "URLENCODE$", "FIELD$")

Five functions for tidying text — the kind that comes back from the
network.

#stmt("UCASE$", syntax: ("UCASE$({string})", "LCASE$({string})"),
  errors: [?TM not a string], words: ("UCASE$", "LCASE$"))[The string with
a–z made capitals (#tt("UCASE$")) or A–Z made lower case
(#tt("LCASE$")). Nothing else changes.]

#stmt("TRIM$", syntax: ("TRIM$({string})",), errors: [?TM])[The string
without the spaces and control characters — carriage returns, line feeds,
tabs — at either end.]

#stmt("URLENCODE$", syntax: ("URLENCODE$({string})",),
  errors: [?LS result over 255 characters; ?TM])[The string made safe to
put in a web address: every character but letters, digits and
#tt("- . _ ~") becomes #tt("%") and two hexadecimal digits. A space is
#tt("%20").]

#stmt("FIELD$", syntax: ("FIELD$({string},{n},{delimiter})",),
  errors: [?FC #syn("{n}") not 1–255, or #syn("{delimiter}") empty;
  ?TM])[Piece #syn("{n}") of #syn("{string}"), cut wherever
#syn("{delimiter}") appears (it may be more than one character).
#tt("\"\"") if there are fewer pieces. Two delimiters side by side make an
empty piece.]

#fig("17", [The string helpers.], vdg("screens/words-str.bin", to: 15))

Don't confuse #tt("FIELD$") with Disk BASIC's #tt("FIELD") statement
(Chapter 7); the #tt("$") and the parentheses tell them apart.

#v(4pt)
#gbar
]
