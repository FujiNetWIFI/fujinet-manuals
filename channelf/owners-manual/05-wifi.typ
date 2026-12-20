#import "lib.typ": *

#chapter("Joining Your Network", cols: 2, span: 1, label: <wifi>)[
The FujiNet joins your home's WiFi network once, and remembers it from then on. You will
need the network's name and its password.
#ix("WiFi")

#step(1, [Push the plunger down at NO NETWORK LINK.], [The FujiNet listens for the
  networks it can hear, which takes a few seconds, and lists them.],
  button: c-push, shot: S("wifi-scan"))

#step(2, [Choose your network.], [Move the arrow to its name and push the plunger. If your
  network keeps its name hidden, choose #say[OTHER (ENTER SSID)] at the end of the list and
  type the name first.],
  button: c-push, shot: S("wifi-keyboard"))

#step(3, [Type the password.], [Tilt the knob away or toward you to change rows; press
  button 1 or 2 to move left or right; push the plunger to type the letter under the red
  cursor. #say[CASE] switches between small letters and capitals, #say[SPC] types a space and
  #say[DEL], or button 3, rubs out the last letter. What you have typed shows on the second
  line.],
  shot: S("wifi-typed"))

#step(4, [Choose OK.], [The FujiNet tries the network. Any button or the hand-controller
  stops it.],
  button: c-push, shot: S("wifi-connecting"))

#step(5, [The host list appears.], [The FujiNet is on your network and has saved it. Next
  time, CONFIG goes straight to the host list.],
  shot: S("wifi-joined"))

#sect("Typing on the keyboard")
CONFIG shows the password as you type it, so type where no one is looking over your
shoulder. Small letters are drawn as short capitals: #say[FujiNet76] shows as a tall F, short
#say[uji], a tall N, short #say[et], then #say[76]. On this little screen a short #say[a] looks
just like a short #say[m], and a short #say[g] like a short #say[o]; count the letters if you
are not sure.
#ix("keyboard")

#lead[ESC] leaves the keyboard without saving anything.

#sect("If it says COULD NOT CONNECT")
The password or the name was wrong, or the network is out of reach. Press any button: CONFIG
goes back to #say[NO NETWORK LINK], and the plunger starts again from the list.
]
