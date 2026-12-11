#import "../lib.typ": *
= Install the Tools

Everything in this handbook was built and run on a Linux machine with the tools below. Nothing here needs a real cartridge: FujiNet Go 2600 runs Stella with a FujiNet cartridge model built from the cartridge firmware's own sources, and a FujiNet adapter in the same program. A program that works there works on the cartridge, with the one exception the handbook flags where it matters: emulation answers inside the store, and the cartridge answers a little later.

#sect[Macroassembler AS]

The assembly programs are written for Macroassembler AS (`asl` and `p2bin`), the assembler every cartridge bring-up in the FujiNet family shares. It assembles 6502 code, produces a listing, and `p2bin` turns its output into a raw image over an address range:

```
asl -q -L -i ../common netget.asm
p2bin netget.p build/netget.bin -r '$1000-$1FFF' -l 0
```

The handbook's assembly sources are in `listings/asm/`, the library they include in `listings/common/`, and `listings/asm/build.sh` runs the whole flow for every program: the equate check, the assembler, the image, the claim, and the static check described in Section 3. It finds the cartridge's tools in a fujinet-firmware checkout, `$FUJI_FIRMWARE`.

#sect[batari Basic and dasm]

batari Basic compiles BASIC to 6502 assembly and hands it to dasm. Install batari Basic from its repository, and dasm from `github.com/dasm-assembler/dasm` (any 2.20 release; `make` and copy `bin/dasm` somewhere on your `PATH`). batari Basic finds its own files through the `bB` environment variable, and its native build script is `2600basic.native.sh`:

```
export bB=$HOME/Workspace/batari-Basic
$bB/2600basic.native.sh hello.bas
```

The handbook's BASIC sources are in `listings/bas/`, and `listings/bas/build.sh` does the extra work a FujiNet program needs, which Section 9 explains: it prepends the constants, compiles, finishes the image (the fixed half of a client, or the tag of a hybrid), and runs the static check.

#sect[FujiNet Go 2600]

FujiNet Go 2600 is the desktop emulator of the FujiNet family for this console, for Linux, macOS and Windows. Its Stella carries the FujiNet cartridge (`CartFUJI`), which speaks the mailbox protocol from the cartridge firmware's vendored sources, and it starts a FujiNet adapter, the firmware's PC build, in the same process. With no cartridge loaded it boots CONFIG, as the real cartridge does.

- *Open Cartridge…* runs a program straight from disk, as if it were on the cartridge's SD card and had just been booted. Stella names the board, and a FujiNet client or hybrid is recognised by its claim.
- *Import Cartridge to SD…* copies a program to the adapter's SD card, where CONFIG lists it. Boot it from there to test the whole path.
- *Escape* reboots to CONFIG: the power cycle a booted game can't otherwise be undone with.
- *F12* opens the debugger. Its FujiNet tab shows every packet between the cartridge and the adapter, its BASIC tab steps a batari Basic program by its source lines, and its Prompt tab runs any Stella debugger command.

#sect[The handbook's bench]

The checks in this handbook ran headless, through a small program in `emu/stella/`. `vcsprobe` links FujiNet Go 2600's session and Stella core, loads a program (or boots CONFIG), and follows a script: joystick moves, console switches, waits, frame captures, frame lengths and the mailbox's status cells.

```
DESK=~/src/fujinet-go-atari2600-desktop emu/stella/build.sh
emu/stella/sd.sh
RUNTIME=.../fujinet-go-atari2600-0.14.0/usr \
  emu/stella/run.sh out/hello listings/asm/build/hello.bin w2000 Q3 vhello T
```

`build.sh` needs a desktop tree built with `-DFRONTEND=none`. `sd.sh` makes the bench's SD card. `run.sh` runs `vcsprobe` in a private network namespace with the adapter from a desktop release, and can start an HTTP server or a game server beside it. `Q3` reports three seconds of frame lengths. Every frame should be 262 lines; that is the only honest test of a display kernel. `T` prints the status cells. `tools/stellashot.py` turns captured frames into the screens printed here. The 36-column kernel draws half of each character per frame, so it needs two frames, which `V` captures.

#sect[MAME]

The firmware tree still carries a MAME cartridge device, `pico/atari-2600/emu/apply.sh`, and the handbook's MAME harnesses (`emu/*.lua`) still build. This edition doesn't use them to judge a program: MAME's TIA misdraws the first two columns of the 36-column kernel, even in its author's own ROM, where Stella draws every column right.

#note[Both emulators run the cartridge's work inside the store that asks for it, so a reply, a composed row or a blit is there by the next instruction. The cartridge does that work on another core, a few microseconds later. Every program here waits for the cartridge's counters, as Section 4 shows, so it works either way.]
