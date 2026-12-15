# FUJINET ZX SPECTRUM USER'S MANUAL (preliminary)
# In the style of Sinclair Research's 1982 "ZX Spectrum Introduction".
# Needs Typst 0.14 or later and python3; the fonts, images and style are shared in ../

TYPST := $(firstword $(wildcard /usr/bin/typst) $(shell command -v typst 2>/dev/null))
PDF   := fujinet-users-manual-zxspectrum.pdf
TFLAGS := --root .. --font-path ../fonts --ignore-system-fonts

SCR := $(wildcard screens/*.scr)
SVG := $(SCR:.scr=.svg)

all: $(PDF)

$(PDF): $(wildcard *.typ) ../common/sinclair.typ $(SVG) $(PRN) $(wildcard ../images/*) $(wildcard ../fonts/*)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

PRN := $(patsubst %.pdf,%.png,$(wildcard screens/*.pdf))

# What the FujiNet printed: its PDF's first page as a picture, cut to the print.
screens/%.png: screens/%.pdf
	pdftoppm -r 300 -png -f 1 -l 1 -singlefile $< $(basename $@)
	python3 -I ../tools/trim.py $@

# A screen as the Spectrum drew it: ../tools/scr2svg.py.
screens/%.svg: screens/%.scr ../tools/scr2svg.py
	python3 -I ../tools/scr2svg.py $< $@

watch: $(SVG)
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)

preview: $(PDF)
	rm -rf preview
	mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 72 manual.typ "preview/page-{0p}.png"

# The screens: every screens/*.steps through the MAME rig (../tools/shoot.sh; FW, FNPC).
screens:
	../tools/shoot.sh .
	$(MAKE) $(SVG) $(PRN)

# make images: re-render the drawings (../tools/images.mk).
-include ../tools/images.mk

# The GitHub-wiki edition, made from the same sources (../tools/typ2wiki.py).
WIKI := wiki/FujiNet-Users-Manual-for-the-ZX-Spectrum.md
wiki: $(SVG)
	mkdir -p wiki/images
	python3 -I ../tools/typ2wiki.py . $(WIKI) "FujiNet ZX Spectrum Introduction: the User's Manual"

check: $(PDF)
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu -e newcm \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'

clean:
	rm -rf $(PDF) preview screens/*.svg

.PHONY: all watch preview screens wiki check clean
