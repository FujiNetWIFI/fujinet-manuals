#import "lib.typ": *

#opener(6, "The network by hand", label: <network>,
  desc: [A network device's five commands, from machine code],
  keys: ([OPEN 4Fh (*O*)], [STATUS 53h (*S*)], [READ 52h (*R*)], [WRITE 57h (*W*)],
    [CLOSE 43h (*C*)], [One *HALT* a loop]))

The streams of #chref(<streams>) are the card's ROM using a network device on your behalf. A
machine-code program can use one directly, with five commands whose letters are their codes:

#ztable(columns: (24%, 26%, 1fr), size: 8pt,
  [Command], [Parameters], [Does],
  [OPEN 4Fh, "O"], [mode, translation], [opens the N: name sent as the data, ending in 0],
  [STATUS 53h, "S"], [none], [answers 4 bytes: how many are waiting (2 bytes), 1 if still
    connected, and an error number],
  [READ 52h, "R"], [length (2 bytes)], [answers up to that many bytes],
  [WRITE 57h, "W"], [length (2 bytes)], [sends that many bytes, the data],
  [CLOSE 43h, "C"], [none], [closes it],
)
#ix("OPEN") #ix("STATUS") #ix("READ") #ix("WRITE") #ix("CLOSE")

The mode and translation are the numbers *%open* takes (#chref(<streams>)). The device is 71h
for N1:, up to 78h for N8:; a program that shares the Spectrum with the card's own *%*
statements should use N1: to N6: only, since the card keeps N7: and N8: for its files.

#sect("netcat")
This program joins the keyboard and the screen to a TCP server: what you type goes to the
server a key at a time, and what the server sends appears on the screen. BREAK ends it.

#listing("asm/netcat.asm")

After the OPEN, the program goes round one loop for ever. It waits for a frame with *HALT*,
so that the ROM's interrupt reads the keyboard; it looks for BREAK with the ROM's
BREAK-KEY routine at 1F54h; and if the ROM has seen a new key (bit 5 of FLAGS) it sends it
with *SEND*. Then it asks STATUS how many bytes are waiting, and if there are any, READs up to
255 and prints them, leaving out the line feeds. When STATUS says the connection has gone, or
BREAK is pressed, it CLOSEs and returns to BASIC. #figref(<netcat-asm>) shows it after one
line, the server answering in capitals.

#scr("asm-netcat", [netcat, in machine code], label: <netcat-asm>)

#sect("One HALT a loop")
#ix("HALT") #ix("interrupts")
The *HALT* at *LOOP* matters. While the window is in, the frame interrupt can't reach the
ROM's keyboard scan, and a program that talks to the card all the time keeps the window in a
good part of every frame. Without the *HALT*, the ROM misses keys now and then, and the
characters never reach the server. One *HALT* a time round the loop, with the window out and
interrupts on, gives the ROM its frame. (Appendix D, F2.)

#exercises(
  [Change *netcat* to send a whole line at once, when ENTER is pressed.],
  [STATUS's fourth byte is an error number. Print it when the connection goes.],
  [Why does *netcat* ask for at most 255 bytes, when the mailbox can take 1024?],
)
