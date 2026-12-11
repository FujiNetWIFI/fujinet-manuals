; bsdefs.inc -- what every bank of the Battleship client agrees on.
;
; EQUATES ONLY, included before the ORG next to fujinet.inc.
;
; This console has 128 bytes of RAM and the stack mirrors into the top of
; them. What that buys, once you accept it, is a design where the CARTRIDGE
; holds the state: the server's reply sits in the cartridge's 512-byte window
; and is read from there in place; the picture is the cartridge's too -- it
; writes Omegamatrix's 36-column kernel as code, with this client's rows as
; its operands, and the boards are this client's own glyphs; the player name
; and the table id live in the cartridge's path buffers; the URL is streamed
; a character at a time into the cartridge's TX page. What the console holds
; is a cursor, a phase, and a handful of counters.

; ---------------- the banks ----------------
; Fifteen 2K banks and the fixed half: 32768 bytes, one of the four sizes
; MAME's cart slot accepts. A bank switch replaces every byte of $1000-$17FF,
; so each bank carries its own copy of every module it calls; only zero page,
; the cartridge's text rows, the reply window and the path buffers cross.
;
; BANK NUMBERS $0F AND UP ARE THE KERNEL'S. The cartridge serves the 36-column
; kernel's code as banks K36BK0 ($10) on, and $0F is how its last bank hands a
; frame back (bsdisp36.inc), so a client bank is 0-14.
BANKLOB EQU     0               ; the cold start and the table list
BANKGAM EQU     1               ; the game: the cursor, the clock, a shot
BANKNET EQU     2               ; one request, with the picture up, and back
BANKMNU EQU     3               ; the RESET menu: resume, help, leave
BANKNAM EQU     4               ; the keyboard and the shared username
BANKPLC EQU     5               ; placing the five ships
BANKCMP EQU     6               ; compose a reply: the cues, the status, the
                                ;   keys, and the text screens
BANKQD  EQU     7               ; compose the quadrants: four small boards
BANKDUO EQU     8               ; compose two seats: the big board and yours
BANKPSC EQU     9               ; compose the placement screen
NBANKS  EQU     15              ; the image is (N+1)*2048 and MAME's cart slot
                                ;   takes only 4K, 8K, 16K and 32K. Ten are
                                ;   real and the rest are stubs back to bank 0

; The trampoline, at a fixed address in the fixed tail because the banks are
; assembled separately. bscore.inc ORGs it there.
BSGOTO  EQU     FNTAIL

; A bank switch is a JUMP, never a call: the store that switches is the last
; instruction fetched from the old bank, so there is no return address to
; come back to. "Where to carry on" is therefore DATA, in BSENT. Every bank
; starts with DFRUN, which finishes the frame in hand whether the switch was
; taken in a vblank hook or between frames, so the two need no codes of their
; own any more.
ENCOLD  EQU     0               ; bank 0: power-on
ENLOBBY EQU     1               ; bank 0: the table list is in the window
ENGCOLD EQU     2               ; bank 1: a table was just joined
ENGAME  EQU     3               ; bank 6: back from a poll: recompose
ENFETCH EQU     4               ; bank 2: /state, or the staged request
ENTABLE EQU     5               ; bank 2: /tables, then the lobby
ENMENU  EQU     6               ; bank 3: the RESET menu
ENLEAVE EQU     7               ; bank 2: /leave, /tables, then the lobby
ENNAME  EQU     8               ; bank 4: the shared username, or the keyboard
ENGRUN  EQU     9               ; bank 1: composed: run
ENPLACE EQU     10              ; bank 5: the server wants our ships
ENPLFAIL EQU    11              ; bank 5: the /place was refused: again
ENRESUME EQU    13              ; bank 6: the menu closed: everything again
ENEDIT  EQU     14              ; bank 4: the keyboard, from the table list
ENLAYOUT EQU    15              ; bank 7 or 8: compose the boards' rows
ENPLSCR EQU     16              ; bank 9: the fleet is rolled: the screen
ENPLRUN EQU     17              ; bank 5: the screen is up: place

