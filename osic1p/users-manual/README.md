# FujiNet Superboard II / Challenger 1P — Users Manual (preliminary)

The user's book for the **FujiNet card for the Superboard II and Challenger 1P**, Revision 0.
It is lettered as OSI's 1978 book was:
- **A:** what the card is and what you need;
- **B:** the card's parts, where it goes in a C1P or beside a Superboard II, the ribbon,
  keeping a real 610 on J2, power and the lights, the keyboard, getting into CONFIG and BASIC;
- **C:** CONFIG: the network, host slots, the file browser and its filter, drive slots,
  booting, new disks and copies, the card's settings and layouts, saving and loading a BASIC
  program under OS-65D 3.1, other DOSes;
- **D:** the hardware, the memory map, a glossary, the J1 pin-out, the web page, updates;
- **E:** troubleshooting;
- **F:** CONFIG's keys, specifications, FujiNet Go OSI;
- **G:** the index.

**Preliminary:** written from the Rev0 design files and the firmware. Every screen is a
capture of the real CONFIG on the card's own firmware in MAME's `c1pfn` rig, on a fujinet-pc
built from fujinet-firmware `osic1p-dev` `ee1087604`. CONFIG is fujinet-config's osic1p port
as baked into that firmware (`6f7627b`, uncommitted work, shown as `6F7627B*`).

The technical material is in the companion [Programmers Manual](../programmers-manual/).

## Building

Requires [Typst](https://typst.app) 0.14 or newer. The fonts, drawings and style are shared in
`..`, so the book builds with `--root .. --font-path ../fonts --ignore-system-fonts`.

```sh
make            # -> fujinet-users-manual-osic1p.pdf
make watch      # rebuild on save
make preview    # a PNG per page at 72 ppi, into preview/
make check      # no fallback font embedded; an even page count
make wiki       # the GitHub-wiki edition, from wiki/template.md
make screens    # re-capture every screen from the MAME rig (see below)
make images     # re-render the drawings
```

## Screens

`screens/*.steps` are scenarios for fujinet-firmware's `pico/osic1p/run.sh`. They run with
[`../tools/c1pshots.lua`](../tools/c1pshots.lua): the firmware's `c1ptext.lua` plus a `shot
NAME` step that saves video RAM $D000-$D3FF and the last $D800 value (1025 bytes).
`osiscreen()` typesets them cell for cell, cropped to the window a TV shows; the wiki prints
them as text with [`../tools/screen2txt.py`](../tools/screen2txt.py).

To re-capture (`make screens`, which runs [`../tools/shoot.sh`](../tools/shoot.sh)):

- `FW`: a fujinet-firmware tree with `pico/osic1p` (`osic1p-dev`). Its `pico/osic1p` needs
  `build/client` (`./build.sh`, with `autorun.65d`) and `build/disks`
  (`tools/fetch-disks.sh`).
- `FNPC`: a fujinet-pc RS232 build from the same tree with
  [`../tools/fn-shot.patch`](../tools/fn-shot.patch) applied, its `[BOIP] port` 1970. The patch
  fakes nothing unless its variables are set:
  - `FN_SHOT_CONFIG_IMAGE=/autorun.65d` boots CONFIG as the card's own Fuji device does;
  - `FN_SHOT_WIFI=1` starts unjoined with six named networks;
  - `FN_SHOT_NET=1` reports a home network and the host name "FujiNet";
  - `FN_SHOT_VERSION` sets the firmware version shown.
  - A build from a `git archive` export needs a `git init` and a commit: the version step
    runs `git describe`.
- MAME's `c1pfn` (`pico/osic1p/emu/apply.sh`, default `~/Workspace/mame-osi`).

Before each scenario `shoot.sh` makes the SD fresh (`osi/` with the DOS images, an empty
`work/`, and the scenario's `; sd DEST DISK` seeds). `KEEPLOG=1` keeps a run's log with its
`dump` steps.

Rig behaviour worth knowing:
- MAME's machine starts at the D/C/W/M prompt, where a real one shows junk and waits for
  BREAK.
- A soft reset (`reset`) is a BREAK, not a power cycle: the card keeps its drives, and asks
  the FujiNet for CONFIG only at power-on.
- MAME's C1P has color memory, so CONFIG sees a 630 there.
