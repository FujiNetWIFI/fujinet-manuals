#import "../lib.typ": *
= Directories, Mount and Boot

The FujiNet's other reason to exist: a cartridge that can be any cartridge. The adapter mounts hosts --- an SD card, a TNFS server across the room or across the world --- lists their directories, and streams an image to the cartridge, which stages it and, on the program's signal, becomes it.

#sect[Hosts and directories]

A host slot is one of eight configured hosts; `READ_HOST_SLOTS` answers all eight names, 32 bytes each, and `MOUNT_HOST` with a slot number connects one; `UNMOUNT_HOST` lets it go. Host slot 0 is the SD card, on the cartridge and in FujiNet Go alike. Then:

#tbl((auto, auto, 1fr),
  th[Command], th[Params], th[Payload and reply],
  [OPEN_DIRECTORY `$F7`], [host slot], [256 bytes: the path, a NUL, an optional filter such as `*.BIN`, the rest NUL],
  [READ_DIR_ENTRY `$F6`], [maxlen, flags], [reply: one entry, NUL-terminated; a trailing `/` marks a directory; two `$7F` bytes mean the end],
  [SET_DIRECTORY_POSITION `$E4`], [one two-byte index], [seek; `GET_DIRECTORY_POSITION` `$E5` tells],
  [CLOSE_DIRECTORY `$F5`], [---], [---])

#caution[Ask for a `maxlen` of 30, not 31: at exactly 31 the firmware prepends icon bytes to the name. And stop at the two `$7F` bytes: past the end an SD host on the adapter's PC build (FujiNet Go's) answers `..` over and over, and every later seek is refused for the rest of the session.]

`fujidir.asm` is the firmware's test browser: it mounts host 0, opens `/`, reads an entry per row into the screen, and moves a cursor with the joystick. No name is ever held in RAM. The cursor is an index; moving it re-reads the listing --- instant in emulation, about a second a step on hardware, which is why CONFIG caches a page in the cartridge instead.

#excerpt-at("fujidir.asm: OPEN_DIRECTORY, and the 256-byte payload", "listings/asm/fujidir.asm", "ODIR:   lda", to: "; ---")

#excerpt-at("fujidir.asm: an entry per row", "listings/asm/fujidir.asm", "DRLOOP: stx", to: "DREND:")

#shot("asm-dir", caption: [`fujidir.asm` listing the SD card. The `>` is the cursor; there is no inverse video.])

`dir.bas` is the same browser in BASIC, and it keeps its working directory in the cartridge: path buffer 0 is set to `/` once, and the cartridge emits it, padded, into every OPEN_DIRECTORY with one store:

#excerpt-at("dir.bas: the path buffer, and the listing", "listings/bas/dir.bas", " rem the working directory", to: " FNH_TROW = 9")

#excerpt-at("dir.bas: OPEN_DIRECTORY and READ_DIR_ENTRY", "listings/bas/dir.bas", "draw", to: "show")

#shot("bas-dir", caption: [`dir.bas`. Twelve rows of listing under a one-line playfield, with the score kernel removed to pay for them.])

#sect[Mounting and booting]

Booting is three commands and a swap. `SET_DEVICE_FULLPATH` names the file for a device slot --- three one-byte parameters, device slot, host slot and mode, then the path as exactly 256 bytes. `MOUNT_IMAGE` mounts it --- device slot and mode --- and this is the command that takes real time: while its reply is outstanding, the adapter streams the image back to the cartridge over the same USB link, addressed to a device of its own (`$FF`, the "DBC" device) in NET_OPEN, NET_WRITE and NET_CLOSE frames the cartridge acknowledges itself, and the cartridge stages it in a second buffer, up to 64K. The adapter takes `.bin` and `.a26` files, works out the game's board from its size and contents, and sends the board's name ahead of the image (the boards are listed below).

The program watches two cells. BOOT_STATE at `$1F06` goes 1 while the image is arriving, 2 when it is staged, `$80` if it failed, with a reason in BOOT_ERR; BOOT_PCT at `$1F07` counts 0 to 100 for a progress bar. Then:

