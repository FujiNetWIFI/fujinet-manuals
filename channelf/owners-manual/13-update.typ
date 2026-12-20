#import "lib.typ": *

#chapter("Updating the Cartridge", cols: 2, span: 1, label: <update>)[
The cartridge has two sets of firmware, one for each of its computers: the FujiNet's, which
joins the network and fetches programs, and the cartridge chip's, which talks to the console
and carries CONFIG. New firmware brings new features and fixes, and CONFIG comes with the
cartridge chip's.
#ix("firmware", sub: "updating")

#prelim[How a Channel F cartridge is updated is not settled yet.
  - The FujiNet's firmware for this cartridge is not yet among FujiNet's released firmware, so
    it cannot yet be loaded with the FujiNet Flasher program, as other FujiNets' can.
  - On the other FujiNet cartridges, the FujiNet updates the cartridge chip itself, by way of
    the cartridge's own wiring. The Channel F board has that wiring, but the firmware does not
    use it yet (FujiNet firmware issue 2534).

  Until both are done, a cartridge is updated by its makers, with the BOOTSEL, BOOT and EN
  pinholes and the USB-C socket, or the cartridge chip's test pads inside. This page will say
  how when it is.]

#sect("What the pinholes are for")
#ftable(columns: (22%, 1fr),
  [Pinhole], [Holds down],
  [BOOT], [the FujiNet's BOOT switch: held while the FujiNet starts, it waits for new
    firmware over USB-C.],
  [EN], [the FujiNet's reset.],
  [BOOTSEL], [the cartridge chip's BOOTSEL switch: held while it starts, the chip waits for
    new firmware.],
)
Use a straightened paper clip, gently. There is no need to touch them to play.
#ix("pinholes")
]
