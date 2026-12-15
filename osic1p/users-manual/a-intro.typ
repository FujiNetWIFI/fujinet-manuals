// A. INTRODUCTION AND UNPACKING (1978: "Warranty Card" and "Unpacking and Assembly")
#import "lib.typ": *

#section("A", "Introduction and unpacking")

#sub[Introduction]

Welcome to the world of networked personal computing! You now have a computer that was
technically impossible in 1978: a Superboard II or Challenger 1P that reaches past its own
case to an SD card, to the servers of other owners, and to the network beyond.

The FujiNet card plugs into J1, the 40-pin socket where Ohio Scientific's Model 610 accessory
board plugs in. It does the 610's work, and then some:

- *24K of memory* at addresses 8192 to 32767 (hex \$2000 to \$7FFF), in three blocks of 8K.
  With the 600 board's own 8K, BASIC has 31999 bytes free.#ix("memory")
- *Two disk drives,* A and B, answering exactly as the 610's mini-floppy interface answers.
  The ROM's D boots from them, and OS-65D, PICO-DOS and CP/M-65 run from them unchanged. The
  diskettes are files: disk images on the card's microSD or on a server.#ix("disk drives")
- *The FujiNet itself:* a small computer of its own, joined to your WiFi, which keeps track
  of the disk images, reaches servers, and answers programs that talk to it through the
  card. That is the subject of the companion _Programmers Manual_.#ix("FujiNet")

This information outlines how to set up the card, how to work its CONFIG program, and how
to keep your programs on its disks. Please follow these instructions carefully, preferably
before you plug anything in. You'll then be assured an up-and-running system with a minimum
of problems.

#sub[What you will need]

- The FujiNet card.
- A 40-wire ribbon cable with a 40-pin DIP plug at each end, wired straight through (pin 1
  to pin 1). The 610's own cable is one; any DIP-40 plug-to-plug jumper is another. Keep it
  short.#ix("ribbon cable")
- A USB-C cable and a 5-volt USB charger of 1 amp or more. J1 carries no power for the card,
  so the card brings its own.#ix("power")
- A Superboard II or Challenger 1P whose 600 board has all 8K of its own memory. CONFIG
  loads at address 4096 and needs memory from there up; a 4K machine can still boot a DOS
  from the card (see Section E, Hint 9).
- Your video monitor or television, hooked up as the 1978 Users Manual describes.
- A WiFi network to join, and its password.

#sub[Shipment external check]

Look the card over before you begin. Its two 40-pin sockets should stand square, every pin
straight, and nothing should rattle. If it has been bent or broken in shipment, keep the
packing and say so to whoever sent it.

#sub[Handling the card]

The card is a bare circuit board: Revision 0 has no case of its own. Hold it by its edges.
Its parts are sensitive to static electricity, the kind that sparks from a fingertip on a dry
winter day.

#warning[Never plug or unplug the ribbon with the computer or the card switched on. Touch
a grounded metal object before you handle the card, and keep it off carpet and plastic
bags. Damage from static or from plugging in with the power on is not something a card can
recover from.]

#sub[About the screens in this manual]

The screens in this Manual are the computer's own: every dot is drawn from a capture of its
video memory, in its own characters. A Challenger 1P shows 24 lines of 24 characters on an
ordinary television. A Series II machine can also show 12 lines of 48 narrower characters,
and CONFIG uses either; Section C shows how to choose.#ix("screen layouts")
