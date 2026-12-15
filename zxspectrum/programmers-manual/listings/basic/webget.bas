10 REM webget: a page by HTTP
20 LET u$="N:HTTP://127.0.0.1:8096"
30 %open #4,u$+"/HELLO.TXT",4
40 INPUT #4;a$
50 PRINT a$
60 GO TO 40
