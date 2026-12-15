# The Programmer's Manual's programs

Every program the ZX Spectrum Programmer's Manual prints, each proven on a MAME Spectrum with
the FujiNet card (fujinet-firmware `pico/zxspectrum`) against a fujinet-pc of its own: on the
48K, the 128K and the +3, at MAME's full speed and at real speed. `make check` runs them all.

## The programs

BASIC, in 48 BASIC (on a 128K or +3: the menu's 48 BASIC). Each goes on a tape in device
slot 2, then `%tapein 2` and `LOAD ""`.

| Program | Shows |
|---|---|
| [basic/webget.bas](basic/webget.bas) | `%open` an HTTP page on stream 4, `INPUT #4` line by line, to report `8 End of file`; then `%close #4` typed |
| [basic/netcat.bas](basic/netcat.bas) | `%open` a TCP stream; `INPUT` a line, `PRINT #4` it, `INKEY$ #4` the answer to its ENTER; an empty line `%close`s |
| [basic/codesave.bas](basic/codesave.bas) | `%asave` the screen to the SD (`N:SD:///zx/circle.scr`), `CLS`, `%aload` it back, `POINT` checks the circle |
| [basic/survey.bas](basic/survey.bas) | `%info`, `%hosts`, `%devices` and `%cat` in a program |

Z80 assembly (z88dk-z80asm), from a tape in slot 1, booted by CONFIG, except the cartridge
and the SpectraNet one.

| Program | Shows |
|---|---|
| [asm/fnzx.inc](asm/fnzx.inc) | the card's mailbox: FNIN/FNOUT (the window in and out), FNCMD, FNBYTE, FNWORD, FNCALL |
| [asm/print.inc](asm/print.inc) | PRS and PRN through the ROM's RST 10h |
| [asm/fujiinfo.asm](asm/fujiinfo.asm) | GET_ADAPTERCONFIG_EXTENDED (70h C4h) by hand: SSID, hostname, IP, gateway, DNS, netmask, MAC |
| [asm/netcat.asm](asm/netcat.asm) | N1: OPEN, STATUS, READ, WRITE and CLOSE by hand: keys out one by one, answers to the screen, BREAK ends |
| [asm/clock.asm](asm/clock.asm) + [asm/cartscr.inc](asm/cartscr.inc) | an Interface 2 cartridge (`.rom` in slot 1): its own screen printing, the mailbox in cartridge mode, the clock device (45h `I`) once a second |
| [asm/spectranet.asm](asm/spectranet.asm) | the card in SpectraNet mode: SpectraNet's GETHOSTBYNAME, SOCKET, CONNECT, SEND, RECV and CLOSE through HLCALL/IXCALL; loaded over TNFS with SpectraNet's `%mount`, `%tapein` |

C (z88dk `+zx`, fujinet-lib's `zxspectrum` target), from a tape in slot 1, booted by CONFIG.

| Program | Shows |
|---|---|
| [c/mounter.c](c/mounter.c) | `fuji_get_host_slots`, a directory of `SD:/zx/run/` filtered to `*.tap`, `fuji_set_device_filename` + `fuji_mount_disk_image` on slot 1, `fuji_zx_boot_state`, `fuji_zx_reset(FUJI_ZX_RESET_BOOT)`: it boots the tape chosen (fujiinfo) |
| [c/weather.c](c/weather.c) | `network_open` an HTTP page of JSON ([www/weather.json](www/weather.json)), `network_json_parse`, `network_json_query` field by field |
| [c/netcat.c](c/netcat.c) | `network_open` a TCP stream, `network_write` each key, `network_status` + `network_read_nb` the answers, BREAK ends; one HALT a loop (FINDINGS F2) |

Every line is at most 46 columns (BASIC about 36), for the book's pages.

## Running them

```sh
make                      # everything into build/
make check                # 11 programs x 3 models x 2 speeds: a PASS/FAIL table
make check PROGS="basic/webget c/weather" MODELS=spec128 MODES=sync JOBS=1
RIG_SHOW=1 ./rig.sh asm/netcat.steps --model spec128 --async   # one run, its last screen
```

Each program has a `.steps` scenario beside it (fujinet-firmware's `pico/zxspectrum/run.sh`
format; its README lists the header lines). The verdict is the screen: the program's own
output, its answer from a server, or BASIC's report.

[rig.sh](rig.sh) runs a scenario in a copy of the firmware's `pico/zxspectrum`, in a network
namespace of its own (so its ports, 1995, 8095-8097, clash with nothing), with:
- [echod.py](echod.py) as the echo server (port 8097): it answers in capitals, so a netcat's
  screen shows the server's answer apart from what was typed (`hello fujinet` in,
  `HELLO FUJINET` back);
- [www/](www/) served beside the firmware's own test page (port 8096);
- `%BUILD%` in a scenario standing for `build/`.

A failed run's log (run.sh's output, MAME's, the end of fujinet-pc's) is kept in
`build/logs/`.

Needs: z88dk (`Z88DK`, default `~/Workspace/z88dk`); fujinet-lib with the `zxspectrum`
target built (`FNLIB`, default `~/Workspace/fnlib-zx`, uncommitted); a fujinet-firmware tree
with `pico/zxspectrum` built (`FW`, default `~/Workspace/fn-zx`, uncommitted); a fujinet-pc
RS232 build with `FUJI_EOL "\r"` (`FNPC`, default `~/Workspace/fnpc-zx-manuals/dist`); MAME
with the card (`MAME`, default `~/Workspace/mame-zx`); `unshare` and `tnfsd`.

[FINDINGS.md](FINDINGS.md) lists what the runs turned up.
