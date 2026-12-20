#import "../style.typ": *

#chapter("4. You're the Boss", subs: ("File Names", "What's on the Disk?",
  "Programs In and Out", "Tidying Up", "Copies", "A Fresh Disk",
  "Machine Language", "Starting Up", "Real Floppies"))
#ix("Disk commands")

#cols2[
This chapter is every command for keeping programs on a disk. Most of
them are exactly as Radio Shack made them in 1981; where FujiDOS (or
HDB-DOS, underneath it) does something different, the card says so.
Each command works on the current slot (Chapter 3) and, unless you give
a drive number, on the current drive.

#sect[File Names]
#ix("File names", "Extensions")

A file name has two parts: a #strong[name] of up to 8 characters and an
#strong[extension] of up to 3, joined by a period or a slash —
#tt("SIMPLE.PRO") and #tt("SIMPLE/PRO") are the same file. You may leave
the extension off; then FujiDOS supplies one: #tt("BAS") for BASIC
programs, #tt("BIN") for machine language, #tt("DAT") for data files.

To name a drive, put it after a colon: #tt("\"SIMPLE.PRO:1\"") is on drive
1 — disk 1 of the current slot. Drive numbers run from 0 to 255. Without
one, a command uses the current drive, which #tt("DRIVE") sets.

#stmt("DRIVE", from: "DISK BASIC", syntax: ("DRIVE {drive}",),
  errors: [?FC over 255])[Makes #syn("{drive}") the current drive, the one
used when a command doesn't say. It stays until you change it, press
#key("RESET") (which keeps it), or turn the Computer off.]

#sect[What's on the Disk?]
#ix("DIR command", "Directory", "Granules")

#stmt("DIR", from: "HDB-DOS", syntax: ("DIR", "DIR {drive}"),
  errors: [?IO disk not there; ?FC over 255])[Lists the files on a
disk.]

#fig("7", [A directory.], vdg("screens/using-dir.bin", to: 6))

HDB-DOS lists two files to a line (five on a Color Computer 3 in
#tt("WIDTH 80")). Each shows its name, a #tt(".") or #tt("/") (a slash
means the file is ASCII text), its extension, and its size in
#strong[granules] — the disk's unit of space, 2,304 bytes. The first line
is the disk's own name, if it has one. The last line gives the drive and
the number of free granules; an empty disk has 68.

#stmt("FREE", from: "DISK BASIC", syntax: ("FREE({drive})",),
  errors: [?FC over 255; ?IO])[The number of free granules on a disk, as a
number your program can use.]

#stmt("RENAME DRIVE", from: "HDB-DOS", syntax: ("RENAME DRIVE {drive},\"{name}\"",),
  errors: [?FC; ?IO], words: ("RENAME DRIVE",))[Gives a disk a name, which
#tt("DIR") prints at the top. #tt("\"\"") removes it. The name is kept on
track 17, sector 17, where Disk BASIC never looks.]

#sect[Programs In and Out]
#ix("SAVE command", "LOAD command", "MERGE command", "ASCII files")

#stmt("SAVE", from: "DISK BASIC", syntax: ("SAVE \"{file}\"",
  "SAVE \"{file}\",A"), errors: [?DF disk full; ?IO; ?FN bad name])[
Puts the program in memory on the disk. With #tt(",A") it is saved as
ASCII text — the way you'd type it — which #tt("MERGE") and other
programs can read. A file of the same name is replaced without asking.]

#stmt("LOAD", from: "DISK BASIC", syntax: ("LOAD \"{file}\"",
  "LOAD \"{file}\",R"), errors: [?NE not found; ?FM not a BASIC program;
  ?IO])[Loads a BASIC program, erasing the one in memory. #tt(",R") runs it
too, and leaves your open files open.]

#stmt("RUN", from: "DISK BASIC", syntax: ("RUN \"{file}\"",),
  errors: [?NE; ?FM; ?IO])[Loads a program and runs it.]

