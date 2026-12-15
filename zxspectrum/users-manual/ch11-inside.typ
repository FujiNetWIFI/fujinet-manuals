#import "lib.typ": *

#chapter(11, "What's inside the case?", label: <inside>)
#ix("inside the card")

#figref(<card-top>) shows the card with its case taken off, as it sits behind the Spectrum.
Each part is labelled with what it does.

#figure(plan-view(IMG("card-top"), 0.96 * text-w, (
    ((-45.5, 40), 1, 0, 0), ((31.25, 60), 2, -8, 0), ((-12, 21), 3, 0, 0),
    ((5, 38), 4, 0, 0), ((-34, 72), 5, 0, 0), ((-55, 25), 6, 0, 0),
    ((-50, 12.5), 7, 0, 0), ((-6, 64), 8, 0, 0), ((0, -6), 9, 0, 0),
    ((0, 104), 10, 0, 0), ((-33.8, 40.2), 11, 0, 4), ((-38, 85), 12, 0, 6),
  )), caption: [The card without its case], kind: image, supplement: [Figure]) <card-top>

#marker-key(
  (1, [*The card's processor*, an RP2354B. It watches every step the Spectrum's Z80 takes,
    and when the Z80 reads from the bottom 16K of memory, where the Spectrum's ROM is, it can
    answer instead: with FujiNet's own ROM, with CONFIG's loader, or with a cartridge.]),
  (2, [*The FujiNet*, an ESP32-S3 with its aerial at the edge. It does the Wi-Fi, the
    microSD card, the servers and the printer, and passes the Spectrum's requests on.]),
  (3, [*Buffers*, three 74LVC245s. The Spectrum works at 5 volts and the card at 3.3; these
    pass the address and data lines between them safely.]),
  (4, [*Receivers* for the Z80's control lines, which tidy each signal before the processor
    sees it.]),
  (5, [*A shift register*, which reads the joystick, the NMI button and the switches.]),
  (6, [*The USB chip*, which joins the USB-C socket to the FujiNet for updates.]),
  (7, [*The power supply*: two regulators making 3.3 volts from the USB-C socket's 5.]),
  (8, [*A test socket*, where an engineer can watch the card at work.]),
  (9, [*The socket* for the Spectrum's edge connector, underneath the card.]),
  (10, [*The through-port*, carrying every line on to whatever is plugged in behind.]),
  (11, [*The crystal*, the card's clock.]),
  (12, [*The switches* (#chref(<switches>)).]),
  cols: 1,
)

The card's processor and the FujiNet talk to each other all the time, over a USB connection
of their own inside the card, and the small red light shows that they are. When the Spectrum asks the card for something only the
FujiNet can do (a folder's names, a block of tape, a page of print), the card sends the
request to the FujiNet, and holds the Spectrum's attention with a waiting loop in its own
ROM until the answer comes back.
