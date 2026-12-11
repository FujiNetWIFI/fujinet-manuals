#import "../lib.typ": *
= Trouble Shooting Checklist

#sect[Building]

#symrem(
  ([`checkdefs` fails before anything assembles], [An equate in `fujinet.inc` no longer matches `fuji_mailbox.h`. Fix the equate; never the check.]),
  ([`checkrom`: an RMW or indirect store on the control pages], [Find the `INC`, `DEC`, shift or `STA (zp),Y` and replace it with a plain store. In BASIC, an arithmetic assignment to a mailbox name is the usual cause.]),
  ([`checkrom`: image size], [The image must be (N+1) × 2048, and 4K, 8K, 12K, 16K, 32K or 64K. Pad the bank count.]),
  ([`checkrom`: a hybrid's reset vectors differ, or its cold stub isn't the same everywhere], [Every bank's RESET vector must be the same address in the tail, with the same sixteen bytes there. batari Basic's hybrid build fixes the vectors itself (Section 15).]),
  ([`checkrom`: the last bank has code in `$1800`--`$1F0F`], [A hybrid's last bank ran into the mailbox's half. Move code out of the last bank; in batari Basic, end the last bank below `$F800`.]),
  ([`checkrom`: a false `STA (zp),Y` in a data table or after a `CPX`/`CPY` of zero page], [The linear scan read data, or a compare's operand, as an opcode. Pass the table as `--data`, or write the compare another way.]),
  ([Every `JSR` into the library lands at `$0000`--`$01FF`], [`fujilib.inc` was included before the `ORG`. Equates first, code inside the `ORG`.]),
  ([A bank assembles, the image is the right size, and code past `$17FF` is simply gone], [`p2bin` truncates in silence. Check the bank's extent in the assembler's listing, as Battleship's `checkbanks.py` does.]),
  ([batari Basic: "Origin Reverse-indexed"], [The program is over 2K. Trim with `default.inc`, `const noscore = 1`, or less BASIC.]),
  ([batari Basic: "EQU: Value mismatch"], [A `dim` or `const` redefines a name the kernel or the headers already own --- a single-letter variable, or an equate with a different value.]),
  ([batari Basic: an unresolved symbol at link time], [A name used in BASIC exists in no header. Check the spelling against `fujinet.h` and `fujibas.h`.]))

#sect[The mailbox]

#symrem(
  ([Magic `F`, `N` not at `$1F09`], [No cartridge, or an emulator without the FujiNet cartridge. Just after a boot the cartridge has yet to repaint: poll a little before giving up.]),
  ([FLAGS bit 1 clear: the claim was not honoured], [`FUJI` is not at file offset (size − 2048) + `$710`. The build stamps it; a hand-built image must too.]),
  ([The program runs, draws, and no transaction ever completes], [The gate is closed: `$B5` to `$1DFC` then `$4A` to `$1DFD` before anything else. Or the control page is one page off --- see `checkdefs`.]),
  ([ERR = 2, timeout, on every transaction], [In BASIC: a value used without a `const`, so the device or command went out as a load from memory. In assembly: a parameter count that does not match the parameters written.]),
  ([ERR = 2 and then ERR = 1, no link, after one command; or FujiNet Go stops], [A FUJI command, or an N: file operation, was sent short of a parameter, and the adapter stopped. Send every parameter the card lists.]),
  ([ERR = 1, no link], [The USB link to the adapter is down. The cartridge waits three seconds for the link before its first transaction after the adapter restarts.]),
  ([REPLY_CMD = `$15`, a NAK, with ERR = 0], [The adapter refused the command: wrong parameter shape, a short 256-byte payload, a command this build does not dispatch, an unmounted host. The transport is fine.]),
  ([The first transaction after a restart is ignored], [The program derived SEQ from a counter in RAM and collided with a sequence already answered. Use ACKSEQ + 1.]),
  ([The RESET switch does nothing], [It is a switch: bit 0 of `SWCHB`. The program decides what it means, and has to read it.]),
  ([The reply changes under the program], [Something launched a transaction or selected a slice. Read what you need before the next commit.]))

#sect[The display]

#symrem(
  ([Text, but the wrong characters in the wrong columns], [The positioning constants were changed. Restore `RNOP` 16, `R3` 1, `HM0` 15, `HM1` 0 and decode the raster to be sure.]),
  ([The last text line repeats down the blank lines], [The blank at the end of the kernel toggled `VDELP` instead of writing `GRP0`, `GRP1`, `GRP0`.]),
  ([A row shows part of the previous row's text], [The next row was composed before the render landed. Wait for TEXTGEN to change.]),
  ([One character of a row is stale after a blit], [Two blits in a row without waiting for BLITGEN.]),
  ([The picture rolls, in BASIC], [The frame is not 262 lines. Count it on the bench (`Q3`); fewer text rows, `pfrowheight` of 6, `noscore`, or a row per frame.]),
  ([The picture rolls once on a screen change], [More than a frame's worth of composing between two frames. Spread it, or accept it.]),
  ([`5` and `S`, `0` and `O` look alike in a test], [They are alike at 3 × 5 in most fonts; this one draws them apart. Compare rendered forms in harnesses, not decoded text.]))

#sect[The 36-column kernel]

#symrem(
  ([The first frame crashes into nothing], [The kernel's code wasn't there yet: wait for BLITGEN after turning it on. Or the firmware predates the kernel.]),
  ([A stray dot beside the first character], [The stack started on `ENAM0`. Start every frame on `ENAM1`.]),
  ([A row's text is invisible], [Its colour is the background's. TEND's attribute 0 keeps the old colour; black is `$01`.]),
  ([The bar is on the wrong row, or none], [The bar is the lowest row, from row 2 down, with `>` in column 0. A stray `>` lower down takes it.]),
  ([Columns 0 and 1 look wrong in MAME], [MAME misdraws them. Look in Stella.]),
  ([Blank frames, in bursts], [Work ran past the mark. Split it into steps that fit, and call `FNFCHK` inside long loops.]),
  ([A frame runs 213 lines long with no `VSYNC`], [`INTIM` was read after the timer passed zero. Test `TIMINT` first.]),
  ([A bank jump lands in the kernel], [A program's banks `$0F`--`$1D` can't be reached while the kernel is on.]))

#sect[Hybrids]

#symrem(
  ([The game runs as a plain F6 or F4 game, with no mailbox], [The tag isn't at `$1F10` of the last bank, or the image is the wrong size for it.]),
  ([Every store to the mailbox is ignored], [It ran from a bank other than the last, or the gate was never opened: the game must `FNARM`.]),
  ([A boot or a 36-column screen is refused], [A hybrid can't do either.]),
  ([batari Basic's text rows are garbage], [The minikernel went in with `include`, into bank 1. Use `inline` in the last bank.]))

#sect[The network]

#symrem(
  ([OPEN succeeds, STATUS says nothing is waiting], [The fetch is deferred to the first STATUS; take another reading. If the device status is not 1, the URL failed --- that is where an HTTP error shows.]),
  ([The first half of the page, then garbage], [STATUS was read once. Read until two readings agree.]),
  ([A URL from a path buffer fails], [It was emitted padded. Use the raw emit for a URL; padding lands inside the query.]),
  ([The screen goes blank after a READ], [CLOSE was sent after the READ. Close at the start of the next request.]),
  ([A count compare goes wrong past 127], [A signed branch. Compare through the carry.]))

#sect[Booting]

#symrem(
  ([MOUNT_IMAGE answers NAK, BOOT_ERR = 1 or 4], [The image is larger than 64K, or the staging buffer was still busy (a hybrid can't boot anything).]),
  ([MOUNT_IMAGE answers ACK, but BOOT_STATE is `$80` and BOOT_ERR = 3], [The cartridge doesn't run the game's board. Section 12 lists the ones it refuses.]),
  ([BOOT_STATE is still 0 after MOUNT_IMAGE], [Nothing was pushed: the file isn't a cartridge image.]),
  ([BOOT_STATE stays at 1], [The push is in progress; MOUNT_IMAGE has sixty seconds. A very slow host is a slow host.]),
  ([The swap does nothing, and the program starts over], [BOOTLOCK was not committed, or was committed before BOOT_STATE was 2, or the swap came before the cartridge had applied it. Leave a gap after BOOTLOCK.]),
  ([The booted game screams], [The stub did not silence `AUDV0` and `AUDV1`.]),
  ([The booted game cannot read its joystick], [The stub left `SWACNT` and `SWBCNT` as outputs.]),
  ([A game runs the wrong banks], [The adapter named the wrong board. Put a `.cfg` beside it with `mapper=` and the board's name.]),
  ([A game booted from CONFIG works, booted by your program it doesn't], [It reads RAM it never wrote. Clear the RAM and the TIA after the swap, as CONFIG's stub does.]),
  ([The mailbox is dead after the boot], [As it should be: the booted image has no claim.]))

#sect[The Stella bench]

#symrem(
  ([`vcsprobe` won't link], [Build the desktop tree with `-DFRONTEND=none`, and point `DESK` at it.]),
  ([No transaction answers on the bench], [`RUNTIME` doesn't point at a desktop release's `usr/`, or the SD card wasn't made: `emu/stella/sd.sh`.]),
  ([A 36-column screen is half its glyphs], [One frame was captured. The kernel draws half of each character a frame: capture two, with `V`, and merge them.]),
  ([The server says "starting in 2" forever], [The run isn't real time. The server's clocks are wall clock.]))
