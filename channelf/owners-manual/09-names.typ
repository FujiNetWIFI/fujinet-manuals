#import "lib.typ": *

#chapter("Naming a Host", cols: 2, span: 1, label: <names>)[
Each of the eight host slots holds the name of a place to find programs: the memory card,
called #say[SD], or the name of a server on the network, such as #say[apps.irata.online].
#ix("hosts", sub: "naming")

#caution[In the CONFIG built into the cartridge's firmware of December 2026, saving a new name
  also empties the other host slots, all but the first. Until CONFIG is mended, give hosts
  their names on the FujiNet's web page instead (#chref(<info>)), and use the steps below
  only on a FujiNet whose other slots you do not need.]

#step(1, [Move the arrow to the slot.], [An unused slot reads #say[-- EMPTY --]. The list
  scrolls past the seventh line to the eighth.],
  shot: S("rename-empty"))

#step(2, [Press button 3, HOLD.], [The keyboard appears, headed #say[RENAME HOST], with the
  slot's present name on the second line, ready to change.],
  button: b-hold, shot: S("rename-keyboard"))

#step(3, [Type the name and choose OK.], [The keyboard works as it does for a password
  (#chref(<wifi>)). Type the server's name exactly; capitals and small letters matter.],
  shot: S("rename-typed"))

#sect("What a host's name may be")
#say[SD] is the memory card. A plain name, such as #say[apps.irata.online], is a server
that speaks TNFS, the protocol FujiNet's own servers use. #lead[ESC] on the keyboard leaves the
slot as it was.
]
