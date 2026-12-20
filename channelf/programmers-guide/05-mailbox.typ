#import "lib.typ": *

#chapter("The Mailbox", cols: 2, span: 1, label: <mailbox>)[
Everything a program asks of the FujiNet goes through the mailbox at the top of the
cartridge's memory, as a _request_: a device, a command, its parameters and its data. The
cartridge sends it to the FujiNet over USB and puts the answer where the program can read it.
The requests are FujiNet's FujiBus, the same on every machine a FujiNet serves.
#ix("mailbox")
#ix("request")

#sect("A request, step by step")
+ *Name the device, the command and the number of parameters*: registers 0, 1 and 2. The
  library's #hx("FNBEG") does it from r0, r1 and r2, and starts the request's bytes afresh
  (register 5). The #hx("REQ") macro loads the three and calls it.
+ *Add the parameters*, in order, each as its size and then its value, low byte first, by
  storing them anywhere in the TX page, \$FF00-\$FFFF. #hx("PARB"), #hx("PARW") and #hx("FNPL")
  add one, two and four bytes.
+ *Add the data*, if the command has any: a store per byte, again anywhere in the TX page.
  #hx("PAYS") adds a string padded to a width, #hx("FNTXN") bytes as they are.
+ *Send it*, by storing a sequence number in register \$10, and *wait* until the cartridge
  copies that number to ACKSEQ, \$FC00. #hx("FNGO") does both.
+ *Read the result*: \$FC02 says whether the FujiNet answered at all, \$FC03 whether it said ACK
  or NAK, \$FC04-\$FC05 how long the reply is, and the reply itself is at \$F800.

#codefile(L("booklib.inc"), from: "FNBEG:", to: "\tPOP", title: "booklib.inc: FNBEG")

Every store in the TX page adds one byte, wherever in the page it lands, so a program points
DC0 at the page once and stores away. Each of the library's parameter routines points DC0 at
the page itself first, so a #hx("DCI") made between #hx("FNBEG") and a parameter does no harm.
#ix("TX page")

#sect("The sequence number")
The number that sends a request must differ from the last one the cartridge answered, and
must not be 0. A program takes it from the cartridge: ACKSEQ plus one, with 255 wrapping to 1.
Never count requests in RAM: the console's RESET starts the program again but not the
cartridge, and a number used twice would read an old answer as a new one.
#ix("sequence number")

#codefile(L("booklib.inc"), from: "FNGO:", to: "\tPOP", title: "booklib.inc: FNGO")

The cartridge writes ACKSEQ last, after the whole reply is in place, so when the number
appears the answer is complete.

#sect("The answer")
#hx("FNDO") is #hx("FNGO") and the checks in one: it returns A = 0 when the FujiNet answered
ACK, \$EE (#hx("FNE_NAK")) for a NAK, and the mailbox's own error otherwise: 1 when the
cartridge cannot reach the FujiNet, 2 when the FujiNet did not answer in time, 3 for a damaged
answer, 4 for a request or an answer too big for the cartridge's buffers.
#ix("errors", sub: "mailbox")

#ftable(columns: (30%, 1fr),
  [Mailbox limit], [Is],
  [A request], [320 bytes, parameters and data together; bytes past that are dropped
    without a word],
  [A reply], [1K, at \$F800-\$FBFF; a longer one is cut to 1K, and the length at \$FC04 says
    1024],
  [Time], [the cartridge waits for the FujiNet 60 seconds for MOUNT_IMAGE and COPY_FILE, 90
    for the network devices' OPEN, CLOSE, STATUS and READ, and 5 for anything else; first, up
    to 3 seconds for the link, if it is down (#hx("pico/common/src/fujimail.c"))],
)

#sect("A whole request")
This is the reference's example for #hx("MOUNT_HOST"), which connects a host so its folders
can be read: device \$70, command \$F9, one one-byte parameter.

#codefile("/programmers-guide/ref/FUJI_MOUNT_HOST.asm", title: "ref/FUJI_MOUNT_HOST.asm")

#sect("Two habits worth keeping")
#lead[Read a reply before the next request.] The next request replaces it. A program that needs
part of a reply later copies it into its own RAM first; #hx("MOVE") copies up to 256 bytes.

#lead[Expect every wait to take time.] On a real cartridge an answer can take seconds: a server
far away, a big file. The library waits as long as it has to; a program that draws a progress
bar or a spinner reads the cartridge's own percentage at \$FC07 during a boot, and the 60 Hz
tick at \$FC0E otherwise.
]
