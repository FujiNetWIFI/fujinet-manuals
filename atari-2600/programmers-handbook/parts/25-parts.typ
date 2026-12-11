#import "../lib.typ": *
= Parts List

Everything in this handbook is transcribed from these, at these revisions. When ordering repair parts, always include the part number.

#sect[The cartridge]

#dotdef(
  ([The cartridge firmware, its mailbox and tools], [fujinet-firmware master, pico/atari-2600 at 4c73a6ef7 (the F6/F4 hybrids)]),
  ([The single source of truth], [firmware/include/fuji_mailbox.h, pico/common/include/fuji_mailbox_proto.h]),
  ([The 36-column kernel's generator], [firmware/src/vcs_k36.c]),
  ([The boards], [firmware/include/vcsmap.h, vcs_cart.h, vcs_hybrid.c]),
  ([The client library and test programs], [testrom/fujinet.inc, fujilib.inc, fujidisp.inc, vcs.inc, fujitest.asm, fujihyb.asm]),
  ([The static check and the equate check], [tools/checkrom.py, tools/checkdefs.py]),
  ([The font], [tools/vcsfont.py]),
  ([The MAME cartridge device], [emu/fujinet.cpp, emu/apply.sh]))

#sect[The adapter]

#dotdef(
  ([FujiNet firmware], [fujinet-firmware master 511dfeebe]),
  ([The command ids and device ids], [include/fujiCommandID.h, fujiDeviceID.h]),
  ([The FUJI device's handler table], [lib/device/fujiDevice/fujiDevice.cpp, and its mixins]),
  ([The N: device], [lib/device/NDevice/NDevice.cpp]),
  ([The clock], [lib/device/fujiClock/fujiClock.cpp]),
  ([The RS232 devices], [lib/device/rs232/]),
  ([Board naming], [lib/media/rom/Atari2600Mapper.cpp]))

#sect[The bench]

#dotdef(
  ([FujiNet Go 2600], [v0.14.0: Stella fork 924420645, FujiNet runtime 4c73a6ef7]),
  ([The probe], [emu/stella/vcsprobe.c, against the desktop's session library]),
  ([The Battleship server], [servers 3d20393, fujinet-game-system/battleship, on 127.0.0.1:8080]))

#sect[The programs]

#dotdef(
  ([Battleship for the Atari 2600], [fujinet-battleship 2f8bed3]),
  ([CONFIG for the Atari 2600], [fujinet-config fbb9f30]),
  ([The Lobby for the Atari 2600], [fujinet-lobby 4e1cf75]),
  ([5 Card Stud for the Atari 2600, the Lobby's hand-over], [fujinet-5cardstud 6986aa7]),
  ([The first edition's board kernel], [fujinet-battleship b59ec45, in listings/pfboard/]),
  ([This handbook's examples], [fujinet-manuals/atari-2600/programmers-handbook/listings/]))

#sect[The tools]

#dotdef(
  ([Macroassembler AS], [asl, p2bin, 1.42 Bld 306]),
  ([batari Basic], [v1.9, source efd6dcd]),
  ([dasm], [2.20.16]),
  ([Stella], [in FujiNet Go 2600, as above]),
  ([Typst], [0.15.1]),
  ([fontforge, for the screen font], [20251009]))

#sect[Further reading]

#dotdef(
  ([The FujiNet Atari 2600 Owner's Manual], [the cartridge and CONFIG, for a player]),
  ([Theory of Operation of the Atari 2600 FujiNet cartridge], [how the bus core serves a fetch]),
  ([The FujiNet Network Protocol Handbook], [every scheme the N: device speaks]),
  ([The FujiNet Platform Bring-Up Guide], [how a cartridge like this one is made]),
  ([The FujiNet Programming Guides for the Intellivision, Bally Astrocade and ColecoVision], [the same mailbox on the siblings]),
  ([Stella Programmer's Guide, Steve Wright, 1979], [the TIA, from the people who built it]))

#v(1fr)
#align(center, text(size: 7pt, fill: gray)[LITHO IN THE FUJINET PROJECT])
