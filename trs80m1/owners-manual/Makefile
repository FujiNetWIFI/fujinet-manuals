# OWNER'S MANUAL FOR FUJINET — TRS-80 MODEL I (preliminary)
# In the style of Radio Shack's 1977 "User's Manual for Level 1".
# Needs Typst 0.14 or later; the fonts, images and style are shared in ../

TYPST := $(firstword $(wildcard /usr/bin/typst) $(shell command -v typst 2>/dev/null))
PDF   := fujinet-owners-manual-trs80m1.pdf
TFLAGS := --root .. --font-path ../fonts --ignore-system-fonts

all: $(PDF)

$(PDF): manual.typ ../common/lien.typ $(wildcard screens/*.bin) $(wildcard ../images/*) $(wildcard ../fonts/*)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

watch:
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)

preview: $(PDF)
	mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 72 manual.typ "preview/page-{0p}.png"

# Re-capture the screens from the MAME trs80fn rig (see ../tools/shoot.sh for FW and FNPC).
screens:
	../tools/shoot.sh .

# make images: re-render the drawings (../tools/images.mk).
include ../tools/images.mk

# The GitHub-wiki edition: wiki/template.md with the screens inlined as text.
WIKI := wiki/FujiNet-Owners-Manual-for-the-TRS-80-Model-I.md
wiki:
	mkdir -p wiki/images
	cp ../images/card-hero.png ../images/card-ports.png ../images/card-dips.png \
	    ../images/m1-rear-ribbon.png ../images/ei-daisy.png ../images/m1-system.png wiki/images/
	python3 ../tools/mkwiki.py wiki/template.md $(WIKI)

check: $(PDF)
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'

clean:
	rm -rf $(PDF) preview

.PHONY: all watch preview screens wiki check clean
