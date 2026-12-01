#import "../lib.typ": *

= M.U.L.E.

The classic game of settling the planet Irata, for four colonists on any
FujiNet machine at all -- the other three may be on an Atari computer, a 7800,
an Apple, a PC or a 2600, and the computer takes any empty seat. Twelve months
to claim land, outfit your M.U.L.E.s, and trade your way to the richest
colony. Everything is done with the joystick and *the button* -- the bottom
button.

#shots(("mule-land-grant", [The land grant]), ("mule-develop-town", [The town]),
  w: 1.72in)

== Quick Start

#steps(
  [*Load it.* In the Game Lobby choose *M.U.L.E.* and the table *Planet
   IRATA* (Section 11). Or load it from the browser: host
   *apps.irata.online*, folder *mule* #into *atari5200*, *mule.a52* -- a
   128K Super Cart.],
  [*Your name.* The title shows for a moment, then the game says
   #scr("CONNECTING...") and, if FujiNet does not know your name yet, asks
   #scr("YOUR NAME?"): push the stick up and down to choose a letter, press
   the button to take it, press the top button to rub one out, and #START
   when you are done.],
  [*A table.* From the browser, the game lists its tables
   (#scr("CHOOSE A TABLE")): choose one with the stick and press the button.
   Coming from the Lobby, you go straight to yours.],
  [*The colony room.* Push the stick left and right to choose your species,
   and press the button when you are ready (press it again if you are not).
   The game starts 31 seconds after the last person joins, or 6 seconds once
   everyone is ready. The computer plays every empty seat.],
  [*Play.* Each month runs through the steps on the next page. On your turn in
   town, press the button to start, walk with the stick, and press #START to
   end it early.],
)

#shot("mule-lobby", [The colony room: the species, who is ready, and the
  hints along the bottom], w: 2.3in)

#controls(title: [M.U.L.E.], w: 1.05in,
  [#stick("udlr")], [Walk; choose; move your auction line (up to sell, down
    to buy).],
  [#BOTTOM], [The button: ready, claim a plot, begin your turn, install a
    M.U.L.E., and every other “press the button” of the game.],
  [#START], [End your turn. On the name screen, done.],
  [#TOP], [On the name screen, rub out a letter.],
  [#kp(0)], [Sit out an auction.],
  [#HASH], [Sound off and on.],
  [#STAR], [Leave. In the colony room it leaves at once; during a game it
    asks first (#scr("LEAVE GAME? * AGAIN: YES")), and the computer takes
    over your colonist. At the table list, #STAR goes back to the FujiNet
    menu.],
)

#pagebreak(weak: true)
== Quick Reference: a Month on Irata

#tbl((0.95in, 1fr),
  th[Step], th[What you do],
  [*Summary*], [Everyone’s money, land and goods, best first. Press the button
    when you have read it.],
  [*Land Grant*], [One free plot a month. A square steps across the map:
    press the button when it is over the plot you want.],
  [*Land Auction*], [Some months only. Push up to bid, \$4 a step. Let go and
    you drift back down.],
  [*Development*], [Your turn. Press the button to start. The more Food you
    have, the longer it lasts. #START ends it early.],
  [*Production*], [The M.U.L.E.s work. Food is eaten, Energy is used, and some
    of what is left spoils.],
  [*Colony Event*], [Pests, pirates, acid rain, planetquakes: most months,
    something hits the whole colony.],
  [*Auctions*], [Smithore, Crystite, Food, then Energy. Push up to be a
    *Seller*, down to be a *Buyer*, or press #kp(0) to sit it out. Sellers walk
    down, Buyers walk up, and goods change hands where they meet. The store
    sells at the top and buys at the bottom.],
)

#shots(("mule-develop-map", [Development]), ("mule-trading", [Trading Food]),
  w: 1.72in)

=== In Town

#tbl((0.95in, 1fr),
  th[Place], th[What it is for],
  [*Corral*], [Buy a M.U.L.E. Walk it back in for a refund (not the outfit).],
  [*Outfitters*], [Fit it out for Food, Energy, Smithore or Crystite.],
  [*Your plot*], [Press the button to install it, or to swap it for the one
    there.],
  [*Assay Office*], [Press the button on a plot (no M.U.L.E. in tow) to take a
    sample, then bring it here.],
  [*Land Office*], [Then press the button on your plot to sell it at the next
    auction.],
  [*Pub*], [Ends your turn and pays: the more time left, the more it pays.],
  [*Wampus*], [Flashes in the mountains. Walk up with no M.U.L.E. and press
    the button.],
)

=== Watch Out

- A M.U.L.E. *runs away* on land that is not yours, without an outfit, or when
  your time runs out.
- Smithore and Crystite M.U.L.E.s cannot work on the river. Nothing goes in
  town.
- Every M.U.L.E. that is not making Energy uses 1 Energy a month. For each
  unit you are short, one plot makes nothing.
- Half of leftover Food and a quarter of leftover Energy spoil. You can hold
  at most 50 Smithore and 50 Crystite.
- If the colony runs out of *Food or Energy*, it fails at once and nobody
  wins.

=== Bonuses and Scoring

- *Three of a kind:* for every three plots you own that make the same good,
  each makes 1 more. *Neighbours:* a plot makes 1 more if a plot of yours
  beside it (not diagonally) makes the same good. No plot makes more than 8.
- *Your score* is your money, plus \$500 a plot (a plot with a M.U.L.E. adds
  its outfit price plus \$35), plus your goods at the store’s price. The
  richest colonist is the *First Founder*.

=== Tips

- Food by the river, Smithore on the mountains, Energy on the plains.
- Grow your own Food early, or your turns get too short to do anything else.
- Put the same good side by side, and on three plots or more.
- Assay before you dig. A High Crystite deposit is a winning ticket.

#rules[The whole game -- the colonists, the land, every phase of a month, the
auctions, every fortune and catastrophe -- is in the _M.U.L.E. Player’s
Guide_ from the FujiNet project. The 5200 plays like its Atari computer
edition.]
