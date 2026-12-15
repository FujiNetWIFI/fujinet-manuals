#import "lib.typ": *

#chapter("Appendix", "The card in figures", label: <appendix>)
#ix("specifications")

#sect("Specifications")
#ztable(columns: (32%, 1fr),
  [Part], [Rev0],
  [Processor], [Raspberry Pi RP2354B, with 2 MB of flash, for the bus],
  [FujiNet], [Espressif ESP32-S3-WROOM-1, 16 MB of flash and 8 MB of PSRAM; Wi-Fi
    802.11 b/g/n, 2.4 GHz],
  [Storage], [microSD card slot],
  [Power], [USB-C, 5 volts; nothing from the Spectrum],
  [Sockets], [ZX Spectrum edge connector (underneath); through-port edge connector (at the
    back); USB-C; EAR, 3.5 mm; joystick, 9-pin, Atari kind],
  [Controls], [NMI and RESET buttons; switches +3, OFF and KEMP; four pin-holes],
  [Lights], [status (white: on the network; orange flicker: busy), and red (the card and the
    FujiNet are talking)],
  [Spectrum ports], [Kempston joystick 31 (1Fh); ZX Printer 251 (FBh); the card's own
    283Bh-2C3Bh (the Programmer's Manual)],
  [Size], [card 110 by 108 mm with its through-port; case 115 by 101 by 21 mm],
)

#sect("The edge connector")
#ix("edge connector")
The card's socket and its through-port carry the Spectrum's edge connector line for line.
This table is as you look down on the card with the Spectrum in front of it: position 1 is at
the left, and the upper row is the side of the Spectrum's circuit board with the chips on it.
Position 5 is the slot for the key. Where a line differs between models, the table says so.

#ztable(columns: (8%, 1fr, 1fr, 8%, 1fr, 1fr), size: 7.4pt, breakable: true,
  [Pos], [Upper], [Lower], [Pos], [Upper], [Lower],
  [1], [A15], [A14], [15], [/HALT], [VIDEO (48K); /ROM2OE (+2A, +3)],
  [2], [A13], [A12], [16], [/MREQ], [/Y; /DRD (+3)],
  [3], [D7], [+5V], [17], [/IORQ], [V; /DWR (+3)],
  [4], [/ROM1OE (+2A, +3)], [+9V], [18], [/RD], [U; /MTR (+3)],
  [5], [key], [key], [19], [/WR], [/BUSRQ],
  [6], [D0], [0V], [20], [-5V], [/RESET],
  [7], [D1], [0V], [21], [/WAIT], [A7],
  [8], [D2], [CLK], [22], [+12V], [A6],
  [9], [D6], [A0], [23], [12V AC (+3: -12V)], [A5],
  [10], [D5], [A1], [24], [/M1], [A4],
  [11], [D3], [A2], [25], [/RFSH], [/ROMCS],
  [12], [D4], [A3], [26], [A8], [/BUSACK],
  [13], [/INT], [IORQGE], [27], [A10], [A9],
  [14], [/NMI], [0V], [28], [RESET (+2A, +3)], [A11],
)

On the through-port every line is the Spectrum's own but one: A15 is high whenever the
Spectrum's A15 is, and also while the card is answering in place of the ROM, so that a
device plugged in behind sees those reads as reads of upper memory and keeps out of them.
