// E. GETTING HELP AND TROUBLESHOOTING HINTS (1978: "Warranty", "Troubleshooting Hints")
#import "lib.typ": *

#section("E", "Getting help and troubleshooting hints")

If you encounter any difficulty in the procedures in this Manual, first refer to these
troubleshooting hints. If they do not help, the people who make FujiNet will: see "In Case
of Difficulty" at the end.#ix("troubleshooting")

#sub[Troubleshooting]

+ *Nothing on the screen at all.* Check the video connections as your 1978 Users Manual
  describes. Then switch off, unplug the ribbon from the 600 board's J1, and try the computer
  alone: if it works without the card, the trouble is in the ribbon or the card.
+ *Random characters that #BREAK won't clear, or a computer that runs wild with the ribbon
  in.* Switch off the computer, then the card. Check pin 1 at both ends of the ribbon, and
  every pin in its hole (Section B, "Connecting the Ribbon"). Check that the card was powered
  before the computer.
+ *D/C/W/M ? comes up, but #key("D") does nothing.* The card isn't serving drive A:
  - Its status light and red light are both dark: plug in its USB-C cable, then switch the
    computer off and on.
  - Its FLOPPY switch is ON: set it OFF, unless a real 610's disk interface is fitted.
  - Its floppy drives were turned off on CONFIG's card screen, so CONFIG can't load. Press
    #BREAK and #key("C"), answer MEMORY SIZE? and TERMINAL WIDTH? with #RETURN, and type
    #tt("POKE 49665,72") and #RETURN. That tells the card to turn its floppy on, now and for
    good. Then #BREAK and #key("D").#ix("POKE 49665,72")
+ *R: CARD RAM ON at the top of the screen.* CONFIG needs the card's memory, and some of it is
  turned off on the card screen. Press #key("R") and CONFIG turns it all on, then loads.
+ *NEEDS RAM AT \$2000.* The card's RAM switch is ON, holding its memory off. Set it OFF (or,
  with a real 610 that has memory, check that the 610 is plugged into J2 and powered).
+ *CONFIG shows the network list every time, or never finishes CONNECTING TO.* Check the
  password: capitals and small letters differ. The FujiNet joins 2.4 GHz networks only; if
  your router has a separate 5 GHz network, choose the 2.4 GHz one.
+ *SLOT 1 DID NOT MOUNT, or A DRIVE DID NOT MOUNT.* The disk image is gone, renamed, or on a
  host that can't be reached now. Choose it again from its host, or eject the slot with
  #key("E").
+ *OS-65D says ERR \#4 when you save.* The disk is in read-only. On CONFIG's drive slots,
  put the bar on it and press #key("W") (and make it a working copy first).
+ *NEEDS AN 8K C1P.* The 600 board has only 4K of memory, and CONFIG needs 8K from address 0.
  Fill out the 600 board's memory, or skip CONFIG: put your disks in the drive slots from the
  FujiNet's web page (Section D), then #BREAK and #key("D"). OS-65D boots from the card on a
  4K machine.#ix("4K machine")
+ *BASIC says 7423 BYTES FREE.* The card's memory is off: its RAM switch is ON, or blocks are
  off on the card screen. BASIC counts memory from address 0 up to the first gap.
+ *Two boards answering at once.* With a real 610 behind the card, set the card's switches as
  "Keeping a Real 610" shows: the 610 and the card must never both have memory, or both have
  the disk interface, switched on.
+ *Nothing else helps.* Press the card's RESET button, then switch the computer off and on.

#sub[In case of difficulty]

FujiNet is made by volunteers, and they would like to hear from you. The project's home is
fujinet.online, and its designs, firmware and programs are all at github.com/FujiNetWIFI,
where you can report a problem. When you ask, say which computer you have, and give the FW
and CFG versions from CONFIG's network screen (#key("C")): anyone helping you will ask for
them.#ix("help")
