 rem hybrid.bas -- an F6 hybrid in batari Basic: four 4K banks, and the
 rem last one keeps the FujiNet mailbox at $1800-$1F1F. The game runs in
 rem bank 1; every statement that touches the mailbox is in bank 4, the
 rem only bank in which the mailbox can be seen.
 include fujinet.h
 include fujibas.h
 include devdefs.h
 set romsize 16k
 const FT_ROW0 = 18
 const FT_ROWS = 3
 const pfrowheight = 6
 dim gen = d
 dim frames = e
 dim visits = f
 COLUBK = 0
 COLUPF = $84
 playfield:
 ................................
 ................................
 ....XXXXX.X...X.....X.XXXXX.....
 ....X.....X...X.....X...X.......
 ....XXXX..X...X.....X...X.......
 ....X.....X...X.X...X...X.......
 ....X.....XXXXX..XXX..XXXXX.....
 ................................
end
 gosub fnhello bank4
main
 drawscreen
 frames = frames + 1
 if frames & 63 then goto main
 visits = visits + 1
 gosub fncount bank4
 goto main

 bank 2
 bank 3

 bank 4
 inline fujitext.asm
 data msg1
 "FUJINET 2600"
end
 data msg2
 "F6 HYBRID   "
end
fnhello
 FNH_ARM1 = FNAM1
 FNH_ARM2 = FNAM2
 FNH_TROW = 18
 for l = 0 to 11
 FNH_TCHR = msg1[l]
 next
 gosub fnend
 FNH_TROW = 19
 for l = 0 to 11
 FNH_TCHR = msg2[l]
 next
 gosub fnend
 return otherbank
fncount
 FNH_TROW = 20
 l = visits / 16
 gosub fnhex
 l = visits & 15
 gosub fnhex
 gosub fnend
 return otherbank
fnhex
 if l < 10 then FNH_TCHR = l + 48 : return
 FNH_TCHR = l + 55
 return
fnend
 gen = FNBTXG
 FNH_TEND = 0
 for l = 0 to 100
 if FNBTXG <> gen then return
 next
 return
