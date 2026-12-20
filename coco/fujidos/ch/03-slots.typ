#import "../style.typ": *

#chapter("3. Four Drives and Then Some", subs: ("The FujiNet's Drive Slots",
  "Two Kinds of Drive Number", "Several Disks in One Image",
  "Choosing a Slot", "Making Disks on the SD Card",
  "Back to CONFIG", "What Is My FujiNet?"))
#ix("Drive slots", "Drive numbers")

// a slot holding a stack of disks
#let slotpic(n, name, disks) = box(width: 100%, inset: 0pt, {
  block(breakable: false, width: 100%, fill: code-bg, stroke: 0.6pt + code-bd,
    inset: 6pt, {
    text(font: f-sans, weight: 700, size: 7pt, fill: grn-d)[SLOT #n — #tt("DRIVE #" + str(n))]
    h(1fr)
    text(font: f-mono, size: 7pt, name)
    v(3pt)
    stack(dir: ltr, spacing: 3pt, ..range(disks).map(i =>
      box(width: 0.62in, height: 0.42in, fill: white, stroke: 0.6pt + ink,
        radius: 1.5pt, align(center + horizon, {
          text(font: f-sans, size: 6pt, fill: dim)[DISK]
          linebreak()
          text(font: f-head, weight: 700, size: 10pt, str(i))
        }))))
  })
})

#cols2[
#sect[The FujiNet's Drive Slots]

A FujiNet has four #strong[drive slots], numbered 0 to 3. Each holds one
#strong[disk image] — a file, on the FujiNet's microSD card or on a
server somewhere on the network, that contains the sectors of a disk.
The FujiNet's CONFIG program is where you put images in slots: pick a
host, pick a file, pick a slot. (The #emph[Getting Started] manual walks
you through it.)

FujiDOS reads and writes those images as if they were diskettes in a
drive. The slot settings are kept in the FujiNet, so they are still there
the next time you turn it on.

#sect[Two Kinds of Drive Number]

A Radio Shack disk system had drives 0 to 3, and that was that. FujiDOS
has two kinds of drive number, and it's worth getting them straight now:

#bl[#strong[The slot] — which of the FujiNet's four drive slots FujiDOS is
using. You choose it with #tt("DRIVE #"). It starts at 0.]
#bl[#strong[The disk] — which disk #emph[inside that slot's image]. You
choose it the way you always chose a drive: #tt("DRIVE 1"),
#tt("DIR 1"), #tt("SAVE \"GAME:1\""). It runs from 0 to 255.]

An ordinary disk image holds one disk, disk 0. So most of the time the
slot is the only number that matters, and every command you knew works on
"drive 0" as before.

#sect[Several Disks in One Image]
#ix("Multi-disk images")

A disk image is just the disk's sectors, one after another: 630 of them,
161,280 bytes. HDB-DOS was written for hard disks, and it treats a bigger
image as #emph[several] disks laid end to end. Disk 0 is the first 630
sectors, disk 1 the next 630, and so on, up to disk 255.

#v(2pt)
#slotpic(1, "/TWO.DSK — 322,560 bytes", 2)
#v(2pt)

So an image twice the usual size holds disks 0 and 1. FujiDOS can't make
such an image itself; you make it on a personal computer by joining
#cw(".DSK") files end to end (#cw("cat a.dsk b.dsk > two.dsk") on Linux or
a Mac, #cw("copy /b a.dsk+b.dsk two.dsk") in Windows). A disk that is all
#cw("$FF") bytes is an empty, ready-to-use disk.

#fig("3", [Disk 1 of a two-disk image in slot 1.],
  vdg("screens/multidisk.bin", to: 13))

Asking for a disk past the end of the image gives #tt("?IO ERROR"), as
#tt("DIR 2") did in Figure 3. The FujiNet won't make the image longer by
itself.

#colbreak()

#sect[Choosing a Slot]

#stmt("DRIVE #", from: "HDB-DOS", syntax: ("DRIVE #{slot}",),
  errors: [?FC if #syn("{slot}") is over 255])[Makes #syn("{slot}") the
FujiNet drive slot that FujiDOS uses from now on. It closes any open
files and makes disk 0 the current drive. A FujiNet has slots 0 to 3.]

#basbox("DRIVE #1
DIR
DRIVE #0")

Nothing on the screen tells you which slot you're using; FujiDOS
remembers it until you change it, press #key("RESET") (which keeps it),
or turn the Computer off (which puts it back to 0). #tt("COPY") can reach
into other slots without changing it — see #emph[Copying Between Slots],
below.

#sect[Making Disks on the SD Card]
#ix("SD card", "DSKINI #", "BACKUP #")

These three commands work on the FujiNet's microSD card and drive slots.
For the first two, the FujiNet needs a host named #tt("SD") — capital S,
capital D — in its host list, as it has unless you've changed it. A
#tt("#") in front of the drive number is what tells FujiDOS you mean a
slot; without it, #tt("DSKINI") and #tt("BACKUP") are Disk BASIC's own
(Chapter 4).

