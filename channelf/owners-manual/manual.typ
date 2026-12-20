// FujiNet for the Fairchild Channel F: Owner's Manual (preliminary).
// Build: make (typst compile --root .. --font-path ../fonts --ignore-system-fonts).
#import "lib.typ": *
#show: fairchild.with(title: "FujiNet for the Fairchild Channel F: Owner's Manual")

#cover([FujiNet for the\ Fairchild Channel F:], sub: [The Network,\ Explained.])

#contents-page(photo: image(IMG("console-photo"), width: 5.2in), extra: {
  set text(size: 7.6pt)
  set par(leading: 0.45em)
  [Owner's Manual. Preliminary edition, December 2026, for the FujiNet-ChannelF Revision 0
   cartridge, which has not yet been built. What this book shows was seen on the cartridge's
   own firmware, running in emulation.]
})

#include "01-components.typ"
#include "02-connecting.typ"
#include "03-config.typ"
#include "04-controls.typ"
#include "05-wifi.typ"
#include "06-hosts.typ"
#include "07-loading.typ"
#include "08-copy.typ"
#include "09-names.typ"
#include "10-info.typ"
#include "11-games.typ"
#include "12-go.typ"
#include "13-update.typ"
#include "14-trouble.typ"
#include "15-care.typ"

#pad-even()
#back-cover[
  FujiNet is an open hardware and software project.\
  fujinet.online • github.com/FujiNetWIFI\
  #v(0.4em)
  #text(size: 7pt)[Fairchild and Channel F are trademarks of their owners, named here only to
  say which console this cartridge is for. This book is not from them.]
]
