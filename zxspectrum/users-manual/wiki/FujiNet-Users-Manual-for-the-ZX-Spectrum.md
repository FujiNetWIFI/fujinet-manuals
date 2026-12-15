# FujiNet ZX Spectrum Introduction: the User's Manual

*Preliminary edition, December 2026. The wiki edition of the PDF in `fujinet-manuals/zxspectrum/users-manual/`, made from the same sources by `make wiki`.*

> **This is a preliminary edition**
>
> The FujiNet card for the ZX Spectrum is at its first revision, Rev0, and none has been built yet. Its firmware has been written and tested, but on an emulated Spectrum, not on a real one. What this book says the card does is what that firmware does today. Where a part of it is still being settled, a note marked **Preliminary** says so.

## 1. The card and setting it up

This booklet has been written for two kinds of people. First, those who have a ZX Spectrum
and have never used a FujiNet, and who would like to know what it is before they plug
anything in. Second, those who have used a FujiNet on another computer and want to know
what is different about the Spectrum. If you are in the second group you may skim the
first three chapters; the rest is about what only the Spectrum's card does.

FujiNet is a small computer of its own that sits beside your Spectrum and joins it to the
world. It talks to your home's Wi-Fi network, it keeps a microSD card, and it can reach
servers on the internet that are full of Spectrum programs. To the Spectrum it looks like
a cartridge, a tape recorder, a printer and a joystick interface, all at once. You choose
what to load on a screen called **CONFIG**, and the Spectrum loads it in a moment instead of
five minutes.

The card plugs on to the edge connector at the back of the Spectrum, where the ZX Printer
or an Interface 1 would go, and it lies flat on the table behind the computer. Its other
end is an edge connector too, so anything you used to plug into the Spectrum can be
plugged into the back of the card instead.

![Figure 1: The FujiNet card. The black socket at the front slides on to the Spectrum's edge connector.](images/zxspectrum-users-manual-card-hero.png)  
*Figure 1: The FujiNet card. The black socket at the front slides on to the Spectrum's edge connector.*

### Which Spectrum?

The card works with every Spectrum Sinclair and Amstrad made: the 16K and 48K, the
Spectrum+, the 128, the grey +2, and the black +2A, +2B and +3. It also knows the Spanish
128 made by Investronica. The card finds out which machine it is on by itself when you
switch on; you don't have to tell it.

On a 16K Spectrum there is no room for CONFIG, so you use the FujiNet from BASIC instead,
with the **%** statements that Chapter 6 describes. Everything else in this book works
on every model.

> **Preliminary.** The card's case has so far been measured against the 48K and the Spectrum+ only. The 128, +2, +2A, +2B and +3 have their edge connectors in different cases, and the card's fit on them has not been tried.

### What you need

Apart from the card and your Spectrum with its own power supply and television, you will
need:

1. A USB-C power supply of the kind a phone uses, giving 5 volts, and its lead. The card
  takes no power from the Spectrum; it has its own.
2. One of the two leads that came with your Spectrum, about 75 cm long with a 3.5 mm jack
  plug at each end. It joins the card's EAR socket to the Spectrum's, and only a few
  programs need it (Chapter 4 says which).
3. A Wi-Fi network you can join, and its password.
4. If you like, a microSD card. The FujiNet can read and write programs on it; without one
  it uses servers on the internet.
5. If you like, a joystick of the Atari kind, with a 9-pin plug.

### Plugging it all together

> **WARNING.** Never plug the card on or pull it off while the Spectrum or the card has power. Take the plug out of the Spectrum's 9V DC socket and the lead out of the card's USB-C socket first.

Put the Spectrum on the table with its keyboard towards you. The card goes behind it, the
right way up (the side with the two round buttons on top), with its black socket facing
the Spectrum. Line the socket up with the edge connector, which you can see through the
slot in the back of the Spectrum's case, and push the card gently forward until it stops.
The socket has a small plastic key in it which fits the slot in the Spectrum's edge
connector, so it will only go on the right way. If it won't go, don't force it: check that
it is the right way up and square to the Spectrum.

![Figure 2: How it all plugs together, seen from above.](images/zxspectrum-users-manual-drawing-1.png)  
*Figure 2: How it all plugs together, seen from above.*

Now plug the leads in as Figure 2 shows:

1. The USB-C lead goes into the socket on the left-hand side of the card, and its power
  supply into the mains.
2. The EAR lead, if you are using it, goes from the card's EAR socket (beside the USB-C
  socket) to the Spectrum's EAR socket.
3. A joystick, if you have one, goes into the 9-pin plug on the left of the card.
4. The Spectrum's own leads, to the television and to its own power supply, go where they
  always did.

### Switching on

