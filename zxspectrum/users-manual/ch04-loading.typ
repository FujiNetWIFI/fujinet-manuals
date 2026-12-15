#import "lib.typ": *

#chapter(4, "Loading programs", label: <loading>)

Spectrum programs are kept in three kinds of file, and the card can load all three. You can
usually tell which kind a file is by the last letters of its name.

#ztable(columns: (24%, 18%, 1fr),
  [Kind], [Names end], [What it is],
  [Cartridge], [`.rom`], [The 16K of an Interface 2 cartridge],
  [Snapshot], [`.sna`, `.z80`], [The whole of a Spectrum's memory at one moment, ready to
    carry on],
  [Tape], [`.tap`, `.tzx`], [A cassette's recordings, block by block],
)
#ix("cartridges") #ix("snapshots") #ix("tapes")

#maychange[How tapes and snapshots reach the card is being redesigned as the card's firmware
  goes into FujiNet's own. They load as this chapter says with today's firmware; the way
  they behave may change before the card is sold.]

#sect("Cartridges")
A cartridge is the simplest. The card puts it where the Spectrum's own ROM was, exactly as
the Sinclair Interface 2 did, and the Spectrum starts it the moment it is reset. RESET starts
it again. While a cartridge runs, the card's NMI button belongs to the cartridge, as it would
on a real Interface 2, so there is no FujiNet menu: to leave it, switch the Spectrum off and
on, and CONFIG comes back.

#sect("Snapshots")
A snapshot is a picture of a running program: every byte of the Spectrum's memory, and
everything the Z80 processor was holding, at one moment. The card puts it all back and the
program carries on as if nothing had happened. Snapshots of 48K programs load on any
Spectrum with 48K or more; snapshots of 128K programs need a 128, +2, +2A, +2B or +3, and
CONFIG says so if you try one on a 48K (#figref(<need128>)).

The NMI button can make snapshots too, of whatever is running (#chref(<nmi>)).

#sect("Tapes")
#ix("LOAD")
A tape file holds the same blocks a cassette does. When slot 1 holds one, the card starts
the Spectrum and types *LOAD ""* and #ENTER for you. On a 128, +2, +2A, +2B or +3 it chooses
the Tape Loader from the opening menu instead. The Spectrum's own LOAD then asks the card
for each block rather than listening to a cassette, and gets it at once: no stripes in the
border and no waiting. "Bytes:" and "Program:" show as usual.

Many programs, games especially, have loaders of their own that don't use the ROM's LOAD at
all: fast loaders, and loaders that were meant to stop copying. For these the card plays
the tape on its EAR socket, at the speed the cassette would have gone, and the Spectrum
listens through its own EAR socket as it would to a tape recorder. This is what the EAR
lead is for (see below). You will see the stripes in the border and hear the
loading noise, and it takes as long as the cassette did. You don't have to start or stop
anything: the card notices when the Spectrum is listening and plays, and pauses when it
stops.
#ix("EAR socket") #ix("fast loaders")

If a program loads a part, plays for a while and then asks for the next part, it will find
the tape just where it left off. If you need the tape from the start again, the NMI menu's
"5 Rewind the tape" winds it back (#chref(<nmi>)), and RESET does the same and loads from
the start.

#sect("The EAR lead") <setup-ear>
#ix("EAR lead")
The EAR lead goes from the card's EAR socket to the Spectrum's EAR socket, not MIC. The
card's signal is at a fixed level made for the Spectrum's EAR input, so there is no volume
to set. If a program's own loader shows stripes but nothing loads, check that the lead is
in EAR at both ends and pushed fully home.

#sect("Saving")
#ix("SAVE")
SAVE goes to the Spectrum's MIC socket as it always did, so you can still save on to a
real cassette. To save on to the FujiNet instead, use the *%tapeout* statement first
(#chref(<basic>)): then each SAVE writes its blocks into a tape file on the SD card or a
server, and LOAD can read them back from there.