; ---------------- requests ----------------
; Every one of them returns the same state blob, so a staged move REPLACES
; the /state poll: its reply is the next state. Request 0 is /tables, so a
; cleared "pending request" cell can never mean /state.
RQTABLE EQU     0
RQSTATE EQU     1
RQREADY EQU     2               ; a bare /ready TOGGLES
RQPLACE EQU     3               ; /place/P,P,P,P,P
RQATTCK EQU     4               ; /attack/P
RQLEAVE EQU     5

; The cartridge's path buffers: where the two strings this client needs live.
PBTABLE EQU     FP_SEL0         ; the joined table's id
PBNAME  EQU     FP_SEL1         ; the player name
PBEDIT  EQU     FP_SEL3         ; what the keyboard is typing into

; ---------------- zero page ----------------
; $80-$CC, and the stack must stay above $CD. $80-$8B is the transport's, as
; is $A8/$A9 (fujinet.inc); $81, $82 and $8C are the frame engine's; the rest
; is ours.
K36PAR  EQU     $81             ; the frame's parity: 0 or 4 (bsdisp36.inc)
SAVSP   EQU     $82             ; the stack pointer, parked across the kernel
BSIDX   EQU     $84             ; a render loop's index. Its own cell: BSTMP
                                ;   is not safe across a call
BSTMP   EQU     $85             ; scratch; any routine you call may clobber it
; THE FRAME ENGINE (NEWFRM and FNFCHK, in the fixed tail; DFRAME in
; bsdisp36.inc). VBTIM is TIM64T from the end of VSYNC to the end of line 39
; (the unblank is the WSYNC after it, on line 40). The timer is run to a MARK,
; VBTMIN short of the picture: work that is done by then gets its picture,
; work that is not keeps the frame blank (FNFCHK) and the picture waits for
; the next one. The picture is never late and VSYNC never stops.
FRMPH   EQU     $8C             ; 1 while a blank frame runs out (FNFCHK)
VBTIM   EQU     43              ; TIM64T from line 3 to the end of line 39
VBTMIN  EQU     9               ; its last stretch, kept for DFRAME: the mark
BLKT    EQU     17              ; T1024T from the mark to a blank frame's end
INRPT   EQU     $8D             ; INREPT's auto-repeat countdown
BSGEN   EQU     $8E             ; FNENDR's wait: FNBTXG before the row went
BSREQ   EQU     $8F             ; the request in flight (RQ*)
BSTRIES EQU     $90             ; the settle loop's bound
BSDLY   EQU     $91             ; its inter-poll delay, in memory because
                                ;   NFRAME clobbers X and Y
BSCIX   EQU     $90             ; a composer loop's index, and
BSCMOD  EQU     $91             ;   a second one. THE SETTLE LOOP'S TWO
                                ;   CELLS: a compose never runs inside a
                                ;   transaction
BSINP   EQU     $92             ; THIS FRAME'S input, drained from the latch
BSAVL0  EQU     $92             ; NET_STATUS bytes waiting -- only ever live
BSAVL1  EQU     $93             ;   inside a transaction, when no input runs
BSPRV0  EQU     $94             ; the previous reading, for the settle loop
BSPRV1  EQU     $95
BSRXL0  EQU     $96             ; the READ's reply length, captured at once
BSRXL1  EQU     $97
BSMIN0  EQU     $98             ; the length this request will settle for
BSMIN1  EQU     $99
BSERR   EQU     $9A             ; the last failure
BSSTEP  EQU     $9B             ; where it happened: 1 open 2 status 3 read
                                ;   4 validate
; The text colour FNENDR gives the row it ends. Never 0, which the cartridge
; reads as "keep the row's colour". Set it before the first row of a screen.
BSINK   EQU     $9C
BSGCNT  EQU     $9D             ; FNENDR's wait: the polls left
BSTMP2  EQU     $9E             ; a second scratch cell
SNDPTR  EQU     $9F             ; the sound script step, 0 = silent
SNDCNT  EQU     $A0             ; frames left on that step
BSPOLL  EQU     $A1             ; frames until the next /state
BSFRAME EQU     $A2             ; free-running frame counter
BSENT   EQU     $A3             ; EN*: what the bank being entered should do
BSPCNT  EQU     $A4             ; playerCount from the last reply
BSSTAT  EQU     $A5             ; game status from the last reply
BSMYST  EQU     $A6             ; YOUR player status
BSACT   EQU     $A7             ; the active player, $FF for nobody; at game
                                ;   over the winner
