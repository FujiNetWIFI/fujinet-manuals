#import "lib.typ": *

#chapter("Appendix A", "The FujiBus commands", label: <app-a>,
  desc: [Every command the FujiNet answers the card])
#ix("FujiBus", sub: "commands")

These are all the commands the FujiNet answers through the card, read from the firmware's
own tables (the card's FujiNet runs FujiNet's RS232 firmware). The program
*tools/cmdcheck.py* checks this list against the firmware, so nothing is missing and nothing
is made up. Codes are hexadecimal. Parameters are listed in the order they are sent, with
their size in bytes; a parameter of two bytes or more goes low byte first. _Data_ is what
the request carries after its parameters, and _Reply_ what an ACK brings back.

#command-reference(("FUJINET", "NETWORK", "CLOCK", "PRINTER", "DISK", "MODEM"))

#chapter("Appendix B", "Ports, pages and registers", label: <app-b>,
  desc: [The card's numbers in one place])
#ix("ports", sub: "list")

#sect("Ports")
#ztable(columns: (16%, 14%, 1fr), size: 8pt,
  [Port], [Decimal], [Does],
  [283Bh], [10299], [OUT: slot 1's page],
  [293Bh], [10555], [OUT: slot 2's page],
  [2A3Bh], [10811], [OUT: 1 window in, 0 out. IN: A0h, +1 window in, +2 the card's IM 1 trap
    has fired since the last IN],
  [2C3Bh], [11323], [OUT: a character for the FujiNet's printer],
  [1Fh], [31], [IN: Kempston joystick, 000FUDLR (A0 high, A5-A7 low)],
  [FBh], [251], [ZX Printer: OUT bit 7 stylus, bit 2 motor off; IN 81h, always ready],
  [003Bh-033Bh], [59-827], [SpectraNet's ports, in SpectraNet mode only],
)

#maychange[The card's four port numbers from 283Bh are not yet registered with the keepers of
  the Spectrum's port list, and may move.]

#sect("Pages")
#ztable(columns: (20%, 1fr), size: 8pt,
  [Pages], [Are],
  [00h-1Fh], [the FujiNet ROM; SpectraNet's flash in SpectraNet mode],
  [20h-2Fh], [CONFIG],
  [40h-47h], [SpectraNet mode's network chip],
  [48h], [the mailbox],
  [50h-5Fh], [the image the card holds; a cartridge's 16K is 50h-53h],
  [C0h-DFh], [card RAM, 128K],
)

#sect("The mailbox, page 48h")
#ztable(columns: (22%, 1fr), size: 8pt,
  [At (in slot 2)], [Is],
  [2000h-23FFh], [the answer's data],
  [2400h], [ACK SEQ],
  [2401h], [status],
  [2402h], [0: the FujiNet answered],
  [2403h], [06h ACK, 15h NAK],
  [2404h-2405h], [the answer's length],
  [2406h-2408h], [fetching an image: state, per cent, error],
  [2409h-240Ah], ["FN"],
  [240Bh], [the mailbox's version],
  [2415h], [not 0: the card and the FujiNet are joined],
  [2420h-2422h], [model, the image's kind, the machine it needs],
  [2423h-2424h], [card command: SEQ done, error],
  [2425h-242Fh], [card command: result length (3 bytes) and 8 bytes of result],
  [2430h-2431h], [settings, settings held off],
  [2432h-2434h], [boot request, traps, resets],
  [2435h-2437h], [the last 7FFDh, 1FFDh and border],
  [2500h + _n_], [write: register _n_],
  [2700h], [write: a byte of the request],
)

#sect("Registers")
#ztable(columns: (16%, 1fr), size: 8pt,
  [Register], [Is],
  [00h], [FujiBus device],
  [01h], [FujiBus command],
  [02h], [number of parameters],
  [05h], [write 0: the request's bytes start again],
  [10h], [SEQ: sends the request],
  [14h-1Bh], [card command arguments],
  [1Ch], [card command],
  [1Dh], [card command SEQ: sends it],
)

#sect("Devices")
#ztable(columns: (20%, 1fr), size: 8pt,
  [Device], [Is],
  [70h], [the FujiNet],
  [71h-78h], [network devices N1: to N8: (streams 4 to 9 use N1: to N6:; the card's files N7:
    and N8:)],
  [45h], [the clock],
  [40h], [the printer],
  [31h-38h], [disks],
  [50h], [the modem],
)

#chapter("Appendix C", "Reports and errors", label: <app-c>,
  desc: [What the % statements and the card say when they can't])
#ix("reports", sub: "list")

#sect("Reports from % statements")
#ztable(columns: (40%, 1fr), size: 8pt,
  [Report], [Means],
  [FujiNet not answering], [the card got no answer from the FujiNet],
  [FujiNet refused], [the FujiNet answered NAK],
  [No boot image], [*%boot*: nothing in the slot the card can load],
  [The card cannot boot it], [*%boot*: the card refused the image],
  [The card cannot reset], [*%config*: the card refused],
  [Not a tape], [*%tapein*: no tape in the slot],
  [B Integer out of range], [a slot, host or stream number out of range],
  [8 End of file], [*INPUT \#*: the stream's data has run out],
)

#sect("Card command errors (2424h)")
#ztable(columns: (12%, 1fr), size: 8pt,
  [Error], [Means],
  [0], [done],
  [1], [no such command],
  [2], [no image, or not that kind],
  [3], [the image needs another Spectrum],
  [4], [the end of the tape],
  [5], [too big for the card],
)

#chapter("Appendix D", "Findings", label: <app-d>,
  desc: [What writing this book found, for the card's makers])
#ix("findings")

Writing and testing this book's programs, and the User's Manual's screens, turned up these.
They are listed so they can be fixed; when they are, the places in the books that work round
them can go. The evidence for each is in *listings/FINDINGS.md*.

#sect("In the firmware and the library")
/ F1: On a +3, a tape booted from slot 1 ends with "Drive not ready, 10:3" rather than "0 OK":
  the +3's Loader tries its disk drive first. Not compared with a real +3 and a cassette.
/ F2: A program that keeps calling the card loses key presses: while the window is in, the
  frame interrupt runs the card's own 0038h, which only returns, so the ROM misses its
  keyboard scan. fujinet-lib doesn't turn interrupts off around a call. Programs HALT once a
  loop (#chref(<network>)).
/ F3: BASIC can't tell a stream the server has closed from a quiet one: *INKEY\$ \#* gives ""
  for both. *INPUT \#* at the end stops with "8 End of file" and leaves the stream open.
/ F4: LAST_K gives letters rather than keywords to a program started from its tape loader;
  *netcat* relies on it. Not tried from a line typed in K mode.
/ F5: A tape booted on a +3 runs in +3 BASIC, where the *%* statements aren't the card's; the
  book's BASIC programs load from 48 BASIC.
/ F6: *fuji_read_directory()* marks the end of a folder with 7Fh in a name's second byte;
  fujinet-lib's header doesn't say so.
/ F7: *fuji_mount_disk_image()* on slot 0 returns only when the image is all on the card; how
  close a 128K snapshot comes to the library's 92-second limit wasn't measured.
/ U1: CONFIG's "Put it in which slot?" runs the file's date off the end of the line.
/ U2: The NMI menu's snapshot fails ("Not saved") if the SD card has no folder zx; the card
  doesn't make one.
/ U3: CONFIG's information page shows the library's version but not CONFIG's own.
/ U4: *%boot* on an empty slot reports "FujiNet refused", not "No boot image".
/ U5: The NMI button does nothing the FujiNet's way over a cartridge: the cartridge's own 0066h
  runs, as on an Interface 2. Probably as intended.

#sect("In the tools")
/ F8: z88dk-z80asm won't have *IP* as a label, and wants characters in single quotes; zcc
  wants the library's name with its *.lib*; z88dk's *getk()* gives 10 for ENTER.
/ F9: The test rig types into 48 BASIC, where a letter in K mode is a whole keyword: *j""* for
  *LOAD ""*.
