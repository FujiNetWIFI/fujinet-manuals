#import "../style.typ": *

// a compact two- or three-column reference table
#let reftab(cols, head, ..cells) = block(breakable: true, table(
  columns: cols, stroke: 0.5pt + ink, inset: 3.6pt, align: left,
  table.header(..head.map(h => text(font: f-head, weight: 700, size: 8.4pt, h))),
  ..cells.pos().map(c => if type(c) == str { text(font: f-mono, size: 7.4pt, c) }
    else { text(size: 8.2pt, c) })))

// ============================================================
#appendix("A", "Error Messages", subs: ("Color and Extended BASIC",
  "Disk BASIC"))
#ix("Error messages")

#cols2[
An error stops your program and prints #tt("?") and two letters —
#tt("?IO ERROR"), or #tt("?IO ERROR IN 40") in a program — and closes
every open file. HDB-DOS and FujiDOS add no letters of their own; their
errors use these.

#sect[Color and Extended BASIC]

#reftab((auto, auto, 1fr), ([Code], [Meaning], [From the disk system, when]),
  "NF", [NEXT without FOR], [],
  "SN", [Syntax error], [A FujiDOS word used as a variable, or with
  something after it that it doesn't take],
  "RG", [RETURN without GOSUB], [],
  "OD", [Out of data], [],
  "FC", [Illegal function call], [A drive over 255, a slot over 3, a
  track or sector out of range, a bad #tt("QRCODE") position],
  "OV", [Overflow], [],
  "OM", [Out of memory], [#tt("BACKUP") hasn't room for a track; #tt("FILES")],
  "UL", [Undefined line], [],
  "BS", [Bad subscript], [],
  "DD", [Redimensioned array], [],
  "/0", [Division by zero], [],
  "ID", [Illegal direct], [#tt("INPUT #") typed at #tt("OK")],
  "TM", [Type mismatch], [A number where a string belongs],
  "OS", [Out of string space], [#tt("DSKI$") without a #tt("CLEAR")],
  "LS", [String too long], [#tt("URLENCODE$") over 255; #tt("QRCODE")
  text too long],
  "ST", [String formula too complex], [],
  "CN", [Can't continue], [],
  "FD", [Bad file data], [#tt("INPUT #") of a string into a number],
  "AO", [File already open], [A file number, or network unit, already in
  use],
  "DN", [Device number], [A file number past #tt("FILES"); #tt("N:") on a
  file past 8; #tt("BACKUP") with no drive],
  "IO", [Input/output error], [The FujiNet didn't answer, or refused: a
  missing disk in a drive, a failed network #tt("OPEN"), no #tt("SD")
  host],
  "FM", [Bad file mode], [Reading an #tt("O") file; a bad #tt("OPEN")
  mode; #tt("MERGE") of a non-ASCII file; #tt("GET") on a network file],
  "NO", [File not open], [],
  "IE", [Input past end], [Reading past #tt("EOF")],
  "DS", [Direct statement in file], [],
  "UF", [Undefined function], [],
  "NE", [File not found], [Also #tt("FUJIEXP") with no FUJIEXP disk],
  "HP", [High-resolution print], [Color Computer 3: #tt("QRCODE") in
  #tt("WIDTH 40") or #tt("80")])

#sect[Disk BASIC]

#reftab((auto, auto, 1fr), ([Code], [Meaning], [When]),
  "BR", [Bad record], [Record number 0 or too big],
  "DF", [Disk full], [No free granule, or 72 files],
  "OB", [Out of buffer space], [A record longer than the #tt("FILES")
  buffer; files open on more than four drives],
  "WP", [Write protected], [Not on a FujiNet: a read-only image gives
  #tt("?IO")],
  "FN", [Bad file name], [],
  "FS", [Bad file structure], [A damaged allocation table],
  "AE", [File already exists], [#tt("RENAME"); a same-drive #tt("COPY");
  #tt("BACKUP #") or #tt("DSKINI #") of a name already on the card],
  "FO", [Field overflow], [#tt("FIELD") longer than the record],
  "SE", [Set to non-fielded string], [#tt("LSET") or #tt("RSET") of an
  ordinary string],
  "VF", [Verification error], [#tt("VERIFY ON") read back a different
  sector],
  "ER", [Past end of record], [Writing or reading past a record's end])
]

// ============================================================
#appendix("B", "Reserved Words")
#ix("Reserved words")

#cols2[
These are the words the disk system adds to BASIC. None can be a
variable name, and — for the FujiDOS words, which aren't tokens — no
variable name may #emph[start] with one (Chapter 8).

#sect[Disk BASIC]

#tt("AS  BACKUP  COPY  CVN  DIR  DOS  DRIVE  DSKI$  DSKINI  DSKO$
FIELD  FILES  FREE  KILL  LOAD  LOC  LOF  LSET  MERGE  MKN$  RENAME
RSET  SAVE  UNLOAD  VERIFY  WRITE")

HDB-DOS adds no words; it gives new meanings to #tt("DRIVE #"),
#tt("DRIVE ON"), #tt("DRIVE OFF"), #tt("DRIVE STOP"),
#tt("DRIVE RESTORE"), #tt("RENAME DRIVE") and #tt("RUNM").

#sect[FujiDOS: statements]

#tt("CONFIG  CPUSPEED  FINFO  FPRINT  FUJIEXP  HEADER  HTMLPARSE
JSONPARSE  LOBBY  QRCODE  XMLPARSE")

#sect[FujiDOS: functions]

#tt("DATE$  FIELD$  GUID$  HTMLQUERY$  IP$  JSONQUERY$  LCASE$  NETERR
NREAD$  TIME$  TRIM$  UCASE$  URLENCODE$  XMLQUERY$")

#colbreak()

#sect[Names That Collide]

Because the FujiDOS words are found by their first letters, these make
#tt("?SN ERROR") at the start of a statement:

#bl[any name that starts #tt("CONFIG"), #tt("CPUSPEED"), #tt("FINFO"),
#tt("FPRINT"), #tt("FUJIEXP"), #tt("HEADER"), #tt("HTMLPARSE"),
#tt("JSONPARSE"), #tt("LOBBY"), #tt("QRCODE") or #tt("XMLPARSE");]
#bl[a numeric variable that starts #tt("NETERR");]
#bl[the string variables #tt("DATE$"), #tt("GUID$"), #tt("IP$"),
#tt("TIME$") and the rest of the function names above.]

Put #tt("LET") in front to assign to a numeric variable such as
#tt("CONFIGURED"). There's no way round the string names; choose
another.
]

// ============================================================
#appendix("C", "Network Error Codes")
#ix("NETERR codes")

#cols2[
#tt("NETERR(n)") and #tt("NETERR(0)") return these, from the FujiNet's
firmware. 1 means all is well.

#reftab((auto, 1fr), ([Code], [Meaning]),
  "1", [Success],
  "131", [Write only],
  "132", [Invalid command],
  "135", [Read only],
  "136", [End of data — the normal end of a file],
  "138", [Timed out (HTTP 408)],
  "144", [A fatal error; also FujiDOS's own code when the FujiNet doesn't
  answer a status request],
  "146", [Not implemented (HTTP 405)],
  "151", [File exists],
  "162", [No space on the device],
  "165", [Bad device specification — a malformed #tt("N:") name],
  "166", [Invalid point],
  "167", [Access denied (HTTP 423, 451)],
  "170", [File not found (HTTP 404, 410)],
  "200", [Connection refused],
  "201", [Network unreachable],
  "202", [Socket timed out],
  "203", [Network down],
  "204", [Connection reset],
  "205", [Connection already in progress],
  "206", [Address in use],
  "207", [Not connected — for the web, often a name that doesn't exist],
  "208", [Server not running],
  "209", [No connection waiting],
  "210", [Service not available],
  "211", [Connection aborted],
  "212", [Bad user name or password (HTTP 401, 402, 403, 407)],
  "213", [Couldn't parse JSON],
  "214", [Client error (most other HTTP 4xx)],
  "215", [Server error (HTTP 5xx)],
  "216", [Not a format this device can convert],
  "255", [The FujiNet ran out of memory])

A web server's success codes (HTTP 200–208, 226) are all 1.
]

// ============================================================
#appendix("D", "Quick Reference")
#ix("Quick reference")

#let qr(..rows) = reftab((auto, 1fr), ([Type], [To]), ..rows)

#cols2[
#sect[Slots and the FujiNet]
#qr("DRIVE #s", [use FujiNet drive slot #emph[s] (0–3)],
  "DSKINI #s,\"NAME\"", [make NAME.DSK on the SD card, put it in slot #emph[s]],
  "BACKUP #s TO #d", [copy slot #emph[s]'s image to the SD card, into slot #emph[d]],
  "COPY \"F:#s\" TO #d", [copy a file between slots],
  "CONFIG", [go to the FujiNet's CONFIG],
  "LOBBY", [go to the game lobby],
  "FUJIEXP", [start the FujiNet Explorer],
  "FINFO", [print the FujiNet's network settings],
  "CPUSPEED [HI|LO]", [show or set a CoCo 3's speed])

#sect[Disks]
#qr("DIR [d]", [list a disk],
  "DRIVE d", [make disk #emph[d] (0–255) the current one],
  "SAVE \"F\"[,A]", [save the program (as ASCII)],
  "LOAD \"F\"[,R]", [load (and run) a program],
  "RUN \"F\"", [load and run a program],
  "MERGE \"F\"[,R]", [add an ASCII program's lines],
  "KILL \"F.EXT\"", [remove a file],
  "RENAME \"A\" TO \"B\"", [rename a file],
  "COPY \"A\" TO \"B\"", [copy a file],
  "BACKUP d TO e", [copy a whole disk],
  "DSKINI d", [empty a disk],
  "RENAME DRIVE d,\"N\"", [name a disk],
  "FREE(d)", [free granules],
  "VERIFY ON|OFF", [check every write],
  "UNLOAD d", [close a drive's files],
  "SAVEM \"F\",s,e,x", [save machine language],
  "LOADM \"F\"[,o]", [load machine language],
  "RUNM \"F\"", [load and start machine language],
  "DOS [d]", [boot OS-9, or run AUTOEXEC.BAS],
  "DRIVE ON|OFF [n]", [FujiNet or floppy for drives 0–3],
  "DSKI$ d,t,s,A$,B$", [read a sector],
  "DSKO$ d,t,s,A$,B$", [write a sector])

#sect[Files]
#qr("FILES n[,size]", [room for #emph[n] files],
  "OPEN \"I|O\",#f,\"F\"", [a sequential file],
  "OPEN \"D\",#f,\"F\",len", [a direct-access file],
  "PRINT #f / WRITE #f", [write],
  "INPUT #f / LINE INPUT #f", [read],
  "EOF(f)", [-1 at the end],
  "FIELD #f,w AS A$...", [lay out a record],
  "LSET / RSET", [fill a field],
  "PUT #f,r / GET #f,r", [write / read a record],
  "LOC(f) / LOF(f)", [next record / last record],
  "MKN$(x) / CVN(a$)", [number to 5 bytes and back],
  "CLOSE [#f]", [finish a file (all files)])

#sect[The Network]
#qr("OPEN \"m\",#f,\"N:url\"[,e]", [modes I O D R P K; line ending 0–3],
  "HEADER #f,\"N: V\"", [add an HTTP header],
  "JSONPARSE #f", [parse the reply (also XML-, HTMLPARSE)],
  "JSONQUERY$(f,p$)", [a value (also XML-, HTMLQUERY\$)],
  "NREAD$(f,n)", [up to #emph[n] bytes that have arrived],
  "LOF(f) / LOC(f)", [bytes waiting / -1 while connected],
  "NETERR(f) / NETERR(0)", [error code / last OPEN's],
  "TIME$ / DATE$", [the FujiNet's clock],
  "IP$ / GUID$", [address / a new GUID],
  "UCASE$ LCASE$ TRIM$", [tidy a string],
  "URLENCODE$(a$)", [make a string safe in a URL],
  "FIELD$(a$,n,d$)", [piece #emph[n] of a string],
  "FPRINT ON|OFF", [printing to the FujiNet],
  "QRCODE [@p,]\"T\"", [draw a QR code])

#sect[FlexiKey]
#qr(key-right, [next character of the last line],
  [#key("SHIFT") #key-right], [all the rest],
  [#key("SHIFT") #key-up], [insert],
  key-down, [skip a character],
  [#key("SHIFT") #key-down], [end the line without running it],
  [#key("SHIFT") #key("CLEAR")], [next key literally])
]

// ============================================================
#appendix("E", "Troubleshooting")
#ix("Troubleshooting")

#symrem(
  ([The Computer stops after the sign-on and beep, with no #tt("OK")],
   [The Becker-port ROM is waiting for the FujiNet. Make sure it's on and
   connected, then press #key("RESET"). Hold #key("SHIFT") at power-up to
   reach #tt("OK") without reading the disk.]),
  ([The last line of the power-up screen says #tt("HDB-DOS")],
   [Your cartridge has plain HDB-DOS. See Chapter 2.]),
  ([#tt("?SN ERROR") on a FujiDOS word],
   [Check the spelling — FujiDOS words are capitals, and #tt("FPRINT ON")
   needs its space. On a variable: it starts with a FujiDOS word; rename
   it or use #tt("LET").]),
  ([#tt("?IO ERROR") on #tt("DIR")],
   [Nothing is in that slot, or you asked for a disk past the end of the
   image. #tt("DRIVE #0") and #tt("DRIVE 0") get you back to the start.]),
  ([Every disk command waits forever],
   [Someone typed #tt("DRIVE OFF"). Press #key("RESET") and type
   #tt("DRIVE ON").]),
  ([#tt("?IO ERROR") on #tt("OPEN \"...\",#1,\"N:...\"")],
   [Type #tt("PRINT NETERR(0)") and look it up in Appendix C. 200: nobody
   answered at that address and port. 165: a mistake in the name.]),
  ([A web address gives nothing back, and #tt("NETERR") is 207],
   [The FujiNet couldn't reach the server. Check the spelling of the
   name, and that the FujiNet has WiFi (#tt("FINFO")).]),
  ([#tt("?DN ERROR") on #tt("OPEN \"I\",#3,...")],
   [Type #tt("FILES 3") (or more) first.]),
  ([A query gives #tt("\"\"")],
   [The path is wrong — JSON names are case-sensitive, so type them in
   lower case where the service does (#key("SHIFT") #key("0")). List
   numbers count from 0.]),
  ([#tt("XMLPARSE"), #tt("HTMLPARSE") or a failed #tt("OPEN")'s
   #tt("NETERR(0)") doesn't work],
   [Update the FujiNet's firmware (Chapter 2).]),
  ([#tt("BACKUP #") or #tt("DSKINI #") gives #tt("?IO ERROR")],
   [The FujiNet needs a host named #tt("SD") in capitals. For
   #tt("BACKUP #"), the slot you copy from must hold an image.]),
  ([#tt("BACKUP #") gives #tt("?AE ERROR")],
   [A file of that name is already in the SD card's top folder — perhaps
   the very image you're copying.]),
  ([A program's timing is off on a Color Computer 3],
   [Disk and network transfers leave it at double speed. Type
   #tt("CPUSPEED LO") after them.]),
  ([#tt("FINFO") or #tt("FUJIEXP") answer #tt("?SN ERROR") in the FujiNet
   Go CoCo Desktop],
   [The desktop has FujiDOS 1.0. Its next release will catch up.]),
)

// ============================================================
#appendix("F", "Version History")
#ix("Version history")

#cols2[
#sect[1.3 — December 16, 2026]
#bl[#tt("FINFO") prints the FujiNet's network settings and firmware
version.]
#bl[#tt("FUJIEXP") starts the newest FujiNet Explorer disk, from the SD
card or #pc("tnfs.fujinet.online").]

#sect[1.2 — December 7, 2026]
#bl[Fixed a crash at power-up on a 2-megabyte Color Computer 3 with the
GIME-Z.]

#sect[1.1 — November 28, 2026]
#bl[ROMs for the serial-port FujiNet cartridge, for the Color Computer 1
(38,400 bps), 2 (57,600) and 3 (115,200), and all three as one image for
its 27C512.]

#colbreak()

#sect[1.0 — November 24, 2026]
#bl[HDB-DOS 1.5 for the Becker port, as a 16K ROM for the Color Computer
2 and 3.]
#bl[#tt("CONFIG") and #tt("LOBBY"); #tt("TIME$"), #tt("DATE$"),
#tt("GUID$"), #tt("IP$"); #tt("UCASE$"), #tt("LCASE$"), #tt("TRIM$"),
#tt("URLENCODE$"), #tt("FIELD$").]
#bl[Network files, with #tt("HEADER"), #tt("NREAD$"), #tt("NETERR") and
JSON, XML and HTML queries.]
#bl[#tt("FPRINT"); #tt("BACKUP #"), #tt("DSKINI #"), #tt("COPY") between
slots; #tt("QRCODE"); #tt("CPUSPEED").]
#bl[The test disk.]
]
