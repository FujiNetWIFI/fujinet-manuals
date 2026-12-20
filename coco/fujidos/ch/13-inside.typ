#import "../style.typ": *

#chapter("13. Inside FujiDOS", subs: ("The ROM", "The Color Computer 3's
Upper 8K", "RAM FujiDOS Uses", "How the Words Are Found", "DriveWire",
"What the Words Send", "Building FujiDOS"))
#ix("Memory map", "ROM layout")

// a memory map: (start, end, what) rows
#let memmap(..rows) = block(breakable: false, table(
  columns: (auto, 1fr), stroke: 0.6pt + ink, inset: 4pt,
  align: (left, left),
  table.header(text(font: f-head, weight: 700, size: 8.6pt)[Address],
    text(font: f-head, weight: 700, size: 8.6pt)[What's there]),
  ..rows.pos().map(r => (text(font: f-mono, size: 7.4pt, r.at(0)),
    text(size: 8.4pt, r.at(1)))).flatten()))

#cols2[
#sect[The ROM]

FujiDOS is a 16K cartridge ROM for #cw("$C000")–#cw("$FEFF"); the last 256
bytes are left empty, because a Color Computer 3 keeps its vectors there.

#memmap(
  ("$C000-$C001", [#cw("DK"): the mark Color BASIC looks for in a disk
  ROM]),
  ("$C002", [Cold start]),
  ("$C004-$C005", [Address of DSKCON, the sector routine (Chapter 14)]),
  ("$C006-$C007", [Address of DSKCON's parameters, #cw("$00EA")]),
  ("$C00A-$C00B", [Address of the #tt("DOS") command]),
  ("$C000-$DFFF", [The lower 8K: Disk Extended Color BASIC 1.1 with
  HDB-DOS's changes; the DriveWire driver from #cw("$D930")]),
  ("$E000-$FDFF", [The upper 8K: the FujiNet words, FlexiKey, and in the
  serial-port ROMs the serial routines]),
  ("$FE00-$FEFF", [Unused]))

#sect[The Color Computer 3's Upper 8K]
#ix("Color Computer 3, memory")

A Color Computer 3 copies its ROMs into RAM at power-up — but only the
first 8K of a cartridge. FujiDOS's upper 8K needs looking after:

#bl[With #strong[512K or more], FujiDOS copies its upper 8K into RAM
block #cw("$2F") (physical #cw("$5E000")–#cw("$5FFFF")) and maps it in
at #cw("$E000") whenever a FujiDOS word, a line edit or a file transfer
runs. A program that writes over block #cw("$2F") crashes FujiDOS the
next time it's needed; one that changes the memory management unit must
put task 0's last page (#cw("$FFA7")) back as it found it.]
#bl[With #strong[128K], FujiDOS switches to ROM mode and runs the upper
8K straight from the cartridge, at normal speed, for the length of each
word, and puts everything back afterwards.]

#sect[RAM FujiDOS Uses]
#ix("RAM, used by FujiDOS")

Besides Disk BASIC's own memory — #cw("$0600")–#cw("$0988"), then the
direct-access buffer and the file buffers from #cw("$0989") — FujiDOS
keeps a few things of its own:

#memmap(
  ("$0149-$0151", [HDB-DOS: #cw("$014E") floppy drives (#tt("DRIVE OFF")),
  #cw("$0150") highest drive (255), #cw("$0151") the slot from
  #tt("DRIVE #")]),
  ("$01D1-$01D5", [FlexiKey's pointers]),
  ("$01DA-$02D9", [FlexiKey's line, in the cassette buffer]),
  ("$0600-$07FF", [The two sector buffers; #tt("FINFO"), #tt("QRCODE"),
  #tt("BACKUP #"), #tt("DSKINI #") and #tt("FUJIEXP") use them too]),
  ("$095A", [The current drive (#tt("DRIVE"))]),
  ("$0980", [#tt("NETERR(0)")]),
  ("$0981", [#tt("FPRINT"): 0 off, #cw("$80") on, #cw("$81") a job
  open]))

A network file uses its file buffer: 128 bytes for what's coming in,
128 for what's going out, and a few more for its unit, mode and line
ending.

#sect[How the Words Are Found]
#ix("Hooks")

Color BASIC calls through RAM hooks at #cw("$015E") on, so that a disk
ROM can add to it. FujiDOS adds its own code to several of them:

#bl[At the start of each statement, it compares the text with its command
words. A statement that starts with a token, or with a letter no FujiDOS
word starts with, goes straight on to BASIC.]
#bl[At the start of each expression term, it compares the text with its
function words.]
#bl[In direct mode BASIC would run the first statement before the
statement hook sees it, so FujiDOS takes the hook that crunches a typed
line and sends direct statements through its own check.]
#bl[On a Color Computer 2, BASIC's #tt("IF") is in ROM and runs
#tt("THEN") and #tt("ELSE") statements without the hook, so FujiDOS does
#tt("IF") itself. A Color Computer 3's BASIC is in RAM, and FujiDOS
patches its #tt("IF") instead.]
#bl[The file hooks — open, character in and out, #tt("EOF"), #tt("LOF"),
#tt("LOC"), close — send #tt("N:") files to the network.]

#colbreak()

#sect[DriveWire]
#ix("DriveWire", "Becker port", "Bit-banger")

FujiDOS talks to the FujiNet with #strong[DriveWire], Boisy Pitre's
protocol for serving a Color Computer's disks from another computer. A
transfer is a few bytes each way:

#bl[#strong[Becker port]: status at #cw("$FF41") (bit 1 set when a byte
is waiting), data at #cw("$FF42"). No speed to set, and no time limit.]
#bl[#strong[Serial port]: out on #cw("$FF20") bit 1, in on #cw("$FF22")
bit 0, 8 data bits, no parity, 1 stop bit, timed by counting the 6809's
cycles: 38,400 bps on a Color Computer 1, 57,600 on a 2, 115,200 on a 3 at
double speed. A reply that hasn't started in about 1.4 seconds (0.7 on a
Color Computer 3) is given up; network replies get about 30 seconds.]

Interrupts are off during each transfer. A sector read is

#bytefield(("$D2", 1), ("slot", 1), ("LSN high", 1), ("LSN mid", 1),
  ("LSN low", 1))

then 256 bytes back, a 2-byte checksum from the Computer, and a status
byte from the FujiNet; a bad checksum is retried up to 8 times. A write is
#cw("$57"), the same 4 bytes, the 256 bytes of data and the checksum. The
#strong[LSN] is the sector's number in the image, from the start of disk 0
(Chapter 14).

#sect[What the Words Send]
#ix("FujiNet commands")

The FujiNet words are DriveWire commands too: #cw("$E2") for the
FujiNet's own commands, #cw("$E3") for a network unit, #cw("$E5") for the
clock and #cw("$50") for the printer. The #emph[FujiNet Programmer's
Handbook for the Color Computer] describes each command fully.

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.5pt + ink,
  inset: 3.5pt, align: left,
  table.header(text(font: f-head, weight: 700, size: 8.4pt)[Word],
    text(font: f-head, weight: 700, size: 8.4pt)[Commands]),
  ..(
    ("TIME$, DATE$", "$E5 $54 $00, 7 bytes back"),
    ("IP$, FINFO", "$E2 $E8 (adapter configuration, 140 bytes)"),
    ("GUID$", "$E2 $BB"),
    ("CONFIG, LOBBY", "$E2 $D6 boot mode 0 or 2, then a cold start"),
    ("FUJIEXP", "$E2 $F4 $F3 $F9 $F7 $F6 $F5 $F2 $E2 $F8"),
    ("BACKUP #", "$E2 $F2 $F9 $DA $D8 (copy file) $E2 $F8"),
    ("DSKINI #", "$E2 $E7 (new disk) $E2 $F8"),
    ("QRCODE", "$E2 $BC $BD $BE $BF"),
    ("OPEN N:", "$E3 unit 'O' mode 0, the 256-byte name"),
    ("PRINT #, INPUT #", "$E3 unit 'W' / 'R', 128 bytes at most"),
    ("EOF, LOF, LOC, NETERR", "$E3 unit 'S' (4-byte status)"),
    ("HEADER", "$E3 unit 'M' mode 3, then 'W'"),
    ("JSONPARSE", "$E3 unit $FC type, $FB (ASCII), 'P'"),
    ("JSONQUERY$", "$E3 unit 'Q', the 256-byte path, then a read"),
    ("CLOSE", "$E3 unit 'C'"),
    ("FPRINT ON", "$50 for each character, $46 to end the job"),
  ).map(r => (text(font: f-mono, size: 7pt, r.at(0)),
              text(font: f-mono, size: 7pt, r.at(1)))).flatten()))

#sect[Building FujiDOS]
#ix("Building FujiDOS", "lwasm")

FujiDOS is built with #cw("lwasm") from William Astle's LWTOOLS, and the
test disk with #cw("decb") from ToolShed:

#shbox("git clone https://github.com/RichStephens/fujidos-coco
cd fujidos-coco
make           # the five ROMs
make disk      # fdtests.dsk")

One source makes every ROM; the #cw("Makefile") chooses with symbols:

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.5pt + ink,
  inset: 3.5pt, align: left,
  ..(("fujidos.rom", "-DDW -DLevel=2 -DBECKER"),
     ("…-coco1.rom", "-DDW -DLevel=1 -DBAUD38400"),
     ("…-coco2.rom", "-DDW -DLevel=1"),
     ("…-coco3.rom", "-DDW -DLevel=2"))
  .map(r => (text(font: f-mono, size: 7pt, r.at(0)),
             text(font: f-mono, size: 7pt, r.at(1)))).flatten()))

The 1.3 ROMs built from the #cw("1.3") tag are byte for byte the ones on
the releases page.

#v(4pt)
#gbar
]
