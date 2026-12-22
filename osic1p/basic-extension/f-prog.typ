// F. PROGRAMS OVER THE NETWORK: NSAVE/NPUT, NLOAD
#import "lib.typ": *

#section("F", "Programs over the network")

Two commands keep BASIC programs on a server: one library, reachable from every C1P in the
house, or in the world. Like the filesystem commands, they run on N8, take a spec, and work
in NCD's folder.#ix("programs, saving and loading")

#command("NSAVE", "NSAVE spec", also: ("NPUT",))

Saves the program in memory to the file _spec_ names. It writes the bytes OS-65D's PUT
writes on a disk: the program, tokens and all, with its six-byte header in front. It leaves off PUT's padding to whole tracks, so a short program
makes a short file. NPUT is the same command under OS-65D's name for it.#ix("NSAVE")

#syn("DISK!\"NSAVE N:TNFS://MYHOST/LIB/HELLO.BAS\"")

#errs[ERR \#7 for a missing spec, ERR \#E refused (a server you may not write to), ERR \#F
no FujiNet.]

#command("NLOAD", "NLOAD spec")

Loads the program in the file _spec_ names, in place of the one in memory, and leaves it as
LOAD does: #tt("LIST") and #tt("RUN") work at once, and the variables are cleared. It loads
what NSAVE wrote, and also what PUT wrote on an OS-65D disk, copied from the disk to the
server.#ix("NLOAD")

#warning[NLOAD WORKS ONLY TYPED AT OK OR AT THE A\* PROMPT. IN A PROGRAM IT GIVES ERR \#7:
IT WOULD PULL THE PROGRAM OUT FROM UNDER ITSELF.]

#errs[ERR \#C if the file isn't there, and the program in memory is left as it was. #tt("?OM ERROR") if it won't fit in memory, and memory is left as after #tt("NEW"). ERR \#7 for a
missing spec or in a program, ERR \#E refused, ERR \#F no FujiNet.]

#part("A library session")

#figref(<fig-library>) types a one-line program, saves it on MYHOST, clears memory, loads it
back and runs it. #figref(<fig-stars>) loads a program that was in the library already.

#scr2("library", "NSAVE, NEW, NLOAD, RUN", "stars", "A program from the library",
  la: <fig-library>, lb: <fig-stars>)

A saved program is BASIC's tokens, not text: compact, quick to load, and for OS-65D only.
To give a listing to people with other computers, print it on the FujiNet's printer
(Section I).
