#import "lib.typ": *

#opener(3, "Streams on the network", label: <streams>,
  desc: [Joining a BASIC stream to a page or a server],
  keys: ([#b("%open #")_s_,_u\$_\[,_mode_\[,_trans_\]\]], [#b("PRINT #"), #b("INPUT #"),
    #b("INKEY$ #")], [#b("%close #")_s_], [N: names: HTTP, TCP, TNFS, SD],
    [Modes and translation]))

Spectrum BASIC already knows how to send its output to different places: *PRINT \#2* goes to
the screen, *PRINT \#3* to the printer, and the Interface 1 added streams for its network and
its RS232 socket. The card adds the FujiNet's network in the same way. *%open* joins one of
the streams 4 to 9 to a FujiNet _network device_, and from then on *PRINT \#*, *INPUT \#* and
*INKEY\$ \#* on that stream talk to whatever the device reached: a web page, a server on the
internet, a file.
#ix("streams") #ix("%open") #ix("%close")

#sect("Opening a stream")
#typed("%open #4,\"N:HTTP://example.com/page.txt\",4")

joins stream 4 to the FujiNet's first network device, N1:, and has it fetch that page. The
stream's number picks the device: stream 4 is N1:, stream 5 is N2:, and so on up to stream 9
and N6:. The string is the device's name for what to reach; it starts with *N:*, then the way
to reach it, then where:

#ztable(columns: (50%, 1fr),
  [Name], [Reaches],
  [`N:HTTP://host/path`], [a web page; HTTPS for a secure one],
  [`N:TCP://host:port`], [a server, by a plain TCP connection],
  [`N:TNFS://host/path`], [a file on a FujiNet file server],
  [`N:SD:///path`], [a file on the microSD card (three strokes: no host)],
)
#ix("N: names")

The number after it, the _mode_, says what the stream is for. Leave it out and it is 12.

#ztable(columns: (14%, 1fr),
  [Mode], [For],
  [4], [reading: a file, or a web page (HTTP GET)],
  [8], [writing: a file, or a web page (HTTP PUT)],
  [12], [both: a conversation with a TCP server, a file read and written; for HTTP, a GET
    with the address left exactly as given],
  [13], [HTTP POST: what you write is sent, then the answer is read],
)

A last number, the _translation_, says what to do with the ends of lines. 3, the one used if
you leave it out, turns the network's CR LF into the Spectrum's ENTER as lines come in, and
ENTER into CR LF as they go out; 0 leaves every byte alone.

*%close \#4* closes the device and takes the stream away again. The stream stays open until
then, even after the program stops; *%close* it when you have finished, or the device stays
busy.

#sect("Reading a page")
#listing("basic/webget.bas")

Line 30 opens the page for reading. Line 40 reads it a line at a time into *a\$*, as *INPUT
\#* reads anything; line 50 prints it. At the end of the page, *INPUT \#* stops the program
with "8 End of file", which here is how it should end. The stream is still open then, so
type *%close \#4*. #figref(<webget>) is what it showed, with the *%close* at the bottom.

#scr("basic-webget", [webget, at the end of its page], label: <webget>)

#sect("A conversation")
With mode 12 a stream works both ways. This program sends each line you type to a server,
and prints what the server sends back:

#listing("basic/netcat.bas")

*PRINT \#4;l\$* at line 60 sends the line, with the ENTER that *PRINT* puts at its end turned
into CR LF. *INKEY\$ \#4* at line 70 takes one character the server has sent, or "" if there is
none yet, without waiting: so lines 70 to 100 take the answer a character at a time until its
ENTER. An empty line, at line 50, closes the stream. The server the book's rig used answers
each line in capitals (#figref(<netcat-bas>)).

#scr("basic-netcat", [netcat, after one line], label: <netcat-bas>)

A stream that the server has closed gives "" to *INKEY\$ \#* just as a quiet one does, so a
program that waits for an answer in a loop like lines 70 and 80 waits for ever if the server
goes away. *INPUT \#* on a closed stream stops with "8 End of file". (Appendix D, F3.)
#ix("INKEY$ #") #ix("INPUT #") #ix("PRINT #")

#exercises(
  [Change *webget* to number the lines it prints.],
  [What would *webget* do with *,4,0* at the end of line 30?],
  [Make *netcat* give up after 500 empty tries of *INKEY\$ \#4* and close the stream.],
)
