# FujiNet ZX Spectrum Programming: the Programmer's Manual

*Preliminary edition, December 2026. The wiki edition of the PDF in `fujinet-manuals/zxspectrum/programmers-manual/`, made from the same sources by `make wiki`.*

## Introduction

This book is for the reader who has the FujiNet card working as the User's Manual
describes, and wants to write programs that use it: programs that read pages off the
internet, talk to servers, keep their files on the FujiNet, or drive the card itself. It
assumes you know Spectrum BASIC as Steven Vickers' book teaches it, and for the later
chapters some Z80 machine code or C.

It begins with BASIC. The **%** statements that the card adds to 48 BASIC can do a great deal
in a few lines: chapters 2 to 4 show them in programs, joining the Spectrum's streams to
the network and moving files. Chapters 5 to 8 go under the floor, to the card's ports and
its *mailbox*, through which a machine-code program can send the FujiNet any of its
commands. Chapter 9 does the same in C, with the FujiNet library, and chapter 10 shows the
card as a SpectraNet. Chapter 11 gathers up the card's other ports. The appendices list every
command the FujiNet answers, the ports and registers, and the reports.

Each chapter starts with a summary of what it covers and ends with exercises. Every program
is printed exactly as it was run, and the screens beside them are what it showed. The
programs talk to small servers the test rig set up on its own machine: where a program says
**127.0.0.1**, put a server of your own.

Numbers in machine-code listings are hexadecimal when they end in **h**, as **3E00h**; in BASIC
they are decimal, as the Spectrum wants them.

> **This is a preliminary edition**
>
> The FujiNet card for the ZX Spectrum is at its first revision, Rev0, and none has been built yet. Its firmware and its C library are being merged into FujiNet's own, and some of what this book describes may change on the way: the card's port numbers, its own commands, and how tapes and snapshots reach it. Where a part is still being settled, a note marked **Preliminary** says so.

## Chapter 1: The card in the Spectrum

**Summary**

- The 16K window over the ROM
- Pages and slots
- The ports 283Bh to 2C3Bh
- Traps
- Finding the card: **IN 10811**
- Models

The Z80 in a Spectrum can address 65536 bytes. The first 16384 of them, from 0000h to 3FFFh,
are the ROM; the screen and the system variables come next, at 4000h, and the rest is RAM
for programs. The FujiNet card plugs into the edge connector, where it sees every address
the Z80 puts out and every byte that goes by, and it can do one thing no ordinary interface
can: it can take the ROM's place.

### The window

When the card *pages in*, it holds the Spectrum's ROM off (with the /ROMCS line on the edge
connector, or on a +2A, +2B or +3 the two ROM enable lines) and answers every read from
0000h to 3FFFh itself. This 16K is the card's *window*. It is cut into four slots of 4K, and
each slot shows one 4K page of the card's own memory:

| Slot | Address | Shows |
|---|---|---|
| 0 | 0000h-0FFFh | the FujiNet ROM's first page |
| 1 | 1000h-1FFFh | the page last written to port 283Bh |
| 2 | 2000h-2FFFh | the page last written to port 293Bh |
| 3 | 3000h-3FFFh | the card's RAM, page C0h |

The pages are numbered as SpectraNet numbers its own, where the two overlap:

