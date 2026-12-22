# OS-65D FujiNet BASIC Users Manual (preliminary)

The Challenger 1P's counterpart of the Apple II book *The FujiNet BASIC Extension*
(`../../apple2/basic_extension`): FujiNet BASIC 1.0 for OS-65D V3.3, the twenty-two
N-commands given with `DISK!"..."` or at the `A*` prompt, and the FujiNet printer as
device 4. The software is FujiNetWIFI/fujinet-osi, `osi-65d-with-fujinet-basic`; the disk
readers boot is `OSI/DOS/OS65D33-FUJINET.65D` on apps.irata.online.

Styled after Ohio Scientific's August 1978 *Superboard II / Challenger 1P Users Manual*,
as the other two C1P books here (`../common/osi.typ`).

| | |
|---|---|
| `manual.typ`, `front.typ`, `[a-k]-*.typ`, `lib.typ` | the book |
| `programs/` | every program the book prints, typed into OS-65D by a run |
| `runs/` | the runs: what is typed, what must appear, which screens to keep |
| `screens/` | the screens the runs captured (video RAM and `$D800`), and the printer's paper |
| `tnfs/` | MYHOST's files, as the runs serve them |
| `listing/` | FujiNet BASIC's source, copied from fujinet-osi `src/` (`make listing`) |
| `tools/rig.sh` | one run: MAME's `c1pfn` on a private fujinet-pc, in a network and mount namespace where icanhazip.com, ip-api.com and httpbin.org (`tools/bookd.py`) and MYHOST (TNFS, FTP) all answer on 127.0.0.1 |
| `tools/cmdcheck.py` | every command in the resident's table has its entry, every program and screen its run |

```
make            # fujinet-basic-users-manual-osic1p.pdf
make check      # cmdcheck, the fonts, an even page count
make screens    # every run again (needs MAME c1pfn, fujinet-pc, tnfsd, fujinet-osi built)
```

The runs reuse fujinet-osi's `tests/c1pbasic.lua` (FNOSI, default
`~/Workspace/fujinet-osi/osi-65d-with-fujinet-basic`) and the card's emulation from
fujinet-firmware `pico/osic1p` (OSIC1P). No run reaches the internet: the answers printed
have the real services' shapes, from documentation addresses.

Checked in the emulator only.
