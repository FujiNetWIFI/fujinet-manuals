# FujiNet Programming Guide for the Atari 2600

The FujiNet programming manual for the Atari 2600 (Video Computer System), **second edition, December 2026**. It covers the cartridge window and the mailbox, the two text displays (twelve and thirty-six columns), living in 128 bytes of RAM, the 6502 library and batari Basic on the same mailbox, programs in both languages, hybrid cartridges, the playfield tables, the command reference, and walkthroughs of Battleship and CONFIG. This is the wiki condensation; the full illustrated edition is the PDF in `atari-2600/programmers-handbook/` of the manuals repository, styled after the 1977 *Video Computer System Owner's Manual*.

See also the [FujiNet-Network-Protocol-Handbook](FujiNet-Network-Protocol-Handbook) for everything the `N:` device can say once you can reach it.

## Contents

- [Your FujiNet cartridge](#your-fujinet-cartridge)
- [Changes in this edition](#changes-in-this-edition)
- [Installing the tools](#installing-the-tools)
- [The cartridge window](#the-cartridge-window)
- [How the mailbox works](#how-the-mailbox-works)
- [The twelve-column display](#the-twelve-column-display)
- [The 36-column kernel](#the-36-column-kernel)
- [Living in 128 bytes](#living-in-128-bytes)
- [The 6502 library](#the-6502-library)
- [batari Basic on the mailbox](#batari-basic-on-the-mailbox)
- [The programs](#the-programs)
- [Directories, mount and boot](#directories-mount-and-boot)
- [Keys, clock, utilities and the Lobby](#keys-clock-utilities-and-the-lobby)
- [Banks and the tail](#banks-and-the-tail)
- [Hybrid cartridges](#hybrid-cartridges)
- [The playfield tables](#the-playfield-tables)
- [Command reference](#command-reference)
- [Battleship](#battleship)
- [CONFIG](#config)
- [Things that cost real time](#things-that-cost-real-time)
- [Trouble shooting](#trouble-shooting)
- [Sources of truth](#sources-of-truth)

## Your FujiNet cartridge

Two computers on one board. An RP2354A at 250 MHz sits on the cartridge edge and does what a cartridge does: it answers every fetch within the 838 ns the 6507 allows and serves a 4K window. Beside it, joined by USB, an ESP32-S3 running the FujiNet firmware carries the WiFi, the SD card, the protocols and everything else a FujiNet does. The console never sees the ESP32-S3; it sees sixteen pages of cartridge memory.

The cartridge edge carries A0-A12, D0-D7, +5V and ground. **No read/write line, no clock, no reset, and the 6507 has no interrupts.** The RESET switch on the console is a bit the program reads (`SWCHB` bit 0); it restarts nothing. Turning the console off is what the cartridge notices (it watches +5V): it starts over and serves CONFIG at the next power-on.

What you need: a FujiNet cartridge flashed from `fujinet-FUJIVERSAL-ATARI2600-<version>.zip` (both firmwares; the ESP32-S3 flashes the RP2354A itself), or FujiNet Go 2600 0.14.0 or later (Stella with the FujiNet cartridge built in and a FujiNet adapter in the same program). Every program here was verified in FujiNet Go 2600. Add Macroassembler AS, batari Basic and dasm.

## Changes in this edition

The first edition (September 2026) was written against the bring-up: an RP2040, a USB cable to an ESP32-S3, checked in MAME. Since then the cartridge became one board and its firmware joined the FujiNet main line. What changed for a program:

- **The 36-column kernel.** Fourteen rows of thirty-six characters, lower case, a colour per row, glyphs the program supplies. New section.
- **Hybrids.** An F6 or F4 game, with or without a Super Chip, keeps the mailbox in its last bank. New section, with programs in both languages.
- **Boards.** The cartridge now runs 3F, E7, F0, F8SW (Snow White), DPC (Pitfall II) and Supercharger games beside the boards it ran before. The adapter names a game's board; the cartridge refuses one it can't run.
- **The swap.** Booting swaps the image in seven console cycles. A booted FujiNet client finds a freshly painted mailbox; a game booted from CONFIG finds the RAM and TIA cleared, as at power-on.
- **Commands.** The adapter's command set was rebuilt. `RANDOM_NUMBER` and `UNMOUNT_HOST` are new; a command sent with too few parameters now restarts the adapter; several network commands answer differently.
- **The bench.** Everything was rechecked in Stella in FujiNet Go 2600. MAME no longer judges a program.
- **Corrections.** `$1F14` was a header the cartridge never read; it is now the hybrid board tag, and a client leaves it alone. batari Basic's build vouched for every indirect store, the program's own included; it now vouches only for batari Basic's. Battleship and CONFIG moved to the 36-column kernel; the first edition's board kernel is kept as the playfield-tables example.

## Installing the tools

Nothing here needs a real cartridge. FujiNet Go 2600 runs Stella with a FujiNet cartridge model built from the cartridge firmware's own sources, and a FujiNet adapter in the same process. One exception, flagged where it matters: emulation answers inside the store, the cartridge a little later.

- **Macroassembler AS** (`asl`, `p2bin`): `asl -q -L -i ../common netget.asm`, then `p2bin netget.p build/netget.bin -r '$1000-$1FFF' -l 0`. `listings/asm/build.sh` runs the equate check, assembler, image, claim and static check; it finds the cartridge tools in `$FUJI_FIRMWARE`.
- **batari Basic** and **dasm** (any 2.20 from `github.com/dasm-assembler/dasm`). `export bB=$HOME/Workspace/batari-Basic`; `listings/bas/build.sh prog` prepends the constants, compiles, finishes the image (a client's fixed half or a hybrid's tag) and runs the static check.
- **FujiNet Go 2600** (Linux, macOS, Windows): *Open Cartridge...* runs a program from disk as if booted from the SD card; *Import Cartridge to SD...* copies it to the adapter's SD so CONFIG lists it; **Escape** reboots to CONFIG; **F12** opens the debugger (FujiNet tab shows every packet, BASIC tab steps by source line, Prompt tab runs Stella commands). With no cartridge loaded it boots CONFIG.
- **The bench**: `emu/stella/` has `vcsprobe`, which links the desktop's session and Stella core and follows a script (joystick, switches, waits, frame captures, frame lengths, status cells).

```
DESK=~/src/fujinet-go-atari2600-desktop emu/stella/build.sh   # desktop built with -DFRONTEND=none
emu/stella/sd.sh                                               # the bench's SD card
RUNTIME=.../fujinet-go-atari2600-0.14.0/usr \
  emu/stella/run.sh out/hello listings/asm/build/hello.bin w2000 Q3 vhello T
```

`run.sh` runs in a private network namespace with the adapter from a desktop release. `Q3` reports three seconds of frame lengths (every frame must be 262 lines: the only honest test of a kernel). `T` prints the status cells. `V` captures two frames, because the 36-column kernel draws half of each character per frame.

MAME: the firmware tree still has its MAME device (`emu/apply.sh`) and the `emu/*.lua` harnesses still build, but this edition does not use them to judge a program. MAME's TIA misdraws the first two columns of the 36-column kernel, even in its author's own ROM.

## The cartridge window

The 6507 has thirteen address lines; `$1000`-`$1FFF` selects the cartridge (`$F000` is the same place). Sixteen pages for everything:

| Address | Region |
|---|---|
| `$1000`-`$17FF` | 2K banked client code; a store to `$1D80`+bank switches (up to 31 banks in a 64K image; the operation takes numbers to `$6F`, a bank past the image reads as open bus) |
| `$1800`-`$1AFF` | six 128-byte text planes, composed by the cartridge |
| `$1B00`-`$1CFF` | the 512-byte reply window (one of two slices) |
| `$1D00`-`$1DFF` | control page, **write-only**: `$00`-`$7F` arm a register, `$80`-`$FF` one-shot operations |
| `$1E00`-`$1EFF` | TX stream, **write-only**: a store anywhere appends its data byte |
| `$1F00`-`$1F1F` | status cells |
| `$1F10`-`$1F13` | the claim `FUJI` |
| `$1F14`-`$1F15` | the board tag (`F6`/`F4`, hybrids only; a client leaves it alone) |
| `$1F20`-`$1FFB` | the client's fixed tail (220 bytes) |
| `$1FFC`, `$1FFE` | RESET and BRK vectors |

**The image** is N 2K banks then the 2K fixed half, (N+1) x 2048 bytes. The cartridge takes any such size, but the static check holds a program to sizes real games came in: N is 1, 3, 5, 7, 15 or 31 (4K, 8K, 12K, 16K, 32K, 64K). Only the top 256 bytes of the fixed half are served. In that half: `$700`-`$70F` painted by the cartridge, `$710`-`$713` the claim, `$714`-`$715` the board tag, `$717`-`$719` painted (path length, blit generation), `$720`-`$7FB` the tail, `$7FC`-`$7FF` the vectors.

**An image without `FUJI` at `$1F10` is a game, and the mailbox goes dead for the session.** The build stamps the claim at file offset (size - 2048) + `$710`. The adapter names every image's board from its size and contents, but the cartridge ignores the name for a client: the claim decides.

**Restarts.** The 6507 starts over four ways: power-on (CONFIG, everything fresh), a boot (the swap stub's `JMP ($FFFC)`), an emulator's reset (cartridge left as it was, last bank still mapped, RAM as it was), and a runaway `BRK` (vector at `$1FFE`, whatever bank is mapped). So: RESET and BRK vectors point into the fixed half at a cold stub that reselects bank 0, and the next sequence number comes from the cartridge, never from RAM.

**The static check** (`tools/checkrom.py`) fails the build on: a wrong image size; no claim; a RESET vector not in the fixed half (banked) or the window (flat); `INC/DEC/ASL/LSR/ROL/ROR` abs/abs,X reaching `$1D00`-`$1EFF`; an indirect `JMP` with a vector on a page boundary; any `STA (zp),Y` or `STA (zp,X)` (an indirect store reads the address it writes). With no interrupts it is a proof. Every bank is scanned; data that decodes as a banned instruction is skipped with `--data B:$LO-$HI`. A hybrid has different rules (below). batari Basic's own kernel has two indirect stores, aimed at RAM and the TIA; the BASIC build vouches for those two by address and holds the program to the rule.

## How the mailbox works

**Write sampling.** The cartridge declares two pages write-only, never drives them, and recovers a stored byte by watching the address settle and keeping the second-to-last data sample (the PlusROM / Superchip idiom). `STA $1E00` appends a byte.

**A read of a write port is a write.** The cartridge cannot tell them apart, so a register is never written in one store:

```
        lda     #value
        sta     FNRSEL+n        ; arm register n; the data is ignored
        sta     FNCMT           ; commit: register n = value, disarm
```

An arm carries no value; a commit with nothing armed is discarded; one stray access changes nothing.

**Registers** (arm at `$1D00`+n, commit at `$1DFF`; the same numbers on every cartridge in the family): `$00` DEVICE, `$01` CMD, `$02` NPARAM, `$05` DATA_RST (rewind TX), `$06` RXSLICE, `$10` SEQ (launch), `$11` BOOTLOCK (`$B5`), `$12`/`$13` BOOTSEL (`$B5` then `$4A`: reboot the RP2354A to its bootloader).

**The TX stream**: NPARAM x { size byte 1|2|4, value little-endian } then the raw payload, up to 320 bytes. `SET_DIRECTORY_POSITION` takes ONE parameter of TWO bytes.

**Caution: send every parameter a FUJI command (`$70`) takes.** The adapter reads parameters by position and does not check the count. A command one short stops the adapter's firmware: on the cartridge the ESP32-S3 restarts and the transaction times out with the link down; in FujiNet Go the emulator stops with it. Extra parameters are ignored. The same holds for an `N:` file operation sent with none.

**Launch**: commit SEQ = ACKSEQ + 1 (wrapping 255 to 1; 0 is reserved). Derive it from the cartridge's ACKSEQ, never a RAM counter: a restarted program would reuse an answered sequence and every transaction would be dropped in silence. The cartridge frames the request as FujiBus over USB and waits: 5 s for most commands, 60 s for MOUNT_IMAGE and COPY_FILE, 90 s for a network OPEN, STATUS, READ and CLOSE. Then it paints the reply, REPLY_CMD, ERR, RXLEN, STATUS, and **ACKSEQ last**: that single store is the whole interlock. In emulation the whole round trip happens inside the commit; on the cartridge a program that wants a picture draws frames while it polls.

**Status cells**:

| Cell | Name | Meaning |
|---|---|---|
| `$1F00` | ACKSEQ | echoes SEQ when the reply is ready |
| `$1F01` | STATUS | bit 0: USB link up (nothing sets "busy") |
| `$1F02` | ERR | 0 ok, 1 no link, 2 timeout, 3 bad frame, 4 too big |
| `$1F03` | REPLY_CMD | `$06` ACK / `$15` NAK |
| `$1F04`-`05` | RXLEN | reply length, little-endian |
| `$1F06` | BOOT_STATE | 0 idle, 1 transferring, 2 ready, `$80` failed |
| `$1F07` | BOOT_PCT | 0-100 while an image arrives |
| `$1F08` | BOOT_ERR | 1 too big, 2 truncated, 3 no mapper, 4 store busy |
| `$1F09`-`0A` | MAGIC | `F`, `N`: a cartridge is answering |
| `$1F0B` | PROTO_VER | 2 |
| `$1F0C` | SLICE_ECHO | slice number, painted last after a slice change |
| `$1F0D` | TEXTGEN | bit 7 toggles after each rendered row; wait on that bit alone |
| `$1F0E` | BANK | bank served; while the 36-column kernel draws, one of `$10`-`$1D` |
| `$1F0F` | FLAGS | bit 1: claim honoured. Bit 0 is set only by emulators: don't test it |
| `$1F10`-`13` | CLAIM | `FUJI` |
| `$1F14`-`15` | BOARD | a hybrid's `F6` or `F4` |
| `$1F17`-`18` | PATHLEN | bytes in the selected path buffer |
| `$1F19` | BLITGEN | bumped after each blit lands |

A NAK is not a transport error: ERR stays 0 and REPLY_CMD is `$15` (the library's `FNACK` returns `$EE`). A reply over 1024 bytes is truncated, not refused.

**The reply window** is repainted only by a SEQ commit or a slice select; between those it is stable, so a program streams bytes out of it (into a text row, the next request, a path buffer) with no copy through RAM. A reply to 1024 bytes is kept in two slices; RXSLICE picks one and SLICE_ECHO is polled before the bytes are trusted. Battleship's largest reply, 509 bytes, fits slice 0, which is why the window is 512.

**The arming gate**: nothing on the control page decodes until `$B5` is stored to `$1DFC` then `$4A` to `$1DFD`. Every client opens it first thing; the cold stub does too.

**THE ONE RULE**: never a read-modify-write (`INC DEC ASL LSR ROL ROR`) on the control or TX pages: three bus cycles at one address, which the cartridge cannot sample. Only `STA STX STY`. In batari Basic `FNTX = FNTX + 1` is exactly that: compute in a variable, then assign.

**The recipe** (GET_ADAPTERCONFIG_EXTENDED, `$70`/`$C4`, no parameters):

```
        jsr     FNARM           ; once
        lda     #FNDEVF
        sta     FNDEV
        lda     #FNCADPX
        sta     FNCMD
        lda     #0
        sta     FNNPR
        jsr     FNBEG           ; DEVICE, CMD, NPARAM, DATA_RST
        jsr     FNGO            ; SEQ = ACKSEQ+1, wait; A = 0 if answered
        bne     FAILED
        jsr     FNACK           ; 0 = ACK
        bne     FAILED
        lda     FNRPLY+0        ; the SSID
```

```basic
 FNH_ARM1 = FNAM1 : FNH_ARM2 = FNAM2
 FNA_DEV = 0 : FNCMT = FNDEVF
 FNA_CMD = 0 : FNCMT = FNCADPX
 FNA_NPAR = 0 : FNCMT = 0
 FNA_DRST = 0 : FNCMT = 0
 fnseq = FNACKS + 1 : if fnseq = 0 then fnseq = 1
 FNA_SEQ = 0 : FNCMT = fnseq
wait
 drawscreen
 if FNACKS <> fnseq then goto wait
 if FNERR <> 0 then goto fail
 if FNRCMD <> 6 then goto fail
 ch = FNRPLY[0]
```

## The twelve-column display

No framebuffer and no character generator: **the cartridge composes the text**. This is the first of two text displays: twelve columns, upper case, drawn by the console from planes. The other is the [36-column kernel](#the-36-column-kernel). The planes are also where the blits draw boards and maps, and batari Basic's minikernel reads them.

12 columns x 21 rows, a 3x5 glyph in a 4x6 cell, published as six 128-byte planes at `$1800`, `$1880`, `$1900`, `$1980`, `$1A00`, `$1A80`, one per `GRP` write of a 48-pixel six-copy player kernel, indexed by the absolute scanline Y = row x 6 + line. The 128-byte alignment is load-bearing: `LDA plane,Y` is always four cycles. Bit 7 is the leftmost pixel; the left column of a pair is bits 7-5, the right bits 3-1.

**Composing a row**: store the row (0-20) to `$1DF0`, each character to `$1DF1` (the row holds 36, the planes show the first twelve), then 0 to `$1DF2` to render. The render runs on the cartridge's other core: wait for TEXTGEN (`$1F0D`) to change before the next row (bounded; emulation renders inside the store).

**The kernel** (`fujidisp.inc`): `DINIT` positions the players (16 NOPs + a 3-cycle store so RESP0 lands at cycle 38, RESP1 three later, HMP0 `$F0`, an early HMOVE; NUSIZ `$03`, VDELP on). `DLOOP` draws frames, calling the client's `APPVBL` in the vertical blank. The 53-cycle body parks a byte in the stack pointer (`TSX`/`TXS`), writes `GRP0` seven times (the seventh with a don't-care Y), and blanks with three writes, not two. **Its four constants are a one-pixel-wide window and must not be retimed.** The frame is in fact 263 lines, not 262: the last text line runs one cycle past the end of its scanline. A television takes it; Stella's frame count found it. Pixel 7 (bit 0 of plane 0) cannot be drawn by any client.

The font (`$20`-`$7F`) folds lower case to upper; `0`/`O`, `S`/`5`, `[`/`C` were redrawn to differ. Harnesses compare rendered forms, not decoded text.

The blit port also moves bytes into the planes with six stores (24 cycles): a raw copy, a text row from the reply, a single cell in place, a row from a path buffer, and the board transforms. **A blit is single-slot**: wait for BLITGEN to change before the next, or on hardware the second overwrites the first.

## The 36-column kernel

Twelve columns is what a console can draw from bytes it reads; thirty-six is what it can draw from code it runs. Omegamatrix's "36 Character Kernel (redux)" (used with permission; font Glacier Belle as he edited it) makes every glyph an immediate operand: each scanline is unrolled `LDA #`/`STA` code. The console can't rewrite its own ROM; the cartridge can. It keeps the code in its own memory, rewrites a row's operands when its text changes, and serves it as fourteen banks. The console's half is the frame around it: blanking, player set-up, the jump in and the return. CONFIG, the Lobby and the newer games draw this way. The handbook's copy of the console half is `listings/common/fujidisp36.inc`; the generator is `vcs_k36.c` in the firmware tree.

**What it draws.** Fourteen rows of thirty-six characters (a row is twelve glyph lines between a set-up line and a blank one, so 196 lines). A character is three pixels in a four-pixel cell; two columns make a seven-pixel pair. ASCII `$20`-`$7E` with true lower case; codes 3-6 are the suits (`K36HRT`, `K36DIA`, `K36CLB`, `K36SPD`); an unloaded code draws `?`. Each character is drawn every other frame (half of a row's pairs each frame), so text blends with its background at 30 Hz and reads solid on a television. Colour is by row: text, row background, and two features that override it, the *bar* and the *band*. Defaults: text `$0E`, row 0 and the bar `$84`, other rows black.

**Turning it on.** Blit 20, `FB_K36`: source low 1 on / 0 off; source high the band's row (`$FF` none); destination low the zero-page address of the band's PF1 byte (PF2 is the next); count the band's background colour. The first time, the cartridge writes all its code and bank `$10` reads as open bus until then: wait for BLITGEN before the first frame that jumps in (`K36ON` does, drawing blank frames). On again while on keeps text, colours and glyphs; off then on starts over. A boot and power-off turn it off; the RESET switch does not. **A hybrid can't turn it on** (the cartridge ignores the blit unless the image is a client).

**The frame.** 262 lines: 3 VSYNC, VBLANK to the end of line 39, two hand-over lines, the kernel's 196, a line back, 23 of overscan. The program has 66 lines a frame for work. `DINIT` sets up once (no vertical delay, three close copies, playfield in front and reflected, PF0 `$30`: a black border for the HMOVE comb). Every frame `NEWFRM` positions player 1 at pixel 64 and the missiles at 143 (147 on the other parity). The program turns VBLANK off on a line boundary, saves S in RAM and jumps in. Five rules:

- **S is the kernel's.** Its `PHA`/`PHP` clear the missiles through page 1, which the TIA answers as page 0, so S must start at `ENAM1`. Omegamatrix's demo starts one parity on `ENAM0` and leaves a stray dot; every FujiNet client starts both on `ENAM1`.
- **Bank `$10` or `$17`.** Two chains of seven banks, one per parity; `K36PAR` says which.
- **Jump, never call**: a return address would be pushed into the TIA.
- **`KGO` is in the fixed tail**: `TAX`, `STA $1D80,X`, `JMP $1000`.
- **`$17FD` is the way back.** The kernel's last bank selects `$0F` at `$17FA` (the console's own last bank) and the next fetch is `$17FD` of that bank. Every bank a program enters from needs a `JMP` there; `fujidisp36.inc` puts one at the end of its bank and fails the assembly on overrun.

The kernel clobbers A, X, Y, S and flags; leaves players and missiles off, PF1/PF2 clear, PF0 `$30`; writes no RAM.

**Text.** The same three stores: `$1DF0` row (0-13; higher is ignored), `$1DF1` each character (36 per row, padded with spaces), `$1DF2` to render. The render store's data is the row's text colour (0 keeps it; black is `$01`, the TIA ignores bit 0). `FB_TCELL` changes one character (row x 36 + column; needs the destination high byte from row 7, column 4); `FB_PATH` copies up to 36 characters of a path buffer. The cartridge has one slot for a row and one for a blit and renders neither while a transaction is out: wait for TEXTGEN bit 7 after a row and BLITGEN after a blit. A frame drawn mid-rewrite can mix old and new glyphs, never tear a row. `K36STR`/`K36END` compose a row and wait, drawing frames through `FNFCHK`.

**Colours.** Blit 21, `FB_K36BG`: destination low a row or `K36BAR` (`$FF`), count the colour. The *bar* is a list's cursor: the lowest row from row 2 down with `>` in column 0, drawn in the bar colour; move it by moving the `>` with two `FB_TCELL`s. The *band* is one row drawn as playfield, PF1/PF2 read every frame from the two zero-page bytes `K36ON` named; CONFIG's progress bar is the band, changed by storing to RAM. Band beats bar beats row background.

**Glyphs of your own.** Blit 22, `FB_K36GL`, copies glyphs from the program's ROM into the font at codes `$80` and up: source = table address (below `$1800` from the bank in the destination high byte; from `$1800` up from the fixed half; a table can't cross its 2K half), destination low = first code (`$80`+), destination high = bank, count = number of glyphs. A glyph is twelve bytes, one a line, top first; bit 6 is leftmost: bits 6-4 the even column, bit 3 the pixel between, bits 2-0 the odd column; bit 7 ignored. A user glyph covers a whole pair; a pair draws the XOR of its two columns' glyphs, a font character only its own three pixels. `cards36.asm` draws a card as a pair, a *face* (rank cut out of the top) in the even column and a *pip* in the odd one: five faces, four pips and a back are ten glyphs, 120 bytes, twenty cards. Texas Hold'em draws all fifty-two from eighteen. Loaded glyphs last until the kernel is turned off.

**Banks.** While on, banks `$10`-`$1D` are the kernel's and `$0F` means "the console's last bank": a program's own banks `$0F`-`$1D` can't be reached; `$00`-`$0E` (and `$1E`+ in a 64K image) are as before. A 32K client (banks 0-14 and the fixed half) is the largest that reaches every bank.

**Frames through long work.** `NEWFRM` starts the frame's timer to run out a little before the picture must start (the *mark*). `FNFCHK`, called often from any loop that can run long, does nothing until the mark, then makes a blank frame of the right length and calls `NEWFRM`. Long work makes blank frames, never a roll. Test bit 7 of `TIMINT` (`$0285`), not `INTIM`: past zero the timer keeps counting and `INTIM` wraps, so a wait for zero can miss it. `K36GO` is `FNGO` with frames. `netget36.asm` does better: each step is launched in the vertical blank and looked at once a frame, with the band as the moving mark (no text is rendered while a step is out).

**Programs** (each a single 2K bank + the fixed half; no BASIC versions, since batari Basic owns the frame): `hello36.asm` (settings through `K36GO`, every character, suits, row colours, bar, a band opened from RAM), `cards36.asm` (ten glyphs in one blit, XOR cards), `netget36.asm` (netget with no frame lost to the network).

## Living in 128 bytes

RAM is `$80`-`$FF`, and the stack (`$0100`-`$01FF`) mirrors into it. A path is 256 bytes, a directory entry 30, a player record 115: none fits, and none has to.

**Nothing is copied.** `FNRRPL` renders reply bytes into a row, `FNPRPL` appends them to the next request, `FNWRPL` appends them to a cartridge path buffer. Read what you need before launching the next transaction, or while building it, never after.

**The cartridge holds the strings.** Four 256-byte **path buffers** (`$1DF3` append a char, `$1DF4` an operation: 0 reset, 1 pop a component, 2 emit padded to 256, 3 emit raw, 4 pop a char, 5-8 select 0-3, 9 commit, 10 seed). They survive a restart and a boot; only power-off empties them, so a program resets one it assumes empty. A client booted from CONFIG finds its booted path in buffer 0. The console can't read a buffer back: a PATH blit renders it into a row, and PATHLEN (`$1F17`) gives its length. COMMIT, SEED and POP run a few bytes at a time in the gaps between fetches; everything that needs the buffer waits for the job. After a POP, PATHLEN keeps the old length until the walk ends.

**The cartridge does the loops** (blits): look for a transform before writing a loop.

**Zero page, three ways:**

| Cells | Library clients | Battleship | batari Basic |
|---|---|---|---|
| `$80`-`$8B` | transport: FNSEQ `$80`, PAD3 `$81`, SAVSP `$82`, FNCNT `$83`, FNDEV/CMD/NPR `$86`-`$88`, FNTMO `$89`, FNPTRL/H `$8A`-`$8B` | same, BSIDX/BSTMP in the holes | kernel: sprites, heights, score, `temp1`-`temp6` |
| `$8C`-`$A7` | FNPCNT `$8E`; the swap stub lands here | the client's own cells | the kernel, then `rand`, `scorecolor` |
| `$A8`-`$BF` | INCUR/INPREV `$A8`-`$A9` | cursor, edge memory, clock, ships | RAM playfield `var0`-`var47` (to `$D3`) |
| `$C0`-`$FF` | stack | stack (stays above `$C0`) | `a`-`z` `$D4`-`$ED`, `aux1`-`6` `$F0`-`$F5`, stack from `$F6` (five `gosub`s) |

The 36-column programs use `$81` K36PAR, `$82` SAVSP, `$84` FRMPH.

**The stack pointer is a register.** The 36-column kernel owns S for the whole picture; safe because nothing between `TXS` and the restore touches the stack and nothing interrupts. **The swap stub** (39 bytes) runs from RAM at `$80`-`$A6`; whatever was there is gone. **A byte costs a bank**: each bank has its own copy of the routines it calls.

**What survives what:**

| State | A restart | A boot | Power off |
|---|---|---|---|
| RAM | as it was | as it was; CONFIG's stub clears it for a game | lost |
| selected bank | as it was (cold stub reselects 0) | bank 0 of the new image | CONFIG's 0 |
| ACKSEQ | as it was: derive SEQ from it | 0 after the repaint | 0 |
| reply window | as it was | zeroed by the repaint | zeroed |
| text planes | as they were | the image's own bytes | CONFIG's |
| path buffers | as they were: reset them | as they were; buffer 0 = booted path | empty |
| arming gate | open | closed | closed |
| 36-column kernel | on, if it was | off | off |

The RESET switch restarts nothing by itself: a client decides what it means (Battleship: a menu); only a real 6507 restart reaches the cold stub.

## The 6502 library

`listings/common/` (from the firmware's `testrom/`, plus the handbook's additions): `vcs.inc` (TIA/RIOT), `fujinet.inc` (equates: **include before the `ORG`**), `fujilib.inc` and `fujidisp.inc` (code: **include inside it**; the other order assembles the transport at `$0000` and every `JSR` becomes `20 00 00`), `fujidisp36.inc` (the 36-column display), `netdefs.inc` and `devdefs.inc` (the N: device, other devices, extra FUJI commands, blits, the 36-column constants). `checkdefs.py` cross-checks the equates against `fuji_mailbox.h` and runs twice (the handbook's additions via `devdefs.map`).

| Routine | Does |
|---|---|
| `FNRW` | register X = A (arm + commit) |
| `FNARM` / `FNCHK` | open the gate / Z if a cartridge answers |
| `FNBEG` | DEVICE, CMD, NPARAM from FNDEV/FNCMD/FNNPR; rewind TX; timeout |
| `FNTXB` / `FNPB` / `FNPW` | append A / a one-byte / a two-byte (A lo, X hi) parameter |
| `FNGO` | SEQ = ACKSEQ+1, spin ~9 s; A = 0 ok, ERR, or `$FF` |
| `FNACK` | 0 ACK / `$EE` NAK |
| `FNROWA` / `FNENDR` / `FNRRPL` / `FNRSTR` / `FNHEX` | text rows (`FNRRPL`: up to Y reply bytes at offset X into row A, stops at NUL) |
| `FNPATH`, `FNPBEG`/`FNPCH`/`FNPSTR`/`FNPRPL`/`FNPEND` | 256-byte payloads |
| `FNWRST`/`FNWCH`/`FNWPOP`/`FNWTX`/`FNPWD`/`FNWSTR`/`FNWRPL` | the path buffer |
| `FNEOF` | Z if the reply is `$7F,$7F` |
| `FNBLK` / `FNSWAP` | arm the swap / copy the stub to `$80` and boot |
| `INSCAN` | joystick + switches, newly pressed: UP `$01` DOWN `$02` LEFT `$04` RIGHT `$08` FIRE `$10` SELECT `$20` RESET `$40` |
| `DINIT` / `DLOOP` | the twelve-column display; a client defines `PAD3`, `SAVSP`, `APPVBL` |

`OPEN_DIRECTORY` and `SET_DEVICE_FULLPATH` read exactly 256 bytes, so every path payload goes through `FNPATH`, `FNPEND` or `FNWTX`. `FNGO` spins with no picture; Battleship's `NPGO` draws a frame per poll, and one before its first look.

**The 36-column half** (`fujidisp36.inc`): a client defines `K36PAR`, `SAVSP`, `FRMPH`, an `APPVBL` and `KGO` in its tail, and includes the file last in its bank (it ends with the `JMP` at `$17FD`). `K36ON` (A row, X zp, Y colour), `K36BLT` (fire blit A, wait BLITGEN), `K36BG`, `K36STR`, `K36END`, `K36GO`, `DINIT`, `NEWFRM`, `FNFCHK`, `DLOOP`. Everything that waits draws frames through `FNFCHK` and keeps X and Y.

`listings/dasm/` is the same library in dasm syntax, **generated** by `tools/as2dasm.py` and checked against the committed copy on every build (labels lose colons, `DB` to `.byte`, `REPT` to `REPEAT`, `LSR A` to `LSR`, `(X)&$FF` to `<X`, zero-page equates wrapped in `IFNCONST`).

## batari Basic on the mailbox

- **`set romsize 2k`.** The image is exactly bank 0 with `start` at `$1000`; `tools/bbfix.py` appends the fixed half (`fujitail.asm`: the claim, a cold stub that opens the gate and reselects bank 0, the vectors) and runs the static check. batari Basic's own `bank` statements can't be used in a client: their trampolines and vectors sit in the mailbox. A bigger BASIC program is a [hybrid](#hybrid-cartridges).
- **The names.** bB emits any unknown name verbatim, so `include fujinet.h`, `fujibas.h` (`FNA_*` arm addresses, `FNH_*` hotspots), `netdefs.h`, `devdefs.h` give BASIC the mailbox: `FNH_TROW = 3` is `STA $1DF0`, `ch = FNRPLY[i]` is `LDA $1B00,X`.
- **A value must be a `const`**, or bB compiles it as memory (`FNCMT = FNDEVF` became `LDA $0070`). `tools/mkfujiconst.py` generates `fujiconst.bas`; `build.sh` prepends it. Never `X = X + 1` on a mailbox name. Don't `dim` onto `a`-`z` names you use, or name a dim `c`/`i`.
- **Helpers** at the end of every program: `fnbeg` (dev/cmd/npar), `fngo` (launch, a frame per poll, gives up after 255 frames, about 4 s, so it reports the cartridge's own ERR for a 5 s command; a slow server needs a longer count), `fnend` (render, wait for TEXTGEN).
- **Text**: `include fujitext.asm`, `const FT_ROW0`, `const FT_ROWS`: a minikernel drawing the cartridge's rows between playfield and score (3 + 6 x rows lines). Measured with Stella's frame count on `text.bas`:

| `pfrowheight` | score | most rows at 262 lines |
|---|---|---|
| 8 (default) | yes | 5 |
| 6 | yes | 12 (score falls below the picture) |
| 6 | `noscore = 1` | 14 (the directory lister uses 12) |
| 5 or less | | none: frame is 263 lines |

The first edition measured two rows fewer in each case, in MAME. Leave a row of slack. Compose one row per frame, or accept one long frame on a screen change.
- **Budget**: about 1,200 bytes after the kernel on the trimmed module list. Free after each program: `blank` 1,183, `arm` 1,070, `hello` 837, `text` 798, `clock` 643, `dir` 576, `appkey` 454, `boot` 428, `netget` 349 (five over on the stock list). `listings/bas/default.inc` drops `pf_drawing`/`pf_scrolling` (~335 bytes); `const noscore = 1` another ~100.
- **Building**: `cd listings/bas && ./build.sh hello` gives `build/hello.bin`, 4096 bytes. It vouches for bB's two indirect stores by address and fails on anything at or above the program's `game` label. `set romsize 16k` or `32k` is finished as a hybrid.

## The programs

All in `listings/asm/` and `listings/bas/`, each verified in Stella in FujiNet Go 2600 against a live adapter:

| | Assembly | BASIC | Shows |
|---|---|---|---|
| hello | `hello.asm` (baked planes) | `hello.bas` | three rows of text |
| first contact | `fujitest.asm` | `arm.bas`, `text.bas` | SSID, IP, version; ACKSEQ 01 to 02 across a restart |
| netget | `netget.asm` | `netget.bas` | `N:` OPEN (mode 12) / STATUS until settled / READ <= 228 / rows per line / CLOSE |
| directory | `fujidir.asm` | `dir.bas` | MOUNT_HOST 0, OPEN_DIRECTORY via path buffer 0, READ_DIR_ENTRY(30,0) until `$7F,$7F` |
| boot | `fujiboot.asm` | `boot.bas` | SET_DEVICE_FULLPATH, MOUNT_IMAGE, BOOT_STATE, BOOTLOCK, the swap stub |
| appkey | `appkey.asm` | `appkey.bas` | shared username (1/1/0); write and read back creator `$2600` |
| clock | `clock.asm` | `clock.bas` | GET_ISO_LOCAL / GET_ISO_UTC on device `$45` |
| 36-column | `hello36.asm`, `cards36.asm`, `netget36.asm` | none | see the 36-column kernel |
| hybrid | `fujihyb.asm` | `hybrid.bas` | see hybrids |

**First contact.** `fujitest.asm` (the firmware's own test client) and `text.bas` ask `GET_ADAPTERCONFIG_EXTENDED` and put three fields into rows straight from the reply. Reply layout: `ssid[33]`@0, `hostname[64]`@33, binary `localIP gateway netmask dnsIP`@97, `mac`/`bssid`@113, `fn_version[15]`@125, text `sLocalIP gateway netmask dnsIP` (16 each)@140, `sMacAddress`/`sBssid` (18 each)@204: every field is under offset 256, so `FNRRPL`'s one-byte offset reaches all. To test the sequence rule: in the debugger Prompt tab, `pc 1000` and run; the last row shows `02`. (The RESET switch does nothing here.) `arm.bas` is the smallest check: green if the transport reported no error, red otherwise.

**The network device** (`$71`-`$78`: eight independent connections; HTTP(S), TCP, UDP, TNFS, FTP, SMB, NFS, SSH, TELNET). OPEN `'O'` (mode, translation; payload the devicespec; mode 4 GET, 8 PUT, 12 GET with headers, 13 POST; the adapter keeps the first 256 bytes of the devicespec and drops the rest silently), STATUS `'S'` (two zero bytes; 4 bytes: waiting low/high, connected, devstatus 1 ok; 207 for a channel never opened), READ `'R'` (a word count; answers at most that many; 0 or nothing left is a NAK), WRITE `'W'` (a word count; payload; 0 is an ACK that sends nothing), CLOSE `'C'`. The cartridge gives each but WRITE 90 s. Rules:

- STATUS until two readings agree and the count is non-zero.
- The fourth STATUS byte is where an HTTP error shows (the GET is deferred to the first STATUS).
- Cap READ at what you can show and at 512; use RXLEN.
- CLOSE at the start of the next request, never right after a READ.
- Compare counts through the carry, never the sign.

`netget` fetches `N:http://127.0.0.1:8765/hello.txt` (a `python3 -m http.server` from `listings/fixtures/`). The BASIC version needed the trimmed module list. **JSON**: `SET_PARSER` (`$FC`: two parameters, 0 then the mode: 1 JSON, 2 HTML, 3 XML), `PARSE` (`'P'`), `QUERY` (`'Q'`, payload a path like `/0/name`) then STATUS and READ; each QUERY replaces the last result and the value ends in CR LF. The games here ask servers for binary with `?bin=1`. **A game on the wire**: every TCP connection now sends each write at once (`TCP_NODELAY`, firmware #2568); before, a small write could wait a round trip, invisible on one machine.

## Directories, mount and boot

A host slot is one of eight; `READ_HOST_SLOTS` answers 8 x 32-byte names, `MOUNT_HOST` connects one, `UNMOUNT_HOST` lets it go. Host 0 is the SD card, on the cartridge and in FujiNet Go. OPEN_DIRECTORY `$F7` (host slot; 256-byte payload: path, NUL, optional filter like `*.BIN`), READ_DIR_ENTRY `$F6` (maxlen, flags; a trailing `/` marks a directory; `$7F,$7F` ends), SET_DIRECTORY_POSITION `$E4` (one word), CLOSE_DIRECTORY `$F5`. **Use maxlen 30, not 31** (31 prepends icon bytes), and stop at `$7F,$7F`: past the end an SD host on the adapter's PC build (FujiNet Go's) answers `..` forever and every later seek is refused. `fujidir.asm` holds no name in RAM; `dir.bas` keeps its working directory in path buffer 0.

**Mounting and booting.** `SET_DEVICE_FULLPATH` (device slot, host slot, mode; 256-byte path) then `MOUNT_IMAGE` (device slot, mode). The adapter takes `.bin` and `.a26`, works out the board, sends its name ahead of the image, and streams it to the cartridge (DBC device `$FF`, NET_OPEN/WRITE/CLOSE frames) into a staging buffer up to 64K. Watch BOOT_STATE (1 arriving, 2 staged, `$80` failed + BOOT_ERR) and BOOT_PCT. Then:

1. Commit `$B5` to BOOTLOCK (only once an image is staged). The cartridge applies it on its other core a little later and ignores an earlier swap: leave a gap (the stub copy, half a millisecond, is enough; CONFIG plays a sound cue).
2. Copy the swap stub to zero page and jump to it.
3. The stub silences sprites, sound and playfield, sets the RIOT ports to inputs, blanks, stores to `$1DFE`.
4. It sets S and jumps through `($1FFC)`: the new image's reset vector.

The bus core swaps the top page of the window, the bank and the board in seven console cycles, the time from the `$1DFE` store to the `JMP` fetching its vector. Touch nothing at `$1000` and up in between; the rest follows microseconds later. Three stores are easy to leave out: `AUDV0`/`AUDV1` (the booted game screams), `SWACNT`/`SWBCNT` back to zero (no joystick; bricks every later game). `FNSWAP` has all three.

**When the cartridge says no.** Look for both:

- *At the start of the push*: an image over 64K, or a push while staging is busy (also a running hybrid). MOUNT_IMAGE answers NAK, BOOT_STATE `$80`, BOOT_ERR 1 or 4.
- *At its end*: a game whose board the cartridge can't run. MOUNT_IMAGE answers ACK, BOOT_STATE `$80`, BOOT_ERR 3 "no mapper". An ACK is not a staged image: wait for BOOT_STATE 2.

MOUNT_IMAGE sets BOOT_STATE to 0 first; if still 0 at the reply, nothing was pushed (the file wasn't a cartridge image: CONFIG's NOT A ROM).

**Booting a FujiNet client.** At the swap the cartridge maps bank 0, closes the gate, disarms the swap and turns the 36-column kernel off. Moments later, on its other core, it repaints the mailbox: window and status cells zeroed, MAGIC `FN`, PROTO_VER 2, ACKSEQ 0. Until then the cells hold the image's bytes, so a cold start checks MAGIC and waits a little. TEXTGEN, PATHLEN and BLITGEN keep the image's bytes until first used. Path buffers come through; buffer 0 holds the booted path.

**A clean start for a game.** CONFIG's stub clears RAM and the TIA after the swap, from RAM, before the vector jump. Most games set up everything; the Snow White prototype reads RAM it never wrote. The handbook's `FNSWAP` doesn't clear; a program that boots games for players should.

**The boards.** The adapter names the board; the cartridge serves the game as it or refuses it.

| Board | Image | How it switches |
|---|---|---|
| `2K`, `4K` | 2K / 4K | never; 2K mirrored |
| `CV` | 2K + 1K RAM | never; RAM written `$1400`-`$17FF`, read `$1000`-`$13FF` |
| `F8`, `F8SC` | 8K | `$1FF8`-`$1FF9`; Super Chip 128 bytes written `$1000`-`$107F`, read `$1080`-`$10FF` |
| `F8SW` | 8K | F8, starting in bank 1: Snow White |
| `F6`, `F6SC` | 16K | `$1FF6`-`$1FF9` |
| `F4`, `F4SC` | 32K | `$1FF4`-`$1FFB` |
| `FA` | 12K | `$1FF8`-`$1FFA`; 256 bytes RAM written `$1000`, read `$1100` |
| `E0` | 8K in 1K slices | `$1FE0`-`$1FF7` choose slices at `$1000/$1400/$1800`; `$1C00` is the last |
| `UA` | 8K | `$0200`-`$027F`: below A12, only watched |
| `FE` | 8K | `$01FE` arms; the bank comes from D5 of the next access |
| `3F` | 2K-64K | a store to `$003F` picks the 2K at `$1000`; `$1800` is the last 2K; starts on the last bank |
| `E7` | 8K, 12K, 16K | `$1FE0`-`$1FE6` pick ROM at `$1000`, `$1FE7` maps 1K RAM there; `$1FE8`-`$1FEB` pick 256 bytes RAM at `$1800`; 2K RAM in all |
| `F0` | 64K | each access to `$1FF0` steps to the next bank; `$1FEC` reads its number |
| `DPC` | 10K | Pitfall II: F8's hotspots plus the DPC chip at `$1000`-`$107F`, with music |
| `AR` | 8448-byte loads, to 64K | Supercharger: 6K RAM configured at `$1FF8`; the cartridge supplies the BIOS |
| `F6FN` `F6SCFN` `F4FN` `F4SCFN` | 16K / 32K | the hybrids |

The adapter looks at an image in MAME's order: a hybrid's tag, then code signatures, then size. A Super Chip is detected by the MAME/Stella rule (every 4K bank opens with the same 256 bytes, reset vector past them); Stella names a 12K game with E7 signatures E7. A board the cartridge doesn't run is refused: FV, JVP, 3E, the 32-in-1 boards and a 2K or 4K Supercharger image come in under names and get BOOT_ERR 3. A `.cfg` beside the image, first line `mapper=<name>` (up to 23 characters), still wins, for that image only. **A bank-switch hotspot returns the old bank's byte**; the switch applies to the next fetch.

## Keys, clock, utilities and the Lobby

**Appkeys.** A small file `/FujiNet/CCCCAAKK.key` on the adapter's SD (creator, app, key). Creator 1, app 1, key 0 is the shared player name. `OPEN_APPKEY`'s payload is one six-byte struct: creator (two bytes, low first), app, key, mode (0 read, 1 write), and a **reserved byte that is not optional** (without it, a timeout). `READ_APPKEY` answers a two-byte length then the value; `WRITE_APPKEY` takes one length parameter and the value as payload, and resets the selection (each write needs a fresh open). The open fails with no SD card: Battleship treats that as "no name yet".

**The clock** is device `$45`. `GET_ISO_LOCAL` (`$49`) answers `2026-09-15T20:45:31` plus offset and NUL; `GET_ISO_UTC` (`$5A`) the same in UTC. Also `GETTIME` (`$93`, 7 binary bytes), `GET_PRODOS` (`$50`), `GET_SIMPLE_HUNDREDTHS` (`$4D`), `GET_GENERAL` (`$47`), `GETTZ_LEN` (`$4C`). `SETTZ` (`$99`) takes a POSIX zone as payload; empty is a NAK.

**Entropy, hashing, encoding, QR.** `RANDOM_NUMBER` (`$D3`, no parameters) answers four random bytes, a 32-bit number low byte first: a seed the console can't get itself. `GENERATE_GUID` (`$BB`) answers a 36-character UUID and a NUL. Hash and base64 take four transactions: `INPUT` (two-byte count, bytes as payload, repeatable), `COMPUTE` (hash: algorithm 0 MD5, 1 SHA-1, 3 SHA-256, 4 SHA-512), `LENGTH`, `OUTPUT` (byte parameter 1 = hex text). A QR code is `INPUT`, `ENCODE` (version, ECC level, shorten), `LENGTH` (mode), `OUTPUT`; a version-1 code is 21 x 21 modules, which the playfield can show.

**Launched from the Lobby.** The Lobby is the list of network games and open tables; on this console it is a client of its own, `lobby36.a26`, which CONFIG's GAME LOBBY row boots from `ec.tnfs.io`. It lists games that name the platform `atari2600`. Joining a table sends nothing to the Lobby's server: it is a local hand-over and a boot, and the game takes its half:

1. The Lobby writes `<server url>?table=<id>` into the appkey with creator 1, app 1 and the *game's* key number (1 for 5 Card Stud, 8 for Texas Hold'em), so games never read each other's table.
2. It mounts the game's image and boots it.
3. The game, at its cold start, reads that key. With `?table=` it splits at the `?`, keeps the server in a path buffer and sits down at the table; missing or empty, it uses its built-in server.
4. When the player leaves, the game sends `/leave` and writes the key back empty (a zero-length `WRITE_APPKEY`), or the next boot would return to the same table.

The username is key 0 and the Lobby asks for it before listing anything. 5 Card Stud's `cdname.asm` is the example: `SRVSET` and `SRVREAD` read and split the key, `AKCLR` empties it.

## Banks and the tail

A bank switch (`$1D80` + bank) replaces every byte of `$1000`-`$17FF`, complete before the next fetch. The store must come from the fixed tail (220 bytes at `$1F20`-`$1FFB`). Battleship's trampoline resets the stack on every switch: nothing returns through a switch, and two bytes leaked per poll (every 90 frames) ran the stack into the program's cells after 35 polls. `KGO` (three bytes in) is the same switch without the reset, the way into the kernel's banks. "Where to carry on" is data: an entry code in a zero-page cell (`BSENT`) that every bank's entry dispatches on.

**The cold stub** is tiny: the arming pair (banking is a control-page operation), then bank 0, and a forced cold entry. The console doesn't clear RAM on a restart; a warm entry once redrew a table list from a reply window holding a game. The stub also starts the frame engine's timer running out.

**Every bank carries its own library**: no shared code but the tail. Battleship puts the transport, text primitives and frame engine in the tail (all but eight of 220 bytes) and generates the equates from the tail's own listing; the rest is per bank behind feature flags.

**Building a banked image**: N banks of 2K then the fixed half; N from 1, 3, 5, 7, 15, 31 (Battleship pads ten banks to fifteen, a 32K image, with stubs back to bank 0). `p2bin` emits its whole range, so an over-long bank is **truncated silently**: the image builds, the size is right, the check passes, the code past `$17FF` is gone. Battleship's `checkbanks.py` asks the listing, and also fails a bank that runs into `$17FD`; `mktail.py` fails a tail past `$1FFB`.

**Under the 36-column kernel**: banks `$10`-`$1D` are the kernel's and `$0F` the console's last bank; keep code in banks 0-14 (32K), or skip to `$1E`+ in a 64K image. Each entering bank needs its `JMP` at `$17FD`; the tail needs `KGO`.

**batari Basic**: a client is one 2K bank because bB's `bank` trampolines and vectors sit in the mailbox. A bigger program turns round and becomes a hybrid.

## Hybrid cartridges

A client gives the cartridge its whole high half in every bank and works in 2K pieces. That doesn't suit an existing game, or one written the usual way: F6 or F4 banking, 4K banks, each a complete address space. A **hybrid** is such a game whose **last bank keeps the mailbox in its high half**; everything else is the game's.

| Board | Size | Hotspots | Super Chip |
|---|---|---|---|
| `F6FN` | 16K, four banks | `$1FF6`-`$1FF9` | no |
| `F6SCFN` | 16K, four banks | `$1FF6`-`$1FF9` | 128 bytes: write `$1000`-`$107F`, read `$1080`-`$10FF` |
| `F4FN` | 32K, eight banks | `$1FF4`-`$1FFB` | no |
| `F4SCFN` | 32K, eight banks | `$1FF4`-`$1FFB` | as above |

**The tag.** Six bytes at `$1F10` of the last bank: `FUJI`, then `F6` (16K image) or `F4` (32K); file offset `$3F10` or `$7F10`. The adapter reads the tag before any other signature and names the game `F6FN`/`F4FN`, or the `SC` form if it passes the Super Chip test. A tag on an image of the wrong size isn't a hybrid; it's refused as a board the cartridge can't run. **A client never puts `F6` or `F4` at `$1F14`**: it would be taken for a hybrid.

**The last bank.** `$1000`-`$17FF` the game's code (the Super Chip's 256 bytes at `$1000` if it has one); `$1800`-`$1AFF` text planes, `$1B00`-`$1CFF` reply window, `$1D00`-`$1EFF` control and TX (never driven; ANY access is a store), `$1F00`-`$1F1F` status cells with `FUJI` and the tag, `$1F20`-`$1FFF` the game's tail (cold stub, trampolines, hotspots, vectors).

- *The mailbox is only in the last bank.* With another bank mapped, `$1800`-`$1FFF` is that bank's ROM and stores to `$1D00`-`$1EFF` are ignored. Every instruction that touches the mailbox, and every byte of ROM data it streams, runs from the last bank. TEXTGEN and BLITGEN are readable only there.
- *Hotspots work from every bank*, for reads and stores. A read returns the old bank's byte; code that switches and carries on must be the same in both banks at the same address, in practice the tail.
- *A Super Chip's RAM is in every bank*, so a Super Chip hybrid's last bank starts its code at `$1100`.
- *The game must open the gate*: a boot disarms it. First thing in the last bank: `FNARM`.
- *It starts in bank 0* (after the swap the first bank is mapped); power-off brings CONFIG back.
- *A hybrid can't* select banks through the control page, swap or boot another image (the push is refused: STOREBUSY), or turn on the 36-column kernel. Rows and blits into the planes work, and the planes kernel shows them.

**The static check** knows a hybrid by its tag: the image is 16K for `F6`, 32K for `F4`; every bank's reset vector is the same address in the tail (`$1F20`-`$1FFB`) with the same sixteen bytes there; the last bank's `$1800`-`$1F0F` is one fill byte; the last bank's code (`$1000`-`$17FF` and the tail) is scanned for the mailbox bans. Other banks can't reach the mailbox, so aren't scanned.

**In assembly.** `fujihyb.asm` is the firmware's own test client, copied unchanged; `listings/asm/build.sh` builds it four ways (the ROMs are byte for byte the firmware's), assembling once per bank with `BANK`, `NBANKS` and `SC` on the command line. Bank 0 holds a subroutine that counts its visits (and with a Super Chip writes the count into its RAM); the last bank is the first-contact program plus two rows showing the count and whether the Super Chip read back right. The build stamps the tag. The shared tail has `COLD` (whatever bank a reset finds, it selects the last bank by reading its hotspot and the next fetch, `JMP START`, comes from there) and `VISIT0` (a call into bank 0 and back: the first `LDA` maps bank 0 under the `JSR`, the second maps the last bank back under the `RTS`). The test client's frame is a steady 266 lines (its visit runs in `APPVBL` inside a timer span); a game would budget the visit into its own blanking.

**In batari Basic.** `set romsize 16k` or `32k`. bB's banks count from 1, so its last bank (4 of four, 8 of eight) is the hybrid's. bB keeps its kernel and runtime there and puts its bank-switch code in every bank at one address below the hotspots. `hybrid.bas` is a 16K one. Four rules:

- *Every mailbox statement and its data is in the last bank*: called from bank 1 with `gosub ... bank4`, returning with `return otherbank`. A `data` table used by that code must be in the same bank.
- *The minikernel goes in with `inline`, inside the last bank*: bB places an `include`d file in bank 1 whatever bank the statement is in.
- *The last bank's code must end below `$F800`* (bB's `$1800`). bB's "bytes left" counts the mailbox's half as free; this program ends at `$F63A`, 453 bytes short.
- *`build.sh` finishes the image as a hybrid*: `tools/bbfix.py --hybrid` stamps the tag and points every bank's RESET and BRK at bB's bank-switch code. bB writes that address with each bank's high bits (`$9FD4`, `$BFD4`...); on thirteen address lines they are all `$1FD4`, and the last bank's is at `start`.

The 16K program holds 262 lines every frame in Stella, as does the 32K F4 build. bB's `16kSC` and `32kSC` weren't tried.

## The playfield tables

Text is one colour a row; a game board wants colour by the cell. That comes from the playfield: 40 bits across, one colour per scanline, redrawn every line. The cartridge can compose the playfield's bytes into tables in the planes, from a reply or a path buffer, for a kernel that reads them on a schedule with no slack. The worked example is the first edition's Battleship board kernel (up to four 10 x 10 boards in blue, red, white, gold); Battleship now draws glyphs on the 36-column kernel, but the tables and transforms remain in the firmware and other games use them (Maze War, M.U.L.E.). The old sources are kept in `listings/pfboard/` (fujinet-battleship `b59ec45`).

**Two boards in forty bits.** A cell is two playfield bits, eight pixels wide; two boards side by side fill the 40-bit asymmetric playfield, PF0/PF1/PF2 rewritten twice a scanline. Colour is decided by the line within the cell:

| Cell line | Table | Colour | Shows |
|---|---|---|---|
| 0, 7 | AUX | gold | your hulls; the cursor on an enemy board |
| 1-2, 5-6 | HIT | red | the top / bottom of a hit |
| 3-4 | MID | white | a hit's core, or a whole miss |

**The tables.** Six registers (PF0-PF2, left then right) x three kinds = eighteen tables, one entry per cell row (twenty). They live in the text-plane region: plane r holds register r's three tables at bytes 30-89. Cells map to bits: 0-1 `PF0` bits 4-5, 6-7; 2-5 `PF1` bits 7-6, 5-4, 3-2, 1-0; 6-9 `PF2` bits 0-1, 2-3, 4-5, 6-7. A slot is a board position (0 top-left, 1 top-right, 2 bottom-left, 3 bottom-right); every table byte is written whole and in place. The highest is `$1AD9`, so every read is four cycles.

**Composing them** (blits): PFCLR (10: clear kinds in the `src` mask, 1 HIT, 2 MID, 4 AUX, in slot `dst`), PFIELD (11: a 100-byte field at reply offset `src` into slot `dst`: 1 sets HIT and MID, 2 sets MID), PFHULL (12: `cnt` placements, `pos + 100 x dir`, OR-ed into AUX), PFCELL (13: one cell `cnt`, set the kinds in `src` or clear if bit 7 is set). Six stores instead of four hundred reads.

**The kernel.** Each board line is six table reads and six playfield writes against the TIA's deadlines (left `PF0` before colour clock 22, `PF1` 28, `PF2` 38; right `PF0` 28-49, `PF1` 39-54, `PF2` 50-65). The `NOP`s are not padding: without them the right `PF2` lands at cycle 49 inside the left board's last column. Every window has at least ten colour clocks of margin; `tools/pfcheck.py` reads every cell line back. A two-clock black missile divides the boards, enabled only on board lines.

**Four seats.** Three or four players: two pairs of 8-line cells (80 lines each), names over each pair and a three-line fleet strip; the quadrant frame's 262 lines have no slack (the kernel is 191 of a band of 192). Two players get one pair of 12-line cells and the lower half becomes text. Strips show pips, not counts (clipped to three rows, `8` and `9` are the same picture).

**Without a network.** `listings/pfboard/layout.asm` bakes four boards, no two alike, into an image (`./build.sh layout`): the place to start when changing such a kernel.

**Tiles.** A board of wall and floor is one bit a cell. PFTILE (16: a packed bitset at reply offset `src`, 20 cells a row, `cnt` rows, 0 means 19, at most 20; sets the kinds in `dst`'s low three bits after clearing them), PFTCELL (17: column `src` 0-19, row `cnt` 0-19), PATHTILE (18: PFTILE from the selected path buffer at offset `src`, so a maze outlasts the next transaction). Cell x of row y is bit (20y + x) mod 8 of byte (20y + x) / 8, lowest bit first. Maze War uses all three. **MULEMAP** (19) is M.U.L.E.'s: its 225-byte colony map at reply offset `src` laid into six tables of 80 entries; `dst` bit 0 draws production bars.

## Command reference

Every command below is verified against the firmware's dispatch tables. Parameters: *byte* = size 1 + value, *word* = size 2 + LE value. Replies land at `$1B00`. A command not listed is answered with a NAK. **Send exactly the parameters a card lists**; one short stops the adapter (see the mailbox section).

### FUJI device `$70`

| Command | Code | nparam | Params / payload -> reply |
|---|---|---|---|
| GET_ADAPTERCONFIG_EXTENDED | `$C4` | 0 | -> 240 bytes: ssid[33], hostname[64], binary IPs, mac, bssid, fn_version[15]@125, sLocalIP[16]@140, ... |
| GET_ADAPTERCONFIG | `$E8` | 0 | -> the first 140 bytes |
| SCAN_NETWORKS | `$FD` | 0 | -> 1 byte: networks found (blocks, seconds) |
| GET_SCAN_RESULT | `$FC` | 1 | byte index -> 34 bytes: ssid[33] + rssi (signed dBm) |
| SET_SSID | `$FB` | 0 | payload **exactly 97**: ssid[33]+password[64] (the first edition's dummy parameter is no longer needed) |
| GET_SSID | `$FE` | 0 | -> 97 bytes |
| GET_WIFISTATUS / GET_WIFI_ENABLED | `$FA` / `$EA` | 0 | -> 1 byte (3 = connected / radio on) |
| RESET | `$FF` | 0 | reboots the ESP32-S3 at once; no reply, ERR 2; the cartridge waits up to 3 s for the link afterwards |
| STATUS / DEVICE_READY | `$53` / `$00` | 0 | four zero bytes / the bus self-test response |
| READ_HOST_SLOTS / WRITE_HOST_SLOTS | `$F4` / `$F3` | 0 | -> 8 x hostname[32] / payload the same, all 256 bytes |
| MOUNT_HOST | `$F9` | 1 | byte host slot; NAK if unreachable |
| UNMOUNT_HOST | `$E6` | 1 | byte host slot; NAK if no such slot or not mounted; unmounts every image from it first |
| READ_DEVICE_SLOTS / WRITE_DEVICE_SLOTS | `$F2` / `$F1` | 0 | the device-slot table |
| SET_DEVICE_FULLPATH | `$E2` | 3 | bytes: dev slot, host slot, mode(1); payload **256 bytes** path |
| MOUNT_IMAGE / UNMOUNT_IMAGE | `$F8` / `$E9` | 2 / 1 | dev slot, mode / dev slot; ACK when mount and push complete (60 s) |
| MOUNT_ALL / SET_BOOT_MODE / CONFIG_BOOT | `$D7` / `$D6` / `$D9` | 0 / 1 / 1 | ACK; here the claim, not a flag, decides who boots; CONFIG never sends `CONFIG_BOOT` |
| NEW_DISK | `$E7` | 0 | payload **exactly 262**: sectors(w), size(w), host, dev, filename[256]; or 263 for a formatted MSX disk; else NAK |
| OPEN_DIRECTORY | `$F7` | 1 | byte host slot; payload **256 bytes**: path, NUL, filter |
| READ_DIR_ENTRY | `$F6` | 2 | maxlen (**30**), flags -> entry; `$7F,$7F` = end |
| SET_DIRECTORY_POSITION / GET | `$E4` / `$E5` | 1 / 0 | **one word** -> ACK / word index |
| CLOSE_DIRECTORY | `$F5` | 0 | |
| COPY_FILE | `$D8` | 2 | bytes src host, dst host (**both 1-based**); payload exact length `src\|dstdir/` (60 s); a destination ending `/` gets the source's basename |
| SET_HOST_PREFIX / GET_HOST_PREFIX | `$E1` / `$E0` | 1 | byte host slot (+ prefix payload) |
| GET_DEVICE_FULLPATH | `$DA` | 1 | byte dev slot -> path |
| OPEN_APPKEY | `$DC` | 0 | payload 6 bytes: creator(w), app, key, mode(0 r/1 w), **reserved**; NAK with no SD card, creator 0 or a bad mode; value cap 64 bytes |
| READ_APPKEY / WRITE_APPKEY / CLOSE_APPKEY | `$DD` / `$DE` / `$DB` | 0 / 1 / 0 | READ -> word length + value; WRITE: byte length + payload |
| RANDOM_NUMBER | `$D3` | 0 | -> 4 bytes, a random 32-bit number, low byte first |
| GENERATE_GUID | `$BB` | 0 | -> 36 chars + NUL |
| HASH INPUT / COMPUTE / LENGTH / OUTPUT / NO_CLEAR / CLEAR | `$C8 $C7 $C6 $C5 $C3 $C2` | w / 1 / 1 / 1 | count+bytes; algorithm 0 MD5 1 SHA1 3 SHA256 4 SHA512; 1 = hex |
| BASE64 ENCODE / DECODE (INPUT COMPUTE LENGTH OUTPUT) | `$D0 $CF $CE $CD` / `$CC $CB $CA $C9` | | same four steps |
| QRCODE INPUT / ENCODE / LENGTH / OUTPUT | `$BC $BD $BE $BF` | | word count; version (0 auto), ECC 0-3, shorten; mode 0 binary 2 bitmap; word count |

NAK on this build: `$F0 $EB $E3 $DF $D5 $D4 $D2 $D1 $C1 $BA` (`QRCODE_CLEAR`, compiled out) `$A0-$A9 $90 $3F`. `RANDOM_NUMBER` and `UNMOUNT_HOST` are no longer among them. Most are other platforms' bus tuning.

### Network devices `$71`-`$78`

Most opcodes are the ASCII letter of their name. Cap a read at 512 bytes and a write at what fits the 320-byte TX stream.

| Command | Code | nparam | Notes |
|---|---|---|---|
| NET_OPEN | `$4F` | 2 | mode (4 read/GET, 8 write/PUT, 12 GET with headers, 13 POST, 14 PUT with headers, 5 DELETE), translation (0 none, 1 CR, 2 LF, 3 CR LF); payload the `N:` devicespec, up to 256 bytes, ends at NUL or line ending. Stream a URL from a path buffer raw, unpadded. `TLS://host:port/` is TCP in TLS; an unverifiable or closed one reads as not connected |
| NET_STATUS | `$53` | 2 | two zero bytes -> avail(w), connected, devstatus (1 ok, 136 EOF, 207 never opened) |
| NET_READ | `$52` | 1 | one word count (clamp to avail and 512) -> the bytes; use RXLEN; 0, nothing left or failed is a NAK |
| NET_WRITE | `$57` | 1 | word count; payload the bytes; 0 sends nothing, ACK |
| NET_CLOSE | `$43` | 0 | the first close of a session earns a harmless NAK |
| NET_SET_PARSER | `$FC` | 2 | 0, then the parser (0 none, 1 JSON, 2 HTML, 3 XML); or the parser alone as one byte |
| NET_PARSE / NET_QUERY | `$50` / `$51` | 0 | QUERY payload = the path -> value as text ending CR LF; then STATUS + READ. Each QUERY replaces the last; on a closed channel a NAK. A parser chosen after a QUERY parses that value |
| NET_SET_PARAMETER | `$FB` | 2 | byte which, byte value: 0 = query flags for the active parser, 1 = the line-ending character replacing CR LF; NAK on a channel with no parser |
| NET_SET_HTTP_MODE | `$4D` | 2 | byte (ignored), then 0 body, 1 collect headers, 2 get headers, 3 set headers, 4 POST data; NAK if not HTTP |
| NET_SEEK / NET_TELL | `$25` / `$26` | 1 / 0 | 4-byte offset / position |
| NET_TRANSLATION / SET_EOL / SET_INT_RATE | `$54` / `$4C` / `$5A` | 2 / 0 / 1 | byte (ignored) then code, from the next OPEN (`$FF` stops overriding); SET_EOL payload the line ending, empty restores the default; INT_RATE accepted and irrelevant |
| NET_RENAME DELETE LOCK UNLOCK MKDIR RMDIR | `$20 $21 $23 $24 $2A $2B` | 2 | two bytes, both ignored but **both required**; payload the target devicespec (RENAME: `old,new`) |
| NET_CHDIR / NET_GETCWD | `$2C` / `$30` | 0 | payload the path / reply the path |
| NET_ACCEPT / NET_CLOSE_CLIENT | `$41` / `$63` | 0 | TCP server: accept a waiting client / hang up on it keeping the listener |
| NET_GET_REMOTE / SET_DESTINATION / USERNAME / PASSWORD | `$72` / `$44` / `$FD` / `$FE` | 0 | UDP sender / `host:port` / credentials, sent before the OPEN |

NAK: `$FF $FA $E3 $81 $80 $45 $3F` (`NET_GET_ERROR` `$45`: read the STATUS device byte instead).

### Disk `$31`-`$38`, printer `$40`, clock `$45`, modem `$50`

- Disk: READ `$52` / WRITE `$57` / PUT `$50`, one parameter, the sector as a two-byte value (512 bytes; READ with no image is a NAK). STATUS `$53` (0 params) is a real status now: 4 bytes. PERCOM_READ `$4E` answers a 12-byte geometry block (NAK with no image); FORMAT `$21` / FORMAT_MEDIUM `$22` refuse; `PERCOM_WRITE` is gone.
- Printer: WRITE `$57` / PUT `$50` (payload under 255 bytes, 0 params) / STATUS `$53` (1 required, ignored byte; 4 bytes back). A disabled printer doesn't reply: timeout.
- Clock (needs APETime, on by default): GETTIME `$93` (7 bytes), GET_ISO_LOCAL `$49`, GET_ISO_UTC `$5A` (`2026-09-15T20:45:31+0000`), GET_PRODOS `$50`, GET_SOS `$53`, GET_SIMPLE_HUNDREDTHS `$4D`, GET_GENERAL `$47`, GETTZ_LEN `$4C`, GETTZTIME `$9A`; an optional byte 1 on a read selects the alternate zone. SETTZ `$99` (payload a POSIX TZ), SETTZ_ALT `$74`, SETTZ_ALT2 `$54`.
- Modem: STATUS `$53` (1 byte ignored but required), WRITE `$57`, STREAM `$58`, CONTROL `$41`, CONFIGURE `$42`, SET_DUMP `$44`, LISTEN `$4C`, UNLISTEN `$4D`, BAUDRATELOCK `$4E`, AUTOANSWER `$4F`. Disabled, it does not reply.

### The cartridge itself

One-shots (store to `$1D00`+): `$80`+b bank (while the 36-column kernel is on `$10`-`$1D` are its banks, `$0F` the console's last) | `$F0` TROW | `$F1` TCHR | `$F2` TEND (on the kernel the data is the row's colour) | `$F3` PATH_CH | `$F4` PATH_OP | `$F5`-`$F9` BLIT SL SH DL DH CNT (each keeps its value until stored again) | `$FA` BLIT_GO (data = transform) | `$FC`/`$FD` ARM `$B5`/`$4A` | `$FE` SWAP (only after BOOTLOCK) | `$FF` COMMIT.

Blit transforms: 0 RAW, 1 TEXT (row from reply), 2 FIELD (10x10 to ten rows), 3 HULLS, 4 SEA, 5 CELL, 6 PAINT, 7 PATH (path buffer to row), 8 TCELL (one char, dst = row x 12 + col; x 36 on the kernel), 9 CARD (five cards from `hand[11]`: rank in `23456789tjqka`, suit `hdcs`, `??` hole card), 10 PFCLR, 11 PFIELD, 12 PFHULL, 13 PFCELL, 14 POKE (one byte into the planes, 0-767: the one cartridge memory the console can read back), 15 PATHPOKE (`cnt` bytes of a path buffer into the planes), 16 PFTILE, 17 PFTCELL, 18 PATHTILE, 19 MULEMAP, 20 K36, 21 K36BG, 22 K36GLYPH. 20-22 do nothing unless the image is a client (21 and 22 nothing while the kernel is off); BLITGEN changes all the same. **A blit is single-slot: wait for BLITGEN to change before the next.**

BOOTLOCK is honoured only once an image is staged (BOOT_STATE 2); SWAP only once BOOTLOCK was honoured. On the cartridge a firmware update doesn't need BOOTSEL (the ESP32-S3 drives RUN and BOOTSEL itself); the doorbell is for a developer at a bench.

## Battleship

`fujinet-battleship/atari2600`, as of `2f8bed3`: a 6502 client for the FujiNet Battleship server in the binary wire format (`?bin=1&v=2`) the Intellivision, Astrocade, Arcadia and Channel F clients share. It runs on the **36-column kernel**: every board at the table on screen at once, the cells drawn as the client's own **glyphs**, full names, a fleet per seat, the server's own words; a table list, a placement screen that rolls you a fleet, and a menu on the RESET switch. 32K: **ten banks** of code and the fixed half. Sources are in `listings/battleship/`.

**The screens.** A row has one ink and one background, so a cell is its shape: sea a dot, miss a cross, hit solid, your hull an outline. The cursor is a crosshair that blinks on small boards and four corners on the big one. Two seats (the AI table): the enemy's board big on the left (a cell a whole column pair and row), yours small on the right with both fleets under it. Three or four seats share the screen in quadrants, you bottom left; a small board's character is a column of two board rows, so a board is five text rows.

**The glyphs.** `tools/mkglyphs.py` writes `build/boardglyph.inc`; the cold start hands all seventy to the cartridge in one `FB_K36GL` blit. A small cell uses one column of a pair, so it has two sides, and the pair's XOR lets it sit beside anything. Codes: `$80`-`$9F` small cells (side x 16 + upper x 4 + lower), `$A0`-`$AF` small cursor, `$B0`-`$B3` fleet pips, `$B4`-`$B9` big cells, `$BA`-`$C5` big hulls. A cell is read out of the field in the reply window and turned into a code as it is sent (`board.inc`); hulls are worked out from the five placements as two 16-bit row masks each time a row of your board is composed.

**Controls.** Stick: move the ship / the cursor. FIRE: ready up (lobby), keep the ship (placement), attack (play). SELECT: poll now (lobby, play), rotate (placement). RESET: the menu (placement, play: resume, how to play, leave). On the table list FIRE joins, SELECT changes your name, right lists again. LEAVE sends `/leave` then a fresh `/tables`.

**Ten banks and a tail.** Fifteen 2K banks and the fixed half, 32,768 bytes; ten real, the rest stubs back to bank 0, because banks `$0F` and up belong to the kernel while it is on. Bytes: 0 `bslobby` cold start, kernel, colours, glyphs, table list (1,986); 1 `bsgame` cursor, blink, clock, a shot (1,303); 2 `bsnet` one request with the picture up (1,506); 3 `bsmenu` (1,023); 4 `bsname` keyboard and username (1,443); 5 `bsplace` the roll, ships (1,837); 6 `bscomp` reply class, cues, rows (2,025); 7 `bsquad` three or four seats (1,676); 8 `bsduo` two seats (2,017); 9 `bsplscr` the placement screen (1,297). The tail holds the trampoline, `KGO`, transport, text primitives and frame engine, all but eight of its 220 bytes. Entry codes in `BSENT`. Zero page `$80`-`$BF`, cells shared by moment of use.

- **Transport.** `APICALL` is a whole round trip: close the last connection, open this one, STATUS until enough has arrived and two readings agree, READ, check the length against what the header implies. A failure after the READ doesn't close. Every step goes through `NPGO`, which launches and draws a frame per poll, one before its first look.
- **URLs** are streamed into TX with nothing assembled in RAM; server, table id and name live in path buffers. `/tables` = `tables?bin=1`; `/state` = `state?table=<id>&player=<name>&bin=1&v=2`; `/ready`; `/place/P,P,P,P,P` (`pos + 100 x dir`); `/attack/P` (0-99); `/leave`. A staged move replaces the next `/state` poll.
- **The state record** stays in the window; `VALID8` checks the length first (tables any; lobby 59 + 10 per player; placement 49; play 49 + 115 per player; four players 509 bytes, so the second slice is never needed).
- **Every frame is 262 lines, none blank.** A reply is composed in steps, an eighth of a row each (three or four cells), each waiting for the room its worst case needs. Measured in Stella: no step may ask more than about 28 timer ticks (about 30 are left); a step that asks more never starts (the game-over screen once composed forever). A cursor move, tick or blink is a cell or two through `FB_TCELL`.
- **Placement** opens on a rolled fleet, one candidate a frame when there's room; the stick moves each ship; five FIRE presses accept. The overlap test works in rows and columns and refuses with a tone and `SHIPS CAN'T OVERLAP`, so a refused `/place` never happens.
- **Sound**: one TIA channel, a script engine stepping once a frame, twelve cues numbered so each bank's are a prefix (`SNDLAST`); every bank that steps cues carries all scripts.
- **Checked in Stella** by FujiNet Go 2600's session library driven headless against a local server in a private network namespace: two- and four-seat games, a game the server ends, the menu, a cold start with no name, placement; every cell decoded and compared, every frame counted, every blank frame caught by a breakpoint. Build gates: `checkdefs.py`, `checkbanks.py`, `mktail.py`, `checkrom.py` (data passed from the listings by `tools/dataranges.py`).
- **Traps paid for**: a step too big can never start; the old roll stacked ships (`pos + 100 x dir` taken as the bow's cell); skipping twelve rows one test at a time costs a blank frame a poll; the kernel draws a glyph's lines on alternate frames, so two frames across a change mix; `checkrom.py` reads `CPX zp`/`CPY zp` operands as opcodes (an operand `$91` is a false indirect store); Stella draws pairs on an even eight-pixel pitch from pixel 8.

## CONFIG

`fujinet-config/atari-2600`, as of `fbb9f30`: the cartridge's own program, baked into the firmware and served the instant the console starts fetching (at power-up there is no network). A standalone client: the shared CONFIG core assumes a keyboard, four device slots and kilobytes of buffers. Parity with the Intellivision's (WiFi, host slots, browsing, copy, the Game Lobby, boot) on a console with no text mode, through the **36-column kernel**. Sources are in `listings/config/`.

| Bank | Screen | Keys |
|---|---|---|
| 0 | host slots | up/down move, FIRE mounts and browses (on GAME LOBBY, boots the Lobby), SELECT the menu |
| 1 | browser | up/down move, left/right page, left at page 0 goes up, FIRE descends or boots, SELECT the menu |
| 2 | adapter info, copy | FIRE or SELECT back; the copy returns by itself or on FIRE |
| 3 | keyboard | stick moves the grid, FIRE types, SELECT the menu |
| 4 | WiFi | up/down, FIRE picks a network, SELECT skips |
| 5 | boot | a progress bar; FIRE dismisses a failure |
| 6 | action menu | up/down, FIRE chooses, SELECT closes |

Seven 2K banks and the fixed half: a 16K image; each bank has its own library; the tail holds the trampoline, cold stub, sound and frame engine with eight bytes to spare.

- **What a row can say.** Colour is by row from the bank's `RCOLTB`, the render store's attribute. The cartridge colours the title strip and draws the selection bar behind the lowest row with `>` in column 0 (a cursor is two `FB_TCELL`s; an open menu's `>` lower down wins). A too-long name scrolls after about a second, bouncing and pausing at each end. SELECT menus: hosts INFO, RENAME, WIFI; browser UP DIR, FILTER, INFO, COPY, COPY HERE; keyboard ACCEPT, CANCEL, CLEAR. The Lobby is a GAME LOBBY row under the eight slots and boots `ec.tnfs.io/atari2600/lobby36.a26`.
- **Almost nothing in RAM.** All four path buffers are used: 0 working directory (SSID during WiFi setup), 1 filter (passphrase), 2 a pending copy's source, 3 the edit scratch. `SEED` copies the selected buffer into the scratch, `COMMIT` copies it back, cancel is neither. The cold start empties all four. Buffer 0 already holds the full path to boot (the browser appends the filename; on failure `POP` drops it).
- **The keyboard.** 32 columns x 3 rows = 96 cells = ASCII 32-127: `ch = 32 + row x 32 + col`, last cell backspace. No shift, no paging. The cursor is a `^` on the line under its row (colour is per row). Typed text is shown through a PATH blit.
- **The boot screen**: the progress bar is the kernel's *band*, a playfield mask the 6507 keeps in two zero-page bytes and opens from both sides as BOOT_PCT rises (the cartridge can't rebuild kernel code while a transaction is out). The boot ends with a sound cue, C E G C, which is BOOTLOCK's gap. CONFIG's stub then clears the TIA and RAM.
- **Building and baking**: `make` gives `build/config.bin`, 16384 bytes; it fails a bank past `$17FF` and prints each bank's headroom. Bake with the firmware's script: `FUJI_CLIENT=.../build/config.bin FUJI_CLIENT_ORIGIN="fujinet-config atari-2600 at fbb9f30" ./build-cart.sh --bake` (in `fujinet-firmware/pico/atari-2600`), which writes `firmware/baked/fujiconfigrom.h` for a firmware PR; FujiNet Go 2600 takes the same file into its Stella.

## Things that cost real time

- **The milestones**: M0 the cartridge-composed display (raster decoded back, 756 of 756 plane bytes); M-novel the write-sampling model (a host test, since MAME can't test it); M1 mailbox round trip and reset survival; M2 network boot, byte-identical; M3 directory browser; M4 firmware, ESP32 board, CI; M5 the real mappers (nine schemes against MAME's handlers, 200,000 fuzzed accesses each); M6 soak (thirteen synthetic cartridges, every bank byte-compared); M7 CONFIG and Battleship.
- **Mailbox design**: sixteen pages for everything (REGDATA/DATA aren't console addresses; the reply is 512; claim and vectors live in the fixed half). A read of a write port is a write, so arm/commit stays. The 6507 has no interrupts: the check is a proof. A bank-switch hotspot returns the OLD bank's byte. Banking is a pointer swap, never a copy (a memcpy passed every test in MAME). UA and FE switch below A12. Size detection needs more than the size: the adapter now reads the code's signatures in MAME's order, and a `.cfg` hint must be spent on its own image. A blit is single-slot (BLITGEN; TEXTGEN for rows). The equates drift (`$1C00` vs `$1D00`): `checkdefs.py`. Equates and code go in different include files.
- **The display**: the seventh GRP write, the VDELP drain, the LDX-versus-TSX cycle; three glyph pairs redrawn; harnesses compare rendered forms.
- **The first programs**: READ_DIR_ENTRY maxlen 30; SET_DIRECTORY_POSITION is one word; never read past `$7F,$7F`; 256-byte payloads exactly; the appkey's reserved byte; the swap stub's AUDV and SWACNT/SWBCNT stores. In Battleship: the trampoline's stack leak; a bank's scratch aliased the settle loop's counter; a fleet did not fit in one overscan; a seam line past cycle 76 costs a second scanline; the four-seat recompose was three lines too long, hidden because the frame test ran at two seats.
- **On the real cartridge** (November and December 2026), what no emulator could find:
  - Every booted game came up black: the swap copied seven kilobytes inside seven console cycles. Now the bus core swaps only the top page and bank in those cycles.
  - A game's `$1D00`-`$1EFF` were never driven and Super Chip writes were lost: a game now has its own bus loop.
  - A division in the bus path broke every banked game: a bank switch rebuilt 32 block pointers with a divide, about 640 RP2354A cycles. Layouts are now built once before the swap and a switch sets one pointer. Time the switch as well as the read.
  - E7 games needed a read path of 128-byte blocks with no calls.
  - A client booted from CONFIG was black: no repaint left MAGIC at 0. The cartridge now repaints for every client it boots.
  - Snow White reads RAM it never wrote: CONFIG's stub now clears RAM and TIA.
  - WiFi setup never sent its SSID: a path operation in the bus loop ate a fetch's half microsecond. Path jobs now run in the gaps.
- **The 36-column kernel**: MAME's TIA misdraws the first two columns (judge in Stella); the demo's `ENAM0` start leaves a stray dot (use `ENAM1`); `NEWFRM` must keep X and Y because `FNFCHK` ends in it; reading `INTIM` past zero clears the flag a frame waits on (a 213-line frame with no VSYNC: test `TIMINT`); a step that asks for more room than a blank has never starts; **firmware without the kernel** jumps into a bank that isn't there: a client needs fujinet-firmware from December 2026 (`bddc0aa42`) on, or FujiNet Go 2600 0.13.0.
- **This edition's**: the twelve-column library's frame is 263 lines; the BASIC build vouched for every indirect store; `$1F14` is the hybrid tag; the first edition's "press RESET and the sequence survives" worked only because MAME's reset key restarts the 6507; a FUJI command one parameter short (or an N: file operation with none) stops the adapter and FujiNet Go with it; MAME counted two rows fewer under batari Basic's playfield; bB places `include`d files in bank 1, so a hybrid's minikernel must be `inline`.
- **batari Basic**: 4K puts the vectors on the status page (`set romsize 2k` is the answer); a non-`const` value is a memory load; a playfield under 120 lines wraps the timer (`pfrowheight` 6, not 5); three rows between frames make a 268-line frame, a row per frame does not.
- **MAME**: `SDL_VIDEODRIVER=dummy`; run from its own tree; one BoIP client; anchor the `pkill` pattern; its Lua binds no beam position or cycle counter; re-apply the grafted device after every shared-source edit; without symbol prefixing the Arcadia, Astrocade and 2600 devices link one `fujimail_paint()`.

## Trouble shooting

| Symptom | Probable cause and remedy |
|---|---|
| `checkdefs` fails before anything assembles | an equate no longer matches `fuji_mailbox.h`: fix the equate, never the check |
| `checkrom`: RMW or indirect store on the control pages | replace with a plain store; in BASIC an arithmetic assignment to a mailbox name |
| `checkrom`: image size | must be (N+1) x 2048 and 4K, 8K, 12K, 16K, 32K or 64K: pad the bank count |
| `checkrom`: a hybrid's reset vectors differ | every bank's RESET must be one tail address with the same sixteen bytes; bB's hybrid build fixes it |
| `checkrom`: code in a hybrid's last bank `$1800`-`$1F0F` | it ran into the mailbox's half; in bB end the last bank below `$F800` |
| `checkrom`: false `STA (zp),Y` in data or after `CPX`/`CPY zp` | pass the table as `--data` or write the compare another way |
| Every `JSR` into the library lands at `$0000`-`$01FF` | `fujilib.inc` included before the `ORG` |
| A bank assembles, size is right, code past `$17FF` is gone | `p2bin` truncates silently: check the listing (`checkbanks.py`) |
| bB: "Origin Reverse-indexed" / "EQU: Value mismatch" / unresolved symbol | over 2K (trim) / a `dim` or `const` redefines a kernel or header name / a name in no header |
| No `F`,`N` at `$1F09` | no cartridge or an emulator without it; just after a boot poll a little before giving up |
| FLAGS bit 1 clear | the claim isn't at (size - 2048) + `$710` |
| Nothing ever completes | the gate is closed, or the control page is one page off |
| ERR = 2 on every transaction | BASIC: a value without a `const`; asm: NPARAM mismatch |
| ERR = 2 then 1 after one command; or FujiNet Go stops | a FUJI command or N: file operation sent short of a parameter stopped the adapter |
| ERR = 1 | the USB link is down; the cartridge waits 3 s for it after an adapter restart |
| NAK with ERR = 0 | the adapter refused: parameter shape, short 256-byte payload, undispatched command, unmounted host |
| First transaction after a restart ignored | SEQ from a RAM counter; use ACKSEQ+1 |
| The RESET switch does nothing | it is bit 0 of `SWCHB`; the program decides what it means |
| The reply changes under the program | something launched a transaction or selected a slice |
| Wrong glyphs in wrong columns | the positioning constants were changed (`RNOP` 16, `R3` 1, `HM0` 15, `HM1` 0) |
| Last row repeats below the text | VDELP toggled instead of GRP0/GRP1/GRP0 |
| A row shows part of the previous row | the next row was composed before the render landed: wait for TEXTGEN |
| One character stale after a blit | two blits without waiting for BLITGEN |
| Picture rolls (BASIC) | frame != 262: fewer rows, `pfrowheight` 6, `noscore`, a row per frame; once on a screen change = too much composing between frames |
| 36-column: the first frame crashes into nothing | wait for BLITGEN after turning it on, or the firmware predates the kernel |
| 36-column: a stray dot beside the first character | the stack started on `ENAM0`; start every frame on `ENAM1` |
| 36-column: a row's text is invisible | its colour is the background's; attribute 0 keeps the old colour, black is `$01` |
| 36-column: the bar is on the wrong row or none | it is the lowest row from row 2 down with `>` in column 0 |
| 36-column: columns 0-1 look wrong | MAME misdraws them; look in Stella |
| 36-column: blank frames in bursts | work ran past the mark: split it, call `FNFCHK` in long loops |
| 36-column: a frame 213 lines long with no VSYNC | `INTIM` read after zero: test `TIMINT` |
| 36-column: a bank jump lands in the kernel | your banks `$0F`-`$1D` can't be reached while it is on |
| Hybrid runs as a plain game, no mailbox | the tag isn't at `$1F10` of the last bank, or the image is the wrong size |
| Hybrid: every store to the mailbox ignored | it ran from a bank other than the last, or never did `FNARM` |
| Hybrid: a boot or 36-column screen refused | a hybrid can't do either |
| Hybrid bB: text rows are garbage | the minikernel went in with `include`: use `inline` in the last bank |
| OPEN ok, STATUS empty / half a page | read STATUS until two agree; devstatus != 1 is the HTTP error |
| A URL from a path buffer fails | emitted padded: use the raw emit |
| Screen blank after a READ | CLOSE sent after the READ |
| A count compare wrong past 127 | a signed branch: compare through the carry |
| MOUNT_IMAGE NAK, BOOT_ERR 1 or 4 | over 64K, or staging busy (a hybrid boots nothing) |
| MOUNT_IMAGE ACK, BOOT_STATE `$80`, BOOT_ERR 3 | the cartridge doesn't run the board |
| BOOT_STATE still 0 after MOUNT_IMAGE | nothing was pushed: not a cartridge image |
| The swap does nothing, program starts over | BOOTLOCK not committed, or before BOOT_STATE 2, or no gap after it |
| Booted game screams / no joystick | the stub forgot AUDV0/1 or SWACNT/SWBCNT |
| A game runs the wrong banks | the adapter named the wrong board: add a `.cfg` with `mapper=` |
| Works from CONFIG, not from your boot | it reads RAM it never wrote: clear RAM and TIA after the swap |
| Mailbox dead after the boot | as it should be: the image has no claim |
| `vcsprobe` won't link / nothing answers on the bench | desktop not built with `-DFRONTEND=none` (`DESK`); `RUNTIME` not a release's `usr/`, or no SD card (`sd.sh`) |
| A 36-column screen is half its glyphs | one frame captured: use `V` and merge two |
| Server says "starting in 2" forever | the run isn't real time; the server's clocks are wall clock |

## Sources of truth

| Source | Revision |
|---|---|
| `fujinet-firmware` master, `pico/atari-2600` (mailbox spec `firmware/include/fuji_mailbox.h` and `pico/common/include/fuji_mailbox_proto.h`; `vcs_k36.c`; boards `vcsmap.h`, `vcs_cart.h`, `vcs_hybrid.c`; `testrom/`; `tools/checkrom.py`, `checkdefs.py`) | `4c73a6ef7` (the F6/F4 hybrids) |
| `fujinet-firmware` adapter (`include/fujiCommandID.h`, `lib/device/fujiDevice`, `NDevice`, `fujiClock`, `rs232`, `lib/media/rom/Atari2600Mapper.cpp`) | master `511dfeebe` |
| FujiNet Go 2600 | v0.14.0: Stella fork `924420645`, FujiNet runtime `4c73a6ef7` |
| Battleship server | servers `3d20393`, fujinet-game-system/battleship |
| `fujinet-battleship/atari2600` | `2f8bed3` (first edition's board kernel `b59ec45`, in `listings/pfboard/`) |
| `fujinet-config/atari-2600` | `fbb9f30` |
| `fujinet-lobby` | `4e1cf75` |
| `fujinet-5cardstud` (the Lobby's hand-over) | `6986aa7` |
| `batari-Basic` | v1.9, source `efd6dcd` |
| Macroassembler AS | 1.42 Bld 306 |
| `dasm` | 2.20.16 |
| Typst (the PDF) | 0.15.1 |

Further reading: the FujiNet Atari 2600 Owner's Manual (the cartridge and CONFIG, for a player), the Theory of Operation of the Atari 2600 FujiNet cartridge, the FujiNet Network Protocol Handbook, the FujiNet Platform Bring-Up Guide, and the programming guides for the Intellivision, Bally Astrocade and ColecoVision (the same mailbox on the siblings).
