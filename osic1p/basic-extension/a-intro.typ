// A. INTRODUCTION: what FujiNet BASIC adds, why DOS commands, how the book is laid out
#import "lib.typ": *

#section("A", "Introduction")

#sub[What FujiNet BASIC is]

FujiNet BASIC adds the FujiNet's network to OS-65D V3.3, Ohio Scientific's disk operating
system for the Superboard II and Challenger 1P. With it, a BASIC program can fetch a page
from a web server, read one value out of a JSON reply, keep its files on a server across
the room or across the world, wait for another computer to call it, and print on the
FujiNet's printer.#ix("FujiNet BASIC")#ix("OS-65D")

It is not a new BASIC. OS-65D's BASIC is still the BASIC you know, with every statement and
every quirk it had in 1981. FujiNet BASIC adds twenty-two *DOS commands*, the kind OS-65D
already has: DIR, CALL, PUT, LOAD. Like them, the new ones are given to the DOS in one of two
ways:

- from BASIC, in a #tt("DISK!") statement, as #tt("DISK!\"NOPEN 1,U$,4,0\"");
- at the DOS's own prompt, #tt("A*"), typed bare: #tt("NCAT N:TNFS://MYHOST/").#ix("DISK!")#ix("A* prompt")

The names begin with N, for network. They are the names the same commands have on the Apple
II, the Coleco Adam and the other computers the FujiNet serves, so a program, or a habit,
moves between them with little more than its spelling of the command changed. On the Apple II
a command is printed after a CHR\$(4); on OS-65D it goes in a #tt("DISK!") string, which is
OS-65D's way to the same place.

#sub[Why DOS commands]

OS-65D's BASIC keeps its keywords in a table in memory, and new ones could be added there.
FujiNet BASIC doesn't: a new keyword would make programs that LIST and run only on a machine
that has it, and would break the BASIC that other programs on the disk expect. A DOS command
is a string, which every OS-65D BASIC already passes along with #tt("DISK!"). A program that
uses FujiNet BASIC lists, saves and loads on any OS-65D V3.3, and a machine without FujiNet
BASIC answers its commands with the DOS's own error for a command it doesn't know,
ERR \#7.

#sub[What you should know already]

This Manual assumes you can write a program in OS-65D's BASIC, and that you know your way
around OS-65D: the BASIC Executive's menu, the #tt("DISK!") statement, the A\* prompt, and
#tt("TRAP"). It needs no machine language. Section J shows where FujiNet BASIC sits in memory
and how it joins the DOS, and Section K reprints every line of it, for when you are curious.

How to set up the card, and how its CONFIG program puts disks in the drives, is in the
_FujiNet Superboard II / Challenger 1P Users Manual_. The card's workings, and programming
the FujiNet in machine language and C, are in the _Programmers Manual_.

#sub[How the commands are laid out]

#block(breakable: false)[Sections D to I give each command an entry like this one:

#command("NCLOSE", "NCLOSE ch", mark: false)

Its name, then the way it is typed, with what you supply in small letters. Then a table of
the arguments, what the command does, the errors it can give, and, most often, a program and
the screen it made. Section C says what kinds of argument there are; Section J has every
command on one page.]

The examples name four servers. ICANHAZIP.COM, IP-API.COM and HTTPBIN.ORG are real public
services: type the examples as they stand, and they will answer you. (The answers printed
here came from stand-ins that answer as they do; see the inside cover.) MYHOST is a TNFS
server of your own: put its name, or its address, in its place. Section B says how to get one.#ix("MYHOST")
