# The Programmer's Manual's listings

Every program the FujiNet Superboard II / Challenger 1P Programmer's Manual prints, with the
scenario that proves it in MAME's `c1pfn` (a Challenger 1P with the card's own bus code on J1)
against a fujinet-pc built for RS232. The book `read()`s these files, so a printed listing is
the one that ran.

| Part | Program | What it does |
|---|---|---|
| BASIC | `basic/poketest.bas` | shows that a POKE to the pipe can take a waiting byte (FINDINGS F2) |
| | `basic/probe.bas` | finds the card by its STATUS mark and prints its INFO in words |
| | `basic/fujibus.bas` | READ HOST SLOTS as a FujiBus packet built, framed and read by hand |
| | `basic/webget.bas` | N1 OPEN, STATUS, READ and CLOSE: HELLO.TXT from apps.irata.online |
| | `basic/weather.bas` | WEATHER.JSON picked apart in FujiNet BASIC for OS-65D 3.3 |
| 6502 assembly | `asm/screen.inc`, `pipe.inc`, `fujibus.inc` | the book's small library |
| | `asm/fujiinfo.s` | the card's INFO and the FujiNet's adapter config |
| | `asm/netcat.s` | a line terminal on a TCP connection |
| | `asm/bootdisk.s`, `mkboot.py` | a disk of one track whose track 0 is the whole program |
| | `asm/index.s` | times drive A's turn by the index hole and the card's TICK |
| C | `c/netcat.c` | NETCAT with fujinet-lib, keys and network at once |
| | `c/weather.c` | WEATHER.JSON from GitHub, picked apart by the FujiNet's parser |
| | `c/mounter.c` | walks a host's directories and mounts an image in drive B |

Each `NAME.steps` beside a program is its scenario: it boots the machine, types or runs the
program, checks its real output with `must` lines, and saves the screen the book shows with
`shot` (into `../screens/`).

## Building

```sh
make                 # the asm and C boot disks, FujiNet BASIC's disk, a check of the BASIC lines
make check           # every scenario, as it is and with --async: 24 runs
make frames          # the FujiBus packets the last check tapped, decoded
```

Needs:
- **cc65** (`ca65`, `ld65`, `cl65`): built from git, V2.19 `92fa7cb23`.
- **FW**, a fujinet-firmware tree with `pico/osic1p` (default `~/Workspace/fn-osic1p`):
  - the bring-up branch `osic1p-dev`, `ee1087604`, at github.com/tschak909/fujinet-firmware;
    master has no `pico/osic1p` yet;
  - its `client/boot.s` is the track-0 loader the asm and C disks start with;
  - its `tools/mk65d.py` makes them;
  - its `build/disks` (`tools/fetch-disks.sh`) gives MOUNTER its OS-65D, PICO-DOS and CP/M-65 disks.
- **FNLIB**, fujinet-lib with the `osic1p` target built, `r2r/osic1p/fujinet.osic1p.lib`
  (default `~/Workspace/fnlib-osic1p`):
  - its branch `osic1p-dev`, `31ccfb9` off `main` `7c2d960`, at github.com/tschak909/fujinet-lib:
    no released fujinet-lib has the target yet;
  - the library there was built by defoogi (`make osic1p/r2r`), and links with the cc65 above.
- **FNBASIC**, fujinet-osi's `osi-65d-with-fujinet-basic`, built (`tools/fetch.sh && make`), for
  `weather.bas` (default `~/Workspace/fujinet-osi/osi-65d-with-fujinet-basic`): github.com/FujiNetWIFI/fujinet-osi
  `e97cf0d` or later.
- **MAME's `c1pfn`**, from `pico/osic1p/emu/apply.sh` (default `~/Workspace/mame-osi`).
- **FNPC**, a fujinet-pc RS232 dist from the same firmware tree:
  - with `osic1p/tools/fn-shot.patch` for FUJIINFO's screen;
  - its `fnconfig.ini` `[BOIP] port` is `FUJINET_TCP`'s.
  - It is the rig's own: `rig.sh` rewrites its `SD/osi` to three disks and takes away the
    placeholder file the dist ships in `SD/`.

## The rig

`rig.sh STEPS [run.sh options]` runs one scenario. It keeps a private copy of the firmware's
`pico/osic1p` and `pico/common` in `WORK`, with `c1pprog.lua` in place of the rig's step
driver. `c1pprog.lua` adds five steps to the firmware's `c1ptext.lua`:
- `typeln` and `typefile` type BASIC a line at a time;
- `twice` waits until a text shows twice, a typed line and its echo;
- `shot` saves the screen;
- `tap` logs every access to the pipe, dummy reads too.

| Variable | Default | |
|---|---|---|
| `FW` | `~/Workspace/fn-osic1p` | the firmware tree |
| `WORK` | `listings/.rig` | the private copy, the taps |
| `FNPC` | (required) | the fujinet-pc dist |
| `FUJINET_TCP`, `FNPC_WEB` | `127.0.0.1:1975`, `127.0.0.1:8075` | its BoIP and web ports |
| `PORT_HTTP` | 8076 | the web server a scenario's `; http` starts, serving `www/` |
| `PORT_ECHO` | 8077 | `echo.py`, a local echo server, for `; echo` (the NETCATs now talk to tcpbin.com) |
| `C1P_SHOTS` | `../screens` | where `shot NAME` puts `NAME.bin` |

`--async` lets emulated time run on while the link waits, as a real C1P's clock does. Every
scenario passes both ways. `index.steps` runs at real speed (`; realtime`), since it times the
drive against TICK, and so do the NETCATs, whose echo crosses the internet.

The network programs use public servers, so a reader's copy works as printed: the NETCATs
tcpbin.com's echo port 4242, WEATHER.C this folder's `www/WEATHER.JSON` on
raw.githubusercontent.com, WEBGET and `weather.bas` copies of `www/` on
https://apps.irata.online/OSI/MANUAL/ (a typed URL has to be in capitals, and GitHub's paths
are not). `make check` needs the internet.

## Results

`make check` on 2026-12-22: 24 passed, 0 failed (12 scenarios, synchronous and `--async`).
What writing them turned up is in [FINDINGS.md](FINDINGS.md).
