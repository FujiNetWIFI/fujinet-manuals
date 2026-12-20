#import "../style.typ": *

#chapter("14. How Much Can One Disk Hold?", subs: ("Tracks, Sectors, Granules",
  "Track 17", "The Allocation Table", "The Directory", "Disks in an Image",
  "Reading a Sector from BASIC", "DSKCON"))
#ix("Disk format", "Tracks and sectors")

#cols2[
#sect[Tracks, Sectors, Granules]

A FujiDOS disk is laid out exactly as a Radio Shack diskette was: 35
#strong[tracks], numbered 0 to 34, each of 18 #strong[sectors], numbered 1
to 18, each of 256 bytes. That's 630 sectors, 161,280 bytes.

Files are given space a #strong[granule] at a time: 9 sectors, half a
track, 2,304 bytes. There are 68 granules — two on every track but track
17 — so a disk holds 156,672 bytes of files.

Granule #emph[g] is on track #emph[g]/2 (rounded down), plus one if that
is 17 or more; it is sectors 1–9 if #emph[g] is even, 10–18 if odd. So
granule 0 is track 0, sectors 1–9; granule 34 is track 18, sectors 1–9.

#sect[Track 17]
#ix("Directory track")

Track 17 is the disk's catalog:

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.6pt + ink,
  inset: 4pt, align: left,
  table.header(text(font: f-head, weight: 700, size: 8.6pt)[Sector],
    text(font: f-head, weight: 700, size: 8.6pt)[Holds]),
  [2], [The file allocation table],
  [3–11], [The directory: 8 entries a sector, 72 files at most],
  [17], [The disk's name (#tt("RENAME DRIVE")), ending with a zero byte],
  [1, 12–16, 18], [Nothing]))

#sect[The Allocation Table]
#ix("FAT", "File allocation table")

The first 68 bytes of sector 2 are one per granule:

#bl[#cw("$FF") — the granule is free.]
#bl[#cw("$00")–#cw("$43") — it's in use, and the number is the file's
next granule.]
#bl[#cw("$C0")–#cw("$C9") — it's a file's last granule, and the low
four bits say how many of its sectors are used.]

#sect[The Directory]

Each 32-byte entry:

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.6pt + ink,
  inset: 4pt, align: left,
  table.header(text(font: f-head, weight: 700, size: 8.6pt)[Bytes],
    text(font: f-head, weight: 700, size: 8.6pt)[Holds]),
  [0–7], [Name, padded with spaces. #cw("$00") in byte 0: a killed file;
  #cw("$FF"): never used, and the end of the directory.],
  [8–10], [Extension],
  [11], [Type: 0 BASIC program, 1 BASIC data, 2 machine language, 3
  editor source],
  [12], [#cw("$00") binary, #cw("$FF") ASCII],
  [13], [First granule],
  [14–15], [Bytes used in the last sector],
  [16–31], [Unused]))

#sect[Disks in an Image]
#ix("LSN", "Multi-disk images")

The FujiNet sees an image as a row of sectors, numbered from 0 — the
#strong[logical sector number], or LSN. Disk #emph[d] of an image, track
#emph[t], sector #emph[s] is

#align(center, block(above: 0.8em, below: 0.8em,
  text(font: f-mono, size: 8.4pt)[LSN = 630 × d + 18 × t + s − 1]))

So disk 0's directory sector (track 17, sector 3) is LSN 308 — the
sector every #tt("DIR") reads — and disk 1's is LSN 938.

#colbreak()

#sect[Reading a Sector from BASIC]
#ix("DSKI$ and DSKO$")

#stmt("DSKI$", from: "DISK BASIC", syntax: ("DSKI$ {drive},{track},{sector},{string1},{string2}",
  "DSKO$ {drive},{track},{sector},{string1},{string2}"),
  errors: [?FC track over 34, sector not 1–18, drive over 255; ?OS string
  space; ?IO], words: ("DSKI$", "DSKO$"))[#tt("DSKI$") reads one sector:
its first 128 bytes into #syn("{string1}"), the rest into
#syn("{string2}"). #tt("DSKO$") writes one, from the two strings.]

Those two strings need 256 bytes of string space, more than BASIC's 200
at power-up — hence the #tt("CLEAR") in line 10. This program reads the
first directory sector and prints the first four entries:

#basbox(read("../examples/dski.bas"))

#fig("34", [The test disk's directory, by hand.],
  vdg("screens/format-dski.bin", to: 6))

#tt("DSKO$") writes whatever you give it, directory and allocation table
included, without a question. Practice on a copy.

#sect[DSKCON]
#ix("DSKCON")

A machine-language program reads and writes sectors through
#strong[DSKCON], the routine whose address is at #cw("$C004"). Put the
request in six bytes of direct-page memory, then #cw("JSR [$C004]"):

#block(breakable: false, table(columns: (auto, auto, 1fr), stroke: 0.6pt + ink,
  inset: 4pt, align: left,
  ..(("$EA", "DCOPC", [2 to read, 3 to write]),
     ("$EB", "DCDRV", [Drive, 0–255]),
     ("$EC", "DCTRK", [Track, 0–34]),
     ("$ED", "DCSEC", [Sector, 1–18]),
     ("$EE-$EF", "DCBPT", [Address of a 256-byte buffer]),
     ("$F0", "DCSTA", [Comes back 0 if all went well]))
  .map(r => (text(font: f-mono, size: 7.6pt, r.at(0)),
             text(font: f-mono, size: 7.6pt, r.at(1)), text(size: 8.4pt, r.at(2))))
  .flatten()))

The drive is a disk in the current slot, as everywhere else. A failure
over DriveWire comes back as #cw("$80"). This BASIC program does it with a
five-byte routine, #cw("JSR [$C004] : RTS"), to read the allocation table
and count the free granules:

#basbox(read("../examples/dskcon.bas"))

#fig("35", [DSKCON, from BASIC.], vdg("screens/format-dskcon.bin", to: 4))

#v(4pt)
#gbar
]
