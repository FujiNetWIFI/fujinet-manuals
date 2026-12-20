# FujiNet Owner's Manual for the Fairchild Channel F

*Preliminary edition, December 2026. The wiki edition of the PDF in `fujinet-manuals/channelf/owners-manual/`, made from the same sources by `make wiki`.*

![cart-rear.png](images/channelf-owners-manual-cart-rear.png)

- USB-C socket
- microSD card slot
- RESET
- Cartridge light
- Status light
- BOOTSEL
- BOOT
- EN
- Spring-loaded door over the contacts
## Getting Acquainted with the Components

You have added a network to the first video game system that ever took a cartridge with a computer program in it. The FujiNet cartridge goes into the Channel F just as a Videocart does, and the console treats it like one. Yet it can bring the console a program from your own memory card or from a server on the far side of the world, and it can keep that program talking to the network while you play.

Inside the cartridge are two small computers. One answers the console on the Videocart contacts, as fast as the console's F8 asks. The other is the FujiNet itself: it joins your WiFi network, reads the memory card and fetches programs.

Start by getting to know the parts that are called out in the drawing.

**USB-C socket.** Power from any USB charger, so the FujiNet can stay on while the console is off. It is also how new firmware reaches the FujiNet. The cartridge does not need it to play: the console powers it through the contacts.

**microSD card slot.** Your own files, which CONFIG calls the host **SD**. Push the card in until it clicks; push again to release it.

**RESET.** Restarts both of the cartridge's computers.

**Status light.** White when the FujiNet is on your network; it flickers orange while the FujiNet and the console are talking.

**Cartridge light.** Lit while the cartridge's own computer is running.

**BOOTSEL, BOOT and EN.** Three pinholes, for loading new firmware. A straightened paper clip finds the switch under each one. You will not need them to play.

**The door.** Like every Videocart's, it covers the contacts and swings open as the cartridge goes in.

> **Preliminary.** No FujiNet-ChannelF cartridge has been built yet. The drawing is of the printed shell designed for Revision 0, and everything this book shows was seen on the cartridge's own firmware running in emulation. Details may change before the cartridge is made.

## Putting the Cartridge in the Console

The FujiNet cartridge needs nothing from your television or the console's wiring. If your Channel F already plays Videocarts, it is ready.

**First,** turn the console's power off. Never put the cartridge in, or take it out, while the console is on.

**Second,** hold the cartridge with its label up and its door toward the console, as you would any Videocart, and push it gently into the cartridge slot until it locks. The door swings open as it goes in.

**Third,** turn the console on. The cartridge takes its power from the console, so there is nothing else to plug in.

**To take it out,** turn the console off, press the console's **"Press To Eject"** bar, and slide the cartridge out, again very gently.

