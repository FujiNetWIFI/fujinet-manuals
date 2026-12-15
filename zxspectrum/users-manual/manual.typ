// ============================================================
// FUJINET ZX SPECTRUM INTRODUCTION -- the User's Manual
// Preliminary edition, December 2026
//
// In the house style of Sinclair Research's 1982 "ZX Spectrum
// Introduction": see ../common/sinclair.typ.
//
// Sources, read for every claim:
//   fujinet-hardware  Sinclair-ZX-Spectrum/FujiNet-ZX-Rev0 (README,
//                     schematic, case/case-spec.md, board-anchors.scad)
//   fujinet-firmware  ~/Workspace/fn-zx pico/zxspectrum (the card: its
//                     README, rom/*.asm, firmware/src), lib/hardware
//                     (status light, the card's updater); uncommitted
//   fujinet-config    ~/Workspace/fncfg-zx src/zxspectrum (every screen
//                     and key); uncommitted
// Screens are the Spectrum's screen memory captured from MAME with
// the card's own code, on fujinet-pc: see screens/*.steps and
// ../tools/shoot.sh.
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "lib.typ": *

#show: zx.with(title: "FujiNet ZX Spectrum Introduction (User's Manual, preliminary)")

#cover("/images/cover-intro.jpg",
  text(fill: white, weight: 700, size: 15pt, tracking: 0.3pt, "INTRODUCTION"))
#page(header: none, footer: none)[#ch-quiet()]

#include "front.typ"
#include "ch01-setup.typ"
#include "ch02-wifi.typ"
#include "ch03-config.typ"
#include "ch04-loading.typ"
#include "ch05-nmi.typ"
#include "ch06-basic.typ"
#include "ch07-printing.typ"
#include "ch08-joystick.typ"
#include "ch09-settings.typ"
#include "ch10-upkeep.typ"
#include "ch11-inside.typ"
#include "ch12-trouble.typ"
#include "appendix.typ"

#chapter("Index", "Index", toc: true)
#index-page()
#pad-even()
#back-cover[
  #text(weight: 700, size: 9pt, "FujiNet") \
  fujinet.online \
  github.com/FujiNetWIFI
  #v(4mm)
  FujiNet is not affiliated with Sinclair Research Ltd, \
  Amstrad plc or Sky Group, who own the ZX Spectrum's name.
]
