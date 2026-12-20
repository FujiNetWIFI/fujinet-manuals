#import "../style.typ": *

#chapter("6. One Thing at a Time", subs: ("Files and File Numbers",
  "Writing a File", "Reading It Back", "Adding to a File", "A Line at a Time",
  "How Many Files at Once?"))
#ix("Sequential files", "Data files")

#cols2[
A program can keep information of its own on a disk: names and telephone
numbers, scores, a diary. The simplest way is a #strong[sequential file],
written from beginning to end and read back the same way — one thing at a
time, like a cassette tape, only much faster.

#sect[Files and File Numbers]
#ix("File numbers", "Device numbers")

A program works on a file through a #strong[file number]: you #tt("OPEN")
a file as number 1, say, then #tt("PRINT #1") to it or #tt("INPUT #1")
from it, and #tt("CLOSE #1") when you're done. File numbers 1 to 15 are
disk (or network) files. A few others are always there: #tt("#0") is the
screen and keyboard, #tt("#-1") the cassette, and #tt("#-2") the printer.

#stmt("OPEN", from: "DISK BASIC", syntax: ("OPEN \"O\",#{n},\"{file}\"",
  "OPEN \"I\",#{n},\"{file}\""), errors: [?NE no such file (for
  #tt("I")); ?AO already open; ?DN number past #tt("FILES"); ?FM bad
  mode], words: ("OPEN",))[Opens a file as number #syn("{n}"): #tt("\"O\"")
to write a new file (one of the same name is erased), #tt("\"I\"") to read
one. The extension is #tt("DAT") unless you give one.]

#stmt("CLOSE", from: "DISK BASIC", syntax: ("CLOSE #{n}", "CLOSE"),
  errors: [none])[Finishes a file: the last of what you wrote goes onto the
disk. #tt("CLOSE") alone closes every file. Always close a file you've
written; until then, the disk doesn't know where it ends.]

#sect[Writing a File]

#stmt("WRITE #", from: "DISK BASIC", syntax: ("WRITE #{n},{item},{item}...",),
  errors: [?NO not open; ?FM opened for input], words: ("WRITE #", "WRITE"))[
Writes the items on one line, with commas between them and quotes around
each string — exactly the form #tt("INPUT #") reads back.]

#stmt("PRINT #", from: "COLOR BASIC", syntax: ("PRINT #{n},{item};{item}...",
  "PRINT #{n},USING \"{format}\";{item}..."), errors: [?NO; ?FM],
  words: ("PRINT #",))[Writes to a file just as #tt("PRINT") writes on the
screen — no quotes, and commas mean spaces.]

Use #tt("WRITE #") for data you'll read back with #tt("INPUT #"). With
#tt("PRINT #") a comma in a string (#tt("SMITH, JOHN")) would read back as
two items.

#basbox(read("../examples/phone-write.bas"))

#sect[Reading It Back]

#stmt("INPUT #", from: "COLOR BASIC", syntax: ("INPUT #{n},{variable},{variable}...",),
  errors: [?IE past the end; ?NO; ?FM opened for output],
  words: ("INPUT #",))[Reads items from a file into variables, the way
#tt("INPUT") reads them from the keyboard.]

#stmt("EOF", from: "COLOR BASIC", syntax: ("EOF({n})",), errors: [?NO])[
#tt("-1") (true) when there's nothing more to read, else #tt("0").]

#basbox(read("../examples/phone-read.bas"))

#fig("12", [Reading the phone list.], vdg("screens/seq-read.bin", to: 6))

Test #tt("EOF") #emph[before] each #tt("INPUT #"), as line 20 does.
Reading past the end gives #tt("?IE ERROR").

#colbreak()

#sect[Adding to a File]
#ix("Appending to a file")

A sequential file can't be opened to add to its end. Instead, copy it
to a new file, add the new things, and give the new file the old name:

#basbox(read("../examples/phone-add.bas"))

Lines 80 and 100 use #tt("LINE INPUT") so that a comma can be typed
into a name. Press #key("ENTER") alone at #tt("NAME?") to finish.

#sect[A Line at a Time]

#stmt("LINE INPUT #", from: "COLOR BASIC", syntax: ("LINE INPUT #{n},{string variable}",),
  errors: [?IE; ?NO; ?FM], words: ("LINE INPUT #",))[Reads a whole line,
commas, quotes and all, into one string.]

#basbox(read("../examples/lineinput.bas"))

#fig("13", [LINE INPUT shows the file as WRITE \# wrote it.],
  vdg("screens/seq-lineinput.bin", to: 11))

Figure 13 shows what #tt("WRITE #") really put on the disk, and the
#tt("/") in the directory says the file is plain ASCII text.
#tt("LINE INPUT #") is also how you read a file some other program wrote
— and, in Chapter 9, how you read a web page.

#sect[How Many Files at Once?]
#ix("FILES command")

At power-up FujiDOS has room for two files open at once, numbers 1 and 2.
Opening #tt("#3") gives #tt("?DN ERROR") until you ask for more:

#stmt("FILES", from: "DISK BASIC", syntax: ("FILES {n}", "FILES {n},{size}"),
  errors: [?FC more than 15; ?OM])[Makes room for #syn("{n}") open files
(0 to 15), and #syn("{size}") bytes of buffer for direct-access records
(Chapter 7; 256 at power-up). It closes every file and moves your
program, so use it at the very start.]

Each file takes 281 bytes of memory. And keep to four drives with files
open at once: a fifth gives #tt("?OB ERROR").

#v(4pt)
#gbar
]
