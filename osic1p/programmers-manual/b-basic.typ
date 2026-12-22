// B. BASIC
#import "lib.typ": *

#section("B", "BASIC")

#sub[Introduction]

The BASIC in the computer's ROM can reach the card with PEEK and POKE, and nothing else is
needed to talk to the FujiNet. It is slow, about 27 bytes a second through the pipe, but it is
always there, and it shows every byte. This section's first four programs find the card,
prove a trap, read the host slots in a packet built by hand, and read a web page. The fifth
is OS-65D's BASIC with FujiNet BASIC, which does the packets for it.#ix("BASIC")

To get to BASIC: press #BREAK, then #key("C"), and answer MEMORY SIZE? and TERMINAL WIDTH?
with #RETURN. With the card's memory on, BASIC says 31999 BYTES FREE. #SHIFTLOCK must be down
to type BASIC.

Two habits of the ROM's BASIC to know before typing the programs in: #key("@") throws away
the line you are typing, and SHIFT-#key("O") rubs out a character, so the programs use
neither. And the ROM wraps a long line at the 24-column window, which is why the listings
keep their lines short.

#part("Finding the card")

#program("Program 1: PROBE", "basic/probe.bas")

#scr("b-probe", "PROBE's answer", width: 3.0in)

- Line 20 names the pipe: D for GETC and PUTC (49664), S for STATUS and CONTROL (49665).
- Line 30 is the test from Section A: STATUS AND 126 is 44 when the card is there.
- Line 50 writes FLUSH (8) and then INFO (96) to CONTROL.
- Lines 60 to 100 take the six bytes. Line 70 waits for STATUS bit 7 (a byte waiting) and line
  80 gives up after 200 looks.
- Lines 110 to 220 put the bytes in words. A part kept off but still on until the next reset
  shows ON\*, as CONFIG's OFF\* does from the other side.

#part("A POKE can eat a byte")

BASIC's PEEK reads its address once. Its POKE, in the ROM at \$B429, is #tt("STA (\$11),Y")
with Y=0: on an NMOS 6502, that instruction reads its target before it writes it (Section A,
"The Rule of One Read"). A POKE to the pipe therefore reads GETC, and if a byte from the
FujiNet was waiting, the POKE takes it. This program shows it happening:#ix("POKE")

#program("Program 2: POKETEST", "basic/poketest.bas")

#scr("b-poketest", "Six bytes with no POKE, five with one", width: 3.0in)

It asks for INFO twice. The first time it counts the six bytes. The second time, line 60 makes
one POKE to PUTC before counting, and only five are left. A trace of the bus shows the POKE
reading the waiting C at the same instant it writes its 0.

The cure is in the order of things, and every program in this section keeps to it:

+ *FLUSH first* (#tt("POKE 49665,8")): the pipe is now empty.
+ *Send the whole request.* Each POKE's stray read meets an empty pipe and takes nothing: an
  empty GETC gives the last byte again.
+ *Then read the reply.* The FujiNet answers only after the request's last byte, and that
  POKE's stray read comes before its write, so nothing can arrive while you are still sending.

A POKE to CONTROL makes its stray read of STATUS, which takes nothing.

#part("A packet by hand")

This program asks the FujiNet for its host slots, the same list CONFIG shows: device \$70
(112), command READ HOST SLOTS (\$F4, 244), no parameters. The reply carries eight names of 32
bytes each.#ix("FujiBus", sub: "from BASIC")

#program("Program 3: FUJIBUS", "basic/fujibus.bas")

#scr("b-fujibus", "The host slots, as the FujiNet keeps them", width: 3.0in)

The subroutine at line 1000 does everything Section A describes, and the next program uses it
unchanged:

- Lines 1010 to 1040 put the length in the head and work out the checksum, taking 255 off
  whenever the sum goes over 255.
- Line 1050 flushes the pipe and sends SLIP's opening 192.
- Lines 1060 to 1090 send the packet, turning a 192 into 219 220 and a 219 into 219 221, then
  the closing 192.
- Lines 1100 to 1170 read the reply: skip to a 192, then keep every byte up to the next 192,
  turning 219 220 back into 192 and 219 221 into 219.
- Lines 1200 to 1240 read one byte, giving up after 300 looks at STATUS.

R(1) is the reply's command: 6 for ACK. The names start at R(6), after the reply's head. The
FujiNet keeps host names as they were typed, so they come back in small letters, which the
C1P can show.

At BASIC's speed the 264 bytes of that reply take nearly ten seconds; the pipe holds the
whole reply while BASIC catches up.

#part("A web page")

The network devices N1: to N8: (\$71 to \$78) open a connection to whatever their address
names: a web page, a TCP port, a file on a server. This program opens a web page on N1:, asks
how much has come, reads it, and closes:#ix("network devices")#ix("web page")

#program("Program 4: WEBGET", "basic/webget.bas")

#scr("b-webget", "A web page on the C1P", width: 3.0in)

#ttable(columns: (1.1in, 0.85in, 1fr),
  [Command], [Code], [Here],
  [OPEN], [\$4F (79)], [two one-byte parameters (descriptor 2): mode 4, read; translation 0, as it is. Data: the address.],
  [STATUS], [\$53 (83)], [no parameters. Reply: bytes waiting (two bytes), connected, error.],
  [READ], [\$52 (82)], [one two-byte parameter (descriptor 5): how many. Reply: the bytes.],
  [CLOSE], [\$43 (67)], [no parameters.])

