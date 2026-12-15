// B. SETTING UP THE COMPUTER (1978: "Setting Up The Computer" to "Getting Up and Running")
#import "lib.typ": *

#section("B", "Setting up the computer")

So that you can get the card working as quickly as possible, we have provided detailed
instructions to assist you. Although a computer is a relatively rugged solid-state device, it
can still be damaged if you fail to observe the instructions. Better yet, read all of this
section before you turn on the computer. Once you are familiar with these procedures, you can
explore the rest at your own pace.

The information we'll cover concerns the following:

+ The card's parts: its sockets, switches, lights and buttons.
+ Where the card goes, in a Challenger 1P or beside a Superboard II.
+ Connecting the card to the computer's J1 with the ribbon.
+ Power, and the order to switch things on.
+ The keys the CONFIG program uses, and getting your computer "up and running".

#plate(image(IMG("c1p-system"), width: 100%), "The card and the computer", label: <fig-system>)

#plate(callouts(IMG("card-top"), aspect: 1868 / 1144, width: 6.0in, pad: 1.38in, (
  ("J1: the ribbon from the computer's J1", 0.093, 0.40, -0.04, 0.12),
  ("J2: a real 610 or 620, if you keep one", 0.256, 0.62, -0.04, 0.92),
  ("USB-C: the card's power", 0.649, 0.042, 0.50, -0.13),
  ("The bus controller (RP2354B)", 0.633, 0.49, 0.24, -0.13),
  ("Red light", 0.755, 0.433, 0.80, -0.13),
  ("Status light", 0.924, 0.265, 1.04, 0.06),
  ("S3 RST and S3 BOOT", 0.845, 0.306, 1.04, 0.27),
  ("The FujiNet (ESP32-S3)", 0.891, 0.528, 1.04, 0.52),
  ("microSD card", 0.86, 0.886, 1.04, 0.86),
  ("Reset", 0.550, 0.843, 0.36, 1.12),
  ("Bootsel", 0.614, 0.843, 0.52, 1.20),
  ("Switches: RAM, floppy (ON = forced off)", 0.695, 0.843, 0.74, 1.14),
)), "The card's parts", label: <fig-parts>)

#part("The card")

The card is about 5 by 3 inches (126 by 76 mm), with a hole at each corner for a spacer.
#figref(<fig-parts>) shows it from above, with its 40-pin sockets on the left and the USB-C at the top:

- *J1* takes the ribbon from the computer's J1. Its pins are numbered as Ohio Scientific
  numbers J1 on the 600 board.#ix("J1")
- *J2* is wired pin for pin to J1, so a real 610 or 620 can plug in behind the card on a
  second ribbon.#ix("J2")
- *USB-C* is the card's only power, and the way a computer updates its firmware.
- *The microSD card* holds disk images. Push it in until it clicks; push again to free
  it.#ix("microSD card")
- *The two switches* force the card's RAM, or its floppy interface, off: for a machine
  that keeps a real 610. ON means off. Leave both OFF otherwise.#ix("switches")
- *The status light* and *the red light* say what the card is doing (see "The Lights"
  below).
- *RESET* starts the whole card over. *BOOTSEL*, *S3 RST* and *S3 BOOT* are for firmware
  work; you won't need them unless someone helping you asks.

#part("Where the card goes")

Ohio Scientific mounted the 610 board inside the Challenger 1P's case, directly underneath
the 600 board; with the Superboard II it mounted directly over the circuit part of the board.
The card can go in either place, on spacers in its four corner holes, or simply sit beside
the computer on the table, as in #figref(<fig-system>). Wherever it goes, the ribbon must reach J1, the
USB-C cable must reach the card, and the card must not touch metal or the 600 board.

#only("Challenger 1P")[
Unplug the computer. Take off the case's cover as your service manual shows, and find the 600
board. If the card is to live outside, lead the ribbon out the back where the 610's disk cable
would leave the case. If it is to live inside, lead the USB-C cable out the same way, and
remember that the microSD card and the switches will then be inside too.
]

#only("Superboard II")[
The Superboard II is a bare board on your table, with its own power supply. Stand the card
beside it, or over the board's circuit part on spacers long enough to clear every part
beneath. Keep the card clear of the power supply's wires.
]

#part("Connecting the ribbon")

J1 on the 600 board is a 40-pin IC socket beside the 6502 microprocessor, marked EXPANSION
CONNECTOR on Ohio Scientific's parts layout. The ribbon joins it to the card's J1, pin 1 to
pin 1.#ix("J1")#ix("ribbon cable")

#figure(kind: image, supplement: none, caption: [Pin 1 at the notch, at both ends],
  grid(columns: 2, column-gutter: 0.5in,
    dip40("The 600 board's J1"), dip40("The card's J1")))<fig-pin1>

+ Switch off the computer and unplug the card's USB-C cable.
+ If a 610's ribbon is in J1, gently rock its plug out. You can plug that ribbon into the
  card's J2 later; see "Keeping a Real 610".
+ Find the notch at one end of J1. Pin 1 is the first pin to the left of the notch, as in
  #figref(<fig-pin1>). The card's J1 has its notch toward the USB-C edge.
+ Plug one end of the ribbon into the 600 board's J1 with its pin 1 at J1's pin 1. Most
  ribbons have a colored wire along pin 1's edge, and most plugs a small triangle at pin 1.
+ Plug the other end into the card's J1 the same way: pin 1 at pin 1.
+ Check that every pin went into its hole and none folded under the plug.

#warning[A plug turned end for end, or shifted a row of pins, puts the computer's signals on
the wrong pins. Check both ends again before you switch on.]

#part("Keeping a real 610")

