# FujiNet TRS-80 Model I — Owner's Manual (preliminary)

The user's book for the **FujiNet TRS-80 Model I card**, Revision 0: the card that takes
the place of the Expansion Interface on a 40-wire ribbon from the Keyboard's expansion edge.
It covers what is in the box; the case's sockets, lights, button and the three switches; the
ribbon (the stripe goes on the *left* seen from the back), with a meter check; keeping a real
Expansion Interface on the same ribbon; power-on order; joining WiFi; host slots, the file
browser, drive slots; booting LDOS, NEWDOS/80 and TRSDOS; new disks and copies; the card
settings (and getting the disk block back from BASIC); the printer and the modem; the web
page, firmware updates and the lights. It ends with Troubleshooting, the expansion-edge
pin-out, interface specifications and a summary of every CONFIG key.

**Preliminary:** no Rev0 card has been built. The book was written from the design files and
the firmware, and says so on its first page. Every screen in it is a capture of the real
CONFIG running against the card's real firmware in an emulator: MAME's Model I with the
card's bus code grafted in, on a fujinet-pc built from fujinet-firmware master.

The technical material is in the companion [Programmer's Manual](../programmers-manual/).

## House style

After Radio Shack's 1977 *User's Manual for Level 1* (26-2101), Dr. David A. Lien's book (the
scan is in [`../learn/`](../learn/)). Both TRS-80 Model I books share the style in
[`../common/lien.typ`](../common/lien.typ):

- **Page:** a landscape 10¾ × 8½ page. A wide text column, a heavy halftone rule, and a narrow
  right column of gray-screened notes and drawings with bold quoted captions.
- **Openers and type:** big "Chapter N" openers in a Times bold, Century Schoolbook text.
- **Keys and screens:** black reversed keycaps; Video Display screens typeset cell for cell in
  the Model I's own character ROM.
- **End matter:** a "Learned in Chapter N" box at each chapter's end, an Appendix opener, ruled
  "Notes:" pages.
- **Cover:** the black cover with gray rounded frames.

There are no Radio Shack or Tandy marks: the FujiNet logo stands where theirs stood, and the
cover and first page say FujiNet is not affiliated with either.

The cartoon TRS-80 that made the 1977 book famous is not reproduced. Its places hold line-art
renders of the card and the Model I, each with a quoted caption.

## Building

Requires [Typst](https://typst.app) 0.14 or newer. The fonts, drawings and style are shared
in `..`, so the book builds with `--root .. --font-path ../fonts --ignore-system-fonts`.

```sh
make            # -> fujinet-owners-manual-trs80m1.pdf
make watch      # rebuild on save
make preview    # a PNG per page at 72 ppi, into preview/
make check      # no fallback font embedded; an even page count
make wiki       # the GitHub-wiki edition, from wiki/template.md
make screens    # re-capture every screen from the MAME rig (see below)
make images     # re-render the drawings (python3, numpy, Pillow, openscad, fujinet-hardware)
```

## Fonts

All in [`../fonts/`](../fonts/):

| Font | Use | Source |
|---|---|---|
| C059 (URW Century Schoolbook) | body, notes | URW, GPL with font exception (gsfonts) |
| Nimbus Roman (URW Times) | chapter titles, heads | gsfonts |
| Helvetica | captions, keycaps, program lines | as the CoCo books |
| Eurostile Extended Black | the cover lettering | font.download |
| Nimbus Mono PS | the typewritten personal note | gsfonts |
| Another Man's Treasure MIA 64C 2X3Y | the Model I's own character ROM, for the screens | Kreative Korp, free license (`AnotherMansTreasure-FreeLicense.txt`) |
| Source Code Pro | assembly and C (Programmer's Manual) | SIL OFL |

## Screens

`screens/*.steps` are scenarios for fujinet-firmware's `pico/trs80m1/run.sh`. They run with
[`../tools/m1shots.lua`](../tools/m1shots.lua), which is the firmware's `m1text.lua` plus a
`shot NAME` step that saves the 1024 bytes of video RAM, and a `softreset` step.
`screens/*.bin` are those captures. `m1screen()` typesets them cell for cell, and the wiki
prints them as text with [`../tools/screen2txt.py`](../tools/screen2txt.py).

To re-capture (`make screens`, which runs [`../tools/shoot.sh`](../tools/shoot.sh)):

- `FW`: a fujinet-firmware tree. Its `pico/trs80m1` needs `build/client` (`./build.sh`) and
  `build/disks` (`tools/fetch-disks.sh`).
- `FNPC`: a fujinet-pc RS232 build from the same tree, with
  [`../tools/fn-shot.patch`](../tools/fn-shot.patch) applied. The patch fakes nothing unless
  its variables are set.
  - `FN_SHOT_CONFIG_IMAGE=/autorun.jv1` boots CONFIG from its data folder, as the card's own
    Fuji device does.
  - `FN_SHOT_WIFI=1` starts unjoined with six named networks.
  - `FN_SHOT_NET=1` reports a home network's name, addresses and the host name "FujiNet",
    in place of the dummy WiFi's and the build machine's.
  - `FN_SHOT_VERSION` sets the firmware version shown.
- MAME's `trs80fn` (`pico/trs80m1/emu/apply.sh`).

The captures in this edition come from fujinet-firmware master `7bcc170ac` and the CONFIG
image it ships (fujinet-config `15b0693`).

Two things the rig does differently from a real machine:

- MAME's RESET key doesn't reach the rig's machine, so `screens/eioff.steps` uses a soft
  reset. A soft reset restarts the CPU and pulses the card's SYSRES\*, as switching the
  Model I off and on does.
- The rig's machine starts with zeros in video RAM. Where that shows, a stock Model I would
  show "@", so the boot-sector message is printed as its one line.

## Drawings

Nothing is photographed. [`../tools/images.mk`](../tools/images.mk) renders every plate:

- the card's case, from fujinet-hardware's OpenSCAD file, plus what shows through its openings;
- a parametric Model I Keyboard, Video Display and Expansion Interface;
- the ribbon and its connectors.

The renderer is the flat-shaded, black-outline `stl2png.py` the other FujiNet books use. The
cover's gray-on-black system is `make_cover_art.py`. The Model I is plausible line art, not a
measured replica.
