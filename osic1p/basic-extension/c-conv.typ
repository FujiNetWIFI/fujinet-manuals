// C. COMMAND CONVENTIONS: DISK! and A*, arguments, channels, specs, modes, errors
#import "lib.typ": *

#section("C", "Command conventions")

#sub[From BASIC: DISK!]

In BASIC, a FujiNet command is the string of a #tt("DISK!") statement, as OS-65D's own
commands are. It works typed at Ok, and in a program:#ix("DISK!")

#syn("DISK!\"NOPEN 1,N:HTTP://ICANHAZIP.COM/,4,0\"", "100 DISK!\"NCLOSE 1\"")

The string may be any string expression. This one types the file whose name is in L\$:

#syn("DISK!\"NTYPE \"+L$")

A program line can hold more than one, with colons, and #tt("IF") can choose one:

#syn("80 IF BW=0 THEN DISK!\"NCLOSE 1\":END")

#sub[At the DOS's prompt, A\*]

#tt("EXIT") leaves BASIC for the DOS's own prompt, A\*. OS-65D first says how many tracks the
program in memory would take on disk: 01 TRACK. At A\*, a FujiNet command is typed bare, as
#tt("DIR") is. #tt("RE B") goes back to BASIC, the program still in place
(#figref(<fig-astar>)).#ix("A* prompt")#ix("EXIT")#ix("RE B")

#scr("astar", "Two commands at the A* prompt", label: <fig-astar>)

OS-65D's A\* prompt takes 17 characters at most, too few for a network address. FujiNet BASIC
lets it take 64, for every command, its own and OS-65D's.

At A\* there are no variables, so the arguments are written out: numbers in digits, strings
as they stand. NSTATUS, NREAD and NJSONQUERY give their answers in variables, so they work
only from BASIC; at A\* they give ERR \#7.

#sub[Names]

A command's name is a whole word, followed by a space and its arguments, separated by commas.
Capitals or small letters both do: #tt("ncat") is #tt("NCAT"). (With #SHIFTLOCK up, the C1P
types small letters.) A word that isn't one of FujiNet BASIC's names goes on to OS-65D,
which answers as it always has: #tt("NCATS") is not #tt("NCAT"), and OS-65D's own commands,
as #tt("DIR"), are untouched.#ix("names")

#sub[Arguments]

Each command's entry names what it takes. There are three kinds of argument.#ix("arguments")

#lead[A number] is any BASIC expression that comes to 0 to 255: #tt("1"), #tt("C"),
#tt("LEN(A$)"), #tt("BW-1"). Anything else is BASIC's #tt("?FC ERROR"). At A\*, a number is
written in digits. A number the command can't use, as channel 9, gives ERR \#8.

