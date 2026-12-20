# FujiNet Programmer's Guide for the Fairchild Channel F (preliminary)

`fujinet-programmers-guide-channelf.pdf`, built from the Typst sources here; the wiki edition is
`wiki/` (`make wiki`). Every example is F8 assembly for the Macro Assembler AS (`CPU F3850`).

| Part | Holds |
|---|---|
| Chapters 1-7 | the cartridge on the F8 bus, the tools, the memory map, the F8's habits, the mailbox, the screen and sound, the buttons and hand-controllers |
| The Programs | eleven complete programs: hello, adapter, controls, netget, json, netcat, fujidir, fujiboot, appkey, clock, fujibank |
| The Command Reference | every command the FujiNet answers the cartridge (118, by device), each with its parameters in order (size, name, meaning, range), its data, its reply's layout, how it fails, what the Channel F changes, an example, and what the example got on the rig |
| Appendices | the mailbox at a glance, the library (from its own comments), the BIOS, the F8 instructions the guide uses, findings |

## How it is checked

`make check` runs every gate; each is a script here:

| Gate | Checks |
|---|---|
| `tools/cmdcheck.py` | `tools/commands.json` covers exactly the commands fujinet-firmware 0688d54c1's RS-232 build dispatches (read with `git show`, never a working tree): 118 of 118 |
| `tools/refrun.py` | every `ref/*.asm` example, wrapped by `ref/skel.asm` into a cartridge image, assembled and run on the private rig in the reference's order on a fresh SD card, its reply and side effects compared with the entry's `expect`: 118/118 |
| `tools/refcov.py` | every entry has a meaning and range per parameter, a reply layout or text, failures, a Channel F note, an example, an expectation and a passing run; `tools/refexempt.json` is empty |
| `listings/` `make check` | the eleven programs built (`build.sh`, `tools/checkrom.py`) and run on the rig against fixture servers (`fixtures/`), each screen checked: 11/11; line length, definitions against the firmware, and every vendored block against its source |
| `snippets/check.sh` | the chapters' short fragments assembled |
| `../tools/f8table.py` | Appendix D: the instructions the guide's code uses |
| PDF | fonts, an even page count, no unresolved reference, nothing off the page |

The PDF reads `ref/results.json` (what each example got) and `f8table.json`; `make check`
refreshes both. `FINDINGS.md` is what writing and running the code found in the firmware, the
cartridge, CONFIG and MAME; Appendix E sums it up.

## Provenance

fujinet-firmware 0688d54c1; fujinet-config 42d1426 (the library's vendored blocks); the rig is
`../tools/shoot.sh` with the guide's own copy, `tools/pgshoot.sh` and `tools/pgdrive.lua`. No
Rev0 cartridge has been built; the guide says so.
