#import "../lib.typ": *
= Hybrid Cartridges

A FujiNet client gives the cartridge its whole high half, in every bank, and works in 2K pieces. That suits a program written for FujiNet from the start. It doesn't suit a game that already exists, or one written the way most big 2600 games were: F6 or F4 bank switching, four or eight banks of 4K, each a complete address space with its own copy of whatever code must be everywhere. A _hybrid_ is such a game with one change. Its last bank keeps the mailbox in its high half, and everything else is the game's, as on any F6 or F4 cartridge.

The cartridge runs four of them, with and without a Super Chip:

#tbl((auto, auto, auto, 1fr),
  th[Board], th[Size], th[Hotspots], th[Super Chip],
  [`F6FN`], [16K, four banks], [`$1FF6`--`$1FF9`], [no],
  [`F6SCFN`], [16K, four banks], [`$1FF6`--`$1FF9`], [128 bytes: write `$1000`--`$107F`, read `$1080`--`$10FF`],
  [`F4FN`], [32K, eight banks], [`$1FF4`--`$1FFB`], [no],
  [`F4SCFN`], [32K, eight banks], [`$1FF4`--`$1FFB`], [as above])

#sect[The tag]

A hybrid says so with six bytes at `$1F10` of its last bank: the claim, `FUJI`, then the board, `F6` in a 16K image or `F4` in a 32K one. In the file that is offset `$3F10` or `$7F10`. The adapter reads the tag before it looks for any other board's signature, since a hybrid's own code may carry one, and names the game `F6FN` or `F4FN`; if the game also passes the Super Chip test, `F6SCFN` or `F4SCFN`.

The Super Chip test is the one MAME and Stella use: every 4K bank opens with the same 256 bytes as the first, the window a Super Chip game can't use for code, and the first bank's reset vector points past them. A tag on an image of the wrong size isn't a hybrid; the cartridge refuses it, as a board it can't run (Section 12).

#important[The claim and the tag are why a client never puts `F6` or `F4` at `$1F14`. A 16K or 32K client with those bytes there is taken for a hybrid, and its fixed half for the last bank of a game.]

#sect[The last bank]

#fig(memmap((
  (0x1000, 0x17FF, [THE GAME'S CODE, 2K], lime, [and the Super Chip's 256 bytes at `$1000`, if it has one]),
  (0x1800, 0x1AFF, [TEXT PLANES], cyan, [as in a client: composed by the cartridge]),
  (0x1B00, 0x1CFF, [REPLY WINDOW], orange, [as in a client]),
  (0x1D00, 0x1EFF, [CONTROL AND TX], red, [never driven; ANY access here is a store]),
  (0x1F00, 0x1F1F, [STATUS, CLAIM, TAG], magenta, [the status cells; `FUJI` and the board at `$1F10`]),
  (0x1F20, 0x1FFF, [THE GAME'S TAIL], lime, [cold stub, trampolines, hotspots, vectors]),
), minh: 18pt, scale: 0.026pt), caption: [A hybrid's last bank. Every other bank is 4K of the game's own.])

- *The mailbox is only in the last bank.* With any other bank mapped, `$1800`--`$1FFF` is that bank's ROM, and the cartridge ignores stores to its `$1D00`--`$1EFF`. Every instruction that touches the mailbox, and every byte of data it streams out of ROM, has to run from the last bank. TEXTGEN and BLITGEN can only be read there too.
- *The hotspots work from every bank,* for reads and stores alike. A hotspot read returns the old bank's byte; the next fetch comes from the new bank, at the next address. So code that switches banks and carries on must be the same in both banks, at the same address: in practice, in the tail.
- *A Super Chip's RAM is in every bank,* the last included, so a Super Chip hybrid's last bank starts its code at `$1100`.
- *The game must open the gate.* A boot disarms it, and nothing else opens it. The first thing the game does in the last bank is `FNARM`.
- *It starts in bank 0.* After the swap, the first bank is mapped and the reset vector is taken from there. Turning the console off brings CONFIG back, as for any game.
- *What a hybrid can't do:* select banks through the control page (the hotspots do that), swap or boot another image (the cartridge refuses the push with STOREBUSY), or turn on the 36-column kernel. Rows and blits into the planes work as in a client, and the planes kernel shows them, from the last bank.

#sect[What the static check wants]

`checkrom.py` knows a hybrid by its tag and holds it to different rules from a client:

