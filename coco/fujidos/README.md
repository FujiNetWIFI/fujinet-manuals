# FujiDOS Owner's Manual & Programming Guide (Color Computer)

The third CoCo book: everything a FujiDOS 1.3 owner can type. FujiDOS
(github.com/RichStephens/fujidos-coco) is Disk Extended Color BASIC 1.1 +
HDB-DOS 1.5 + the FujiNet words, so this one book covers all three layers:
every disk command, sequential and direct-access files, FlexiKey, the
FujiNet words, network files, JSON/XML/HTML queries, the printer, QR codes,
the test-disk programs, and the ROM's insides and the disk format.

Preliminary edition, 68 pages: `fujinet-fujidos-manual-coco.pdf`. The wiki
edition is `wiki/FujiDOS-Manual-for-the-Color-Computer.md`.

## House style

Cut from the same cloth as `../getting_started` and
`../programmers-handbook` (the 1980 TRS-80 Color Computer Operation Manual
look): `style.typ` carries both books' preambles unchanged, then adds the
statement card (`stmt()`), the section opener, and `vdg()`, which draws a
captured screen. The book's structure follows Radio Shack's 1981 *Color
Computer Disk System Owner's Manual & Programming Guide*: three sections
(the disk system, the disk program, technical information) and lettered
appendices.

## Every screen is a capture

`screens/*.bin` are the 512 bytes of the text screen at `$0400`, saved from
a Color Computer running the FujiDOS 1.3 release ROM. `vdg()` draws each byte
as the MC6847 does (Hot CoCo face, inverse, semigraphics-4), so a figure is
always what the ROM printed. They come from:

- `rig/fdrig.c`: a headless Color Computer, the FujiNet Go CoCo Desktop's
  XRoar core, joined over the Becker port to the desktop's FujiNet library
  (FujiNet-PC) listening on a spare port (65524), so it keeps clear of a
  FujiNet already on 65504 and keeps the network for `N:` files.
- `rig/setup.sh OUTDIR`: builds it and provisions a FujiNet with the test
  disk on its SD card in drive 0.
- `tools/rig.py`: runs `examples/*.rig`, scripts of keystrokes, screen
  saves and expectations (`@expect`, `@reject`), each from a fresh FujiNet.
  It runs the machine in its own UTS namespace so `FINFO` shows the host
  name `FUJINET`; `@blank` erases a screen row that would show where the rig
  is (WEATHER's town).
- `tools/fprint-check.py`: prints with `FPRINT ON` and downloads the
  printout from the FujiNet's web server (`/print`).

## Building

```
make               # fujinet-fujidos-manual-coco.pdf
make preview       # preview/p01.png ... at 110 ppi
make screens       # re-run every example on the rig (needs FDREL, the rig)
make check         # every word has a card; no fallback fonts; even pages
```

`make screens` needs the FujiDOS 1.3 release files (`gh release download 1.3
-R RichStephens/fujidos-coco`) in `$FDREL`, and a built FujiNet Go CoCo
Desktop (`$GOCOCO`, its `build-gnome` core and `tools/fujinet/work/out`).
`make check` needs a fujidos-coco checkout at tag 1.3 in `$FDSRC`.

Network examples reach httpbin.org, icanhazdadjoke.com, tcpbin.com,
ip-api.com and open-meteo.com, so their screens change from run to run.

## Findings

`errata.md` lists what writing this book turned up: a FujiNet firmware
crash (a clock request before any other FujiNet command), places where
FujiDOS and its README differ, and what the Go desktop still lacks.
