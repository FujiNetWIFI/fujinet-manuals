// ============================================================
// OS-65D FUJINET BASIC USERS MANUAL
// Preliminary edition, December 2026
//
// The Challenger 1P's counterpart of the Apple II book, "The FujiNet
// BASIC Extension" (../../apple2/basic_extension), in the house style
// of the Superboard II / Challenger 1P books: see ../common/osi.typ.
//
// Sources, read for every claim:
//   fujinet-osi       osi-65d-with-fujinet-basic (src/, README.md,
//                     tests/): the resident, its command table, errors
//   fujinet-firmware  lib/device/rs232/network.cpp and the protocols
//                     (what NLOGIN reaches, the status codes)
//   OS-65D V3.3       Ed's disassemblies of the DOS and its BASIC
//                     (Mark's Lab), and the C1P tutorial disk itself
// Every program in programs/ is run, and every screen in screens/ is
// captured, by the runs in runs/ (make screens): MAME's Challenger 1P
// with the card, on fujinet-pc, with every server the book names
// standing in on the machine's own address. See tools/rig.sh.
//
// Build: make   (typst compile --root .. --font-path ../fonts)
// ============================================================

#import "lib.typ": *

#show: osi.with(title: "OS-65D FujiNet BASIC Users Manual (Preliminary)")

#cover(([OS-65D], [FUJINET BASIC], [USERS #h(0.3em) MANUAL]),
  date: "Dec. 2026", maker: "FujiNet",
  foot: "FujiNet is not affiliated with Ohio Scientific, Inc., or its successors.")

#include "front.typ"
#include "a-intro.typ"
#include "b-start.typ"
#include "c-conv.typ"
#include "d-conn.typ"
#include "e-fs.typ"
#include "f-prog.typ"
#include "g-json.typ"
#include "h-servers.typ"
#include "i-printer.typ"
#include "j-appendix.typ"
#include "k-source.typ"
#section("L", "Index", head: false)
#index-page()
#pad-even()