#lead[A variable] is where a command puts an answer: a numeric variable (#tt("BW")), an
integer variable (#tt("BW%")) or an array element (#tt("ER(1)")); for a string, a string
variable (#tt("A$")) or a string array element. A variable that doesn't exist yet is made, as
BASIC makes one, so you needn't set it first. The wrong kind of variable is BASIC's
#tt("?TM ERROR").

#lead[A string], most often a device spec, can be written three ways.

- In quotes, as #tt("\"N:TNFS://MYHOST/\""). Inside a #tt("DISK!") string the quotes have to
  be made with #tt("CHR$(34)"), so this way is for the A\* prompt, and for strings built
  up in a program.
- As a string expression: anything with a \$ outside quotes, as #tt("U$") or
  #tt("\"N:HTTP://\"+H$+\"/\""). The expression is worked out when the command runs.
- As it stands: #tt("N:TNFS://MYHOST/README.TXT"). Everything up to the next comma, with its
  capitals and small letters as typed.

A spec with a comma in it can't be written as it stands: put it in a variable.

#warning[BASIC's input line takes \@ as "delete the line typed so far", so you can't type an
\@ into a program line. Make it with #tt("CHR$(64)"), as a login in a web address needs:
#tt("U$=\"N:HTTP://USER:PASS\"+CHR$(64)+\"HOST/\"").]

Nothing is sent until every argument has been read, so a command with a mistake in it gives
its error before anything has happened.

#sub[Channels]

The FujiNet keeps up to eight connections open at once, its network units N1 to N8. FujiNet
BASIC calls N1 to N7 *channels* 1 to 7: each command that works on a connection takes its
channel first. #tt("NOPEN 1,...") opens channel 1, #tt("NREAD 1,...") reads it, and a
program can have a web page open on one channel and a TCP connection on another.
A channel outside 1 to 7 gives ERR \#8.#ix("channels")

N8 belongs to the filesystem commands of Sections E and F: NCD, NCAT, NDIR, NCATALOG,
NMKDIR, NRMDIR, NDEL, NTYPE, NLOAD, NSAVE and NPUT all run on it, so they never take a
channel of yours. NLOGIN and NTRANS name it as channel 0.

#sub[The device spec]

A device spec names what to connect to. It always begins #tt("N:"), and then reads as a web
address does: the protocol, the server, a port if it isn't the usual one, and a path.
#ix("device spec")#ix("protocols")

#syn("N:protocol://server:port/path")

These protocols have folders, so the filesystem commands work with them:

#ttable(columns: (0.95in, 2.2in, 1fr),
  [Protocol], [Reaches], [Spec],
  [TNFS], [TNFS servers], "N:TNFS://MYHOST/GAMES/",
  [SD], [the FujiNet's own microSD card], "N:SD:///",
  [FTP], [FTP servers], "N:FTP://MYHOST/PUB/",
  [SFTP], [files over SSH], "N:SFTP://MYHOST/HOME/",
  [SMB], [Windows and Samba shares], "N:SMB://MYHOST/SHARE/",
  [NFS], [NFS exports], "N:NFS://MYHOST/EXPORT/",
  [S3], [S3 storage buckets], "N:S3://ENDPOINT/BUCKET/")

These are streams of bytes, with no folders:

#ttable(columns: (0.95in, 2.2in, 1fr),
  [Protocol], [Reaches], [Spec],
  [HTTP, HTTPS], [web servers], "N:HTTP://IP-API.COM/JSON/",
  [TCP], [any TCP server, or listens], "N:TCP://MYHOST:6502/",
  [UDP], [datagrams], "N:UDP://MYHOST:6502/",
  [TELNET], [telnet servers], "N:TELNET://MYHOST:23/",
  [SSH], [SSH servers], "N:SSH://MYHOST/",
  [WS, WSS], [WebSocket servers], "N:WS://MYHOST/")

In the filesystem commands, a spec with no server, #tt("N:README.TXT") or #tt("GAMES/"), is
taken from the folder NCD last chose (Section E).

#sub[Modes and translation]

NOPEN takes two numbers after the spec. The *mode* says which way the bytes go. The
*translation* says which line ends the far side uses, so the FujiNet can change them to the
C1P's: OS-65D, its screen and its printer end a line with CR LF, as the network mostly does
already.#ix("modes")#ix("translation")

#grid(columns: (1fr, 1fr), column-gutter: 0.3in,
  ttable(columns: (0.6in, 1fr), [Mode], [Is],
    [4], [read], [6], [a folder's list], [8], [write], [12], [read and write],
    [13], [HTTP POST]),
  ttable(columns: (0.6in, 1fr), [Trans], [The far side's line ends],
    [0], [none: bytes as they are], [1], [CR], [2], [LF], [3], [CR LF],
    [4], [PETSCII (Commodore)]))

Text from a web server most often ends its lines in CR LF already: translation 0 leaves it
as it is. Text from a Unix or Linux machine ends them in LF alone: translation 2 makes each
LF a CR LF, so #tt("PRINT") shows the lines. For anything that isn't text, always use 0.

#sub[When something goes wrong]

A FujiNet command reports trouble as OS-65D's disk commands do, with the DOS's
#tt("ERR #") and a number in hex, or with one of BASIC's own errors when an argument is
wrong (#figref(<fig-errors>)):#ix("errors")#ix("ERR #")

#ttable(columns: (1.45in, 1fr),
  [Message], [Means],
  [ERR \#7 ERROR], [the arguments are wrong; NLOAD in a program; a variable at A\*],
  [ERR \#8 ERROR], [a channel, or another number, is out of range],
  [ERR \#C ERROR], [not found: there is no such file or folder],
  [ERR \#E ERROR], [the FujiNet refused: the server said no, or isn't there],
  [ERR \#F ERROR], [no FujiNet answered, after half a minute],
  [?SN ?TM ?FC ?OM], [BASIC's own, from an argument (and NLOAD too big, ?OM)])

#scr("errors", "Three mistakes", label: <fig-errors>)

#tt("TRAP") catches all of them (#figref(<fig-trap>)). The message is still printed; then the
program goes on at the TRAP's line. Two PEEKs tell what happened:#ix("TRAP")#ix("PEEK(25603)")#ix("PEEK(25604)")

- #tt("PEEK(25603)") is the last ERR number, in decimal: 7, 8, 12 for \#C, 14 for \#E, 15 for
  \#F.
- #tt("PEEK(25604)") is the FujiNet's last error code: 170 for a file that isn't there, and
  the others in Section J.

#prog("trap", "Catching an error")

#scr("trap", "TRAP, and the two PEEKs", label: <fig-trap>)

#NOTE[TROUBLE ON AN OPEN CHANNEL -- A CONNECTION DROPPED, A SERVER THAT STOPPED ANSWERING --
DOES NOT STOP THE PROGRAM. IT SHOWS IN NSTATUS'S ERROR CODE, WHICH A PROGRAM CHECKS AS IT
GOES. SECTION D SHOWS HOW.]
