10 OPEN "I",#1,"N:https://httpbin.org/html"
20 HTMLPARSE #1
30 PRINT HTMLQUERY$(1,"h1")
40 CLOSE #1
