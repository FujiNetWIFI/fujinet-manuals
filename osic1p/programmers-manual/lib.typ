// lib.typ -- the Programmers Manual's own helpers: screens and listings by name.
#import "/common/osi.typ": *

#let S(name) = "/programmers-manual/screens/" + name + ".bin"
#let scr(name, caption, ..args) = osiscreen(S(name), caption, ..args)
#let L(path) = "/programmers-manual/listings/" + path
// A whole program, under a typed title line: PROGRAM n: NAME.
#let program(title, path, size: 8.9pt) = {
  block(above: 1.4em, below: 0.4em, sticky: true, text(weight: 700, upper(title)))
  lstfile(L(path), size: size)
}
// A hex byte or address, typed: hx("C200") gives $C200.
#let hx(s) = tt("$" + s)
