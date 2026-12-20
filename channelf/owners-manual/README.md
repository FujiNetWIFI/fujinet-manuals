# FujiNet Owner's Manual for the Fairchild Channel F (preliminary)

`fujinet-owners-manual-channelf.pdf`, built from the Typst sources here; the wiki edition is
`wiki/` (`make wiki`).

For the owner of a FujiNet-ChannelF cartridge: its parts, putting it in, CONFIG (joining WiFi,
hosts and folders, loading a program, copying, naming hosts, the FujiNet's information and its
web page), a chapter for each of the seven Channel F network games on apps.irata.online,
FujiNet Go Channel F, updating, troubleshooting and care.

Styled after Fairchild's 1976 booklet for the console (see `../README.md`): each step stands
beside the console button or hand-controller move it uses and the screen it brings up.

| Make | Does |
|---|---|
| `make` | the PDF |
| `make screens` | every CONFIG screen again from `screens/*.steps` on the private rig (`../tools/shoot.sh`), and the games' from `games/shoot-all.sh` |
| `make art` | the cartridge drawings, from the hardware's printed shell (`../tools/art.mk`) |
| `make photo` | the contents page's halftone, from the System I photograph (not in the repository) |
| `make check` | fonts, an even page count, no unresolved reference, nothing off the page |
| `make wiki` | the wiki edition |

The games are played against live (private) servers, and their timing differs a little from
run to run, so a re-shoot can catch a different moment: after `games/shoot-all.sh`, check each
game step's picture still shows what its step says (`11-games.typ`).

`FINDINGS.md` lists what shooting the screens found: CONFIG's rename empties the other host
slots, CONFIG and all seven games name buttons 2 and 3 the other way round from the console,
lowercase a/m and g/o look alike, and more; `games/NOTES.md` has the games' evidence.

Every screen is the cartridge's own picture, from fujinet-firmware 0688d54c1 and CONFIG
42d1426 in MAME; no Rev0 cartridge has been built yet, and the book says so.