Always switch the card on first, by plugging in its USB-C lead. Its small light shows
white when the FujiNet has joined your Wi-Fi network (the first time, it can't have yet).
Then plug in the Spectrum's power. Instead of the usual "© 1982 Sinclair
Research Ltd" you will see FujiNet's own screen for a moment, and then CONFIG.

The very first time, CONFIG asks which Wi-Fi network to join; Chapter 2 shows how. After
that, it shows the list of *host slots* in Figure 3, and you are ready to
load a program.

![Figure 3: CONFIG at power on: the host slots](images/zxspectrum-users-manual-hosts.png)  
*Figure 3: CONFIG at power on: the host slots*

If you would rather have plain BASIC, press **BREAK** (**CAPS SHIFT** and **SPACE** together). With nothing
in the first drive slot, BREAK leaves CONFIG for BASIC, and the Spectrum is just as you
know it, with the FujiNet still there for the **%** statements.

### The parts of the card

Figure 4 shows the card from above, as it sits behind the Spectrum, and
Figure 5 its left-hand side. You will use the two round buttons and the little
window of switches; the four pin-holes are for mending its firmware, and you need never
touch them otherwise.

![Figure 4: The card from above, the Spectrum to the south (the bottom of the picture).](images/zxspectrum-users-manual-drawing-2.png)  
*Figure 4: The card from above, the Spectrum to the south (the bottom of the picture).*

1. Switches: +3, OFF and KEMP (Chapter 9)
2. NMI button: the FujiNet menu (Chapter 5)
3. RESET button: resets the Spectrum
4. Pin-hole: resets the card and the FujiNet
5. Pin-hole: the card's BOOTSEL
6. Pin-hole: the FujiNet's reset
7. Pin-hole: the FujiNet's BOOT
8. Status light: white on Wi-Fi, orange flickers when busy
9. Small red light: the card and the FujiNet are talking
10. Socket for the Spectrum's edge connector
11. Through-port: an edge connector, like the Spectrum's
12. microSD card slot, on the right-hand side

![Figure 5: The card's left-hand side.](images/zxspectrum-users-manual-drawing-3.png)  
*Figure 5: The card's left-hand side.*

13. Joystick plug (Chapter 8)
14. EAR socket, to the Spectrum's EAR
15. USB-C socket: power, and the FujiNet's own updates

The RESET button resets the Spectrum, as the reset button on a Spectrum+ or any later
model does; the 16K and 48K have none. The card keeps its place when you press it: a tape in the first
drive slot is wound back and loaded again from its start, and a cartridge starts again.
Switching the Spectrum off and on, on the other hand, always brings you back to CONFIG.

## 2. The keyboard and the network

### Keys in CONFIG

CONFIG uses the Spectrum's keyboard rather as a typewriter does. There are no keyword
modes and no `[K]` cursor: a letter key types that letter, small, and with **CAPS SHIFT**
held down a capital. **SYMBOL SHIFT** with a key types the red symbol on that key, so **SYMBOL SHIFT** with **P**
types a quotation mark and **SYMBOL SHIFT** with **Z** a colon. The keys that move about are the
ones with arrows on them:

| Press | For |
|---|---|
| **CAPS SHIFT** and **5** | LEFT |
| **CAPS SHIFT** and **6** | DOWN |
| **CAPS SHIFT** and **7** | UP |
| **CAPS SHIFT** and **8** | RIGHT |
| **CAPS SHIFT** and **0** | DELETE: rubs out the character before the cursor |
| **CAPS SHIFT** and **SPACE** | BREAK: back, or stop |
| **CAPS SHIFT** and **1** | EDIT: the same as BREAK |
| **ENTER** | ENTER: open, choose or finish |

The last lines of every CONFIG screen say which keys it takes, as in Figure 3:
"ENTER Browse" means that **ENTER** opens the host slot the bar is on, and "1-8 Slot" that
the number keys move the bar straight to that slot. CONFIG takes each key once and then
waits for you to let it go, so holding a key down does nothing more.

### Joining the network

The first time you switch on, the FujiNet hasn't been told which Wi-Fi network to use, so
CONFIG looks for the networks it can hear and lists them, with how strong each one is.
The number after each name is its signal strength: the smaller the number after the minus
sign, the stronger the signal.

![Figure 6: The networks the FujiNet can hear](images/zxspectrum-users-manual-wifi-scan.png)  
*Figure 6: The networks the FujiNet can hear*

Move the bar to your network with **CAPS SHIFT** and **6** or **7**, and press  If
your network doesn't show its name, choose <Type a network name> and type it. **R**
looks again, and **BREAK** goes on to the host slots without a network.

CONFIG then asks for the network's password, and shows a star for each character you type
(Figure 7). Type it carefully, capitals and all, and press

![Figure 7: Typing the network's password](images/zxspectrum-users-manual-wifi-password.png)  
*Figure 7: Typing the network's password*

The FujiNet tries the network and says so (Figure 8). When it has joined, its
light turns white and CONFIG goes on to the host slots. It remembers the network, so the
next time you switch on it joins by itself and CONFIG starts at the host slots.

![Figure 8: Joining the network](images/zxspectrum-users-manual-wifi-connect.png)  
*Figure 8: Joining the network*

### Changing the network

Press **C** at the host slots for the FujiNet's information page
(Figure 9): the network it is on, its name and address on that network, and the
version of its firmware and of CONFIG. From there **S** lists the networks again, to
choose another, and **R** joins the same one again. **K** goes to the card's
settings (Chapter 9), and any other key back to the host slots.

![Figure 9: The FujiNet's information page](images/zxspectrum-users-manual-info.png)  
*Figure 9: The FujiNet's information page*

The bottom line of every CONFIG screen shows the network the FujiNet is on and its
address there, or "WiFi not connected".

## 3. CONFIG: hosts, files and drive slots

CONFIG keeps two lists. The *host slots* are the places programs come from, and the *device
slots* (drive slots) are where you put the programs you have chosen, as you would put a
tape in a recorder. The first device slot is the one the Spectrum loads from when you
leave CONFIG; the other seven hold things for later.

### Host slots

A host is either the microSD card in the card's slot, which CONFIG calls **SD**, or a FujiNet
file server on the internet. There are several of these, run by people who look after
collections of programs for the FujiNet; the list in Figure 3 shows two of
them, fujinet.online and apps.irata.online. A host slot holds the server's name.

To put a host in a slot, press its number, or move the bar to it, and press **E**. CONFIG
asks for the host's name (Figure 10): type the server's name, or **SD** for the
microSD card, and press  **BREAK** leaves the slot as it was.

![Figure 10: Naming host slot 4](images/zxspectrum-users-manual-edit-host.png)  
*Figure 10: Naming host slot 4*

### Looking through a host

Move the bar to a host slot and press  CONFIG opens the host and lists what is at
its top level (Figure 11). A name ending in "/" is a folder: move the bar to it
and press **ENTER** to look inside. LEFT (**CAPS SHIFT** and **5**) goes back up a level. When a
folder holds more than one screen of names, "more >" at the bottom says so: **SYMBOL SHIFT** with
**T** (the key marked ">") shows the next screen, and **SYMBOL SHIFT** with **R** ("<") the one
before. **BREAK** goes back to the host slots.

![Figure 11: The top of the SD card](images/zxspectrum-users-manual-browse-root.png)  
*Figure 11: The top of the SD card*
![Figure 12: A folder of tapes](images/zxspectrum-users-manual-browse-tapes.png)  
*Figure 12: A folder of tapes*

The title bar shows which host and folder you are in, as "SD:/zx/tapes/".

### Filtering the list

In a big folder it helps to see only some of the names. Press **F** and CONFIG asks
"Only:" (Figure 13). Type a pattern: `**` stands for any number of characters and
`?` for any one, and capitals and small letters count as the same. `**.tap` shows only the
tapes, `m**` only the names starting with m. Press **ENTER**, and the title bar shows the
pattern (Figure 14).

![Figure 13: Typing a pattern](images/zxspectrum-users-manual-filter.png)  
*Figure 13: Typing a pattern*
![Figure 14: Only the tapes](images/zxspectrum-users-manual-filtered.png)  
*Figure 14: Only the tapes*

The pattern stays until you go back to the host slots. To see everything again sooner,
press **F**, rub the pattern out with DELETE, and press

### Putting a program in a slot

Move the bar to the program and press  CONFIG shows the file's name and size, and
the eight device slots, and asks which slot to put it in (Figure 15).

![Figure 15: Which slot?](images/zxspectrum-users-manual-slot-pick.png)  
*Figure 15: Which slot?*

Move the bar to a slot, or press its number, and press  The program goes into that
slot *read only*: the Spectrum can load it but not change it. Press **W** instead of
**ENTER** to put it in *read/write*, which a program that saves its own files needs. **E**
empties the slot, and **BREAK** goes back to the list without changing anything.

To load a program straight away, put it in slot 1.

### The device slots

From the host slots, RIGHT (**CAPS SHIFT** and **8**) shows the device slots on their own
(Figure 16). Each line shows "R/O" for read only or "R/W" for read/write, then
the file's name; the line under the list shows the whole name of the one the bar is on,
host and folder too. **E** empties the slot the bar is on and **X** empties them all;
**R** and **W** make it read only or read/write. LEFT goes back to the host slots.

![Figure 16: A tape in slot 1](images/zxspectrum-users-manual-devices-one.png)  
*Figure 16: A tape in slot 1*

### Loading

When slot 1 holds what you want, press **BREAK**, at the host slots or the device slots. CONFIG
shows "Booting Slot 1" while the card fetches the program from the FujiNet
(Figure 17), and a moment later the Spectrum starts again and runs it. The next
chapter says what happens for each kind of program.

![Figure 17: Fetching the program for slot 1](images/zxspectrum-users-manual-booting.png)  
*Figure 17: Fetching the program for slot 1*

If slot 1 is empty, **BREAK** gives you BASIC instead. If the card can't run what is in it,
CONFIG says why, with **FAIL** beside the slot (Figure 18 shows a 128K snapshot put in
a 48K Spectrum). Press any key to go back.

![Figure 18: A program for a different Spectrum](images/zxspectrum-users-manual-need128.png)  
*Figure 18: A program for a different Spectrum*

### Copying a file

CONFIG can copy a file from one host to another, from a server on to your microSD card,
say. Find the file, move the bar to it, and press **C**. CONFIG asks which host to copy
it to (Figure 19); choose one with  Then find the folder it should go in,
just as when looking through a host, and press **C** there. The line above the keys
reminds you which file you are copying (Figure 20). CONFIG copies it and goes
back to where you started. **BREAK** at either step gives up the copy.

![Figure 19: Copy to which host?](images/zxspectrum-users-manual-copy-host.png)  
*Figure 19: Copy to which host?*
![Figure 20: Choosing the folder](images/zxspectrum-users-manual-copy-dest.png)  
*Figure 20: Choosing the folder*

You can only copy on to a host you may write to, which usually means the SD card.

## 4. Loading programs

Spectrum programs are kept in three kinds of file, and the card can load all three. You can
usually tell which kind a file is by the last letters of its name.

| Kind | Names end | What it is |
|---|---|---|
| Cartridge | `.rom` | The 16K of an Interface 2 cartridge |
| Snapshot | `.sna`, `.z80` | The whole of a Spectrum's memory at one moment, ready to     carry on |
| Tape | `.tap`, `.tzx` | A cassette's recordings, block by block |

> **Preliminary.** How tapes and snapshots reach the card is being redesigned as the card's firmware goes into FujiNet's own. They load as this chapter says with today's firmware; the way they behave may change before the card is sold.

### Cartridges

A cartridge is the simplest. The card puts it where the Spectrum's own ROM was, exactly as
the Sinclair Interface 2 did, and the Spectrum starts it the moment it is reset. RESET starts
it again. While a cartridge runs, the card's NMI button belongs to the cartridge, as it would
on a real Interface 2, so there is no FujiNet menu: to leave it, switch the Spectrum off and
on, and CONFIG comes back.

### Snapshots

A snapshot is a picture of a running program: every byte of the Spectrum's memory, and
everything the Z80 processor was holding, at one moment. The card puts it all back and the
program carries on as if nothing had happened. Snapshots of 48K programs load on any
Spectrum with 48K or more; snapshots of 128K programs need a 128, +2, +2A, +2B or +3, and
CONFIG says so if you try one on a 48K (Figure 18).

The NMI button can make snapshots too, of whatever is running (Chapter 5).

### Tapes

A tape file holds the same blocks a cassette does. When slot 1 holds one, the card starts
the Spectrum and types **LOAD ""** and **ENTER** for you. On a 128, +2, +2A, +2B or +3 it chooses
the Tape Loader from the opening menu instead. The Spectrum's own LOAD then asks the card
for each block rather than listening to a cassette, and gets it at once: no stripes in the
border and no waiting. "Bytes:" and "Program:" show as usual.

Many programs, games especially, have loaders of their own that don't use the ROM's LOAD at
all: fast loaders, and loaders that were meant to stop copying. For these the card plays
the tape on its EAR socket, at the speed the cassette would have gone, and the Spectrum
listens through its own EAR socket as it would to a tape recorder. This is what the EAR
lead is for (see below). You will see the stripes in the border and hear the
loading noise, and it takes as long as the cassette did. You don't have to start or stop
anything: the card notices when the Spectrum is listening and plays, and pauses when it
stops.

If a program loads a part, plays for a while and then asks for the next part, it will find
the tape just where it left off. If you need the tape from the start again, the NMI menu's
"5 Rewind the tape" winds it back (Chapter 5), and RESET does the same and loads from
the start.

### The EAR lead

The EAR lead goes from the card's EAR socket to the Spectrum's EAR socket, not MIC. The
card's signal is at a fixed level made for the Spectrum's EAR input, so there is no volume
to set. If a program's own loader shows stripes but nothing loads, check that the lead is
in EAR at both ends and pushed fully home.

### Saving

SAVE goes to the Spectrum's MIC socket as it always did, so you can still save on to a
real cassette. To save on to the FujiNet instead, use the **%tapeout** statement first
(Chapter 6): then each SAVE writes its blocks into a tape file on the SD card or a
server, and LOAD can read them back from there.

## 5. The NMI button

The left-hand round button on top of the card is the NMI button. NMI stands for
*non-maskable interrupt*: a tap on the Z80's shoulder that no program can ignore. Whatever
the Spectrum is doing, a press of the button stops it where it is and puts the FujiNet's
menu on the screen (Figure 22).

![Figure 21: A program running](images/zxspectrum-users-manual-nmitest.png)  
*Figure 21: A program running*
![Figure 22: The same, after the NMI button](images/zxspectrum-users-manual-nmi-menu.png)  
*Figure 22: The same, after the NMI button*

The program is held exactly where it stopped, its picture and all; the menu has a screen of
its own. Press a number key:

| Key | Menu item | What it does |
|---|---|---|
| 1 | Return | Back to the program, which carries on as if nothing had happened. |
| 2 | Save snapshot | Saves the program, as it stands, as a snapshot file (below). |
| 3 | Reset to BASIC | Leaves the program and starts the Spectrum afresh in BASIC. |
| 4 | Reset to CONFIG | Leaves the program and starts CONFIG, as at power on. |
| 5 | Rewind the tape | Winds the tape in slot 1 back to its start, then returns. |
| 6 | CONFIG, then return | Runs CONFIG over the program; **BREAK** in CONFIG goes back to     it (below). |

### Saving a snapshot

Press **2** and the card writes the whole of the Spectrum's memory, and everything the
Z80 was holding, into a snapshot file. It shows where it put it (Figure 23); press
**1** to go back to the program. The first snapshot is called SNAP001.SNA, the next
SNAP002.SNA, and so on, in the folder **zx** on the SD card. Load one later by putting it in
slot 1, like any other snapshot.

![Figure 23: The snapshot saved](images/zxspectrum-users-manual-nmi-saved.png)  
*Figure 23: The snapshot saved*

The folder must be there: if your SD card has no folder called **zx**, the card says "Not
saved". Make one on a computer, or tell the card to use another folder with the
**%snapdir** statement (Chapter 6). On a 128, +2, +2A, +2B or +3 the snapshot holds all
128K, unless the program has locked the machine into 48K mode.

> **Preliminary.** Snapshots are among the things being redesigned (Chapter 4); how they are saved may change too.

### CONFIG, then return

Item **6** is for when you are in the middle of something and want to change a slot, put
another tape in or check the network, without losing your place. The card keeps the
program's memory to one side, runs CONFIG, and when you press **BREAK** puts everything back
and carries on. The hints at the bottom say "B Boot slot 1  BREAK Back" to remind you
(Figure 24): **B** leaves the program for good and loads slot 1 instead.

![Figure 24: CONFIG over a running program](images/zxspectrum-users-manual-nmi-config.png)  
*Figure 24: CONFIG over a running program*

This needs CONFIG, so it works on a Spectrum with 48K or more.

### When the button is not the FujiNet's

The button is for programs loaded through the card and for BASIC. A cartridge
(Chapter 4) has the button to itself, as on an Interface 2. In SpectraNet mode the
button is SpectraNet's: a press gives SpectraNet's own menu, and holding it down for two
seconds goes back to FujiNet's CONFIG (Chapter 9).

## 6. FujiNet from BASIC

Everything CONFIG does can also be done from BASIC, with a family of new statements that
all begin with **%**. They work the same in a program as typed on their own. On a 16K
Spectrum they are the only way to use the FujiNet, since CONFIG needs 48K: switch on and
the card says so, mounts slot 1 and loads it if there is anything there, or else waits for
**BREAK** and gives you BASIC (Figure 25).

![Figure 25: A 16K Spectrum at power on](images/zxspectrum-users-manual-start16k.png)  
*Figure 25: A 16K Spectrum at power on*

### Typing a % statement

At the start of a line the cursor is `[K]`, and a letter key would give a keyword.
So type the **%** first: **SYMBOL SHIFT** with **5**. The cursor changes to `[L]`, and you can
type the rest of the word letter by letter, then anything after it, then  For
instance

```
%hosts
```

is **SYMBOL SHIFT** and **5**, then **H**, **O**, **S**, **T**, **S** and

The statements belong to 48 BASIC. On a 128 or a grey +2 they work in 128 BASIC as well.
On a +2A, +2B or +3 choose 48 BASIC from the opening menu first (Figure 26):
+3 BASIC checks every line itself before the card can see it, and calls a **%** statement a
mistake.

![Figure 26: The +3's menu: choose 48 BASIC](images/zxspectrum-users-manual-menu-plus3.png)  
*Figure 26: The +3's menu: choose 48 BASIC*

### The FujiNet and its network

**%info** shows the FujiNet's settings: the Wi-Fi network it is on, its name and addresses,
and its firmware's version (Figure 27). **%wifi** says which network it is on and
whether it is connected, and **%wifi "name","password"** joins another. **%scan** lists the
networks the FujiNet can hear, with their signal strength (Figure 28).

![Figure 27: %info](images/zxspectrum-users-manual-pct-info.png)  
*Figure 27: %info*
![Figure 28: %scan](images/zxspectrum-users-manual-pct-scan.png)  
*Figure 28: %scan*

**%time** gives the date and time from the FujiNet's clock, which it sets from the internet,
and **%card** the card's settings as a number (Chapter 9). Figure 29 shows
**%time**, **%wifi** and **%card** one after the other.

![Figure 29: %time, %wifi and %card](images/zxspectrum-users-manual-pct-misc.png)  
*Figure 29: %time, %wifi and %card*

### Hosts, folders and slots

**%hosts** lists the eight host slots, and **%host 4,"fujinet.pl"** puts a server's name in
host slot 4 (Figure 30); use **"SD"** for the microSD card. **%cat** lists a folder:
**%cat 1,"/zx/tapes"** is the folder zx/tapes on host 1 (Figure 31), **%cat 2** the
top of host 2, and **%cat** on its own the top of host 1.

![Figure 30: %host, then %hosts](images/zxspectrum-users-manual-pct-host.png)  
*Figure 30: %host, then %hosts*
![Figure 31: %cat 1,"/zx/tapes"](images/zxspectrum-users-manual-pct-cat.png)  
*Figure 31: %cat 1,"/zx/tapes"*

**%mount 1,1,"/zx/tapes/taptest.tap"** puts that file from host 1 into device slot 1, read
only, and **%umount 1** empties slot 1 again. **%devices** lists the device slots
(Figure 32): each line gives the slot, then the host slot it came from and R
for read only or W for read/write, then the file's name.

![Figure 32: %devices, with two slots filled](images/zxspectrum-users-manual-pct-devices.png)  
*Figure 32: %devices, with two slots filled*

### Loading and leaving

**%boot** loads what is in slot 1 straight away, just as **BREAK** in CONFIG does; **%boot 3**
loads slot 3 instead. **%config** starts CONFIG, as if you had switched off and on.

**%tapein** makes the tape in slot 1 the one LOAD, VERIFY and MERGE read from, wound to its
start; **%tapein 2** uses slot 2's. Then **LOAD ""** loads from it at once, as in
Figure 33. This is how to load the second tape of a program that comes on two.

![Figure 33: %tapein, then LOAD ""](images/zxspectrum-users-manual-pct-tapein.png)  
*Figure 33: %tapein, then LOAD ""*

**%tapeout "N:SD:///zx/mine.tap"** sends every SAVE after it into that tape file, on the SD
card, until **%tapeout** on its own closes it. **%snapdir "N:SD:///zx/snaps/"** chooses the
folder the NMI button's snapshots go in.

### Names on the network

Statements that read or write a file by itself (**%tapeout**, **%snapdir**, **%aload** and
**%asave**) take the file's full FujiNet name. It starts with **N:**, then how to reach it,
then where it is:

| Name | Means |
|---|---|
| `N:SD:///zx/mine.tap` | the file zx/mine.tap on the microSD card (note the three     strokes) |
| `N:TNFS://fujinet.online/zx/x.tap` | a file on a FujiNet server |
| `N:HTTP://example.com/a.scr` | a file on a web server, to read |

### When something goes wrong

The **%** statements report trouble as BASIC does, at the bottom of the screen, with the line
and statement after a comma:

| Report | Means |
|---|---|
| FujiNet not answering | The card can't reach the FujiNet: is its USB-C lead in? |
| FujiNet refused | The FujiNet couldn't do it: an empty host slot, a name it can't     find, a server that won't answer |
| No boot image | **%boot** found nothing in that slot the card could load |
| The card cannot boot it | The file isn't a program the card can load, or it needs     another Spectrum |
| Not a tape | **%tapein** was given a slot with no tape in it |
| B Integer out of range | A slot or host number not between 1 and 8 |

Figure 34 shows one. A word after **%** that isn't one of these statements is
caught as you type, like any other typing mistake: the line stays at the bottom of the
screen with a flashing `[?]` where the mistake is.

![Figure 34: **%boot 4** with slot 4 empty](images/zxspectrum-users-manual-pct-error.png)  
*Figure 34: **%boot 4** with slot 4 empty*

### All the statements

The Programmer's Manual explains the last three, which are for programs.

| Statement | Does |
|---|---|
| %info | Shows the FujiNet's settings |
| %wifi | Shows the network |
| %wifi "name","password" | Joins a network |
| %scan | Lists the networks the FujiNet hears |
| %time | Shows the date and time |
| %hosts | Lists the host slots |
| %host n,"name" | Fills host slot n |
| %cat [h[,"folder"]] | Lists a folder on host h (1) |
| %devices | Lists the device slots |
| %mount d,h,"file" | Puts a file from host h in device slot d, read only |
| %umount d | Empties device slot d |
| %boot [d] | Loads device slot d (1) |
| %config | Starts CONFIG |
| %card [n] | Shows, or sets, the card's settings |
| %tapein [d] | LOAD reads the tape in slot d (1) |
| %tapeout ["file"] | SAVE writes into a tape file; on its own, stops |
| %snapdir "folder" | Where NMI snapshots go |
| %lprint | LPRINT and LLIST print text on the FujiNet (Chapter 7) |
| %aload "file" CODE a | Loads a file into memory from address a |
| %asave "file" CODE a,n | Saves n bytes from address a into a file |
| %open #s,"url"   %close #s | Joins stream s to the network |

## 7. Printing

The FujiNet has a printer of its own. It isn't a machine with paper in it: it makes a page
of print in a file, a PDF, which you collect from the FujiNet's web page and print on any
printer you like, or keep. The card gives the Spectrum two ways to use it.

### As a ZX Printer

In 48 BASIC, **LPRINT**, **LLIST** and **COPY** send their dots to the Sinclair ZX Printer, and
so do programs that printed on one. The card answers in the ZX Printer's place, takes the
dots line by line, and passes them on to the FujiNet's printer as printer graphics. So the
page comes out as the ZX Printer would have printed it, dots and all, but black on white
paper instead of silver.

For this the FujiNet's printer must be one that understands Epson printer graphics. Open
the FujiNet's web page (Chapter 10), and under the printer choose **Epson 80**. Then
try it: put something on the screen and press **Z** (**COPY**) and
Figure 35 was on the screen, and Figure 36 is what came out.

![Figure 35: Something to print](images/zxspectrum-users-manual-print-screen.png)  
*Figure 35: Something to print*
![Figure 36: The same, printed by **COPY**, as the FujiNet's PDF shows it](images/zxspectrum-users-manual-print-copy.png)  
*Figure 36: The same, printed by **COPY**, as the FujiNet's PDF shows it*

The card's ZX Printer can be turned off in its settings (Chapter 9), if you have a
real ZX Printer plugged into the card's through-port and would rather use that.

### As a text printer

The ZX Printer prints pictures of letters, slowly. For listings and text, type

```
%lprint
```

and from then on **LPRINT** and **LLIST** send the characters themselves to the FujiNet's
printer instead, with each keyword spelt out, as a printer for words would want them. Any
of the FujiNet's printers will do then, not only an Epson. **COPY** still goes to the ZX
Printer, since it is a picture. **NEW** puts **LPRINT** and **LLIST** back to the ZX Printer.

### On a 128, +2, +2A, +2B or +3

In 128 BASIC and +3 BASIC, **LPRINT**, **LLIST** and **COPY** print through the machine's own
printer socket (the RS232 socket on a 128 and grey +2, the parallel one on a +2A, +2B or
+3), not the ZX Printer. To print on the FujiNet from one of these, use 48 BASIC.

## 8. The joystick

The 9-pin plug on the left-hand side of the card takes a joystick of the Atari kind, with
one fire button: the kind most Spectrum joysticks were. The card makes it a **Kempston**
joystick, the kind more Spectrum games knew than any other. In a game's menu choose
"Kempston" and play.

From BASIC, the joystick is read with **IN 31**. Each direction and the fire button is one
bit of the answer, which is 0 when nothing is pressed:

| Adds | When you push |
|---|---|
| 1 | right |
| 2 | left |
| 4 | down |
| 8 | up |
| 16 | fire |

So this program shows the joystick's number as you move it:

```
10 PRINT AT 0,0;IN 31;"  "
20 GO TO 10
```

![Figure 37: The joystick plug, as you look at the card's side](images/zxspectrum-users-manual-drawing-4.png)  
*Figure 37: The joystick plug, as you look at the card's side*

| Pin | Is | Pin | Is |
|---|---|---|---|
| 1 | up | 6 | fire |
| 2 | down | 7 | +5 volts, for joysticks that need it |
| 3 | left | 8 | 0 volts |
| 4 | right | 5, 9 | not used |

If another interface plugged into the card's through-port gives you a Kempston joystick of
its own, two of them would answer at once. Turn the card's off, with its KEMP switch or in its settings
(Chapter 9).

## 9. The card's settings, its switches, and SpectraNet

### Settings

The card does four things that you can turn off, if another interface does them instead or
you would rather it didn't. Press **K** at CONFIG's host slots, or on its information
page, for the card's settings (Figure 38).

![Figure 38: The card's settings](images/zxspectrum-users-manual-card.png)  
*Figure 38: The card's settings*

| Setting | When it is on |
|---|---|
| % statements | The **%** statements work in BASIC (Chapter 6). |
| ZX Printer port | The card answers as a ZX Printer (Chapter 7). |
| Kempston joystick | The card's joystick plug is a Kempston joystick (Chapter 8). |
| SpectraNet | At the next power on, the card becomes a SpectraNet (below). |

Move the bar with UP and DOWN (**CAPS SHIFT** and **7** or **6**) and press **ENTER** to turn a
setting on or off; **BREAK** goes back. The card keeps its settings while it is switched off.
They start with all but SpectraNet on. A setting shown as "Forced off" is held off by one of
the card's switches, below; CONFIG can't turn it on.

From BASIC, **%card** shows the settings as a number, adding 1 for the **%** statements, 2 for
the ZX Printer, 4 for the joystick and 8 for SpectraNet, and **%card 5** (say) sets them: here
the **%** statements and the joystick on, the rest off.

### The switches

The little window on top of the card shows three slide switches, numbered on the card. Set
them with the Spectrum switched off.

| Switch | Marked | When it is on |
|---|---|---|
| 1 | +3 | The card takes over the second ROM of a +2A, +2B or +3 even if it doesn't know     the machine's ROM. Leave it off unless your +2A, +2B or +3 has a ROM other than     Amstrad's own and the card won't start on it. |
| 2 | OFF | The card leaves the Spectrum entirely alone, as if it weren't there. The     through-port still works, so whatever is plugged in behind the card works too. |
| 3 | KEMP | The card's Kempston joystick is off (its setting shows "Forced off"). |

### SpectraNet

SpectraNet is an Ethernet interface for the Spectrum, designed by Dylan Smith, with a large
family of programs of its own. The card can be a SpectraNet: it runs SpectraNet's own
firmware and answers the Spectrum exactly as SpectraNet's hardware would, but reaches the
network through the FujiNet instead of through a cable. Programs written for SpectraNet then
work, and SpectraNet's own **%** statements with them.

Turn the SpectraNet setting on, and switch the Spectrum off and on. Instead of CONFIG,
SpectraNet starts, shows the address the FujiNet has on your network, and leaves you in
BASIC (Figure 39).

![Figure 39: SpectraNet starting on the card](images/zxspectrum-users-manual-sn-boot.png)  
*Figure 39: SpectraNet starting on the card*

From there, SpectraNet's statements reach SpectraNet's kind of file server, TNFS, which is
the kind FujiNet servers are too. **%mount 0,"tnfs://fujinet.online/"** makes a server
SpectraNet's drive 0, **%cat** lists it, and **%tapein "name.tap"** puts a tape from it where
**LOAD ""** finds it. Figure 40 shows **%cat** on a small server. SpectraNet's own
documentation tells the rest.

![Figure 40: SpectraNet's %cat of a TNFS server](images/zxspectrum-users-manual-sn-cat.png)  
*Figure 40: SpectraNet's %cat of a TNFS server*

While the card is a SpectraNet, FujiNet's CONFIG and FujiNet's own **%** statements aren't
there, and the NMI button is SpectraNet's. To get back to FujiNet, hold the NMI button down
for two seconds: CONFIG starts, and the card stays a FujiNet until the Spectrum is switched
off. To stay with FujiNet for good, turn the SpectraNet setting off in CONFIG.

> **Preliminary.** SpectraNet sends each piece of a file as one message, and the card can pass on only about 360 bytes in one. Saving files on a server from SpectraNet may fail for now; loading is not affected.

## 10. The SD card, the web page and updates

### The microSD card

The slot on the right-hand side of the card takes a microSD card. Put it in or take it out
with the card switched off. The FujiNet reads cards formatted the usual way for cameras and computers (FAT32), so
you can copy programs on to it with any computer.

Make a folder called **zx** at the top of the card. Nothing has to go in it, but the NMI
button saves its snapshots there (Chapter 5), and it is a tidy place for your Spectrum
programs. CONFIG shows the card as host **SD**.

### The FujiNet's web page

The FujiNet has a web page of its own, for the things that are easier with a mouse than
from a Spectrum. On a computer, tablet or phone on the same network, type the FujiNet's
address into a web browser: the address CONFIG shows on its bottom line, or **%info** gives.
On the web page you can choose the printer (Chapter 7), collect what it has
printed, and change the network and the FujiNet's other settings.

### Updates

The FujiNet's firmware is updated from a computer, with the FujiNet flasher program that
the FujiNet website offers, through a USB-C lead from the computer to the card's USB-C
socket. One update covers both halves of the card: the FujiNet's own firmware carries the
card's, and the first time the FujiNet starts after an update it brings the card up to date
by itself. That takes a few seconds more than an ordinary start; leave it be.

The four pin-holes on top of the card are for when an update has gone wrong, and the
FujiNet's own instructions will say which to press with a straightened paper clip. You need
never use them otherwise.

## 11. What's inside the case?

Figure 41 shows the card with its case taken off, as it sits behind the Spectrum.
Each part is labelled with what it does.

![Figure 41: The card without its case](images/zxspectrum-users-manual-drawing-5.png)  
*Figure 41: The card without its case*

1. **The card's processor**, an RP2354B. It watches every step the Spectrum's Z80 takes,     and when the Z80 reads from the bottom 16K of memory, where the Spectrum's ROM is, it can     answer instead: with FujiNet's own ROM, with CONFIG's loader, or with a cartridge.
2. **The FujiNet**, an ESP32-S3 with its aerial at the edge. It does the Wi-Fi, the     microSD card, the servers and the printer, and passes the Spectrum's requests on.
3. **Buffers**, three 74LVC245s. The Spectrum works at 5 volts and the card at 3.3; these     pass the address and data lines between them safely.
4. **Receivers** for the Z80's control lines, which tidy each signal before the processor     sees it.
5. **A shift register**, which reads the joystick, the NMI button and the switches.
6. **The USB chip**, which joins the USB-C socket to the FujiNet for updates.
7. **The power supply**: two regulators making 3.3 volts from the USB-C socket's 5.
8. **A test socket**, where an engineer can watch the card at work.
9. **The socket** for the Spectrum's edge connector, underneath the card.
10. **The through-port**, carrying every line on to whatever is plugged in behind.
11. **The crystal**, the card's clock.
12. **The switches** (Chapter 9).

The card's processor and the FujiNet talk to each other all the time, over a USB connection
of their own inside the card, and the small red light shows that they are. When the Spectrum asks the card for something only the
FujiNet can do (a folder's names, a block of tape, a page of print), the card sends the
request to the FujiNet, and holds the Spectrum's attention with a waiting loop in its own
ROM until the answer comes back.

## 12. When things go wrong

Find what you see in the left-hand column; the right-hand column says what to try, most
likely first.

| What you see | What to try |
|---|---|
| The Spectrum starts as usual, with no FujiNet screen and no CONFIG. | Is the card's USB-C lead in and its supply switched on? Is switch 2 (OFF) off? Switch     the Spectrum off and on: the card only takes over at power on. |
| A screen of rubbish, or nothing, at power on. | Switch everything off and take the card off. Check that it went on square and all the     way, the right way up, and put it back. |
| CONFIG stays at "Contacting FujiNet...". | The FujiNet hasn't started. Give it ten seconds; check the USB-C supply. Is the small     red light on? |
| Your Wi-Fi network isn't in the list. | The FujiNet uses 2.4 GHz Wi-Fi only. Choose <Type a network name> for a network that     hides its name. |
| "WiFi not connected" at the bottom of CONFIG. | The password may be wrong: press **C**, then **S** to choose the network     again. |
| A host won't open, or **FujiNet refused**. | Check the server's name in the host slot, and that the FujiNet is on the network. |
| A program from a tape shows stripes but never loads. | Its loader listens through the EAR lead: check the lead is in the card's EAR socket and     the Spectrum's EAR socket (not MIC). |
| "It needs a different Spectrum." | The program is a 128K snapshot and this is a 48K Spectrum. |
| A **%** statement gets a flashing `[?]`. | On a +2A, +2B or +3, use 48 BASIC. Check the spelling, and that the **%** statements     setting is on. |
| **FujiNet not answering** from a **%** statement. | The card can't reach the FujiNet: as for "Contacting FujiNet...". |
| The NMI menu says "Not saved". | Make a folder called zx at the top of the SD card, or choose another with **%snapdir**. |
| The NMI button does nothing. | A cartridge is running: it has the button to itself. In SpectraNet mode the button is     SpectraNet's. |
| **COPY** prints nothing, or rubbish. | Choose **Epson 80** as the FujiNet's printer on its web page. |
| A game won't take the joystick. | Choose Kempston in the game's menu. Is the KEMP switch off and the joystick setting on?     Is another Kempston interface plugged in behind the card? |
| A +2A, +2B or +3 with a new ROM starts as usual. | Turn on switch 1 (+3). |
| Something plugged into the through-port misbehaves. | Try it with switch 2 (OFF) on. If it then works, the two may be using the same port or     the same memory; turn off the card's settings one at a time. |

## The card in figures

### Specifications

| Part | Rev0 |
|---|---|
| Processor | Raspberry Pi RP2354B, with 2 MB of flash, for the bus |
| FujiNet | Espressif ESP32-S3-WROOM-1, 16 MB of flash and 8 MB of PSRAM; Wi-Fi     802.11 b/g/n, 2.4 GHz |
| Storage | microSD card slot |
| Power | USB-C, 5 volts; nothing from the Spectrum |
| Sockets | ZX Spectrum edge connector (underneath); through-port edge connector (at the     back); USB-C; EAR, 3.5 mm; joystick, 9-pin, Atari kind |
| Controls | NMI and RESET buttons; switches +3, OFF and KEMP; four pin-holes |
| Lights | status (white: on the network; orange flicker: busy), and red (the card and the     FujiNet are talking) |
| Spectrum ports | Kempston joystick 31 (1Fh); ZX Printer 251 (FBh); the card's own     283Bh-2C3Bh (the Programmer's Manual) |
| Size | card 110 by 108 mm with its through-port; case 115 by 101 by 21 mm |

### The edge connector

The card's socket and its through-port carry the Spectrum's edge connector line for line.
This table is as you look down on the card with the Spectrum in front of it: position 1 is at
the left, and the upper row is the side of the Spectrum's circuit board with the chips on it.
Position 5 is the slot for the key. Where a line differs between models, the table says so.

| Pos | Upper | Lower | Pos | Upper | Lower |
|---|---|---|---|---|---|
| 1 | A15 | A14 | 15 | /HALT | VIDEO (48K); /ROM2OE (+2A, +3) |
| 2 | A13 | A12 | 16 | /MREQ | /Y; /DRD (+3) |
| 3 | D7 | +5V | 17 | /IORQ | V; /DWR (+3) |
| 4 | /ROM1OE (+2A, +3) | +9V | 18 | /RD | U; /MTR (+3) |
| 5 | key | key | 19 | /WR | /BUSRQ |
| 6 | D0 | 0V | 20 | -5V | /RESET |
| 7 | D1 | 0V | 21 | /WAIT | A7 |
| 8 | D2 | CLK | 22 | +12V | A6 |
| 9 | D6 | A0 | 23 | 12V AC (+3: -12V) | A5 |
| 10 | D5 | A1 | 24 | /M1 | A4 |
| 11 | D3 | A2 | 25 | /RFSH | /ROMCS |
| 12 | D4 | A3 | 26 | A8 | /BUSACK |
| 13 | /INT | IORQGE | 27 | A10 | A9 |
| 14 | /NMI | 0V | 28 | RESET (+2A, +3) | A11 |

On the through-port every line is the Spectrum's own but one: A15 is high whenever the
Spectrum's A15 is, and also while the card is answering in place of the ROM, so that a
device plugged in behind sees those reads as reads of upper memory and keeps out of them.