#stmt("MERGE", from: "DISK BASIC", syntax: ("MERGE \"{file}\"",
  "MERGE \"{file}\",R"), errors: [?FM not saved with #tt(",A"); ?NE;
  ?IO])[Adds the lines of an ASCII program to the program in memory; a line
number in both is replaced by the disk's. #tt(",R") runs the result.]

#basbox("SAVE \"SIMPLE/PRO\"
SAVE \"SIMPLE2\",A
LOAD \"SIMPLE/PRO\"
RUN \"SIMPLE.PRO:1\"")

#sect[Tidying Up]
#ix("KILL command", "RENAME command")

#stmt("KILL", from: "DISK BASIC", syntax: ("KILL \"{file}\"",),
  errors: [?NE not found; ?AO open; ?IO])[Removes a file from the disk.
The extension isn't supplied for you: say #tt("KILL \"SIMPLE.BAS\"").]

#stmt("RENAME", from: "DISK BASIC", syntax: ("RENAME \"{old}\" TO \"{new}\"",),
  errors: [?NE no such file; ?AE new name taken])[Changes a file's name.
Both names need their extensions.]

#sect[Copies]
#ix("COPY command", "BACKUP command", "OVERWRITE? prompt")

#stmt("COPY", from: "HDB-DOS", syntax: ("COPY \"{file}\" TO \"{file}\"",
  "COPY \"{file}\" TO {drive}", "COPY \"{file}\""),
  errors: [?NE; ?AE on the same drive; ?DF; ?IO])[Copies one file.
#tt("TO") a drive number keeps the name. With no #tt("TO") at all, Disk
BASIC copies through one drive, asking you to change diskettes as it
goes — a leftover from single-floppy days.]

If the new file already exists on #emph[another] drive, HDB-DOS asks
before replacing it — in a program, it just replaces it. A copy onto an
existing file on the #emph[same] drive gives #tt("?AE ERROR"), as in
1981.

#fig("8", [Copying onto a file that's already there.],
  vdg("screens/using-overwrite.bin", to: 7))

Press #key("Y") to replace it, any other key to stop (#tt("ABORTED")).
For copies between the FujiNet's slots, see #tt("COPY :#") in Chapter 3.

#stmt("BACKUP", from: "DISK BASIC", syntax: ("BACKUP {drive} TO {drive}",
  "BACKUP {drive}"), errors: [?OM not enough memory; ?IO; ?DN no
  drive])[Copies a whole disk, all 35 tracks, onto another — erasing what
was there. Both drives are in the current slot; to copy a whole image
between slots, see #tt("BACKUP #").]

#tt("BACKUP") uses all the free memory as a buffer, so it is fastest from
an empty #tt("NEW") memory. Given one drive, it is the one-floppy backup,
and asks you to swap diskettes.

#sect[A Fresh Disk]
#ix("DSKINI command", "Formatting")

#stmt("DSKINI", from: "HDB-DOS", syntax: ("DSKINI {drive}",),
  errors: [?IO; ?FC over 255; ?SN a skip factor])[Empties a disk: every
sector becomes #cw("$FF"), which is how an empty Disk BASIC disk looks.
There is nothing to format on a FujiNet, so there's no skip factor.]

Typed at #tt("OK"), #tt("DSKINI") asks first:

#fig("9", [DSKINI makes sure.], vdg("screens/using-dskini.bin", to: 4))

#key("Y") empties the disk; any other key gives #tt("ABORTED"). In a
program it doesn't ask. #tt("DSKINI 0") erases the disk you're probably
using, so stop and read the drive number twice. To make a new disk image
on the SD card, use #tt("DSKINI #") (Chapter 3).

#stmt("VERIFY", from: "DISK BASIC", syntax: ("VERIFY ON", "VERIFY OFF"),
  errors: [?VF when a sector reads back wrong])[With #tt("ON"), every sector
written is read back and checked. It makes writing slower; the network
already checks what it carries, so most people leave it #tt("OFF").]

#stmt("UNLOAD", from: "DISK BASIC", syntax: ("UNLOAD {drive}",),
  errors: [?FC])[Closes every file open on one drive.]

