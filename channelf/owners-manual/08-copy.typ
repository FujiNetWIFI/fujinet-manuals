#import "lib.typ": *

#chapter("Copying a File", cols: 2, span: 1, label: <copy>)[
A program you like can be copied from a server to the cartridge's own memory card, so that it
is there even when the network is not. Any host can be copied to any other.
#ix("copying")

#step(1, [Move the arrow to the file and twist the knob to the right.], [The host list
  appears again, headed #say[COPY TO HOST], with its foot in red to show a copy is under
  way.],
  button: c-twr, shot: S("copy-hosts"))

#step(2, [Choose the host to copy to.], [Here it is #say[SD], the memory card. Open
  folders as usual until you are in the one the copy should go into.],
  button: c-push, shot: S("copy-sd"))

#step(3, [Twist the knob to the right again.], [The file is copied into the folder on the
  screen, under its own name. #say[COPIED - ANY KEY] says it is done; press any button, and
  CONFIG goes back to the folder you copied from.],
  button: c-twr, shot: S("copy-done"))

#sect("Changing your mind")
Button 3 goes back up a folder while you choose, and from the host list it gives the copy
up.

#sect("What the FujiNet will not copy")
A file onto itself: in the same folder of the same host, CONFIG says
#say[SAME FOLDER - ANY KEY] and copies nothing. A path longer than 150 letters, folders and
name together, is refused with #say[PATH TOO LONG - ANY KEY].
#ix("PATH TOO LONG")
]
