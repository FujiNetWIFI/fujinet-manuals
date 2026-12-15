#import "lib.typ": *

#opener(4, "Files and tapes", label: <files>,
  desc: [Memory to files and back; tapes on the FujiNet],
  keys: ([#b("%asave ")_u\$_ #b("CODE ")_a_,_n_], [#b("%aload ")_u\$_ #b("CODE ")_a_],
    [#b("%tapein ")\[_d_\]], [#b("%tapeout ")\[_u\$_\]], [#b("%snapdir ")_u\$_]))

*SAVE "name" CODE* and *LOAD "" CODE* move a block of memory to and from a cassette. The card
has two statements that do the same with a file on the FujiNet, straight away and with no
tape in between, and two that put the cassette itself on the FujiNet.
#ix("%aload") #ix("%asave")

#sect("Memory to a file and back")
#typed("%asave \"N:SD:///zx/screen.scr\" CODE 16384,6912")

writes the 6912 bytes from address 16384 (the screen and its colours) into the file
screen.scr in the folder zx on the SD card, making it or writing over it.

#typed("%aload \"N:SD:///zx/screen.scr\" CODE 16384")

reads the whole file back into memory from address 16384. The file's name is an N: name, as
in #chref(<streams>), so it can be on a FujiNet server or a web page as well as the SD card,
as long as it can be read (for *%aload*) or written (for *%asave*). The card uses its last
network device, N8:, for these, so they don't disturb the streams.

This program draws a circle, saves the screen, clears it, and loads it back:

#listing("basic/codesave.bas")

Line 80 checks that a dot of the circle is there again. #figref(<codesave>) shows the screen
at the end: the circle came back with the first line of print, and line 90 added the second.

#scr("basic-codesave", [codesave, at its end], label: <codesave>)

#sect("Tapes")
#ix("%tapein") #ix("%tapeout")
*%tapein 2* makes the tape in device slot 2 the one the ROM's *LOAD*, *VERIFY* and *MERGE*
read, wound back to its start. After it, *LOAD ""* takes the next block straight from the
card, as it does when the card boots a tape. A program that comes on two tapes can load its
second part this way, and so does the book's test rig, which puts each BASIC program on a tape
in slot 2 and runs it with *%tapein 2* and *LOAD ""*.

#b("%tapeout \"N:SD:///zx/work.tap\"") is the other way round: every *SAVE* after it writes its
header and its data as blocks of a tape file there, until *%tapeout* on its own closes the
file. The card uses N7: for it. The file is an ordinary .tap, which *%tapein* or CONFIG can
load later, or any Spectrum emulator.

#b("%snapdir \"N:SD:///zx/snaps/\"") sets the folder in which the NMI menu saves its snapshots, as
SNAP001.SNA, SNAP002.SNA and so on (it starts as #"N:SD:///zx/"). The folder must already be
there.
#ix("%snapdir")

#maychange[*%tapein* and *%tapeout* belong to the part of the card being redesigned; they may
  change before the card is sold.]

#exercises(
  [Change *codesave* to save only the screen's colours, the 768 bytes from 22528.],
  [Write a program that saves three different screens with *%asave*, then shows them in turn
    with *%aload* and *PAUSE 100*.],
  [What happens if you *SAVE* after *%tapeout* with no SD card in the FujiNet?],
)