| Pages | Are |
|---|---|
| 00h-1Fh | the FujiNet ROM (or, in SpectraNet mode, SpectraNet's flash) |
| 20h-2Fh | CONFIG, which the ROM copies to RAM at 8000h to run |
| 40h-47h | SpectraNet mode's network chip |
| 48h | the *mailbox*: a program's way to the FujiNet (Chapter 5) |
| 50h-5Fh | the image the card was last sent: a cartridge, a snapshot or a tape |
| C0h-DFh | the card's RAM, 128K |

Only the RAM can be written like memory. The mailbox takes writes at a few addresses of its
own (Chapter 5), and the rest can only be read.
With the window paged out, all of this disappears and the Spectrum's own ROM is back.

### The ports

The card answers four I/O ports of its own. All four have 3Bh as their low byte, the block the
ZXI scheme sets aside for Spectrum interfaces, told apart by their high byte; the card
decodes all 16 bits, so nothing else answers them.

| Port | Decimal | Does |
|---|---|---|
| 283Bh | 10299 | OUT: the page for slot 1 |
| 293Bh | 10555 | OUT: the page for slot 2 |
| 2A3Bh | 10811 | OUT: bit 0 pages the window in (1) or out (0). IN: 160 (A0h), plus 1     while the window is in |
| 2C3Bh | 11323 | OUT: one character for the FujiNet's printer (Chapter 11) |

> **Preliminary.** These four port numbers have not yet been agreed with the people who keep the list of Spectrum ports. They may move before the card is sold; use the names in this book's include files, not the numbers, and a program will need only those changed.

A program finds out whether the card is there by reading port 2A3Bh. With the card it is 160
when the window is out; without it, the Spectrum reads whatever is floating on the bus. From
BASIC:

```
10 IF IN 10811<>160 THEN PRINT "No FujiNet card": STOP
```

(**IN** is **SYMBOL SHIFT** with **I** in extended mode.) A machine-code program can look further: with
the window in and page 48h in slot 2, the mailbox holds the letters "FN" at 2409h
(Chapter 5).

### Traps

The card watches the address of every instruction the Z80 fetches, and at a few addresses
it pages the window in by itself, just before the Z80 reads the instruction there. These
*traps* are how the card joins in with the ROM's own work without the ROM knowing:

| Address | What the card does there |
|---|---|
| 0008h | RST 8, the ROM's error restart: the card looks for a **%** statement before     BASIC calls it a mistake |
| 0038h | the frame interrupt, while a tape boots: the card types **LOAD ""** |
| 0066h | the NMI: the card's menu |
| 0556h | LD-BYTES, the ROM's tape loader: the card hands over the next block |
| 04C2h | SA-BYTES, the ROM's tape saver, after **%tapeout** |
| 3FF8h-3FFFh | calls into the card's channels (**%lprint**, **%open**) |

The window pages out again when the Z80 fetches the instruction at 007Ch, which in both the
card's ROM and the Spectrum's is a **RET**. So a trap's code ends by jumping to 007Ch, and it
returns to whoever called with the Spectrum's ROM back in place.

> **Preliminary.** The tape and snapshot traps belong to the part of the card being redesigned (User's Manual, chapter 4).

### Models

The card tells the Spectrums apart by the first bytes their ROMs give it at power on, and
remembers what it found. There are three kinds as far as it is concerned:

| Model | Machines |
|---|---|
| 1, 48K | 16K, 48K and Spectrum+: one ROM |
| 2, 128K | 128 and grey +2: two ROMs, paging at 7FFDh |
| 3, +3 | +2A, +2B and +3: four ROMs, paging at 7FFDh and 1FFDh |

A program can ask the card which it is (Chapter 7). On the 128K kinds the card follows
the program's own paging, so it knows which ROM is in and which RAM bank, and keeps out of
the way of a program that pages the ROM out altogether.

### What a program may touch

Nothing in this book needs anything but the ports above and the pages they show. A program
should leave the window as it found it (out, for any program BASIC runs), and leave slot 1
and slot 2 showing what they showed: the ROM's pages, unless it knows better. The card's RAM
from page C0h belongs to the ROM and its channels; the mailbox's page is everyone's, one
request at a time.

**Exercises**

1. Type **PRINT IN 10811** and see 160. Why is it not 161?
2. The card's RAM is 128K in 4K pages. How many pages is that, and does it agree with the     table?
3. Why must a trap's code leave by way of 007Ch rather than with a plain **RET** of its own?

## Chapter 2: % statements in programs

**Summary**

- **%info**, **%hosts**, **%host**, **%devices**, **%mount**, **%umount**, **%cat**
- **%boot**, **%config**, **%card**, **%time**, **%wifi**, **%scan**
- Expressions as arguments
- Reports

The User's Manual introduces the **%** statements one by one, typed on their own. They work
just the same in a program. BASIC checks a **%** statement's spelling when you enter the line,
as it checks any other, and puts the flashing `[?]` at a mistake; it carries the
statement out when the program reaches it.

Here is a program that gathers up what the FujiNet has, two screens of it:

*basic/survey.bas*

```
10 REM survey: what the FujiNet has
20 %info
30 PRINT
40 %hosts
50 PRINT '"Press a key."
60 PAUSE 0: CLS
70 %devices
80 PRINT
90 %cat 1,"/zx"
```

Lines 20, 40, 70 and 90 are statements the User's Manual showed you typed; line 60 waits
for a key between the two screens. Figure 1 and Figure 2 are what it
printed.

![Figure 1: survey, its first screen](images/zxspectrum-programmers-manual-basic-survey-1.png)  
*Figure 1: survey, its first screen*
![Figure 2: and its second](images/zxspectrum-programmers-manual-basic-survey.png)  
*Figure 2: and its second*

### The statements

Square brackets mark what may be left out. Where a statement takes a number or a string,
any expression will do: a variable, a sum, a slice of a string.

| Statement | Does |
|---|---|
| %info | prints the FujiNet's network settings and its version |
| %wifi | prints the network it is on and whether it is connected |
| %wifi s$,p$ | joins the network called s$ with password p$ |
| %scan | prints the networks the FujiNet can hear, with their signal |
| %time | prints the date and time |
| %hosts | prints the eight host slots |
| %host n,s$ | puts the name s$ in host slot n (1 to 8); "SD" is the microSD card |
| %cat [h[,p$]] | prints the folder p$ (else the top) of host h (else 1) |
| %devices | prints the eight device slots: slot, host, R or W, name |
| %mount d,h,p$ | puts the file p$ on host h in device slot d, read only |
| %umount d | empties device slot d |
| %boot [d] | loads device slot d (else 1) now |
| %config | resets into CONFIG |
| %card [n] | prints the card's settings, or sets them to n (Chapter 7) |

The rest, for streams and files, have chapters of their own: **%open** and **%close**
(Chapter 3); **%aload**, **%asave**, **%tapein**, **%tapeout** and **%snapdir**
(Chapter 4); and **%lprint** (Chapter 11).

### Where they work

The statements belong to 48 BASIC, on every model. On a 128 or grey +2 they work in 128
BASIC too, where the editor makes keywords of **CAT**, **LPRINT**, **OPEN #** and **CLOSE #** as you
type them: the card knows those as **%cat**, **%lprint**, **%open** and **%close**. On a +2A, +2B or
+3, +3 BASIC checks every line itself and reports a **%** statement as a mistake, so a program
that uses them must run in 48 BASIC.

The card's **%** statements setting must be on (it is, unless someone has turned it off), and
the card must not be in SpectraNet mode, where SpectraNet's own **%** statements take their
place.

### Reports

When a statement can't do what it was asked, it stops the program with a report, as BASIC's
own statements do. Spectrum BASIC has no way for a program to catch a report, so a program
that might meet one should look first where it can: **IN 10811** for the card
(Chapter 1), and **%hosts** or **%devices** before it trusts a slot.

| Report | Means |
|---|---|
| FujiNet not answering | the card can't reach the FujiNet |
| FujiNet refused | the FujiNet said no (a NAK): an empty host slot, a missing file, a     server that won't answer |
| No boot image | **%boot** found nothing in the slot the card could load |
| The card cannot boot it | the card refused the image (the wrong kind, or another model) |
| The card cannot reset | the card refused **%config** |
| Not a tape | **%tapein**'s slot holds something else |
| B Integer out of range | a slot, host or stream number out of its range |

**Exercises**

1. Write a program that asks for a host slot's number and a server's name, and puts the name     in the slot with **%host**.
2. Add a line to **survey** that stops with a message of its own when there is no card.
3. What does **%cat 2** print if host slot 2 is empty?

## Chapter 3: Streams on the network

**Summary**

- **%open #***s*,*u$*[,*mode*[,*trans*]]
- **PRINT #**, **INPUT #**,     **INKEY$ #**
- **%close #***s_
- N: names: HTTP, TCP, TNFS, SD
- Modes and translation

Spectrum BASIC already knows how to send its output to different places: **PRINT #2** goes to
the screen, **PRINT #3** to the printer, and the Interface 1 added streams for its network and
its RS232 socket. The card adds the FujiNet's network in the same way. **%open** joins one of
the streams 4 to 9 to a FujiNet *network device*, and from then on **PRINT #**, **INPUT #** and
**INKEY$ #** on that stream talk to whatever the device reached: a web page, a server on the
internet, a file.

### Opening a stream

```
%open #4,"N:HTTP://example.com/page.txt",4
```

joins stream 4 to the FujiNet's first network device, N1:, and has it fetch that page. The
stream's number picks the device: stream 4 is N1:, stream 5 is N2:, and so on up to stream 9
and N6:. The string is the device's name for what to reach; it starts with **N:**, then the way
to reach it, then where:

| Name | Reaches |
|---|---|
| `N:HTTP://host/path` | a web page; HTTPS for a secure one |
| `N:TCP://host:port` | a server, by a plain TCP connection |
| `N:TNFS://host/path` | a file on a FujiNet file server |
| `N:SD:///path` | a file on the microSD card (three strokes: no host) |

The number after it, the *mode*, says what the stream is for. Leave it out and it is 12.

| Mode | For |
|---|---|
| 4 | reading: a file, or a web page (HTTP GET) |
| 8 | writing: a file, or a web page (HTTP PUT) |
| 12 | both: a conversation with a TCP server, a file read and written; for HTTP, a GET     with the address left exactly as given |
| 13 | HTTP POST: what you write is sent, then the answer is read |

A last number, the *translation*, says what to do with the ends of lines. 3, the one used if
you leave it out, turns the network's CR LF into the Spectrum's ENTER as lines come in, and
ENTER into CR LF as they go out; 0 leaves every byte alone.

**%close #4** closes the device and takes the stream away again. The stream stays open until
then, even after the program stops; **%close** it when you have finished, or the device stays
busy.

### Reading a page

*basic/webget.bas*

```
10 REM webget: a page by HTTP
20 LET u$="N:HTTP://127.0.0.1:8096"
30 %open #4,u$+"/HELLO.TXT",4
40 INPUT #4;a$
50 PRINT a$
60 GO TO 40
```

Line 30 opens the page for reading. Line 40 reads it a line at a time into **a$**, as **INPUT
#** reads anything; line 50 prints it. At the end of the page, **INPUT #** stops the program
with "8 End of file", which here is how it should end. The stream is still open then, so
type **%close #4**. Figure 3 is what it showed, with the **%close** at the bottom.

![Figure 3: webget, at the end of its page](images/zxspectrum-programmers-manual-basic-webget.png)  
*Figure 3: webget, at the end of its page*

### A conversation

With mode 12 a stream works both ways. This program sends each line you type to a server,
and prints what the server sends back:

*basic/netcat.bas*

```
10 REM netcat: a line at a time
20 LET u$="N:TCP://127.0.0.1:8097"
30 %open #4,u$
40 INPUT "> ";l$
50 IF l$="" THEN GO TO 120
60 PRINT #4;l$
70 LET r$=INKEY$ #4
80 IF r$="" THEN GO TO 70
90 PRINT r$;
100 IF r$<>CHR$ 13 THEN GO TO 70
110 GO TO 40
120 %close #4
130 PRINT "Closed."
```

**PRINT #4;l$** at line 60 sends the line, with the ENTER that **PRINT** puts at its end turned
into CR LF. **INKEY$ #4** at line 70 takes one character the server has sent, or "" if there is
none yet, without waiting: so lines 70 to 100 take the answer a character at a time until its
ENTER. An empty line, at line 50, closes the stream. The server the book's rig used answers
each line in capitals (Figure 4).

![Figure 4: netcat, after one line](images/zxspectrum-programmers-manual-basic-netcat.png)  
*Figure 4: netcat, after one line*

A stream that the server has closed gives "" to **INKEY$ #** just as a quiet one does, so a
program that waits for an answer in a loop like lines 70 and 80 waits for ever if the server
goes away. **INPUT #** on a closed stream stops with "8 End of file". (Appendix D, F3.)

**Exercises**

1. Change **webget** to number the lines it prints.
2. What would **webget** do with **,4,0** at the end of line 30?
3. Make **netcat** give up after 500 empty tries of **INKEY$ #4** and close the stream.

## Chapter 4: Files and tapes

**Summary**

- **%asave ***u$* **CODE ***a*,*n_
- **%aload ***u$* **CODE ***a_
- **%tapein **[*d*]
- **%tapeout **[*u$*]
- **%snapdir ***u$*

**SAVE "name" CODE** and **LOAD "" CODE** move a block of memory to and from a cassette. The card
has two statements that do the same with a file on the FujiNet, straight away and with no
tape in between, and two that put the cassette itself on the FujiNet.

### Memory to a file and back

```
%asave "N:SD:///zx/screen.scr" CODE 16384,6912
```

writes the 6912 bytes from address 16384 (the screen and its colours) into the file
screen.scr in the folder zx on the SD card, making it or writing over it.

```
%aload "N:SD:///zx/screen.scr" CODE 16384
```

reads the whole file back into memory from address 16384. The file's name is an N: name, as
in Chapter 3, so it can be on a FujiNet server or a web page as well as the SD card,
as long as it can be read (for **%aload**) or written (for **%asave**). The card uses its last
network device, N8:, for these, so they don't disturb the streams.

This program draws a circle, saves the screen, clears it, and loads it back:

*basic/codesave.bas*

```
10 REM codesave: the screen to SD
20 LET f$="N:SD:///zx/circle.scr"
30 CLS : CIRCLE 128,88,60
40 PRINT "Saved on the FujiNet"
50 %asave f$ CODE 16384,6912
60 CLS
70 %aload f$ CODE 16384
80 IF NOT POINT (188,88) THEN STOP
90 PRINT AT 1,0;"and loaded back."
```

Line 80 checks that a dot of the circle is there again. Figure 5 shows the screen
at the end: the circle came back with the first line of print, and line 90 added the second.

![Figure 5: codesave, at its end](images/zxspectrum-programmers-manual-basic-codesave.png)  
*Figure 5: codesave, at its end*

### Tapes

**%tapein 2** makes the tape in device slot 2 the one the ROM's **LOAD**, **VERIFY** and **MERGE**
read, wound back to its start. After it, **LOAD ""** takes the next block straight from the
card, as it does when the card boots a tape. A program that comes on two tapes can load its
second part this way, and so does the book's test rig, which puts each BASIC program on a tape
in slot 2 and runs it with **%tapein 2** and **LOAD ""**.

**%tapeout "N:SD:///zx/work.tap"** is the other way round: every **SAVE** after it writes its
header and its data as blocks of a tape file there, until **%tapeout** on its own closes the
file. The card uses N7: for it. The file is an ordinary .tap, which **%tapein** or CONFIG can
load later, or any Spectrum emulator.

**%snapdir "N:SD:///zx/snaps/"** sets the folder in which the NMI menu saves its snapshots, as
SNAP001.SNA, SNAP002.SNA and so on (it starts as N:SD:///zx/). The folder must already be
there.

> **Preliminary.** **%tapein** and **%tapeout** belong to the part of the card being redesigned; they may change before the card is sold.

**Exercises**

1. Change **codesave** to save only the screen's colours, the 768 bytes from 22528.
2. Write a program that saves three different screens with **%asave**, then shows them in turn     with **%aload** and **PAUSE 100**.
3. What happens if you **SAVE** after **%tapeout** with no SD card in the FujiNet?

## Chapter 5: The mailbox

**Summary**

- **OUT** 293Bh: page 48h at 2000h
- **OUT** 2A3Bh: the window in and out
- Registers at 2500h, the request at 2700h
- SEQ and ACK SEQ
- The answer at 2000h

Everything the **%** statements do, they do by sending the FujiNet a *request* and reading its
*answer*, in the language every FujiNet card speaks, called FujiBus. A request names a
*device* (70h is the FujiNet itself, 71h to 78h its network devices N1: to N8:, 45h its clock),
a *command* for it, up to eight small numbers called *parameters*, and perhaps some *data*. The
FujiNet answers ACK (06h), with data of its own if the command has any, or NAK (15h) for no.
Appendix A lists every command.

A program on the Spectrum doesn't send a request itself. It writes it into the card's
*mailbox*, a page of the card's memory, and the card sends it and writes the answer back
there.

### Opening the mailbox

The mailbox is page 48h. To see it, a program puts it in slot 2, at 2000h, and pages the
window in:

```
        DI
        LD   BC,293Bh   ; slot 2's page
        LD   A,48h      ; the mailbox
        OUT  (C),A
        LD   BC,2A3Bh   ; the control port
        LD   A,1        ; the window in
        OUT  (C),A
```

Now 0000h to 3FFFh are the card's, with the mailbox at 2000h. The program must not call the
ROM while the window is in (it isn't there), and it should keep interrupts off: with the
window in, the frame interrupt would run the card's own 0038h, not the ROM's, and the ROM
would miss its keyboard scan. Writing 0 to port 2A3Bh puts the ROM back; then **EI**.

### The mailbox's layout

| Address | Holds |
|---|---|
| 2000h-23FFh | the answer's data, up to 1024 bytes |
| 2400h | ACK SEQ: the number of the last request answered |
| 2402h | 0 if the FujiNet answered; else the card's reason it didn't |
| 2403h | the answer: 06h ACK or 15h NAK |
| 2404h-2405h | the answer's length, low byte first |
| 2409h-240Ah | the letters "FN": the card is there |
| 2415h | not 0 while the card and the FujiNet are joined |
| 2420h | the model the card found (Chapter 1) |
| 2500h + *n_ | **write**: register *n_ |
| 2700h | **write**: each byte written is added to the request |

The rest of the page is the card's own news (Chapter 7). Reading 2700h or the
registers gives nothing useful; they are for writing.

### Sending a request

A request is put together in the registers and the bytes at 2700h:

| Register | Is |
|---|---|
| 05h | write 0 first: the request's bytes start again |
| 00h | the device |
| 01h | the command |
| 02h | how many parameters follow |
| 10h | SEQ: writing it sends the request |

Then, at 2700h, each parameter: its size in bytes (1, 2 or 4), then its value, low byte first.
After the last parameter come the data, if the command takes any. Last of all the program
writes the request's number, its *SEQ*, to register 10h, and the card sends it. When the
answer is in, the card copies the SEQ to 2400h, ACK SEQ. So the program waits for 2400h to
equal what it wrote, then looks at 2402h and 2403h, and finds the answer's data at 2000h.

The SEQ must be one more than the ACK SEQ the card holds now, going from 255 to 1 (never 0).
A program shouldn't count for itself: if it was stopped and run again, the card still
remembers the last number. It takes the ACK SEQ and adds one.

### The include file

All of this is in a few routines, which every machine-code program in this book includes:

*asm/fnzx.inc*

```asm
;============================================
; FNZX.INC -- the FujiNet card's mailbox
;============================================
FN_PAGEB EQU  293Bh     ; the page at 2000h
FN_CTRL  EQU  2A3Bh     ; 1: the window in
FN_MAIL  EQU  48h       ; the mailbox's page
FN_REPLY EQU  2000h     ; the answer
FN_ACK   EQU  2400h     ; the SEQ answered
FN_ERR   EQU  2402h     ; 0: it answered
FN_RCMD  EQU  2403h     ; 06h: it said ACK
FN_RLEN  EQU  2404h     ; the answer's length
FN_MAGIC EQU  2409h     ; "FN"
FN_REG   EQU  2500h     ; +n: register n
FN_TX    EQU  2700h     ; the request's bytes

; FNIN: the window in, interrupts off.
FNIN:   DI
        LD   BC,FN_PAGEB
        LD   A,FN_MAIL
        OUT  (C),A
        LD   BC,FN_CTRL
        LD   A,1
        OUT  (C),A
        RET

; FNOUT: the ROM back, interrupts on.
; Keeps the flags.
FNOUT:  LD   BC,FN_CTRL
        LD   A,0
        OUT  (C),A
        EI
        RET

; FNCMD: a request to device A, command
; E, with D parameters to follow.
FNCMD:  LD   HL,FN_REG+5
        LD   (HL),0     ; reg 5: TX restarts
        LD   L,0
        LD   (HL),A     ; reg 0: the device
        INC  L
        LD   (HL),E     ; reg 1: the command
        INC  L
        LD   (HL),D     ; reg 2: parameters
        RET

; FNBYTE: a parameter of one byte, A.
FNBYTE: LD   HL,FN_TX
        LD   (HL),1
        LD   (HL),A
        RET

; FNWORD: a parameter of two bytes, DE.
FNWORD: LD   HL,FN_TX
        LD   (HL),2
        LD   (HL),E
        LD   (HL),D
        RET

; FNCALL: send it and wait, up to 90 s.
; Z: an ACK, the answer at FN_REPLY.
FNCALL: LD   A,(FN_ACK)
        INC  A
        JR   NZ,FNC1
        INC  A          ; SEQ is never 0
FNC1:   LD   (FN_REG+10h),A
        LD   E,A
        LD   D,100      ; 100 x 0.9 s
        LD   BC,0
FNC2:   LD   A,(FN_ACK)
        CP   E
        JR   Z,FNC3
        DEC  BC
        LD   A,B
        OR   C
        JR   NZ,FNC2
        DEC  D
        JR   NZ,FNC2
        INC  D          ; NZ: no answer
        RET
FNC3:   LD   A,(FN_ERR)
        OR   A
        RET  NZ
        LD   A,(FN_RCMD)
        CP   06h
        RET
```

**FNIN** and **FNOUT** page the mailbox in and out. **FNCMD** starts a request (A the device, E the
command, D how many parameters), **FNBYTE** and **FNWORD** add a parameter of one or two bytes,
and **FNCALL** sends it and waits up to 90 seconds, a long time, which some commands need (a
network device's OPEN does a whole connection before it answers). It returns Z for an ACK.

The programs print with a second include, through the ROM's **RST 10h**, which prints the
character in A on the current stream:

*asm/print.inc*

```asm
;============================================
; PRINT.INC -- text through the ROM's RST 10h
;============================================
; PRS: the string at HL to its 0; HL after it.
PRS:    LD   A,(HL)
        INC  HL
        OR   A
        RET  Z
        RST  10h
        JR   PRS

; PRN: up to B characters at HL, to a 0.
PRN:    LD   A,(HL)
        OR   A
        RET  Z
        RST  10h
        INC  HL
        DJNZ PRN
        RET
```

### A first program

The FujiNet's command C4h, GET_ADAPTERCONFIG_EXTENDED, answers with 240 bytes: its network's
name, its own name, its addresses and so on, each as text at a fixed place in the answer
(Appendix A). This program asks for it and prints the parts:

*asm/fujiinfo.asm*

```asm
;============================================
; FUJIINFO -- the FujiNet's network settings,
; asked for by hand through the mailbox
;============================================
        ORG  32768

START:  LD   A,2
        CALL 1601h     ; print to the screen
        CALL FNIN
        LD   HL,(FN_MAGIC)
        LD   DE,4E46h   ; "FN"
        OR   A
        SBC  HL,DE
        JR   NZ,NOCARD
        LD   A,70h      ; the FujiNet device:
        LD   E,0C4h     ; its settings
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        JR   NZ,NOANS
        LD   HL,FN_REPLY
        LD   DE,BUF
        LD   BC,240
        LDIR            ; keep it in RAM
        CALL FNOUT
        LD   HL,FIELDS
SHOW:   LD   A,(HL)
        OR   A
        RET  Z          ; back to BASIC
        CALL PRS        ; the field's name
        LD   E,(HL)     ; where it is
        INC  HL
        LD   B,(HL)     ; how long it can be
        INC  HL
        PUSH HL
        LD   HL,BUF
        LD   D,0
        ADD  HL,DE
        CALL PRN
        LD   A,13
        RST  10h
        POP  HL
        JR   SHOW

NOCARD: CALL FNOUT
        LD   HL,M_CARD
        JP   PRS
NOANS:  CALL FNOUT
        LD   HL,M_ANS
        JP   PRS

M_CARD: DEFB "No FujiNet card.",13,0
M_ANS:  DEFB "No answer.",13,0

; name, offset in the answer, length
FIELDS: DEFB "FujiNet  ",0,125,15
        DEFB "SSID     ",0,0,23
        DEFB "Hostname ",0,33,23
        DEFB "IP       ",0,140,16
        DEFB "Gateway  ",0,156,16
        DEFB "DNS      ",0,188,16
        DEFB "Netmask  ",0,172,16
        DEFB "MAC      ",0,204,18
        DEFB 0

        INCLUDE "fnzx.inc"
        INCLUDE "print.inc"

BUF:    DEFS 240
```

It checks for "FN" first, so on a Spectrum without the card it says so rather than waiting
90 seconds. It copies the answer out of the mailbox before paging it out, since the ROM's
**RST 10h** is needed to print and the mailbox is then out of sight. **FIELDS** is a table of
each part's name, where it starts in the answer and how long it can be. Figure 6
is the result.

![Figure 6: fujiinfo](images/zxspectrum-programmers-manual-asm-fujiinfo.png)  
*Figure 6: fujiinfo*

The book's machine-code programs were assembled with z88dk's assembler, z88dk-z80asm, and
put on a tape with a short BASIC loader (**CLEAR 32767: LOAD "" CODE: RANDOMIZE USR 32768**),
which CONFIG then loaded from slot 1. Any Z80 assembler will do; the only rule is the one for
any machine code called from BASIC: leave the IY register alone, and return with **RET**.

**Exercises**

1. Change **fujiinfo** to print the FujiNet's version only.
2. The FujiNet's command DAh, GET_DEVICE_FULLPATH (Appendix A), takes one parameter, a slot     number from 0. Write a program that prints the full name of the file in slot 1.
3. What would happen if **fujiinfo** printed straight out of the mailbox, without copying the     answer to **BUF**?

## Chapter 6: The network by hand

**Summary**

- OPEN 4Fh (**O**)
- STATUS 53h (**S**)
- READ 52h (**R**)
- WRITE 57h (**W**)
- CLOSE 43h (**C**)
- One **HALT** a loop

The streams of Chapter 3 are the card's ROM using a network device on your behalf. A
machine-code program can use one directly, with five commands whose letters are their codes:

| Command | Parameters | Does |
|---|---|---|
| OPEN 4Fh, "O" | mode, translation | opens the N: name sent as the data, ending in 0 |
| STATUS 53h, "S" | none | answers 4 bytes: how many are waiting (2 bytes), 1 if still     connected, and an error number |
| READ 52h, "R" | length (2 bytes) | answers up to that many bytes |
| WRITE 57h, "W" | length (2 bytes) | sends that many bytes, the data |
| CLOSE 43h, "C" | none | closes it |

The mode and translation are the numbers **%open** takes (Chapter 3). The device is 71h
for N1:, up to 78h for N8:; a program that shares the Spectrum with the card's own **%**
statements should use N1: to N6: only, since the card keeps N7: and N8: for its files.

### netcat

This program joins the keyboard and the screen to a TCP server: what you type goes to the
server a key at a time, and what the server sends appears on the screen. BREAK ends it.

*asm/netcat.asm*

```asm
;============================================
; NETCAT -- keys to a TCP server, its answers
; to the screen; BREAK ends it
;============================================
        ORG  32768
N1      EQU  71h        ; the first N: device
FLAGS   EQU  5C3Bh
LAST_K  EQU  5C08h

START:  LD   A,2
        CALL 1601h      ; print to the screen
        CALL FNIN
        LD   A,N1
        LD   E,'O'      ; OPEN
        LD   D,2
        CALL FNCMD
        LD   A,12       ; read and write
        CALL FNBYTE
        LD   A,3        ; CR LF to ENTER
        CALL FNBYTE
        LD   HL,URL
URL1:   LD   A,(HL)
        LD   (FN_TX),A
        INC  HL
        OR   A
        JR   NZ,URL1
        CALL FNCALL
        CALL FNOUT
        JP   NZ,FAIL
        LD   HL,M_OPEN
        CALL PRS

LOOP:   HALT            ; a frame: keys read
        CALL 1F54h      ; BREAK-KEY
        JP   NC,QUIT
        LD   HL,FLAGS
        BIT  5,(HL)     ; a new key?
        JR   Z,POLL
        RES  5,(HL)
        LD   A,(LAST_K)
        CALL SEND
POLL:   CALL FNIN
        LD   A,N1
        LD   E,'S'      ; STATUS
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        JP   NZ,LOST
        LD   A,(FN_REPLY+2)
        OR   A          ; still connected?
        JP   Z,LOST
        LD   DE,(FN_REPLY)
        LD   A,D        ; bytes waiting
        OR   E
        JR   Z,IDLE
        LD   A,D
        OR   A
        JR   Z,READ
        LD   DE,255     ; 255 at most
READ:   LD   A,N1
        LD   E,'R'      ; READ
        LD   D,1
        PUSH DE
        CALL FNCMD
        POP  DE
        CALL FNWORD
        CALL FNCALL
        JP   NZ,LOST
        LD   A,(FN_RLEN)
        OR   A
        JR   Z,IDLE
        PUSH AF         ; how many came
        LD   C,A
        LD   B,0
        LD   HL,FN_REPLY
        LD   DE,BUF
        LDIR
        CALL FNOUT
        POP  BC
        LD   HL,BUF
SHOW:   LD   A,(HL)
        CP   10         ; a line feed: nothing
        CALL NZ,10h
        INC  HL
        DJNZ SHOW
        JR   LOOP
IDLE:   CALL FNOUT
        JR   LOOP

; SEND: the key in A, if it can be sent.
SEND:   CP   13
        JR   Z,SEND1
        CP   32
        RET  C
        CP   128
        RET  NC
SEND1:  PUSH AF
        CALL FNIN
        LD   A,N1
        LD   E,'W'      ; WRITE
        LD   D,1
        CALL FNCMD
        LD   DE,1       ; one byte
        CALL FNWORD
        POP  AF
        LD   (FN_TX),A
        CALL FNCALL
        JP   FNOUT

QUIT:   CALL 1F54h      ; BREAK let go?
        JR   NC,QUIT
        CALL FNIN
        LD   A,N1
        LD   E,'C'      ; CLOSE
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        CALL FNOUT
        LD   HL,M_DONE
        JP   PRS
LOST:   CALL FNOUT
FAIL:   LD   HL,M_FAIL
        JP   PRS

URL:    DEFB "N:TCP://127.0.0.1:8097",0
M_OPEN: DEFB "Connected. BREAK ends.",13,0
M_DONE: DEFB 13,"Closed.",13,0
M_FAIL: DEFB 13,"No connection.",13,0

        INCLUDE "fnzx.inc"
        INCLUDE "print.inc"

BUF:    DEFS 255
```

After the OPEN, the program goes round one loop for ever. It waits for a frame with **HALT**,
so that the ROM's interrupt reads the keyboard; it looks for BREAK with the ROM's
BREAK-KEY routine at 1F54h; and if the ROM has seen a new key (bit 5 of FLAGS) it sends it
with **SEND**. Then it asks STATUS how many bytes are waiting, and if there are any, READs up to
255 and prints them, leaving out the line feeds. When STATUS says the connection has gone, or
BREAK is pressed, it CLOSEs and returns to BASIC. Figure 7 shows it after one
line, the server answering in capitals.

![Figure 7: netcat, in machine code](images/zxspectrum-programmers-manual-asm-netcat.png)  
*Figure 7: netcat, in machine code*

### One HALT a loop

The **HALT** at **LOOP** matters. While the window is in, the frame interrupt can't reach the
ROM's keyboard scan, and a program that talks to the card all the time keeps the window in a
good part of every frame. Without the **HALT**, the ROM misses keys now and then, and the
characters never reach the server. One **HALT** a time round the loop, with the window out and
interrupts on, gives the ROM its frame. (Appendix D, F2.)

**Exercises**

1. Change **netcat** to send a whole line at once, when ENTER is pressed.
2. STATUS's fourth byte is an error number. Print it when the connection goes.
3. Why does **netcat** ask for at most 255 bytes, when the mailbox can take 1024?

## Chapter 7: The card's own commands

**Summary**

- The card's news at 2406h-2437h
- Registers 14h-1Dh
- RESET, SETTINGS
- Fetching and booting an image
- The tape and snapshot commands

Most requests go through the card to the FujiNet. A few are for the card itself: what model
it found, its settings, and the resets that load programs. These don't use FujiBus; they have
registers of their own in the mailbox, and the card answers them at once.

### The card's news

The card keeps these up to date in the mailbox, for any program to read with the window in:

| Address | Holds |
|---|---|
| 2406h | fetching an image: 0 idle, 1 under way, 2 ready, 80h failed |
| 2407h | how far it has got, 0 to 100 per cent |
| 2408h | why it failed |
| 2420h | the model: 1 48K, 2 128K, 3 +3; 0 not yet known |
| 2421h | the image it holds: 0 none, 1 cartridge, 2 snapshot, 3 tape |
| 2422h | the machine the image needs |
| 2430h | its settings: 1 % statements, 2 ZX Printer, 4 Kempston, 8 SpectraNet |
| 2431h | the settings its switches hold off |
| 2434h | counts the Spectrum's resets |
| 2435h-2437h | the last values written to 7FFDh, 1FFDh and the border |

The last three are there because the Spectrum can't read them back: a program that wants to
know which 128K bank is in, or the border's colour, can ask the card.

### Sending the card a command

| Register | Is |
|---|---|
| 14h-1Bh | the command's arguments, 0 to 7 |
| 1Ch | the command |
| 1Dh | its SEQ: writing it sends the command |

As with FujiBus, the arguments and the command go in first, and writing the SEQ sends it. The
card answers by copying the SEQ to 2423h, with 0 at 2424h if it did the command or a reason
if not:

| 2424h | Means |
|---|---|
| 0 | done |
| 1 | no such command |
| 2 | no image, or not that kind |
| 3 | the image needs another Spectrum |
| 4 | the end of the tape |
| 5 | too big for the card |

The card's commands are numbered from 1:

| No. | Command | Does |
|---|---|---|
| 1 | RESET *t_ | resets the Spectrum into BASIC (*t* 0), CONFIG (1) or the image the card     holds (2); refused with 2 or 3 if that can't be |
| 2 | SETTINGS *on, off_ | turns on the settings in *on* and off those in *off*, and keeps     them while the card is off |
| 3 | TAPE_NEXT *flag, skip_ | the tape's next block into the pages from 50h |
| 4 | TAPE_REWIND | the tape back to its start |
| 5 | SNAP_STATE | the snapshot's registers and list of banks into the pages from 50h |
| 6 | SNAP_BANK *n_ | the snapshot's bank *n* into the pages from 50h |
| 7 | TRAPS *on, off_ | turns the card's traps on or off |

Commands 3 to 7 are the card's ROM's own, for loading tapes and putting snapshots back; a
program has little need of them, and how they work may change (they are part of what is
being redesigned). RESET and SETTINGS are the useful ones. **%card n** in BASIC is SETTINGS, with
*on* = *n* and *off* = the rest.

### cardinfo

This program reads the card's model, its settings and what is held off, and then sends
SETTINGS with nothing to change, to show the handshake:

*asm/cardinfo.asm*

```asm
;============================================
; CARDINFO -- the card's own news from the
; mailbox, and one of its own commands
;============================================
        ORG  32768
C_ARG   EQU  FN_REG+14h ; arguments 0-7
C_CMD   EQU  FN_REG+1Ch ; the card command
C_SEQ   EQU  FN_REG+1Dh ; writing it: send
C_ACK   EQU  2423h      ; the SEQ it did
C_ERR   EQU  2424h      ; 0: it did it
MODEL   EQU  2420h      ; 1 48K, 2 128K, 3 +3
SETS    EQU  2430h      ; its settings
FORCED  EQU  2431h      ; those held off

START:  LD   A,2
        CALL 1601h      ; print to the screen
        CALL FNIN
        LD   HL,(FN_MAGIC)
        LD   DE,4E46h   ; "FN"
        OR   A
        SBC  HL,DE
        JR   NZ,NOCARD
        LD   A,(MODEL)
        LD   (V_MOD),A
        XOR  A          ; SETTINGS: turn on
        LD   (C_ARG),A  ; nothing, and turn
        LD   (C_ARG+1),A ; nothing off
        LD   A,2
        LD   (C_CMD),A
        LD   A,(C_ACK)
        INC  A
        LD   E,A
        LD   (C_SEQ),A  ; send it
        LD   BC,0
WAIT:   LD   A,(C_ACK)
        CP   E
        JR   Z,DONE
        DEC  BC
        LD   A,B
        OR   C
        JR   NZ,WAIT
        DEC  A          ; FFh: no answer
        JR   DONE1
DONE:   LD   A,(C_ERR)
DONE1:  LD   (V_ERR),A
        LD   A,(SETS)
        LD   (V_SETS),A
        LD   A,(FORCED)
        LD   (V_FORC),A
        CALL FNOUT
        LD   HL,M_MOD
        LD   A,(V_MOD)
        CALL SHOW
        LD   A,(V_SETS)
        CALL SHOW
        LD   A,(V_FORC)
        CALL SHOW
        LD   A,(V_ERR)
; SHOW: the text at HL, then A in decimal.
SHOW:   PUSH AF
        CALL PRS
        POP  AF
        PUSH HL
        CALL 2D28h      ; STACK-A
        CALL 2DE3h      ; PRINT-FP
        LD   A,13
        RST  10h
        POP  HL
        RET

NOCARD: CALL FNOUT
        LD   HL,M_CARD
        JP   PRS

M_MOD:  DEFB "Model         ",0
        DEFB "Settings      ",0
        DEFB "Forced off    ",0
        DEFB "SETTINGS said ",0
M_CARD: DEFB "No FujiNet card.",13,0
V_MOD:  DEFB 0
V_SETS: DEFB 0
V_FORC: DEFB 0
V_ERR:  DEFB 0

        INCLUDE "fnzx.inc"
        INCLUDE "print.inc"
```

**SHOW** prints a number with the ROM's own STACK-A and PRINT-FP. The four results end up in
**V_MOD** and the rest before the window goes out, since the ROM is needed to print them.
Figure 8 is what it printed on a 48K.

![Figure 8: cardinfo](images/zxspectrum-programmers-manual-asm-cardinfo.png)  
*Figure 8: cardinfo*

### Loading a program from a program

CONFIG loads a program in four steps, and any program can do the same:

1. FujiBus command F9h, MOUNT_HOST, readies the host slot the file is on.
2. FujiBus command E2h, SET_DEVICE_FULLPATH, puts the file's name in device slot 1 (slot 0 to
  FujiBus, which counts from 0).
3. FujiBus command F8h, MOUNT_IMAGE, on slot 0: the FujiNet opens the file and, since slot
  1's file is a Spectrum program, sends it to the card. 2406h goes to 1 while it comes, then
  to 2 when the card has it all, or to 80h if not.
4. The card's command RESET 2: the Spectrum resets and the card starts the program.

Chapter 9 does exactly this in C, and the library's **fuji_zx_reset()** is RESET.

> **Preliminary.** The image the card holds, and the commands that read it, are being redesigned with the card's tapes and snapshots.

**Exercises**

1. Write a program that resets the Spectrum into CONFIG with the card's RESET command.
2. Turn the Kempston joystick off from machine code, then back on.
3. Use 2435h to print which RAM bank a 128K program has paged in at C000h.

## Chapter 8: Cartridges that use the FujiNet

**Summary**

- The cartridge's 16K at 0000h
- Its own interrupt and NMI
- Printing with no ROM
- The mailbox in slot 2
- The clock device, 45h

The Interface 2 took a 16K cartridge in place of the Spectrum's ROM, and the Spectrum started
it the moment it was switched on. The card does the same with a `.rom` file in slot 1
(User's Manual, chapter 4). But a cartridge on the card can do what no Interface 2 cartridge
could: talk to the FujiNet, through the same mailbox as any other program.

### What a cartridge has

When the card starts a cartridge, the cartridge's 16K is the card's window, paged in for good:
its four slots show the image's four 4K pages. There is no ROM, so the cartridge has the
whole machine to itself, and must bring everything with it:

- its own start at 0000h, where the Z80 begins;
- its own interrupt routine at 0038h, if it uses interrupts (if only to wake a **HALT**), and
  its own NMI routine at 0066h: the card's NMI button sends the NMI straight to it;
- its own stack, somewhere in RAM above 4000h;
- its own printing, since **RST 10h** is the ROM's.

The card's ports work just as they do for any program, so a cartridge can put the mailbox in
slot 2. That hides 2000h to 2FFFh of the cartridge itself while the mailbox is there, so a
cartridge that uses the FujiNet keeps its code below 2000h, or pages the mailbox in only
when it needs it and puts its own page (52h, for 2000h) back after.

### A clock

The FujiNet's clock device, 45h, sets itself from the internet. Its command 49h ("I") answers
with the local date and time as text. This cartridge asks for it once a second and prints it:

*asm/clock.asm*

```asm
;============================================
; CLOCK -- an Interface 2 cartridge that asks
; the FujiNet the time, once a second
;============================================
        ORG  0
        DI
        JP   START
        DEFS 38h-$,0FFh
        EI              ; IM 1: wakes the HALT
        RET
        DEFS 66h-$,0FFh
        RETN

START:  LD   SP,8000h
        IM   1
        CALL CLS
        LD   HL,M_HEAD
        CALL PRS
        LD   BC,FN_PAGEB
        LD   A,FN_MAIL  ; the mailbox: 2000h
        OUT  (C),A
        LD   BC,FN_CTRL
        LD   A,1        ; the window in
        OUT  (C),A
        EI
TICK:   LD   A,45h      ; the clock device:
        LD   E,'I'      ; local time, ISO 8601
        LD   D,0
        CALL FNCMD
        CALL FNCALL
        JR   NZ,NOANS
        LD   DE,0200h   ; row 2, column 0
        CALL AT
        LD   HL,FN_REPLY
        LD   A,(FN_RLEN)
        LD   B,A
        CALL PRN
PAUSE:  LD   B,50       ; a second of frames
WAIT:   HALT
        DJNZ WAIT
        JR   TICK

NOANS:  LD   DE,0200h
        CALL AT
        LD   HL,M_NOANS
        CALL PRS
        JR   PAUSE

M_HEAD: DEFB "FujiNet clock",0
M_NOANS: DEFB "No answer.",0

        INCLUDE "fnzx.inc"
        INCLUDE "cartscr.inc"
FONT:   INCLUDE "font.inc"
        IF   $ > 2000h
        ERROR "code past 2000h"
        ENDIF
```

The interrupt routine at 0038h is just **EI** and **RET**: all it is for is to wake the **HALT** at
**WAIT** fifty times a second. The mailbox goes into slot 2 once, at **START**, and stays, since
nothing of the cartridge is above 2000h (the **IF** at the end makes sure). The printing comes
from an include of its own, which draws each character from a font kept in the cartridge;
the book's copy uses the FujiNet ROM's font.

*asm/cartscr.inc*

```asm
;============================================
; CARTSCR.INC -- a cartridge's own printing:
; no ROM is there to do it
;============================================
CCOL    EQU  7F00h      ; the print position
CROW    EQU  7F01h

; CLS: the screen white, the position 0,0.
CLS:    LD   HL,4000h
        LD   DE,4001h
        LD   BC,1800h
        LD   (HL),0
        LDIR            ; no dots
        LD   (HL),38h   ; black on white
        LD   BC,2FFh
        LDIR
        LD   DE,0
; AT: the position to row D, column E.
AT:     LD   (CCOL),DE
        RET

; PRC: the character in A at the position.
PRC:    PUSH HL
        PUSH DE
        PUSH BC
        SUB  20h
        LD   L,A
        LD   H,0
        ADD  HL,HL
        ADD  HL,HL
        ADD  HL,HL
        LD   DE,FONT
        ADD  HL,DE
        EX   DE,HL      ; DE: its 8 rows
        LD   HL,(CCOL)  ; H row, L column
        LD   A,H
        AND  18h        ; the screen's third
        OR   40h
        LD   B,A
        LD   A,H
        AND  7          ; the row in it
        RRCA
        RRCA
        RRCA
        OR   L
        LD   L,A
        LD   H,B        ; HL: its top byte
        LD   B,8
PRC1:   LD   A,(DE)
        LD   (HL),A
        INC  DE
        INC  H          ; the next row down
        DJNZ PRC1
        LD   HL,CCOL
        INC  (HL)
        POP  BC
        POP  DE
        POP  HL
        RET

; PRS: the string at HL to its 0.
PRS:    LD   A,(HL)
        INC  HL
        OR   A
        RET  Z
        CALL PRC
        JR   PRS

; PRN: B characters at HL.
PRN:    LD   A,(HL)
        CALL PRC
        INC  HL
        DJNZ PRN
        RET
```

Figure 9 is the cartridge running.

![Figure 9: The clock cartridge](images/zxspectrum-programmers-manual-asm-clock.png)  
*Figure 9: The clock cartridge*

### Making the .rom

A cartridge is assembled to start at 0000h and padded to exactly 16384 bytes. The book's was
assembled with z88dk-z80asm and padded with the firmware's **mkcart.py**; any assembler that
can write a plain binary will do. Put the .rom on the SD card or a server, put it in slot 1
with CONFIG, and leave CONFIG with BREAK.

**Exercises**

1. Change **clock** to show only the time, not the date. (The answer looks like     2026-12-15T18:30:10+0000.)
2. Add a key to the clock: ENTER makes it ask the clock device for UTC instead (command 5Ah).     With no ROM, the cartridge must read the keyboard itself, with **IN** from port FEh.
3. Why doesn't the clock need **DI** before it uses the mailbox?

## Chapter 9: C, with the FujiNet library

**Summary**

- **zcc +zx**
- **fuji_get_host_slots**, **fuji_open_directory_filter**
- **fuji_mount_disk_image**, **fuji_zx_reset**
- **network_open**, **network_json_query**
- **network_status**, **network_read_nb**, **network_write**

FujiNet's C library, fujinet-lib, gives every computer FujiNet serves the same calls: the
*fuji* calls for host and device slots, and the *network* calls for N: devices. Its
**zxspectrum** target does them through the card's mailbox, exactly as Chapter 5 did by
hand, and adds a few calls of the card's own. The C compiler is z88dk's.

> **Preliminary.** The library's **zxspectrum** target is still being merged into fujinet-lib, and it may change on the way.

### Building

With z88dk installed and fujinet-lib built for the Spectrum (**make zxspectrum**), a program
compiles to a tape with one line:

```
zcc +zx -create-app -O2 -I$FNLIB/include \
  -I$FNLIB/bus/zxspectrum prog.c \
  -L$FNLIB/r2r/zxspectrum \
  -lfujinet.zxspectrum.lib -lndos -o prog.bin
```

**-create-app** makes prog.tap, with a BASIC loader, ready for CONFIG. The library's name needs
its **.lib** on the end, or zcc says it can't find it. z88dk's own console prints in 64 columns,
in half-width characters, as the screens in this chapter show.

### Slots, folders and booting

This program lists the host slots, then the tapes in a folder of the first host, and puts the
one you choose in slot 1 and loads it, as CONFIG would:

*c/mounter.c*

```c
/* mounter.c -- the host slots, the tapes on
   the first host, and the one chosen put in
   slot 1 and booted */
#include <stdio.h>
#include <string.h>
#include <fujinet-fuji.h>
#include <fujinet-zxspectrum.h>

#define DIR "/zx/run/"

static HostSlot hosts[8];
static char names[9][33];
static char path[MAX_FILENAME_LEN];

int main(void)
{
  uint8_t i, n, k, state;

  if (!fuji_zx_present()) {
    printf("No FujiNet card.\n");
    return 1;
  }
  fuji_get_host_slots(hosts, 8);
  printf("\fHost slots\n");
  for (i = 0; i < 8; i++)
    printf(" %u %s\n", i + 1,
           hosts[i][0] ? (char *) hosts[i]
                       : "-");

  printf("\nTapes in %s%s\n", hosts[0], DIR);
  fuji_mount_host_slot(0);
  fuji_open_directory_filter(0, DIR,
                             "*.tap");
  for (n = 0; n < 9; n++) {
    fuji_read_directory(32, 0, names[n]);
    if (names[n][1] == FUJI_DIR_EOF)
      break;               /* the end */
    printf(" %u %s\n", n + 1, names[n]);
  }
  fuji_close_directory();
  if (!n)
    return 1;

  printf("Which one? ");
  do
    k = getk() - '1';
  while (k >= n);
  printf("%s\n", names[k]);

  strcpy(path, DIR);
  strcat(path, names[k]);
  fuji_set_device_filename(
    FUJI_DISK_MODE_READ, 0, 0, path);
  /* slot 1's image goes to the card */
  fuji_mount_disk_image(0,
                        FUJI_DISK_MODE_READ);
  do
    state = fuji_zx_boot_state();
  while (state == FUJI_ZX_BOOT_XFER);
  if (state != FUJI_ZX_BOOT_READY) {
    printf("The card can't boot it.\n");
    return 1;
  }
  printf("Booting it.\n");
  fuji_zx_reset(FUJI_ZX_RESET_BOOT);
  return 1;                /* not reached */
}
```

**fuji_open_directory_filter()** lists only names that match ***.tap**. Each
**fuji_read_directory()** gives one name, and the list ends with a name whose second byte is
7Fh, **FUJI_DIR_EOF**. Then **fuji_set_device_filename()** and **fuji_mount_disk_image()** on slot 0
(device slot 1) have the FujiNet send the tape to the card, and **fuji_mount_disk_image()**
returns only when the card has all of it. The loop on **fuji_zx_boot_state()** makes sure it
arrived, and **fuji_zx_reset(FUJI_ZX_RESET_BOOT)** resets the Spectrum into it: the program never
gets past that line.

![Figure 10: mounter, waiting for a choice](images/zxspectrum-programmers-manual-c-mounter-1.png)  
*Figure 10: mounter, waiting for a choice*

Choosing 1 there loaded Chapter 5's **fujiinfo**, whose screen is Figure 6.

### A page of JSON

Many services on the internet answer in JSON. The FujiNet can take a JSON answer apart itself,
so that a Spectrum program asks only for the values it wants, by their path:

*c/weather.c*

```c
/* weather.c -- the weather, from a JSON
   page, through the N: device's parser */
#include <stdio.h>
#include <fujinet-network.h>

#define URL "N:HTTP://127.0.0.1:8096" \
            "/weather.json"

static char value[64];

/* The value at path, or "?" */
static char *get(char *path)
{
  if (network_json_query(URL, path,
                         value) < 1)
    return "?";
  return value;
}

static void show(char *name, char *path,
                 char *units)
{
  printf("%-12s%s ", name, get(path));
  printf("%s\n", get(units));
}

int main(void)
{
  if (network_open(URL, OPEN_MODE_HTTP_GET,
                   OPEN_TRANS_NONE)
      || network_json_parse(URL)) {
    printf("No weather.\n");
    return 1;
  }
  printf("\fWeather for %s\n", get("/place"));
  printf("at %s\n\n", get("/current/time"));
  show("Temperature",
       "/current/temperature_2m",
       "/current_units/temperature_2m");
  show("Wind", "/current/wind_speed_10m",
       "/current_units/wind_speed_10m");
  show("Humidity",
       "/current/relative_humidity_2m",
       "/current_units/relative_humidity_2m");
  network_close(URL);
  return 0;
}
```

**network_open()** fetches the page, **network_json_parse()** has the FujiNet read it as JSON,
and each **network_json_query()** returns the value at a path such as
**/current/temperature_2m** as text. Figure 11 is the result for the book's test page,
which was a copy of an answer from a weather service.

![Figure 11: weather](images/zxspectrum-programmers-manual-c-weather.png)  
*Figure 11: weather*

### netcat again

The same program as Chapter 6's, in C:

*c/netcat.c*

```c
/* netcat.c -- keys to a TCP server, its
   answers to the screen; BREAK ends it */
#include <stdio.h>
#include <intrinsic.h>
#include <arch/z80.h>
#include <fujinet-network.h>

#define URL "N:TCP://127.0.0.1:8097"

static uint8_t buf[255];

/* CAPS SHIFT and SPACE held: BREAK */
static int brk(void)
{
  return !(z80_inp(0xFEFE) & 1)
      && !(z80_inp(0x7FFE) & 1);
}

int main(void)
{
  uint16_t bw;
  uint8_t c, err;
  int16_t n, i;
  int key;

  if (network_open(URL, OPEN_MODE_RW,
                   OPEN_TRANS_CRLF)) {
    printf("No connection.\n");
    return 1;
  }
  printf("\fConnected. BREAK ends.\n");
  while (!brk()) {
    intrinsic_halt();      /* the ROM reads */
    key = getk();          /* the keys: 0 */
    if (key == '\n')
      key = 13;            /* ENTER */
    if (key == 13 || key >= 32 && key < 128) {
      c = key;
      network_write(URL, &c, 1);
    }
    if (network_status(URL, &bw, &c, &err)
        || !c)
      break;               /* it closed */
    if (!bw)
      continue;
    n = network_read_nb(URL, buf,
                        bw > 255 ? 255 : bw);
    for (i = 0; i < n; i++)
      putchar(buf[i] == 13 ? '\n' : buf[i]);
  }
  network_close(URL);
  printf("\nClosed.\n");
  while (brk())
    ;                      /* BREAK let go */
  return 0;
}
```

**network_status()** says how many bytes are waiting and whether the connection is still
there; **network_read_nb()** reads what is waiting without waiting for more. The
**intrinsic_halt()** at the top of the loop is Chapter 6's **HALT**: without it, keys go
missing. z88dk's **getk()** gives 10 for ENTER, so the program turns it into 13 before sending
it. Figure 12 is the screen after one line.

![Figure 12: netcat, in C](images/zxspectrum-programmers-manual-c-netcat.png)  
*Figure 12: netcat, in C*

### The card's own calls

| Call | Does |
|---|---|
| fuji_zx_present() | true if the card is there and speaks this library's language |
| fuji_zx_model() | the model it found: 1 48K, 2 128K, 3 +3 |
| fuji_zx_boot_state() | fetching an image: 0 idle, 1 under way, 2 ready, 80h failed |
| fuji_zx_boot_percent() | how far, 0 to 100 |
| fuji_zx_boot_error() | why it failed |
| fuji_zx_reset(t) | RESET: **FUJI_ZX_RESET_BASIC**, **_CONFIG** or **_BOOT** |
| fuji_zx_settings() | the settings, as Chapter 7 |
| fuji_zx_forced_off() | the settings the switches hold off |
| fuji_zx_set_settings(on, off) | SETTINGS |

**Exercises**

1. Change **mounter** to list snapshots (***.z80**) instead of tapes.
2. Add the wind's direction to **weather**: its path is **/current/wind_direction_10m**, if the     service is asked for it.
3. What does **mounter** print on a Spectrum whose SD card has no folder **/zx/run/**?

## Chapter 10: The card as a SpectraNet

**Summary**

- SpectraNet mode
- **HLCALL** 3FFAh, **IXCALL** 3FFDh
- The jump table at 3E00h
- GETHOSTBYNAME, SOCKET, CONNECT, SEND, RECV, CLOSE
- Finding a SpectraNet

SpectraNet, Dylan Smith's Ethernet interface for the Spectrum, came with a firmware of its
own, and a good many programs were written for it. With its SpectraNet setting on, the card
becomes one (User's Manual, chapter 9): it runs SpectraNet's firmware, built from SpectraNet's
own source, and answers the Spectrum as SpectraNet's hardware would, with SpectraNet's ports,
its flash memory and its network chip. The network chip's *sockets*, though, are FujiNet
network devices, so SpectraNet's connections go out over the FujiNet's Wi-Fi.

Everything a SpectraNet program does is in SpectraNet's documentation, and works the same.
This chapter shows enough to start.

### Calling SpectraNet

SpectraNet keeps its own 16K, like the card's window, over the ROM, and pages it in for its
calls. A program calls it through a small piece of code SpectraNet keeps at the top of that
16K:

| Address | Does |
|---|---|
| 3FFAh, HLCALL | pages SpectraNet in, calls the routine at HL, pages it out again |
| 3FFDh, IXCALL | the same, the routine at IX |

The routines are at fixed places in a jump table that starts at 3E00h, three bytes each.
These are the ones the program below uses, with what it puts in the registers:

| Address | Routine | Does |
|---|---|---|
| 3E27h | GETHOSTBYNAME | the name at HL to its 4-byte address at DE |
| 3E00h | SOCKET | a new socket, C = 1 for TCP; its number comes back in A |
| 3E0Fh | CONNECT | socket A to the address at DE, port BC |
| 3E12h | SEND | BC bytes from DE on socket A |
| 3E15h | RECV | up to BC bytes into DE from socket A; BC says how many came |
| 3E03h | CLOSE | closes socket A |

Each sets the carry flag if it failed. Between them in the table are LISTEN (3E06h), ACCEPT
(3E09h) and BIND (3E0Ch) for servers, SENDTO and RECVFROM for UDP, and POLL to see which
sockets have something waiting; SpectraNet's documentation gives their registers.

### A conversation

*asm/spectranet.asm*

```asm
;============================================
; SPECTRANET -- with the card in SpectraNet
; mode: a line to a TCP server and its
; answer back, through SpectraNet's calls
;============================================
        ORG  32768
HLCALL  EQU  3FFAh      ; it in, CALL (HL)
IXCALL  EQU  3FFDh      ; the same, CALL (IX)
SOCKET  EQU  3E00h      ; its jump table
CLOSE   EQU  3E03h
CONNECT EQU  3E0Fh
SEND    EQU  3E12h
RECV    EQU  3E15h
GETHOST EQU  3E27h      ; GETHOSTBYNAME
TCP     EQU  1          ; SOCK_STREAM

START:  LD   A,2
        CALL 1601h      ; print to the screen
        LD   HL,HOST    ; the name to its
        LD   DE,ADDR    ; 4-byte address
        LD   IX,GETHOST
        CALL IXCALL
        JR   C,ERR
        LD   C,TCP
        LD   HL,SOCKET
        CALL HLCALL
        JR   C,ERR
        LD   (FD),A
        LD   DE,ADDR
        LD   BC,8097    ; the port
        LD   HL,CONNECT
        CALL HLCALL
        JR   C,ERR
        LD   A,(FD)
        LD   DE,MSG
        LD   BC,MSGLEN
        LD   HL,SEND
        CALL HLCALL
        JR   C,ERR
        LD   A,(FD)
        LD   DE,BUF
        LD   BC,64      ; up to 64 bytes
        LD   HL,RECV    ; waits for them
        CALL HLCALL
        JR   C,ERR
        LD   HL,BUF     ; BC came
SHOW:   LD   A,(HL)
        CP   10         ; not line feeds
        CALL NZ,10h
        INC  HL
        DEC  BC
        LD   A,B
        OR   C
        JR   NZ,SHOW
        LD   A,(FD)
        LD   HL,CLOSE
        JP   HLCALL     ; and back to BASIC

ERR:    LD   HL,M_ERR
ERR1:   LD   A,(HL)
        RST  10h
        INC  HL
        CP   13
        JR   NZ,ERR1
        RET

HOST:   DEFB "127.0.0.1",0
MSG:    DEFB "hello spectranet",13,10
MSGLEN  EQU  $-MSG
M_ERR:  DEFB "No connection.",13
FD:     DEFB 0
ADDR:   DEFS 4
BUF:    DEFS 64
```

The program looks the server's name up, makes a TCP socket, connects it to port 8097, sends a
line, waits for the answer and prints it, and closes the socket. Every call goes through
**HLCALL** or **IXCALL**, so the ROM is back between them and **RST 10h** prints as usual. The book's
rig loaded it from a TNFS server with SpectraNet's own **%mount** and **%tapein**, and the server
answered in capitals (Figure 13).

![Figure 13: spectranet](images/zxspectrum-programmers-manual-asm-spectranet.png)  
*Figure 13: spectranet*

### Is it a SpectraNet?

SpectraNet's control port, 033Bh, reads back the border's colour in its low three bits. A
program can set the border to 5 (**OUT** to port FEh) and read 033Bh: if the low three bits are 5,
a SpectraNet is there, a real one or the card in SpectraNet mode. The card in its own mode
doesn't answer 033Bh.

### What is different

The card is a SpectraNet in all but these:

- Its sockets are FujiNet network devices, so it has as many as the FujiNet does; a listening
  socket takes one connection at a time.
- A UDP message has to fit one FujiBus request: about 360 bytes going out, 1024 coming in.
  SpectraNet's TNFS writes larger pieces than that, so saving files on a TNFS server from
  SpectraNet mode fails for now.
- Its address on the network is the FujiNet's, which SpectraNet learns from the card when it
  asks for one by DHCP.

> **Preliminary.** SpectraNet mode is the newest part of the card, and the limits above may move.

**Exercises**

1. Change **spectranet** to send two lines and print both answers.
2. Write the SpectraNet test of the section above as a BASIC program, with **OUT 254,5** and     **IN 827**.
3. What does SpectraNet's **%cat** list after **%mount 0,"tnfs://fujinet.online/"**?

## Chapter 11: Printers, the joystick and the NMI

**Summary**

- **OUT 11323**: the text printer
- Port FBh: the ZX Printer
- **%lprint**
- **IN 31**: Kempston
- The NMI

### The text printer

Port 2C3Bh (11323) takes characters for the FujiNet's printer. Each byte written to it is one
character; the card gathers them and passes them on to the FujiNet's printer in pieces of up
to 128, at a line feed (10), or when a twentieth of a second goes by with nothing more. This
program prints a line on it:

*basic/printer.bas*

```
10 REM printer: text to port 11323
20 LET a$="FujiNet text printer"
30 FOR i=1 TO LEN a$
40 OUT 11323,CODE a$(i)
50 NEXT i
60 OUT 11323,13
70 PRINT "Printed."
```

Line 40 sends the line's characters one by one, and line 60 ends it with ENTER.

That is what **%lprint** arranges for **LPRINT** and **LLIST**: it points stream 3's channel at a routine in the card that writes each character to port 2C3Bh,
spelling the keywords out and ending each line with CR LF. **NEW** puts the channel back.

### The ZX Printer

The ROM drives the ZX Printer through port FBh, a dot at a time: bit 7 of what it writes is the
stylus, bit 2 stops the motor, and when it reads the port, bit 7 says the printer is ready for
the next dot and bit 0 marks the paper's movement. The card answers in the printer's place,
always ready, so the ROM never waits; it collects the dots of each line of 256 and sends the
FujiNet's printer each line as Epson printer graphics. A program that prints on the ZX
Printer through the ROM, or drives port FBh the way the ROM does, prints on the FujiNet.

With the card's ZX Printer setting off, the card leaves port FBh alone for a real ZX Printer
behind the through-port.

### The joystick

The card's joystick answers as a Kempston interface does: port 31 (1Fh, and any port with A0
high and A5 to A7 low) reads the joystick as 000FUDLR, a 1 for each direction pushed:

| Bit | Is |
|---|---|
| 0 | right |
| 1 | left |
| 2 | down |
| 3 | up |
| 4 | fire |

With the card's Kempston setting off, or its KEMP switch on, the card leaves the port for
another interface.

### The NMI

The card's NMI button pulls the Z80's NMI line, and the card answers the fetch at 0066h with
its own menu (User's Manual, chapter 5). A program can't take the NMI for itself while the card
is in its own mode: the 48K ROM's NMI routine, and the system variable NMIADD it uses, never
run. In a cartridge, the cartridge's own 0066h gets the NMI (Chapter 8); in
SpectraNet mode, SpectraNet's.

**Exercises**

1. Write a program that prints the date and time (from **%time**) on the FujiNet's printer.     (**%time** prints on the current stream; can you send it to stream 3?)
2. Draw a picture and **COPY** it: what does the FujiNet's printer need to be set to?
3. Write a joystick test that prints which bits of **IN 31** are set, as words.

## The FujiBus commands

These are all the commands the FujiNet answers through the card, read from the firmware's
own tables (the card's FujiNet runs FujiNet's RS232 firmware). The program
**tools/cmdcheck.py** checks this list against the firmware, so nothing is missing and nothing
is made up. Codes are hexadecimal. Parameters are listed in the order they are sent, with
their size in bytes; a parameter of two bytes or more goes low byte first. *Data* is what
the request carries after its parameters, and *Reply* what an ACK brings back.

### The FujiNet, device 70h

| Command | Code | Parameters | Data | Reply | Notes |
|---|---|---|---|---|---|
| FUJI_RESET | FFh | none |  |  | Reboot the FujiNet. Base handler calls fnSystem.reboot() directly: no ACK or NAK is ever sent. rs232Fuji's fujicmd_reset (which would ACK first) is shadowed. |
| FUJI_GET_ADAPTERCONFIG | E8h | none |  | 140 bytes: ssid[33], hostname[64], localIP[4], gateway[4], netmask[4], dnsIP[4], mac[6], bssid[6], fn_version[15]; strings NUL-padded | Read network adapter configuration. Not connected: ssid is 'NOT CONNECTED', hostname empty, binary addresses zero. |
| FUJI_GET_ADAPTERCONFIG_EXTENDED | C4h | none |  | 240 bytes: the 140-byte adapter config, then sLocalIP[16], sGateway[16], sNetmask[16], sDnsIP[16], sMacAddress[18], sBssid[18] as text | Read adapter configuration with text forms. Same not-connected behaviour as GET_ADAPTERCONFIG. |
| FUJI_GET_SCAN_RESULT | FCh | index (1) |  | 34 bytes: ssid[33] NUL-padded, rssi (u8, signal strength) | Read one entry of the last WiFi scan. NAK (no data) if index >= the count from the last scan. |
| FUJI_SCAN_NETWORKS | FDh | none |  | 1 byte: number of networks found | Scan for WiFi networks, return the count. Blocks until the scan finishes before replying. The count is capped to one byte. |
| FUJI_SET_SSID | FBh | none | 97 bytes exactly: ssid[33], password[64], each NUL-padded |  | Join a WiFi network and save its credentials. NAK if the data is not exactly 97 bytes. Saves config before connecting and the SSID/password after a successful connect. Connect failure sends two NAK frames (fujicore_net_set_ssid_success calls transaction_error and so does the caller). Handler takes no params; rs232Fuji's rs232_net_set_ssid (with its paramCount check) is shadowed. |
| FUJI_GET_SSID | FEh | none |  | 97 bytes: ssid[33], password[64] from the saved config, NUL-padded | Read the saved WiFi SSID and password. Returns the stored WiFi password in clear text. |
| FUJI_READ_HOST_SLOTS | F4h | none |  | 256 bytes: 8 x 32-byte NUL-padded host names (at most 31 characters); empty slot is all zero | Read the eight host slot names.  |
| FUJI_READ_DEVICE_SLOTS | F2h | none |  | 304 bytes: 8 x 38: hostSlot (FFh = empty), mode, filename[36] | Read the eight disk slot descriptions. mode: 01h read, 02h write, 40h set when the drive is mounted (never for the CONFIG boot disk). filename is the basename only, cut to 35 characters plus NUL (see F6 for the stale tail). Slot count is 8 on this build. |
| FUJI_WRITE_DEVICE_SLOTS | F1h | none | 304 bytes exactly: 8 x 38 (hostSlot, mode, filename[36]) |  | Write the eight disk slot descriptions. NAK unless exactly 304 bytes. FujiMediaConfig::reset(fname, host, mode) never copies fname, so only host slot and mode (minus the 40h mounted bit) are stored; the slot's filename is left as it was. Saves config. |
| FUJI_WRITE_HOST_SLOTS | F3h | none | 256 bytes exactly: 8 x 32-byte host names |  | Write the eight host slot names. NAK unless exactly 256 bytes. A slot whose name changes (case-insensitive compare) unmounts every disk mounted from it. Clears the mounted flag of every host. Saves config. |
| FUJI_GET_WIFI_ENABLED | EAh | none |  | 1 byte: 1 enabled, 0 disabled | Ask whether WiFi is enabled in config.  |
| FUJI_GET_WIFISTATUS | FAh | none |  | 1 byte: 3 connected, 6 disconnected | Read the WiFi connection status.  |
| FUJI_MOUNT_HOST | F9h | slot (1) |  |  | Mount a host slot's file system. NAK if slot > 7 or the host fails to mount (for example TNFS unreachable). Already-mounted host is a no-op ACK. Blocks while connecting. |
| FUJI_OPEN_DIRECTORY | F7h | slot (1) | up to 256 bytes: path, NUL, then optional filter pattern; trailing slash on the path is removed |  | Open a directory on a mounted host. NAK if slot > 7 or the open fails. Only one directory is open device-wide; opening another closes the first. Data is read into a zero-filled 256-byte buffer, so a frame with no data opens path '' and the pattern is the remaining zeros. Mount the host first with MOUNT_HOST. |
| FUJI_CLOSE_DIRECTORY | F5h | none |  |  | Close the open directory. Always ACKs, even with no directory open. |
| FUJI_READ_DIR_ENTRY | F6h | maxlen (1), addtl (1) |  | exactly maxlen bytes, NUL-padded: [detail record 12 bytes if addtl bit 7: year-1970, month 1-12, day, hour, minute, second, size u32 LE, flags (01h dir, 02h name truncated), media type] then name NUL; directories get a trailing '/'. End of directory: first two bytes 7Fh 7Fh. Block mode: maxlen*256 bytes: 'M','F',4,groupcount, then page groups (flags, count, size u16 LE, index, entries of 4-byte packed time, 3-byte size, media type, name NUL) | Read the next directory entry. NAK if no directory is open (block mode: also if not even one group fits). Name is ellipsized to fit maxlen. With the 80h flag a maxlen below 13 is not checked: the 12-byte detail record is copied into a maxlen-byte buffer. Block mode: the group that would overflow is rewound for the next call. maxlen is cut to u8 by the base handler. |
| FUJI_SET_DIRECTORY_POSITION | E4h | position (2) |  |  | Seek within the open directory. NAK if no directory is open or the seek fails. |
| FUJI_SET_DEVICE_FULLPATH | E2h | slot (1), host (1), mode (1) | path, NUL-terminated, up to 256 bytes |  | Set the image path, host and mode of a disk slot. NAK if slot or host is out of range. An empty path (or no data part at all) clears the slot (host slot becomes FFh) and still ACKs. Saves config; does not mount. |
| FUJI_GET_DEVICE_FULLPATH | DAh | slot (1) |  | 256 bytes: the path, NUL-padded | Read the full image path of a disk slot. NAK (no data) if slot > 7. |
| FUJI_MOUNT_IMAGE | F8h | slot (1), mode (1) |  |  | Mount a disk slot's image on its drive. Unmounts the slot first, then opens the path set by SET_DEVICE_FULLPATH through its host, which must already be mounted (NAK otherwise). A ZX Spectrum image (.rom, .sna, .z80, .tap, .tzx: RS232ROMFormats) goes to the card instead of a drive; slot 1's is the one the card boots. Other files mount as disks (JV1, IMD, Altair .dsk, raw image); anything else NAKs. Clears the CONFIG-boot flag. NAK on bad slot or host slot. |
| FUJI_UNMOUNT_HOST | E6h | slot (1) |  |  | Unmount a host and the disks mounted from it. NAK if slot > 7 or that host was not mounted (the mounted flag, not the file system). Clears every disk slot that used the host. Unlike the other base handlers rs232Fuji's switch has no case for it. |
| FUJI_UNMOUNT_IMAGE | E9h | slot (1) |  |  | Unmount a disk slot and clear its entry. NAK if slot > 7. Also resets the slot's path/host (so it is empty afterwards) and saves config. |
| FUJI_RANDOM_NUMBER | D3h | none |  | 4 bytes: u32 little-endian | Get a random 32-bit number.  |
| FUJI_SET_BOOT_MODE | D6h | mode (1) |  |  | Mount a boot disk in drive slot 0. Always ACKs, even when the image cannot be mounted or mode > 3 (the result is ignored). Mounts read-only into slot 0 as a CONFIG device and re-enables config boot. The ZX card runs the CONFIG in its own flash, not this image. |
| FUJI_MOUNT_ALL | D7h | none |  |  | Mount every configured disk slot. Mounts each host and image in slot order; NAK at the first failure (earlier mounts stay). With no disk configured it switches config boot off. Takes no params. fujicore_mount_all_success indexes _fnHosts[host_slot] before checking for the empty-slot value FFh. |
| FUJI_GET_HOST_PREFIX | E0h | slot (1) |  | 256 bytes: prefix string then whatever was on the stack | Read a host slot's path prefix. NAK if slot > 7. The 256-byte reply buffer is not cleared, so bytes after the NUL are uninitialised stack. |
| FUJI_SET_HOST_PREFIX | E1h | slot (1) | prefix string, NUL-terminated, up to 256 bytes |  | Set a host slot's path prefix. NAK if slot > 7. The buffer is not cleared: if the data has no NUL the prefix runs on into uninitialised stack. A leading / or \ replaces the prefix; otherwise it is appended. Empty string clears it. Not saved to config. |
| FUJI_COPY_FILE | D8h | source (1), dest (1) | 'sourcepath\|destpath'; a destpath ending in '/' gets the source file name appended |  | Copy a file between two hosts. NAK if no '\|', either slot is 0 or above 8, or a file will not open. Mounts both hosts (errors ignored), overwrites the destination ('wb'), copies in 532-byte chunks and ACKs only when done (a long wait). Write errors during the copy are not checked. 'src\|' with an empty destination calls back() on an empty string. |
| FUJI_NEW_DISK | E7h | none | 262 bytes: numSectors u16 LE, sectorSize u16 LE, hostSlot, deviceSlot, filename[256]; OR 263 bytes: hostSlot, deviceSlot, createType, numBlocks u32 LE, filename[256] (formatted MSX disk) |  | Create a blank disk image file. The form is told apart by the data length; any other length NAKs. NAK if a slot is out of range, the name is empty, the file already exists or cannot be created. A .imd name makes a blank IMD image; any other name a raw image of numSectors x sectorSize bytes. On success the slot is set to the new file (write mode) but not mounted. Takes no params. |
| FUJI_GENERATE_GUID | BBh | none |  | 37 bytes: 36-character UUID text (lower-case hex) then NUL | Generate a random version-4 UUID text.  |
| FUJI_STATUS | 53h | none |  | 4 bytes, all 0 | Return four zero bytes. Params ignored. rs232Fuji's switch case (which would read param(0) and return per-slot mount times for request 1) is shadowed by the base handler, so MOUNT_TIME is unreachable. |
| FUJI_GET_DIRECTORY_POSITION | E5h | none |  | 2 bytes: u16 little-endian entry number | Read the open directory's position. NAK if no directory is open or the position is invalid. |
| FUJI_CONFIG_BOOT | D9h | enable (1) |  |  | Turn config-boot disk off. Always ACKs. |
| FUJI_BASE64_ENCODE_INPUT | D0h | length (2) | length bytes |  | Append bytes to the base64 work buffer. NAK if length is 0. Encode and decode share one global buffer. Data shorter than length is not detected: the buffer is zero-padded to length and all of it is appended. |
| FUJI_BASE64_ENCODE_COMPUTE | CFh | none |  |  | Base64-encode the work buffer in place. Replaces the buffer with its base64 text. NAK if encoding fails. |
| FUJI_BASE64_ENCODE_LENGTH | CEh | none |  | 4 bytes: u32 little-endian buffer length | Get the work buffer length.  |
| FUJI_BASE64_ENCODE_OUTPUT | CDh | length (2) |  | length bytes (removed from the buffer) | Take bytes from the front of the work buffer. NAK if length is 0 or larger than the buffer. |
| FUJI_BASE64_DECODE_INPUT | CCh | length (2) | length bytes of base64 text |  | Append base64 text to the work buffer. NAK if length is 0. Same short-data zero-padding and shared buffer as ENCODE_INPUT. |
| FUJI_BASE64_DECODE_COMPUTE | CBh | none |  |  | Base64-decode the work buffer in place. Replaces the buffer with the decoded bytes. NAK if decoding fails (buffer left unchanged). |
| FUJI_BASE64_DECODE_LENGTH | CAh | none |  | 4 bytes: u32 little-endian buffer length | Get the work buffer length. Same buffer and handler logic as ENCODE_LENGTH. |
| FUJI_BASE64_DECODE_OUTPUT | C9h | length (2) |  | length bytes (removed from the buffer) | Take bytes from the front of the work buffer. NAK if length is 0 or larger than the buffer. |
| FUJI_HASH_INPUT | C8h | length (2) | length bytes |  | Append bytes to the hash input. NAK if length is 0. Short data is zero-padded to length and all of it added. |
| FUJI_HASH_COMPUTE | C7h | algorithm (1) |  |  | Hash the input, then clear the input. Always ACKs. Algorithm 4 and 5 (SHA-224, SHA-384) exist in the enum but to_algorithm maps only 0-3: any other value is UNKNOWN, computes nothing, leaves an empty digest and still ACKs. No command sets an HMAC key. |
| FUJI_HASH_COMPUTE_NO_CLEAR | C3h | algorithm (1) |  |  | Hash the input and keep the input. As HASH_COMPUTE but the accumulated input is kept, so more can be appended and hashed again. |
| FUJI_HASH_LENGTH | C6h | mode (1) |  | 1 byte: digest bytes of the last algorithm computed (x2 for hex); 0 before any valid COMPUTE | Get the digest length.  |
| FUJI_HASH_OUTPUT | C5h | mode (1) |  | the digest: 16/20/32/64 bytes, or twice that as hex text; empty if nothing was computed | Read the digest. Digest stays available for repeated reads. |
| FUJI_HASH_CLEAR | C2h | none |  |  | Clear the hash input. Always ACKs. |
| FUJI_QRCODE_INPUT | BCh | length (2) | length bytes |  | Append bytes to the QR text. NAK if length is 0. Short data is zero-padded to length and all of it appended (NULs end up in the QR text). The text accumulates until ENCODE; there is no clear command (it is #if 0'd). |
| FUJI_QRCODE_ENCODE | BDh | version (1), ecc (1), shorten (1) |  |  | Encode the QR text into a QR symbol. NAK if the encode produces nothing. Output mode is reset to binary and the text buffer is cleared. |
| FUJI_QRCODE_LENGTH | BEh | mode (1) |  | 4 bytes: u32 little-endian length of the rendered symbol | Get the QR output length, choosing the format. A mode different from the current one re-renders the existing symbol (when one exists). Length 0 before any ENCODE. |
| FUJI_QRCODE_OUTPUT | BFh | length (2) |  | length bytes (removed from the buffer) | Take bytes from the front of the QR output. NAK if length is 0 or larger than the buffer. |
| FUJI_OPEN_APPKEY | DCh | none | 6 bytes: creator u16 LE, app, key, mode (0 read, 1 write, 2 read-256), reserved |  | Select an app key for the next read or write. NAK unless the data is exactly 6 bytes, an SD card (fnSDFAT) is running, creator is not 0 and mode is not FFh. Mode values other than those are accepted. Keys live in /FujiNet/<creator><app><key>.key on the SD card. Takes no params. |
| FUJI_CLOSE_APPKEY | DBh | none |  |  | Forget the selected app key. Always ACKs. |
| FUJI_READ_APPKEY | DDh | none |  | u16 LE length, then that many key bytes (at most 64) | Read the selected app key. rs232Fuji adds the 2-byte length prefix. Never NAKs: no OPEN, wrong mode, no SD card or no file all return an ACK with length 0. Mode 2 still reads at most 64 bytes. The key is not forgotten after reading. |
| FUJI_WRITE_APPKEY | DEh | none | key bytes (only the first 64 are stored) |  | Write the selected app key. NAK if there was no OPEN in write mode, no SD card, or the write fails. The open key is consumed before the write, so every write needs a new OPEN. Longer data is silently cut to 64 bytes. No data part writes an empty file. Takes no params. |
| FUJI_DEVICE_READY | 00h | none |  | 512 bytes, all 41h | Device ready test: returns 512 bytes of 'A'. The only FUJINET command answered by rs232Fuji's own switch instead of the base handler map. |

### The network devices N1: to N8:, 71h to 78h

| Command | Code | Parameters | Data | Reply | Notes |
|---|---|---|---|---|---|
| NET_OPEN | 4Fh | mode (1), translation (1) | devicespec up to 256 bytes, NUL- or CR-terminated, e.g. N1:TCP://host:port; the N<n>: prefix is optional |  | Open a network channel to a URL. NAK on a bad devicespec, unknown scheme or connect failure; NET_STATUS then returns the reason (NErrorParser). Closes and drops any channel already open on this device and resets the parser. The translation is ORed with the NET_TRANSLATION override (FFh override disables translation). The spec is cut at the first NUL or at the board's EOL (CR on the ZX board, whose build sets FUJI_EOL to "\r"). Relative specs use the NET_CHDIR prefix. |
| NET_CLOSE | 43h | none |  |  | Close the network channel. ACK when nothing is open. NAK if the protocol's close fails, and then every CLOSE fails until the next OPEN while STATUS reports the reason. Params ignored. |
| NET_READ | 52h | length (2) |  | up to length bytes (can be fewer after CR/LF translation or for a query result) | Read bytes from the channel. NAK if length is 0, no channel is open, or nothing is left in a drained query result. |
| NET_WRITE | 57h | length (2) | length bytes |  | Write bytes to the channel. Length 0: ACK if a channel is open, else NAK. Otherwise NAK if no channel or the protocol write fails. Short data is not detected: the buffer is zero-padded to length and all of it is written. A JSON/HTML/XML parser rejects writes (NAK). |
| NET_STATUS | 53h | none |  | 4 bytes: bytes waiting u16 LE (capped 65535), connected (0/1), error code (1 = success, 136 EOF, 144 general, 165 bad devicespec, 207 not connected, 213 JSON parse error, ...) | Get channel status. Never NAKs. The first STATUS on an HTTP channel runs the whole request and blocks. With a query result held, the error is 1 while bytes remain, then the parse error or 136. No channel: waiting 0, connected 0, error 207. |
| NET_PARSE | 50h | none |  |  | Parse the response with the current parser. NAK if there is no channel or the parse fails (STATUS then gives 213 for JSON). Clears any held query result. Plain parser (mode 0) always NAKs. Params ignored. |
| NET_QUERY | 51h | none | query string (JSON pointer, CSS selector or XPath subset); the whole data part is used, up to its end |  | Run a query against the parsed document. NAK if no parser is set, the parser is plain, or the query flags are bad. Result is then read with STATUS/READ. rs232Network sends the data part raw, NULs included: JSON stops at the first NUL (c_str), HTML and XML keep it, so pad nothing (send strlen bytes). Repeating an identical HTML or XML query steps to the next match. Takes no params (flags come from NET_SET_PARAMETER). |
| NET_SET_PARAMETER | FBh | type (1), value (1) |  |  | Set a parser query flag or line ending. NAK if no parser, a bad type, or invalid flag bits (valid mask 37h, output mode 20h/30h reserved). Without a channel the check precedes the accept (still a clean NAK). EOL on a parser created before OPEN (no protocol) dereferences a null pointer. |
| NET_SET_PARSER | FCh | mode (1) |  |  | Choose JSON, HTML or XML parsing. NAK for any other mode. Parameter position: rs232Network takes param(1) as the mode when two params are sent and param(0) is 0; otherwise param(0). fujinet-lib 4.x sends (mode, x), the older fujinet-rs232 tracker (0, mode). Selecting the kind already chained restores the outer parser with its query state. |
| NET_TRANSLATION | 54h | unused (1), translation (1) |  |  | Set the translation override for later OPENs. Value is in param(1), not param(0). Always ACKs. Affects later OPEN calls only. |
| NET_SET_EOL | 4Ch | none | the EOL byte string; empty (or no data) restores the default |  | Override the line-ending bytes of the channel. ACKs. Applies to the open channel and to later OPENs. Takes no params. |
| NET_SET_INT_RATE | 5Ah | rate (1) |  |  | Set the interrupt polling interval. Always ACKs. Only paces the proceed/RI interrupt line. |
| NET_SEEK | 25h | offset (4) |  |  | Seek within a channel. NAK if no parser/channel or the protocol cannot seek; JSON/HTML/XML parsers return -1 (NAK). With a parser but no protocol (SET_PARSER before OPEN) it dereferences a null pointer. |
| NET_TELL | 26h | none |  | 4 bytes: u32 little-endian offset | Get the current channel position. With no parser the offset variable is never set: ACK with 4 uninitialised bytes. Never NAKs. |
| NET_GETCWD | 30h | none |  | the prefix text, no NUL, no padding (empty when none) | Read the device's path prefix. Never NAKs. |
| NET_CHDIR | 2Ch | none | path up to 256 bytes, NUL-terminated; empty clears the prefix |  | Set the device's path prefix. Always ACKs. A leading N<n>: is stripped. '<' or '</' means '..', '>' or '>/' means '/'. A path starting with / keeps the host; a path with ':' replaces the whole prefix; anything else is appended. Takes no params. |
| NET_USERNAME | FDh | none | string up to 256 bytes, NUL-terminated; empty clears it |  | Set the login for later OPENs. Always ACKs; truncated at the first NUL. A frame with no data clears the login. Takes no params. |
| NET_PASSWORD | FEh | none | string up to 256 bytes, NUL-terminated; empty clears it |  | Set the password for later OPENs. Same as NET_USERNAME. |
| NET_RENAME | 20h | mode (1), unused (1) | devicespec of the old name, a comma, the new name, NUL-terminated (N1:TNFS://host/dir/old,new) |  | Rename a file. The new name is joined to the old name's directory. A one-shot protocol is created for the call and then dropped: any channel already open on this N device (and its parser) is destroyed, so use a spare N device. NAK on a bad spec or a protocol with no file operations (TCP, UDP). A file-system protocol that does not implement the operation ACKs without doing anything. Spec is cut at NUL or CR. |
| NET_DELETE | 21h | mode (1), unused (1) | devicespec of the file, NUL-terminated |  | Delete a file. A one-shot protocol is created for the call and then dropped: any channel already open on this N device (and its parser) is destroyed, so use a spare N device. NAK on a bad spec or a protocol with no file operations (TCP, UDP). A file-system protocol that does not implement the operation ACKs without doing anything. Spec is cut at NUL or CR. |
| NET_LOCK | 23h | mode (1), unused (1) | devicespec of the file, NUL-terminated |  | Write-protect a file. A one-shot protocol is created for the call and then dropped: any channel already open on this N device (and its parser) is destroyed, so use a spare N device. NAK on a bad spec or a protocol with no file operations (TCP, UDP). A file-system protocol that does not implement the operation ACKs without doing anything. Spec is cut at NUL or CR. |
| NET_UNLOCK | 24h | mode (1), unused (1) | devicespec of the file, NUL-terminated |  | Remove write protection from a file. A one-shot protocol is created for the call and then dropped: any channel already open on this N device (and its parser) is destroyed, so use a spare N device. NAK on a bad spec or a protocol with no file operations (TCP, UDP). A file-system protocol that does not implement the operation ACKs without doing anything. Spec is cut at NUL or CR. |
| NET_MKDIR | 2Ah | mode (1), unused (1) | devicespec of the directory, NUL-terminated |  | Make a directory. A one-shot protocol is created for the call and then dropped: any channel already open on this N device (and its parser) is destroyed, so use a spare N device. NAK on a bad spec or a protocol with no file operations (TCP, UDP). A file-system protocol that does not implement the operation ACKs without doing anything. Spec is cut at NUL or CR. |
| NET_RMDIR | 2Bh | mode (1), unused (1) | devicespec of the directory, NUL-terminated |  | Remove a directory. A one-shot protocol is created for the call and then dropped: any channel already open on this N device (and its parser) is destroyed, so use a spare N device. NAK on a bad spec or a protocol with no file operations (TCP, UDP). A file-system protocol that does not implement the operation ACKs without doing anything. Spec is cut at NUL or CR. |
| NET_ACCEPT | 41h | none |  |  | Accept a waiting TCP client. NAK if the open channel is not a TCP server, a client is already connected, or none is waiting (STATUS gives 209). Checked before the transaction is accepted. Params ignored. |
| NET_CLOSE_CLIENT | 63h | none |  |  | Disconnect the current TCP client. NAK if the channel is not a TCP server. ACK when no client is connected. Params ignored. |
| NET_SET_HTTP_MODE | 4Dh | unused (1), mode (1) |  |  | Switch the HTTP channel mode. Mode is in param(1). NAK if the channel is not HTTP or the mode is above 4. Clears the receive and transmit buffers. |
| NET_GET_REMOTE | 72h | none |  | 256 bytes: 'a.b.c.d:port' then 9Bh then NUL padding | Get the last UDP sender's address. NAK (no data) if the channel is not UDP. The terminator is 9Bh (the Atari EOL), not CR. Copies 256 bytes from the receive buffer whether or not it is that long. Params ignored. |
| NET_SET_DESTINATION | 44h | none | spec 'N1:host:port' |  | Set the UDP destination. NAK if the channel is not UDP, no data, or the spec lacks two colons. ESP32 and fujinet-pc parse it differently: the ESP32 slices the host with a fixed length of port_colon-2 (right only for a 2-character 'N1' prefix) and uses the data length; fujinet-pc applies util_devicespec_fix_9b to the first bytes and stops at the first NUL. Takes no params. |

### The clock, device 45h

| Command | Code | Parameters | Data | Reply | Notes |
|---|---|---|---|---|---|
| APETIME_GETTZTIME | 9Ah | alt (1) |  | 6 bytes: day, month, year-2000, hour, minute, second | Get local time as 6 bytes (alternate zone). Always uses the alternate zone (falling back to the system zone if none is set), whatever the param says. |
| APETIME_GETTIME | 93h | alt (1) |  | 6 bytes: day, month, year-2000, hour, minute, second | Get local time as 6 bytes. The alt param is optional. If no alternate zone has been set, the system zone is used. |
| APETIME_SETTZ_ALT2 | 54h | alt (1) |  | 7 bytes: century (19 or 20, from year/100+19), year-in-century, month, day, hour, minute, second | Get local time as 7 simple bytes. The alt param is optional. If no alternate zone has been set, the system zone is used. The name says set-timezone but on this flat bus the read table claims 54h first, so the set-timezone branch is unreachable (F7). |
| APETIME_GET_SIMPLE_HUNDREDTHS | 4Dh | alt (1) |  | 8 bytes: the 7 simple bytes, then hundredths 0-99 | Get local time with hundredths of a second. The alt param is optional. If no alternate zone has been set, the system zone is used. |
| APETIME_GET_PRODOS | 50h | alt (1) |  | 4 bytes: day \| month<<5, (year%100)<<1 \| month>>3, minute, hour | Get local time in ProDOS format. The alt param is optional. If no alternate zone has been set, the system zone is used. |
| APETIME_GET_SOS | 53h | alt (1) |  | 19 bytes: 'YYYYMMDD0HHMMSS000' (18 characters) then NUL | Get local time in SOS text format. The alt param is optional. If no alternate zone has been set, the system zone is used. |
| APETIME_GET_ISO_LOCAL | 49h | alt (1) |  | 25 bytes: 'YYYY-MM-DDTHH:MM:SS+HHMM' (24 characters) then NUL | Get local time as ISO 8601 text. The alt param is optional. If no alternate zone has been set, the system zone is used. |
| APETIME_GET_ISO_UTC | 5Ah | alt (1) |  | 25 bytes: 'YYYY-MM-DDTHH:MM:SS+0000' then NUL | Get UTC time as ISO 8601 text. The alt param is accepted but has no effect. |
| APETIME_GET_GENERAL | 47h | none |  | the POSIX time zone text then NUL | Get the system time zone string. Falls back to 'UTC' if the stored value holds non-printable characters. |
| APETIME_GETTZ_LEN | 4Ch | none |  | 1 byte: length of the system time zone string plus 1 (the NUL) | Get the length of the time zone string.  |
| APETIME_SETTZ | 99h | none | POSIX time zone string; cut at the first NUL |  | Set the alternate time zone (not saved). NAK if there is no data or it is empty. A string with non-printable bytes or length 0 is silently ignored after an ACK. Held in RAM only, lost at reboot. Takes no params. |
| APETIME_SETTZ_ALT | 74h | none | POSIX time zone string; cut at the first NUL |  | Set and save the system time zone. NAK if there is no data or it is empty. An invalid string is silently ignored after the ACK. Stored in the config file and saved. Takes no params. |

### The printer, device 40h

| Command | Code | Parameters | Data | Reply | Notes |
|---|---|---|---|---|---|
| PRINTER_PUT | 50h | none | print data |  | Send a block to the printer emulator. NAK if the data part is missing or empty. If the printer is disabled in config the packet is dropped with no reply at all. The data is memcpy'd into a 320-byte buffer with no length check, and the length is passed as a u8 (so 256 bytes is length 0). Same code as PRINTER_WRITE. |
| PRINTER_WRITE | 57h | none | print data |  | Send a block to the printer emulator. Same as PRINTER_PUT: no reply when the printer is disabled, 320-byte buffer overrun for longer data, length cut to u8. The default emulator (file, TRIM) stops a record at 9Bh, the Atari EOL. |
| PRINTER_STATUS | 53h | request (1) |  | 4 bytes: 0, last aux1 (never set: uninitialised), 5, 0 | Read the printer status. NAK if no param is sent (paramCount is checked). Byte 1 comes from _lastaux1, which nothing ever assigns. No reply when the printer is disabled. |

### The disks, devices 31h to 38h

| Command | Code | Parameters | Data | Reply | Notes |
|---|---|---|---|---|---|
| DISK_READ | 52h | sector (4) |  | one sector (256 bytes for JV1; the image's size for others) | Read one sector. NAK if the drive is empty, the number is out of range, or no params are sent (paramCount is checked). Device ID 31h-38h selects slot 0-7. |
| DISK_PUT | 50h | sector (4) | the sector bytes |  | Write one sector. Identical to DISK_WRITE here. NAK if the drive is empty, read-only, out of range, or no params. Data shorter than the sector is not detected: zero-padded to the sector size and written. |
| DISK_WRITE | 57h | sector (4) | the sector bytes |  | Write one sector. Same code as DISK_PUT (the verify flag is unused). Same NAK and short-data behaviour. |
| DISK_STATUS | 53h | request (1) |  | 4 bytes: drive status, inverted controller status, E0h, 0 | Read the drive status. Never NAKs; with no param it works. Drive status bits: 08h write protected, 20h double density (MFM), 40h double sided, 80h 26 sectors per track. Byte 1 is ~(40h if write protected else 0), so an empty or writable drive gives FFh. An empty drive gives 00 FF E0 00. |
| DISK_FORMAT | 21h | none |  |  | Format the disk (unsupported). Always NAKs. |
| DISK_FORMAT_MEDIUM | 22h | none |  |  | Format the disk, medium density (unsupported). Always NAKs. |
| DISK_PERCOM_READ | 4Eh | none |  | 12 bytes: tracks (0 if over 255), step rate 01h, sectors per track u16 BIG-endian, sides-1, density (0 FM, 4 MFM), sector size u16 BIG-endian, drive present FFh, 3 reserved | Read the disk geometry. NAK if no image is mounted. The two 16-bit fields are big-endian, unlike every other multi-byte reply. Geometry skips track 0 when there is more than one track. |

### The modem, device 50h

| Command | Code | Parameters | Data | Reply | Notes |
|---|---|---|---|---|---|
| MODEM_CONTROL | 41h | none |  |  | Set modem control lines (no effect). Answers raw (see the modem's heading). Does nothing: the DTR/RTS/XMT handling is under #ifdef OBSOLETE. Params ignored. |
| MODEM_CONFIGURE | 42h | none |  |  | Configure the modem serial format (mostly no effect). Answers raw (see the modem's heading). Params ignored (OBSOLETE block): always selects 9600 baud for the modem unless the baud rate is locked. |
| MODEM_SET_DUMP | 44h | enable (1) |  |  | Turn the modem traffic sniffer on or off. Answers raw (see the modem's heading). |
| MODEM_LISTEN | 4Ch | port (2) |  |  | Listen for incoming TCP connections. Answers raw (see the modem's heading). Any port other than 0 first drops the current connection and server. Port 0 takes the error path but then falls through to begin(0) and a success call after an error, with no transaction accepted. |
| MODEM_UNLISTEN | 4Dh | none |  |  | Stop listening and drop the connection. Answers raw (see the modem's heading). Stops the TCP client and server. |
| MODEM_BAUDRATELOCK | 4Eh | enable (1), baud (4) |  |  | Lock the modem baud rate and set it. Answers raw (see the modem's heading). modemBaud is set to the value even when enable is 0, with no validation. MODEM_STREAM uses it. Reads param(0) and param(1) with no paramCount check (F5). |
| MODEM_AUTOANSWER | 4Fh | enable (1) |  |  | Enable or disable auto-answer. Answers raw (see the modem's heading). |
| MODEM_STATUS | 53h | request (1) |  | 2 raw bytes (no frame): 0, then handshake bits: C0h set when connected or a client is waiting, 0Ch the same, 01h when data or a connection is waiting (so 00h, CCh or CDh) | Read the modem handshake status. Answers raw (see the modem's heading). With auto-answer on and a client waiting it also arms the answer timer. |
| MODEM_WRITE | 57h | none | bytes |  | Send bytes to the modem (AT command or data). Answers raw (see the modem's heading). Always ACKs (so, nothing back). In command mode the whole data part is one command line: not buffered across writes (F1), result codes suppressed (F2). 'ATA\r' sets an answer flag. When connected the bytes go to the TCP connection (dropped if not connected). Also used for stray bytes outside a frame: those bytes before a frame's C0h are sent to the modem. |
| MODEM_STREAM | 58h | none |  | 9 raw bytes (no frame): POKEY audio-register values for the modem baud (28 A0 00 A0 28 A0 00 A0 78 at 19200) | Switch to stream mode and return baud divisors. Answers raw (see the modem's heading). Also sets the ESP's serial port to modemBaud (when different) and marks the modem active; what that does to a pipe link is unclear. Unknown baud values return the 19200 table. Params ignored. |

## Ports, pages and registers

### Ports

| Port | Decimal | Does |
|---|---|---|
| 283Bh | 10299 | OUT: slot 1's page |
| 293Bh | 10555 | OUT: slot 2's page |
| 2A3Bh | 10811 | OUT: 1 window in, 0 out. IN: A0h, +1 window in, +2 the card's IM 1 trap     has fired since the last IN |
| 2C3Bh | 11323 | OUT: a character for the FujiNet's printer |
| 1Fh | 31 | IN: Kempston joystick, 000FUDLR (A0 high, A5-A7 low) |
| FBh | 251 | ZX Printer: OUT bit 7 stylus, bit 2 motor off; IN 81h, always ready |
| 003Bh-033Bh | 59-827 | SpectraNet's ports, in SpectraNet mode only |

> **Preliminary.** The card's four port numbers from 283Bh are not yet registered with the keepers of the Spectrum's port list, and may move.

### Pages

| Pages | Are |
|---|---|
| 00h-1Fh | the FujiNet ROM; SpectraNet's flash in SpectraNet mode |
| 20h-2Fh | CONFIG |
| 40h-47h | SpectraNet mode's network chip |
| 48h | the mailbox |
| 50h-5Fh | the image the card holds; a cartridge's 16K is 50h-53h |
| C0h-DFh | card RAM, 128K |

### The mailbox, page 48h

| At (in slot 2) | Is |
|---|---|
| 2000h-23FFh | the answer's data |
| 2400h | ACK SEQ |
| 2401h | status |
| 2402h | 0: the FujiNet answered |
| 2403h | 06h ACK, 15h NAK |
| 2404h-2405h | the answer's length |
| 2406h-2408h | fetching an image: state, per cent, error |
| 2409h-240Ah | "FN" |
| 240Bh | the mailbox's version |
| 2415h | not 0: the card and the FujiNet are joined |
| 2420h-2422h | model, the image's kind, the machine it needs |
| 2423h-2424h | card command: SEQ done, error |
| 2425h-242Fh | card command: result length (3 bytes) and 8 bytes of result |
| 2430h-2431h | settings, settings held off |
| 2432h-2434h | boot request, traps, resets |
| 2435h-2437h | the last 7FFDh, 1FFDh and border |
| 2500h + *n_ | write: register *n_ |
| 2700h | write: a byte of the request |

### Registers

| Register | Is |
|---|---|
| 00h | FujiBus device |
| 01h | FujiBus command |
| 02h | number of parameters |
| 05h | write 0: the request's bytes start again |
| 10h | SEQ: sends the request |
| 14h-1Bh | card command arguments |
| 1Ch | card command |
| 1Dh | card command SEQ: sends it |

### Devices

| Device | Is |
|---|---|
| 70h | the FujiNet |
| 71h-78h | network devices N1: to N8: (streams 4 to 9 use N1: to N6:; the card's files N7:     and N8:) |
| 45h | the clock |
| 40h | the printer |
| 31h-38h | disks |
| 50h | the modem |

## Reports and errors

### Reports from % statements

| Report | Means |
|---|---|
| FujiNet not answering | the card got no answer from the FujiNet |
| FujiNet refused | the FujiNet answered NAK |
| No boot image | **%boot**: nothing in the slot the card can load |
| The card cannot boot it | **%boot**: the card refused the image |
| The card cannot reset | **%config**: the card refused |
| Not a tape | **%tapein**: no tape in the slot |
| B Integer out of range | a slot, host or stream number out of range |
| 8 End of file | **INPUT #**: the stream's data has run out |

### Card command errors (2424h)

| Error | Means |
|---|---|
| 0 | done |
| 1 | no such command |
| 2 | no image, or not that kind |
| 3 | the image needs another Spectrum |
| 4 | the end of the tape |
| 5 | too big for the card |

## Findings

Writing and testing this book's programs, and the User's Manual's screens, turned up these.
They are listed so they can be fixed; when they are, the places in the books that work round
them can go. The evidence for each is in **listings/FINDINGS.md**.

### In the firmware and the library

/ F1: On a +3, a tape booted from slot 1 ends with "Drive not ready, 10:3" rather than "0 OK":
  the +3's Loader tries its disk drive first. Not compared with a real +3 and a cassette.
/ F2: A program that keeps calling the card loses key presses: while the window is in, the
  frame interrupt runs the card's own 0038h, which only returns, so the ROM misses its
  keyboard scan. fujinet-lib doesn't turn interrupts off around a call. Programs HALT once a
  loop (Chapter 6).
/ F3: BASIC can't tell a stream the server has closed from a quiet one: **INKEY$ #** gives ""
  for both. **INPUT #** at the end stops with "8 End of file" and leaves the stream open.
/ F4: LAST_K gives letters rather than keywords to a program started from its tape loader;
  **netcat** relies on it. Not tried from a line typed in K mode.
/ F5: A tape booted on a +3 runs in +3 BASIC, where the **%** statements aren't the card's; the
  book's BASIC programs load from 48 BASIC.
/ F6: **fuji_read_directory()** marks the end of a folder with 7Fh in a name's second byte;
  fujinet-lib's header doesn't say so.
/ F7: **fuji_mount_disk_image()** on slot 0 returns only when the image is all on the card; how
  close a 128K snapshot comes to the library's 92-second limit wasn't measured.
/ U1: CONFIG's "Put it in which slot?" runs the file's date off the end of the line.
/ U2: The NMI menu's snapshot fails ("Not saved") if the SD card has no folder zx; the card
  doesn't make one.
/ U3: CONFIG's information page shows the library's version but not CONFIG's own.
/ U4: **%boot** on an empty slot reports "FujiNet refused", not "No boot image".
/ U5: The NMI button does nothing the FujiNet's way over a cartridge: the cartridge's own 0066h
  runs, as on an Interface 2. Probably as intended.

### In the tools

/ F8: z88dk-z80asm won't have **IP** as a label, and wants characters in single quotes; zcc
  wants the library's name with its **.lib**; z88dk's **getk()** gives 10 for ENTER.
/ F9: The test rig types into 48 BASIC, where a letter in K mode is a whole keyword: **j""** for
  **LOAD ""**.
