10 OPEN "I",#1,"N:https://httpbin.org/xml"
20 XMLPARSE #1
30 PRINT XMLQUERY$(1,"/slideshow/@title")
40 PRINT XMLQUERY$(1,"/slideshow/@author")
50 PRINT XMLQUERY$(1,"/slideshow/slide/title")
60 CLOSE #1
