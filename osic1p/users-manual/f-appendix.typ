// F. APPENDICES: CONFIG's keys, specifications, the card with no card; G. the index
#import "lib.typ": *

#section("F", "Appendices")

#part("Summary of CONFIG's keys")

#let keys(title, ..rows) = block(breakable: false, above: 1.2em, below: 0.6em, {
  text(weight: 700, upper(title))
  ttable(columns: (1.45in, 1fr), [Key], [Does], ..rows)
})

#keys("Everywhere",
  [U, D, LINE FEED], [move the bar up or down],
  [1 to 8], [jump to that line],
  [RETURN], [choose, open, or finish typing],
  [ESC], [go back; on the slots, mount and boot],
  [RUB OUT], [rub out the last letter typed])

#keys("Host slots",
  [RETURN], [open the host],
  [E], [edit the host (SD for the microSD card)],
  [P], [the drive slots],
  [C], [the network screen],
  [K], [the card's settings],
  [ESC], [mount the drives and boot drive A])

#keys("Drive slots",
  [R, W], [the disk under the bar read-only or read-write],
  [E], [eject it],
  [X], [eject them all],
  [P], [the host slots],
  [C, K, ESC], [as on the host slots])

#keys("Folders and files",
  [RETURN], [open the folder, or choose the disk image],
  [B], [up a folder],
  [, and .], [the page before, the page after],
  [F], [filter the names: \* for any letters, ? for one],
  [N], [a new disk image here],
  [C], [copy the disk image under the bar],
  [ESC], [back to the host slots])

#keys("Choosing a drive slot",
  [RETURN or R], [put the disk in, read-only],
  [W], [put the disk in, read-write],
  [E], [empty the slot],
  [ESC], [back to the folder])

#keys("Network screens",
  [R], [look again (the list); join again (the network screen)],
  [S], [choose another network],
  [K], [the card's settings],
  [any other key], [back])

#keys("Card settings",
  [1 to 6, RETURN], [change that line],
  [RETURN (KEEP THIS?)], [keep the new layout or color],
  [ESC, or wait], [undo it],
  [ESC], [back])

#part("Specifications")

#ttable(columns: (1.4in, 1fr),
  [Item], [Specification],
  [Computer], [Ohio Scientific Superboard II or Challenger 1P (Model 600 board), 8K of memory on the board for CONFIG],
  [Connection], [J1, 40 pins, by a straight-through ribbon with DIP-40 plugs; J2 for a 610 or 620 behind the card],
  [Memory], [24K, \$2000-\$7FFF, three blocks of 8K, each switched on and off by CONFIG],
  [Disk drives], [four (A to D), as the 610's mini-floppy interface: 6820 PIA at \$C000, 6850 ACIA at \$C010; 300 turns a minute],
  [Disk images], [.65D, 1 to 80 tracks; new disks 40 tracks (90K)],
  [Pipe], [\$C200-\$C203, to the FujiNet],
  [Processor speed], [the stock 0.98 MHz, and the 1.97 MHz speed-up],
  [Bus controller], [Raspberry Pi RP2354B, on J1 through 3.3-volt buffers],
  [FujiNet], [Espressif ESP32-S3, 16 MB flash, 8 MB PSRAM; WiFi 802.11 b/g/n, 2.4 GHz],
  [Storage], [microSD card],
  [Power], [USB-C, 5 volts; use a 1-amp charger or larger],
  [Controls], [RAM and FLOPPY switches; RESET, BOOTSEL, S3 RST and S3 BOOT buttons],
  [Lights], [status (white, orange), red],
  [Board], [126 by 76 mm, four layers, an M3 hole in each corner; no case in Revision 0])

#part("Trying it with no card")

FujiNet Go OSI is a desktop program for Linux, macOS and Windows that is a Challenger 1P with
the card in J1, its own FujiNet inside it. It runs the same CONFIG and the same disks as this
Manual, at github.com/FujiNetWIFI/fujinet-go-osi-desktop: a way to try the card before you
have one, or to get disks ready for it.#ix("FujiNet Go OSI")

#section("G", "Index", head: false)
#index-page()
