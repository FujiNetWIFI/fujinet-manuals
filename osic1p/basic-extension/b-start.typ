// B. GETTING STARTED: what you need, the disk, the boot, memory, the first command
#import "lib.typ": *

#section("B", "Getting started")

#sub[What you will need]

- A Superboard II or Challenger 1P with the FujiNet card, and the card's 24K of memory turned
  on: 32K in all. CONFIG's settings show the three blocks as ON (_Users Manual_, Section C).
  #ix("memory")
- The FujiNet BASIC disk, OS65D33-FUJINET.65D: OS-65D V3.3 for the C1P, tutorial disk five,
  with FujiNet BASIC added. It is on APPS.IRATA.ONLINE, host slot 3 of a new FujiNet, in the
  folder OSI/DOS/.#ix("OS65D33-FUJINET.65D")#ix("APPS.IRATA.ONLINE")
- For the filesystem commands, a TNFS server to try them on. A public one, such as
  APPS.IRATA.ONLINE, lets you list and read. To save programs and make directories you need
  one of your own: the TNFS server program runs on a PC, a Mac or a Raspberry Pi, and this
  Manual calls it MYHOST.#ix("TNFS")#ix("MYHOST")

#sub[Booting]

+ Switch on. CONFIG appears.
+ Put OS65D33-FUJINET.65D in drive slot A. Read-only is enough for everything in this Manual;
  make it read-write if you will save programs to the disk itself with PUT.
+ Press #ESC. CONFIG mounts the disk and boots it.

OS-65D loads, then runs its BASIC Executive program, BEXEC\*. The first line of BEXEC\* loads
FujiNet BASIC from the disk, which says so for a moment (#figref(<fig-banner>)). Then BEXEC\*
clears the screen and shows the tutorial disk's menu (#figref(<fig-menu>)). It is longer
than the C1P's picture, so its first lines have scrolled away.#ix("booting")#ix("BEXEC*")

#scr2("banner", "FujiNet BASIC installs itself", "menu", "Tutorial disk five's menu",
  la: <fig-banner>, lb: <fig-menu>)

Type #tt("9") and #RETURN to leave the menu for BASIC. OS-65D says THE SYSTEM IS NOW OPEN
FOR MODIFICATION and Ok. BEXEC\* is still in memory, so type #tt("NEW") before you start a
program of your own.

FujiNet BASIC stays until you switch off or press #BREAK: from then on, every command in this
Manual works, from BASIC and at the A\* prompt. #BREAK and #key("D") boot the disk again and
put it back.

#NOTE[IF THE BANNER SAYS NO FUJINET ANSWERS, FUJINET BASIC IS INSTALLED, BUT THE FUJINET
DIDN'T ANSWER IN TWO SECONDS. ITS COMMANDS WILL WAIT HALF A MINUTE EACH FOR AN ANSWER, THEN
GIVE ERR \#F. CHECK THE FUJINET, AND BOOT AGAIN.]

#sub[What gets installed, and where]

FujiNet BASIC is machine language, and takes 7K. It loads at 25600 (hex \$6400), at the top of the
card's memory, and lowers the top of OS-65D's memory to below itself, as OS-65D's own CHANGE
program would. #tt("PEEK(8960)"), the top page of memory, is then 99, and BASIC keeps 10621
bytes for programs and variables (#figref(<fig-first>)).#ix("PEEK(8960)")#ix("FRE(0)")

BEXEC\*'s first line installs it only once, and only with 32K:

#lstfile(P("bexec1"))

With less memory the line does nothing, the menu appears as before, and a FujiNet command
gets ERR \#7, as on a disk without FujiNet BASIC. Section J says how to add the same line to a
disk of your own.

Everything else in OS-65D keeps working: DIR, LOAD, PUT, the menu's programs, files on the
disk. FujiNet BASIC takes the place of two of the tutorial disk's programs, MODEM and
COMPAR, whose tracks it uses.#ix("MODEM")#ix("COMPAR")

#sub[The screen]

OS-65D V3.3 was written for the Challenger 2P and 4P, whose screens are 64 columns wide.
On a C1P its stock screen cuts every line at both edges, and most lines fall below the
picture. FujiNet BASIC's installer sets OS-65D's screen to what the TV shows: 24 lines of 24
characters, or 12 lines of 48 when CONFIG's layout is 48X12 (_Users Manual_, Section C). The
screens in this Manual are in 24 by 24, but one: #figref(<fig-catalog>), in Section E, is
in 48 by 12.#ix("screen layouts")

#sub[Your first command]

At BASIC's Ok, type a FujiNet command in a #tt("DISK!") statement. This one lists the top
folder of a TNFS server (#figref(<fig-first>)):

#typed("DISK!\"NCAT N:TNFS://MYHOST/\"")

#scr("firstcat", "The memory left, then a server's files", label: <fig-first>)

That list came over the network from another computer, onto a machine whose designers were
worried about the price of 4K memory chips. Section E says what its columns mean, and
Section C how the command is put together.
