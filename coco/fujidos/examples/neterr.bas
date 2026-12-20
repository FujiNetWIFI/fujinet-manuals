10 OPEN "I",#1,"N:https://httpbin.org/status/404"
20 PRINT "404 GIVES";NETERR(1)
30 CLOSE #1
40 OPEN "D",#1,"N:TCP://127.0.0.1:9"
