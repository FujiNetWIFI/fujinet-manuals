10 OPEN "P",#1,"N:https://httpbin.org/post"
20 HEADER #1,"Content-Type: text/plain"
30 PRINT #1,"HELLO FROM A COCO";
40 JSONPARSE #1
50 PRINT JSONQUERY$(1,"/data")
60 CLOSE #1
