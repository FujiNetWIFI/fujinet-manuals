# images.mk -- the TRS-80 Model I books' line art, shared by both books.
# Include it from a book's Makefile (the book directory is the working directory):
#     include ../tools/images.mk
# then `make images` rebuilds every plate in ../images/ from:
#   make_m1.py    a parametric Model I keyboard unit, Video Display and Expansion Interface
#   make_card.py  the FujiNet-TRS80M1 Rev0 case (OpenSCAD) and what shows through it
#   make_cable.py the 40-wire ribbon, its connectors, and the scenes that join them
#   stl2png.py    the flat-shaded, black-contour renderer the other FujiNet books use
# Needs python3 + numpy + Pillow, openscad, and a fujinet-hardware checkout (HWCASE).
# The STLs are scratch: they go to ../build/stl, which git ignores.

T80     ?= ..
TOOLS   := $(T80)/tools
STL     ?= $(T80)/build/stl
IMG     := $(T80)/images
HWCASE  ?= $(HOME)/Workspace/fujinet-hardware/TRS-80-Model-I/FujiNet-TRS80M1-Rev0/case
RENDER  := python3 $(TOOLS)/stl2png.py --levels 0.82,0.92,1.0
CROP    := python3 $(TOOLS)/trim.py

# tones: black-and-white line art, a few greys to keep parts apart
KU = --part $(STL)/m1_body.stl "\#d4d4d0" --part $(STL)/m1_plate.stl "\#f2f2ef" \
     --part $(STL)/m1_well.stl "\#4a4a48" --part $(STL)/m1_keys.stl "\#f7f7f5" \
     --part $(STL)/m1_dark.stl "\#3c3c3a" --part $(STL)/m1_board.stl "\#c4c4be" \
     --part $(STL)/m1_fingers.stl "\#8a8a86"
CARD = --part $(STL)/card_tray.stl "\#f3f3f0" --part $(STL)/card_lid.stl "\#f8f8f5" \
       --part $(STL)/card_pcb.stl "\#bdbdb6" --part $(STL)/card_dark.stl "\#3a3a38" \
       --part $(STL)/card_light.stl "\#f4f4f0" --part $(STL)/card_metal.stl "\#a8a8a4"
# a scene's placed card, connectors and ribbon: $(call SCENE,sys)
SCENE = --part $(STL)/$(1)_card_tray.stl "\#f3f3f0" --part $(STL)/$(1)_card_lid.stl "\#f8f8f5" \
        --part $(STL)/$(1)_card_pcb.stl "\#bdbdb6" --part $(STL)/$(1)_card_dark.stl "\#3a3a38" \
        --part $(STL)/$(1)_card_light.stl "\#f4f4f0" --part $(STL)/$(1)_card_metal.stl "\#a8a8a4" \
        --part $(STL)/$(1)_sock_body.stl "\#4a4a48" --part $(STL)/$(1)_sock_cover.stl "\#6a6a67" \
        --part $(STL)/$(1)_ribbon.stl "\#deded9" --part $(STL)/$(1)_ribbon_b.stl "\#deded9" \
        --part $(STL)/$(1)_stripe.stl "\#2b2b2a"
VD = --part $(STL)/sys_vd_case.stl "\#d4d4d0" --part $(STL)/sys_vd_front.stl "\#f0f0ed" \
     --part $(STL)/sys_vd_glass.stl "\#c9c9c5" --part $(STL)/sys_vd_knobs.stl "\#e8e8e4"
EI = --part $(STL)/daisy_ei_case.stl "\#d4d4d0" --part $(STL)/daisy_ei_lid.stl "\#e6e6e2" \
     --part $(STL)/daisy_ei_board.stl "\#c4c4be" --part $(STL)/daisy_ei_fingers.stl "\#8a8a86"
CONN = --part $(STL)/$(1)_conn_body.stl "\#4a4a48" --part $(STL)/$(1)_conn_cover.stl "\#6a6a67"
RIB = --part $(STL)/$(1)_ribbon.stl "\#deded9" --part $(STL)/$(1)_ribbon_b.stl "\#deded9" \
        --part $(STL)/$(1)_stripe.stl "\#2b2b2a"

stl:
	mkdir -p $(STL)
	cd $(TOOLS) && python3 make_m1.py $(abspath $(STL))
	cd $(TOOLS) && python3 make_card.py $(abspath $(STL)) $(HWCASE)
	cd $(TOOLS) && python3 make_cable.py $(abspath $(STL))

images: stl
	mkdir -p $(IMG)
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 45 --elev 26 --width 1600 \
	    --out $(IMG)/card-hero.png
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 135 --elev 22 --width 1600 \
	    --out $(IMG)/card-ports.png
	$(RENDER) $(CARD) --depth-edge 0.5 --azim 15 --elev 76 --width 1400 \
	    --focus 88,122,-113,-97,6,19 --bg "#ffffff" --out $(IMG)/card-dips.png
	$(RENDER) $(KU) --depth-edge 1.5 --azim 20 --elev 28 --width 1700 \
	    --out $(IMG)/m1-keyboard.png
	$(RENDER) $(KU) $(VD) $(call SCENE,sys) $(call CONN,sys) --depth-edge 1.5 \
	    --azim 30 --elev 30 --width 1800 --out $(IMG)/m1-system.png
	$(RENDER) $(KU) $(call CONN,rear) $(call RIB,rear) --depth-edge 1.0 \
	    --azim 124 --elev 19 --width 1500 --focus -20,150,160,340,0,95 \
	    --bg "#ffffff" --out $(IMG)/m1-rear-ribbon.png
	$(RENDER) $(KU) $(EI) $(call SCENE,daisy) $(call CONN,daisy_k) $(call CONN,daisy_e) \
	    --depth-edge 1.5 --azim 74 --elev 26 --width 1800 --out $(IMG)/ei-daisy.png
	$(CROP) $(IMG)/card-hero.png $(IMG)/card-ports.png $(IMG)/card-dips.png \
	    $(IMG)/m1-keyboard.png $(IMG)/m1-system.png $(IMG)/m1-rear-ribbon.png \
	    $(IMG)/ei-daisy.png
	python3 $(TOOLS)/make_cover_art.py $(IMG)/m1-system.png $(IMG)/cover-m1.png

.PHONY: stl images
