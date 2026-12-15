# FujiNet ZX Spectrum Programming (the Programmer's Manual)

*Preliminary edition, December 2026.* In the style of Steven Vickers' *ZX Spectrum BASIC
Programming*; see [../README.md](../README.md) for the house style, fonts and rigs.

```sh
make                  # fujinet-programmers-manual-zxspectrum.pdf
make check            # tools/cmdcheck.py, no fallback fonts, an even page count
make check-listings   # every program on the 48K, 128K and +3, full and real speed
make screens          # the programs' screens, through listings/rig.sh with a shot step
make wiki             # wiki/FujiNet-Programmers-Manual-for-the-ZX-Spectrum.md
```

| File | Is |
|---|---|
| `manual.typ`, `front.typ` | the book, its front matter and introduction |
| `ch01-card.typ` ... `ch11-ports.typ`, `appendices.typ` | the chapters and appendices A-D |
| `lib.typ` | screens and listings by name, the command reference |
| `listings/` | every program the book prints, its scenario, the rig, `FINDINGS.md` (see its README) |
| `screens/*.steps` | the listings' scenarios with `shot` steps |
| `tools/commands.json`, `tools/cmdcheck.py` | Appendix A, and the check of it against the firmware's dispatch (118 commands) |
