// D. CONNECTIONS: NOPEN, NCLOSE, NSTATUS, NREAD, NWRITE, and a whole fetch
#import "lib.typ": *

#section("D", "Connections")

Five commands carry every conversation: open a channel, ask how it is doing, read it, write
it, close it. With these five you can talk to most of the network; the rest of the Manual is
detail.

#command("NOPEN", "NOPEN ch,spec,mode,trans")

Opens channel _ch_ to what _spec_ names.

#args(
  [ch], [the channel, 1 to 7],
  [spec], [the device spec (Section C)],
  [mode], [4 read, 6 a folder's list, 8 write, 12 read and write, 13 HTTP POST],
  [trans], [the far side's line ends: 0 as they are, 1 CR, 2 LF, 3 CR LF, 4 PETSCII])

A file server answers an open at once: if
the file or folder isn't there, NOPEN gives ERR \#C; if the server refuses for another
reason, ERR \#E. Either way the channel is left closed.#ix("opening a channel")

A web server is different. Opening an HTTP channel only gets the request ready; the
FujiNet sends it at the first NSTATUS or NREAD, so that you can add headers or POST data
first (Section H). A web server's trouble shows in NSTATUS's error code, not in NOPEN.

#errs[ERR \#7 for a missing spec, ERR \#8 for a channel out of range, ERR \#C not found,
ERR \#E refused, ERR \#F no FujiNet.]

#command("NCLOSE", "NCLOSE ch")

Closes channel _ch_ and ends its connection. Close what you open: the FujiNet keeps a
connection, and the server's side of it, until it is closed.#ix("closing a channel")

#errs[ERR \#8 for a channel out of range, ERR \#F no FujiNet.]

#command("NSTATUS", "NSTATUS ch,bw,conn,err")

Asks how channel _ch_ is doing, and puts the three answers in the numeric variables you
name.#ix("status of a channel")

#args(
  [bw], [the bytes waiting to be read, 0 to 65535],
  [conn], [1 while the connection is open, 0 once it has ended],
  [err], [1 when all is well, 136 at the end of the data, others for trouble (Section J)])

#errs[ERR \#7 at the A\* prompt (it needs variables), ERR \#8 for a channel out of range,
ERR \#F no FujiNet.]

Every network program asks the same three questions, in this order: is there anything to
read? Is the other side still there, and all well? Did it end well? This program reads a file
too long for one NREAD (#figref(<fig-readall>)):

#prog("readall", "Reading to the end")

Line 30 reads whatever is waiting, at most 255 bytes at a time (line 100). Line 40 waits
while the connection is open and all is well. When the data ends, the error code is 136,
and line 60 says so only if it is anything else.

#scr("readall", "A file longer than one NREAD", label: <fig-readall>)

#command("NREAD", "NREAD ch,v$,n")

Reads up to _n_ bytes, 0 to 255, from channel _ch_ into the string variable _v\$_. The
variable gets what was waiting, and no more: if fewer than _n_ bytes were there, it is
shorter, and if none were, it is empty. #tt("LEN(v$)") says how many came. Ask NSTATUS
first, and read the smaller of its _bw_ and 255.#ix("reading")

#errs[ERR \#7 at the A\* prompt, ERR \#8 for a channel out of range, ERR \#F no FujiNet.]

#command("NWRITE", "NWRITE ch,data$,n")

Writes the first _n_ bytes of _data\$_ to channel _ch_. If _n_ is more than
#tt("LEN(data$)"), the whole string goes and nothing more, so #tt("NWRITE 1,A$,255") writes
all of any string. #tt("NWRITE 1,A$,LEN(A$)") says the same thing more plainly.#ix("writing")

#errs[ERR \#8 for a channel out of range, ERR \#E refused, ERR \#F no FujiNet.]

#part("A whole fetch")

ICANHAZIP.COM is a web server that answers with the address your network has on the
internet, and nothing else. This program asks it:#ix("WHATSMYIP")#ix("ICANHAZIP.COM")

#prog("myip", "Whatsmyip: a whole fetch")

Line 10 puts the spec in a variable, and line 20 opens it for reading, with no translation.
Lines 30 and 40 wait: while the reply is on its way, nothing is waiting and the connection is
still open. When both are 0, the reply never came, and line 50 prints the error code rather
than wait for ever. The reply ends with a line end, so line 60 reads one byte less than came.

#scr2("myip-list", "WHATSMYIP listed: the C1P wraps long lines", "myip", "WHATSMYIP run",
  la: <fig-myip-list>, lb: <fig-myip>)

Your address will be your own. This one, 203.0.113.42, is one that the internet keeps for
examples in books.
