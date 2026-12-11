#import "../lib.typ": *
= The 36-Column Kernel

Twelve columns is what a console can draw from bytes it reads. Thirty-six is what it can draw from code it runs. In 2021 Omegamatrix published a kernel that puts thirty-six characters on a line by making every glyph an immediate operand: each scanline is unrolled code, `LDA #` and `STA` with the picture in the operands, and no time is spent fetching data at all. Built for one fixed screen, such a kernel is a few kilobytes of ROM. Built for text that changes, it would have to be rewritten every time a character did, and the console can't write its own ROM.

The cartridge can. It keeps the kernel's code in its own memory, rewrites the operands of a row whenever the row's text changes, and serves the code as fourteen banks the console jumps into. The console's half is the frame around it: the blanking, the players' set-up, the jump in and the return. CONFIG, the Lobby and the newer games all draw this way, and the handbook's own copy of that half is `listings/common/fujidisp36.inc`.

#note[The kernel is Omegamatrix's "36 Character Kernel (redux)", used with his permission; its font is Glacier Belle as he edited it. The cartridge's generator is `vcs_k36.c` in the firmware tree, and was checked line for line against his own ROM.]

#shot("k36-hello", w: 3.0in, caption: [`hello36.asm`: fourteen rows of thirty-six, a colour per row, the adapter's settings, lower case and the suits, the bar, and the band.])

#sect[What it draws]

- Fourteen rows of thirty-six characters. A row is twelve lines of glyph between a set-up line and a blank one, fourteen scanlines in all, so the text is 196 lines tall.
- A character is three pixels wide in a four-pixel cell. Two columns make a pair of seven pixels: the even column, a pixel between, the odd column.
- The font covers ASCII `$20` to `$7E`, with true lower case whose descenders use the bottom two lines. Codes 3 to 6 are the suits, at their CP437 places: `K36HRT`, `K36DIA`, `K36CLB`, `K36SPD`. Any code that isn't loaded draws `?`.
- Each character is drawn on every other frame, half of a row's pairs each frame, so the text blends with its row's background at 30 Hz. On a television it reads as solid.
- Colour is by row: the text colour, the row's background, and two features that override the background, the _bar_ and the _band_. By default the text is `$0E`, row 0's background and the bar are `$84`, and the other rows are black.

#sect[Turning it on]

Blit 20, `FB_K36`, turns the kernel on or off. Like every blit it is a set of argument stores and a GO (Section 20):

