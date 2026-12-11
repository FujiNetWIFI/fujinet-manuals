#import "../lib.typ": *
= Unpack the Cartridge

The FujiNet cartridge for the Atari Video Computer System is a network adapter that plugs into the Game Program slot. Inside the shell are two computers on one board. An RP2354A microcontroller, running at 250 MHz, sits on the cartridge edge and does what a cartridge does: it answers the console's every fetch within the 838 nanoseconds the 6507 allows, and serves a 4K window of memory. Beside it, joined to it by USB, an ESP32-S3 running the FujiNet firmware carries the WiFi radio, the SD card, the status light, the network protocols and everything else a FujiNet does on every other computer it has been built for.

The console never sees the ESP32-S3. It sees sixteen pages of cartridge memory, and this handbook is about what is in them.

#sect[What you should have]

- A FujiNet cartridge, flashed from a `fujinet-FUJIVERSAL-ATARI2600-`_version_`.zip`. The zip carries both firmwares; the ESP32-S3 flashes the RP2354A itself when it starts.
- Or FujiNet Go 2600 for the desktop, version 0.14.0 or later: Stella with the FujiNet cartridge built in, and a FujiNet adapter running inside the same program. Every program in this handbook was verified there.
- Macroassembler AS, for the assembly language programs.
- batari Basic and dasm, for the BASIC programs.
- This handbook.

#note[There is no reset line on the Video Computer System's cartridge connector, and the console has no interrupts. Both facts shape everything that follows. The RESET switch on the console is a bit the program reads; it restarts nothing. Turning the console off is what the cartridge notices: it watches the cartridge port's +5V, and when it falls the cartridge starts over and serves CONFIG at the next power-on.]

#sect[How this handbook is organised]

Sections 3 through 9 are the machine: the window, the mailbox, the two text displays, the memory, the library and batari Basic. Sections 10 through 16 are programs, each in 6502 assembly and in batari Basic, and the two ways a bigger program is built: as a FujiNet client of up to 64K, or as a _hybrid_, an F6 or F4 game whose last bank keeps the mailbox. Sections 17 through 20 are the command reference: every command the adapter answers, and every operation the cartridge itself performs. Section 21 walks through Battleship, a complete networked game, bank by bank, and Section 22 does the same for CONFIG. The rest is what goes wrong, and how to tell when it is going wrong for you.

#sect[Changes in this edition]

The first edition, September 2026, was written against the cartridge's bring-up, on an RP2040 with a USB cable to an ESP32-S3, and checked in MAME. Since then the cartridge has become one board and its firmware has joined the FujiNet firmware's main line. What changed for a program:

- _The 36-column kernel._ The cartridge can write a whole text kernel as 6507 code and serve it as banks: fourteen rows of thirty-six characters, with lower case, a colour per row, and glyphs the program supplies. Section 6 is new.
- _Hybrids._ An F6 or F4 game, with or without a Super Chip, can keep the mailbox in its last bank and stay an ordinary bank-switched game everywhere else. Section 15 is new, with programs in both languages.
- _Boards._ The cartridge now runs 3F, E7, F0, F8SW (Snow White), DPC (Pitfall II) and Supercharger games, beside the boards it ran before. The adapter names a game's board, and the cartridge refuses one it can't run (Section 12).
- _The swap._ Booting a game swaps the image in seven console cycles, and a booted FujiNet client finds a freshly painted mailbox; a game booted from CONFIG finds the RAM and the TIA cleared, as at power-on (Section 12).
- _Commands._ The adapter's command set was rebuilt. RANDOM_NUMBER and UNMOUNT_HOST are new; a command sent with too few parameters now restarts the adapter; several network commands answer differently (Sections 11 and 17-19).
- _The bench._ Everything was rechecked in Stella, in FujiNet Go 2600; MAME is no longer used to judge a program (Section 2).
- _Corrections._ `$1F14` was a header the cartridge never read; it is now the hybrid's board tag, and a client leaves it alone. batari Basic's build vouched for every indirect store, the program's own included; it now vouches only for batari Basic's.
