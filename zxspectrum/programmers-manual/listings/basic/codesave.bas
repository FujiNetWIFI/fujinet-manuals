10 REM codesave: the screen to SD
20 LET f$="N:SD:///zx/circle.scr"
30 CLS : CIRCLE 128,88,60
40 PRINT "Saved on the FujiNet"
50 %asave f$ CODE 16384,6912
60 CLS
70 %aload f$ CODE 16384
80 IF NOT POINT (188,88) THEN STOP
90 PRINT AT 1,0;"and loaded back."
