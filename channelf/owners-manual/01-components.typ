#import "lib.typ": *

#chapter("Getting Acquainted with the Components", cols: 1, head: false, label: <components>)[
#let marks = json("/images/cart-rear.json")
#grid(columns: (4.75in, 1fr), column-gutter: 0.25in,
  {
    v(0.35in)
    h(0.8in)
    callouts("/images/cart-rear.png", marks, width: 3.9in, label-w: 0.8in, (
      ("usb", [USB-C socket], 0.06, 0.93),
      ("sd", [microSD card slot], 0.08, 1.02),
      ("reset", [RESET], 0.16, 0.42),
      ("ledrp", [Cartridge light], 0.12, 0.3),
      ("ledws", [Status light], 0.33, 0.2),
      ("bootsel", [BOOTSEL], 0.47, 1.0),
      ("s3boot", [BOOT], 0.66, 0.98),
      ("s3en", [EN], 0.84, 0.9),
      ("door", [Spring-loaded door over the contacts], 0.88, 0.05),
    ))
  },
  {
    head-text("Getting Acquainted with the Components")
    v(0.12in)
    set text(size: 8.2pt)
    set par(spacing: 0.75em)
    columns(2, gutter: gutter)[
      You have added a network to the first video game system that ever took a cartridge
      with a computer program in it. The FujiNet cartridge goes into the Channel F just as a
      Videocart does, and the console treats it like one. Yet it can bring the console a
      program from your own memory card or from a server on the far side of the world, and
      it can keep that program talking to the network while you play.

      Inside the cartridge are two small computers. One answers the console on the
      Videocart contacts, as fast as the console's F8 asks. The other is the FujiNet
      itself: it joins your WiFi network, reads the memory card and fetches programs.

      Start by getting to know the parts that are called out in the drawing.

      #lead[USB-C socket.] Power from any USB charger, so the FujiNet can stay on while the
      console is off. It is also how new firmware reaches the FujiNet. The cartridge does
      not need it to play: the console powers it through the contacts.

      #lead[microSD card slot.] Your own files, which CONFIG calls the host *SD*. Push the
      card in until it clicks; push again to release it.

      #lead[RESET.] Restarts both of the cartridge's computers.

      #lead[Status light.] White when the FujiNet is on your network; it flickers orange
      while the FujiNet and the console are talking.

      #lead[Cartridge light.] Lit while the cartridge's own computer is running.

      #lead[BOOTSEL, BOOT and EN.] Three pinholes, for loading new firmware. A straightened
      paper clip finds the switch under each one. You will not need them to play.

      #lead[The door.] Like every Videocart's, it covers the contacts and swings open as the
      cartridge goes in.

      #prelim[No FujiNet-ChannelF cartridge has been built yet. The drawing is of the
        printed shell designed for Revision 0, and everything this book shows was seen on
        the cartridge's own firmware running in emulation. Details may change before the
        cartridge is made.]
    ]
  })
]
