// E. THE FLOPPY INTERFACE
#import "lib.typ": *

#section("E", "The floppy interface")

#sub[Introduction]

The card's drives A to D answer as the 610's mini-floppy interface did, down to the timing:
a 6820 PIA at \$C000 to choose a drive, move the head and see the index hole, and a 6850 ACIA
at \$C010 that hands over the bytes of the track as the diskette turns under the head. The
diskettes are disk images in drive slots 1 to 4. This section shows what a program sees
there, then makes a disk of its own and times a turn.#ix("floppy interface")

#part("The PIA")

#ttable(columns: (1.0in, 0.8in, 1fr),
  [Register], [Bit], [Means],
  [\$C000 port A], [0], [drive A or C not ready (0 = ready)],
  [], [1], [not at track 0 (0 = at track 0)],
  [], [4], [drive B or D not ready],
  [], [5], [the diskette can be written (1 = yes)],
  [], [6], [an output: 1 chooses drive A or C, 0 drive B or D],
  [], [7], [the index hole: 0 while it passes],
  [\$C002 port B], [0], [1 read, 0 write],
  [], [2], [the step direction: 1 toward track 0, 0 away],
  [], [3], [step: one track each time it goes from 1 to 0],
  [], [5], [1 chooses the A/B pair, 0 the C/D pair],
  [], [7], [the head: 0 loaded, 1 lifted])
#ix("PIA")

\$C001 and \$C003 are the PIA's control registers; bit 2 of each chooses between a port's
data and its direction register, as on any 6820. The card's PIA clears at every reset.

#part("The ACIA and the track")

The ACIA at \$C010 (status) and \$C011 (data) delivers the track one byte at a time: start
bit, eight data bits, even parity and a stop bit, 88 microseconds a byte, 125,000 bits a
second. A turn takes 200 milliseconds: the index hole, then the track's bytes, 2208 of them
before the hole comes round again.#ix("ACIA")

A .65D disk image holds each track's bytes as the ACIA reads them from the index, 2304 to a
track, with no gaps and no timing: the card adds those as it plays the track. An image may
have 1 to 80 tracks; CONFIG's new disks have 40. OS-65D's own format sits on top, sectors
marked by a \$76.#ix(".65D")

Two things the card does that a diskette did not:

- *The index waits for the track.* When the head moves, the FujiNet fetches the new track, from
  the microSD card or across the network. Until it is in the card, the index hole doesn't
  come. The ROM and OS-65D wait for the hole anyway, so a slow fetch only lengthens a wait.
- *A rewritten sector lands on itself.* On a diskette, a sector written back lands where the
  head is when the write starts. A .65D packs its sectors with no gaps, so the card puts a
  rewritten sector where the sector it replaces is, and a new one where the head is.

#part("A disk of your own")

The ROM's #key("D") turns drive A, waits for the index hole, and reads track 0: two bytes
of address (high byte first), a count of 256-byte pages, then the pages, which it puts at
that address and runs. A track holds 2304 bytes, so a program of eight pages fits in track 0
alone, and a one-track disk image is a whole disk.#ix("boot track")

#program("Program 11: BOOTDISK", "asm/bootdisk.s", size: 8.6pt)

#program("MKBOOT.PY: the three bytes, and the track", "asm/mkboot.py", size: 8.4pt)

#scr("a-bootdisk", "A whole disk of one track", width: 3.0in)

BOOTDISK lifts the head first (port B bit 7), since the ROM leaves it loaded. A longer
program needs a loader in track 0 that reads the tracks after it: the card's own
#tt("boot.s"), in the firmware's #tt("pico/osic1p/client"), is the one the other programs in
this Manual use. Both disks are in OSI/MANUAL/ on APPS.IRATA.ONLINE: BOOTDISK.65D and
INDEX.65D.

#part("Timing a turn")

#program("Program 12: INDEX", "asm/index.s", size: 8.6pt)

#scr("a-index", "Four turns of drive A", width: 3.0in)

INDEX loads the head on drive A, then times four turns from one index hole to the next with
the pipe's TICK, a millisecond clock eight bits wide: enough, since a turn is 200 of them. A
real drive turned at 300 a minute; so does the card.#ix("TICK")
