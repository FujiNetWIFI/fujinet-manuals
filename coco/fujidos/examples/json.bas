10 OPEN "I",#1,"N:https://httpbin.org/json"
20 JSONPARSE #1
30 PRINT JSONQUERY$(1,"/slideshow/title")
40 PRINT JSONQUERY$(1,"/slideshow/author")
50 FOR I=0 TO 1
60 PRINT I;JSONQUERY$(1,"/slideshow/slides/"+MID$(STR$(I),2)+"/title")
70 NEXT I
80 CLOSE #1
