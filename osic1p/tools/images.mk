# images.mk -- the C1P books' line art, shared by both books.
# Include it from a book's Makefile (the book directory is the working directory):
#     include ../tools/images.mk
# then `make images` rebuilds every plate in ../images/ from:
#   kicad-cli      the FujiNet-C1P Rev0 board and its 3D models, a part group per STL
#   make_c1p.py    a parametric Challenger 1P, and the scene with the card and ribbon
#   stl2png.py     the flat-shaded, black-contour renderer the other FujiNet books use
#   halftone.py    the flat tones as a 1978 dot screen, outlines solid, paper white
# Needs python3 + numpy + Pillow, KiCad 10's kicad-cli, and a fujinet-hardware checkout.
# The STLs are scratch: they go to ../build/stl, which git ignores.

OSI     ?= ..
TOOLS   := $(OSI)/tools
STL     ?= $(OSI)/build/stl
IMG     := $(OSI)/images
RAW     := $(OSI)/build/raw
HWPCB   ?= $(HOME)/Workspace/fujinet-hardware/OSI-Challenger-1P/FujiNet-C1P-Rev0/FujiNet-C1P-Rev0.kicad_pcb
RENDER  := python3 $(TOOLS)/stl2png.py --levels 0.86,0.94,1.0
SCREEN  := python3 $(TOOLS)/halftone.py
CROP    := python3 $(TOOLS)/trim.py
KSTL    := kicad-cli pcb export stl -f --no-dnp

# tones: the board paper-white with dark silkscreen, parts in greys the screen dots
CARD = --part $(STL)/card_board.stl "\#f6f6f3" --part $(STL)/card_silk.stl "\#4a4a4a" \
       --part $(STL)/card_sockets.stl "\#303030" --part $(STL)/card_s3.stl "\#c9c9c5" \
       --part $(STL)/card_metal.stl "\#c2c2be" --part $(STL)/card_switch.stl "\#5a5a5c" \
       --part $(STL)/card_led.stl "\#ffffff" --part $(STL)/card_parts.stl "\#8a8a8a"
C1P  = --part $(STL)/c1p_body.stl "\#f3f2ed" --part $(STL)/c1p_cheeks.stl "\#e2e0d9" \
       --part $(STL)/c1p_deck.stl "\#cfcec8" --part $(STL)/c1p_keys.stl "\#78787b" \
       --part $(STL)/c1p_plate.stl "\#c6c8cc"
SYS  = --part $(STL)/sys_board.stl "\#f6f6f3" --part $(STL)/sys_silk.stl "\#4a4a4a" \
       --part $(STL)/sys_sockets.stl "\#303030" --part $(STL)/sys_s3.stl "\#c9c9c5" \
       --part $(STL)/sys_metal.stl "\#c2c2be" --part $(STL)/sys_switch.stl "\#5a5a5c" \
       --part $(STL)/sys_led.stl "\#ffffff" --part $(STL)/sys_parts.stl "\#8a8a8a" \
       --part $(STL)/sys_spacers.stl "\#dddddd" --part $(STL)/sys_plug.stl "\#3a3a3a" \
       --part $(STL)/sys_ribbon.stl "\#e2e2de" --part $(STL)/sys_stripe.stl "\#555555" \
       --part $(STL)/sys_usb.stl "\#3c3c3c" --part $(STL)/sys_adapter.stl "\#eeeeea"

stl:
	mkdir -p $(STL)
	$(KSTL) --board-only -o $(STL)/card_board.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --no-components --include-silkscreen -o $(STL)/card_silk.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "J1,J2" -o $(STL)/card_sockets.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "U8" -o $(STL)/card_s3.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "J4,J5" -o $(STL)/card_metal.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "SW*" -o $(STL)/card_switch.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "D3" -o $(STL)/card_led.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "U1,U2,U3,U4,U5,U6,U7,U9,U10,U11,U12,U13,U14,D1,D2,Y1,L1,L2,F1,R*,C*" \
	    -o $(STL)/card_parts.stl $(HWPCB) > /dev/null 2>&1
	cd $(TOOLS) && python3 make_c1p.py $(abspath $(STL))

# Each plate: render, crop to the drawing, screen.
images: stl
	mkdir -p $(IMG) $(RAW)
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 30 --elev 38 --width 2000 --out $(RAW)/card-hero.png
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 0 --elev 90 --width 2000 --out $(RAW)/card-top.png
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 200 --elev 24 --width 2000 --out $(RAW)/card-edge.png
	$(RENDER) $(C1P) $(SYS) --depth-edge 1.2 --azim 28 --elev 32 --width 2200 --out $(RAW)/c1p-system.png
	$(RENDER) $(C1P) --depth-edge 1.2 --azim 22 --elev 30 --width 2000 --out $(RAW)/c1p.png
	for p in card-hero card-top card-edge c1p-system c1p; do \
	    cp $(RAW)/$$p.png $(RAW)/$$p-t.png && $(CROP) $(RAW)/$$p-t.png && \
	    $(SCREEN) $(RAW)/$$p-t.png $(IMG)/$$p.png --cell 6 --white 226 || exit 1; \
	done

.PHONY: stl images
