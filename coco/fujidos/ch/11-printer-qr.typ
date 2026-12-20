#import "../style.typ": *

#chapter("11. Paper, Squares and Speed", subs: ("The FujiNet's Printer",
  "QR Codes", "How Big?", "Where?", "Double Speed"))
#ix("Printer", "FPRINT command")

#cols2[
#sect[The FujiNet's Printer]

The FujiNet has a printer built in — a make-believe one, whose pages you
fetch from the FujiNet's web control panel, as a file to keep or print
on a printer of today. Disk BASIC prints through the Computer's serial
port; #tt("FPRINT") sends that printing to the FujiNet instead.

#stmt("FPRINT", syntax: ("FPRINT ON", "FPRINT OFF"), errors: [?SN anything
else (#tt("FPRINT") and #tt("ON") need a space between)])[With
#tt("ON"), everything printed — #tt("LLIST"), #tt("PRINT #-2") — goes to the
FujiNet's printer. #tt("OFF") sends it back to the serial port.]

#basbox("10 REM A PROGRAM LISTING
20 PRINT \"HELLO, PRINTER\"
FPRINT ON
LLIST
PRINT #-2,\"THE END\"
FPRINT OFF")

Then, on a personal computer, open the FujiNet's web control panel and
choose the printer page. What came out was:

#cpanel("the printout", "10 REM A PROGRAM LISTING
20 PRINT \"HELLO, PRINTER\"
THE END", accent: dim)

Each time you fetch the printout, the FujiNet starts a new one.

FujiDOS sends a #strong[print job] to the FujiNet as it goes, and tells
the FujiNet the job is finished at #tt("FPRINT OFF"), at #tt("CLOSE") or
#tt("CLOSE #-2"), and whenever BASIC comes back to #tt("OK") — so a
program's printing, or an #tt("LLIST") typed at the keyboard, is complete
the moment you see #tt("OK"). The printer's style (plain text, or one of
the printers it imitates) is chosen in the web control panel.

#sect[QR Codes]
#ix("QR codes", "QRCODE command")

A QR code is a square of black and white blocks that a telephone's camera
reads as text — usually a web address. FujiDOS has the FujiNet work out the
pattern and draws it on the screen with the Computer's block graphics.

#stmt("QRCODE", syntax: ("QRCODE \"{text}\"", "QRCODE @{position},\"{text}\""),
  errors: [?LS text too long; ?FC empty text, or off the screen; ?HP in
  #tt("WIDTH 40") or #tt("80"); ?IO])[Draws #syn("{text}") as a QR code on
the 32-column screen: in the middle, or with its top left corner at
#tt("PRINT @") #syn("{position}").]

The code is drawn black on buff, and #tt("QRCODE") draws no border round
it. A reader needs a quiet margin of light round a code, so clear the
screen to buff first with #tt("CLS 5"):

#basbox("10 CLS 5:QRCODE \"HTTPS://FUJINET.ONLINE/\"
20 GOTO 20")

#fig("25", [A QR code. Point a telephone at it.],
  vdg("screens/qrcode.bin"))

Line 20 holds the picture: at #tt("OK") BASIC would print over it.

#colbreak()

#sect[How Big?]

Each block of the code is half a character cell tall and one cell wide,
so the code fits the 32-by-16 screen in three sizes. FujiDOS uses the
smallest that holds your text:

#block(breakable: false, table(columns: (auto, auto, 1fr), stroke: 0.6pt + ink,
  inset: 4.5pt, align: (center, center, left),
  table.header(..([Blocks], [Screen], [Text it holds]).map(h =>
    text(font: f-head, weight: 700, size: 9pt, h))),
  [21 × 21], [21 × 11], [up to 17 characters],
  [25 × 25], [25 × 13], [up to 32],
  [29 × 29], [29 × 15], [up to 53]))

Text in capitals, digits and a few symbols (#tt("space $ % * + - . / :"))
packs tighter, so it can be longer — the address in Figure 26 is 44
characters in the middle size. Lower case takes the full room per
character. Text that won't fit the largest size gives #tt("?LS ERROR").

#sect[Where?]

Without #tt("@"), the code is centered. With #tt("@") it starts at that
#tt("PRINT @") position (0 to 511), in the lower half of the character
cell; a code that would run off the right or bottom edge gives
#tt("?FC ERROR").

#basbox("10 CLS 5
20 QRCODE @1,\"HTTPS://GITHUB.COM/RICHSTEPHENS/FUJIDOS-COCO\"
30 GOTO 30")

#fig("26", [A larger code, placed at the top left.],
  vdg("screens/qrcode2.bin"))

#tt("QRCODE") writes straight into the 32-column text screen. On a Color
Computer 3 in #tt("WIDTH 40") or #tt("80") it gives #tt("?HP ERROR");
type #tt("WIDTH 32") first. It doesn't check for a graphics screen: if one
is showing, the code is drawn on the hidden text screen.

#sect[Double Speed]
#ix("CPUSPEED command", "Double speed")

A Color Computer 3 can run its processor at twice the usual speed. Color
BASIC has #tt("POKE 65497,0") for it, and no way to ask which speed it's
at. FujiDOS has a word for both:

#stmt("CPUSPEED", syntax: ("CPUSPEED", "CPUSPEED HI", "CPUSPEED LO"),
  errors: [?SN anything else])[Alone, prints #tt("HI") or #tt("LO"): the
processor's speed. With #tt("HI") or #tt("LO"), sets it.]

#session("CPUSPEED LO:CPUSPEED", "LO", "OK", "DIR", "...", "CPUSPEED",
  "HI", "OK")

A Color Computer 1 or 2 is always #tt("LO"), and #tt("CPUSPEED HI") does
nothing on one. On a Color Computer 3 every disk or network transfer leaves
the processor at #tt("HI"), as the example shows — so set #tt("LO") again
after disk work if your program needs the normal speed (for its timing,
or for a cassette).

#v(4pt)
#gbar
]
