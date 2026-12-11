#import "../lib.typ": *
= Banks and the Tail

A 2K bank holds a screen and a few transactions. A program that wants more --- CONFIG has seven banks, Battleship ten --- switches banks, and on this cartridge that is a store: `$1D80` plus the bank number, and the switch is complete before the console's next fetch. What makes it usable is the fixed tail, the 220 bytes at `$1F20`--`$1FFB` that every bank sees at the same address.

#sect[A switch is a jump]

A bank switch replaces every byte of `$1000`--`$17FF`. The instruction after the store is fetched from the new bank, so the store must be made from somewhere that does not change: the tail. Battleship's trampoline is the whole of it, and its stack reset is not decoration:

#excerpt-at("bscore.inc: the trampoline", "listings/battleship/src/bscore.inc", "; BSGOTO -- select bank A", to: "; The shared transport.", size: 6.6pt)

Nothing returns through a bank switch, and Battleship takes its switches from inside the per-frame hook, which the display loop reached with a `JSR`. Two bytes leaked per poll, a poll every ninety frames, and after thirty-five of them the stack had grown down out of its region and was overwriting the program's cells. The trampoline resets the stack on every switch, and because it is fetched from the fixed tail, the reset still executes after the bank has already changed. `KGO`, three bytes in, is the same switch without the reset: the way into the 36-column kernel's banks, where S has already been set for the kernel (Section 6).

"Where to carry on" is therefore data: Battleship keeps an entry code in a zero-page cell, and every bank's entry point dispatches on it.

#sect[The cold stub]

The RESET vector points at the tail, never into a bank, because a restart can find any bank mapped (Section 3). The stub is deliberately tiny --- the arming pair, because banking is a control-page operation and the control page decodes nothing until the pair has arrived, then bank 0 --- and it forces a cold entry:

#excerpt-at("bscore.inc: the cold stub", "listings/battleship/src/bscore.inc", "BSCOLD: sei", to: "        ORG     $1FFC", size: 6.6pt)

The console does not clear RAM on a restart. A restart taken at Battleship's keyboard once came back into the lobby's warm path, which redrew a table list out of a reply window that was holding a game. The stub also starts the frame engine's timer running out, so that the first `FNFCHK` begins a frame whatever state the RIOT came up in.

#sect[Every bank carries its own library]

There is no shared code region but the tail. The high 2K is the mailbox in its entirety, so each bank includes its own copy of the transport and the display, several hundred bytes --- which is what F8 games have always done. Battleship puts the routines every bank calls in the tail (the transport, the text primitives and the frame engine, all but eight of its 220 bytes) and generates the equates for them from the tail's own listing, so that no hand-kept list can go stale; the rest is per bank, behind feature flags so that a bank carries only what it calls. A byte added to a shared include costs a byte in every bank that includes it.

#sect[Building a banked image]

The image is N banks of 2K then the fixed half, and N is 1, 3, 5, 7, 15 or 31, so that the size is one every emulator will load; Battleship pads its ten banks to fifteen, a 32K image, with stubs that go back to bank 0. Each bank is assembled at `$1000`--`$17FF` and the tail at `$1800`--`$1FFF`, and the parts are concatenated in order. The firmware's `testrom` `build.sh` has a `build_banked` that does exactly this, and Battleship's has two checks it grew the hard way:

#caution[`p2bin` emits its whole address range whatever was assembled, so an over-long bank is truncated in silence: the image builds, the size is right, the static check passes, and the instructions past `$17FF` are simply gone. The assembler's listing is the only thing that knows, and Battleship's `checkbanks.py` asks it, and also fails a bank that runs into `$17FD`, where the 36-column kernel hands the frame back. Its `mktail.py` likewise fails a tail that runs past `$1FFB` into the vectors.]

Then the claim is stamped and `checkrom.py` scans every bank, because every bank is entered at `$1000` and every bank is code. Section 21 has Battleship's bank map and budget.

#sect[Banks under the 36-column kernel]

While the 36-column kernel is on, the cartridge answers bank numbers `$10` to `$1D` with the kernel's code, and `$0F` with "the console's last bank". A program's own banks with those numbers can't be reached, so a client that uses the kernel keeps its code in banks 0 to 14 (a 32K image), or in a 64K image skips to `$1E` and up. Every bank the program enters the kernel from needs its `JMP` at `$17FD`, and the tail needs `KGO`.

#sect[batari Basic]

A batari Basic client is one bank, and this section is why. Its own `bank` statements assume 4K banks with trampolines and vectors at the top of each, which in a client is the mailbox. A batari Basic program that outgrows 2K turns the arrangement round and becomes a hybrid: batari Basic's own F6 or F4 game, with the mailbox in its last bank (Section 15). And most of what a 2K program cannot hold, it does not have to: the cartridge holds the strings and composes the screen, and the adapter does the network.