BSSEL   EQU     $AA             ; list cursor / menu item
BSCNT   EQU     $AB             ; rows on the table list -- LOBBY BANK ONLY
BSSHIP  EQU     $AB             ; the ship being placed -- PLACE BANK ONLY
BSCURX  EQU     $AC             ; the board cursor, 0-9
BSCURY  EQU     $AD
BSPRVAC EQU     $AE             ; previous activePlayer, for the turn edge
BSPRVST EQU     $AF             ; previous status, for the result edge...
BSPRVLP EQU     $B0             ; ...paired with the previous lastAttackPos
BSCLK   EQU     $B1             ; the local move clock, seconds
BSTICK  EQU     $B2             ; frames until it ticks
BSLIVE  EQU     $B3             ; the live enemy SEATS, as a bit mask
BSMODE  EQU     $B4             ; the layout: 0 two seats, 1 quadrants
BSDIR   EQU     $B5             ; 0 across, 1 down -- PLACE BANK ONLY
BSMHELP EQU     $B5             ; the help page is up -- MENU BANK ONLY
BSCLASS EQU     $B6             ; the screen class (CL*)
SHIPS   EQU     $B7             ; the five staged placements, $B7-$BB, each
                                ;   pos + 100*dir: PLACE and NET banks only
BSREDRW EQU     $BC             ; the composer's step: row * 2 + half
BSREQ2  EQU     $BD             ; the request staged for the next fetch, or
                                ;   RQSTATE
BSERR2  EQU     $BE             ; APICALL's result, parked across a switch
BSBLINK EQU     $BF             ; the blink: the pending ship while placing,
                                ;   the cursor on the small boards in play
BSILAT  EQU     $C0             ; THE INPUT LATCH: newly-pressed bits, OR'd in
                                ;   once a frame by DFRAME -- in EVERY bank --
                                ;   and drained by whichever hook cares.
                                ;   Nothing else keeps input alive while a
                                ;   poll or a compose is mapped
BSNLEN  EQU     $C1             ; the name's length, for AKWRITE and a
                                ;   re-edit: it has to survive the table list
BSHL    EQU     $C2             ; the row to highlight, $FF for none
BSHLA   EQU     $C3             ; the row HLSYNC last highlighted, $FF none.
                                ;   Row backgrounds are cartridge state and
                                ;   survive a bank switch, so every bank that
                                ;   moves the bar knows what to put back
; Your hulls as bits, for the two board rows of one small-board text row
; (HMASK, board.inc): bit x of a sixteen-bit word, row 2r then row 2r+1.
; COMPOSER AND PLACE BANKS ONLY.
BSHM0L  EQU     $C4
BSHM0H  EQU     $C5
BSHM1L  EQU     $C6
BSHM1H  EQU     $C7
BSOLDC  EQU     $C8             ; the pending ship's last drawn place, pos +
                                ;   100*dir, $FF if it was not drawn -- PLACE
                                ;   BANK ONLY
