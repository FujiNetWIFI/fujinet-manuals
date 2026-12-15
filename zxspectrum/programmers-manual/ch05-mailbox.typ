#import "lib.typ": *

#opener(5, "The mailbox", label: <mailbox>,
  desc: [Machine code asks the FujiNet anything],
  keys: ([*OUT* 293Bh: page 48h at 2000h], [*OUT* 2A3Bh: the window in and out],
    [Registers at 2500h, the request at 2700h], [SEQ and ACK SEQ],
    [The answer at 2000h]))

Everything the *%* statements do, they do by sending the FujiNet a _request_ and reading its
_answer_, in the language every FujiNet card speaks, called FujiBus. A request names a
_device_ (70h is the FujiNet itself, 71h to 78h its network devices N1: to N8:, 45h its clock),
a _command_ for it, up to eight small numbers called _parameters_, and perhaps some _data_. The
FujiNet answers ACK (06h), with data of its own if the command has any, or NAK (15h) for no.
Appendix A lists every command.
#ix("FujiBus") #ix("mailbox")

A program on the Spectrum doesn't send a request itself. It writes it into the card's
_mailbox_, a page of the card's memory, and the card sends it and writes the answer back
there.

#sect("Opening the mailbox")
The mailbox is page 48h. To see it, a program puts it in slot 2, at 2000h, and pages the
window in:

#lst("        DI",
     "        LD   BC,293Bh   ; slot 2's page",
     "        LD   A,48h      ; the mailbox",
     "        OUT  (C),A",
     "        LD   BC,2A3Bh   ; the control port",
     "        LD   A,1        ; the window in",
     "        OUT  (C),A")

Now 0000h to 3FFFh are the card's, with the mailbox at 2000h. The program must not call the
ROM while the window is in (it isn't there), and it should keep interrupts off: with the
window in, the frame interrupt would run the card's own 0038h, not the ROM's, and the ROM
would miss its keyboard scan. Writing 0 to port 2A3Bh puts the ROM back; then *EI*.

#sect("The mailbox's layout")
#ztable(columns: (22%, 1fr), size: 8pt,
  [Address], [Holds],
  [2000h-23FFh], [the answer's data, up to 1024 bytes],
  [2400h], [ACK SEQ: the number of the last request answered],
  [2402h], [0 if the FujiNet answered; else the card's reason it didn't],
  [2403h], [the answer: 06h ACK or 15h NAK],
  [2404h-2405h], [the answer's length, low byte first],
  [2409h-240Ah], [the letters "FN": the card is there],
  [2415h], [not 0 while the card and the FujiNet are joined],
  [2420h], [the model the card found (#chref(<card>))],
  [2500h + _n_], [*write*: register _n_],
  [2700h], [*write*: each byte written is added to the request],
)

The rest of the page is the card's own news (#chref(<cardcmd>)). Reading 2700h or the
registers gives nothing useful; they are for writing.
#ix("registers")

#sect("Sending a request")
A request is put together in the registers and the bytes at 2700h:

#ztable(columns: (16%, 1fr), size: 8pt,
  [Register], [Is],
  [05h], [write 0 first: the request's bytes start again],
  [00h], [the device],
  [01h], [the command],
  [02h], [how many parameters follow],
  [10h], [SEQ: writing it sends the request],
)

Then, at 2700h, each parameter: its size in bytes (1, 2 or 4), then its value, low byte first.
After the last parameter come the data, if the command takes any. Last of all the program
writes the request's number, its _SEQ_, to register 10h, and the card sends it. When the
answer is in, the card copies the SEQ to 2400h, ACK SEQ. So the program waits for 2400h to
equal what it wrote, then looks at 2402h and 2403h, and finds the answer's data at 2000h.

The SEQ must be one more than the ACK SEQ the card holds now, going from 255 to 1 (never 0).
A program shouldn't count for itself: if it was stopped and run again, the card still
remembers the last number. It takes the ACK SEQ and adds one.
#ix("SEQ")

#sect("The include file")
All of this is in a few routines, which every machine-code program in this book includes:

#listing("asm/fnzx.inc")

*FNIN* and *FNOUT* page the mailbox in and out. *FNCMD* starts a request (A the device, E the
command, D how many parameters), *FNBYTE* and *FNWORD* add a parameter of one or two bytes,
and *FNCALL* sends it and waits up to 90 seconds, a long time, which some commands need (a
network device's OPEN does a whole connection before it answers). It returns Z for an ACK.

The programs print with a second include, through the ROM's *RST 10h*, which prints the
character in A on the current stream:

#listing("asm/print.inc")

#sect("A first program")
The FujiNet's command C4h, GET_ADAPTERCONFIG_EXTENDED, answers with 240 bytes: its network's
name, its own name, its addresses and so on, each as text at a fixed place in the answer
(Appendix A). This program asks for it and prints the parts:

#listing("asm/fujiinfo.asm")

It checks for "FN" first, so on a Spectrum without the card it says so rather than waiting
90 seconds. It copies the answer out of the mailbox before paging it out, since the ROM's
*RST 10h* is needed to print and the mailbox is then out of sight. *FIELDS* is a table of
each part's name, where it starts in the answer and how long it can be. #figref(<fujiinfo>)
is the result.

#scr("asm-fujiinfo", [fujiinfo], label: <fujiinfo>)

The book's machine-code programs were assembled with z88dk's assembler, z88dk-z80asm, and
put on a tape with a short BASIC loader (*CLEAR 32767: LOAD "" CODE: RANDOMIZE USR 32768*),
which CONFIG then loaded from slot 1. Any Z80 assembler will do; the only rule is the one for
any machine code called from BASIC: leave the IY register alone, and return with *RET*.
#ix("z88dk")

#exercises(
  [Change *fujiinfo* to print the FujiNet's version only.],
  [The FujiNet's command DAh, GET_DEVICE_FULLPATH (Appendix A), takes one parameter, a slot
    number from 0. Write a program that prints the full name of the file in slot 1.],
  [What would happen if *fujiinfo* printed straight out of the mailbox, without copying the
    answer to *BUF*?],
)
