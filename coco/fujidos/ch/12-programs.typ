#import "../style.typ": *

#chapter("12. Six Programs to Try", subs: ("The Test Disk", "DADJOKE",
  "WEATHER", "NETCAT", "QRDEMO", "NETTEST", "DEMO"))
#ix("Test disk", "Example programs")

// one program: what it does beside its screen, then its listing
#let prog(name, num, cap, shot, body, from: 0, to: 16, size: 6.2pt,
          cols: 1) = {
  block(breakable: false, above: 1.4em, below: 0.4em, sticky: true, {
    sect(name)
    grid(columns: (1fr, 3.2in), column-gutter: 0.3in, {
      set par(justify: true)
      body
    }, {
      vdg(shot, from: from, to: to)
      figcap(num, cap)
    })
  })
  code-listing(name + ".BAS", "listings/" + lower(name) + ".bas",
    size: size, cols: cols)
}

#grid(columns: (1fr, 3.2in), column-gutter: 0.3in, [
#sect[The Test Disk]

FujiDOS comes with a disk of programs, #cw("fdtests-1.3.dsk"), on its
releases page (Chapter 2). Copy it to the FujiNet's SD card, put it in
drive 0 with CONFIG, and they're yours to run, list and borrow from.

Every listing in this chapter is printed straight from FujiDOS 1.3's
source, so it is exactly what's on the disk. Lower-case letters in the
listings are what you'd type with #key("SHIFT") #key("0") — they matter in
web addresses and in JSON names.
], [
#v(0.4in)
#fig("27", [The test disk.], vdg("screens/dir.bin", from: 2, to: 6))
])

#prog("DADJOKE", "28", [DADJOKE.], "screens/prog-dadjoke.bin", to: 4)[
A joke from #pc("icanhazdadjoke.com"), a web service that answers in JSON
if you ask it to — which is what the #tt("HEADER") in line 50 does. Line 80
makes the joke capitals on a 32-column screen, and lines 100–180 print it
without splitting a word across two lines. Lines 25–26 find out whether a
Color Computer 3 is in #tt("WIDTH 40") or #tt("80").]

#prog("WEATHER", "29", [WEATHER.], "screens/prog-weather.bin", from: 3,
  to: 10)[
Two web services, one after the other. #pc("ip-api.com") says roughly
where the FujiNet is, from its network address; #pc("open-meteo.com")
gives the weather there. Every value is picked out with #tt("JSONQUERY$"),
and the #tt("DATA") lines turn the weather service's condition number into
words. (The first lines of the screen, which name the town, are left out
of Figure 29.)]

#prog("NETCAT", "30", [NETCAT calling a bulletin board.],
  "screens/prog-netcat.bin", from: 5)[
A terminal in eight lines. Give it an address — #tt("TELNET://") for a
bulletin board, #tt("TCP://") for anything else — or press #key("ENTER")
for the one it suggests. Line 60 shows what has arrived with
#tt("NREAD$"), which never waits; line 70 sends each key you press. The
#tt(",1") in line 40 makes the line ending a plain CR, as a terminal
expects, and line 35 tells a telnet server the size of your screen.]

#prog("QRDEMO", "31", [QRDEMO's first code.], "screens/prog-qrdemo.bin")[
The three sizes of QR code, one per key press, each with its text below
it where there's room. The second has the same address as the first in
lower case, which needs the next size up.]

#prog("NETTEST", "32", [NETTEST, all passed.], "screens/nettest.bin",
  to: 5, size: 5.4pt)[
FujiDOS's own test of its network words, against #pc("httpbin.org"), a
service made for testing: thirty checks, a dot for each that passes. It's
the best reference there is for exactly how each word behaves — and if
your FujiNet's firmware is too old for something, NETTEST says which.]

#prog("DEMO", "33", [DEMO's menu.], "screens/prog-demo.bin", to: 11,
  size: 5.4pt, cols: 2)[
A guided tour of FujiDOS, a group of words per menu choice. Choose a
number and it shows each word working, with the statement it used. The
DEMO on the 1.3 test disk was written before #tt("FINFO") and
#tt("FUJIEXP"); a newer DEMO in the FujiDOS project shows them too.]

#gbar
