#import "lib.typ": *

#chapter("Hosts and Folders", cols: 2, span: 1, label: <hosts>)[
A _host_ is a place the FujiNet keeps programs: the memory card in the cartridge, or a
server on the network. CONFIG keeps eight of them, one to a line, and shows them first,
under #say[FUJINET HOSTS]. The FujiNet arrives with a few public servers in the list;
#say[apps.irata.online] is the one that keeps the Channel F's programs.
#ix("hosts")

Each line of a list is chosen the same way: move the red arrow to it with the
hand-controller, then push the plunger down. Here is how to find the FujiNet's own games on
#say[apps.irata.online].

#step(1, [Look at the host list.], [It is the first thing CONFIG shows once the FujiNet
  is on your network. #say[SD] is the cartridge's memory card.],
  shot: S("hosts"))

#step(2, [Move the arrow to apps.irata.online and push the plunger down.],
  [Tilt the knob toward you to move the arrow down a line, away from you to move it up.
   The FujiNet connects to the server and lists its top folder. A name ending in
   #say[/] is a folder.],
  button: c-push, shot: S("root"))

#step(3, [Press 2 for the next page.], [A list shows seven lines at a time. Button 2,
  marked MODE, turns to the next page; button 1, TIME, turns back. Keep going until
  #say[Channel F/] is on the screen, and move the arrow to it.],
  button: b-mode, shot: S("root-chf"))

#step(4, [Push the plunger down to open the folder.], [This one holds the Videocarts,
  and a folder of FujiNet programs. The line at the top always shows where you are.],
  button: c-push, shot: S("chf-folder"))

#step(5, [Open FUJINET/.], [The network games made for this cartridge. Chapter by
  chapter, the rest of this book shows each one.],
  button: c-push, shot: S("fujinet-folder"))

#sect("Going back")
Button 3, marked HOLD, goes back up one folder, and from the top folder back to the host
list. CONFIG's own line at the foot of the screen calls this button #say[MODE];
on the console it is number 3, the one marked HOLD (see #chref(<controls>)).
#ix("folders", sub: "going back")

#sect("Long names")
A line has room for 22 letters. A longer name is cut short: its last letter becomes
#say[~] for a file or #say[/] for a folder, and the whole name is still used when you open
it.
#ix("names", sub: "too long")
]
