# FujiNet TRS-80 Model I — Programmer's Manual (preliminary)

The programmer's book for the **FujiNet TRS-80 Model I card**, Revision 0. Like the 1977 Level
I manual it is styled after, it teaches by doing: twelve chapters with exercises, sample
answers, and a part of complete programs.

- **Chapters 1–6, Level II BASIC:**
  - getting to BASIC with the card plugged in (hold BREAK);
  - the memory map; the pipe at ports 208–210; the card's own control commands (and getting
    the disks back with `OUT 209,66`);
  - FujiBus packets built by hand; the FujiNet modem on the RS-232 board; a web page.
- **Chapters 7–9, Z80 assembly:** a small library (console, pipe, FujiBus), FUJIINFO and
  NETCAT.
- **Chapters 10–11, C with fujinet-lib:** NETCAT, a JSON reader, and a disk mounter.
- **Chapter 12:** the FD1771, the interrupt latch and the printer port.
- **Appendices:**
  - A: every FujiBus command the RS232 build answers (118), typeset from
    `tools/commands.json`;
  - B: unfinished business in the firmware and fujinet-lib;
  - C: ports and memory;
  - D: a summary.

**Preliminary:** no Rev0 card has been built, and the book says so. Every program in it was
run in MAME's `trs80fn`: a stock 1.774 MHz Model I, Level II ROM, with the card's own bus code
grafted in. It ran against a fujinet-pc built for RS232 from fujinet-firmware master
`7bcc170ac`. Every screen was captured there.

## The listings

[`listings/`](listings/) holds every program, its build, and the scenario that proves it:

- `make -C listings` builds them.
- `make -C listings check` runs all eleven scenarios in the rig.

All pass, synchronous and `--async`. The book `read()`s these files when it is typeset, so a
printed listing can't drift from one that runs. [`listings/README.md`](listings/README.md)
says how to point the rig at a firmware tree, fujinet-lib (its main branch: release 5.1.1 has
no Model I target) and z88dk.

[`listings/FINDINGS.md`](listings/FINDINGS.md) records what writing them turned up:

- how to reach BASIC;
- the RS-232 board as the card answers it, and what the FujiNet modem does with it;
- the bytes each program puts on the pipe;
- the firmware and library oddities collected in Appendix B.

## Building

Requires [Typst](https://typst.app) 0.14 or newer; the fonts, drawings and style are shared in
`..` (see [`../owners-manual/README.md`](../owners-manual/README.md) for the house style and
fonts).

```sh
make            # -> fujinet-programmers-manual-trs80m1.pdf
make watch      # rebuild on save
make preview    # a PNG per page at 72 ppi, into preview/
make check      # cmdcheck, no fallback font, an even page count
make listings   # build every program (z88dk, fujinet-lib, a firmware tree)
make wiki       # the GitHub-wiki edition, from wiki/template.md
make images     # re-render the drawings
```

## The checks

- `tools/cmdcheck.py` reads the RS232 build's dispatch tables out of a fujinet-firmware
  checkout and diffs them against `tools/commands.json`. `FUJINET_FIRMWARE` names the
  checkout.
  - Every dispatched command must have an entry, and every entry must name a command its
    device dispatches. Current state: 118 entries, 118 commands, ok.
  - `--list` prints the dispatched set.
- `tools/commands.json` was written from the firmware source, handler by handler: parameters,
  data, reply, and what each does.
  - Its notes record what reading the code turned up. Appendix B's F8–F11 come from there,
    and F8 and F9 were checked again by hand.
  - The book prints it as Appendix A.
- `make -C listings check` is the proof that the programs run.

## Screens

`screens/*.bin` are video RAM captured by the listings' scenarios (`listings/m1prog.lua`'s
`shot` step), plus `out-209.bin` from the Owner's Manual's `eioff` scenario. They are typeset
cell for cell by `m1screen()` in [`../common/lien.typ`](../common/lien.typ).
