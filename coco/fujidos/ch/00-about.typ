#import "../style.typ": *

#chapter("About This Book")
#ix("FujiDOS, described")

#cols2[
This book shows you how to read and write on a disk with FujiDOS — and
how to read and write on the network, which FujiDOS treats as one more
kind of disk. When we wrote it, we had three groups of people in mind.

#strong[The first group includes all of you who already know Disk
Extended Color BASIC.] You'll find your old friends here, unchanged:
#tt("DIR"), #tt("SAVE"), #tt("OPEN"), #tt("FIELD"). Skim Section I for
what is new — drive numbers up to 255, the FujiNet's drive slots, the
line-recall keys — then go straight to Chapters 8 through 11, where the
FujiNet words live.

#strong[The second group is those of you who have never kept a program
on a disk.] Read Section I from the start. It tells you how to start
FujiDOS and what every disk command does, with nothing assumed. You
don't need to know anything about programming to read it.

#strong[The third group is the programmers.] Section II is yours: the
two kinds of disk file every Disk BASIC knows, then network files —
web pages, JSON, XML, raw TCP connections — opened with the same
#tt("OPEN") statement and read with the same #tt("LINE INPUT #").
Section III goes inside the ROM, for machine-language programmers.

#colbreak()

#sect[Why FujiDOS?]

Your Color Computer's disk system was designed in 1981 for four floppy
drives. A FujiNet has no floppy drives at all. It has a microSD card and
the whole of the network behind it, and it hands your Computer whatever
disk you like, as if it were in a drive.

The disk ROM that does the talking is #strong[HDB-DOS], which has spoken
DriveWire to disk servers for twenty years. #strong[FujiDOS] is HDB-DOS
with one more thing added: words for everything a FujiNet can do that a
disk drive can't. With FujiDOS your BASIC program can ask the FujiNet for
the time, read a web page a line at a time, pick one value out of a JSON
reply, draw a QR code, or go back to the FujiNet's CONFIG program — each
with a single word.

#sect[How to Use This Book]

Appendix D gathers every command on a few pages. When you want to know exactly what
one word does, look it up in the index: every command has a card, like
this one, with what you type and the errors it can give:

#stmt("TIME$", syntax: ("TIME$",), errors: [none — #tt("\"\"") if the
FujiNet doesn't answer], words: ("TIME$ (sample)",))[The FujiNet's clock,
as #tt("HH:MM:SS"). Chapter 8.]

What you type is set #tt("LIKE THIS"). On a card, the parts you choose
are in #syn("{italic}"). The screens in this book were copied, byte for
byte, from a Color Computer running FujiDOS 1.3, and set in the
Computer's own characters, exactly as it drew them.

#v(4pt)
#gbar
]
