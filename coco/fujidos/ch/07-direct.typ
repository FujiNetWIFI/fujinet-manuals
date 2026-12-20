#import "../style.typ": *

#chapter("7. A More Direct Approach", subs: ("Records", "Laying Out a Record",
  "Putting and Getting", "Numbers in Records", "Where Am I?"))
#ix("Direct-access files", "Random files", "Records")

#cols2[
A sequential file has to be read from the start to find the hundredth
thing in it. A #strong[direct-access file] is cut into #strong[records],
all the same length and numbered from 1, and you can read or write any
one of them straight away: record 100 is as quick to reach as record 1.

#sect[Records]

You choose the record length when you open the file. It can be anything
from 1 byte up; 256 if you don't say. Here every record is 17 bytes: a
12-character item name and a 5-byte number.

#stmt("OPEN \"D\"", from: "DISK BASIC", syntax: ("OPEN \"D\",#{n},\"{file}\",{length}",),
  errors: [?FC length 0; ?AO; ?DN], words: ("OPEN \"D\"",))[Opens a
direct-access file for reading #emph[and] writing, making it if it isn't
there. #tt("\"R\"") means the same as #tt("\"D\"").]

#sect[Laying Out a Record]
#ix("FIELD statement")

A record travels between your program and the disk through the file's
#strong[buffer]. #tt("FIELD") divides the buffer into named strings:

#stmt("FIELD", from: "DISK BASIC", syntax: ("FIELD #{n},{width} AS {string},{width} AS {string}...",),
  errors: [?FO fields longer than the record])[Gives names to pieces of
the file's buffer: the first #syn("{width}") bytes are the first string,
the next #syn("{width}") bytes the next.]

A field string is not like other strings. Don't assign it with #tt("=");
that would make an ordinary string and leave the buffer alone. Put text
in with #tt("LSET") or #tt("RSET"):

#stmt("LSET", from: "DISK BASIC", syntax: ("LSET {field}={string}",
  "RSET {field}={string}"), errors: [?SE not a field], words: ("LSET",
  "RSET"))[Puts #syn("{string}") in a field, against its left end
(#tt("LSET")) or its right end (#tt("RSET")), filling the rest with
spaces and cutting what doesn't fit.]

#sect[Putting and Getting]
#ix("PUT statement", "GET statement")

#stmt("PUT", from: "DISK BASIC", syntax: ("PUT #{n},{record}", "PUT #{n}"),
  errors: [?BR bad record number; ?DF disk full; ?IO])[Writes the buffer to
record #syn("{record}") (the next one if you leave it off).]

#stmt("GET", from: "DISK BASIC", syntax: ("GET #{n},{record}", "GET #{n}"),
  errors: [?BR; ?IO])[Reads record #syn("{record}") into the buffer, where
the field strings see it.]

#sect[Numbers in Records]
#ix("MKN$ and CVN")

A number in a field would take as many characters as it has digits.
#tt("MKN$") packs any number into exactly 5 bytes, and #tt("CVN")
unpacks it:

#stmt("MKN$", from: "DISK BASIC", syntax: ("MKN$({number})",
  "CVN({5-byte string})"), errors: [?FC #tt("CVN") of a string shorter
  than 5], words: ("MKN$", "CVN"))[#tt("MKN$") makes the 5-byte form of a
number; #tt("CVN") turns it back.]

#basbox(read("../examples/stock-write.bas"))

#colbreak()

To change a record, #tt("GET") it, change its fields, and #tt("PUT") it
back. This sells one box of ribbons:

#basbox(read("../examples/stock-sell.bas"))

#sect[Where Am I?]
#ix("LOC function", "LOF function")

#stmt("LOF", from: "DISK BASIC", syntax: ("LOF({n})",), errors: [?NO])[
For a direct-access file, the number of the last record in the file. (For
a network file, Chapter 9.)]

#stmt("LOC", from: "DISK BASIC", syntax: ("LOC({n})",), errors: [?NO])[
For a direct-access file, the number of the next record: the one a
#tt("GET #n") or #tt("PUT #n") without a record number would use. (For a
network file, Chapter 9.)]

#basbox(read("../examples/stock-read.bas"))

#fig("14", [The stock list, after one sale.],
  vdg("screens/direct-read.bin", to: 6))

After #tt("GET #1,R"), #tt("LOC(1)") is #tt("R+1"), as Figure 14 shows.

#ybox(title: [RECORD LENGTH AND FILES])[The record length can't be more
than the direct-access buffer that #tt("FILES") set aside — 256 bytes
unless you've changed it. A longer one gives #tt("?OB ERROR"). Records
don't have to fit in a sector; Disk BASIC lets them cross from one to the
next.]

#v(4pt)
#gbar
]
