// D. INTRODUCTION TO HARDWARE (1978: "Introduction to Hardware", "Glossary of Terms",
// "48 Line BUS", "65V Machine Code PROM")
#import "lib.typ": *

#section("D", "Introduction to the card's hardware")

The card is made up of two small computers and the parts that join them to the
Challenger 1P.#ix("hardware")

The first, a Raspberry Pi RP2354B microcontroller, is the *bus controller*. It watches every
cycle of the computer's 6502 on J1, through buffers that turn the computer's 5-volt signals
into the 3.3 volts it works at. When the 6502 reads or writes one of the card's addresses, it
answers in time, as the 610's chips would: with its memory, with the 610's floppy interface,
or with the pipe to the FujiNet. J1 carries no reset line, so the bus controller knows the
computer has been reset when the 6502 fetches its reset address.#ix("RP2354B")

The second, an Espressif ESP32-S3, *is the FujiNet*. It joins your WiFi, reads the microSD
card, reaches servers, and keeps the disk images. When the computer reads a track from drive
A, the bus controller asks the FujiNet for the track, then plays it back to the computer at
the speed a real diskette turns: five turns a second.#ix("ESP32-S3")

The two talk over USB, on the card itself. The same USB-C socket that powers the card lets a
computer update the FujiNet's firmware, and the FujiNet's firmware carries the bus
controller's.

#part("The memory map")

What answers where, with the card in J1:#ix("memory map")

#ttable(columns: (1.35in, 1fr, 1.15in),
  [Address], [What], [Who],
  [\$0000-\$1FFF], [memory, 8K (4K on some machines)], [600 board],
  [\$2000-\$3FFF], [memory, block 1 (CONFIG's RAM 2000-3FFF)], [card],
  [\$4000-\$5FFF], [memory, block 2], [card],
  [\$6000-\$7FFF], [memory, block 3], [card],
  [\$A000-\$BFFF], [BASIC in ROM], [600 board],
  [\$C000-\$C003], [the floppy's 6820 PIA: drive select, head, index], [card],
  [\$C010-\$C011], [the floppy's 6850 ACIA: the data on the track], [card],
  [\$C200-\$C203], [the pipe to the FujiNet (see the Programmers Manual)], [card],
  [\$D000-\$D3FF], [video memory], [600 board],
  [\$D400-\$D7FF], [color memory, with a 630], [600 board],
  [\$D800], [the screen's layout and color (written only; Series II)], [600 board],
  [\$DF00], [the keyboard], [600 board],
  [\$F000-\$F001], [the cassette port's ACIA], [600 board],
  [\$F800-\$FFFF], [the monitor ROM: the D boot, the keyboard, the 65V monitor], [600 board])

The card's memory and floppy answer only while they are on (CONFIG's card screen) and not
held off by its switches. The pipe always answers.

#part("Glossary of terms")

#gloss("Boot")[(from "bootstrap") To start a computer from a disk: the ROM reads the first
track of drive A and runs it.]
#gloss("CONFIG")[The FujiNet's own program for the computer, which chooses the network, the
hosts and the disks.]
#gloss("Disk image")[A file that holds everything a diskette would: on the card, a .65D file
of 40 tracks.]
#gloss("Drive slot")[One of the FujiNet's eight places for a disk image. Slots 1 and 2 are
the computer's drives A and B.]
#gloss("FujiBus")[The language programs use to ask the FujiNet for things, sent through the
card's pipe.]
#gloss("FujiNet")[The network computer on the card, an ESP32-S3, and the free project that
makes it for many old computers.]
#gloss("Host")[A place where disk images live: the microSD card (SD), or a server.]
#gloss("Host slot")[One of CONFIG's eight places for a host.]
#gloss("J1")[The 600 board's 40-pin expansion socket, where the 610, or the card, plugs in.]
#gloss("microSD")[The fingernail-sized memory card the card reads disk images from.]
#gloss("Mount")[To put a disk image in a drive slot.]
#gloss("PIA")[(Peripheral Interface Adapter) The 6820 chip the 610 used to choose a drive
and watch the index hole; the card answers as one.]
#gloss("ACIA")[(Asynchronous Communications Interface Adapter) The 6850 chip the 610 used to
read and write the bits on a track; the card answers as one.]
#gloss("R/O, R/W")[Read-only: nothing can change the disk. Read-write: the computer can save
to it.]
#gloss("SSID")[A WiFi network's name.]
#gloss("TNFS")[(Trivial Network File System) The small file protocol FujiNet servers speak.]
#gloss("WiFi")[A wireless network. The FujiNet joins 2.4 GHz networks.]
#gloss("600, 610, 620, 630")[Ohio Scientific's boards: the computer itself; the accessory
board with memory and the mini-floppy interface; the bus expander; the color and sound board.]

#part("The J1 pin-out")

The card's J1 and J2 are numbered as the 600 board's J1, from Ohio Scientific's 610
schematic. There is no +5 volts and no reset on J1.#ix("J1", sub: "pin-out")

#ttable(columns: (0.5in, 1.25in, 0.5in, 1.25in, 0.5in, 1.25in),
  [Pin], [Signal], [Pin], [Signal], [Pin], [Signal],
  [1], [/IRQ], [15-20], [A3-A8], [32], [R/W],
  [2], [/NMI], [21-27], [A9-A15], [33], [BD7],
  [3], [DD], [28-30], [ground], [34], [BD6],
  [4-7], [BD0-BD3], [31], [Phi2], [35], [BD5],
  [8-10], [ground], [], [], [36], [BD4],
  [11], [(none)], [], [], [37-40], [ground],
  [12-14], [A2, A1, A0], [], [], [], [])

DD (data direction) is pulled low by whichever board is being read, to turn the 600 board's
data buffers round; the card pulls it low only while the 6502 reads one of its addresses.

#part("The FujiNet's web page")

The FujiNet has a web page of its own. On any computer, tablet or telephone on the same
network, type the FujiNet's address into a web browser: the IP on CONFIG's network screen
(#key("C")). The page shows the FujiNet's settings, its host and drive slots, and more; it can
put disks in the drive slots, too, without CONFIG.#ix("web page")

#part("Updating the firmware")

The FujiNet's firmware gets better all the time. Its board name for this card is
fujiversal-osic1p. Until that board joins the FujiNet releases, its firmware is built from the
fujinet-firmware branch osic1p-dev. Then, as for any FujiNet:#ix("firmware")

+ Plug the card's USB-C into a computer.
+ Flash the firmware with the FujiNet flasher.
+ That's all. The firmware carries the bus controller's too: the next time the card starts,
  the FujiNet brings the bus controller up to date by itself, once.
