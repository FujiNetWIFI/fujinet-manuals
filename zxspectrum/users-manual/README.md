# FujiNet ZX Spectrum Introduction (the User's Manual)

*Preliminary edition, December 2026.* In the style of Sinclair Research's 1982 *ZX
Spectrum Introduction*; see [../README.md](../README.md) for the house style, fonts and rigs.

```sh
make            # fujinet-users-manual-zxspectrum.pdf
make check      # no fallback fonts, an even page count
make preview    # preview/page-NN.png at 72 dpi
make screens    # every screens/*.steps through ../tools/shoot.sh, then the SVGs
make wiki       # wiki/FujiNet-Users-Manual-for-the-ZX-Spectrum.md and its images
make images     # the card's drawings (../tools/images.mk)
```

| File | Is |
|---|---|
| `manual.typ`, `front.typ` | the book and its front matter |
| `ch01-setup.typ` ... `ch12-trouble.typ`, `appendix.typ` | the chapters |
| `lib.typ` | screens by name, the card's labelled plan and side views, the setup drawing, the joystick plug |
| `screens/*.steps` | the scenarios the screens come from; `screens/fnconfig.ini` is the FujiNet's host list for them; `.scr` the dumps, `.txt` the text, `.svg` the pictures, `print-copy.pdf` the FujiNet's printout |
