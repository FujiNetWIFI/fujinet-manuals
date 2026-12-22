// J. APPENDICES: the commands on a page, errors and codes, the memory map, how it
// joins OS-65D, what today's firmware does, installing on your own disk
#import "lib.typ": *

#section("J", "Appendices")

#part("The commands on one page")

_ch_ is a channel, 1 to 7 (0 for N8, where it says so); _spec_ a device spec; _n_ a number;
_v_ a numeric variable and _v\$_ a string variable the command sets; _s_ a string.
#ix("command summary")

#ttable(columns: (1.15in, 1.75in, 1fr), size: 9pt,
  [Command], [Arguments], [Does],
  [NOPEN], [ch,spec,mode,trans], [opens a channel],
  [NCLOSE], [ch], [closes it],
  [NSTATUS], [ch,v,v,v], [bytes waiting, connected, error code],
  [NREAD], [ch,v\$,n], [reads up to n bytes (0 to 255)],
  [NWRITE], [ch,s,n], [writes the first n bytes of s],
  [NJSONPARSE], [ch], [parses the channel's JSON],
  [NJSONQUERY], [ch,v\$,query], [one JSON value, by its path],
  [NACCEPT], [ch], [takes a call on a listening channel],
  [NLOGIN], [ch,user,password], [a login for the channel's next open (0: N8)],
  [NHTTPMODE], [ch,mode], [an HTTP channel's body, headers or POST],
  [NCD], [spec], [chooses the filesystem commands' folder],
  [NCAT, NDIR], [\[spec\]], [lists a folder in 24 columns],
  [NCATALOG], [\[spec\]], [lists a folder in the FujiNet's long lines],
  [NMKDIR], [spec], [makes a folder],
  [NRMDIR], [spec], [removes a folder],
  [NDEL], [spec], [deletes a file],
  [NTYPE], [spec], [puts a text file on the screen],
  [NTRANS], [ch,trans], [NTYPE's translation],
  [NSAVE, NPUT], [spec], [saves the program in memory],
  [NLOAD], [spec], [loads a program (at Ok or A\* only)])

#grid(columns: (1fr, 1fr), column-gutter: 0.3in,
  ttable(columns: (0.6in, 1fr), size: 9pt, [Mode], [Is],
    [4], [read], [6], [a folder's list], [8], [write], [12], [read and write],
    [13], [HTTP POST]),
  ttable(columns: (0.6in, 1fr), size: 9pt, [Trans], [Line ends],
    [0], [as they are], [1], [CR], [2], [LF], [3], [CR LF], [4], [PETSCII]))

The printer is device 4: #tt("PRINT #4"), #tt("LIST #4"), #tt("DISK!\"IO ,08\"") (all
output) and #tt("DISK!\"IO ,0A\"") (the screen as well).

#part("Errors and codes")

#ttable(columns: (1.35in, 1.05in, 1fr),
  [Message], [PEEK(25603)], [Means],
  [ERR \#7 ERROR], [7], [wrong arguments; NLOAD in a program; a variable at A\*],
  [ERR \#8 ERROR], [8], [a channel or number out of range],
  [ERR \#C ERROR], [12], [not found],
  [ERR \#E ERROR], [14], [the FujiNet refused],
  [ERR \#F ERROR], [15], [no FujiNet answered in half a minute])

BASIC's own errors come from arguments: #tt("?SN") for a mistake in an expression,
#tt("?TM") for a string where a number belongs or the other way about, #tt("?FC") for a
number outside 0 to 255, #tt("?OM") for NLOAD's program too big. #tt("TRAP") catches all of
them, and PEEK(25603) keeps the last ERR number.#ix("errors")#ix("PEEK(25603)")

NSTATUS's error code, and PEEK(25604) after an ERR, are the FujiNet's own codes. The ones a
program meets most:#ix("status codes")#ix("PEEK(25604)")

#ttable(columns: (0.7in, 1fr, 0.7in, 1fr), size: 9pt,
  [Code], [Means], [Code], [Means],
  [1], [all is well], [200], [the connection was refused],
  [136], [the end of the data], [201], [the network can't be reached],
  [138], [timed out], [202], [the connection timed out],
  [144], [a fatal error], [204], [the connection was reset],
  [151], [the file is there already], [207], [not connected],
  [162], [no space left], [209], [no one is calling],
  [165], [a spec the FujiNet can't use], [212], [wrong user name or password],
  [167], [access denied], [213], [the JSON couldn't be parsed],
  [170], [file not found], [214, 215], [the client's or the server's error])

#part("The memory map")

#ttable(columns: (1.3in, 1fr),
  [Address], [Holds],
  [\$0000-\$00FF], [page 0: BASIC's, or the DOS's while it runs; the other waits at \$2F79],
  [\$0100-\$01FF], [the 6502's stack],
  [\$0200-\$22FF], [BASIC],
  [\$2300-\$3A78], [OS-65D: the DOS, its buffers, the screen driver],
  [\$3A79-\$3A7E], [the program's header: where it starts and ends, its tracks],
  [\$3A7F up], [your program, then its variables and arrays],
  [down from \$63FF], [your strings],
  [\$6400-\$7FFF], [FujiNet BASIC],
  [\$C000-\$C2FF], [the FujiNet card's registers (_Programmers Manual_)],
  [\$D000-\$D3FF], [the screen],
  [\$D800], [the screen's layout: bit 0 set for 48 by 12],
  [\$DF00], [the keyboard],
  [\$F800-\$FFFF], [the monitor ROM])
#ix("memory map")

The first bytes of FujiNet BASIC are for programs to PEEK: at 25600 (\$6400) a jump to the
installer, at 25603 the last ERR number, at 25604 the FujiNet's last error code, and at 25605
the version, 16 for 1.0. Then come the installer, the commands, and their buffers, to just
below \$8000.
While a command runs it borrows six bytes of page 0, \$F0 to \$F5, and puts them back.

#part("How FujiNet BASIC joins OS-65D")

The installer changes four places in OS-65D, and checks first that each holds the bytes
OS-65D V3.3 has there. On any other version it changes nothing and says FUJINET BASIC NEEDS
OS-65D V3.3.#ix("installer")

- *The command dispatcher,* at \$2A84, which every DOS command goes through, from
  #tt("DISK!") and from A\*. It now jumps to FujiNet BASIC, which matches the command's first
  word against its twenty-two names. Any other word goes on to OS-65D's own table, as before.
- *Device 4's output,* at \$2317: the printer driver of Section I.
- *The A\* prompt's line input,* at \$2A6D to \$2A74: FujiNet BASIC's own, of 64 characters.
  COPIER calls OS-65D's own line input still, and gets its 17.
- *The screen driver's two windows,* at \$32F0 and \$32F6, set for the C1P's TV, and its
  ESC CTRL+T and ESC CTRL+U, which switch between them, pointed at the C1P's \$D800 in place
  of the Challenger 4P's \$DE00. A driver that isn't V3.3's stock one is left alone.

A command given with #tt("DISK!") runs in BASIC's half of the machine, with BASIC's page 0 in
place, so it works out expressions and sets variables with BASIC's own routines, and returns
through #tt("DISK!")'s own ending. Its errors go the way OS-65D's disk errors go: the DOS
prints #tt("ERR #"), then BASIC's error handling takes over, where #tt("TRAP") finds it. At
A\* a command runs in the DOS's half, with what was typed.

The commands talk to the FujiNet through the card's pipe at \$C200, in FujiNet's packets:
channels 1 to 7 are its network units N1 to N7, the filesystem commands use N8, and device 4
is its printer. The _Programmers Manual_ describes the pipe and the packets.

#part("What today's firmware does")

Two things the FujiNet's firmware does today shape how FujiNet BASIC behaves. Both may change
as the firmware does.

#lead[A device that never answers.] When the FujiNet is asked something by a device that is
turned off, as a printer off in its settings, it gives no answer at all, and the card holds
the computer's next request for about 32 seconds before it gives up. FujiNet BASIC waits 33
seconds for any answer, so that it outlasts the hold, then gives ERR \#F; device 4 then stops
asking. That is the half minute in Sections B, C and I.

#lead[A spec that comes to nothing.] The firmware crashes, and the FujiNet restarts, if it
is sent a spec with nothing in it but #tt("N:") when no folder has been chosen. FujiNet BASIC never sends
one: an empty spec is ERR \#7, and NCAT, NDIR and NCATALOG with no spec send #tt("N:*"), the
whole of the folder chosen.

#part("Installing on a disk of your own")

FujiNet BASIC is three tracks on the disk: FUJNET, on tracks 37 to 39 of OS65D33-FUJINET.65D,
in place of tutorial disk five's MODEM and COMPAR. With 8, 8 and 6 pages, they load at
\$6400, \$6C00 and \$7400. To give a disk of your own FujiNet BASIC, copy the tracks to three
tracks in a row that hold nothing you need, and put the line that loads them first in its
BEXEC\*.#ix("installing on your own disk")

The line in BEXEC\* loads the first track with #tt("CA"), and FujiNet BASIC loads the two
after it itself, wherever they are. Its test of #tt("PEEK(8960)") installs it once, and only
with 32K: a second run of BEXEC\* finds the top of memory lowered already.

Here the disk of your own is a copy of tutorial disk five, whose tracks 37 to 39 hold MODEM
and COMPAR, which it can spare. Use your own disk's three tracks in their place.

+ With CONFIG, put OS65D33-FUJINET.65D in drive A and your disk in drive B, read-write. Boot,
  and press #tt("9") at the menu.
+ Add the line to drive B's BEXEC\*. Type, with #RETURN after each:
  #syn("NEW", "DISK!\"SE B\"", "DISK!\"LOAD BEXEC*\"",
    "1 IFPEEK(8960)>126THENDISK!\"CA 6400=37,1\":DISK!\"GO 6400\"",
    "DISK!\"PUT BEXEC*\"", "DISK!\"SE A\"")
  On a disk where you use other tracks, put your first one in place of 37.
+ Copy the tracks. #tt("EXIT") to the A\* prompt, then copy each through memory at \$5400,
  which is free: #tt("CA") loads a track from drive A, and #tt("SA") saves it on drive B,
  whose prompt is B\* (#figref(<fig-owndisk>)):
  #syn("CA 5400=37,1", "SE B", "SA 37,1=5400/8", "SE A",
    "CA 5400=38,1", "SE B", "SA 38,1=5400/8", "SE A",
    "CA 5400=39,1", "SE B", "SA 39,1=5400/6", "SE A")
+ #tt("RE B") goes back to BASIC. Your disk now boots with FujiNet BASIC.

#scr("owndisk", "Copying the tracks: the last two of the three", width: 3.1in,
  label: <fig-owndisk>)
