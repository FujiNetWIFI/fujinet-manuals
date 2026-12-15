#import "lib.typ": *

#opener(10, "The card as a SpectraNet", label: <spectranet>,
  desc: [SpectraNet's own calls, with the FujiNet as its network],
  keys: ([SpectraNet mode], [*HLCALL* 3FFAh, *IXCALL* 3FFDh], [The jump table at 3E00h],
    [GETHOSTBYNAME, SOCKET, CONNECT, SEND, RECV, CLOSE], [Finding a SpectraNet]))

SpectraNet, Dylan Smith's Ethernet interface for the Spectrum, came with a firmware of its
own, and a good many programs were written for it. With its SpectraNet setting on, the card
becomes one (User's Manual, chapter 9): it runs SpectraNet's firmware, built from SpectraNet's
own source, and answers the Spectrum as SpectraNet's hardware would, with SpectraNet's ports,
its flash memory and its network chip. The network chip's _sockets_, though, are FujiNet
network devices, so SpectraNet's connections go out over the FujiNet's Wi-Fi.
#ix("SpectraNet")

Everything a SpectraNet program does is in SpectraNet's documentation, and works the same.
This chapter shows enough to start.

#sect("Calling SpectraNet")
SpectraNet keeps its own 16K, like the card's window, over the ROM, and pages it in for its
calls. A program calls it through a small piece of code SpectraNet keeps at the top of that
16K:

#ztable(columns: (22%, 1fr), size: 8pt,
  [Address], [Does],
  [3FFAh, HLCALL], [pages SpectraNet in, calls the routine at HL, pages it out again],
  [3FFDh, IXCALL], [the same, the routine at IX],
)

The routines are at fixed places in a jump table that starts at 3E00h, three bytes each.
These are the ones the program below uses, with what it puts in the registers:

#ztable(columns: (22%, 22%, 1fr), size: 8pt,
  [Address], [Routine], [Does],
  [3E27h], [GETHOSTBYNAME], [the name at HL to its 4-byte address at DE],
  [3E00h], [SOCKET], [a new socket, C = 1 for TCP; its number comes back in A],
  [3E0Fh], [CONNECT], [socket A to the address at DE, port BC],
  [3E12h], [SEND], [BC bytes from DE on socket A],
  [3E15h], [RECV], [up to BC bytes into DE from socket A; BC says how many came],
  [3E03h], [CLOSE], [closes socket A],
)

Each sets the carry flag if it failed. Between them in the table are LISTEN (3E06h), ACCEPT
(3E09h) and BIND (3E0Ch) for servers, SENDTO and RECVFROM for UDP, and POLL to see which
sockets have something waiting; SpectraNet's documentation gives their registers.

#sect("A conversation")
#listing("asm/spectranet.asm")

The program looks the server's name up, makes a TCP socket, connects it to port 8097, sends a
line, waits for the answer and prints it, and closes the socket. Every call goes through
*HLCALL* or *IXCALL*, so the ROM is back between them and *RST 10h* prints as usual. The book's
rig loaded it from a TNFS server with SpectraNet's own *%mount* and *%tapein*, and the server
answered in capitals (#figref(<sn-prog>)).

#scr("asm-spectranet", [spectranet], label: <sn-prog>)

#sect("Is it a SpectraNet?")
SpectraNet's control port, 033Bh, reads back the border's colour in its low three bits. A
program can set the border to 5 (*OUT* to port FEh) and read 033Bh: if the low three bits are 5,
a SpectraNet is there, a real one or the card in SpectraNet mode. The card in its own mode
doesn't answer 033Bh.

#sect("What is different")
The card is a SpectraNet in all but these:

- Its sockets are FujiNet network devices, so it has as many as the FujiNet does; a listening
  socket takes one connection at a time.
- A UDP message has to fit one FujiBus request: about 360 bytes going out, 1024 coming in.
  SpectraNet's TNFS writes larger pieces than that, so saving files on a TNFS server from
  SpectraNet mode fails for now.
- Its address on the network is the FujiNet's, which SpectraNet learns from the card when it
  asks for one by DHCP.

#maychange[SpectraNet mode is the newest part of the card, and the limits above may move.]

#exercises(
  [Change *spectranet* to send two lines and print both answers.],
  [Write the SpectraNet test of the section above as a BASIC program, with *OUT 254,5* and
    *IN 827*.],
  [What does SpectraNet's *%cat* list after #b("%mount 0,\"tnfs://fujinet.online/\"")?],
)
