# FujiNet for the Fairchild Channel F

Two preliminary books for the FujiNet-ChannelF cartridge, Revision 0: a Videocart that is
also a FujiNet. The firmware is fujinet-firmware `pico/channelf` (the cartridge chip) and
`fujiversal-channelf` (the FujiNet); the hardware is fujinet-hardware
`Fairchild-Channel-F/FujiNet-ChannelF-Rev0`; CONFIG is fujinet-config `channelf/`.

| Book | For |
|---|---|
| [owners-manual/](owners-manual/) | 26 pages. Owners: the cartridge's parts, putting it in, CONFIG (WiFi, hosts and folders, loading, copying, naming hosts, the FujiNet's information and web page), every Channel F network game, FujiNet Go, updating, troubleshooting, care |
| [programmers-guide/](programmers-guide/) | 90 pages. Programmers, in F8 assembly: the cartridge on the F8 bus, the tools, the memory map, the F8's habits, the mailbox, the screen and the controls, complete programs, and the Command Reference: every command with its parameters, reply, failures and a run example |

Both are styled after Fairchild's own 1976 booklet for the console, *The Fairchild Video
Entertainment System: The Best of the Video Games, Explained.* (Computer History Museum
102646127): the 10 x 7.5 in landscape page in two inks on cream, ITC Kabel heads, Helvetica
Light text, and numbered steps beside the button they use and the screen they bring up. The
scan is in [learn/](learn/), which git ignores. Both books say on their first pages that no
Rev0 cartridge has been built yet.

Shared by both:

| Folder | Holds |
|---|---|
| [common/fairchild.typ](common/fairchild.typ) | the house style: the page, heads, steps, the console's buttons and panel, the hand-controller, the TV, call-outs, listings, tables, the green contents page, the index, the covers |
| [fonts/](fonts/) | ITC Kabel Std, Helvetica (with Light and a Light Oblique slanted from it by tools), Eurostile Extended, Letter Gothic |
| [images/](images/) | the cartridge drawn from the hardware's shell (with each part's place as JSON), the contents page's photograph, the FujiNet logo |
| [tools/](tools/) | the screen rig (`shoot.sh`, `chfdrive.lua`, `mkfontlua.py`, `fixtures.sh`, `irata-tree.txt`, `fn-shot.patch`), `chf2svg.py`, the drawings (`art.mk`, `stl2png.py`, `halftone.py`, `photohalf.py`), `layoutcheck.py`, `f8table.py` (the guide's Appendix D), the wiki builder (`typ2wiki.py`) |

## The rig

Every screen in both books is the cartridge's own picture: `tools/shoot.sh` runs a `.steps`
scenario in its own user, network and mount namespaces, with MAME's Channel F and the FujiNet
Videocart grafted in (`~/Workspace/mame-chf-manuals`, the `chf` subtarget), a private fujinet-pc
RS232 (`~/Workspace/fnpc-chf-manuals`), a fresh SD card, and a private TNFS server answering
as apps.irata.online with the real server's listing (`tools/irata-tree.txt`, 2026-12-19). The
video memory is saved at each `shot` and drawn dot for dot by `tools/chf2svg.py`.

## Provenance

| Tree | At |
|---|---|
| fujinet-firmware | 0688d54c1 (origin/master, 2026-12-19); fujinet-pc built from it with `tools/fn-shot.patch` (env-gated screenshot values) |
| fujinet-config | 42d1426 (`channelf/`, #375); its image, md5 a8d73eac, is the firmware's `pico/roms/config-channelf.bin` |
| fujinet-hardware | master (Rev0 board), and PR #87 abfbafc for the printed shell |
| games | the images published on apps.irata.online on 2026-12-19; servers from FujiNetWIFI/servers 3d20393, fujinet-fujibarrage a2dfd95, fujinet-fujiblast d24a653, fujinet-multiplayer-mule 0afd3fa |

What goes stale: the "Preliminary" notes (no Rev0 cartridge built), the findings
(`owners-manual/FINDINGS.md`, `programmers-guide/FINDINGS.md`) as they are fixed, and the
Updating chapter once the Channel F board is in FujiNet's releases and issue #2534 is done.
