#import "lib.typ": *

#chapter(12, "When things go wrong", label: <trouble>)
#ix("troubleshooting")

Find what you see in the left-hand column; the right-hand column says what to try, most
likely first.

#ztable(columns: (38%, 1fr), breakable: true,
  [What you see], [What to try],
  [The Spectrum starts as usual, with no FujiNet screen and no CONFIG.],
  [Is the card's USB-C lead in and its supply switched on? Is switch 2 (OFF) off? Switch
    the Spectrum off and on: the card only takes over at power on.],
  [A screen of rubbish, or nothing, at power on.],
  [Switch everything off and take the card off. Check that it went on square and all the
    way, the right way up, and put it back.],
  [CONFIG stays at "Contacting FujiNet...".],
  [The FujiNet hasn't started. Give it ten seconds; check the USB-C supply. Is the small
    red light on?],
  [Your Wi-Fi network isn't in the list.],
  [The FujiNet uses 2.4 GHz Wi-Fi only. Choose #"<Type a network name>" for a network that
    hides its name.],
  ["WiFi not connected" at the bottom of CONFIG.],
  [The password may be wrong: press #key("C"), then #key("S") to choose the network
    again.],
  [A host won't open, or *FujiNet refused*.],
  [Check the server's name in the host slot, and that the FujiNet is on the network.],
  [A program from a tape shows stripes but never loads.],
  [Its loader listens through the EAR lead: check the lead is in the card's EAR socket and
    the Spectrum's EAR socket (not MIC).],
  ["It needs a different Spectrum."],
  [The program is a 128K snapshot and this is a 48K Spectrum.],
  [A *%* statement gets a flashing #cursor("?").],
  [On a +2A, +2B or +3, use 48 BASIC. Check the spelling, and that the *%* statements
    setting is on.],
  [*FujiNet not answering* from a *%* statement.],
  [The card can't reach the FujiNet: as for "Contacting FujiNet...".],
  [The NMI menu says "Not saved".],
  [Make a folder called zx at the top of the SD card, or choose another with *%snapdir*.],
  [The NMI button does nothing.],
  [A cartridge is running: it has the button to itself. In SpectraNet mode the button is
    SpectraNet's.],
  [*COPY* prints nothing, or rubbish.],
  [Choose *Epson 80* as the FujiNet's printer on its web page.],
  [A game won't take the joystick.],
  [Choose Kempston in the game's menu. Is the KEMP switch off and the joystick setting on?
    Is another Kempston interface plugged in behind the card?],
  [A +2A, +2B or +3 with a new ROM starts as usual.],
  [Turn on switch 1 (+3).],
  [Something plugged into the through-port misbehaves.],
  [Try it with switch 2 (OFF) on. If it then works, the two may be using the same port or
    the same memory; turn off the card's settings one at a time.],
)
