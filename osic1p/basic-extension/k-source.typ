// K. THE SOURCE LISTING: every line of FujiNet BASIC 1.0, from listing/ (make listing
// copies it from fujinet-osi's src/)
#import "lib.typ": *

#section("K", "The source listing")

Here is FujiNet BASIC 1.0, every line of it, as the 1978 manuals printed their programs: the
files that make FUJNET, in the order the first one includes them. They assemble with ca65
and link with ld65, of the cc65 suite, using the last file, fujnet.cfg. The same files, with
the tools that build the disk and the tests that run it, are in the fujinet-osi repository
at github.com/FujiNetWIFI, in osi-65d-with-fujinet-basic.#ix("source listing")

The addresses in OS-65D and its BASIC are from Ed's disassemblies of OS-65D V3.3, at Mark's
Lab (osi.marks-lab.com). os65d.inc names each one FujiNet BASIC uses.

#let files = ("fujnet.s", "os65d.inc", "install.inc", "util.inc", "fnbus.inc", "hook.inc",
  "args.inc", "cmds.inc", "printer.inc", "fujnet.cfg")

#let srcfile(name) = {
  block(above: 1.4em, below: 0.6em, sticky: true, text(weight: 700, upper(name)))
  ix(name, sub: none)
  block(breakable: true, width: 100%, {
    set text(font: f-list, size: 6.5pt, fill: ink)
    set par(leading: 0.34em, spacing: 0.34em, justify: false, hanging-indent: 0.4in)
    for l in read("/basic-extension/listing/" + name).trim(at: end).split("\n") {
      par(if l.trim() == "" { h(0pt) } else { l.replace("\t", "        ") })
    }
  })
}

#columns(2, gutter: 0.25in, for f in files { srcfile(f) })
