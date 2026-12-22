; The ROM's D boots OS-65D from the card's drive A; BEXEC* line 1 loads FujiNet
; BASIC; 9 at the menu leaves BASIC at Ok with LIST and NEW on; NEW clears BEXEC*.
wait "D/C/W/M" 10
key "SHIFT LOCK"
type D
wait "Tutorial disk" 90
sleep 3
type 9\r
wait "system is now open" 30
wait "Ok" 10
cmd NEW 30
