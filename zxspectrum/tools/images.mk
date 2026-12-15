# images.mk -- the ZX Spectrum books' drawings of the card, shared by both books.
# Include it from a book's Makefile (the book directory is the working directory):
#     -include ../tools/images.mk
# then `make images` rebuilds the card's drawings in ../images/ from:
#   kicad-cli    the FujiNet-ZX Rev0 board and its 3D models, a part group per STL, in the
#                shell's frame (X east of J1's centre, Y north of the board's south edge)
#   openscad     the Rev0 shell's two halves and plungers as fitted (case/FujiNet-ZX-Shell.scad)
#   stl2png.py   the flat-shaded, black-contour renderer the other FujiNet books use
#   halftone.py  the flat tones as a dot screen, outlines solid, paper white
#   anchors.py   the shell's anchors (buttons, holes, lights, ports) as JSON for the plan views
# Needs python3 + numpy + Pillow, KiCad 10's kicad-cli, openscad, and a fujinet-hardware
# checkout with Sinclair-ZX-Spectrum/FujiNet-ZX-Rev0 (HWZX). The STLs are scratch, in
# ../build/stl, which git ignores.

ZXB     ?= ..
TOOLS   := $(ZXB)/tools
STL     ?= $(ZXB)/build/stl
IMG     := $(ZXB)/images
RAW     := $(ZXB)/build/raw
HWZX    ?= $(HOME)/Workspace/fujinet-hardware-zx/Sinclair-ZX-Spectrum/FujiNet-ZX-Rev0
HWPCB   := $(HWZX)/FujiNet-ZX-Rev0.kicad_pcb
SHELL_SCAD := $(HWZX)/case/FujiNet-ZX-Shell.scad
RENDER  := python3 $(TOOLS)/stl2png.py --levels 0.84,0.93,1.0
SCREEN  := python3 $(TOOLS)/halftone.py
CROP    := python3 $(TOOLS)/trim.py
# J1's centre and the board's south edge (the hardware's placement.X_CENTER, Y_SOUTH)
KSTL    := kicad-cli pcb export stl -f --no-dnp --user-origin 120x150mm
PARTS   := U1,U2,U3,U4,U5,U6,U7,U8,U9,U10,U11,U12,U13,U14,U15,U16,U18,U19,U20,U21,U22,U23,R*,C*,L*,Y*,F*,RN*,D2,J3

# tones: board paper-white with dark silkscreen; parts in greys the dot screen keeps apart
CARD = --part $(STL)/card_board.stl "\#f6f6f3" --part $(STL)/card_silk.stl "\#4a4a4a" \
       --part $(STL)/card_j1.stl "\#3a3a3a" --part $(STL)/card_s3.stl "\#c9c9c5" \
       --part $(STL)/card_metal.stl "\#bdbdb9" --part $(STL)/card_switch.stl "\#6a6a6c" \
       --part $(STL)/card_led.stl "\#ffffff" --part $(STL)/card_parts.stl "\#8a8a8a"
# the white shell closed, the sawn socket under it, the tab and the ports showing
CASE = --part $(STL)/shell_top.stl "\#f4f4f1" --part $(STL)/shell_bottom.stl "\#e6e6e2" \
        --part $(STL)/shell_plungers.stl "\#d8d8d4" --part $(STL)/card_j1.stl "\#3a3a3a" \
        --part $(STL)/card_board.stl "\#cfcfca" --part $(STL)/card_metal.stl "\#bdbdb9"

define SCAD_PART
	printf 'include <%s>\n%s\n' "$(SHELL_SCAD)" "$(2)" > $(STL)/$(1).scad
	openscad -q -o $(STL)/$(1).stl -D 'part="none"' $(STL)/$(1).scad
endef

stl:
	mkdir -p $(STL)
	$(KSTL) --board-only -o $(STL)/card_board.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --no-components --include-silkscreen -o $(STL)/card_silk.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "J1" -o $(STL)/card_j1_raw.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "U17" -o $(STL)/card_s3.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "J4,J5,J6,J7" -o $(STL)/card_metal.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "SW*" -o $(STL)/card_switch.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "D1,D3" -o $(STL)/card_led.stl $(HWPCB) > /dev/null 2>&1
	$(KSTL) --no-board-body --component-filter "$(PARTS)" -o $(STL)/card_parts.stl $(HWPCB) > /dev/null 2>&1
	# J1 with its overhang's end walls sawn off at |X| 35.56, as fitted
	printf 'difference() {\n  import("%s", convexity = 10);\n  for (x = [35.56, -65.56]) translate([x, -30, -30]) cube([30, 29.6, 60]);\n}\n' \
	    "$(abspath $(STL))/card_j1_raw.stl" > $(STL)/card_j1.scad
	openscad -q -o $(STL)/card_j1.stl $(STL)/card_j1.scad
	$(call SCAD_PART,shell_top,top_half();)
	$(call SCAD_PART,shell_bottom,bottom_half();)
	$(call SCAD_PART,shell_plungers,plungers_fitted();)
	python3 $(TOOLS)/anchors.py $(HWZX)/case/board-anchors.scad $(IMG)/anchors.json

# Each drawing: render, crop to the drawing, screen. The plan views are cut to a fixed box
# (PLAN, in the shell's frame), not cropped, so the books can put labels at the anchors.
PLAN := -76,52,-12,110,-12,20
images: stl
	mkdir -p $(IMG) $(RAW)
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 0 --elev 90 --width 2200 --focus $(PLAN) --out $(RAW)/card-top.png
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 24 --elev 40 --width 2200 --out $(RAW)/card-board.png
	$(RENDER) $(CASE) --cull --depth-edge 0.6 --azim 40 --elev 28 --width 2200 --out $(RAW)/card-hero.png
	$(RENDER) $(CASE) --cull --depth-edge 0.6 --azim 0 --elev 90 --width 2200 --focus $(PLAN) --out $(RAW)/card-plan.png
	$(RENDER) $(CASE) --cull --depth-edge 0.6 --azim 90 --elev 0 --width 2200 --out $(RAW)/card-west.png
	$(RENDER) $(CASE) --cull --depth-edge 0.6 --azim -90 --elev 0 --width 2200 --out $(RAW)/card-east.png
	for p in card-board card-hero card-west card-east; do \
	    cp $(RAW)/$$p.png $(RAW)/$$p-t.png && $(CROP) $(RAW)/$$p-t.png && \
	    $(SCREEN) $(RAW)/$$p-t.png $(IMG)/$$p.png --cell 6 --white 226 || exit 1; \
	done
	for p in card-top card-plan; do \
	    $(SCREEN) $(RAW)/$$p.png $(IMG)/$$p.png --cell 6 --white 226 || exit 1; \
	done
	printf '{"box": [%s]}\n' "$(PLAN)" > $(IMG)/plan-box.json

.PHONY: stl images
