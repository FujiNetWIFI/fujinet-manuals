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
