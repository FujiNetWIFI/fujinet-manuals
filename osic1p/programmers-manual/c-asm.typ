// C. 6502 ASSEMBLY LANGUAGE
#import "lib.typ": *

#section("C", "6502 assembly language")

#sub[Introduction]

In assembly language the pipe is as fast as the 6502: a reply that takes BASIC ten seconds
takes a blink. This section builds a small library of three files, then two programs on it:
FUJIINFO, which asks the card and the FujiNet about themselves, and NETCAT, a terminal on a
network connection. Section E adds two more that work the floppy interface.#ix("assembly language")

#sub[The tools]

The programs are written for ca65 and ld65, the assembler and linker of the cc65 suite, which
runs on any modern computer. Each program becomes a disk image that boots from drive A:

+ ca65 assembles the program, and ld65 links it at \$2000, in the card's memory, with the map
  #tt("c1p.cfg") (one flat file from the start address, and zero page from \$E0, clear of the
  monitor ROM's and BASIC's).
+ #tt("mk65d.py boot") makes the disk: track 0 is the card's boot loader, #tt("boot.s"), and
  the program follows from track 1, one OS-65D sector of up to 8 pages a track. Both are in
  the card's firmware: github.com/tschak909/fujinet-firmware, branch osic1p-dev, in
  #tt("pico/osic1p/tools") and #tt("pico/osic1p/client").
+ Copy the disk image to the microSD card or a server, put it in drive slot 1 with CONFIG, and
  boot it.#ix("boot disk")

This Manual's disks are made already, in OSI/MANUAL/ on APPS.IRATA.ONLINE: FUJIINFO.65D and
NETCAT.65D here, NETCATC.65D, WEATHER.65D and MOUNTER.65D in Section D, BOOTDISK.65D and
INDEX.65D in Section E.

The ROM's #key("D") loads track 0 to \$0E00 and runs it. The loader reads the program from
track 1 on, through the 610's interface like any disk, to the address the disk says, and
jumps to it. If the program needs the card's memory and it is off, the loader says R: CARD
RAM ON and turns it on when you press #key("R").

#sub[The listings' make file]

#lstfile(L("asm/Makefile"), from: "PROGS", to: "clean", size: 8.6pt)

#part("The library")

#program("SCREEN.INC: printing straight into video memory", "asm/screen.inc", size: 8.6pt)

The ROM's own printing scrolls the whole of video memory; this one prints only in the 24x24
window a television shows, starting each line again at the top when the window is full,
which is all a test program needs and is quick.

#program("PIPE.INC: the pipe", "asm/pipe.inc", size: 8.6pt)

#tt("pipe_get") times its wait with TICK: it notes TICK, and each time it moves, takes the
milliseconds gone from those left. Every read and write of the pipe is LDA, BIT or STA
absolute: the rule of one read.

#program("FUJIBUS.INC: packets", "asm/fujibus.inc", size: 8.6pt)

#tt("bus_call") sends the packet with its checksum and SLIP wrapping, and takes the reply into
REPLY, undoing the wrapping as it goes. It asks up to three times if a reply doesn't come or
doesn't add up.

#part("FUJIINFO")

#program("Program 6: FUJIINFO", "asm/fujiinfo.s", size: 8.6pt)

#scr("a-fujiinfo", "FUJIINFO's answer", width: 3.0in)

The card's INFO comes first, with CONTROL \$60 written straight to the pipe. Then a FujiBus
packet: device \$70, command \$C4, GET ADAPTER CONFIG EXTENDED. Its reply is the same
information CONFIG's network screen shows, at fixed places: the network's name from byte 0,
the host name from 33, the firmware version from 125, the address as text from 140, the
hardware address as text from 204.#ix("adapter config")

#part("NETCAT")

NETCAT opens a TCP connection on N1:, sends each line you type, and prints what comes back:
a terminal for a chat server, a bulletin board, or any service that talks in lines. An empty
line hangs up.#ix("NETCAT")

#program("Program 7: NETCAT", "asm/netcat.s", size: 8.6pt)

#scr("a-netcat", "NETCAT, talking to an echo server", width: 3.0in)

NETCAT talks to tcpbin.com's port 4242, which sends back each line it gets. The service's
lines end in a line feed (LF), and the FujiNet's lines for the C1P end in CR LF. So NETCAT
opens N1: with translation 2, which says the network's lines end in LF: the FujiNet turns
the CR LF that ends each line NETCAT sends into LF, and each LF coming back into CR LF.
For another service, change #tt("address") and the translation to what its lines want: 0
none, 1 CR, 2 LF, 3 CR LF.#ix("translation")

It reads keys with the monitor ROM's routine at \$FD00, which waits for a key. So text that
arrives while you are typing a line shows when you press #RETURN; the C NETCAT in Section D
watches the keyboard and the network at once.
