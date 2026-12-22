// ============================================================
// FUJINET SUPERBOARD II / CHALLENGER 1P USERS MANUAL
// Preliminary edition, December 2026
//
// In the house style of Ohio Scientific's August 1978 "Superboard
// II / Challenger 1P Users Manual": see ../common/osi.typ.
//
// Sources, read for every claim:
//   fujinet-hardware  OSI-Challenger-1P/FujiNet-C1P-Rev0 (README, BOM,
//                     the board and its silkscreen)
//   fujinet-firmware  osic1p-dev ee1087604: pico/osic1p (the card),
//                     lib/device/rs232/osic1pFuji.h, the board's pin map
//                     (lights), lib/utils (the filter's wildcards)
//   fujinet-config    FujiNetWIFI/fujinet-config osic1p-dev 0431936,
//                     src/osic1p (every screen and key)
//   apps.irata.online OSI/DOS/ and OSI/MANUAL/ (published 2026-12-22;
//                     the tour browses them live), each disk booted from
//                     there in the rig
//   OSI               the 1978 Users Manual, the C1P Technical Report
//                     (where the 610 goes), the 600 parts layout (J1)
// Screens are video RAM captured from MAME's c1pfn (the card's own
// bus code, grafted) on fujinet-pc: see screens/*.steps and
// ../tools/shoot.sh.
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "lib.typ": *

#show: osi.with(title: "FujiNet Superboard II / Challenger 1P Users Manual (Preliminary)")

#cover(([FUJINET], [SUPERBOARD #roman-two(31pt)], [CHALLENGER 1P], [USERS #h(0.3em) MANUAL]),
  date: "Dec. 2026", maker: "FujiNet",
  foot: "FujiNet is not affiliated with Ohio Scientific, Inc., or its successors.")

#include "front.typ"
#include "a-intro.typ"
#include "b-setup.typ"
#include "c-config.typ"
#include "d-hardware.typ"
#include "e-help.typ"
#include "f-appendix.typ"
#pad-even()
