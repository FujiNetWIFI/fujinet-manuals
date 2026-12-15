# FUJINET ZX SPECTRUM PROGRAMMING -- the Programmer's Manual (preliminary)
# In the style of Steven Vickers' "ZX Spectrum BASIC Programming" (Sinclair Research, 1982/83).
# Needs Typst 0.14 or later and python3; the fonts, images and style are shared in ../

TYPST := $(firstword $(wildcard /usr/bin/typst) $(shell command -v typst 2>/dev/null))
PDF   := fujinet-programmers-manual-zxspectrum.pdf
TFLAGS := --root .. --font-path ../fonts --ignore-system-fonts

SCR := $(wildcard screens/*.scr)
SVG := $(SCR:.scr=.svg)
LISTINGS := $(wildcard listings/*/*.bas listings/*/*.asm listings/*/*.inc listings/*/*.c)

all: $(PDF)

$(PDF): $(wildcard *.typ) ../common/sinclair.typ $(SVG) $(LISTINGS) tools/commands.json \
	    $(wildcard ../images/*) $(wildcard ../fonts/*)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

screens/%.svg: screens/%.scr ../tools/scr2svg.py
	python3 -I ../tools/scr2svg.py $< $@

watch: $(SVG)
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)

preview: $(PDF)
	rm -rf preview
	mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 72 manual.typ "preview/page-{0p}.png"

# The listings, built and proven (listings/README.md).
listings:
	$(MAKE) -C listings
check-listings:
	$(MAKE) -C listings check

# The screens: each screens/*.steps through the listings' rig with a `shot` step, the home
# network's name in place of the rig's, and the books' host slots.
screens: listings
	for s in screens/*.steps; do \
	    FN_SHOT_NET=1 FN_SHOT_VERSION=v1.6-zx-dev RIG_SHOTS=screens \
	    RIG_INI=$(CURDIR)/../users-manual/screens/fnconfig.ini listings/rig.sh $$s || exit 1; \
	done
	$(MAKE) $(SVG)

-include ../tools/images.mk

WIKI := wiki/FujiNet-Programmers-Manual-for-the-ZX-Spectrum.md
wiki: $(SVG)
	mkdir -p wiki/images
	python3 -I ../tools/typ2wiki.py . $(WIKI) "FujiNet ZX Spectrum Programming: the Programmer's Manual"

check: $(PDF)
	@python3 tools/cmdcheck.py
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu -e newcm \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'

clean:
	rm -rf $(PDF) preview screens/*.svg

.PHONY: all watch preview listings check-listings screens wiki check clean