#steps(
  [Commit `$B5` to the BOOTLOCK register (`$11`). This arms the swap, and only once an image is staged. The cartridge applies it on its other core, a little after the store, and a swap that comes before it is ignored: the stub then runs on through the old image's vector and the program starts over. No cell shows the arming, so leave a gap. The library's stub copy, half a millisecond, is enough; CONFIG plays a sound cue first.],
  [Copy the swap stub into zero-page RAM and jump to it. The swap replaces every byte of the window, including the code that triggered it.],
  [The stub silences the sprites, the sound and the playfield; sets the RIOT ports back to inputs; blanks the screen; stores to `$1DFE`. The cartridge flips the window to the staged image between that store and the next fetch, which is safe because the next fetch is in RAM.],
  [The stub sets the stack pointer and jumps through `($1FFC)`: the new image's own reset vector, exactly what the 6507 fetches at power-on.])

#important[The cartridge's bus core swaps the top page of the window, the bank and the board in seven console cycles, the time from the `$1DFE` store to the `JMP` fetching its vector. A stub must give it those seven cycles, and touch nothing at `$1000` and up between the store and the vector fetch. The rest of the window follows a few microseconds later, before anything can fetch it.]

#caution[Three stores in the stub are easy to leave out and each breaks a different thing: `AUDV0` and `AUDV1`, or a tone screams until the booted game's cold start; and `SWACNT` and `SWBCNT` back to zero, because almost no game writes them and a client that left the RIOT ports as outputs would brick every game booted after it. The library's `FNSWAP` has all three.]

#excerpt-at("fujiboot.asm: MOUNT_IMAGE, the wait, and the swap", "listings/asm/fujiboot.asm", "MIMG:   lda", to: "; ---- the failure screen")

#excerpt-at("fujilib.inc: the swap stub", "listings/common/fujilib.inc", "FNSWAP: ldx", to: "; -----")

In BASIC the stub is an `asm` block, and the wait is a loop that draws frames:

#excerpt-at("boot.bas: the wait and the swap", "listings/bas/boot.bas", " rem wait for the staged image", to: "fail")

#shot("bas-boot", w: 1.6in, caption: [After `boot.bas`: the SD card's `vcsgame.bin`, booted. Stella stages and swaps so fast that no frame of `boot.bas`'s own screen survives it.])

A booted image with no claim at `$1F10` is a game, and the mailbox goes dead for it. The bench's SD card holds `vcsgame.bin`, the assembly `hello` with its claim zeroed, so it boots as a 4K game.

#sect[When the cartridge says no]

A program learns that a boot was refused in one of two ways, and must look for both:

- *At the start of the push.* An image too big for the cartridge (over 64K), or a push while the staging buffer is still busy, is refused before the adapter reads the file. MOUNT_IMAGE answers NAK, and BOOT_STATE says `$80` with BOOT_ERR 1 or 4.
- *At its end.* A game whose board the cartridge can't run is refused only once it has arrived. MOUNT_IMAGE answers ACK, and BOOT_STATE says `$80` with BOOT_ERR 3, "no mapper". An ACK is not a staged image: wait for BOOT_STATE 2.

MOUNT_IMAGE sets BOOT_STATE back to 0 before it starts. If it is still 0 when the reply comes, nothing was pushed at all: the file wasn't a cartridge image, which is what CONFIG reports as NOT A ROM.

#sect[Booting a FujiNet client]

An image with the claim is a FujiNet client, and it starts in a mailbox prepared for it. At the swap the cartridge maps bank 0, closes the gate, disarms the swap and turns the 36-column kernel off. A moment later, on its other core, it repaints the mailbox: the reply window and the status cells zeroed, MAGIC `FN`, PROTO_VER 2, ACKSEQ 0 so that the client's first SEQ, 1, is new. Until then the cells hold the image's own bytes, so a client's cold start checks MAGIC before it trusts anything, and waits a little for it rather than giving up on the first read. TEXTGEN, PATHLEN and BLITGEN keep the image's bytes until the first row, path operation or blit changes them. The path buffers come through the swap, and buffer 0 holds the path the client was booted from.

#sect[A clean start for a game]

A game booted from CONFIG finds the RAM and the TIA as a power-on would leave them, because CONFIG's own swap stub clears them after the swap, from RAM, before it jumps through the new vector. Most games set up everything they use. The Snow White prototype reads RAM it never wrote, and ran only after this. The handbook's stub, `FNSWAP`, doesn't clear; a program that boots games for players should.

#excerpt-at("CONFIG's fujilib.inc: the stub that clears", "listings/config/src/fujilib.inc", "FNSTB:", to: "FNSTE:")

#sect[The boards]

A game that arrives is served by its own bank-switching board. The adapter names the board and sends the name ahead of the image; the cartridge serves the game as that board, or refuses it. The cartridge runs every board below; Stella runs them all too.

#tbl((auto, auto, 1fr),
  th[Board], th[Image], th[How it switches],
  [`2K`, `4K`], [2K or 4K], [never; a 2K image is mirrored],
  [`CV`], [2K + 1K RAM], [never; the RAM is written at `$1400`--`$17FF` and read at `$1000`--`$13FF`],
  [`F8`, `F8SC`], [8K], [`$1FF8`--`$1FF9`; a Super Chip's 128 bytes are written at `$1000`--`$107F` and read at `$1080`--`$10FF`],
  [`F8SW`], [8K], [F8, starting in bank 1: the Snow White prototype],
  [`F6`, `F6SC`], [16K], [`$1FF6`--`$1FF9`],
  [`F4`, `F4SC`], [32K], [`$1FF4`--`$1FFB`],
  [`FA`], [12K], [`$1FF8`--`$1FFA`; 256 bytes of RAM, written at `$1000`--`$10FF`, read at `$1100`--`$11FF`],
  [`E0`], [8K in 1K slices], [`$1FE0`--`$1FF7` choose the slices at `$1000`, `$1400` and `$1800`; `$1C00` is always the last],
  [`UA`], [8K], [`$0200`--`$027F`: below A12, where the cartridge is not selected and only watches],
  [`FE`], [8K], [`$01FE` arms; the bank comes from D5 of the next access],
  [`3F`], [2K to 64K], [a store to `$003F` picks the 2K at `$1000`; `$1800` is the last 2K. It starts on the last bank],
  [`E7`], [8K, 12K or 16K], [`$1FE0`--`$1FE6` pick the ROM at `$1000`, `$1FE7` maps 1K of RAM there instead; `$1FE8`--`$1FEB` pick 256 bytes of RAM at `$1800`; 2K of RAM in all],
  [`F0`], [64K], [every access to `$1FF0` steps to the next bank; `$1FEC` reads the bank's number],
  [`DPC`], [10K], [Pitfall II: F8's hotspots, and the DPC chip's registers at `$1000`--`$107F`, with its music],
  [`AR`], [one or more 8448-byte loads, up to 64K], [the Supercharger: 6K of RAM, configured at `$1FF8`; the cartridge supplies the BIOS and the tape loads],
  [`F6FN`, `F6SCFN`, `F4FN`, `F4SCFN`], [16K or 32K], [the hybrids of Section 15])

The adapter looks at an image in the same order MAME does: a hybrid's tag first, then the signatures in the code that only certain boards' games carry, then the size. A Super Chip is detected by the rule MAME and Stella share: every 4K bank opens with the same 256 bytes, and the reset vector points past them. Stella's rule names a 12K game with E7 signatures E7.

A board name the cartridge doesn't run is refused. FV, JVP, 3E, the 32-in-1 boards and a Supercharger image of 2K or 4K come in under names, and the cartridge answers BOOT_ERR 3 rather than guess.

#note[A `.cfg` file beside the image, with the image's name, is the old way to name a board, and it still wins. Its first line starting `mapper=` gives the name, up to 23 characters, and the adapter sends it without looking at the image. It applies to that image only.]

#note[A bank-switch hotspot returns the *old* bank's byte. The access that switches still reads what was there before, and the switch applies to the next fetch. MAME's own memory system settled it, the ColecoVision found the same thing, and it is invisible until a game reads its own hotspot for data as well as for the side effect --- which several do.]
