# FujiNet for the TRS-80 Model I

Two preliminary books for the FujiNet TRS-80 Model I card, Revision 0: the card that takes the
place of the Expansion Interface. The firmware is fujinet-firmware `pico/trs80m1` and
`fujiversal-trs80m1`; the hardware is fujinet-hardware `TRS-80-Model-I/FujiNet-TRS80M1-Rev0`.

| Book | For |
|---|---|
| [owners-manual/](owners-manual/) | cabling, the switches, CONFIG, booting a DOS, the printer and modem, updates, troubleshooting, the edge pin-out |
| [programmers-manual/](programmers-manual/) | BASIC, Z80 assembly and C: the pipe, FujiBus, the modem, the network device, JSON, disks; the full command reference |

Both are styled after Radio Shack's 1977 *User's Manual for Level 1* (26-2101), whose scan is in
[learn/](learn/). Both say on their first page that no Rev0 card has been built yet. Their
screens were captured from the card's real firmware in MAME's `trs80fn` rig, and every program
in the Programmer's Manual was run there.

Shared by both:

| Folder | Holds |
|---|---|
| [common/lien.typ](common/lien.typ) | the house style: page, notes, keycaps, screens, Learned boxes, exercises, cover |
| [fonts/](fonts/) | every font the books use |
| [images/](images/) | the line-art drawings and logos |
| [tools/](tools/) | the screen-capture rig (`shoot.sh`, `m1shots.lua`, `fn-shot.patch`), the drawings (`images.mk` and its scripts), the wiki builder (`mkwiki.py`, `screen2txt.py`) |
