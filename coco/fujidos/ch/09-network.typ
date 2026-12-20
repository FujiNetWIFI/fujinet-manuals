#import "../style.typ": *

#chapter("9. A File Called N:", subs: ("Network Names", "Modes",
  "Reading", "Writing", "Headers", "When Things Go Wrong",
  "Raw Bytes", "Closing"))
#ix("Network files", "N: device")

#cols2[
Everything in Chapter 6 — #tt("OPEN"), #tt("PRINT #"),
#tt("LINE INPUT #"), #tt("EOF"), #tt("CLOSE") — works on the network
too. Give #tt("OPEN") a name that starts #tt("N:") and the "file" is a web
page, a web service, or a connection to another computer. This little
program reads a file from a web server, a line at a time:

#basbox(read("../examples/webpage.bas"))

#fig("18", [A web page, read like a disk file.],
  vdg("screens/net-webpage.bin", to: 13))

#sect[Network Names]
#ix("Network names", "URLs", "Units")

A network name is #tt("N:") and a web-style address (a #strong[URL]):
the protocol, #tt("://"), the computer's name, and whatever else that
protocol wants. The FujiNet does the talking, so a FujiDOS program can use
any protocol your FujiNet's firmware knows — #tt("HTTP"), #tt("HTTPS"),
#tt("TCP"), #tt("UDP"), #tt("TELNET"), #tt("SSH"), #tt("FTP"),
#tt("TNFS") and more. The #emph[FujiNet Network Protocol Handbook]
describes each one.

#ybox(title: [LOWER CASE])[Web addresses are often in lower case, and a
path on a server may care which case you use. Press #key("SHIFT")
#key("0") to type lower case; a 32-column screen shows it in inverse
video, as in Figure 18.]

The FujiNet has eight #strong[network units]. #tt("N:") uses the unit with
the same number as the file: #tt("OPEN \"I\",#3,\"N:...\"") uses unit 3.
To choose the unit yourself, write #tt("N1:") to #tt("N8:"). Two open
files can't share a unit (#tt("?AO ERROR")).

The file number has to be one #tt("FILES") has made room for — 1 or 2,
until you say #tt("FILES 8") — and no more than 8 with plain #tt("N:").

#ybox(title: [N:1 IS A DISK FILE])[A protocol name must follow the colon.
#tt("\"N:1\"") is still the disk file #tt("N") on drive 1, as it always
was, and so is #tt("\"N1:2\"").]

#stmt("OPEN N:", syntax: ("OPEN \"{mode}\",#{n},\"N:{url}\"",
  "OPEN \"{mode}\",#{n},\"N{unit}:{url}\",{eol}"),
  errors: [?IO the FujiNet couldn't open it; ?FM bad mode; ?AO file or
  unit in use; ?DN file number; ?FC #syn("{eol}") over 3],
  words: ("OPEN N:",))[Opens a network file. #syn("{eol}") chooses the
line ending (below).]

#sect[Modes]
#ix("HTTP GET, PUT, POST, DELETE")

