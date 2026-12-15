#import "lib.typ": *

#opener(7, "The card's own commands", label: <cardcmd>,
  desc: [Asking the card itself, not the FujiNet],
  keys: ([The card's news at 2406h-2437h], [Registers 14h-1Dh], [RESET, SETTINGS],
    [Fetching and booting an image], [The tape and snapshot commands]))

Most requests go through the card to the FujiNet. A few are for the card itself: what model
it found, its settings, and the resets that load programs. These don't use FujiBus; they have
registers of their own in the mailbox, and the card answers them at once.
#ix("card commands")

#sect("The card's news")
The card keeps these up to date in the mailbox, for any program to read with the window in:

#ztable(columns: (16%, 1fr), size: 8pt,
  [Address], [Holds],
  [2406h], [fetching an image: 0 idle, 1 under way, 2 ready, 80h failed],
  [2407h], [how far it has got, 0 to 100 per cent],
  [2408h], [why it failed],
  [2420h], [the model: 1 48K, 2 128K, 3 +3; 0 not yet known],
  [2421h], [the image it holds: 0 none, 1 cartridge, 2 snapshot, 3 tape],
  [2422h], [the machine the image needs],
  [2430h], [its settings: 1 % statements, 2 ZX Printer, 4 Kempston, 8 SpectraNet],
  [2431h], [the settings its switches hold off],
  [2434h], [counts the Spectrum's resets],
  [2435h-2437h], [the last values written to 7FFDh, 1FFDh and the border],
)

The last three are there because the Spectrum can't read them back: a program that wants to
know which 128K bank is in, or the border's colour, can ask the card.

#sect("Sending the card a command")
#ztable(columns: (16%, 1fr), size: 8pt,
  [Register], [Is],
  [14h-1Bh], [the command's arguments, 0 to 7],
  [1Ch], [the command],
  [1Dh], [its SEQ: writing it sends the command],
)

As with FujiBus, the arguments and the command go in first, and writing the SEQ sends it. The
card answers by copying the SEQ to 2423h, with 0 at 2424h if it did the command or a reason
if not:

#ztable(columns: (12%, 1fr), size: 8pt,
  [2424h], [Means],
  [0], [done],
  [1], [no such command],
  [2], [no image, or not that kind],
  [3], [the image needs another Spectrum],
  [4], [the end of the tape],
  [5], [too big for the card],
)

The card's commands are numbered from 1:

#ztable(columns: (8%, 26%, 1fr), size: 8pt,
  [No.], [Command], [Does],
  [1], [RESET _t_], [resets the Spectrum into BASIC (_t_ 0), CONFIG (1) or the image the card
    holds (2); refused with 2 or 3 if that can't be],
  [2], [SETTINGS _on, off_], [turns on the settings in _on_ and off those in _off_, and keeps
    them while the card is off],
  [3], [TAPE_NEXT _flag, skip_], [the tape's next block into the pages from 50h],
  [4], [TAPE_REWIND], [the tape back to its start],
  [5], [SNAP_STATE], [the snapshot's registers and list of banks into the pages from 50h],
  [6], [SNAP_BANK _n_], [the snapshot's bank _n_ into the pages from 50h],
  [7], [TRAPS _on, off_], [turns the card's traps on or off],
)

Commands 3 to 7 are the card's ROM's own, for loading tapes and putting snapshots back; a
program has little need of them, and how they work may change (they are part of what is
being redesigned). RESET and SETTINGS are the useful ones. *%card n* in BASIC is SETTINGS, with
_on_ = _n_ and _off_ = the rest.

#sect("cardinfo")
This program reads the card's model, its settings and what is held off, and then sends
SETTINGS with nothing to change, to show the handshake:

#listing("asm/cardinfo.asm")

*SHOW* prints a number with the ROM's own STACK-A and PRINT-FP. The four results end up in
*V\_MOD* and the rest before the window goes out, since the ROM is needed to print them.
#figref(<cardinfo>) is what it printed on a 48K.

#scr("asm-cardinfo", [cardinfo], label: <cardinfo>)

#sect("Loading a program from a program")
CONFIG loads a program in four steps, and any program can do the same:

1. FujiBus command F9h, MOUNT_HOST, readies the host slot the file is on.
2. FujiBus command E2h, SET_DEVICE_FULLPATH, puts the file's name in device slot 1 (slot 0 to
  FujiBus, which counts from 0).
3. FujiBus command F8h, MOUNT_IMAGE, on slot 0: the FujiNet opens the file and, since slot
  1's file is a Spectrum program, sends it to the card. 2406h goes to 1 while it comes, then
  to 2 when the card has it all, or to 80h if not.
4. The card's command RESET 2: the Spectrum resets and the card starts the program.

#chref(<c>) does exactly this in C, and the library's *fuji_zx_reset()* is RESET.
#ix("booting, from a program")

#maychange[The image the card holds, and the commands that read it, are being redesigned with
  the card's tapes and snapshots.]

#exercises(
  [Write a program that resets the Spectrum into CONFIG with the card's RESET command.],
  [Turn the Kempston joystick off from machine code, then back on.],
  [Use 2435h to print which RAM bank a 128K program has paged in at C000h.],
)
