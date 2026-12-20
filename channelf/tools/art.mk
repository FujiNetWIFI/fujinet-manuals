# art.mk -- the books' drawings of the cart, from the hardware's own shell.
#
#   make -f tools/art.mk          (from channelf/)
#
# The shell is fujinet-hardware's FujiNet-ChannelF-Shell.scad (PR #87, abfbafc); HW names the
# folder that holds it. Each part is exported where it sits in the closed cart, rendered with
# tools/stl2png.py (with --mark, so the callouts land on the real features) and printed as the
# booklet printed its photographs: a dot screen in black (tools/halftone.py --ink).
HW ?= $(HOME)/Workspace/fujinet-hardware-chf/Fairchild-Channel-F/FujiNet-ChannelF-Rev0/case
B := build/art
PARTS := top bottom door plunger board parts
STLS := $(PARTS:%=$(B)/%.stl)

# Where the features are, in the shell's frame (mm): X across from the left side seen from
# above with the door away, Y from the rear (grip) face, Z up from the outside bottom. From
# board-anchors.scad through the shell's cx()/cy() (X = 150.5 - x, Y = y - 12.7) and the
# case-spec's heights (F.Cu at Z 8.9, roof at 18.7).
MARKS := --mark usb 19.5,0,10.5 --mark sd 35.2,1,11.4 --mark reset 51.5,17.3,19.3 \
         --mark bootsel 59.5,39.7,18.7 --mark s3boot 69,39.7,18.7 --mark s3en 78.5,39.7,18.7 \
         --mark ledws 55.1,26.7,18.7 --mark ledrp 48.9,26.7,18.7 \
         --mark door 50.5,140,9 --mark label 50.5,84,18.7 --mark grip 80,6,18.7

COLOURS := --part $(B)/bottom.stl '\#e2e2e2' --part $(B)/top.stl '\#ffffff' \
           --part $(B)/door.stl '\#d0d0d0' --part $(B)/plunger.stl '\#202020' \
           --part $(B)/board.stl '\#5a5a5a' --part $(B)/parts.stl '\#505050'

all: images/cart-rear.png images/cart-front.png

$(B)/wrap.scad:
	@mkdir -p $(B)
	printf 'include <%s/FujiNet-ChannelF-Shell.scad>\nwhich = "top";\nif (which == "top") top_half();\nelse if (which == "bottom") bottom_half();\nelse if (which == "door") door_closed(0);\nelse if (which == "plunger") plunger_fitted();\nelse if (which == "board") board();\nelse if (which == "parts") parts();\n' "$(HW)" > $@

$(B)/%.stl: $(B)/wrap.scad
	openscad -q -D 'part="none"' -D 'which="$*"' -o $@ $<

$(B)/cart-rear.png: $(STLS) tools/stl2png.py
	python3 tools/stl2png.py $(COLOURS) $(MARKS) --azim 330 --elev 28 --width 1600 --out $@

$(B)/cart-front.png: $(STLS) tools/stl2png.py
	python3 tools/stl2png.py $(COLOURS) $(MARKS) --azim 210 --elev 30 --width 1600 --out $@

images/cart-%.png: $(B)/cart-%.png tools/halftone.py
	python3 tools/halftone.py $< $@ --cell 6 --lines 60 --white 238 --ink 231f1e
	cp $(B)/cart-$*.json images/cart-$*.json

.PHONY: all
