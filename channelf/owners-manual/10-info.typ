#import "lib.typ": *

#chapter("The FujiNet's Own Information", cols: 2, span: 1, label: <info>)[
#step(1, [In any folder, twist the knob to the left.], [CONFIG shows the network the FujiNet
  is on, the FujiNet's address on it, and the version of its firmware. Press any button to
  go back.],
  button: c-twl, shot: S("info"))

The address is worth writing down: it is how a computer on the same network finds the
FujiNet's web page, below. The firmware's version is what to give anyone who helps you with
the FujiNet.
#ix("address")
#ix("firmware", sub: "version")

#colhead("The FujiNet's Web Page")
The FujiNet keeps a small web page of its own. On a computer, phone or tablet on the same
network as the FujiNet, type the address from the information screen into a web browser, as
#say[http://192.168.1.42]. (Your own address will be different.)
#ix("web page")

The page shows the network the FujiNet is on and its hardware, and lets you:

- *name the eight hosts.* The #say[Hosts List] shows each slot, with #say[[EDIT]] beside it.
  This is the safe way to name hosts for now (#chref(<names>)).
- *look through a host's folders* from the computer: each host's name is a link.

The WiFi network is chosen on the console, in CONFIG (#chref(<wifi>)). The page is the one
every FujiNet built like this one shows; its serial-port, emulator and CP/M settings are for
other computers, and do nothing for the Channel F.

#prelim[The FujiNet-ChannelF's web page has been seen only on the same firmware running on a
  computer. On the cartridge it should look the same; its exact address depends on your
  network.]
]
