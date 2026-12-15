# FujiNet Superboard II / Challenger 1P — Programmers Manual (preliminary)

The programmer's book for the **FujiNet card for the Superboard II and Challenger 1P**,
Revision 0. It teaches by doing, eleven programs in all:
- **A, the card from a program:**
  - the memory map;
  - the pipe at $C200 and the card's own CONTROL commands (INFO, parts on and off, screen
    choices);
  - the NMOS 6502's stray reads and the rule of one read;
  - FujiBus packets.
- **B, BASIC:** PROBE, POKETEST (a POKE takes a waiting byte), FUJIBUS (READ HOST SLOTS by
  hand), WEBGET.
- **C, 6502 assembly:** a library (`screen.inc`, `pipe.inc`, `fujibus.inc`), FUJIINFO,
  NETCAT.
- **D, C with fujinet-lib:** NETCAT, a JSON reader, a mounter.
- **E, the floppy interface:** the PIA and ACIA, the `.65D` image, BOOTDISK (a disk of one
  track), INDEX (a turn timed).
- **F, appendices:**
  - F-1: every FujiBus command the RS232 build answers (118), typeset from
    `tools/commands.json`;
  - F-2: unfinished business;
  - F-3: a summary.
- **G:** the index.

**Preliminary:** every program was run in MAME's `c1pfn`, a stock 0.98 MHz C1P with the card's
bus code grafted in, against a fujinet-pc RS232 build of fujinet-firmware `osic1p-dev`
`ee1087604`. fujinet-lib's osic1p target was the uncommitted work in `~/Workspace/fnlib-osic1p`.

## The listings

[`listings/`](listings/) holds every program, its build and the scenario that proves it:
- `make -C listings` builds them;
- `make -C listings check` runs all eleven scenarios, plain and `--async`: 22 runs, all pass.

The book `read()`s these files, so a printed listing can't drift from one that runs.
[`listings/README.md`](listings/README.md) says what the rig needs. The evidence for
Appendix F-2 is [`listings/FINDINGS.md`](listings/FINDINGS.md).

## Building

```sh
make            # -> fujinet-programmers-manual-osic1p.pdf
make preview    # a PNG per page at 72 ppi, into preview/
make check      # cmdcheck, no fallback font, an even page count
make listings   # build every program
make screens    # re-run the listings' scenarios, which save the screens
make wiki       # the GitHub-wiki edition, from wiki/template.md
```

## The command reference

- `tools/commands.json` was written for the TRS-80 Model I book from the RS232 build's
  handlers (fujinet-firmware master `7bcc170ac`). This book's copy names the C1P where that
  one named the Model I, and adds OSIDisk to MOUNT IMAGE's formats.
- `tools/cmdcheck.py` diffs it against a firmware checkout's dispatch tables (set
  `FUJINET_FIRMWARE`). Against `osic1p-dev` `ee1087604` the result is 118 entries and 118
  commands: ok.
- `osic1p-dev` branched from an older master. The dispatched set is the same, but a
  handler's details may differ until the branch is rebased.
