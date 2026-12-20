#import "../style.typ": *

#chapter("10. Picking Out the Plums", subs: ("Parse, Then Query", "JSON",
  "XML", "HTML", "What Comes Back"))
#ix("JSON", "XML", "HTML", "Parsing")

#cols2[
Most of what a web service sends isn't meant to be read a line at a
time. It is #strong[JSON] or #strong[XML] — text with a structure, where
the one value you want is buried among dozens you don't. Picking it out
in BASIC would take pages of #tt("MID$") and #tt("INSTR"). The FujiNet can
do it for you: it #strong[parses] the reply, and your program asks for a
value by its path.

#sect[Parse, Then Query]

#stmt("JSONPARSE", syntax: ("JSONPARSE #{n}", "XMLPARSE #{n}",
  "HTMLPARSE #{n}"), errors: [?NO not open; ?FM a disk file; ?IO the
  FujiNet couldn't parse it], words: ("JSONPARSE", "XMLPARSE",
  "HTMLPARSE"))[Has the FujiNet read the whole reply of network file
#syn("{n}") and parse it as JSON, XML or HTML. For a #tt("P") file, what
you've #tt("PRINT #")ed is sent first.]

#stmt("JSONQUERY$", syntax: ("JSONQUERY$({n},\"{path}\")",
  "XMLQUERY$({n},\"{path}\")", "HTMLQUERY$({n},\"{path}\")"),
  errors: [?NO; ?FM; ?TM; ?IO], words: ("JSONQUERY$", "XMLQUERY$",
  "HTMLQUERY$"))[The value at #syn("{path}") in a parsed reply, up to 255
characters; #tt("\"\"") if there's nothing there.]

Parse once; then query as many times as you like, in any order, until
you #tt("CLOSE") the file.

#sect[JSON]
#ix("JSON paths")

A JSON reply is a set of named values, which may themselves hold named
values, or lists. This one, from #pc("httpbin.org/json"), is a slide
show:

#cpanel("JSON", "{\"slideshow\": {
  \"author\": \"Yours Truly\",
  \"title\": \"Sample Slide Show\",
  \"slides\": [
    {\"title\": \"Wake up to WonderWidgets!\", ...},
    {\"title\": \"Overview\", ...}
  ], ...}}", accent: dim)

A #strong[path] names the way down from the top, a #tt("/") before each
step: #tt("/slideshow/title"). A step into a list is a number, counting
from 0: #tt("/slideshow/slides/1/title") is the second slide's title.

#basbox(read("../examples/json.bas"))

#fig("22", [Four values from a JSON reply.],
  vdg("screens/parse-json.bin", to: 7))

Line 60 builds each path from #tt("I"). #tt("STR$") puts a space in front
of a positive number, so #tt("MID$(...,2)") takes it off.

#colbreak()

#sect[XML]
#ix("XML paths", "XPath")

XML wraps values in named tags, and may hang #strong[attributes] on a
tag: #tt("<slideshow title=\"...\">"). The path is again the way down,
with #tt("@") in front of an attribute's name:

#basbox(read("../examples/xml.bas"))

#fig("23", [The same slide show, as XML.],
  vdg("screens/parse-xml.bin", to: 6))

Where several tags share a name, as #tt("slide") does here, the path finds
the first.

#sect[HTML]
#ix("HTML queries")

A web page is HTML. Its paths are tag names; #tt("h1") finds the page's
first main heading:

#basbox(read("../examples/html.bas"))

#fig("24", [A heading from a web page.],
  vdg("screens/parse-html.bin", to: 3))

#sect[What Comes Back]
#ix("ASCII folding", "Lower case, on screen")

#bl[A value is at most 255 characters — a BASIC string can't hold more.
A longer one is cut off.]
#bl[Line endings at the end of a value are removed.]
#bl[The FujiNet turns HTML entities such as #tt("&amp;") into the
characters they stand for, and folds accented letters to plain ones:
é comes back as e. Your Computer has no é to show.]
#bl[Most text on the network is in upper and lower case. On a 32-column
screen the lower case shows in inverse video, as in Figures 22–24; for
plain capitals, wrap the query in #tt("UCASE$()").]

#ybox(title: [FIRMWARE])[XML and HTML parsing, the folding to plain
ASCII, and the reason for a failed #tt("OPEN") need FujiNet firmware
newer than release 1.6.1. With older firmware JSON still works, and
values come back exactly as the server sent them.]

The test disk's WEATHER program (Chapter 12) puts all of this together:
it asks a weather service for today's forecast and picks out each number
with #tt("JSONQUERY$").

#v(4pt)
#gbar
]