#sect[Machine Language]
#ix("SAVEM", "LOADM", "RUNM", "EXEC")

#stmt("SAVEM", from: "DISK BASIC", syntax: ("SAVEM \"{file}\",{start},{end},{exec}",),
  errors: [?DF; ?IO])[Saves memory from #syn("{start}") to #syn("{end}") as a
machine-language program that starts at #syn("{exec}").]

#stmt("LOADM", from: "DISK BASIC", syntax: ("LOADM \"{file}\"",
  "LOADM \"{file}\",{offset}"), errors: [?NE; ?FM not machine language;
  ?IO])[Loads a machine-language program, #syn("{offset}") bytes higher than
it was saved if you give one. #tt("EXEC") then starts it.]

#stmt("RUNM", from: "HDB-DOS", syntax: ("RUNM \"{file}\"",),
  errors: [?NE; ?FM; ?IO])[Loads a machine-language program and starts
it: #tt("LOADM") and #tt("EXEC") in one word.]

#basbox("POKE &H3E00,&H86:POKE &H3E01,&H41:POKE &H3E02,&HB7
POKE &H3E03,&H05:POKE &H3E04,&H00:POKE &H3E05,&H39
SAVEM \"LETTER\",&H3E00,&H3E05,&H3E00
CLS:RUNM \"LETTER\"")

Those six bytes are #cw("LDA #$41 : STA $0500 : RTS"), a program that puts
an #tt("A") in the middle of the screen. #tt("RUNM") ran it:

#fig("10", [RUNM.], vdg("screens/using-runm.bin", to: 10))

#sect[Starting Up]
#ix("DOS command", "OS-9")

#stmt("DOS", from: "HDB-DOS", syntax: ("DOS", "DOS {drive}"),
  errors: [?IO; ?SN])[Starts a disk. If track 34 holds an OS-9 or
NitrOS-9 boot, #tt("DOS") loads it and runs it. If not, it runs the disk's
#tt("AUTOEXEC.BAS"), if it has one, and otherwise just says #tt("OK").]

#ybox(title: [TWO MORE THINGS HDB-DOS KNOWS])[#tt("PRINT CHR$(7)") rings
the Computer's beep, and #tt("PRINT CHR$(12)") clears the screen, as on
many other computers.]

#sect[Real Floppies]
#ix("DRIVE ON and DRIVE OFF")

HDB-DOS can share the drive numbers between the FujiNet and a Radio Shack
floppy controller — if the Computer has one, in a Multi-Pak with the
FujiNet. Most FujiNet owners never need these.

#stmt("DRIVE OFF", from: "HDB-DOS", syntax: ("DRIVE OFF", "DRIVE OFF {n}",
  "DRIVE ON"), errors: [?FC #syn("{n}") over 3], words: ("DRIVE OFF", "DRIVE ON"))[
#tt("DRIVE OFF") sends drives 0 to 3 to the floppy controller instead of
the FujiNet; #tt("DRIVE OFF n") only drives 0 to #syn("{n}"). #tt("DRIVE ON")
puts every drive back on the FujiNet, as at power-up.]

Without a floppy controller, a disk command on an "off" drive waits for
a controller that isn't there — perhaps for good. Press #key("RESET")
(which doesn't change the setting) and type #tt("DRIVE ON").

#block(breakable: false, {
stmt("DRIVE STOP", from: "HDB-DOS", syntax: ("DRIVE STOP", "DRIVE RESTORE"),
  errors: [none], words: ("DRIVE STOP", "DRIVE RESTORE"))[Left from
HDB-DOS's hard-disk days, when they parked a drive's heads and woke it
again. On a FujiNet they just close all files.]
  v(4pt)
  gbar
})
]
