#import "lib.typ": *

// A program's chapter: what it does, what to look for, its screen, the listing.
#let program(name, title, label, shot: none, shot2: none, cap: [], cap2: [], body) = chapter(
  title, cols: 2, span: 1, label: label)[
  #body
  #if shot != none {
    block(above: 1em, below: 1em, breakable: false, grid(
      columns: if shot2 != none { (1fr, 1fr) } else { (1fr,) }, column-gutter: 8pt,
      scrfig(S(shot), cap, width: if shot2 != none { 1.7in } else { 2.4in }),
      ..if shot2 != none { (scrfig(S(shot2), cap2, width: 1.7in),) } else { () }))
  }
  #listing(name + ".asm", size: 7.3pt, from: "\tCPU F3850")
]

#chapter("The Programs", cols: 2, span: 1, label: <programs>)[
The eleven programs that follow are complete: each one assembles on its own with the
library, and each was run on the rig against a FujiNet with the screen shown beside it. They
go a step at a time, from finding the cartridge to fetching from the network, browsing the
SD card, loading another program, keeping a score, and growing past 16K.
#ix("programs")

All of them are in #hx("listings/"), with #hx("build.sh") to assemble them; #hx("make check")
runs every one on the rig and checks what it drew. Each listing is printed from its
#hx("CPU") line on: the comment above that line in the file says what the chapter's first
paragraph says.

