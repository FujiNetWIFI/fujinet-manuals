// H. SERVERS, CREDENTIALS, AND HTTP: NACCEPT, NLOGIN, NHTTPMODE
#import "lib.typ": *

#section("H", "Servers, logins and HTTP")

Three commands finish the set. One lets your C1P be a server, one gives a server your name
and password, and one reaches the parts of an HTTP request that are not the page itself.

#command("NACCEPT", "NACCEPT ch")

Takes the call waiting on a listening TCP channel. To listen, open a TCP spec with a port and
no server, for reading and writing:#ix("TCP server")#ix("listening")

#syn("NOPEN 1,N:TCP://:6502/,12,0")

Then wait for NSTATUS's _conn_ to be 1: someone has called. NACCEPT answers, and from then on
NREAD and NWRITE on the channel talk to the caller. When the caller hangs up, _conn_ goes
back to 0.

#errs[ERR \#8 for a channel out of range, ERR \#E refused, ERR \#F no FujiNet.]

#prog("echo", "Echo: a TCP server")

Run it, then call your FujiNet's address, port 6502, from another computer, with telnet or
nc. CONFIG's network screen shows the address (_Users Manual_, Section C). Whatever you type
comes back, and the C1P shows it as well (#figref(<fig-echo>)).

#scr("echo", "ECHO, called from another computer", label: <fig-echo>)

#command("NLOGIN", "NLOGIN ch,user,password")

Gives the user name and password for channel _ch_'s next NOPEN: log in, then open. Channel 0
is N8, so #tt("NLOGIN 0,...") logs the filesystem commands in, for NCAT and the rest on a
server that wants a password.#ix("logins")#ix("passwords")

The FujiNet uses them for the protocols that log in: FTP, SFTP, SMB, NFS, S3, IMAPS and SSH.

#warning[NLOGIN DOES NOT REACH A WEB SERVER. TODAY'S FUJINET FIRMWARE TAKES AN HTTP LOGIN
ONLY IN THE SPEC: #tt("N:HTTP://USER:PASS@HOST/"). THE APPLE II BOOK SAYS OTHERWISE.]

#errs[ERR \#8 for a channel above 7, ERR \#F no FujiNet.]

#prog("ftpget", "Logging in to an FTP server")

#prog("httpauth", "A login in a web address")

The \@ in a web address has to be made with #tt("CHR$(64)"): typed into a program line, it
would delete the line (Section C). The path after the server is in small letters, as the
server wants it.

#scr2("ftp", "The FTP program run", "httpauth", "The web login run")

#command("NHTTPMODE", "NHTTPMODE ch,mode")

Changes what NREAD and NWRITE do on an open HTTP channel. The page's body is mode 0; the rest
reach the request and the reply around it:#ix("HTTP")

#ttable(columns: (0.6in, 1fr),
  [Mode], [NREAD and NWRITE now],
  [0], [read the reply's body: the usual],
  [1], [collect the names of headers you NWRITE, to read in the reply],
  [2], [read the reply's headers that mode 1 asked for, one at each NREAD],
  [3], [set the request's headers: each NWRITE adds one, "Name: value"],
  [4], [send POST data: NWRITE the form, then read the reply])

To add a header: open, mode 3, NWRITE the header, mode 0, then read as usual. This works
because opening an HTTP channel doesn't send the request: the FujiNet waits for the first
NSTATUS or NREAD, and until then the request can still be changed.

#errs[ERR \#8 for a channel out of range, ERR \#E refused, ERR \#F no FujiNet.]

HTTPBIN.ORG answers every request with what it was sent. The first program sends it a
header and reads back what it saw; the second POSTs a form, opening with mode 13:#ix("HTTPBIN.ORG")#ix("POST")

#prog("headers", "A header of your own")

#prog("post", "Posting a form")

#scr2("headers", "The header, as the server saw it", "post", "The form, as the server got it")
