#import "../lib.typ": *

= Maintaining Your FujiNet Cartridge

Your FujiNet cartridge should bring many years of enjoyment. To keep it in
good working condition, please remember the following points:

#grid(columns: (1fr, 1fr), column-gutter: 14pt, [
- Always turn the console’s POWER OFF before putting the cartridge in or
  taking it out.
- Do not try to force the cartridge into the console.
- Do not push anything into the three small service holes on the cartridge.
- Push the memory card straight in and let it spring straight out. Do not
  pry at it.
], [
- Use only a USB-C phone charger or a computer’s USB port in the USB-C
  socket.
- Do not spill liquids on the cartridge or pour them into the console’s
  slot.
- Do not drop the cartridge or leave it in great heat.
- Clean the outside of the cartridge with a soft, slightly damp cloth.
])

== Keeping FujiNet Up to Date

FujiNet’s firmware -- the programs inside the cartridge -- is improved all the
time. New versions are announced at *fujinet.online*. Each one is a single
file, *fujinet-FUJIVERSAL-ATARI5200* and the version number, loaded with
the *FujiNet Flasher* program on a computer, through a USB-C cable in the top
of the cartridge.

#steps(
  [Take the cartridge out of the console, and plug it into the computer.],
  [In the FujiNet Flasher, choose the new file and load it.],
  [Put the cartridge back, and turn the console on. The first time, the
   network chip passes the new firmware on to the game chip, so it may take a
   few seconds longer than usual to start.],
)

#important[Loading new firmware can clear the settings kept inside the
cartridge. With a memory card in its slot, FujiNet keeps a copy of your hosts
and WiFi settings on the card and puts them back by itself. Without one, write
them on the My FujiNet page at the back of this manual first.]

#note[If a 128K game goes black at the start, or M.U.L.E. or FujiBarrage
never gets past a dark screen, load the newest firmware: early cartridges were
too slow to change a Super Cart’s pages.]