Line 30's page is HELLO.TXT, beside this Manual's disks in OSI/MANUAL/ on APPS.IRATA.ONLINE,
which serves its files on the web too. Put any web page's address there instead, as
#tt("N1:HTTP://") or #tt("N1:HTTPS://") and the rest. With #SHIFTLOCK down the C1P types
capitals only: a page whose path has small letters needs #SHIFTLOCK up while you type them.
Line 150 reads at most 512 bytes at a time, which is all R() holds.

The ROM's PRINT takes a carriage return (13) back to the start of the line *without* moving
down, so line 190 makes a 13 a PRINT of its own, and line 200 drops the line feeds (10) a web
page has.

#part("FujiNet BASIC for OS-65D")

OS-65D 3.3's BASIC can leave the packets to FujiNet BASIC: a resident program that gives
OS-65D the network commands of the Apple II's FujiNet BASIC, as DOS commands. A program sends
one with #tt("DISK!\"...\""), as it sends OS-65D's own, or you type it at the A\* prompt.
There are commands to open, read, write and close a connection, to parse JSON, and to work
with files on a server, and the FujiNet printer is OS-65D's device 4. FujiNet BASIC needs
OS-65D 3.3 and 32K: the card's memory on.#ix("FujiNet BASIC")#ix("OS-65D")

Its disk is OS65D33-FUJINET.65D, in OSI/DOS/ on APPS.IRATA.ONLINE: OSI's OS-65D 3.3 for the
C1P, with FujiNet BASIC on tracks 37 to 39 and a first line in BEXEC\* that loads it. Put it
in drive A with CONFIG and boot: FujiNet BASIC says FUJINET BASIC 1.0, and at OS-65D's menu
9 leaves for BASIC. Its source is in fujinet-osi, at github.com/FujiNetWIFI/fujinet-osi, and
every command is in its own book, the _OS-65D FujiNet BASIC Users Manual_: Section J there
has them all on one page.

This program is WEATHER.C of Section D, in FujiNet BASIC:

#program("Program 5: WEATHER, IN FUJINET BASIC", "basic/weather.bas")

#scr("b-fnweather", "The same document as WEATHER.C, from OS-65D's BASIC", width: 3.0in)

NOPEN opens channel 1 for reading (4), translation 0. NJSONPARSE has the FujiNet read the
whole document and parse it, and each NJSONQUERY puts one field into a string. A string
argument with a \$ in it is a BASIC string, as U\$ and R\$ are; any other is text as it
stands, as /PLACE is.

Everything is in capitals, as the C1P types it. The FujiNet finds JSON's names whatever their
case, so /NOW/TEMP finds "now" and "temp". A web server's paths do care, and this copy of
WEATHER.JSON is on APPS.IRATA.ONLINE, whose folders are named in capitals.

