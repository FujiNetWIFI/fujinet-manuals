// E. THE FILESYSTEM COMMANDS: NCD, NCAT/NDIR, NCATALOG, NMKDIR, NRMDIR, NDEL; NTYPE, NTRANS
#import "lib.typ": *

#section("E", "The filesystem commands")

Six commands treat a server as a disk: they choose a folder, list it two ways, make and
remove folders, and delete files. They take no channel, only a spec: each runs on the
FujiNet's eighth unit, N8, and is done before the next line of the program
runs.#ix("filesystem commands")

They work with every protocol that has folders (Section C): TNFS above all, and FTP, SMB,
NFS, SFTP, S3 and the FujiNet's own microSD card.

#command("NCD", "NCD spec")

Chooses the folder the other filesystem commands work in, as a prefix for every spec that
names no server. #ix("prefix")

#syn("NCD N:TNFS://MYHOST/GAMES/", "NCD LIB/", "NCD N:..")

The first names a folder on a server. The second goes down into a folder inside the one
chosen; the third goes back up one. A folder's name ends in a slash.

#errs[ERR \#7 for a missing spec, ERR \#E refused, ERR \#F no FujiNet.]

#command("NCAT", "NCAT", "NCAT spec", also: ("NDIR",))

Lists a folder in the layout of OS-65D's DIR, in the 24 columns a C1P shows: each file's name
and its size, then how many there are (#figref(<fig-ncat>)). Folders end in a slash and have
no size. A name too long for the line has the line to itself, and its size goes beneath it.
With no spec, NCAT lists the folder NCD chose. NDIR is the same command under OS-65D's name
for it.#ix("listing a folder")

The sizes are as the FujiNet gives them: bytes under 1K, then K.

#errs[ERR \#C for a folder that isn't there, ERR \#E refused, ERR \#F no FujiNet. #CTRL and
#key("C") stop a long list.]

#command("NCATALOG", "NCATALOG", "NCATALOG spec")

Lists a folder in the FujiNet's own long layout: each name whole, then its size, in lines
as the FujiNet sends them (#figref(<fig-catalog>)). They are too wide for 24 columns, and
wrap there: NCATALOG is the listing for a 48X12 screen, and for the printer.

#errs[As NCAT's.]

#command("NMKDIR", "NMKDIR spec")

Makes the folder _spec_ names.#ix("folders, making and removing")

#command("NRMDIR", "NRMDIR spec")

Removes the folder _spec_ names. Most servers remove only an empty one.

#command("NDEL", "NDEL spec")

Deletes the file _spec_ names.#ix("deleting a file")

#errs[ERR \#7 for a missing spec; ERR \#C or ERR \#E when the server refuses: no such file
or folder, a folder that isn't empty, a server you may not write to; ERR \#F no FujiNet.]

#part("A working session")

#figref(<fig-ncat>) is a session on MYHOST: NCD chooses its top folder, NMKDIR makes a folder
called SCRATCH there, and NCAT shows it among the rest. #figref(<fig-ndir>) lists the folder
GAMES/ inside it, with NDIR. #figref(<fig-catalog>) is the same folder with NCATALOG, on a
C1P whose CONFIG chose 48X12.

#scr2("fs-cat", "NCD, NMKDIR, then NCAT", "fs-dir", "NDIR of a folder inside",
  la: <fig-ncat>, lb: <fig-ndir>)

#scr("fs-catalog", "NCATALOG in 48 by 12", label: <fig-catalog>)

#part("Reading a text file")

Two more commands put a text file on the screen, for a look at a README, a web page or a
reply, with no NREAD loop.

#command("NTYPE", "NTYPE spec")

Opens the file, prints it as it comes, and closes it. A CR, an LF, or the two together end a
line, so a file from any kind of computer shows as lines. #CTRL and #key("C") stop it. NTYPE
runs on N8, and borrows no channel of yours.#ix("NTYPE")#ix("text files")

#errs[ERR \#7 for a missing spec, ERR \#C not found, ERR \#E refused, ERR \#F no FujiNet.]

#command("NTRANS", "NTRANS ch,trans")

Sets the translation NTYPE opens its file with: the numbers are NOPEN's (Section C).
NTRANS sends nothing; NTYPE gives the number to the FujiNet at its next open, and every one
after. One setting serves NTYPE whatever _ch_ says; write 0, the channel NTYPE runs on. It
starts at 0, the file as it is (#figref(<fig-ntype>)).

#errs[ERR \#8 for a channel above 7, or a translation above 4.]

#scr("ntype", "NTRANS, then NTYPE of a file made on Unix", label: <fig-ntype>)