#block(breakable: false)[
A 610 or 620 can stay with the computer: plug its ribbon into the card's J2. The card's RAM
and floppy then answer at the same addresses as the 610's, so one of them must be quiet. Set
the switches (ON means forced off):

#ttable(columns: (1.6in, 1fr),
  [The 610 has], [Set the card's switches],
  [memory], [RAM ON (the card's 24K stays quiet)],
  [the disk interface], [FLOPPY ON (the card's drives stay quiet)],
  [both], [both ON],
  [neither, or no 610], [both OFF])
]

CONFIG's card screen (Section C) shows what the switches are holding off, and what it can see
of a 610.#ix("610")

#part("Power")

The card takes its power from USB-C only; there is no power for it on J1. Use a USB charger
of 5 volts and 1 amp or more, or a computer's USB port.#ix("power")

#warning[Switch the card on before the computer. The card watches for the computer coming on,
and has CONFIG ready in drive A when it does.]

#sub[The lights]

#ttable(columns: (1.8in, 1fr),
  [Light], [Means],
  [status, white], [the FujiNet is on your WiFi network],
  [status, orange flicker], [the FujiNet is busy for the computer: a disk track, a program's request],
  [status, dark], [no network yet (Section C), or no power],
  [red], [the card has passed a request to the FujiNet and is waiting for its answer])

#ix("lights")

#part("The keyboard")

#figure(kind: image, supplement: none,
  caption: [The keys CONFIG uses most, in black],
  keyboard(dark: ("SHIFT LOCK", "BREAK", "RETURN", "ESC", "LINE FEED", "RUB OUT", "U", "D"),
    numbers: ("SHIFT LOCK": 1, "BREAK": 2, "D": 3, "U": 4, "RETURN": 5, "ESC": 6,
      "RUB OUT": 7)))<fig-keys>
#ix("keyboard")

+ #SHIFTLOCK -- a latching key: it must be in the down (locked) position, so the computer
  types capitals. BASIC and the ROM's prompt want capitals; CONFIG takes either.
+ #BREAK -- resets the computer and brings up the ROM's prompt, D/C/W/M ?.
+ #key("D") -- at the prompt, boots from drive A. In CONFIG, moves the bar down.
+ #key("U") -- in CONFIG, moves the bar up. #key("Line Feed") also moves it down.
+ #RETURN -- chooses, opens, or finishes what you are typing.
+ #ESC -- goes back. On CONFIG's slots, it mounts the drives and boots the computer.
+ #RUBOUT -- rubs out the last character you typed.

Wherever CONFIG shows a list, the number keys #key("1") to #key("8") jump straight to that
line. Every screen lists its keys along its bottom lines, so you need not learn them by heart.

#part("Getting your computer \"up and running\"")

#sub[Introduction]

These instructions will help you get your computer running with the card. Several of them
show keys you press, drawn as keys: #RETURN means press the key marked RETURN; do not type
the letters.

#sub[Before you power-up...]

+ Check that the ribbon is on the right pins at both ends.
+ Make certain that your video monitor or television is connected to the computer properly.
+ Check that the switches are both OFF, unless you keep a real 610.

#sub[Getting into CONFIG]

These instructions should be followed very closely. If, at any time, the computer or
television does not respond as indicated, turn off the power to both, and review all hook-up
procedures.

+ Plug in the card's USB-C cable. The status light comes on white once the FujiNet has joined
  your network; the first time, it stays dark until Section C.
+ Turn on the computer.
+ Turn on the television or monitor. After a short warm-up you will see the screen filled
  with random characters.
+ Check that #SHIFTLOCK is down, then press #BREAK. The prompt D/C/W/M ? appears in the lower
  left corner of the screen (#figref(<fig-prompt>)).
+ Press #key("D"). The computer boots from drive A, which the card has filled with CONFIG.
  In a few seconds CONFIG's first screen appears: the network list (Section C) the first time,
  the host slots after that (#figref(<fig-hosts>)).

#scr("prompt", "The ROM's prompt: D boots, C or W starts BASIC, M the monitor", width: 3.1in,
  label: <fig-prompt>)

#scr("hosts", "CONFIG's first screen, once the FujiNet is on the network", width: 3.1in,
  label: <fig-hosts>)

The card asks the FujiNet for CONFIG each time the computer is switched on. Pressing #BREAK
does not: it leaves the drives as you left them, so #BREAK then #key("D") boots the disk in
drive A again.#ix("CONFIG")#ix("BREAK")

#sub[Getting into BASIC]

BASIC is in the computer's ROM, as always. The card's memory makes it bigger:

+ Press #BREAK, then #key("C").
+ The computer asks MEMORY SIZE? Press #RETURN.
+ It asks TERMINAL WIDTH? Press #RETURN.
+ It replies 31999 BYTES FREE, then OK (#figref(<fig-basic>)).

#scr("basic", "BASIC, with the card's 24K: 31999 bytes free", width: 3.1in, label: <fig-basic>)

Without the card's memory (its RAM switch ON), BASIC finds only the 600 board's 8K and
replies 7423 BYTES FREE.#ix("BASIC")

#sub[Program example]

This program, the same as the 1978 Users Manual's first, shows the computer is working.
Type it exactly as shown, then #RETURN after each line:

#typed("10 PRINT \"HELLO, I'M ON THE NET!\"")
#typed("20 GOTO 10")
#typed("RUN")

The computer fills the screen (#figref(<fig-hello>)). To stop it, press #BREAK, then
#key("W"): a warm start, back to BASIC with the program still in memory. #key("C") would
start BASIC afresh and lose it.

#scr("hello", "The program example, running", width: 3.1in, label: <fig-hello>)