- The image is 16K for `F6`, 32K for `F4`.
- Every bank's reset vector is the same address, in the tail, `$1F20`--`$1FFB`, and the sixteen bytes there are the same in every bank. A reset, or a runaway `BRK`, can happen with any bank mapped.
- The last bank's `$1800`--`$1F0F` is one fill byte. Whatever the image keeps there is never seen, and code there would be a mistake.
- The last bank's code, `$1000`--`$17FF` and the tail, is scanned for the mailbox bans of Section 3. The other banks can't reach the mailbox, so they aren't.

#sect[In assembly]

`fujihyb.asm` is the firmware's own test client for these boards, copied into the handbook unchanged; `listings/asm/build.sh` builds it four ways, and the four ROMs are byte for byte the firmware's. It is assembled once per bank, with `BANK`, `NBANKS` and `SC` set on the command line, so the same source is every bank. Bank 0 holds a subroutine that counts its visits and, with a Super Chip, writes the count into the Super Chip's RAM. The last bank is Section 10's first-contact program, plus two rows that show the count and whether the last bank read the right value back from the Super Chip. The build stamps the tag into the last bank after assembling.

The tail is where the banks meet, and it is the same in every bank:

#excerpt-at("fujihyb.asm: the tail every bank shares", "listings/asm/fujihyb.asm", "; ---------------- every bank: the tail", to: "        END")

`COLD` is the cold stub: whatever bank a reset finds, it selects the last bank by reading its hotspot, and the next fetch, `JMP START`, comes from there. `VISIT0` is a call into bank 0 and back: the first `LDA` maps bank 0 under the `JSR` that follows, and the second `LDA` maps the last bank back under the `RTS`.

#shot("hyb-f6sc", caption: [`fujihyb-f6sc.bin`: the adapter's settings through the last bank's mailbox, bank 0's visit count, and the Super Chip's "OK".])

#note[The test client's frame is a steady 266 lines. Its visit runs once a frame in `APPVBL`, inside a timer span longer than the visit, which ends mid-line, on top of the library's 263 (Section 5). A test wants steady more than it wants 262; a game would budget the visit into its own blanking.]

#sect[In batari Basic]

batari Basic builds F6 and F4 games itself, with `set romsize 16k` or `32k`. Its banks are numbered from 1, so its last bank, bank 4 of four or bank 8 of eight, is the hybrid's. batari Basic keeps its kernel and runtime in the last bank, and puts its bank-switch code in every bank at the same address, just below the hotspots. Both suit a hybrid. `hybrid.bas` is a 16K one:

#excerpt-at("hybrid.bas: the game in bank 1", "listings/bas/hybrid.bas", " gosub fnhello bank4", to: " bank 2")

#excerpt-at("hybrid.bas: the FujiNet work in bank 4", "listings/bas/hybrid.bas", " inline fujitext.asm", skip: -1, to: "fnhex")

Four rules make it work:

- *Every mailbox statement, and its data, is in the last bank.* The program calls it from bank 1 with `gosub` … `bank4`, and it comes back with `return otherbank`. A `data` table used by that code must be in the same bank, because batari Basic addresses it with the bank's own origin.
- *The minikernel goes in with `inline`, inside the last bank.* batari Basic places a file named by `include` in bank 1, whatever bank the statement is in, and the kernel would call into the wrong bank.
- *The last bank's code must end below `$F800`,* batari Basic's address for `$1800`. The rest of that bank is the mailbox's, except the score digits and the bank-switch code at the top. batari Basic's "bytes of ROM space left" for the last bank counts the mailbox's half as free; this program's last bank ends at `$F63A`, 453 bytes short of the line.
- *`build.sh` sees the size and finishes the image as a hybrid.* `tools/bbfix.py --hybrid` stamps the tag, and points every bank's RESET and BRK vectors at batari Basic's bank-switch code. batari Basic writes that address with each bank's own high bits, `$9FD4`, `$BFD4` and so on, and the last bank's at `start` itself; on the 6507's thirteen address lines the first three are all `$1FD4`, and the static check wants one number. That code selects the last bank and runs `start`, from whatever bank a reset finds.

#shot("bas-hybrid", caption: [`hybrid.bas`: playfield and score from batari Basic's kernel, text from the last bank's mailbox, and the count of visits from bank 1.])

The 16K program holds 262 lines on every frame in Stella, booted from CONFIG as well as loaded straight from a file, and so does the same program built as a 32K F4 hybrid. `fujihyb-f6sc.bin` boots from CONFIG the same way. batari Basic's Super Chip builds, `16kSC` and `32kSC`, weren't tried.
