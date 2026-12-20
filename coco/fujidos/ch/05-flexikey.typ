#import "../style.typ": *

#chapter("5. Say It Again", subs: ("The Last Line, Again", "Changing It",
  "The Keys"))
#ix("FlexiKey", "Line editing", "Recalling a line")

#cols2[
You've just typed a long line, pressed #key("ENTER"), and got
#tt("?SN ERROR") because of one missing quote. Color BASIC would have you
type the whole thing again. FujiDOS remembers it.

The line recall built into FujiDOS is #strong[FlexiKey], written by Colin
J. Stearman for #emph[The Rainbow] in 1984 and carried in HDB-DOS ever
since. It works whenever you're typing at the #tt("OK") prompt.

#sect[The Last Line, Again]

Every time you press #key("ENTER"), FujiDOS keeps a copy of the line —
up to 250 characters. Then, on the next line:

#bl[#key-right brings back the next character of the old line.]
#bl[#key("SHIFT") #key-right brings back all the rest of it.]

So #key("SHIFT") #key-right #key("ENTER") runs the last line again, and
holding #key-right lets you walk along the old line to the place you
want to change.

#sect[Changing It]

As you walk along the old line, whatever you type takes the place of
what was there — it #emph[overtypes]. To insert instead, press
#key("SHIFT") #key-up first: what you type then goes in ahead of the rest
of the old line. To leave out part of the old line, press #key-down once
for each character to skip.

Here a line was typed and run once, then edited three ways. Each began
with seven #key-right presses, which bring back #tt("PRINT \""):

#fig("11", [Overtyping, inserting, and deleting with FlexiKey.],
  vdg("screens/flexikey-4.bin", to: 9))

#bl[Line 4: typed #tt("JELLO") over #tt("HELLO"), then #key("SHIFT")
#key-right for the rest.]
#bl[Line 5: #key("SHIFT") #key-up, typed #tt("OH, "), then
#key("SHIFT") #key-right.]
#bl[Line 6: #key-down six times to skip #tt("HELLO "), then
#key("SHIFT") #key-right, and #key("ENTER").]

The first two were abandoned with #key("BREAK"), which keeps the
remembered line; only #key("ENTER") replaces it.

#colbreak()

#sect[The Keys]

#block(breakable: false, table(columns: (auto, 1fr), stroke: 0.6pt + ink,
  inset: 5pt, align: (center + horizon, left),
  table.header(text(font: f-head, weight: 700, size: 9pt)[Key],
    text(font: f-head, weight: 700, size: 9pt)[What it does]),
  key-right, [Brings back the next character of the last line.],
  [#key("SHIFT") #key-right], [Brings back the rest of the last line.],
  [#key("SHIFT") #key-up], [Insert: what you type next goes in ahead of
  the old line's text instead of over it. Bringing back a character ends
  it.],
  key-down, [Skips the next character of the last line.],
  key-left, [Erases the character before the cursor, as always, and steps
  back along the old line too.],
  [#key("SHIFT") #key-left], [Erases the line you're typing, as always,
  and starts over at the beginning of the old one.],
  [#key("SHIFT") #key-down], [Ends the line #emph[without] running it:
  FujiDOS prints #tt("_"), keeps the line as the one to bring back, and
  starts a new line. Handy for building a line in two goes.],
  [#key("SHIFT") #key("CLEAR")], [Takes the next key literally — even an
  arrow or #key("CLEAR") — and puts it in the line.],
  [#key("CLEAR"), #key("BREAK")], [Do what they always do, and start the
  old line over from its beginning.],
  key("ENTER"), [Runs the line, and keeps it as the one to bring back.]))

#ybox(title: [NOTE])[FlexiKey works only while you type at the #tt("OK")
prompt. Programs that read the keyboard with #tt("INKEY$") see the arrow
keys as usual. Cassette input and output share FlexiKey's memory, so after
#tt("CLOAD") or #tt("CSAVE") there is no line to bring back until you
press #key("ENTER") again.]

#v(4pt)
#gbar
]
