10 REM printer: text to port 11323
20 LET a$="FujiNet text printer"
30 FOR i=1 TO LEN a$
40 OUT 11323,CODE a$(i)
50 NEXT i
60 OUT 11323,13
70 PRINT "Printed."
