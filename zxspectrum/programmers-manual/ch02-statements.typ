#import "lib.typ": *

#opener(2, "% statements in programs", label: <statements>,
  desc: [The card's BASIC, in program lines],
  keys: ([*%info*, *%hosts*, *%host*, *%devices*, *%mount*, *%umount*, *%cat*],
    [*%boot*, *%config*, *%card*, *%time*, *%wifi*, *%scan*],
    [Expressions as arguments], [Reports]))

The User's Manual introduces the *%* statements one by one, typed on their own. They work
just the same in a program. BASIC checks a *%* statement's spelling when you enter the line,
as it checks any other, and puts the flashing #cursor("?") at a mistake; it carries the
statement out when the program reaches it.
#ix("% statements")

Here is a program that gathers up what the FujiNet has, two screens of it:

#listing("basic/survey.bas")

Lines 20, 40, 70 and 90 are statements the User's Manual showed you typed; line 60 waits
for a key between the two screens. #figref(<survey1>) and #figref(<survey2>) are what it
printed.

#pair(
  scr("basic-survey-1", [survey, its first screen], width: 0.47 * text-w, placement: none,
    label: <survey1>),
  scr("basic-survey", [and its second], width: 0.47 * text-w, placement: none,
    label: <survey2>))

#sect("The statements")
Square brackets mark what may be left out. Where a statement takes a number or a string,
any expression will do: a variable, a sum, a slice of a string.

#ztable(columns: (45%, 1fr),
  [Statement], [Does],
  [%info], [prints the FujiNet's network settings and its version],
  [%wifi], [prints the network it is on and whether it is connected],
  [%wifi s\$,p\$], [joins the network called s\$ with password p\$],
  [%scan], [prints the networks the FujiNet can hear, with their signal],
  [%time], [prints the date and time],
  [%hosts], [prints the eight host slots],
  [%host n,s\$], [puts the name s\$ in host slot n (1 to 8); "SD" is the microSD card],
  [%cat \[h\[,p\$\]\]], [prints the folder p\$ (else the top) of host h (else 1)],
  [%devices], [prints the eight device slots: slot, host, R or W, name],
  [%mount d,h,p\$], [puts the file p\$ on host h in device slot d, read only],
  [%umount d], [empties device slot d],
  [%boot \[d\]], [loads device slot d (else 1) now],
  [%config], [resets into CONFIG],
  [%card \[n\]], [prints the card's settings, or sets them to n (#chref(<cardcmd>))],
)

The rest, for streams and files, have chapters of their own: *%open* and *%close*
(#chref(<streams>)); *%aload*, *%asave*, *%tapein*, *%tapeout* and *%snapdir*
(#chref(<files>)); and *%lprint* (#chref(<ports>)).

#sect("Where they work")
The statements belong to 48 BASIC, on every model. On a 128 or grey +2 they work in 128
BASIC too, where the editor makes keywords of *CAT*, *LPRINT*, *OPEN \#* and *CLOSE \#* as you
type them: the card knows those as *%cat*, *%lprint*, *%open* and *%close*. On a +2A, +2B or
+3, +3 BASIC checks every line itself and reports a *%* statement as a mistake, so a program
that uses them must run in 48 BASIC.
#ix("48 BASIC")

The card's *%* statements setting must be on (it is, unless someone has turned it off), and
the card must not be in SpectraNet mode, where SpectraNet's own *%* statements take their
place.

#sect("Reports")
#ix("reports")
When a statement can't do what it was asked, it stops the program with a report, as BASIC's
own statements do. Spectrum BASIC has no way for a program to catch a report, so a program
that might meet one should look first where it can: *IN 10811* for the card
(#chref(<card>)), and *%hosts* or *%devices* before it trusts a slot.

#ztable(columns: (42%, 1fr),
  [Report], [Means],
  [FujiNet not answering], [the card can't reach the FujiNet],
  [FujiNet refused], [the FujiNet said no (a NAK): an empty host slot, a missing file, a
    server that won't answer],
  [No boot image], [*%boot* found nothing in the slot the card could load],
  [The card cannot boot it], [the card refused the image (the wrong kind, or another model)],
  [The card cannot reset], [the card refused *%config*],
  [Not a tape], [*%tapein*'s slot holds something else],
  [B Integer out of range], [a slot, host or stream number out of its range],
)

#exercises(
  [Write a program that asks for a host slot's number and a server's name, and puts the name
    in the slot with *%host*.],
  [Add a line to *survey* that stops with a message of its own when there is no card.],
  [What does *%cat 2* print if host slot 2 is empty?],
)
