# OS-65D FujiNet BASIC Users Manual

*Preliminary edition, December 2026. The wiki edition of the PDF in
`fujinet-manuals/osic1p/basic-extension/`; `make wiki` rebuilds this page from
`wiki/template.md`, so edit the template.*

> **About this preliminary edition.** FujiNet BASIC 1.0 for OS-65D V3.3: twenty-two commands
> that let a Superboard II or Challenger 1P with the FujiNet card reach files, web servers and
> other computers over the network, from BASIC or from the DOS's own prompt. Every program
> here was typed into OS-65D and run, and every screen captured from those runs, in MAME's
> Challenger 1P with the card's bus code grafted in, on the FujiNet's firmware built for a PC
> (`make screens`: 14 runs, all pass). The servers the examples name answered from the same
> machine, so your answers will differ where the world does: your address, your city. Checked
> in the emulator only. The software is
> [FujiNetWIFI/fujinet-osi](https://github.com/FujiNetWIFI/fujinet-osi), in
> `osi-65d-with-fujinet-basic`.

OS-65D, Superboard II and Challenger 1P are names Ohio Scientific, Inc. gave its software and
computers. FujiNet is not affiliated with Ohio Scientific or its successors.

## Contents

- [A. Introduction](#a-introduction)
- [B. Getting started](#b-getting-started)
- [C. Command conventions](#c-command-conventions)
- [D. Connections](#d-connections)
- [E. The filesystem commands](#e-the-filesystem-commands)
- [F. Programs over the network](#f-programs-over-the-network)
- [G. Reading JSON](#g-reading-json)
- [H. Servers, logins and HTTP](#h-servers-logins-and-http)
- [I. The printer](#i-the-printer)
- [J. Appendices](#j-appendices)

## A. Introduction

FujiNet BASIC adds the FujiNet's network to OS-65D V3.3, Ohio Scientific's disk operating
system for the Superboard II and Challenger 1P. A BASIC program can fetch a page from a web
server, read one value out of a JSON reply, keep its files on a server, wait for another
computer to call it, and print on the FujiNet's printer.

It is not a new BASIC. It adds twenty-two **DOS commands**, the kind OS-65D already has (DIR,
CALL, PUT, LOAD), given the same two ways:

- from BASIC, in a `DISK!` statement: `DISK!"NOPEN 1,U$,4,0"`;
- at the DOS's prompt, `A*`, typed bare: `NCAT N:TNFS://MYHOST/`.

The names are the ones the same commands have on the Apple II, the Coleco Adam and the other
computers the FujiNet serves. On the Apple II a command is printed after a `CHR$(4)`; on
OS-65D it goes in a `DISK!` string, OS-65D's way to the same place.

**Why DOS commands.** A new keyword would make programs that LIST and run only on a machine
that has it. A DOS command is a string, which every OS-65D BASIC passes along with `DISK!`. A
program that uses FujiNet BASIC lists, saves and loads on any OS-65D V3.3, and a machine
without FujiNet BASIC answers its commands with ERR #7.

How to set up the card, and how CONFIG puts disks in the drives, is in the
[FujiNet Users Manual for the Superboard II and Challenger 1P](FujiNet-Users-Manual-for-the-Superboard-II-and-Challenger-1P).
The card's workings are in the
[Programmers Manual](FujiNet-Programmers-Manual-for-the-Superboard-II-and-Challenger-1P).

The examples name four servers. ICANHAZIP.COM, IP-API.COM and HTTPBIN.ORG are real public
services: type the examples as they stand, and they answer you. MYHOST is a TNFS server of your
own: put its name, or its address, in its place.

## B. Getting started

**What you need**

- A Superboard II or Challenger 1P with the FujiNet card, its 24K turned on: 32K in all.
- The FujiNet BASIC disk, `OS65D33-FUJINET.65D`: OS-65D V3.3 for the C1P, tutorial disk five,
  with FujiNet BASIC added. It is on `APPS.IRATA.ONLINE` (host slot 3 of a new FujiNet), in
  `OSI/DOS/`.
- For the filesystem commands, a TNFS server. A public one, such as `APPS.IRATA.ONLINE`, lets
  you list and read; to save programs and make folders you need one of your own (see
  [[Setting up a TNFS Server]]).

**Booting.** Switch on; CONFIG appears. Put `OS65D33-FUJINET.65D` in drive slot A (read-only
is enough) and press ESC. OS-65D loads and runs BEXEC\*, whose first line loads FujiNet BASIC:

```
FUJINET BASIC 1.0
·
```

Then BEXEC\* shows the tutorial disk's menu, longer than the C1P's picture:

```
ve

   September 16, 1981

 1 > Directory
 2 > Create a new file
 3 > Change a file name
 4 > Delete file from di
skette
 5 > Create blank data d
iskette
 6 > Create data diskett
e with files
 7 > Create buffer space
 for data files
 8 > Single or dual disk
 drive copier
 9 > Enter OS-65D system

Type the number of your
selection and depress RE
TURN ? ·
```

Type `9` and RETURN for BASIC. BEXEC\* is still in memory, so type `NEW` before a program of
your own. FujiNet BASIC stays until you switch off or press BREAK; BREAK and D boot it again.

> If the banner says NO FUJINET ANSWERS, FujiNet BASIC is installed but the FujiNet didn't
> answer in two seconds. Its commands will wait half a minute each, then give ERR #F.

**What gets installed, and where.** FujiNet BASIC takes 7K at 25600 ($6400) and lowers the top
of memory below itself, as OS-65D's CHANGE would: `PEEK(8960)` is 99, and BASIC keeps 10621
bytes. BEXEC\*'s first line installs it once, and only with 32K:

```
1 IFPEEK(8960)>126THENDISK!"CA 6400=37,1":DISK!"GO 6400"
```

It takes the place of the tutorial disk's MODEM and COMPAR, whose tracks it uses.

**The screen.** OS-65D V3.3's stock screen is set for the 64-column Challenger 2P and 4P; on a
C1P every line is cut at both edges. The installer sets it to what the TV shows: 24 lines of
24, or 12 of 48 when CONFIG's layout is 48X12.

**Your first command:**

```
Ok
NEW

Ok
PRINT PEEK(8960);FRE(0)
 99  10621

Ok
DISK!"NCAT N:TNFS://MYHO
ST/"

 -- DIRECTORY --

FILE NAME          SIZE
-----------------------
DOCS/
GAMES/
LIB/
README.TXT           88

 4 entries

Ok
·
```

## C. Command conventions

**From BASIC.** A command is the string of a `DISK!` statement, at Ok or in a program:
`DISK!"NCLOSE 1"`. The string may be any string expression: `DISK!"NTYPE "+L$`.

**At A\*.** `EXIT` goes to the DOS's prompt (OS-65D first says how many tracks the program
would take); `RE B` goes back to BASIC, the program in place. FujiNet BASIC lets the A\* line
take 64 characters, not 17. At A\* there are no variables, so NSTATUS, NREAD and NJSONQUERY,
which answer in variables, give ERR #7 there.

```
Ok
EXIT
01 TRACK
A*NCD N:TNFS://MYHOST/GA
MES/

A*NCAT

 -- DIRECTORY --

FILE NAME          SIZE
-----------------------
HAMURABI.BAS         1K
OTHELLO.BAS          3K
STARTREK.BAS         5K

 3 entries

A*·
```

**Names** are whole words, in capitals or small letters. Any other word goes on to OS-65D.

**Arguments**

- A **number** is any BASIC expression that comes to 0-255 (`1`, `C`, `LEN(A$)`, `BW-1`);
  else `?FC ERROR`. At A\*, digits. A number the command can't use, as channel 9, is ERR #8.
- A **variable** is where an answer goes: `BW`, `BW%`, `ER(1)`, `A$`, `A$(2)`. A new one is
  made, as BASIC makes one.
- A **string** is quoted (`"N:TNFS://MYHOST/"`, for A\* and strings built in a program), or a
  string expression when it has a `$` outside quotes (`U$`, `"N:HTTP://"+H$+"/"`), or else the
  text as it stands, case kept: `N:TNFS://MYHOST/README.TXT`. A spec with a comma goes in a
  variable.

> BASIC's input line takes `@` as "delete the line typed so far". Make it with `CHR$(64)`:
> `U$="N:HTTP://USER:PASS"+CHR$(64)+"HOST/"`.

Nothing is sent until every argument has been read.

**Channels.** Channels 1-7 are the FujiNet's network units N1-N7. N8 belongs to the filesystem
commands (NCD, NCAT, NDIR, NCATALOG, NMKDIR, NRMDIR, NDEL, NTYPE, NLOAD, NSAVE, NPUT), so they
never take one of yours; NLOGIN and NTRANS call it channel 0.

**The device spec** reads `N:protocol://server:port/path`. With folders: TNFS, SD, FTP, SFTP,
SMB, NFS, S3. Streams: HTTP, HTTPS, TCP, UDP, TELNET, SSH, WS, WSS. In the filesystem commands
a spec with no server (`N:README.TXT`, `GAMES/`) is taken from NCD's folder.

**Modes and translation**

| Mode | | Trans | The far side's line ends |
|---|---|---|---|
| 4 | read | 0 | as they are |
| 6 | a folder's list | 1 | CR |
| 8 | write | 2 | LF |
| 12 | read and write | 3 | CR LF |
| 13 | HTTP POST | 4 | PETSCII |

OS-65D ends lines with CR LF. Web text mostly does already (translation 0); Unix text ends in
LF alone, and translation 2 makes each LF a CR LF. Anything not text: 0.

**When something goes wrong**

| Message | Means |
|---|---|
| ` ERR #7 ERROR` | wrong arguments; NLOAD in a program; a variable at A\* |
| ` ERR #8 ERROR` | a channel or number out of range |
| ` ERR #C ERROR` | not found |
| ` ERR #E ERROR` | the FujiNet refused |
| ` ERR #F ERROR` | no FujiNet answered, after half a minute |
| `?SN` `?TM` `?FC` `?OM` | BASIC's own, from an argument (`?OM`: NLOAD too big) |

```
Ok
DISK!"NOPEN 9,N:HTTP://I
CANHAZIP.COM/,4,0"
 ERR #8 ERROR
Ok
DISK!"NOPEN 1,N:TNFS://M
YHOST/NOFILE.TXT,4,0"
 ERR #C ERROR
Ok
DISK!"NREAD 1,A,5"

?TM ERROR
Ok
·
```

`TRAP` catches them all; the message is still printed. `PEEK(25603)` is the last ERR number in
decimal (7, 8, 12, 14, 15); `PEEK(25604)` the FujiNet's last error code (170: not found).

```
10 TRAP 100
20 DISK!"NOPEN 1,N:TNFS://MYHOST/NOFILE.TXT,4,0"
30 PRINT "OPENED":END
100 PRINT "TRAPPED: ERR #";PEEK(25603)
110 PRINT "FUJINET SAID";PEEK(25604)
```

```
Ok
RUN
 ERR #C ERROR
TRAPPED: ERR # 12
FUJINET SAID 170

Ok
·
```

Trouble on an open channel doesn't stop the program: it shows in NSTATUS's error code.

## D. Connections

### NOPEN ch,spec,mode,trans

Opens channel `ch` (1-7) to `spec`. A file server answers at once: not there is ERR #C, other
refusals ERR #E, and the channel is left closed. An HTTP open only gets the request ready: the
FujiNet sends it at the first NSTATUS or NREAD, so headers and POST data can go first
(section H), and a web server's trouble shows in NSTATUS. Errors: #7 no spec, #8, #C, #E, #F.

### NCLOSE ch

Closes the channel and ends its connection. Errors: #8, #F.

### NSTATUS ch,bw,conn,err

Puts in three numeric variables: the bytes waiting (0-65535), 1 while connected, and the
error code (1 all well, 136 the end of the data, others in section J). Errors: #7 at A\*, #8,
#F.

```
10 DISK!"NOPEN 1,N:TNFS://MYHOST/DOCS/POEM.TXT,4,2"
20 DISK!"NSTATUS 1,BW,CN,ER"
30 IF BW>0 THEN GOSUB 100:GOTO 20
40 IF CN=1 AND ER=1 THEN 20
50 DISK!"NCLOSE 1"
60 IF ER<>136 THEN PRINT "ERROR";ER
70 END
100 N=BW:IF N>255 THEN N=255
110 DISK!"NREAD 1,A$,N":PRINT A$;:RETURN
```

```
Ok
RUN
ONE PACKET AT A TIME,
THE 6502 READS
WHAT THE SERVER SENDS:
A LINE, THEN ANOTHER,
TWO HUNDRED FIFTY-FIVE
BYTES AND NO MORE,
THEN IT ASKS AGAIN
HOW MANY ARE WAITING,
AND READS THOSE TOO,
UNTIL THE STATUS SAYS
ONE HUNDRED THIRTY-SIX:
THE END OF THE DATA,
AND ALL OF IT HERE,
ON A SCREEN BUILT
IN NINETEEN SEVENTY-
EIGHT.

Ok
·
```

### NREAD ch,v$,n

Reads up to `n` (0-255) bytes into `v$`: what was waiting, no more; empty if nothing was.
Errors: #7 at A\*, #8, #F.

### NWRITE ch,data$,n

Writes the first `n` bytes of `data$`, at most all of it: `NWRITE 1,A$,LEN(A$)`. Errors: #8,
#E, #F.

### A whole fetch

```
10 U$="N:HTTP://ICANHAZIP.COM/"
20 DISK!"NOPEN 1,U$,4,0"
30 DISK!"NSTATUS 1,BW,CN,ER"
40 IF BW=0 AND CN=1 THEN 30
50 IF BW=0 THEN PRINT "NO REPLY";ER:GOTO 80
60 DISK!"NREAD 1,A$,BW-1"
70 PRINT "MY IP IS ";A$
80 DISK!"NCLOSE 1"
```

```
Ok
RUN
MY IP IS 203.0.113.42

Ok
```

The reply ends with a line end, so line 60 reads one byte less. 203.0.113.42 is an address
kept for examples in books; yours will be your own.

## E. The filesystem commands

They take a spec, no channel, and run on N8. They work with every protocol that has folders.

### NCD spec

Chooses the folder the other filesystem commands work in: `NCD N:TNFS://MYHOST/GAMES/`,
`NCD LIB/` (down), `NCD N:..` (up). Errors: #7, #E, #F.

### NCAT [spec], NDIR [spec]

Lists a folder in OS-65D DIR's layout, 24 columns: names and sizes (bytes under 1K, then K),
folders ending in `/`, then the count. No spec: NCD's folder. CTRL+C stops it. Errors: #C,
#E, #F.

### NCATALOG [spec]

The FujiNet's own long lines, too wide for 24 columns: for 48X12 and the printer.

### NMKDIR spec, NRMDIR spec, NDEL spec

Make a folder, remove one (most servers: only empty), delete a file. Errors: #7; #C or #E when
the server refuses; #F.

### A working session

```
Ok
DISK!"NCD N:TNFS://MYHOS
T/"

Ok
DISK!"NMKDIR SCRATCH"

Ok
DISK!"NCAT"

 -- DIRECTORY --

FILE NAME          SIZE
-----------------------
DOCS/
GAMES/
LIB/
SCRATCH/
README.TXT           88

 5 entries

Ok
·
```

```
Ok
DISK!"NDIR GAMES/"

 -- DIRECTORY --

FILE NAME          SIZE
-----------------------
HAMURABI.BAS         1K
OTHELLO.BAS          3K
STARTREK.BAS         5K

 3 entries

Ok
·
```

NCATALOG on a C1P whose CONFIG chose 48X12:

```
DISK!"NCATALOG N:TNFS://MYHOST/GAMES/"

 -- DIRECTORY --

HAMURABI.BAS                      1K
OTHELLO.BAS                       3K
STARTREK.BAS                      5K

 3 entries

Ok
·
```

### NTYPE spec

Puts a text file on the screen; CR, LF or CR LF end a line. CTRL+C stops it. Errors: #7, #C,
#E, #F.

### NTRANS ch,trans

The translation NTYPE opens with (NOPEN's numbers); nothing is sent. One setting serves NTYPE
whatever `ch` says; write 0. It starts at 0. Errors: #8 for a channel above 7 or trans above 4.

```
Ok
DISK!"NTRANS 0,2"

Ok
DISK!"NTYPE DOCS/NOTES.T
XT"
Notes on the C1P
kept on a Unix machine,
so each line ends in LF.

Ok
·
```

## F. Programs over the network

### NSAVE spec, NPUT spec

Saves the program in memory: the bytes OS-65D's PUT writes, its six-byte header and the
tokens, without PUT's padding to whole tracks. Errors: #7, #E, #F.

### NLOAD spec

Loads a program NSAVE wrote (or PUT wrote on a disk, copied to the server), as LOAD does:
LIST and RUN work at once. **At Ok or A\* only**: in a program it is ERR #7. Not there: ERR #C,
and the program in memory is kept. Too big: `?OM ERROR`, memory as after NEW.

```
Ok
10 PRINT "HELLO FROM THE
 NET"
DISK!"NSAVE N:TNFS://MYH
OST/LIB/HELLO.BAS"

Ok
NEW

Ok
DISK!"NLOAD N:TNFS://MYH
OST/LIB/HELLO.BAS"

Ok
RUN
HELLO FROM THE NET

Ok
```

```
Ok
DISK!"NLOAD N:TNFS://MYH
OST/LIB/STARS.BAS"

Ok
RUN
       **
      ****
     ******
    ********
   **********
  ************
 **************
****************

Ok
```

A saved program is tokens, for OS-65D only; to share a listing, print it (section I).

## G. Reading JSON

The FujiNet takes the reply apart; BASIC asks for one value at a time. NOPEN the reply,
NJSONPARSE it, then NJSONQUERY each value.

### NJSONPARSE ch

Parses the JSON on an open channel (mode 4, translation 0). Once; query as often as you like.
Errors: #8, #E, #F.

### NJSONQUERY ch,v$,query

Puts one value, as a string, in `v$`. The query is a path: `/CITY`, `/MAIN/TEMP`,
`/RESULTS/0/NAME` (lists count from 0). Use `VAL()` for numbers; true and false come as TRUE
and FALSE; a missing value is empty; values are cut at 255 characters. The FujiNet matches
names in any case, so `/CITY` finds `city`: queries can be typed with SHIFT LOCK down. The
values come as sent, small letters and all. Errors: #7 at A\*, #8, #E, #F.

```
10 U$="N:HTTP://IP-API.COM/JSON/"
20 DISK!"NOPEN 1,U$,4,0"
30 DISK!"NJSONPARSE 1"
40 DISK!"NJSONQUERY 1,IP$,/QUERY"
50 DISK!"NJSONQUERY 1,CI$,/CITY"
60 DISK!"NJSONQUERY 1,CO$,/COUNTRY"
70 DISK!"NCLOSE 1"
80 PRINT "YOU ARE ";IP$
90 PRINT "IN ";CI$;", ";CO$
```

```
Ok
RUN
YOU ARE 203.0.113.42
IN Dallas, United States

Ok
```

## H. Servers, logins and HTTP

### NACCEPT ch

Takes the call on a listening TCP channel: `NOPEN 1,N:TCP://:6502/,12,0`, wait for NSTATUS's
`conn` to be 1, then NACCEPT; NREAD and NWRITE then talk to the caller. Errors: #8, #E, #F.

```
10 DISK!"NOPEN 1,N:TCP://:6502/,12,0"
20 PRINT "LISTENING ON 6502..."
30 DISK!"NSTATUS 1,BW,CN,ER"
40 IF CN=0 THEN 30
50 DISK!"NACCEPT 1":PRINT "CALLER!"
60 DISK!"NSTATUS 1,BW,CN,ER"
70 IF BW=0 AND CN=1 THEN 60
80 IF BW=0 THEN DISK!"NCLOSE 1":END
90 DISK!"NREAD 1,A$,BW"
100 DISK!"NWRITE 1,A$,LEN(A$)"
110 PRINT A$:GOTO 60
```

Call your FujiNet's address (CONFIG's network screen), port 6502, with telnet or nc:

```
Ok
RUN
LISTENING ON 6502...
CALLER!
HELLO C1P

Ok
·
```

### NLOGIN ch,user,password

A user name and password for the channel's next NOPEN; `NLOGIN 0,...` for the filesystem
commands. The FujiNet uses them for FTP, SFTP, SMB, NFS, S3, IMAPS and SSH.

> **NLOGIN does not reach a web server.** Today's firmware takes an HTTP login only in the
> spec, `N:HTTP://USER:PASS@HOST/`. The Apple II book says otherwise.

```
10 DISK!"NLOGIN 1,OPERATOR,SECRET"
20 DISK!"NOPEN 1,N:FTP://MYHOST/README.TXT,4,0"
30 DISK!"NSTATUS 1,BW,CN,ER"
40 IF BW=0 AND CN=1 THEN 30
50 DISK!"NREAD 1,A$,BW":PRINT A$
60 DISK!"NCLOSE 1"
```

```
Ok
RUN
MYHOST, A TNFS SERVER OF
 YOUR OWN

PROGRAMS FOR THE C1P ARE
 IN LIB.
GAMES IN GAMES.

Ok
```

```
10 U$="N:HTTP://OPERATOR:SECRET"+CHR$(64)
20 U$=U$+"HTTPBIN.ORG/basic-auth/OPERATOR/SECRET"
30 DISK!"NOPEN 1,U$,4,0":DISK!"NJSONPARSE 1"
40 DISK!"NJSONQUERY 1,A$,/authenticated"
50 DISK!"NCLOSE 1":PRINT "LOGGED IN: ";A$
```

```
Ok
RUN
LOGGED IN: TRUE

Ok
```

### NHTTPMODE ch,mode

| Mode | NREAD and NWRITE now |
|---|---|
| 0 | read the reply's body: the usual |
| 1 | collect the names of headers you NWRITE, to read in the reply |
| 2 | read the reply's headers that mode 1 asked for, one at each NREAD |
| 3 | set the request's headers: each NWRITE adds one, `Name: value` |
| 4 | send POST data: NWRITE the form, then read the reply |

Opening an HTTP channel doesn't send the request, so it can still be changed until the first
NSTATUS or NREAD. Errors: #8, #E, #F.

```
10 DISK!"NOPEN 2,N:HTTP://HTTPBIN.ORG/headers,4,0"
20 DISK!"NHTTPMODE 2,3"
30 H$="X-FujiNet: OSI C1P":DISK!"NWRITE 2,H$,LEN(H$)"
40 DISK!"NHTTPMODE 2,0":DISK!"NJSONPARSE 2"
50 DISK!"NJSONQUERY 2,V$,/headers/X-Fujinet"
60 DISK!"NCLOSE 2":PRINT "THE SERVER SAW ";V$
```

```
Ok
RUN
THE SERVER SAW OSI C1P

Ok
```

```
10 DISK!"NOPEN 3,N:HTTP://HTTPBIN.ORG/post,13,0"
20 DISK!"NHTTPMODE 3,4"
30 D$="name=Challenger":DISK!"NWRITE 3,D$,LEN(D$)"
40 DISK!"NHTTPMODE 3,0":DISK!"NJSONPARSE 3"
50 DISK!"NJSONQUERY 3,N$,/form/name"
60 DISK!"NCLOSE 3":PRINT "THE SERVER GOT ";N$
```

```
Ok
RUN
THE SERVER GOT Challenge
r

Ok
·
```

## I. The printer

FujiNet BASIC makes the FujiNet's printer OS-65D's device 4, the line printer the bigger OSI
machines had:

| Type | To print |
|---|---|
| `PRINT #4,...` | one line, from BASIC |
| `LIST #4` | the program |
| `DISK!"IO ,08"` | everything, instead of the screen |
| `DISK!"IO ,0A"` | everything, on the screen as well |
| `DISK!"IO ,02"` | back to the screen alone |

```
10 PRINT #4,"PARTS ON HAND, DECEMBER 1981"
20 PRINT #4:FOR I=1 TO 4:READ N$,Q
30 PRINT #4,I;TAB(5);N$;TAB(16);Q
40 NEXT
50 DATA BOLTS,250,NUTS,240
60 DATA WASHERS,600,HINGES,12
```

RUN, LIST #4, then a line with IO ,0A:

```
Ok
RUN

Ok
LIST #4

Ok
DISK!"IO ,0A"

Ok
PRINT "ON THE SCREEN TOO
"
ON THE SCREEN TOO

Ok
DISK!"IO ,02"

Ok
```

And on the paper:

```
PARTS ON HAND, DECEMBER 1981

 1   BOLTS       250 
 2   NUTS        240 
 3   WASHERS     600 
 4   HINGES      12 

 10 PRINT #4,"PARTS ON HAND, DECEMBER 1981"
 20 PRINT #4:FOR I=1 TO 4:READ N$,Q
 30 PRINT #4,I;TAB(5);N$;TAB(16);Q
 40 NEXT
 50 DATA BOLTS,250,NUTS,240
 60 DATA WASHERS,600,HINGES,12

Ok
PRINT "ON THE SCREEN TOO"
ON THE SCREEN TOO

Ok
DISK!"IO ,02"
```

A line goes at its line end, or at 64 characters; a `PRINT #4` ending in a semicolon waits.

> A printer turned off in the FujiNet's settings never answers. The first line waits about
> half a minute, then device 4's output is dropped until you boot again.

## J. Appendices

### The commands on one page

| Command | Arguments | Does |
|---|---|---|
| NOPEN | ch,spec,mode,trans | opens a channel |
| NCLOSE | ch | closes it |
| NSTATUS | ch,v,v,v | bytes waiting, connected, error code |
| NREAD | ch,v$,n | reads up to n bytes (0-255) |
| NWRITE | ch,s,n | writes the first n bytes of s |
| NJSONPARSE | ch | parses the channel's JSON |
| NJSONQUERY | ch,v$,query | one JSON value, by its path |
| NACCEPT | ch | takes a call on a listening channel |
| NLOGIN | ch,user,password | a login for the channel's next open (0: N8) |
| NHTTPMODE | ch,mode | an HTTP channel's body, headers or POST |
| NCD | spec | chooses the filesystem commands' folder |
| NCAT, NDIR | [spec] | lists a folder in 24 columns |
| NCATALOG | [spec] | lists a folder in the FujiNet's long lines |
| NMKDIR | spec | makes a folder |
| NRMDIR | spec | removes a folder |
| NDEL | spec | deletes a file |
| NTYPE | spec | puts a text file on the screen |
| NTRANS | ch,trans | NTYPE's translation |
| NSAVE, NPUT | spec | saves the program in memory |
| NLOAD | spec | loads a program (at Ok or A\* only) |

### Status codes

NSTATUS's error code, and `PEEK(25604)` after an ERR:

| Code | Means | Code | Means |
|---|---|---|---|
| 1 | all is well | 200 | the connection was refused |
| 136 | the end of the data | 201 | the network can't be reached |
| 138 | timed out | 202 | the connection timed out |
| 144 | a fatal error | 204 | the connection was reset |
| 151 | the file is there already | 207 | not connected |
| 162 | no space left | 209 | no one is calling |
| 165 | a spec the FujiNet can't use | 212 | wrong user name or password |
| 167 | access denied | 213 | the JSON couldn't be parsed |
| 170 | file not found | 214, 215 | the client's or the server's error |

### The memory map

| Address | Holds |
|---|---|
| $0000-$00FF | page 0: BASIC's, or the DOS's while it runs; the other waits at $2F79 |
| $0100-$01FF | the 6502's stack |
| $0200-$22FF | BASIC |
| $2300-$3A78 | OS-65D: the DOS, its buffers, the screen driver |
| $3A79-$3A7E | the program's header |
| $3A7F up | your program, its variables and arrays |
| down from $63FF | your strings |
| $6400-$7FFF | FujiNet BASIC |
| $C000-$C2FF | the FujiNet card's registers |
| $D000-$D3FF | the screen |
| $D800 | the screen's layout: bit 0 set for 48 by 12 |
| $DF00 | the keyboard |
| $F800-$FFFF | the monitor ROM |

At 25600 a jump to the installer, at 25603 the last ERR number, at 25604 the FujiNet's last
error code, at 25605 the version (16 for 1.0). A command borrows $F0-$F5 and puts them back.

### How FujiNet BASIC joins OS-65D

The installer checks each byte it changes is OS-65D V3.3's (else: FUJINET BASIC NEEDS OS-65D
V3.3), then changes four places: the command dispatcher at $2A84 (FujiNet BASIC matches the
first word against its names; others go on to OS-65D's table), device 4's output vector at
$2317, the A\* prompt's line input at $2A6D-$2A74 (64 characters; COPIER keeps OS-65D's), and
the stock screen driver's windows at $32F0/$32F6 with its ESC CTRL+T/U pointed at the C1P's
$D800. A `DISK!` command runs with BASIC's page 0 in place, using BASIC's own routines, and its
errors go the way OS-65D's disk errors go, where TRAP finds them.

### What today's firmware does

- **A device that never answers** (a printer turned off) makes the card hold the computer's
  next request about 32 seconds. FujiNet BASIC waits 33 seconds for any answer, then gives
  ERR #F; device 4 then stops asking.
- **A spec that comes to nothing** (`N:` with no folder chosen) crashes the firmware. FujiNet
  BASIC never sends one: an empty spec is ERR #7, and NCAT with no spec sends `N:*`.

### Installing on a disk of your own

FujiNet BASIC is FUJNET, tracks 37-39 of `OS65D33-FUJINET.65D` (8, 8 and 6 pages, loading at
$6400, $6C00, $7400). Copy them to three tracks in a row that hold nothing you need, and put
the loading line first in your BEXEC\*. Here the disk of your own is a copy of tutorial disk
five, whose MODEM and COMPAR on 37-39 it can spare.

1. With CONFIG, `OS65D33-FUJINET.65D` in drive A, your disk in drive B, read-write. Boot; `9`.
2. Add the line to drive B's BEXEC\* (your first track in place of 37):

   ```
   NEW
   DISK!"SE B"
   DISK!"LOAD BEXEC*"
   1 IFPEEK(8960)>126THENDISK!"CA 6400=37,1":DISK!"GO 6400"
   DISK!"PUT BEXEC*"
   DISK!"SE A"
   ```

3. `EXIT`, then copy each track through $5400 (drive B's prompt is `B*`):

   ```
   CA 5400=37,1
   SE B
   SA 37,1=5400/8
   SE A
   CA 5400=38,1
   SE B
   SA 38,1=5400/8
   SE A
   CA 5400=39,1
   SE B
   SA 39,1=5400/6
   SE A
   ```

4. `RE B`. Your disk now boots with FujiNet BASIC.

```
A*SE B

B*SA 37,1=5400/8

B*SE A

A*CA 5400=38,1

A*SE B

B*SA 38,1=5400/8

B*SE A

A*CA 5400=39,1

A*SE B

B*SA 39,1=5400/6

B*SE A

A*
```

### The source

Every line is in the PDF's section K, and in
[fujinet-osi](https://github.com/FujiNetWIFI/fujinet-osi/tree/main/osi-65d-with-fujinet-basic/src).
