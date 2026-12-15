#import "lib.typ": *

#opener(1, "The card in the Spectrum", label: <card>,
  desc: [What the card puts where, and how a program finds it],
  keys: ([The 16K window over the ROM], [Pages and slots], [The ports 283Bh to 2C3Bh],
    [Traps], [Finding the card: *IN 10811*], [Models]))

The Z80 in a Spectrum can address 65536 bytes. The first 16384 of them, from 0000h to 3FFFh,
are the ROM; the screen and the system variables come next, at 4000h, and the rest is RAM
for programs. The FujiNet card plugs into the edge connector, where it sees every address
the Z80 puts out and every byte that goes by, and it can do one thing no ordinary interface
can: it can take the ROM's place.
#ix("window") #ix("ROM, the card in place of")

#sect("The window")
When the card _pages in_, it holds the Spectrum's ROM off (with the /ROMCS line on the edge
connector, or on a +2A, +2B or +3 the two ROM enable lines) and answers every read from
0000h to 3FFFh itself. This 16K is the card's _window_. It is cut into four slots of 4K, and
each slot shows one 4K page of the card's own memory:

#ztable(columns: (26%, 22%, 1fr),
  [Slot], [Address], [Shows],
  [0], [0000h-0FFFh], [the FujiNet ROM's first page],
  [1], [1000h-1FFFh], [the page last written to port 283Bh],
  [2], [2000h-2FFFh], [the page last written to port 293Bh],
  [3], [3000h-3FFFh], [the card's RAM, page C0h],
)

The pages are numbered as SpectraNet numbers its own, where the two overlap:

#ztable(columns: (26%, 1fr),
  [Pages], [Are],
  [00h-1Fh], [the FujiNet ROM (or, in SpectraNet mode, SpectraNet's flash)],
  [20h-2Fh], [CONFIG, which the ROM copies to RAM at 8000h to run],
  [40h-47h], [SpectraNet mode's network chip],
  [48h], [the _mailbox_: a program's way to the FujiNet (#chref(<mailbox>))],
  [50h-5Fh], [the image the card was last sent: a cartridge, a snapshot or a tape],
  [C0h-DFh], [the card's RAM, 128K],
)
#ix("pages") #ix("slots")

Only the RAM can be written like memory. The mailbox takes writes at a few addresses of its
own (#chref(<mailbox>)), and the rest can only be read.
With the window paged out, all of this disappears and the Spectrum's own ROM is back.

#sect("The ports")
#ix("ports")
The card answers four I/O ports of its own. All four have 3Bh as their low byte, the block the
ZXI scheme sets aside for Spectrum interfaces, told apart by their high byte; the card
decodes all 16 bits, so nothing else answers them.

#ztable(columns: (16%, 14%, 1fr),
  [Port], [Decimal], [Does],
  [283Bh], [10299], [OUT: the page for slot 1],
  [293Bh], [10555], [OUT: the page for slot 2],
  [2A3Bh], [10811], [OUT: bit 0 pages the window in (1) or out (0). IN: 160 (A0h), plus 1
    while the window is in],
  [2C3Bh], [11323], [OUT: one character for the FujiNet's printer (#chref(<ports>))],
)

#maychange[These four port numbers have not yet been agreed with the people who keep the list
  of Spectrum ports. They may move before the card is sold; use the names in this book's
  include files, not the numbers, and a program will need only those changed.]

A program finds out whether the card is there by reading port 2A3Bh. With the card it is 160
when the window is out; without it, the Spectrum reads whatever is floating on the bus. From
BASIC:

#bas("10 IF IN 10811<>160 THEN PRINT \"No FujiNet card\": STOP")

(*IN* is #SS with #key("I") in extended mode.) A machine-code program can look further: with
the window in and page 48h in slot 2, the mailbox holds the letters "FN" at 2409h
(#chref(<mailbox>)).

#sect("Traps")
#ix("traps")
The card watches the address of every instruction the Z80 fetches, and at a few addresses
it pages the window in by itself, just before the Z80 reads the instruction there. These
_traps_ are how the card joins in with the ROM's own work without the ROM knowing:

#ztable(columns: (22%, 1fr),
  [Address], [What the card does there],
  [0008h], [RST 8, the ROM's error restart: the card looks for a *%* statement before
    BASIC calls it a mistake],
  [0038h], [the frame interrupt, while a tape boots: the card types *LOAD ""*],
  [0066h], [the NMI: the card's menu],
  [0556h], [LD-BYTES, the ROM's tape loader: the card hands over the next block],
  [04C2h], [SA-BYTES, the ROM's tape saver, after *%tapeout*],
  [3FF8h-3FFFh], [calls into the card's channels (*%lprint*, *%open*)],
)

The window pages out again when the Z80 fetches the instruction at 007Ch, which in both the
card's ROM and the Spectrum's is a *RET*. So a trap's code ends by jumping to 007Ch, and it
returns to whoever called with the Spectrum's ROM back in place.

#maychange[The tape and snapshot traps belong to the part of the card being redesigned
  (User's Manual, chapter 4).]

#sect("Models")
#ix("models")
The card tells the Spectrums apart by the first bytes their ROMs give it at power on, and
remembers what it found. There are three kinds as far as it is concerned:

#ztable(columns: (22%, 1fr),
  [Model], [Machines],
  [1, 48K], [16K, 48K and Spectrum+: one ROM],
  [2, 128K], [128 and grey +2: two ROMs, paging at 7FFDh],
  [3, +3], [+2A, +2B and +3: four ROMs, paging at 7FFDh and 1FFDh],
)

A program can ask the card which it is (#chref(<cardcmd>)). On the 128K kinds the card follows
the program's own paging, so it knows which ROM is in and which RAM bank, and keeps out of
the way of a program that pages the ROM out altogether.

#sect("What a program may touch")
Nothing in this book needs anything but the ports above and the pages they show. A program
should leave the window as it found it (out, for any program BASIC runs), and leave slot 1
and slot 2 showing what they showed: the ROM's pages, unless it knows better. The card's RAM
from page C0h belongs to the ROM and its channels; the mailbox's page is everyone's, one
request at a time.

#exercises(
  [Type *PRINT IN 10811* and see 160. Why is it not 161?],
  [The card's RAM is 128K in 4K pages. How many pages is that, and does it agree with the
    table?],
  [Why must a trap's code leave by way of 007Ch rather than with a plain *RET* of its own?],
)
