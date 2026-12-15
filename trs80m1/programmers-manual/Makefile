# PROGRAMMER'S MANUAL FOR FUJINET — TRS-80 MODEL I (preliminary)
# In the style of Radio Shack's 1977 "User's Manual for Level 1".
# Needs Typst 0.14 or later; the fonts, images and style are shared in ../

TYPST := $(firstword $(wildcard /usr/bin/typst) $(shell command -v typst 2>/dev/null))
PDF   := fujinet-programmers-manual-trs80m1.pdf
TFLAGS := --root .. --font-path ../fonts --ignore-system-fonts

all: $(PDF)

$(PDF): manual.typ ../common/lien.typ $(wildcard screens/*.bin) $(wildcard ../images/*) \
        $(wildcard ../fonts/*) $(wildcard listings/*/*.bas listings/*/*.asm listings/*/*.c)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

watch:
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)

preview: $(PDF)
	mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 72 manual.typ "preview/page-{0p}.png"

# Build every program in listings/, and run each in the MAME rig (listings/README.md).
listings:
	$(MAKE) -C listings

# Re-capture the screens from the MAME rig (see ../tools/shoot.sh for FW and FNPC).
screens:
	../tools/shoot.sh .

# make images: re-render the drawings (../tools/images.mk).
include ../tools/images.mk

WIKI := wiki/FujiNet-Programmers-Manual-for-the-TRS-80-Model-I.md
wiki:
	mkdir -p wiki/images
	python3 ../tools/mkwiki.py wiki/template.md $(WIKI)

check: $(PDF)
	python3 tools/cmdcheck.py
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'

clean:
	rm -rf $(PDF) preview

.PHONY: all watch preview listings screens wiki check clean
