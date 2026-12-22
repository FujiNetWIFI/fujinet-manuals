// ============================================================
// FUJINET SUPERBOARD II / CHALLENGER 1P PROGRAMMERS MANUAL
// Preliminary edition, December 2026
//
// In the house style of Ohio Scientific's August 1978 "Superboard
// II / Challenger 1P Users Manual": see ../common/osi.typ.
//
// Sources, read for every claim:
//   fujinet-firmware  osic1p-dev ee1087604: pico/osic1p (c1p_card.h,
//                     c1p_disk.h, client/boot.s), pico/common
//                     (fuji_pipe.h), lib/device/rs232 (Appendix A)
//   fujinet-lib       tschak909/fujinet-lib osic1p-dev 31ccfb9 (the
//                     osic1p target)
//   fujinet-osi       e97cf0d: FujiNet BASIC for OS-65D (Program 5)
//   listings/         every program here, proven in MAME c1pfn:
//                     make -C listings check (24 runs); FINDINGS.md
// Disks: apps.irata.online OSI/DOS/ and OSI/MANUAL/ (published
// 2026-12-22, each booted from there in the rig).
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "lib.typ": *

#show: osi.with(title: "FujiNet Superboard II / Challenger 1P Programmers Manual (Preliminary)")

#cover(([FUJINET], [SUPERBOARD #roman-two(31pt)], [CHALLENGER 1P], [PROGRAMMERS], [MANUAL]),
  date: "Dec. 2026", maker: "FujiNet",
  foot: "FujiNet is not affiliated with Ohio Scientific, Inc., or its successors.")

#include "front.typ"
#include "a-card.typ"
#include "b-basic.typ"
#include "c-asm.typ"
#include "d-c.typ"
#include "e-floppy.typ"
#include "f-appendix.typ"
#pad-even()
