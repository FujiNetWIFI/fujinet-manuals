#import "lib.typ": *

#chapter(7, "Printing", label: <printing>)

The FujiNet has a printer of its own. It isn't a machine with paper in it: it makes a page
of print in a file, a PDF, which you collect from the FujiNet's web page and print on any
printer you like, or keep. The card gives the Spectrum two ways to use it.
#ix("printer")

#sect("As a ZX Printer")
#ix("ZX Printer") #ix("COPY") #ix("LPRINT") #ix("LLIST")
In 48 BASIC, *LPRINT*, *LLIST* and *COPY* send their dots to the Sinclair ZX Printer, and
so do programs that printed on one. The card answers in the ZX Printer's place, takes the
dots line by line, and passes them on to the FujiNet's printer as printer graphics. So the
page comes out as the ZX Printer would have printed it, dots and all, but black on white
paper instead of silver.

For this the FujiNet's printer must be one that understands Epson printer graphics. Open
the FujiNet's web page (#chref(<upkeep>)), and under the printer choose *Epson 80*. Then
try it: put something on the screen and press #key("Z") (*COPY*) and #ENTER.
#figref(<print-screen>) was on the screen, and #figref(<print-copy>) is what came out.

#pair(
  scr("print-screen", [Something to print], width: 0.47 * text-w, label: <print-screen>,
    placement: none),
  [#figure(box(stroke: 0.5pt + ink, inset: 4pt, image("/users-manual/screens/print-copy.png",
    width: 0.4 * text-w)), caption: [The same, printed by *COPY*, as the FujiNet's PDF shows
    it], kind: image, supplement: [Figure]) <print-copy>])

The card's ZX Printer can be turned off in its settings (#chref(<settings>)), if you have a
real ZX Printer plugged into the card's through-port and would rather use that.

#sect("As a text printer")
#ix("%lprint")
The ZX Printer prints pictures of letters, slowly. For listings and text, type

#typed("%lprint")

and from then on *LPRINT* and *LLIST* send the characters themselves to the FujiNet's
printer instead, with each keyword spelt out, as a printer for words would want them. Any
of the FujiNet's printers will do then, not only an Epson. *COPY* still goes to the ZX
Printer, since it is a picture. *NEW* puts *LPRINT* and *LLIST* back to the ZX Printer.

#sect("On a 128, +2, +2A, +2B or +3")
In 128 BASIC and +3 BASIC, *LPRINT*, *LLIST* and *COPY* print through the machine's own
printer socket (the RS232 socket on a 128 and grey +2, the parallel one on a +2A, +2B or
+3), not the ZX Printer. To print on the FujiNet from one of these, use 48 BASIC.