![The cartridge from its door end. The contacts are under the door, on the cartridge's underside, as on every Videocart.](images/channelf-owners-manual-cart-front.png)  
*The cartridge from its door end. The contacts are under the door, on the cartridge's underside, as on every Videocart.*

### Power from USB

The FujiNet can also take power from any USB charger, through the USB-C socket at the back of the cartridge. Then it stays on, and on your network, while the console is off, and it is ready the moment the console is turned on. Nothing has to be plugged in to play.

A cartridge on USB power cannot feed power back into a console that is turned off: its contacts go quiet when the console's own power is not there.

## Cautions

> **Caution:** Turn the console off before you put the cartridge in or take it out, as you would for any Videocart.

> **Caution:** Do not open the cartridge or touch the contacts under its door.

> **Caution:** Keep the cartridge away from heat and damp, and do not drop it: the electronics inside are fragile.

> **Caution:** Push the microSD card in until it clicks, and push it again to let it out. Do not pull a card out while the FujiNet is reading it.

## Which Consoles?

The cartridge is made for Fairchild's Channel F, the 1976 original and the 1979 Channel F System II, which take the same Videocarts. The consoles sold in Europe under other names are built from the same design and take the same cartridges.

> **Preliminary.** None of these consoles has yet had a FujiNet cartridge in it. Everything in this book was seen with the cartridge's firmware on an emulated Channel F.

## Turning It On: CONFIG

Every time the console is turned on with the FujiNet cartridge in it, the cartridge gives the console a program of its own, called CONFIG. CONFIG is where you join your network, choose a host, find a program and load it. It needs no Videocart and no setting up.

1. **Turn on the TV and the console.** Tune the TV as you would for any Videocart. CONFIG's screen appears within a few seconds; you do not need to press RESET.

![hosts.svg](images/channelf-owners-manual-hosts.png)

2. **If you see NO NETWORK LINK,** the FujiNet has not yet joined a WiFi network. Turn to *Joining Your Network* to join one; it is needed only once. Button 3, HOLD, skips it: the memory card still works without a network. (Button 3, HOLD.)

![wifi-nolink.svg](images/channelf-owners-manual-wifi-nolink.png)

3. **If you see FUJINET HOSTS,** the FujiNet is on your network and ready. Turn to *Hosts and Folders*.

### What the colors mean

CONFIG draws its titles in green, the list in green or blue, and the line at the foot of the screen, which says what the buttons do, in blue. Red means something wants your attention: the arrow, a warning, or an error.

### If the screen says NO FUJINET CART

CONFIG could not find the cartridge's mailbox. Turn the console off, take the cartridge out and put it in again firmly, and turn the console on.

### If the screen says ERR

CONFIG stopped because the FujiNet refused something or did not answer. Note the numbers after **ERR**, turn the console off and on, and see *Troubleshooting the System*.

## The Buttons and the Hand-Controller in CONFIG

CONFIG is worked with the console's four Selector Control buttons and the right-hand Hand-Controller, much as the built-in games are. The strip above shows what each button does in CONFIG.

**Button 1, TIME,** turns back a page of a list. On the keyboard it moves the cursor left.

**Button 2, MODE,** turns to the next page. On the keyboard it moves the cursor right.

**Button 3, HOLD,** goes back: up a folder, from a folder to the host list, or out of a screen. On the host list it renames the host under the arrow, and on the keyboard it rubs out the last letter.

**Button 4, START,** chooses the line under the arrow, the same as pushing the plunger.

**RESET** starts CONFIG again from the top.

### A word about the screen's own labels

The line at the foot of CONFIG's screens names button 3 **MODE**, as in **FIRE:OPEN MODE:UP**. Whenever the screen says **MODE**, press button 3, the one marked HOLD. (The emulator CONFIG was written on names the buttons that way; a real console's panel does not.) **FIRE** is the plunger.

### The Hand-Controller

Only the right-hand controller works in CONFIG. Hold it upright, the knob on top.

**Forward and backward.** Tilting the knob away from you moves the arrow up a line; toward you, down a line.
**Push the plunger down** to choose: open a host or a folder, load a file, pick a letter.
**Twist the knob to the left** in a folder to see the FujiNet's own information (*The FujiNet's Own Information*).
**Twist the knob to the right** on a file to copy it to another host (*Copying a File*).

Pulling the plunger up, and tilting the knob left or right, do nothing in CONFIG. Each press, tilt or twist counts once; hold it and nothing repeats.

## Joining Your Network

The FujiNet joins your home's WiFi network once, and remembers it from then on. You will need the network's name and its password.

1. **Push the plunger down at NO NETWORK LINK.** The FujiNet listens for the networks it can hear, which takes a few seconds, and lists them. (Push the plunger down.)

![wifi-scan.svg](images/channelf-owners-manual-wifi-scan.png)

2. **Choose your network.** Move the arrow to its name and push the plunger. If your network keeps its name hidden, choose **OTHER (ENTER SSID)** at the end of the list and type the name first. (Push the plunger down.)

![wifi-keyboard.svg](images/channelf-owners-manual-wifi-keyboard.png)

3. **Type the password.** Tilt the knob away or toward you to change rows; press button 1 or 2 to move left or right; push the plunger to type the letter under the red cursor. **CASE** switches between small letters and capitals, **SPC** types a space and **DEL**, or button 3, rubs out the last letter. What you have typed shows on the second line.

![wifi-typed.svg](images/channelf-owners-manual-wifi-typed.png)

4. **Choose OK.** The FujiNet tries the network. Any button or the hand-controller stops it. (Push the plunger down.)

![wifi-connecting.svg](images/channelf-owners-manual-wifi-connecting.png)

5. **The host list appears.** The FujiNet is on your network and has saved it. Next time, CONFIG goes straight to the host list.

![wifi-joined.svg](images/channelf-owners-manual-wifi-joined.png)

### Typing on the keyboard

CONFIG shows the password as you type it, so type where no one is looking over your shoulder. Small letters are drawn as short capitals: **FujiNet76** shows as a tall F, short **uji**, a tall N, short **et**, then **76**. On this little screen a short **a** looks just like a short **m**, and a short **g** like a short **o**; count the letters if you are not sure.

**ESC** leaves the keyboard without saving anything.

### If it says COULD NOT CONNECT

The password or the name was wrong, or the network is out of reach. Press any button: CONFIG goes back to **NO NETWORK LINK**, and the plunger starts again from the list.

