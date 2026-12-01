# FujiNet Owner's Manual for the Atari 5200

*How to set up and use the FujiNet cartridge on an ATARI 5200: the cartridge, joining your WiFi with the controller, loading games from the Internet, a memory card or your own file server, copying them, the Game Lobby, the FujiNet network games, and quick starts for M.U.L.E., FujiBlast and FujiBarrage. Second edition (Rev. B), December 2026.*

<img src="images/atari-5200-owners-a52-cover.png" width="640" alt="An ATARI 5200 with the FujiNet cartridge in its slot and two controllers">

The printed edition, typeset after the 1982 *ATARI 5200 Owner's Manual*, is in the [fujinet-manuals](https://github.com/FujiNetWIFI/fujinet-manuals) repository under `atari-5200/owners-manual`. Programmers want the [FujiNet Programming Guide for the Atari 5200](FujiNet-Programming-Guide-for-the-Atari-5200).

---

## Contents

1. [Unpacking Your FujiNet Cartridge](#1-unpacking-your-fujinet-cartridge)
2. [Know Your Cartridge](#2-know-your-cartridge)
3. [How It Works](#3-how-it-works)
4. [Inserting the Cartridge](#4-inserting-the-cartridge)
5. [Using the 5200 Controller](#5-using-the-5200-controller)
6. [Join Your Network](#6-join-your-network)
7. [Hosts and the Browser](#7-hosts-and-the-browser)
8. [Loading Games](#8-loading-games)
9. [Copying Games](#9-copying-games)
10. [Info and the Web Control Panel](#10-info-and-the-web-control-panel)
11. [The Game Lobby](#11-the-game-lobby)
12. [5 Card Stud](#12-5-card-stud)
13. [Texas Hold'em](#13-texas-holdem)
14. [Battleship](#14-battleship)
15. [Fujitzee](#15-fujitzee)
16. [Fujirkle](#16-fujirkle)
17. [M.U.L.E.](#17-mule)
18. [FujiBlast](#18-fujiblast)
19. [FujiBarrage](#19-fujibarrage)
20. [Maintaining Your FujiNet Cartridge](#20-maintaining-your-fujinet-cartridge)
21. [Troubleshooting Checklist](#21-troubleshooting-checklist)
22. [Parts List](#22-parts-list)
23. [Quick Reference](#quick-reference)

### In a Hurry?

1. With the console's **POWER OFF**, push the FujiNet cartridge into the slot, label toward you. Plug a controller into **jack 1**. **On a four-port console, plug a USB-C phone charger into the top of the cartridge too — every time.**
2. Press **POWER ON**. The FujiNet menu appears.
3. Pick your WiFi network with the joystick and press the **bottom button**. Spell the password on the on-screen keyboard and press **START** ([Section 6](#6-join-your-network)).
4. On **HOST SLOTS**, move to **apps.irata.online** and press the bottom button. Open **ATARI-5200**, then **FUJINET**.
5. Move to a game and press the bottom button. It loads and starts by itself. Or choose **PLAY GAME LOBBY** and pick a table ([Section 11](#11-the-game-lobby)).
6. To come back to the FujiNet menu, turn the console **OFF and ON** again.

---

## 1. Unpacking Your FujiNet Cartridge

<img src="images/atari-5200-owners-cart-hero.png" width="300" alt="The FujiNet 5200 cartridge">

When you take the FujiNet cartridge from its box, you will have the FujiNet cartridge and this Owner's Manual.

The FujiNet cartridge goes in your console's cartridge slot like any other game. Inside it is a complete network adapter: a WiFi radio, a memory-card reader and two small computers. It lets your 5200 play games that are kept on the Internet, on a memory card, or on a computer in your home — and play some of them against people far away.

### What You Also Need

- **An ATARI 5200** of any model: the original four-port console, the later four-port, or the two-port model. FujiNet is made for **NTSC** (North American) consoles and television sets.
- **A 5200 controller**, plugged into **jack 1**.
- **Your WiFi network's name and password.** FujiNet uses the 2.4 GHz band.
- **With a four-port console: a USB-C phone charger and cable**, to power the cartridge ([Section 4](#4-inserting-the-cartridge)).

> [!WARNING]
> A four-port 5200 cannot power the FujiNet cartridge by itself. On a console with four controller jacks, always plug a USB-C charger into the top of the cartridge before you turn the console on.

You may also want a **microSD memory card** (formatted FAT32) to keep games on.

> **NOTE:** FujiNet makes no changes to your console. Take the cartridge out and your 5200 is exactly as it was.

## 2. Know Your Cartridge

The **label** faces you, toward the front of the console, and carries everything you can press or see light up. The top edge, which stands up out of the console, has the sockets for power and the memory card.

<img src="images/atari-5200-owners-fig-face.png" width="560" alt="The label face: RESET button, service holes, label, status light, game light, connector">

| Light | What it means |
|---|---|
| **Status**, white | FujiNet is connected to your WiFi network. |
| **Status**, orange, flickering | FujiNet is busy: reading the network or the memory card, or sending a game to the console. |
| **Status**, off | FujiNet is not connected to WiFi (yet). |
| **Game**, red, blinking | A game is loading into the cartridge. |
| **Game**, red | A game has been sent to the console since you turned it on. Dark while the FujiNet menu is on the screen. |

**The RESET button** stands just proud of the label face. It restarts the cartridge itself: both of its small computers. The 5200 cannot be told, so after pressing it, turn the console OFF and ON again. You will rarely need it; turning the console OFF and ON is the everyday way back to the FujiNet menu.

> **IMPORTANT:** The three small **service holes** beside RESET are for loading new firmware. Do not push anything into them in everyday use.

<img src="images/atari-5200-owners-fig-top.png" width="520" alt="The top edge with a USB-C plug and a microSD card">

**USB-C socket.** The cartridge can run on power from the console, and a USB-C phone charger plugged in here powers it too. Power from the charger never flows back into the console. The same socket loads new firmware.

**Memory card slot.** A microSD card pushes into the slot beside the USB-C socket, contacts first and its printed side toward the label, until it clicks (use the notch in the label face over the slot); push again to let it out.

<img src="images/atari-5200-owners-fig-inside.png" width="520" alt="The FujiNet 5200 Rev0 board, labelled">

*The FujiNet 5200 board, Rev0, seen from the label side (the case is two halves held by seven screws in the back). The network chip does the WiFi, the memory card and the talking to servers; the game chip answers the console and plays the part of each game's cartridge.*

## 3. How It Works

Your 5200 was built in 1982 to play cartridges. It has no network port, no keyboard and no disk drive, and its connector for a cartridge has no wire that says "write": the console can *read* a cartridge, but has no way to send it anything at all. A FujiNet cartridge puts it on the Internet anyway.

<img src="images/atari-5200-owners-fig-window.png" width="560" alt="The 32K the console sees: game, answers, questions, game; and the chain from console to the world">

The console sees a cartridge as 32,768 bytes it can look at. FujiNet's game chip watches *every* look: which address the console reads, at the moment it reads it. So FujiNet sets aside a few pages of that space. Reading in the **questions** pages is how the console speaks — the address it reads spells the byte it means. The **answers** pages are where FujiNet puts what it found out, and the console reads them like any other part of a cartridge.

1. **Ask.** The program reads its question out of the questions pages, one byte at a time: to say 65, it reads the 65th place in the page.
2. **Pass it on.** The game chip hands the question to the network chip beside it.
3. **Fetch.** The network chip joins your WiFi, reaches the server, or reads the memory card.
4. **Answer.** The answer goes into the answers pages, and the console simply reads it.

| | The console, 1982 | The cartridge, 2026 |
|---|---|---|
| Computers | one 6502C, about 1.8 million steps a second | two, each over a hundred times faster |
| Memory | 16,384 bytes | over half a million bytes, and 8 million more beside |
| Storage | the 32K a cartridge shows it | 18 million bytes of its own, and the memory card |
| Network | none | WiFi, and through it the whole Internet |

**Whole games.** When you load a game, FujiNet sends all of it — up to 131,072 bytes — into the game chip's memory. Then the cartridge becomes that game's cartridge: a plain one, a two-chip one, Bounty Bob Strikes Back's, or a 128K Super Cart. The console starts the game as it would at power-on.

## 4. Inserting the Cartridge

> [!WARNING]
> **Four-port consoles need a USB-C charger.** If your 5200 has four controller jacks, plug a USB-C phone charger into the top of the cartridge *before* you turn the console on, every time. The console's own supply is too small for the cartridge's WiFi: without the charger the picture jumps, or the FujiNet menu starts over by itself.

<img src="images/atari-5200-owners-fig-insert.png" width="560" alt="The console with the FujiNet cartridge in the slot">

1. Check that the console's **POWER** is **OFF**.
2. Hold the FujiNet cartridge so the label faces you and reads right side up.
3. Carefully insert it into the cartridge slot. Be sure it fits firmly, but DO NOT FORCE IT IN. The top edge, with its USB-C socket, stays standing out of the slot.
4. **Four-port console:** plug the USB-C charger into the top of the cartridge now.
5. Plug your controller into **jack 1**.
6. Turn your television on.
7. Press the console's **POWER ON/OFF** switch. The red light beside it glows, and the FujiNet menu appears.

> **IMPORTANT:** The console's POWER should be OFF whenever you put a cartridge in or take one out.

<img src="images/atari-5200-owners-fig-jacks.png" width="560" alt="The front of the console, a controller in jack 1">

The FujiNet menu and every FujiNet game listen to the controller in **jack 1**.

### Extra Power

<img src="images/atari-5200-owners-cart-power.png" width="200" alt="The cartridge with a USB-C charger cable">

The cartridge's WiFi radio needs more power, in short bursts, than some consoles have to spare. A **USB-C phone charger** plugged into the top of the cartridge supplies it, and never sends any of it back to the console.

- **Four-port consoles: always use a charger.** The four-port 5200 feeds the cartridge from the same small supply that runs its own memory and controllers, and WiFi overloads it.
- **Two-port consoles** power the cartridge well on their own. Use a charger if the picture jumps or the FujiNet menu starts over by itself when the WiFi connects.

> **IMPORTANT:** Plug the charger into the cartridge *before* you turn the console on.

## 5. Using the 5200 Controller

<img src="images/atari-5200-owners-fig-controller.png" width="480" alt="The 5200 controller, labelled">

Each controller has two buttons on either side. The **bottom buttons** are the fire buttons for all games; in the FujiNet menu they open and choose. The **top buttons** do different things in different games; in the FujiNet menu they go back. The right or the left can be used.

<img src="images/atari-5200-owners-fig-side.png" width="480" alt="The controller from the side: TOP BUTTON over BOTTOM BUTTON">

A bar marks the line you are on, and the bottom two lines of every FujiNet screen say which keys do what there.

| In every FujiNet menu | |
|---|---|
| Stick, or keypad **2 4 6 8** | Move. Up and down along the list; left and right turn the page. |
| **Bottom** button or **#** | Open, or choose, the line the bar is on. |
| **Top** button or **\*** | Go back. On the keyboard, erase a letter. |
| **PAUSE** | Rename a host; set a filter; capitals or small letters on the keyboard. |
| **START** | Show INFO; mark a game to copy; look for networks again; accept what you typed. |
| **RESET** | The same as \*. It does not restart anything. |

### Getting Back to the FujiNet Menu

The 5200 has no wire to tell a cartridge to start over, so the way back from any game is to press the console's **POWER** OFF, wait a moment, and press it ON again. The **RESET** key on the controller belongs to the game: it starts that game over.

### Keypad Overlay

All 5200 games can come with keypad overlays. This is the FujiNet menu's: copy it onto a blank overlay, or keep it beside you while you learn.

<img src="images/atari-5200-owners-fig-overlay.png" width="320" alt="A keypad overlay for the FujiNet menu">

## 6. Join Your Network

<img src="images/atari-5200-owners-shot-splash.png" width="320" alt="FUJINET CONFIG starting">

Each time you turn on, FujiNet types its name across the screen. The first time, it has no network to join yet, so it shows **SELECT NETWORK** and lists the WiFi networks it hears. After that it remembers your network and joins it by itself.

<img src="images/atari-5200-owners-shot-wifi-pick.png" width="400" alt="SELECT NETWORK">

1. Move the bar to your network's name.
2. Press the bottom button (or **#**). The keyboard appears, asking **PASSWORD?**.
3. Spell your network's password.
4. Press **START**. FujiNet tries to join.

The number beside each name is how strongly FujiNet hears it: nearer 0 is stronger. **START** looks again. A hidden network: choose **OTHER (TYPE AN SSID)**. **\*** skips WiFi (games still load from the memory card).

<img src="images/atari-5200-owners-shot-wifi-join.png" width="320" alt="JOINING NETWORK"> <img src="images/atari-5200-owners-shot-wifi-ok.png" width="320" alt="CONNECTED">

**JOINING NETWORK** can take up to about forty seconds. At **CONNECTED**, the status light turns white and the hosts appear. If it fails (**?CONNECT FAILED**), it goes back to SELECT NETWORK.

### The Keyboard

<img src="images/atari-5200-owners-shot-kbd-pass.png" width="400" alt="The keyboard with Fuji5200 typed">

| On the keyboard | |
|---|---|
| Stick or **2 4 6 8** | Move the block. |
| **Bottom** button or **#** | Type the character, or do what its word says. |
| **Top** button, **\*** or **RESET** | Erase the last character. |
| **PAUSE** | Capital letters or small ones (**CASE** too). |
| **START** | Accept (**OK** too). |

**SPC** types a space, **DEL** erases, **ESC** leaves without changing anything. Passwords care about capitals and small letters. The keyboard has no `` ` { | } ~ ``: if your password uses one, set WiFi from a computer ([Section 10](#10-info-and-the-web-control-panel)).

## 7. Hosts and the Browser

<img src="images/atari-5200-owners-shot-hosts.png" width="400" alt="HOST SLOTS as it comes">

A **host** is a place where games are kept. FujiNet remembers eight. A new FujiNet has **SD** (the memory card), **tnfs.fujinet.online** and **apps.irata.online**. **PLAY GAME LOBBY** opens the Lobby ([Section 11](#11-the-game-lobby)).

| On HOST SLOTS | |
|---|---|
| **Bottom** or **#** | Open the host (or the Lobby). |
| **PAUSE** | Fill in or change the host (keyboard: **HOST NAME?**, up to 31 characters). |
| **START** | INFO. |
| **Top** or **\*** | Choose a WiFi network again. |

| Type this | For |
|---|---|
| `SD` | the memory card |
| `games.local` or `192.168.1.20` | a TNFS server — the usual kind |
| `smb://server/share` | a Windows or Samba share |
| `nfs://server/export` | an NFS share |
| `ftp://server` | an FTP server |
| `http://server/path` | a web server (`https://` too) |

### The Browser

<img src="images/atari-5200-owners-shot-browse-irata.png" width="320" alt="The top of apps.irata.online"> <img src="images/atari-5200-owners-shot-browse-games.png" width="320" alt="A folder on the memory card">

Sixteen names to a page; folders end in `/` and come first.

| In the browser | |
|---|---|
| Stick or **2 8** | Up and down (on into the next page at the ends). |
| Stick or **4 6** | Page back or on. |
| **Bottom** or **#** | Open a folder; load a game. |
| **Top** or **\*** | Back up one folder (at the top, back to HOST SLOTS). |
| **PAUSE** | Filter: `*` any letters, `?` any one letter, capitals and small letters alike. |
| **START** | Copy the game ([Section 9](#9-copying-games)). |

## 8. Loading Games

<img src="images/atari-5200-owners-shot-browse-fujinet.png" width="320" alt="The network games on apps.irata.online"> <img src="images/atari-5200-owners-shot-loading.png" width="320" alt="LOADING">

Choose a game and press the bottom button. **LOADING** shows a bar and the bytes; then **BOOTING**, and the game starts as if its own cartridge were in the slot. The cartridge's red light blinks while it loads. To leave a game, turn the console OFF and ON.

| Host | Folder | What is there |
|---|---|---|
| apps.irata.online | ATARI-5200 / FUJINET | the Game Lobby; Battleship, Five Card Stud, Fujitzee, Texas Hold'em |
| apps.irata.online | mule / atari5200 | M.U.L.E. |
| apps.irata.online | fujiblast / atari-5200 | FujiBlast |
| apps.irata.online | fujibarrage / atari5200 | FujiBarrage |
| tnfs.fujinet.online | | the FujiNet project's library |

From the memory card: copy games onto a FAT32 microSD card, put it in with the console OFF, open **SD**. From your own computer: run a TNFS server, rename an (EMPTY) host to its address.

### Which Games Will Load

FujiNet knows the whole 5200 library by heart:

| Kind of cartridge | For example |
|---|---|
| 4K to 32K | Kaboom!, Missile Command, Galaxian, River Raid, H.E.R.O. |
| 16K, two chips | Pac-Man, Ms. Pac-Man, Joust, Defender, Qix, Pole Position |
| Bounty Bob Strikes Back (40K) | the one game of its kind |
| Super Cart, 64K or 128K | homebrews, and M.U.L.E. |

5200 games load from files ending in **.A52**; rename a 5200 game's `.BIN`, `.ROM` or `.CAR` to `.A52`. A game FujiNet does not recognise can have a `.CFG` file beside it, same name, with one line: `mapper=rom`, `mapper=2chips`, `mapper=bbsb` or `mapper=supercart`. Not yet: games over 128K, and 48K images. NTSC only.

| Screen says | What it means |
|---|---|
| ?NOT A CARTRIDGE IMAGE | not a 5200 game, or its name does not end in .A52 |
| ?LOAD ERROR 01 | larger than 128K |
| ?LOAD ERROR 02 | the file is cut short |
| ?LOAD ERROR 03 | a size that matches no cartridge: try a .CFG |
| ?MOUNT ERROR, ?PATH ERROR | the host or file could not be opened |

## 9. Copying Games

<img src="images/atari-5200-owners-shot-copy-to.png" width="320" alt="COPY TO WHICH HOST?"> <img src="images/atari-5200-owners-shot-copy-here.png" width="320" alt="START--COPY HERE">

1. In the browser, move to the game and press **START**.
2. **COPY TO WHICH HOST?** — choose the host (**SD** for the memory card) with the bottom button.
3. Open the folder it should go in.
4. Press **START**. **COPYING...**, then **COPIED**.

**\*** cancels. **?COPY ERROR**: the card is full or missing, or the host is read-only (the Internet libraries are). Folders cannot be copied; a `.CFG` file is copied on its own.

## 10. Info and the Web Control Panel

<img src="images/atari-5200-owners-shot-info.png" width="400" alt="ADAPTER INFO">

**START** on HOST SLOTS shows **ADAPTER INFO**: SSID, HOST (FujiNet's name), IP, GATEWAY, NETMASK, DNS, MAC, BSSID (your router's), VERSION.

Type FujiNet's **IP** address into a web browser on the same network (or try `http://fujinet.local/`) for the control panel: WiFi, the eight hosts with a real keyboard, files on the memory card, settings and version.

To set WiFi from the memory card, put a file `fnconfig.ini` in its top folder:

```
[WiFi]
enabled=1
SSID=YourNetworkName
passphrase=YourPassword
```

## 11. The Game Lobby

<img src="images/atari-5200-owners-shot-lobby-games.png" width="320" alt="The games"> <img src="images/atari-5200-owners-shot-lobby-tables.png" width="320" alt="A game's tables">

The **FujiNet Game Lobby** lists every network game with a table open right now, on every kind of machine FujiNet works with. Pick a table and the Lobby loads the right game for your 5200 and sends you straight to it.

**Opening it.** On HOST SLOTS choose **PLAY GAME LOBBY**. FujiNet finds the Lobby on **apps.irata.online** (**FINDING LOBBY HOST...**; if you have renamed that host away, **ADDING LOBBY HOST...** puts it back in the first (EMPTY) host, or the eighth if all are full) and loads it (**GAME LOBBY**). Or load *apps.irata.online / ATARI-5200 / FUJINET / lobby.a52* from the browser.

**Your name.** FujiNet keeps one player name for all its network games. The first time, the Lobby asks **Enter your username:** — two to eight letters and numbers on a wheel: stick up and down turns it, right or the bottom button takes a letter, left, top, \* or RESET rubs one out, # or START is done.

<img src="images/atari-5200-owners-shot-lobby-name.png" width="320" alt="Your name">

**The games**, then **the tables**: each game with a table open and how many people are playing; each table's seats taken. The **AI Rooms** and robot rooms seat you with robots. Choose a table: **Retrieving Server..**, **Mounting**, the load (the red light blinks), and the game starts at your table with your name.

| In the Lobby | |
|---|---|
| Stick up/down or **2** **8** | Move the bar; past either end, the next or previous page. |
| Stick left or **4** | At a game's tables: back to the games. |
| **Bottom** or **#** | See a game's tables; join a table. |
| **Top**, **\*** or **RESET** | Back to the games; at the games, back to the FujiNet menu. |
| **START** · **PAUSE** · **0** | Fetch the list again · change your name · QA mode (**## QA MODE ##**). |

| Game | Tables | Section |
|---|---|---|
| 5 Card Stud | AI Room - 2, 4 and 6 bots; The Basement; The Den | [12](#12-5-card-stud) |
| Texas Hold'em | AI Room - 2, 4 and 6 bots; The Basement; The Den | [13](#13-texas-holdem) |
| Battleship | AI - 1 on 1, 2 and 3 Bots; Cape Fuji; High Seas | [14](#14-battleship) |
| Fujitzee | AI Room - 2 and 4 bots; Kitchen Table; The Bar | [15](#15-fujitzee) |
| M.U.L.E. | Planet IRATA | [17](#17-mule) |
| FujiBlast | 1 BOT, 2 BOTS, 3 BOTS; HUMANS ONLY | [18](#18-fujiblast) |
| FujiBarrage | OPEN RANGE, BOUNCE HOUSE, WRAPAROUND, MAYHEM; PEOPLE ONLY, PEOPLE MAYHEM | [19](#19-fujibarrage) |

The Lobby also lists games this manual does not cover, such as **RealSports Football**, as they are added. Each game's leave key at its table list takes you back to the Lobby.

| Screen says | What it means |
|---|---|
| No games are online. | No game has a table open: press START in a minute. |
| Could not query Lobby: | The Lobby's server did not answer: check your WiFi, then START. |
| ERROR: Could not get server: | The table has closed: press #, choose another. |
| Not a cartridge image, Load error | The game could not be loaded: press # and try again. |

## 12. 5 Card Stud

<img src="images/atari-5200-owners-shot-fcs-tables.png" width="320" alt="The tables"> <img src="images/atari-5200-owners-shot-fcs-table.png" width="320" alt="Your turn">

Up to eight players; one card face down and four face up; the best poker hand wins. Choose it in the [Game Lobby](#11-the-game-lobby), or load *ATARI-5200 / FUJINET / Five Card Stud.a52*. **The Basement** and **The Den** are for people; the **AI Rooms** have two, four or six robots.

| 5 Card Stud | |
|---|---|
| Stick | Choose a table; move the bar along your moves. |
| **Bottom**, **#** or **START** | Sit down; make the move. |
| **Top**, **\*** or **RESET** | The table menu: **5** quit table, **2** how to play, **3** table colour, **RESET** keep playing. |
| **1** · **2** or **PAUSE** · **3** · **4** · **5** | List again · how to play · colour · name · leave (table list). |

Everyone antes 1; the lowest showing card posts 2; bets are 5 early and 10 later, three raises a round; the best hand at the showdown wins. Everyone starts with 200 chips and has about forty seconds a move.

## 13. Texas Hold'em

<img src="images/atari-5200-owners-shot-th-tables.png" width="320" alt="The tables"> <img src="images/atari-5200-owners-shot-th-table.png" width="320" alt="After the flop">

Two cards of your own, five shared. Choose it in the [Game Lobby](#11-the-game-lobby), or load *ATARI-5200 / FUJINET / Texas Hold'em.a52*; tables as in 5 Card Stud. **Bottom**, **#** or **START** sit and move; **top**, **\***, **PAUSE** or **RESET** open the table menu (**PAUSE** there goes back). Blinds 5 and 10; flop, turn and river, each with a betting round; best five of seven wins. Everyone starts with 1,000 chips.

## 14. Battleship

<img src="images/atari-5200-owners-shot-bs-place.png" width="320" alt="Hiding your ships"> <img src="images/atari-5200-owners-shot-bs-battle.png" width="320" alt="Battle">

Two to four fleets on one ocean; every shot lands on every enemy board at once. Choose it in the [Game Lobby](#11-the-game-lobby), or load *ATARI-5200 / FUJINET / Battleship.a52*. The **AI** tables give you one to three robot admirals. Press the bottom button when ready.

| Battleship | |
|---|---|
| Stick | Move a ship; aim. |
| **Top** or **1** | Turn a ship (the screen says **LOWER FIRE**); in battle, ask the server now. |
| **Bottom**, **#** or **START** | Place a ship; fire. |
| **PAUSE** or **\*** | Game menu: **5** quit, **2** how to play, **3** sound; the bottom button closes it. |

Five ships (5, 4, 3, 3, 2 squares), already laid out: press the bottom button five times to keep them. About 45 seconds a turn.

## 15. Fujitzee

<img src="images/atari-5200-owners-shot-fz-ready.png" width="320" alt="The waiting room"> <img src="images/atari-5200-owners-shot-fz-play.png" width="320" alt="Your turn">

Five dice, three rolls a turn, thirteen boxes. Choose it in the [Game Lobby](#11-the-game-lobby), or load *ATARI-5200 / FUJINET / Fujitzee.a52*. Press the bottom button to toggle *ready*.

| Fujitzee | |
|---|---|
| Stick or **2 4 6 8** | Along the dice; up onto the card; up and down the boxes. |
| **Bottom** or **#** | Roll, keep a die, score a box; ready. |
| **PAUSE** or **\*** | Menu: **RESET** quit table, **1** how to play, **0** sound, **PAUSE** keep playing. |
| **Top** or **1** | How to play. |
| **START** / **RESET** | At the table list: list again / leave. |

one–six: total of that number; bonus 35 at 63; set 3, set 4: total of all; house 25; s run 30; l run 40; count: total of all; fujitzee 50.

## 16. Fujirkle

<img src="images/atari-5200-owners-shot-fk-tables.png" width="320" alt="The tables"> <img src="images/atari-5200-owners-shot-fk-play.png" width="320" alt="Your turn">

> **NOTE:** Fujirkle for the 5200 is being finished, and is not yet in the library on apps.irata.online or in the Game Lobby.

Roll six dice, set aside the ones that score, then roll on or bank — roll nothing that scores and lose the turn. Set aside all six: hot dice, roll all six again. First to 10,000 starts the final round.

| Fujirkle | |
|---|---|
| Stick or **2 4 6 8** | Along the dice; up jumps to ROLL, down to BANK. |
| **Bottom**, **#** or **5** | Roll, keep a die, bank; ready. |
| **START**, **PAUSE** or **\*** | Menu: **RESET** quit table, **1** how to play, **3** sound, **START** resume. |
| **0** / **RESET** | At the table list: list again / leave. |

Single 1: 100 · single 5: 50 · three of a kind: 100 × the number (three 1s: 1,000) · four, five, six of a kind: ×2, ×4, ×8 · straight 1–6: 1,500 · three pairs: 1,500.

## 17. M.U.L.E.

<img src="images/atari-5200-owners-shot-mule-land-grant.png" width="320" alt="The land grant"> <img src="images/atari-5200-owners-shot-mule-develop-town.png" width="320" alt="The town">

Four colonists on Irata, on any FujiNet machine, the computer in any empty seat. Twelve months to claim land, outfit your M.U.L.E.s, and trade your way to the richest colony. Everything is done with the stick and **the button** (the bottom button).

### Quick Start

1. **Load it.** In the Game Lobby choose **M.U.L.E.** and **Planet IRATA**, or load *apps.irata.online / mule / atari5200 / mule.a52* (a 128K Super Cart).
2. **Your name.** The title shows for a moment, then **CONNECTING...**; if FujiNet does not know your name, **YOUR NAME?**: stick up/down chooses a letter, the button takes it, the top button rubs one out, START is done.
3. **A table.** From the browser, **CHOOSE A TABLE**; from the Lobby you go straight to yours.
4. **The colony room.** Stick left/right chooses your species; the button says you're ready (again: not ready). The game starts 31 seconds after the last person joins, or 6 once everyone is ready.
5. **Play.** On your turn in town, press the button to start, walk with the stick, START ends it early.

<img src="images/atari-5200-owners-shot-mule-lobby.png" width="320" alt="The colony room">

| M.U.L.E. | |
|---|---|
| Stick | Walk; choose; move your auction line (up to sell, down to buy). |
| **Bottom** | The button: ready, claim, begin your turn, install a M.U.L.E. … |
| **START** | End your turn; finish your name. |
| **Top** | Rub out a letter (name screen). |
| **0** · **#** | Sit out an auction · sound. |
| **\*** | Leave: at once in the colony room; in a game it asks (**LEAVE GAME? \* AGAIN: YES**) and the computer takes over; at the table list, back to the FujiNet menu. |

### Quick Reference: a Month on Irata

| Step | What you do |
|---|---|
| Summary | Everyone's money, land and goods. Press the button when you've read it. |
| Land Grant | One free plot: press the button when the square is over the plot you want. |
| Land Auction | Some months. Push up to bid, $4 a step; let go and you drift down. |
| Development | Your turn: press the button to start; more Food, a longer turn; START ends it. |
| Production | The M.U.L.E.s work; Food is eaten, Energy used, some of the rest spoils. |
| Colony Event | Pests, pirates, acid rain, planetquakes. |
| Auctions | Smithore, Crystite, Food, Energy: up to sell, down to buy, 0 to sit out. Sellers walk down, buyers walk up; the store sells at the top and buys at the bottom. |

<img src="images/atari-5200-owners-shot-mule-develop-map.png" width="320" alt="Development"> <img src="images/atari-5200-owners-shot-mule-trading.png" width="320" alt="Trading Food">

**In town:** the Corral sells a M.U.L.E. (walk it back for a refund); the Outfitters fit it for Food, Energy, Smithore or Crystite; press the button on your plot to install it; assay a plot and bring the sample to the Assay Office; the Land Office sells a plot at the next auction; the Pub ends your turn and pays; the Wampus flashes in the mountains.

**Watch out:** a M.U.L.E. runs away off your land, without an outfit, or when time runs out. No Smithore or Crystite on the river. Each M.U.L.E. not making Energy uses 1 Energy. Half of leftover Food and a quarter of Energy spoil; hold at most 50 Smithore and 50 Crystite. Out of Food or Energy, the colony fails.

**Bonuses and scoring:** three plots of a kind make 1 more each; a neighbour making the same good, 1 more; no plot over 8. Score = money + $500 a plot (+ outfit + $35 with a M.U.L.E.) + goods at the store's price; the richest is the **First Founder**.

The whole game is in the *M.U.L.E. Player's Guide*.

## 18. FujiBlast

<img src="images/atari-5200-owners-shot-fb-arena.png" width="320" alt="In the maze"> <img src="images/atari-5200-owners-shot-fb-results.png" width="320" alt="The end of a round">

A bomb-maze game for two to four players over FujiNet. Blast the blocks and each other; the last bomber standing wins the round.

### Quick Start

1. **Load it.** In the Game Lobby choose **FujiBlast** and a room, or load *apps.irata.online / fujiblast / atari-5200 / fujiblst.a52*.
2. **The title.** Press the bottom button (**PRESS FIRE**).
3. **Your name** (if FujiNet doesn't know it): **WHAT IS YOUR NAME?** — stick up/down a letter, the button adds it, the arrow at the end is done.
4. **A room.** **PICK A ROOM**: **1 BOT**, **2 BOTS**, **3 BOTS** seat robots with you, **HUMANS ONLY** waits for people. From the Lobby you go straight in.
5. **The waiting room.** The first person in is the **HOST**: stick left/right sets the rounds (**ROUNDS:**), the button or START starts (**PRESS FIRE TO START**).
6. **Play.** Walk with the stick; a button drops a bomb.

<img src="images/atari-5200-owners-shot-fb-room.png" width="320" alt="The waiting room">

| FujiBlast | |
|---|---|
| Stick | Walk; choose. |
| **Bottom** or **Top** | Drop a bomb; with the Glove, press again on your own bomb to throw it. |
| **START** | Start (the host); join; go on. |
| **#** or **PAUSE** | Sound off and on. |
| **\*** | Leave the room or the game; at the title, back to the FujiNet menu. |

**A round** lasts up to three minutes. You start with one bomb at a time and a two-square blast; a bomb goes off after 2½ seconds, its flames stopping at the first block each way. Flames knock out bombers and set off other bombs. **The last bomber standing** wins the round and a trophy (two going together: **DRAW**); after the host's rounds (1–9, 3 to start) the most trophies wins; a tie goes to **SUDDEN DEATH**. Now and then a bomb is a dud.

| Power-up | What it does |
|---|---|
| Fire | A longer blast, up to eight squares. |
| Bomb Up | One more bomb at a time, up to eight. |
| Speed | You walk faster. |
| Kick | Walk into a bomb and it slides away. |
| Glove | Press again on your own bomb to throw it three squares. |

## 19. FujiBarrage

<img src="images/atari-5200-owners-shot-bar-field.png" width="320" alt="Your turn"> <img src="images/atari-5200-owners-shot-bar-shop.png" width="320" alt="The shop">

An artillery game for up to ten tanks over FujiNet. Take turns setting your gun's angle and power and firing over the hills; the last tank standing wins the round. Damage and kills earn money for the shop between rounds. Robots take any seat a person does not.

### Quick Start

1. **Load it.** In the Game Lobby choose **FujiBarrage** and a room (straight to its waiting room), or load *apps.irata.online / fujibarrage / atari5200 / barrage.a52* (a 128K Super Cart).
2. **The title.** Press the bottom button (**PRESS FIRE**).
3. **Your name** (if FujiNet doesn't know it): **WHAT'S YOUR NAME?** — stick up/down a letter, the button or right takes it, left takes one back, the keypad's digits type themselves, START is done.
4. **A room.** **PICK A ROOM** lists people in each and the round it is playing.
5. **The waiting room.** The host presses the button to start; robots fill the seats (**FIRE STARTS (BOTS FILL)  0 SETTINGS**).
6. **The shop.** The stick moves, the button buys, left sells, START is done; it closes after 45 seconds.
7. **Your turn.** **YOUR TURN!** Stick left/right swings the gun, up/down sets the power, the button fires. The top of the screen shows the tank, angle, power, energy, weapon, wind and seconds left.

| FujiBarrage | |
|---|---|
| Stick left / right | Angle (hold to go faster). |
| Stick up / down | Power. |
| **Bottom** | Fire; buy; use an item; start. |
| **Top** | Next weapon; next settings page. |
| **#** | On your turn, the items line (beeps if you own none). |
| **START** | Done (shop, defence window). |
| **0** · **PAUSE** | The waiting room's settings · sound. |
| **\*** | Close the items line; otherwise leave the room. |

<img src="images/atari-5200-owners-shot-bar-aims.png" width="320" alt="Another tank aims">

**A round:** turns of 30 seconds until one tank is left. Ten rounds unless the host sets another number; the tank with the most round wins takes the game (**WINS THE GAME!**), the higher score breaking a tie. If anyone owns a defence computer, each round opens with 30 seconds to set up defences (**SET UP DEFENCES, START: DONE**). Fuel drives your tank (**DRIVE <>  FUEL**).

**The shop:** 33 weapons (missiles, nukes, MIRVs, napalm, rollers, drills, moles, dirt, lasers) and items (shields, deflectors, parachutes, fuel, guidance, batteries, the defence computer).

| Room | What is different |
|---|---|
| OPEN RANGE | The plain game. |
| BOUNCE HOUSE | Rubber walls. |
| WRAPAROUND | A shot off one side comes back on the other. |
| MAYHEM | Erratic walls, changing wind, everyone fires at once. |
| PEOPLE ONLY, PEOPLE MAYHEM | No robots: two people to start. |

The host's settings (**0**, the top button for the next page): **FIELD**, **WALLS** and **GAME**; stick up/down picks one, left/right changes it.

## 20. Maintaining Your FujiNet Cartridge

- Turn the console's POWER OFF before putting the cartridge in or taking it out. Do not force it.
- Do not push anything into the service holes. Push the memory card straight in; do not pry it.
- Use only a USB-C phone charger or a computer's USB port.
- Keep it dry and out of great heat; clean it with a soft, slightly damp cloth.

**New firmware** is announced at **fujinet.online**: one file, *fujinet-FUJIVERSAL-ATARI5200* and its version, loaded with the **FujiNet Flasher** over a USB-C cable in the top of the cartridge. Put the cartridge back and turn on: the network chip passes the new firmware to the game chip, so the first start may take a few seconds longer.

> **IMPORTANT:** Loading new firmware can clear the settings kept inside the cartridge. With a memory card in its slot, FujiNet keeps a copy of your hosts and WiFi settings on the card and puts them back. Without one, write them down first.

> **NOTE:** If a 128K game, M.U.L.E. or FujiBarrage never gets past a dark screen, load the newest firmware.

## 21. Troubleshooting Checklist

| Symptom | Probable cause and remedy |
|---|---|
| No picture | POWER not ON; cartridge not seated (OFF, push in firmly, ON); put in while ON. |
| Picture jumps when WiFi connects; menu starts over | A four-port console with no charger: plug a USB-C charger in before turning on, every time. A two-port: use one too. |
| The controller does nothing | Not in jack 1; plug not fully home. |
| My network is not listed | Too far away; 5 GHz only (FujiNet needs 2.4 GHz); hidden — use OTHER. |
| ?CONNECT FAILED / ?UNABLE TO CONNECT | Wrong password (PAUSE switches case); or set WiFi from a computer or the card. |
| A host shows nothing, ?HOST ERROR / ?OPEN ERROR | Name misspelled; server down; SD: no card or not FAT32. |
| ?NOT A CARTRIDGE IMAGE | Name not .A52 (rename a 5200 game's .BIN, .ROM or .CAR); not a 5200 game. |
| ?LOAD ERROR 01, 02, 03 | Over 128K; damaged; no matching kind ([Section 8](#8-loading-games)). |
| Garbled or rolling game | A PAL game; or try a .CFG. |
| A 128K game, M.U.L.E. or FujiBarrage stays dark | Older cartridge firmware: load the newest ([Section 20](#20-maintaining-your-fujinet-cartridge)). |
| Cannot get back to the menu | Turn the console OFF and ON. |
| Could not query Lobby / No games are online | Not on WiFi, or the Internet is down; START to look again. |
| Leaving a game says LOBBY NOT AVAILABLE | OFF and ON, then PLAY GAME LOBBY on HOST SLOTS. |
| NO ANSWER FROM / CONNECTION LOST (FujiBlast, FujiBarrage) | The server can't be reached: check WiFi, try later; after CONNECTION LOST it tries again by itself. |
| THE SERVER SAID NO, UPDATE FUJIBLAST / UPDATE FUJIBARRAGE | Your copy is older: load it again from the Lobby or apps.irata.online. |
| ?READ ERROR 01 / 02 | 01: the cartridge's two computers could not talk — OFF and ON. 02: FujiNet took too long — try again. |

Help: **fujinet.online** · **github.com/FujiNetWIFI** · **discord.gg/7MfFTvD**

## 22. Parts List

| | |
|---|---|
| Board | FujiNet-5200 Rev0 (`fujinet-hardware`, ATARI-5200/FujiNet-5200-Rev0) |
| Game chip | RP2354B (RP2350 with 2 MB flash) |
| Network chip | ESP32-S3-WROOM-1, 16 MB flash, 8 MB PSRAM |
| Bus buffer | 74HCT541 |
| WiFi | 802.11 b/g/n, 2.4 GHz |
| Memory card | microSD, push-push, FAT32 |
| USB | USB-C: power, and firmware loading (CP2102N) |
| Lights | status (white / orange); game (red) |
| Buttons | RESET; BOOTSEL, S3 EN, S3 BOOT (service) |
| Power | from the cartridge slot, or USB-C (always USB-C on a four-port console) |
| Consoles | CX5200, four-port and two-port; NTSC |
| Games | up to 128K; .A52 |
| Cartridge shell | two printed halves and a RESET plunger, 114 × 104.5 × 19.8 mm; 7 M3 × 16 countersunk screws |

## Quick Reference

| Screen | Stick or 2 4 6 8 | Bottom or # | Top or \* | PAUSE · START |
|---|---|---|---|---|
| SELECT NETWORK | choose | this one | skip WiFi | — · look again |
| Keyboard | move | type | erase | case · OK |
| HOST SLOTS | choose | open | WiFi | rename · INFO |
| Browser | choose; left/right page | open · load | up a folder | filter · copy |
| COPY TO … | choose | pick · open | cancel · back | — · copy here |
| 5 Card Stud, Hold'em | choose; your move | sit · move | menu | help or menu · move |
| Battleship | aim; move a ship | place · fire | turn a ship | menu · fire |
| Fujitzee | dice; the card | roll · keep · score | help | menu · list again |
| Fujirkle | dice; up ROLL, down BANK | roll · keep · bank | help | menu · menu |
| Game Lobby | choose; left: back | tables · join | back | name · refresh |
| M.U.L.E. | walk · choose · bid | the button | rub out; \* leave | — · end turn |
| FujiBlast | walk · choose | bomb (# sound) | bomb; \* leave | sound · start |
| FujiBarrage | aim · power | fire · buy (# items) | next weapon; \* leave | sound · done |
| Four-port 5200 | **USB-C charger in the cartridge before POWER ON, every time.** ||||
| Console POWER | OFF and ON: back to the FujiNet menu, from any game. ||||
| RESET key | In the menu, the same as \*; in a game, the game's own. ||||

---

*FujiNet is not affiliated with Atari. "Atari" and "5200" are trademarks of their owner; "M.U.L.E." and "RealSports Football" are trademarks of their owners. © 2026 the FujiNet Project, CC BY-SA 4.0.*