; The keyboard's -- NAME BANK ONLY, and dead across a bank switch.
EDCOL   EQU     $C4             ; the grid cursor's column, 0-31
EDROW   EQU     $C5             ; ...and row, 0-2
EDLEN   EQU     $C6             ; characters in the edit scratch
EDMENU  EQU     $C7             ; nonzero: ACCEPT / CANCEL / CLEAR is open
EDBEEP  EQU     $C8             ; frames left on the refusal's beep
; board.inc's scratch, live only inside one of its calls.
BSCMOD2 EQU     $C9             ; SCELL/BCELL: the cursor on this cell, or $FF
BSCELL  EQU     $CA             ; a cell index, or a half-built code
BSREVL  EQU     $CB             ; BCELL: whose hulls to show (0 yours, 5 the
                                ;   winner's) or $FF for none
BSHEND  EQU     $CC             ; HMASK/BHULL: where the five ships end
STKLOW  EQU     $CD             ; the stack must never reach below this

; ---------------- the wire format ----------------
; ?bin=1&v=2, little-endian. Header, 38 bytes, always present.
GOPLCNT EQU     0               ; playerCount, max 4
GOPRMPT EQU     1               ; prompt[33]
GOSTAT  EQU     34              ; ST*
GOPLST  EQU     35              ; YOUR player status
GOACTPL EQU     36              ; int8: $FF nobody, 0 = your turn; at game
                                ;   over (v=2) the WINNER's index
GOMVTIM EQU     37              ; seconds left, 0-250
GHDRLEN EQU     38

; Lobby body (status == STLOBBY).
GLSRVNM EQU     38              ; serverName[21]
GLPLYRS EQU     59              ; playerCount x LBSTRID
LBSTRID EQU     10
LBNAME  EQU     0               ; name[9]
LBSTAT  EQU     9               ; 3 = ready

; In-play body (status != STLOBBY).
GILASTP EQU     38              ; lastAttackPos, 0-99
GIMYSHP EQU     39              ; myShips[10]: [0-4] yours, [5-9] the winner's
GIPLYRS EQU     49              ; playerCount x PLSTRID, ONLY once the
                                ;   gamefields exist (status >= STSTART)
PLSTRID EQU     115
PLNAME  EQU     0               ; name[9]
PLSTAT  EQU     9
PLFIELD EQU     10              ; gamefield[100]: y*10+x, 0 sea 1 hit 2 miss
PLSHIPS EQU     110             ; shipsLeft[5]: 1 afloat, 0 sunk

; During STPLACE the player records are name+status ONLY -- 10 bytes, not
; 115. Never index a gamefield in the place phase.
PPSTRID EQU     10

; /tables: a count byte, then 36-byte records starting at offset 1.
TBSTRID EQU     36
TBID    EQU     0               ; table id[9]
TBNAME  EQU     9               ; name[21]
TBPLYRS EQU     30              ; players[6], the literal "cur / max"

GMAXLEN EQU     509             ; GIPLYRS + 4*PLSTRID -- fits slice 0 whole,
                                ;   which is why the reply window is 512
GMINLEN EQU     GHDRLEN
TMAXLEN EQU     361
MAXTBL  EQU     8               ; rows the list can show

; Game status.
STLOBBY EQU     0
STPLACE EQU     1
STSTART EQU     10
STMISS  EQU     11
STHIT   EQU     12
STSUNK  EQU     13
STOVER  EQU     99

; Player status.
PSPLAY  EQU     0
PSDEFT  EQU     1               ; defeated
PSVIEW  EQU     2               ; spectator
PSREADY EQU     3
PSPLACE EQU     10

; The screen class every sibling collapses the status to. A change of class
; -- or of seat count -- forces a full clear, because opaque overdraw cannot
; repair content that shrank.
CLLOBBY EQU     0
CLPLACE EQU     1
CLPLAY  EQU     2
CLOVER  EQU     3

BRDDIM  EQU     10
BRDCELL EQU     100
NSHIPS  EQU     5
MAXPLYR EQU     4
NAMEMAX EQU     8               ; the wire field is nine with the NUL

; ---------------- the glyphs that draw the boards ----------------
; The cartridge draws a code from K36USER up as a picture this client handed
; it once, at the cold start (FB_K36GLY; the pictures are src/boardglyph.inc,
; generated by tools/mkglyphs.py). A picture is a layer over a column PAIR,
; and the pair shows the XOR of its two columns, so a picture that draws in
; one column only sits beside anything in the other: each of those comes in
; two SIDES, 0 for an even column and 1 for an odd one.
;
; A row has ONE ink, so what a cell is has to be its shape, never its colour.
;
; SMALL CELLS put two board rows in one character, 3 pixels by 5 lines each,
; seven lines apart -- the four-seat boards, and your own beside the big one.
SWATER  EQU     0               ; the small states
SMISS   EQU     1
SHULL   EQU     2
SHIT    EQU     3
GLSMALL EQU     K36USER         ; + side*16 + top*4 + bottom
GLSCUR  EQU     K36USER+$20     ; + side*8 + half*4 + the other half's state:
                                ;   the cursor's crosshair in one half
GLPIP   EQU     K36USER+$30     ; + side*2 + sunk: one ship of a fleet
; BIG CELLS are one board cell a whole pair: the code in the even column and
; a space in the odd one. The two-seat target board, and the placement board.
GLBWAT  EQU     K36USER+$34     ; water
GLBMISS EQU     K36USER+$35
GLBHIT  EQU     K36USER+$36
GLBCUR  EQU     K36USER+$37     ; + 0 water, 1 miss, 2 hit: under the cursor
GLBHULL EQU     K36USER+$3A     ; + down*3 + part (0 bow, 1 middle, 2 stern)
GLBHHIT EQU     K36USER+$40     ; the same, hit
NGLYPH  EQU     $46

; ---------------- colours (NTSC) ----------------
; A row has one ink and one background. The page is the sea.
CBLACK  EQU     $00
CWHITE  EQU     $0E
CBG     EQU     $82             ; the page: deep water
CSTATB  EQU     $84             ; row 0, the status: a lighter blue
CCURSOR EQU     $44             ; the highlight: a list or menu selection
CGOLD   EQU     $1C             ; the status row's ink
CDIM    EQU     $08             ; a seat that is out. Not $00, which FNENDR's
                                ;   TEND reads as "keep"
CRED    EQU     $34             ; no cartridge at all

; ---------------- the game screen ----------------
; 14 rows x 36 columns on the cartridge's kernel.
;
; THREE OR FOUR SEATS (BSMODE 1): the family's quadrants, you bottom-left and
; the others clockwise from top-left, four small boards in two bands.
;
;   row 0       the status
;   row 1       the names over band A: a marker, the name, the fleet
;   rows 2-6    band A: two boards, ten small cells wide and five rows deep
;   row 7       the names over band B
;   rows 8-12   band B
;   row 13      the server's prompt, or the keys
;
; TWO SEATS (BSMODE 0): the enemy's board BIG on the left, a cell a pair and a
; row, and yours small on the right with the fleets under it.
;
;   row 0       the status
;   row 1       the enemy's name, and YOU
;   rows 2-11   the target board; yours on rows 2-6; the fleets on 8-11
;   row 12      the server's prompt
;   row 13      the keys
RSTAT   EQU     0
RLABA   EQU     1               ; quadrants: the names over band A
RBRDA   EQU     2               ;   band A's five rows
RLABB   EQU     7               ;   the names over band B
RBRDB   EQU     8               ;   band B
RFOOT   EQU     13              ; the prompt or the keys
RBIG    EQU     2               ; two seats: the target board's ten rows
RPRMPT  EQU     12              ;   the prompt
RFLT    EQU     8               ;   the fleets: rows 8-11
; Columns. A small board starts on an EVEN column, so its cells alternate the
; two sides of a pair; a big board starts on one too, a cell a pair.
CBRDL   EQU     2               ; quadrants: the left boards
CBRDR   EQU     22              ;   and the right ones
CBIG    EQU     2               ; two seats: the target board, cols 2-21
COWN    EQU     24              ;   your board, cols 24-33, and the panel
CCLOCK  EQU     33              ; the clock, three columns of the status row
CPANEL  EQU     23              ; placement: the ships' panel, its marker

; Slots: band*2 + half. Player i's slot is a layout table in board.inc.
SLTL    EQU     0
SLTR    EQU     1
SLBL    EQU     2
SLBR    EQU     3

; ---------------- timing, in frames ----------------
POLLFRM EQU     90              ; between /state polls in play, ~1.5s
LOBFRM  EQU     120             ; in the lobby, ~2s
OVERFRM EQU     180             ; at game over, ~3s: the server resets
FAILFRM EQU     150             ; after a failed poll
TURNFRM EQU     4               ; right after our own shot: the reply is it
BLINKFR EQU     16              ; the blink's half-period: a power of two