## Hosts and Folders

A *host* is a place the FujiNet keeps programs: the memory card in the cartridge, or a server on the network. CONFIG keeps eight of them, one to a line, and shows them first, under **FUJINET HOSTS**. The FujiNet arrives with a few public servers in the list; **apps.irata.online** is the one that keeps the Channel F's programs.

Each line of a list is chosen the same way: move the red arrow to it with the hand-controller, then push the plunger down. Here is how to find the FujiNet's own games on **apps.irata.online**.

1. **Look at the host list.** It is the first thing CONFIG shows once the FujiNet is on your network. **SD** is the cartridge's memory card.

![hosts.svg](images/channelf-owners-manual-hosts.png)

2. **Move the arrow to apps.irata.online and push the plunger down.** Tilt the knob toward you to move the arrow down a line, away from you to move it up. The FujiNet connects to the server and lists its top folder. A name ending in **/** is a folder. (Push the plunger down.)

![root.svg](images/channelf-owners-manual-root.png)

3. **Press 2 for the next page.** A list shows seven lines at a time. Button 2, marked MODE, turns to the next page; button 1, TIME, turns back. Keep going until **Channel F/** is on the screen, and move the arrow to it. (Button 2, MODE.)

![root-chf.svg](images/channelf-owners-manual-root-chf.png)

4. **Push the plunger down to open the folder.** This one holds the Videocarts, and a folder of FujiNet programs. The line at the top always shows where you are. (Push the plunger down.)

![chf-folder.svg](images/channelf-owners-manual-chf-folder.png)

5. **Open FUJINET/.** The network games made for this cartridge. Chapter by chapter, the rest of this book shows each one. (Push the plunger down.)

![fujinet-folder.svg](images/channelf-owners-manual-fujinet-folder.png)

### Going back

Button 3, marked HOLD, goes back up one folder, and from the top folder back to the host list. CONFIG's own line at the foot of the screen calls this button **MODE**; on the console it is number 3, the one marked HOLD (see *The Buttons and the Hand-Controller in CONFIG*).

### Long names

A line has room for 22 letters. A longer name is cut short: its last letter becomes **~** for a file or **/** for a folder, and the whole name is still used when you open it.

## Loading a Program

Any file you can see in CONFIG can be loaded into the console, as if it were a Videocart you had just put in. The FujiNet copies it into the cartridge, and the console starts it.

