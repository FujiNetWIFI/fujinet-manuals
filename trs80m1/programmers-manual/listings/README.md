# The Programmer's Manual's listings

Every program in the book, as it is printed, and the scenario that proves it
runs: a MAME Model I with the FujiNet card (fujinet-firmware's `trs80fn`)
against a fujinet-pc built for RS232. All eleven scenarios pass, with the
link's timing both synchronous and `--async` (2026-12-13, firmware
7bcc170ac, fujinet-lib 70c98d6+ main, z88dk v25085).

| Listing | What it shows | Scenario |
|---|---|---|
| `basic/probe.bas` | Level II BASIC finds the card at port 208 (STATUS 44 = 2Ch), watches TICK count milliseconds at 210, asks the card what it has switched on (CONTROL 60h) | `basic/probe.steps` |
| `basic/term.bas` | a terminal on the RS-232 board, which the card answers as the FujiNet modem: ATNET0, ATDT host:port, then type away | `basic/term.steps` (echo server) |
| `basic/webget.bas` | a web page through the modem: dial port 80 (here 8146), send GET, print the reply | `basic/webget.steps` (web server) |
| `basic/fujibus.bas` | one FujiBus packet built by hand in BASIC (the clock's GET_ISO_LOCAL), SLIP-framed out of port 208, the reply decoded | `basic/fujibus.steps` |
| `basic/sendstr.asm` | the 24-byte USR routine TERM and WEBGET POKE in from DATA lines; `make -C basic` checks the DATA is its bytes | — |
| `asm/fnpipe.asm` | the pipe: PINIT, PFLUSH, PPUT, PGET and PWAIT with TICK timeouts | (in every asm program) |
| `asm/fujibus.asm` | FujiBus packets: FBNEW, FBBYTE, FBWORD, FBSTR, FBCALL, SLIP and the checksum | (in every asm program) |
| `asm/console.asm` | screen and keyboard through the Level II ROM, so it works booted or under a DOS | (in every asm program) |
| `asm/fujiinfo.asm` | the FujiNet's network, host slots and drive slots on one screen (C4h, F4h, F2h) | `asm/fujiinfo.steps` |
| `asm/netcat.asm` | N1:TCP:// with OPEN, WRITE, STATUS, READ, CLOSE | `asm/netcat.steps` (boot disk), `asm/netcat-ldos.steps` (/CMD under LDOS) |
| `c/netcat.c` | the same in C with fujinet-lib | `c/netcat.steps` |
| `c/weather.c` | JSON over HTTP, parsed by the FujiNet: OPEN, PARSE, QUERY | `c/weather.steps` (boot disk), `c/weather-ldos.steps` (/CMD under LDOS) |
| `c/mounter.c` | host slots, directories walked by number, a disk image mounted in a drive slot | `c/mounter.steps` |
| `www/WEATHER.JSON` | what WEATHER reads | — |

Each scenario also saves the screen at its telling moment, 1024 bytes of video
RAM, as `../screens/NAME.bin`, for the book's figures: `basic-ready` (MEMORY
SIZE? answered, READY), `probe`, `term-listing` (TERM typed in), `term`,
`webget`, `fujibus`, `fujiinfo` (taken with fujinet-pc's FN_SHOT_NET=1, a home
network's name and addresses), `netcat-asm`, `netcat-ldos`, `netcat-c`,
`weather`, `weather-ldos` and `mounter`.

`FINDINGS.md` holds what writing them turned up: how to reach BASIC with the
card plugged in, the RS-232 board as the card answers it, the bytes every
program puts on the pipe, and the firmware and library oddities met on the way.

## Building

```
make FW=~/Workspace/fujinet-firmware FNLIB=/path/to/fujinet-lib
```

* `basic/`: assembles `sendstr.asm` and checks TERM's and WEBGET's DATA lines
  are its bytes.
* `asm/`: each program as `build/NAME.dsk` (a boot disk for slot 1, behind the
  card's own boot sector from the firmware's `pico/trs80m1/client/boot.asm`) and
  `build/NAME.CMD` (for LDOS or another DOS). Needs z88dk (`Z88DK`, default
  `~/Workspace/z88dk`).
* `c/`: each program as `build/NAME.CMD` and `build/NAME.dsk`
  (`mkjv1.py cmdboot`). `FNLIB` is fujinet-lib's main branch built for the
  Model I (`make trs80m1` in it; release 5.1.1 has no trs80m1); its
  `include/` and `r2r/trs80m1/fujinet.trs80m1.lib` are used.

## Proving them

```
make check FW=... FNLIB=... FNPC=/path/to/fujinet-pc-rs232/dist \
     FUJINET_TCP=127.0.0.1:1991 FNPC_WEB=127.0.0.1:8056
./rig.sh c/weather.steps --async        # one scenario, async link timing
make frames                              # the FujiBus frames each scenario tapped
```

`rig.sh` keeps a private copy of the firmware's `pico/trs80m1` and
`pico/common` in `.rig/` (or `WORK`), puts `m1prog.lua` in as the rig's step
driver and runs the firmware's `run.sh` on the scenario. It needs MAME with the
card grafted in (`MAME`, as `run.sh` says), a fujinet-pc built for RS232
(`FNPC`), and DOS images in `DISKS` (the firmware's `tools/fetch-disks.sh`) for
the LDOS scenarios. Its web and echo servers are on 8146 and 8147
(`PORT_HTTP`, `PORT_ECHO`), so a run never meets another rig's 8046/8047.

`m1prog.lua` is the firmware's `m1text.lua` with five verbs more:

* `typeln` and `typefile` type a line, or a whole BASIC listing, waiting
  after each line until BASIC has taken it (the Model I keyboard has no
  buffer, and keys pressed while BASIC tokenises a long line are lost);
* `presskeys` holds each key a tenth of a second, the way a person types:
  the natural keyboard's 50 ms is too short for a program that looks at the
  keyboard between network calls;
* `quickload` runs a /CMD the way a DOS would (MAME's quickload, with 402Dh
  pushed as the DOS's return address), since nothing here can copy a file
  onto an LDOS disk;
* `tap` records the pipe's and the RS-232 board's bytes for `frames.py`;
* `shot` saves video RAM and `softreset` presses RESET, as the Owner's
  Manual's `m1shots.lua` does (with its guard against MAME re-running the
  script after a soft reset).

A scenario's `; env KEY=VALUE` lines are exported for its run, and mounted
images keep their own names in the FujiNet's slots (`rig.sh` patches its copy
of `run.sh` for both).
