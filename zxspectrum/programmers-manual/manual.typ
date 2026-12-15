// ============================================================
// FUJINET ZX SPECTRUM PROGRAMMING -- the Programmer's Manual
// Preliminary edition, December 2026
//
// In the house style of Steven Vickers' "ZX Spectrum BASIC
// Programming" (Sinclair Research, 1982; second edition 1983):
// see ../common/sinclair.typ.
//
// Sources, read for every claim:
//   fujinet-firmware  ~/Workspace/fn-zx (5ea66825d + uncommitted):
//                     pico/zxspectrum (firmware/include/zx_card.h,
//                     fuji_mailbox.h, zx_service.h; rom/*.asm, zxmail.inc),
//                     the RS232 devices (tools/cmdcheck.py)
//   fujinet-lib       ~/Workspace/fnlib-zx bus/zxspectrum; uncommitted
// Every program is listings/, proven by `make check-listings` on the
// 48K, 128K and +3 in MAME; its screens come from the same rig
// (`make screens`).
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "lib.typ": *

#show: zx.with(title: "FujiNet ZX Spectrum Programming (Programmer's Manual, preliminary)")

#cover("/images/cover-prog.jpg", {
  text(fill: white, weight: 700, size: 15pt, tracking: 0.3pt, "FUJINET")
  h(0.25em)
  text(fill: white, weight: 400, size: 15pt, "programming")
})
#page(header: none, footer: none)[#ch-quiet()]

#include "front.typ"
#include "ch01-card.typ"
#include "ch02-statements.typ"
#include "ch03-streams.typ"
#include "ch04-files.typ"
#include "ch05-mailbox.typ"
#include "ch06-network.typ"
#include "ch07-card-commands.typ"
#include "ch08-cartridges.typ"
#include "ch09-c.typ"
#include "ch10-spectranet.typ"
#include "ch11-ports.typ"
#include "appendices.typ"

#chapter("Index", "Index")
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