1. **Move the arrow to the file.** Here it is Battleship, in **Channel F/FUJINET/** on **apps.irata.online** (*Hosts and Folders*).

![fujinet-folder.svg](images/channelf-owners-manual-fujinet-folder.png)

2. **Push the plunger down.** CONFIG shows the file's name and a bar that fills as the program arrives. When it is full, the line at the foot says **DO NOT POWER OFF**: the cartridge is changing over to the new program. (Push the plunger down.)

![booting.svg](images/channelf-owners-manual-booting.png)

3. **The program starts.** Battleship begins by asking your name. From here on, the program is in charge; its own chapter tells you how to play it.

![battleship-title.svg](images/channelf-owners-manual-battleship-title.png)

### Videocarts

**Channel F/** on **apps.irata.online** holds the Videocarts themselves, as files. They load the same way, and then behave exactly as the real cartridge would: the console's own **G?** appears, and the Selector Control buttons choose the game.

![Choosing Dodge It.](images/channelf-owners-manual-dodge-pick.png)  
*Choosing Dodge It.*
![Dodge It, loaded: G?](images/channelf-owners-manual-dodge-title.png)  
*Dodge It, loaded: G?*

### FujiNet programs

The programs in **FUJINET/**, and the games in their own folders on the same server, are written for this cartridge: they keep using the network while you play. A FujiNet program can be far bigger than any Videocart: up to 64K, where the biggest Videocart holds 6K.

### Getting back to CONFIG

The Channel F has no way to ask a cartridge for its first program back: RESET only starts the loaded program again. To come back to CONFIG, turn the console off and on again. If the cartridge also has USB power, unplug that too, or press the cartridge's own RESET before you turn the console back on.

> **Preliminary.** What a press of the cartridge's RESET does while the console is still running has not been tried on a console. Turning the console off and on again is always safe.

## Copying a File

A program you like can be copied from a server to the cartridge's own memory card, so that it is there even when the network is not. Any host can be copied to any other.

1. **Move the arrow to the file and twist the knob to the right.** The host list appears again, headed **COPY TO HOST**, with its foot in red to show a copy is under way. (Twist the knob right.)

![copy-hosts.svg](images/channelf-owners-manual-copy-hosts.png)

2. **Choose the host to copy to.** Here it is **SD**, the memory card. Open folders as usual until you are in the one the copy should go into. (Push the plunger down.)

![copy-sd.svg](images/channelf-owners-manual-copy-sd.png)

3. **Twist the knob to the right again.** The file is copied into the folder on the screen, under its own name. **COPIED - ANY KEY** says it is done; press any button, and CONFIG goes back to the folder you copied from. (Twist the knob right.)

![copy-done.svg](images/channelf-owners-manual-copy-done.png)

### Changing your mind

Button 3 goes back up a folder while you choose, and from the host list it gives the copy up.

### What the FujiNet will not copy

A file onto itself: in the same folder of the same host, CONFIG says **SAME FOLDER - ANY KEY** and copies nothing. A path longer than 150 letters, folders and name together, is refused with **PATH TOO LONG - ANY KEY**.

## Naming a Host

Each of the eight host slots holds the name of a place to find programs: the memory card, called **SD**, or the name of a server on the network, such as **apps.irata.online**.

> **Caution:** In the CONFIG built into the cartridge's firmware of December 2026, saving a new name also empties the other host slots, all but the first. Until CONFIG is mended, give hosts their names on the FujiNet's web page instead (*The FujiNet's Own Information*), and use the steps below only on a FujiNet whose other slots you do not need.

1. **Move the arrow to the slot.** An unused slot reads **-- EMPTY --**. The list scrolls past the seventh line to the eighth.

![rename-empty.svg](images/channelf-owners-manual-rename-empty.png)

2. **Press button 3, HOLD.** The keyboard appears, headed **RENAME HOST**, with the slot's present name on the second line, ready to change. (Button 3, HOLD.)

![rename-keyboard.svg](images/channelf-owners-manual-rename-keyboard.png)

3. **Type the name and choose OK.** The keyboard works as it does for a password (*Joining Your Network*). Type the server's name exactly; capitals and small letters matter.

![rename-typed.svg](images/channelf-owners-manual-rename-typed.png)

### What a host's name may be

**SD** is the memory card. A plain name, such as **apps.irata.online**, is a server that speaks TNFS, the protocol FujiNet's own servers use. **ESC** on the keyboard leaves the slot as it was.

## The FujiNet's Own Information

1. **In any folder, twist the knob to the left.** CONFIG shows the network the FujiNet is on, the FujiNet's address on it, and the version of its firmware. Press any button to go back. (Twist the knob left.)

![info.svg](images/channelf-owners-manual-info.png)

The address is worth writing down: it is how a computer on the same network finds the FujiNet's web page, below. The firmware's version is what to give anyone who helps you with the FujiNet.

## The FujiNet's Web Page

The FujiNet keeps a small web page of its own. On a computer, phone or tablet on the same network as the FujiNet, type the address from the information screen into a web browser, as **http://192.168.1.42**. (Your own address will be different.)

The page shows the network the FujiNet is on and its hardware, and lets you:

- **name the eight hosts.** The **Hosts List** shows each slot, with **[EDIT]** beside it. This is the safe way to name hosts for now (*Naming a Host*).
- **look through a host's folders** from the computer: each host's name is a link.

The WiFi network is chosen on the console, in CONFIG (*Joining Your Network*). The page is the one every FujiNet built like this one shows; its serial-port, emulator and CP/M settings are for other computers, and do nothing for the Channel F.

> **Preliminary.** The FujiNet-ChannelF's web page has been seen only on the same firmware running on a computer. On the cartridge it should look the same; its exact address depends on your network.

## Playing Network Games

Seven games on **apps.irata.online** are written for this cartridge, and play against other people on other machines, or against the computer, over the network. Each loads from CONFIG like any program (*Loading a Program*), and each talks to its own server, which keeps the game; your console shows your part of it.

| Game | In CONFIG |
|---|---|
| Battleship | **Channel F/FUJINET/Battleship.bin** |
| 5 Card Stud | **Channel F/FUJINET/5 Card Stud.bin** |
| Texas Hold'em | **Channel F/FUJINET/Texas Hold'em.bin** |
| Fujitzee | **Channel F/FUJINET/Fujitzee.bin** |
| FujiBarrage | **fujibarrage/channelf/barrage.bin** |
| FujiBlast | **fujiblast/channelf/fujiblst.bin** |
| M.U.L.E. | **mule/channelf/mule.bin** |

### What all seven have in common

**The right-hand controller.** Every game reads the right-hand controller only. The knob, tilted away from you, is "up"; toward you, "down"; the plunger, pushed down, is "fire".

**Buttons 2 and 3.** Like CONFIG, the games name the console's buttons 2 and 3 the other way round from the console's panel. Where a game's screen says **MODE**, press button 3, marked HOLD; where it says **HOLD**, press button 2, marked MODE. TIME and START are as marked. The steps in this book give the button to press.

**Your name.** The four card and dice games share one name, kept by the FujiNet: the first of them you play asks for it, and the others remember it. FujiBarrage, FujiBlast and M.U.L.E. ask each time, with a wheel of letters.

**Getting back to CONFIG.** No game has a way back to CONFIG. RESET starts the game again; to choose another, turn the console off and on (*Loading a Program*).

> **Preliminary.** These games were played through on the cartridge's firmware in emulation, against servers built from the games' own sources, and not against the live servers. What the servers offer, the rooms and their names, may differ on the day.

## Playing Battleship

Two to four fleets on one ocean: every shot you fire lands on every other fleet at once, and the last fleet afloat wins. Empty seats can be the computer's. Five ships each: 5, 4, 3, 3 and 2 squares long.

1. **Choose a table.** After your name, the tables are listed with how many of their four seats are taken. Tables named **AI** come with computer players. Push the plunger to sit. (Push the plunger down.)

![g-battleship-tables.svg](images/channelf-owners-manual-g-battleship-tables.png)

2. **Get ready.** In the waiting room, push the plunger to say you are ready (and again to say you are not). When every seat is ready, the countdown starts. TIME shows the rules. (Push the plunger down.)

![g-battleship-waiting.svg](images/channelf-owners-manual-g-battleship-waiting.png)

3. **Place your ships.** Move each ship with the knob, turn it with button 2, and push the plunger to set it; the list at the right shows which is next. TIME shuffles the whole fleet into new places. (Button 2, MODE.)

![g-battleship-place.svg](images/channelf-owners-manual-g-battleship-place.png)

4. **Fire.** On your turn, aim with the knob (the square shows at the bottom left) and push the plunger. The other fleets are at the left, yours at the right. (Push the plunger down.)

![g-battleship-your-turn.svg](images/channelf-owners-manual-g-battleship-your-turn.png)

5. **Watch the shots land.** Your hits are red, misses blue, on every board at once; the others' shots land on yours.

![g-battleship-after-shot.svg](images/channelf-owners-manual-g-battleship-after-shot.png)

6. **The last fleet afloat wins.** The server then sets the table up again. Button 3 leaves the table. (Button 3, HOLD.)

![g-battleship-game-over.svg](images/channelf-owners-manual-g-battleship-game-over.png)

| To | Do this |
|---|---|
| Move a ship, aim | tilt the knob |
| Set a ship, fire, sit, get ready | push the plunger |
| Turn a ship | button 2 (the screen says HOLD) |
| Shuffle the fleet; the rules | TIME |
| Leave the table; at the tables, change your name | button 3 (the screen says MODE) |

At a table for four, the screen splits into four, with each fleet's ships afloat listed at the right.

## Playing 5 Card Stud

Five-card stud for up to seven at a table, people and the computer's players. The server says which moves are open to you each turn, so the foot of the screen always holds exactly the choices you have.

1. **Choose a table.** The game lobby lists the tables; those named **ai room** come with computer players. Push the plunger to sit. (Push the plunger down.)

![g-5cardstud-lobby.svg](images/channelf-owners-manual-g-5cardstud-lobby.png)

2. **The table.** The pot and the round are at the top; below, each seat's name, purse and cards. Your hole card shows to you; the others' are a red lattice.

![g-5cardstud-table.svg](images/channelf-owners-manual-g-5cardstud-table.png)

3. **Choose a move.** On your turn the moves open to you are on the foot, the chosen one red. Tilt the knob to choose; push the plunger to make it. (Push the plunger down.)

![g-5cardstud-moves.svg](images/channelf-owners-manual-g-5cardstud-moves.png)

4. **The hand ends.** The winner and the winning hand scroll along the foot, and the next hand is dealt.

![g-5cardstud-result2.svg](images/channelf-owners-manual-g-5cardstud-result2.png)

| To | Do this |
|---|---|
| Choose a table or a move | tilt the knob |
| Sit; make the move | push the plunger |
| Leave the table | button 3 (the screen says MODE) |

> **Note:** Hold the plunger down until the screen changes: a short push made while the game is talking to the server can be missed.

## Playing Texas Hold'em

Hold'em at tables of up to seven, worked like 5 Card Stud: the same lobby, the same moves at the foot. The five shared cards lie in the top row beside the pot, and each seat shows its two hole cards and its last move.

1. **Sit at a table.** Choose it with the knob and push the plunger, as in 5 Card Stud. (Push the plunger down.)

![g-texasholdem-table.svg](images/channelf-owners-manual-g-texasholdem-table.png)

2. **Your turn.** The moves are on the foot, and the first is always **FOLD**: tilt the knob to the move you want before you push the plunger. (Push the plunger down.)

![g-texasholdem-moves.svg](images/channelf-owners-manual-g-texasholdem-moves.png)

3. **The hand is won,** at the showdown or when everyone else has folded, and the next is dealt.

![g-texasholdem-result.svg](images/channelf-owners-manual-g-texasholdem-result.png)

| To | Do this |
|---|---|
| Choose a table or a move | tilt the knob |
| Sit; make the move | push the plunger |
| Leave the table | button 3 (the screen says MODE) |

> **Note:** A long move list is cut off at the right edge of the screen, so the last move may show only in part.

## Playing Fujitzee

Five dice, up to three rolls a turn, and a score card to fill in thirteen rounds, against people or the computer's players.

1. **Choose a table and get ready.** As in Battleship: the plunger sits and says you are ready. (Push the plunger down.)

![g-fujitzee-tables.svg](images/channelf-owners-manual-g-fujitzee-tables.png)

2. **Your turn.** The card is at the top, each open row showing in red what this roll would score. **ROLL X2** means two rolls are left. Push the plunger to roll. (Push the plunger down.)

![g-fujitzee-your-turn.svg](images/channelf-owners-manual-g-fujitzee-your-turn.png)

3. **Keep some dice.** After a roll, **ROLL X1** says one roll is left. Tilt the knob to a die and push the plunger to hold it (held dice turn red), then roll the rest again. (Push the plunger down.)

![g-fujitzee-rolled.svg](images/channelf-owners-manual-g-fujitzee-rolled.png)

4. **Take a row.** Move to a row on the card and push the plunger to score it. The row keeps its score, and the turn passes on. (Push the plunger down.)

![g-fujitzee-scored.svg](images/channelf-owners-manual-g-fujitzee-scored.png)

5. **See the standings,** with button 2, at any time. (Button 2, MODE.)

![g-fujitzee-standings.svg](images/channelf-owners-manual-g-fujitzee-standings.png)

| To | Do this |
|---|---|
| Move over the card and the dice | tilt the knob |
| Roll, hold a die, take a row, get ready | push the plunger |
| The standings | button 2 (the screen says HOLD) |
| Ask the server now | TIME |
| Leave the table | button 3 (the screen says MODE) |

> **Note:** The game-over screen shows for only a few seconds before the table starts again.

## Playing FujiBarrage

Artillery for up to ten tanks on a rolling field: angle, power, wind and a shop full of weapons. The computer drives the empty tanks in the open rooms.

1. **Press fire at the title, and give a name.** Tilt the knob for a letter, push to take it, pull to rub it out, START when it is done. (Push the plunger down.)

![g-fujibarrage-name.svg](images/channelf-owners-manual-g-fujibarrage-name.png)

2. **Pick a room.** Rooms named for people only wait for people; the others fill with the computer's tanks. (Push the plunger down.)

![g-fujibarrage-rooms.svg](images/channelf-owners-manual-g-fujibarrage-rooms.png)

3. **The waiting room.** The first one in is the host, and starts the game with the plunger. Button 2 shows the room's settings; button 3 leaves. (Button 2, MODE.)

![g-fujibarrage-waiting.svg](images/channelf-owners-manual-g-fujibarrage-waiting.png)

4. **Shop.** Before each round, push to buy the weapon under the arrow, tilt left to sell, START when you are done. (Button 4, START.)

![g-fujibarrage-shop.svg](images/channelf-owners-manual-g-fujibarrage-shop.png)

5. **Aim and fire.** On each turn the foot shows whose it is: the tank's name, its angle (**A**), power (**P**) and energy (**E**), its weapon, the wind and the time left. On yours, tilt the knob to set the angle and power, twist it to change weapon, push to fire. (Push the plunger down.)

![g-fujibarrage-turn1.svg](images/channelf-owners-manual-g-fujibarrage-turn1.png)

| To | Do this |
|---|---|
| Aim: angle and power | tilt the knob |
| Fire; buy | push the plunger |
| Change weapon | twist the knob |
| Items (shields and such) | pull the plunger up |
| Done (name, shop, defence) | START |
| The room's settings | button 2 |
| Leave the room | button 3 |
| Sound off and on | TIME |

> **Note:** The waiting room's foot says **HOLD SETUP**: on a console the settings are button 2, and button 3, marked HOLD, leaves the room.

## Playing FujiBlast

Bombs in a maze for two to four players: blast the walls, the bonuses and each other, and be the last one standing. Rooms come with one, two or three of the computer's bombers.

1. **Press fire, and give a name.** The letter wheel works as in FujiBarrage: tilt for a letter, push to take it, pull to rub out, START when done. (Push the plunger down.)

![g-fujiblast-title.svg](images/channelf-owners-manual-g-fujiblast-title.png)

2. **Pick a room.** The count shows how many of the four places are taken. (Push the plunger down.)

![g-fujiblast-rooms.svg](images/channelf-owners-manual-g-fujiblast-rooms.png)

3. **The waiting room.** The host chooses the number of rounds, tilting the knob left and right, and starts with the plunger. (Push the plunger down.)

![g-fujiblast-waiting-rounds.svg](images/channelf-owners-manual-g-fujiblast-waiting-rounds.png)

4. **Play.** Walk the maze with the knob and push the plunger to drop a bomb. The scoreboard is at the right: the players, the clock and the round. (Push the plunger down.)

![g-fujiblast-arena.svg](images/channelf-owners-manual-g-fujiblast-arena.png)

5. **Stand clear.** A bomb blasts along its row and column, through bonuses and anyone standing there.

![g-fujiblast-blast.svg](images/channelf-owners-manual-g-fujiblast-blast.png)

| To | Do this |
|---|---|
| Walk | tilt the knob |
| Drop a bomb (with the glove, throw one) | push the plunger |
| Finish the name; join | START |
| Start the game (the host) | push the plunger |
| Leave the table | button 3 |
| Sound off and on | TIME |

## Playing M.U.L.E.

The colony game for four: land on planet Irata, claim plots, outfit your M.U.L.E.s, and buy and sell food, energy and smithore at auction. The computer takes any seat no one has filled when the lobby's countdown runs out.

1. **Give a name,** with the letter wheel: tilt for a letter, push to take it, START to end. (Button 4, START.)

![g-mule-name.svg](images/channelf-owners-manual-g-mule-name.png)

2. **Choose the table and your species.** In the tournament lobby, tilt the knob left and right to change species, push the plunger when you are ready. Button 3 leaves. (Push the plunger down.)

![g-mule-species.svg](images/channelf-owners-manual-g-mule-species.png)

3. **The status summary.** Each round begins with every colonist's money, land and goods. Everyone pushes the plunger to go on. (Push the plunger down.)

![g-mule-g03.svg](images/channelf-owners-manual-g-mule-g03.png)

4. **The land grant.** A cursor runs over the map; push the plunger to claim the plot under it. (Push the plunger down.)

![g-mule-g05.svg](images/channelf-owners-manual-g-mule-g05.png)

5. **Development.** Walk your colonist to the town, outfit a M.U.L.E., and lead it to your plot. START ends your turn. (Button 4, START.)

![g-mule-g13.svg](images/channelf-owners-manual-g-mule-g13.png)

6. **The auctions.** Buyers and sellers move up and down the scale with the knob; where they meet, goods change hands.

![g-mule-g26.svg](images/channelf-owners-manual-g-mule-g26.png)

| To | Do this |
|---|---|
| Move; up and down a letter | tilt the knob |
| The button: claim, outfit, take a letter | push the plunger |
| End your turn; finish the name | START |
| Sit a good out while declaring | button 2 |
| Leave the table (in a game, it asks first) | button 3 |
| Sound off and on | TIME |

## No Console? FujiNet Go Channel F

FujiNet Go Channel F is a Channel F and a FujiNet cartridge in one program, for a computer running Linux, Windows or macOS. It starts in CONFIG, as the cartridge does, and loads and plays the same programs from the same hosts, so it is a way to try everything in this book before a cartridge is in your hands. It is free: its releases are at **github.com/FujiNetWIFI/fujinet-go-channelf-desktop**.

### The console's controls on a keyboard

| The console's | On the computer |
|---|---|
| Buttons 1 TIME, 2 MODE, 3 HOLD, 4 START | the keys 1, 2, 3, 4 |
| RESET | F1 |
| Turning the console off and on | Escape (Reset to CONFIG) |
| Right controller: the knob | the arrow keys |
| Twist left, twist right | Z, X |
| Pull up, push down | C, Space |

Game controllers work too, and every control can be given another key. The Controllers window (F9) draws both hand-controllers and the console's buttons, and shows what is held.

### Videocarts

The program brings no copy of the console's own built-in program, so FujiNet programs run but Videocarts do not, until you import your console's BIOS with **Import BIOS…** (a file such as **sl31253.rom**). Videocarts that carry memory or switch banks of their own, such as Maze, Hangman and Chess, cannot be loaded through the FujiNet cartridge, on the program or on a console.

## Updating the Cartridge

The cartridge has two sets of firmware, one for each of its computers: the FujiNet's, which joins the network and fetches programs, and the cartridge chip's, which talks to the console and carries CONFIG. New firmware brings new features and fixes, and CONFIG comes with the cartridge chip's.

> **Preliminary.** How a Channel F cartridge is updated is not settled yet.
> - The FujiNet's firmware for this cartridge is not yet among FujiNet's released firmware, so it cannot yet be loaded with the FujiNet Flasher program, as other FujiNets' can.
> - On the other FujiNet cartridges, the FujiNet updates the cartridge chip itself, by way of the cartridge's own wiring. The Channel F board has that wiring, but the firmware does not use it yet (FujiNet firmware issue 2534).
> 
> Until both are done, a cartridge is updated by its makers, with the BOOTSEL, BOOT and EN pinholes and the USB-C socket, or the cartridge chip's test pads inside. This page will say how when it is.

### What the pinholes are for

| Pinhole | Holds down |
|---|---|
| BOOT | the FujiNet's BOOT switch: held while the FujiNet starts, it waits for new     firmware over USB-C. |
| EN | the FujiNet's reset. |
| BOOTSEL | the cartridge chip's BOOTSEL switch: held while it starts, the chip waits for     new firmware. |

Use a straightened paper clip, gently. There is no need to touch them to play.

## Troubleshooting the System

Under certain circumstances, things may not go as this book says. The checklist below will help you put most of them right quickly.

| If | Check |
|---|---|
| There is no picture, or the screen stays as it was with no cartridge. | Is the console on, and the TV tuned to it? Turn the console off, take the cartridge out,    put it in again until it locks, and turn the console on. |
| The screen says NO FUJINET CART. | The console is running a program but cannot find the cartridge's mailbox. Put the cartridge    in again firmly, with the console off. |
| NO NETWORK LINK every time. | Join your network again (*Joining Your Network*). Is the WiFi network one that works at 2.4 GHz?    Is the cartridge too far from it? |
| COULD NOT CONNECT. | Check the password, capitals and small letters too. Small a and m, and g and o, look the    same on the screen. |
| A host shows no folders, or CONFIG stops at ERR. | The server may be down, or the name in the slot wrong. Try another host. Check the name on    the FujiNet's web page (*The FujiNet's Own Information*). |
| The other host slots are -- EMPTY -- after a rename. | CONFIG empties them when it saves a name (*Naming a Host*). Put the names back on the    FujiNet's web page. |
| CONFIG does not do what its foot line says. | Where it says MODE, press button 3, the one marked HOLD (*The Buttons and the Hand-Controller in CONFIG*). |
| A Videocart loads but does not work, or goes wrong as it is played. | Some Videocarts carry memory or circuits of their own that the FujiNet cartridge does not    have, such as Maze, Hangman and Chess. Use the real Videocart for those. |
| A program will not go back to CONFIG. | Turn the console off and on. If the cartridge is on USB power too, unplug that, or press the    cartridge's RESET (*Loading a Program*). |
| The picture rolls or tears. | Press RESET. If it goes on, adjust your TV's vertical and horizontal hold. |

> **Note:** The cartridge's status light shows white when the FujiNet is on the network, and flickers orange as it talks to the console. No light at all: is the console on, or the USB cable plugged into a charger?

## Care and Storage

The FujiNet cartridge is a precisely made piece of electronics. Properly cared for, it will give years of enjoyment. Listed below are some things to remember.

- Turn the console off before putting the cartridge in or taking it out.
- Keep food and drink away from the cartridge and the console.
- Keep the cartridge away from heat, damp and strong sunlight.
- Do not drop it, and do not open it.
- Do not touch the contacts under the door.
- Keep the memory card in its slot, or in a case; a card on its own is easily lost.
- Store the cartridge as you store your Videocarts, door end in, out of the dust.

## Service and Support

FujiNet is built by people around the world, in the open. Its designs, its firmware and the programs in this book are all there to read, and help is there to ask for.

- **fujinet.online** is FujiNet's home.
- **github.com/FujiNetWIFI** holds the firmware, the board, the shell, CONFIG and the games. Problems found in them are reported there.
- The FujiNet community answers questions on its Discord and forums, linked from fujinet.online.

When you ask for help, say which console you have and give the firmware's version from the FujiNet's information screen (*The FujiNet's Own Information*).
