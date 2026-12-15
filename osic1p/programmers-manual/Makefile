# FUJINET SUPERBOARD II / CHALLENGER 1P PROGRAMMERS MANUAL (preliminary)
# In the style of Ohio Scientific's August 1978 "Superboard II / Challenger 1P Users Manual".
# Needs Typst 0.14 or later; the fonts, images and style are shared in ../

TYPST := $(firstword $(wildcard /usr/bin/typst) $(shell command -v typst 2>/dev/null))
PDF   := fujinet-programmers-manual-osic1p.pdf
TFLAGS := --root .. --font-path ../fonts --ignore-system-fonts

all: $(PDF)

$(PDF): $(wildcard *.typ) ../common/osi.typ $(wildcard screens/*.bin) tools/commands.json \
	    $(wildcard listings/*/*.s listings/*/*.inc listings/*/*.bas listings/*/*.c listings/*/*.py) $(wildcard ../fonts/*)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

watch:
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)

preview: $(PDF)
	mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 72 manual.typ "preview/page-{0p}.png"

# The screens come from the listings' scenarios (listings/README.md).
screens:
	$(MAKE) -C listings check

# make images: re-render the drawings (../tools/images.mk).
include ../tools/images.mk

# The GitHub-wiki edition: wiki/template.md with the screens inlined as text.
WIKI := wiki/FujiNet-Programmers-Manual-for-the-Superboard-II-and-Challenger-1P.md
wiki:
	mkdir -p wiki/images
	python3 ../tools/mkwiki.py wiki/template.md $(WIKI)

check: $(PDF)
	@python3 tools/cmdcheck.py
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'

clean:
	rm -rf $(PDF) preview

.PHONY: all watch preview screens listings wiki check clean

listings:
	$(MAKE) -C listings