The mode letter says what the connection does. For web addresses it
chooses the #strong[HTTP method]:

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.6pt + ink,
  inset: 4.5pt, align: (center, left),
  table.header(text(font: f-head, weight: 700, size: 9pt)[Mode],
    text(font: f-head, weight: 700, size: 9pt)[Use]),
  tt("I"), [Read. For the web, an HTTP #strong[GET].],
  tt("O"), [Write. For the web, an HTTP #strong[PUT] of what you
  #tt("PRINT #"), sent when you #tt("CLOSE").],
  [#tt("D"), #tt("R")], [Read and write: a #strong[GET] that can carry
  extra headers; and the mode for TCP, TELNET and other two-way
  connections.],
  tt("P"), [HTTP #strong[POST]: #tt("PRINT #") the body, then read the
  reply.],
  tt("K"), [HTTP #strong[DELETE], then read the reply.]))

#sect[Line Endings]
#ix("Line endings")

Computers disagree about how a line ends. A disk file uses a carriage
return (CR); most of the network uses CR and line feed (CR LF), or a
line feed alone (LF). The last number in #tt("OPEN") — where a disk file
would have its record length — chooses:

#block(inset: (left: 0.2in), {
  set par(leading: 0.55em)
  [#tt("0") — raw: nothing is changed, in or out] ; linebreak()
  [#tt("1") — CR] ; linebreak()
  [#tt("2") — LF] ; linebreak()
  [#tt("3") — CR LF, if you leave it off]
})

#tt("PRINT #") ends each line with the one you choose. Reading, any of
CR, LF or CR LF ends a line and arrives as a plain CR — unless you chose
0, which hands you every byte exactly as it came.

#sect[Reading]
#ix("LINE INPUT # (network)", "EOF (network)")

#tt("INPUT #"), #tt("LINE INPUT #") and #tt("EOF") work as on a disk.
When nothing has arrived yet, #tt("LINE INPUT #") waits for it; press
#key("BREAK") if you get tired of waiting. #tt("EOF") becomes true only
when nothing is left to come. Two more functions tell you how things
stand:

#stmt("LOF N:", syntax: ("LOF({n})",), errors: [?NO], words: ("LOF N:",))[
For a network file, the number of bytes that have arrived and are waiting
to be read.]

#stmt("LOC N:", syntax: ("LOC({n})",), errors: [?NO], words: ("LOC N:",))[
For a network file, #tt("-1") while the connection is open, #tt("0") once
it has closed.]

#sect[Writing]

#tt("PRINT #") and #tt("WRITE #") send what you give them — but not at
once. FujiDOS collects it, and sends it at the end of each line, every
128 characters, and before your next read or #tt("CLOSE"). A
#tt("PRINT #1,X$;") ending in a semicolon waits for one of those.

#basbox(read("../examples/tcp.bas"))

#fig("19", [A conversation with a TCP echo server.],
  vdg("screens/net-tcp.bin", from: 5, to: 8))

#sect[Headers]
#ix("HEADER command")

An HTTP request can carry #strong[headers]: lines that tell the server
what you want, or who you are.

#stmt("HEADER", syntax: ("HEADER #{n},\"{name}: {value}\"",),
  errors: [?NO not open; ?FM a disk file; ?IO refused])[Adds one header
to the request a network file will make. Use one #tt("HEADER") for each,
before the first read.]

#tt("HEADER") works with a file of any mode, as long as it comes before
the first read or #tt("PRINT #"). This program posts a line of text to a test server, which sends back a
description of what it got, in JSON. Chapter 10 is about
#tt("JSONQUERY$"):

#basbox(read("../examples/post.bas"))

#fig("20", [A POST.], vdg("screens/net-post.bin", from: 9, to: 12))

#sect[When Things Go Wrong]
#ix("NETERR function", "Error codes, network")

If the FujiNet can't open a network file, #tt("OPEN") stops your program
with #tt("?IO ERROR"). The reason is a number, from #tt("NETERR"):

#stmt("NETERR", syntax: ("NETERR({n})", "NETERR(0)"),
  errors: [?NO; ?FM a disk file; ?DN])[#tt("NETERR(n)") is the FujiNet's
error code for open network file #syn("{n}"): #tt("1") all is well,
#tt("136") the end of the data, and the rest in Appendix C.
#tt("NETERR(0)") is the code from the last network #tt("OPEN") —
#tt("1") if it worked.]

Disk BASIC has no #tt("ON ERROR"), so after a #tt("?IO ERROR") ask
#tt("PRINT NETERR(0)") at the #tt("OK"):

#basbox(read("../examples/neterr.bas"))

#fig("21", [A missing page, and nobody listening.],
  vdg("screens/net-neterr.bin", from: 8, to: 15))

A web server's answers are codes of their own: a missing page (HTTP 404)
is #tt("170"), and the #tt("OPEN") succeeds — the page arrives, and says
it's missing. Port 9 on the FujiNet has nobody listening, so that
connection is refused: #tt("200"). For a web address the FujiNet can't
reach at all, the #tt("OPEN") succeeds too and the trouble shows up on
the first read: #tt("EOF") is true at once, and #tt("NETERR") is
#tt("207"), not connected.

#ybox(title: [HOW LONG WILL IT WAIT?])[With a serial-port ROM, a network
command that gets no answer from the FujiNet for about 30 seconds gives
#tt("?IO ERROR"). The Becker-port ROM waits as long as it takes (Chapter
1); a FujiNet that never answers needs #key("RESET").]

#sect[Raw Bytes]
#ix("NREAD$ function", "Binary data")

#stmt("NREAD$", syntax: ("NREAD$({n},{count})",),
  errors: [?FC #syn("{count}") over 255; ?FM an #tt("O") file])[Up to
#syn("{count}") bytes that have already arrived, exactly as they came;
#tt("\"\"") if none have. It never waits.]

#tt("NREAD$") is the tool for a terminal program, which must show what
arrives without waiting for a whole line — see NETCAT in Chapter 12 —
and for binary data, together with line ending 0.

#block(breakable: false)[
#sect[Closing]
#ix("CLOSE (network)")

#tt("CLOSE") sends whatever is left, makes the request for an #tt("O"),
#tt("P") or #tt("K") file if it hasn't been made, and hangs up. It never
reports an error. A BASIC error closes every file, network ones too, but
it's good manners to close your own: the FujiNet has only eight units.

#v(4pt)
#gbar
]
]