#ftable(columns: (20%, 1fr),
  [Program], [Shows],
  [#hx("hello")], [the smallest FujiNet program: is the cartridge there?],
  [#hx("adapter")], [a first request, and a reply read in place],
  [#hx("controls")], [the buttons and both hand-controllers],
  [#hx("netget")], [a web page fetched and drawn],
  [#hx("json")], [values picked out of a JSON document],
  [#hx("netcat")], [a terminal on a TCP connection],
  [#hx("fujidir")], [the SD card's folders, browsed],
  [#hx("fujiboot")], [another program loaded and started],
  [#hx("appkey")], [a high score kept on the FujiNet],
  [#hx("clock")], [the date and time, kept by the tick],
  [#hx("fujibank")], [a program bigger than 16K, and the tick],
)

The network programs reach servers on the rig at #hx("127.0.0.1"): put your own server's
name or address in their URL.

#note[Every program begins with the two bytes the BIOS looks for, \$55 and \$00 at \$0800,
  starts at \$0802, includes the library and its font at the end, and ends with the claim,
  #hx("FUJI") at \$47FC. Only #hx("fujibank") is bigger than 16K.]
]

#program("hello", "Hello, Channel F", <p-hello>, shot: "hello",
  cap: [hello on the rig: the cartridge, protocol 2, the link up.])[
The smallest FujiNet program asks nothing of the FujiNet. It clears the screen, looks for the
cartridge's #hx("FN") mark at \$FC09 with #hx("FNCHK"), and reads two bytes the cartridge keeps
up to date: the mailbox's version at \$FC0B, and the link bit at \$FC01.
#ix("hello")

Look at the first lines and the last: the BIOS starts a cartridge only if \$0800 holds \$55,
and jumps to \$0802; and the claim at \$47FC is what keeps the mailbox alive once the program
runs. Without it, this program would find no cartridge.
]

#program("adapter", "The FujiNet's Settings", <p-adapter>, shot: "adapter",
  cap: [adapter: the rig's FujiNet reports a home network.])[
The first real request: #hx("FUJI_GET_ADAPTERCONFIG_EXTENDED"), device \$70, command \$C4, no
parameters. #hx("REQ") starts it and #hx("FNDO") sends it and waits; A comes back 0 for an ACK.
#ix("adapter configuration")

The 240-byte reply is at \$F800, and its text fields each end in a NUL, so #hx("PRINT") draws
them straight from the reply window, at their offsets in the reply: the network's name at
0, the address as text at 140. The program reads every field before it makes another
request, because the next one would replace them.
]

#program("controls", "The Controls, Live", <p-controls>, shot: "controls",
  cap: [controls with button 2 (MODE), the right plunger, and the left knob forward and
  twisted clockwise, all held.])[
This one uses no FujiNet at all: it shows the console's four buttons and both
hand-controllers, each name turning green while it is pressed. #hx("INPAN"), #hx("INRT")
and #hx("INLT") read them; each row is a table of names and the bit each stands for.
#ix("controls")

It draws a row again only when that row's bits change, and keeps last time's bits in RAM to
know: drawing is slow, and a row that is not redrawn costs nothing.
]

#program("netget", "A Web Page", <p-netget>, shot: "netget",
  cap: [netget: a short text page, a line a row.])[
The network device N1:, \$71, opens a URL: here a page on a web server. Four requests do the
work:
#ix("HTTP")

+ #hx("NET_OPEN") with the URL as its data: #hx("N:HTTP://") and the page.
+ #hx("NET_STATUS"): how many bytes are waiting. For HTTP, the first STATUS is what sends the
  request, and the cartridge allows it 90 seconds.
+ #hx("NET_READ") of that many bytes, into the reply window: up to 1K at once.
+ #hx("NET_CLOSE"), last, because its reply would replace the page.

The page is then walked a byte at a time: carriage returns skipped, a line feed ending each
line, which is copied into RAM with a NUL and drawn.
]

#program("json", "Reading JSON", <p-json>, shot: "json",
  cap: [json: six values from one document.])[
A FujiNet can take a JSON document apart for a program, which on the Channel F is worth a
great deal. After #hx("NET_OPEN"), the program fetches the document with #hx("NET_STATUS")
(allowed 90 seconds, where #hx("NET_PARSE") is allowed only 5), chooses the JSON parser,
#hx("NET_PARSE")s it, and sets the line ending to a NUL so each value comes back ready to
draw.
#ix("JSON")

Then, for each line of the table at the end, #hx("NET_QUERY") sends a path such as
#hx("/console/model"), and #hx("NET_STATUS") and #hx("NET_READ") fetch the value. Note
#hx("FAIL"): a #hx("JMP") to it has spoiled A, so it asks #hx("FNACK") again for the reason.
]

#program("netcat", "A Terminal", <p-netcat>, shot: "netcat",
  cap: [netcat, talking to the rig's echo server.])[
A TCP connection both ways. What the server sends scrolls up rows 1 to 6; the line being
typed is row 7. With no keyboard, the right hand-controller types: twist the knob to pick a
character on row 8, push to add it, pull to take the last one back, and press START to send
the line with a carriage return and a line feed.
#ix("TCP")
#ix("netcat")

Between key presses the program asks #hx("NET_STATUS") whether anything has come, and
#hx("NET_READ")s it if so; a press is a bit that is set now and was clear last time, as in
#chref(<controls>).
]

#program("fujidir", "Browsing the SD Card", <p-fujidir>, shot: "fujidir", shot2: "fujidir2",
  cap: [fujidir at the top of the SD card.], cap2: [...and in a folder.])[
The FujiNet's folders are read with device \$70’s directory commands: #hx("MOUNT_HOST") for
host slot 0, the SD card, then #hx("OPEN_DIRECTORY") with the folder's path,
#hx("READ_DIR_ENTRY") for each name, up to seven, and #hx("CLOSE_DIRECTORY").
#ix("folders", sub: "reading")

The right controller moves the cursor; the plunger, pushed, opens a folder, and pulled goes
back up. A name ending in #hx("/") is a folder, and #hx("FNEOF") spots the \$7F \$7F that
ends a folder's list.
]

#program("fujiboot", "Loading Another Program", <p-fujiboot>, shot: "fujiboot",
  shot2: "fujiboot2", cap: [fujiboot: the image has arrived.],
  cap2: [...and START has booted it: hello.])[
What CONFIG does when you pick a file, in under 200 lines. #hx("MOUNT_HOST") and
#hx("SET_DEVICE_FULLPATH") put #hx("/hello.bin") on device slot 0, which is the
cartridge's own; #hx("MOUNT_IMAGE") then sends it, and the FujiNet streams the image to the
cartridge before it answers.
#ix("booting")

So #hx("MOUNT_IMAGE") is sent by hand, without #hx("FNDO"): while waiting, the program draws
a bar from the cartridge's percentage at \$FC07. When the answer is an ACK and \$FC06 says 2,
ready, START boots it:

+ a store of \$B5 to register \$11, BOOTLOCK, arms the swap;
+ a seven-byte stub is copied into RAM, because the swap replaces the whole cartridge,
  this program included;
+ the stub stores to \$FDFE, and the very next fetch comes from the new image;
+ #hx("JMP 0") restarts the BIOS, which starts the new program as it would any cartridge.
]

#program("appkey", "Keeping a Score", <p-appkey>, shot: "appkey", shot2: "appkey2",
  cap: [appkey: a score being kept.], cap2: [...and after RESET: still there.])[
An app key is a small file the FujiNet keeps for a program, on its SD card, named by a
creator number, an application and a key. This program keeps one byte, a score, in app key
CF76h/2/1.
#ix("app keys")

At the start it opens the key for reading, #hx("OPEN_APPKEY") with a six-byte payload (the
creator, low byte first, the application, the key and the mode, 0), and reads it with
#hx("READ_APPKEY"). Push the plunger to add a point; START opens the key again with mode 1
and writes the score with #hx("WRITE_APPKEY"). Turn the console off and on, or press RESET, and the
score is still there.
]

#program("clock", "The Time of Day", <p-clock>, shot: "clock",
  cap: [clock: the FujiNet's date and time.])[
The Channel F has no clock, but the FujiNet does: #hx("APETIME_GETTIME") on the clock
device, \$45, answers six bytes, day, month, year less 2000, hour, minute and second.
#ix("clock")

First it asks #hx("APETIME_GET_GENERAL") for the FujiNet's time zone, as text. Then it asks
the time once a second, and knows when a second has passed from the cartridge's
60 Hz tick at \$FC0E: it keeps the tick's low byte, and asks again once it has moved on by 60.
The tick is two bytes, low first; read the high byte, the low, and the high again, and read
again if the two highs differ.
]

#program("fujibank", "Bigger Than 16K", <p-fujibank>, shot: "fujibank",
  cap: [fujibank: both pages found, a page that is not there reads FFh, and the tick
  counting.])[
A FujiNet program may be the usual 16K and then up to six pages of 8K, 64K in all. One page
at a time appears at \$4800-\$67FF: a store of any value to \$FD80 plus the page's number
selects it, and the very next fetch comes from it.
#ix("banking")

This image is 16K and two pages. Each page begins with an id byte and a routine that hands
back a string of its own; the program selects each, reads its id, calls into it, and then
selects a page the image does not have, which reads \$FF. Last, it draws the tick each second.
Build a banked image with #hx("-r 0x800-0x87ff") to #hx("p2bin"), and check it with
#hx("checkrom.py --banked").
]
