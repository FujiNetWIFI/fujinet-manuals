// FujiNet for the Fairchild Channel F: Programmer's Guide (preliminary).
// Build: make (typst compile --root .. --font-path ../fonts --ignore-system-fonts).
#import "lib.typ": *
#show: fairchild.with(title: "FujiNet for the Fairchild Channel F: Programmer's Guide")

#cover([FujiNet for the\ Fairchild Channel F:], sub: [Every Command,\ Explained.])

#contents-page(photo: image(IMG("cart-front"), width: 4.6in), extra: {
  set text(size: 7.6pt)
  set par(leading: 0.45em)
  [Programmer's Guide. Preliminary edition, December 2026, for the FujiNet-ChannelF
   Revision 0 cartridge, which has not yet been built. Every program and every example in it
   was assembled and run on the cartridge's own firmware, in emulation.]
})

#include "01-acquainted.typ"
#include "02-tools.typ"
#include "03-map.typ"
#include "04-f8.typ"
#include "05-mailbox.typ"
#include "06-screen.typ"
#include "07-controls.typ"
#include "10-programs.typ"
#include "20-reference.typ"
#include "30-appendices.typ"

#pad-even()
#back-cover[
  FujiNet is an open hardware and software project.\
  fujinet.online • github.com/FujiNetWIFI
  #v(0.4em)
  #text(size: 7pt)[Fairchild and Channel F are trademarks of their owners, named here only to
  say which console this cartridge is for. This book is not from them.]
]
