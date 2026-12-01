TYPST  := $(shell command -v typst 2>/dev/null || echo $(HOME)/.local/bin/typst)
PDF    := fujinet-owners-manual-5200.pdf
TFLAGS := --font-path fonts --ignore-system-fonts
# the hardware repo the cartridge drawing reads its anchors from (git show,
# nothing is written there)
HW     ?= $(HOME)/Workspace/fujinet-hardware
HWREV  ?= origin/master

$(PDF): manual.typ lib.typ figs.typ $(wildcard parts/*.typ) $(wildcard fonts/*) $(wildcard images/*/*.png) $(wildcard images/render/*.json)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

all: $(PDF)
watch:
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)
preview: $(PDF)
	rm -rf preview && mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 110 manual.typ "preview/p{0p}.png"
clean:
	rm -rf $(PDF) preview

# ---- the pictures (committed; these targets rebuild them) ----------------
# The cartridge is the book's own drawing, built round the Rev0 board's anchor
# file; the console and the controller are parametric (tools/make_a5200.py).
stl:
	python3 tools/make_cart.py "$(HW)" "$(HWREV)" build
	python3 tools/make_a5200.py build
images: stl
	python3 tools/views.py build images/render
	git -C "$(HW)" show $(HWREV):ATARI-5200/FujiNet-5200-Rev0/docs/board-top.png > build/board-top.png
	python3 tools/flatbg.py build/board-top.png images/render/board-inside.png

# ---- the screens: CONFIG and the games in the FujiNet MAME, against the
# book's own fujinet-pc and local servers (emu/bench.sh). CONFIG is the bytes
# the firmware bakes in; the games are the published images (emu/pub.sh),
# each pointed at its bench server --------------------------------------------
FWREPO ?= $(HOME)/Workspace/fujinet-firmware
FWREV  ?= origin/master
shots:
	mkdir -p build/games
	git -C "$(FWREPO)" show $(FWREV):pico/atari-5200/firmware/baked/fujiconfigrom.h > build/fujiconfigrom.h
	python3 tools/unbake.py build/fujiconfigrom.h build/games/config.a52
	emu/pub.sh
	emu/bench.sh up games
	emu/rooms.sh
	emu/tour.sh
	emu/games.sh
	emu/bench.sh down
	emu/mule.sh

# ---- the online library the book names (needs the network) --------------
LIBRARY := "apps.irata.online:/ATARI-5200/FUJINET/Battleship.a52" \
           "apps.irata.online:/ATARI-5200/FUJINET/Five Card Stud.a52" \
           "apps.irata.online:/ATARI-5200/FUJINET/Fujitzee.a52" \
           "apps.irata.online:/ATARI-5200/FUJINET/Texas Hold'em.a52" \
           "apps.irata.online:/ATARI-5200/FUJINET/lobby.a52" \
           "apps.irata.online:/mule/atari5200/mule.a52" \
           "apps.irata.online:/fujiblast/atari-5200/fujiblst.a52" \
           "apps.irata.online:/fujibarrage/atari5200/barrage.a52"
library:
	python3 tools/tnfsls.py apps.irata.online /ATARI-5200/FUJINET /mule/atari5200 \
	    /fujiblast/atari-5200 /fujibarrage/atari5200
check-library:
	python3 tools/tnfsls.py --check $(LIBRARY)

# ---- the wiki edition ------------------------------------------------------
wiki:
	python3 tools/mkwiki.py

# The checks: every screen word quoted is in the sources, no stranded lines,
# no fallback fonts, a page count the printer can fold.
check: $(PDF)
	python3 tools/strcheck.py
	python3 tools/widows.py $(PDF)
	python3 tools/fontcheck.py $(PDF) && echo "fonts: ok"
	@n=$$(pdfinfo $(PDF) | awk '/^Pages/{print $$2}'); [ $$((n % 4)) -eq 0 ] && echo "pages: $$n" || { echo "check: $$n pages is not a multiple of 4" >&2; exit 1; }

.PHONY: all watch preview clean stl images shots library check-library wiki check