#stmt("DSKINI #", syntax: ("DSKINI #{slot},\"{name}\"",),
  errors: [?FC slot over 3 or name not 1–100 characters; ?AE already on
  the card; ?IO no #tt("SD") host], words: ("DSKINI #",))[Makes a new,
empty disk image #syn("{name}")#cw(".DSK") in the top folder of the SD
card and puts it in #syn("{slot}"), ready to read and write.
#cw(".DSK") is added unless the name already ends with it.]

#stmt("BACKUP #", syntax: ("BACKUP #{from} TO #{to}",),
  errors: [?FC slot over 3, or the same slot twice; ?AE already on the
  card; ?IO slot empty, or no #tt("SD") host], words: ("BACKUP #",))[Copies
the whole image in slot #syn("{from}") to the top folder of the SD card,
under the same file name, and puts the copy in slot #syn("{to}").]

#tt("BACKUP #") is how you keep a disk you found on the network: put it
in a slot with CONFIG, then back it up to the card. The copy goes in with
the same access as the original — a read-only original gives a read-only
copy. Since the copy keeps its name, backing up an image that is already
in the card's top folder gives #tt("?AE ERROR").

#sect[Copying Between Slots]
#ix("COPY between slots")

#stmt("COPY :#", syntax: ("COPY \"{file}:#{from}\" TO \"{file}:#{to}\"",
  "COPY \"{file}:#{from}\" TO #{to}"), errors: [?FC slot over 3; ?NE; ?AE;
  ?IO], words: ("COPY :#",))[Copies one file from disk 0 of the image in
slot #syn("{from}") to disk 0 of the image in slot #syn("{to}"). With
#tt("TO #") the copy keeps its name.]

A name without #tt(":#") is on the current slot and drive, as always, so
#tt("COPY \"GAME:#1\" TO \"GAME\"") copies from slot 1 into the disk
you're using. If the file already exists in the other slot, FujiDOS asks
#tt("OVERWRITE? (Y/N)") (in a program it just overwrites).

#fig("4", [A new disk, a copy into it, and a backup.],
  vdg("screens/slots.bin", to: 11))

In Figure 4 the image in slot 1 was #cw("/LIBRARY/TOOLS.DSK"); the backup
made #cw("/TOOLS.DSK") and put it in slot 3.

#colbreak()

#sect[Back to CONFIG]
#ix("CONFIG command", "LOBBY command", "FUJIEXP command")

The #emph[Getting Started] manual takes you back to the FujiNet's CONFIG
program by pressing #key("RESET") and typing #tt("DOS"). FujiDOS gives
you three words that go there directly. Each
closes your files and restarts the Computer, so save your program first.

#stmt("CONFIG", syntax: ("CONFIG",), errors: [?SN if anything follows])[
Tells the FujiNet to put its CONFIG disk in drive 0, and restarts the
Computer into CONFIG.]

#stmt("LOBBY", syntax: ("LOBBY",), errors: [?SN if anything follows])[
The same, with the FujiNet's game lobby, where you can find a networked
game and the people playing it.]

#stmt("FUJIEXP", syntax: ("FUJIEXP",), errors: [?NE no FUJIEXP disk
found; ?IO])[Finds the newest copy of the #strong[FujiNet Explorer] disk
— any file whose name starts #cw("FUJIEXP") — in the top folder of the
SD card and in #cw("/COCO") on #pc("tnfs.fujinet.online"), puts it in
drive 0, and starts it.]

#tt("FUJIEXP") compares the dates of the two copies and starts the newer;
if they tie, the SD card's. If no host slot is #pc("tnfs.fujinet.online"),
it adds that server to the first empty host slot (and the FujiNet
remembers it); with no empty host slot, it looks only on the SD card. The
drive slots the FujiNet has saved are left as they were, so the next
power-up brings back your own disks.

#fig("5", [The FujiNet Explorer, started by FUJIEXP.],
  vdg("screens/fujiexp.bin"))

#sect[What Is My FujiNet?]
#ix("FINFO command", "IP address")

#stmt("FINFO", syntax: ("FINFO",), errors: [?SN if anything follows; ?IO
no answer])[Prints the FujiNet's network settings and firmware version.]

#fig("6", [FINFO, then TIME\$ and DATE\$, on FujiNet-PC.],
  vdg("screens/finfo.bin", to: 15))

The lines are the network's name (SSID), the FujiNet's own name, its IP
address, network mask and name server, its hardware (MAC) address, the
hardware address of the WiFi base station (BSSID), and the FujiNet's
firmware version. Figure 6 was taken on FujiNet-PC, the FujiNet that runs
on a personal computer, so its addresses are that computer's; a real
FujiNet shows your own network's. On a 32-column screen a long network or
host name wraps to the next line.

#v(4pt)
#gbar
]
