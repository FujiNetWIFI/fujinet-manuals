// lib.typ -- the Owner's Manual's own helpers. Every chapter file imports this.
#import "/common/fairchild.typ": *

// A screen by name: owners-manual/screens/NAME.svg (make screens).
#let S(name) = "/owners-manual/screens/" + name + ".svg"
#let IMG(name) = "/images/" + name + ".png"
#let ART(name) = "/build/art/" + name + ".png"

// The console's buttons as CONFIG uses them, by their own numbers and labels. CONFIG's
// footers name buttons 2 and 3 the other way round (see "The buttons", and Appendix E of the
// Programmer's Guide); these icons show the button to press.
#let b-time  = btn(1, top: "TIME", sub: "2 MIN", under: "PAGE UP")
#let b-mode  = btn(2, top: "MODE", sub: "5 MIN", under: "PAGE DOWN")
#let b-hold  = btn(3, top: "HOLD", sub: "10 MIN", under: "BACK")
#let b-start = btn(4, top: "START", sub: "20 MIN", under: "SELECT")
#let b-reset = btn("RESET")
#let c-push  = ctl(action: "push", width: 0.3in)
#let c-pull  = ctl(action: "pull", width: 0.3in)
#let c-up    = ctl(action: "up", width: 0.3in)
#let c-down  = ctl(action: "down", width: 0.3in)
#let c-twl   = ctl(action: "twist-left", width: 0.3in)
#let c-twr   = ctl(action: "twist-right", width: 0.3in)