#tbl((auto, 1fr),
  th[Argument], th[For `FB_K36`],
  [source, low], [1 to turn the kernel on, 0 to turn it off],
  [source, high], [the band's row, or `$FF` for no band],
  [destination, low], [the zero-page address of the band's PF1 byte; its PF2 byte is the next],
  [count], [the band's background colour])

#caution[The first time the kernel is turned on, the cartridge has to write all of its code before bank `$10` holds anything; until then it reads as an open bus, and a jump into it runs off into nothing. Wait for BLITGEN to move before the first frame that jumps in. `K36ON` in `fujidisp36.inc` does, drawing blank frames while it waits.]

Turning it on again while it is on keeps the text, the colours and the glyphs, and takes the band from the new arguments. Turning it off and on again starts over: spaces, the default colours, no band, no glyphs. A boot turns it off, and so does turning the console off. The RESET switch doesn't, since the cartridge never sees it. A hybrid can't turn it on at all: the cartridge ignores the blit unless the image is a FujiNet client.

#excerpt-at("fujidisp36.inc: K36ON and K36BLT", "listings/common/fujidisp36.inc", "K36ON:  sta", to: "; ---------------- K36BG")

#sect[The frame]

A frame on this kernel is 262 lines: three of `VSYNC`, `VBLANK` to the end of line 39, two more lines to hand over, the kernel's 196, a line to come back, and 23 of overscan. The program's work happens in the `VBLANK` and the overscan, 66 lines in all.

The set-up has two parts. Once, `DINIT` turns off vertical delay, sets three close copies of each player, puts the playfield in front and reflected, and writes `$30` to PF0: a black border over the left edge, where the kernel's `HMOVE` on every line combs. Every frame, `NEWFRM` positions player 1 at pixel 64 and the two missiles at 143, or 147 on the other parity, and loads the motion registers the kernel's `HMOVE`s will apply. Player 0 isn't positioned: the kernel strobes `RESP0` itself.

Then the program turns `VBLANK` off on a line boundary, saves the stack pointer in RAM, and jumps in:

#excerpt-at("fujidisp36.inc: the jump in", "listings/common/fujidisp36.inc", "; The picture. S is the kernel's", to: "; ---------------- DLBACK")

Five rules are in those lines:

- *S is the kernel's.* Its `PHA` and `PHP` clear the missiles by pushing through page 1, which the TIA answers as page 0, so S must start at `ENAM1`. Omegamatrix's demo starts one parity on `ENAM0`, which leaves a stray dot beside the first character; every FujiNet client starts both on `ENAM1`.
- *Bank `$10` or `$17`.* The kernel is two chains of seven banks, one per parity, and `K36PAR` says which this frame runs.
- *Jump, never call.* The return address would be pushed through S into the TIA. The kernel comes back by itself.
- *`KGO` is in the fixed tail.* It is `TAX`, `STA $1D80,X`, `JMP $1000`: the select changes the bank under the next fetch, so it can't be in a bank.
- *`$17FD` is the way back.* The kernel's last bank selects bank `$0F` at `$17FA`, which the cartridge reads as the console's own last bank, and the console's next fetch is `$17FD` of that bank. Every bank a program jumps in from needs a `JMP` there: `fujidisp36.inc` puts one at the end of its bank and fails the assembly if anything runs into it.

The kernel clobbers A, X, Y, S and the flags. It leaves both players and both missiles off, PF1 and PF2 clear, PF0 `$30` and the background in the last row's colour; it writes no RAM, and reads only the band's two zero-page bytes.

#sect[Text]

Text goes to the kernel through the same three stores as Section 5's rows: `$1DF0` with the row, `$1DF1` with each character, `$1DF2` to render. Three things are different. Rows run 0 to 13, and a higher row is ignored. A row takes 36 characters, and the cartridge pads it with spaces. And the render store's data, ignored by the planes, is the row's text colour, where 0 keeps the colour the row has. (Colour `$00` is black, so a program that wants black text sends `$01`: the TIA ignores bit 0.)

The cell and path blits draw on the kernel too. `FB_TCELL` changes one character in place, addressed as row × 36 + column, which needs the destination's high byte from row 7, column 4 on. `FB_PATH` copies up to 36 characters of a path buffer into a row, from a path offset in the source, padding with spaces. The other blits still draw into the planes, which the kernel doesn't show.

#important[The cartridge has one slot for a text row and one for a blit, and while a transaction is out it renders neither. Wait for TEXTGEN's bit 7 to flip after a row, and for BLITGEN to change after a blit, before sending the next. A frame drawn while a row is being rewritten can show a mixture of old and new glyphs, each in its own place; it never shows a torn row.]

`K36STR` and `K36END` in `fujidisp36.inc` compose a row and wait for it, drawing frames through `FNFCHK` while they do.

#sect[Colours: rows, the bar, the band]

Blit 21, `FB_K36BG`, sets a background: the destination's low byte is a row, or `K36BAR` (`$FF`) for the bar, and the count is the colour.

The _bar_ is how a list shows its cursor. It is the lowest row, from row 2 down, with `>` in column 0, and it is drawn in the bar's colour instead of its own. A program moves the cursor by moving the `>`, with two `FB_TCELL`s, and never touches a colour.

The _band_ is one row drawn as a playfield instead: PF1 and PF2 come from the two zero-page bytes `K36ON` named, every frame, in the console's `COLUPF`, over the band's own background. CONFIG's boot progress bar is the band, and the program changes it by storing to RAM; the cartridge rewrites no code. On the band's row PF0 is `$F0`, which hides the ends; on every other row the kernel reads PF1 and PF2 as zero from `$17F8`. Where they meet, the band wins over the bar, and the bar over a row's background.

#sect[Glyphs of your own]

Blit 22, `FB_K36GL`, copies glyphs from the program's ROM into the kernel's font, at codes `$80` and up. A program's cards, dice, tiles and icons are characters after that, written into rows like any other.

#tbl((auto, 1fr),
  th[Argument], th[For `FB_K36GL`],
  [source], [the table's console address. Below `$1800` it is read from the bank in the destination's high byte; from `$1800` up, from the image's fixed half. A table can't cross its 2K half],
  [destination, low], [the first code, `$80` or more],
  [destination, high], [the bank the table is in],
  [count], [how many glyphs; each is twelve bytes, one a line, top first])

A glyph byte is seven pixels, bit 6 leftmost: bits 6 to 4 are the even column, bit 3 the pixel between, bits 2 to 0 the odd column. Bit 7 is ignored. A user glyph covers a whole pair from whichever column it is in, and a pair draws the exclusive-OR of its two columns' glyphs. A font character contributes only its own three pixels. Loaded glyphs last until the kernel is turned off, and a source the rules above don't allow loads nothing.

The XOR is worth more than it looks. `cards36.asm` draws a card as a pair: a _face_ in the even column, the card with its rank cut out of the top, and a _pip_ in the odd column, which the XOR cuts out of the face below the rank. Five faces, four pips and a back are ten glyphs, 120 bytes, and they draw twenty cards. Texas Hold'em draws all fifty-two from eighteen.

#shot("k36-cards", w: 3.0in, caption: [`cards36.asm`: ten glyphs, one blit.])

#excerpt-at("cards36.asm: the glyphs, one blit", "listings/asm/cards36.asm", "; ---------------- the glyphs: one blit", n: 14)

#excerpt-at("cards.inc: a face, in its own picture", "listings/asm/cards.inc", "; $85  ace", n: 13)

#sect[Banks while it is on]

While the kernel is on, banks `$10` to `$1D` are the kernel's and bank `$0F` means "the console's last bank". A program's own banks `$0F` to `$1D` can't be reached; banks `$00` to `$0E`, and `$1E` and up in a 64K image, are as before. A 32K client, banks 0 to 14 and the fixed half, is the largest that can reach every bank. Section 14 has the rest of the bank rules.

#sect[Frames through long work]

A program on this kernel has 66 lines a frame for its work, and some work takes longer: composing a row, waiting for a blit, a transaction. `fujidisp36.inc` keeps the television in sync through all of it with one routine:

- `NEWFRM` starts the frame's timer so that it runs out a little before the picture must start. That moment is the _mark_.
- `FNFCHK`, called often from any loop that can run long, does nothing until the mark. At the mark it turns the frame into a blank one and times its end; at the end it calls `NEWFRM` and the next frame begins.
- So long work makes blank frames of the right length, never a rolling picture, and when the work is done `DLOOP` carries on drawing.

#caution[Test the timer's flag, bit 7 of `TIMINT` (`$0285`), not `INTIM`. When the timer passes zero it keeps counting at one tick a cycle, so `INTIM` wraps to `$FF` and down again, and a loop that waits for it to read zero can miss it altogether.]

`K36GO` is `FNGO` with frames: it launches the transaction and polls ACKSEQ through `FNFCHK`, so a slow adapter costs blank frames. `netget36.asm` does better and keeps the picture up through the whole round trip. Each step, OPEN, STATUS, READ and CLOSE, is _launched_ in the vertical blank, and its answer is looked for once a frame after that. While a step is out, the cartridge renders no text, so what moves on the screen is the band, a notch the 6507 walks along through two zero-page bytes.

#excerpt-at("netget36.asm: launch, then look once a frame", "listings/asm/netget36.asm", "LAUNCH: lda     FNACKS", to: "SWT2:")

#shot("k36-netget", w: 3.0in, caption: [`netget36.asm`, after the round trip: every frame of it drawn. Stella answers inside the store, so no frame waited; on the cartridge the count is the frames each step was out.])

#sect[The programs]

Three assembly programs use this kernel, each a single 2K bank and the fixed half:

#tbl((auto, 1fr),
  th[Program], th[What it shows],
  [`hello36.asm`], [the adapter's settings through `K36GO`, every printable character, the suits, row colours, the bar, and a band that `APPVBL` opens and closes from RAM],
  [`cards36.asm`], [ten client glyphs from one `FB_K36GL` blit, and the XOR that makes twenty cards of them],
  [`netget36.asm`], [Section 11's `netget` on this kernel, with no frame lost to the network])

There are no batari Basic versions: batari Basic's own kernel owns the frame, and its programs show text through the planes (Section 9).
