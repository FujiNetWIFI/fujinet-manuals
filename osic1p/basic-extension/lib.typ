// lib.typ -- the FujiNet BASIC book's own helpers: screens and programs by name,
// a command's entry. Every section file imports this.
#import "/common/osi.typ": *

#let S(name) = "/basic-extension/screens/" + name + ".bin"
#let P(name) = "/basic-extension/programs/" + name + ".bas"
#let scr(name, caption, ..args) = osiscreen(S(name), caption, ..args)
// Two screens side by side, each a numbered figure with its own caption.
#let scr2(a, cap-a, b, cap-b, width: 2.85in, la: none, lb: none) = block(breakable: false,
  above: 1.1em, below: 1.1em, grid(columns: (1fr, 1fr), column-gutter: 0.25in,
    scr(a, cap-a, width: width, label: la), scr(b, cap-b, width: width, label: lb)))

// A program from programs/, as typed; every one is run by make screens (runs/).
#let prog(name, title) = block(breakable: false, above: 1.1em, below: 1.1em, {
  text(size: 9.6pt, upper(title))
  lstfile(P(name), breakable: false)
})

// What to type, set off: one or more lines, Letter Gothic, no RETURN key drawn.
#let syn(..lines) = lst(..lines)

// A command's entry: the name as a side head, the forms typed beneath it. The
// metadata is what tools/cmdcheck.py matches against the resident's command table.
#let command(name, ..forms, also: (), mark: true) = {
  if mark [#metadata((name: name, also: also))<cmd>]
  block(above: 1.9em, below: 0.5em, sticky: true, {
    text(weight: 700, name)
    for a in also { [#h(0.9em)#text(weight: 700, "or " + a)] }
  })
  if mark { ix(name); for a in also { ix(a) } }
  block(above: 0.5em, below: 0.9em, sticky: true, inset: (left: 0.45in),
    text(font: f-list, size: 10pt, par(leading: 0.5em, forms.pos().join(linebreak()))))
}
// The arguments of a command, a row each.
#let args(..rows) = ttable(columns: (1.15in, 1fr), [Argument], [Is], ..rows)
// The run-in paragraph that ends an entry.
#let errs(body) = block(above: 0.9em, below: 0.9em, par[#lead("Errors:")#body])
