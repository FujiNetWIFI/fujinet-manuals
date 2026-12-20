# FujiNet for the Fairchild Channel F: Owner's Manual.
#
#   make            the PDF
#   make screens    every screen again, from screens/*.steps, on the private rig
#   make art        the cartridge drawings, from the hardware's shell (../tools/art.mk)
#   make check      fonts, an even page count, no unresolved reference, nothing off the page
#   make wiki       the GitHub-wiki edition in wiki/
PDF := fujinet-owners-manual-channelf.pdf
TYPST := typst compile --root .. --font-path ../fonts --ignore-system-fonts
SRC := $(wildcard *.typ) ../common/fairchild.typ $(wildcard screens/*.svg) \
       $(wildcard ../images/*.png)
SHOTS := ../build/shots

all: $(PDF)

$(PDF): $(SRC)
	$(TYPST) manual.typ $@

# the contents page's photograph, screened as the booklet printed its photographs; the
# photograph itself is not in the repository
PHOTO ?= $(HOME)/Pictures/FairchildChannelF.webp
photo:
	python3 ../tools/photohalf.py $(PHOTO) ../images/console-photo.png --crop 0,170,1381,869 \
	    --width 1500 --cell 6 --contrast 1.25 --gamma 0.95

screens:
	cd .. && tools/fixtures.sh build/fixtures/irata
	@for s in screens/*.steps; do \
	    n=$$(basename $$s .steps); \
	    echo "== $$n"; \
	    (cd .. && tools/shoot.sh owners-manual/$$s build/shots/$$n) || { \
	        tail -20 $(SHOTS)/$$n/drive.log; exit 1; }; \
	    for v in $(SHOTS)/$$n/*.vram; do \
	        python3 ../tools/chf2svg.py $$v screens/$$(basename $$v .vram).svg; done; \
	done
	@if [ -x games/shoot-all.sh ]; then games/shoot-all.sh; fi

art:
	cd .. && $(MAKE) -f tools/art.mk

check: $(PDF)
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu -e newcm \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'
	@! pdftotext $(PDF) - | grep -n '??' || { echo "check: unresolved reference" >&2; exit 1; }
	@echo "refs: ok"
	python3 ../tools/layoutcheck.py $(PDF)

wiki:
	python3 ../tools/typ2wiki.py . wiki/FujiNet-Owners-Manual-for-the-Fairchild-Channel-F.md \
	    "FujiNet Owner's Manual for the Fairchild Channel F"

.PHONY: all screens art photo check wiki
