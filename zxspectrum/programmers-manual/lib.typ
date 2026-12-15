// lib.typ -- the Programmer's Manual's own helpers: screens and listings by name, the
// command reference. Every chapter file imports this.
#import "/common/sinclair.typ": *

#let S(name) = "/programmers-manual/screens/" + name + ".svg"
#let scr(name, caption, ..args) = zxscreen(S(name), caption, ..args)
#let L(name) = "/programmers-manual/listings/" + name
#let IMG(name) = "/images/" + name + ".png"

// A listing with its file's name over it, as a figure-less block.
#let listing(name, ..args) = block(above: 1.1em, below: 1em, breakable: true, {
  block(below: 0.3em, sticky: true, text(size: 7.4pt, weight: 700, name))
  if name.ends-with(".bas") { basfile(L(name), indent: 1.2em, ..args) }
  else { lstfile(L(name), size: 7pt, ..args) }
})

// ---------- the command reference ---------------------------
#let cmds = json("/programmers-manual/tools/commands.json")
#let devnames = (
  "FUJINET": [The FujiNet, device 70h],
  "NETWORK": [The network devices N1: to N8:, 71h to 78h],
  "CLOCK": [The clock, device 45h],
  "DISK": [The disks, devices 31h to 38h],
  "PRINTER": [The printer, device 40h],
  "MODEM": [The modem, device 50h],
)
#let pdesc(ps) = if ps.len() == 0 { [none] } else {
  ps.map(p => [#p.name (#p.size)]).join([, ])
}
#let command-reference(devices) = {
  for dev in devices {
    let rows = cmds.filter(c => c.device == dev)
    block(sticky: true, above: 1.4em, below: 0.6em,
      text(weight: 700, size: 9.4pt, devnames.at(dev)))
    columns(2, gutter: 5mm, {
      set text(size: 6.9pt, hyphenate: true)
      set par(justify: false, first-line-indent: 0pt, leading: 0.32em, spacing: 0.32em)
      for c in rows {
        block(above: 0.85em, below: 0pt, breakable: true, {
          block(below: 0.25em, sticky: true, [#text(weight: 700, size: 7.2pt, c.name)
            #h(0.3em)#text(font: f-zx, size: 6.2pt, c.code)])
          [#c.summary.]
          if c.params.len() > 0 [ #linebreak()#emph[Parameters:] #pdesc(c.params).]
          if c.data != "" [ #linebreak()#emph[Data:] #c.data]
          if c.reply != "" [ #linebreak()#emph[Reply:] #c.reply]
          if c.notes != "" [ #linebreak()#text(fill: luma(70), c.notes)]
        })
      }
    })
  }
}
