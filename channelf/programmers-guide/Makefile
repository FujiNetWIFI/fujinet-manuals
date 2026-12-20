# FujiNet for the Fairchild Channel F: Programmer's Guide.
#
#   make            the PDF
#   make refcheck   cmdcheck (the reference covers what the firmware dispatches),
#                   every Command Reference example run on the rig, and refcov
#                   (every entry complete, every run passed): prints the count;
#                   then the results go where the PDF reads them (ref/results.json)
#   make screens    the programs' screens, from the last listings check
#   make check      refcheck, the programs (make -C listings check), the snippets,
#                   the F8 table, the PDF, and the PDF's own checks: fonts, an even
#                   page count, no unresolved reference, nothing outside the page
#   make wiki       the GitHub-wiki edition in wiki/
#   make clean-checks
PDF := fujinet-programmers-guide-channelf.pdf
TYPST := typst compile --root .. --font-path ../fonts --ignore-system-fonts
F8DASM ?= $(HOME)/Workspace/mame-chf-manuals/src/devices/cpu/f8/f8dasm.cpp
SRC := $(wildcard *.typ) ../common/fairchild.typ $(wildcard screens/*.svg) \
       $(wildcard listings/*.asm) $(wildcard listings/*.inc) $(wildcard ref/*.asm) \
       $(wildcard snippets/*.asm) tools/commands.json ref/results.json f8table.json
.PHONY: all refcheck screens check pdfcheck wiki clean-checks f8table snippets

all: $(PDF)

$(PDF): $(SRC)
	$(TYPST) manual.typ $@

refcheck:
	$(MAKE) -C listings all		# FUJI_MOUNT_IMAGE's example mounts hello.bin
	python3 tools/cmdcheck.py
	python3 tools/refrun.py
	python3 tools/refcov.py --results
	cp build/refresults.json ref/results.json

screens:
	@mkdir -p screens
	@for v in listings/build/run/*/*.vram; do \
	    python3 ../tools/chf2svg.py $$v screens/$$(basename $$v .vram).svg; done
	@echo "screens: $$(ls screens/*.svg | wc -l)"

snippets:
	snippets/check.sh

f8table:
	python3 ../tools/f8table.py $(F8DASM) f8table.json listings/*.asm listings/*.inc \
	    ref/*.asm snippets/*.asm

check: refcheck snippets f8table
	$(MAKE) -C listings check
	$(MAKE) screens
	$(MAKE) $(PDF)
	$(MAKE) pdfcheck

pdfcheck: $(PDF)
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu -e newcm \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'
	@! pdftotext $(PDF) - | grep -n '??' || { echo "check: unresolved reference" >&2; exit 1; }
	@echo "refs: ok"
	python3 ../tools/layoutcheck.py $(PDF)

wiki:
	python3 ../tools/typ2wiki.py . wiki/FujiNet-Programmers-Guide-for-the-Fairchild-Channel-F.md \
	    "FujiNet Programmer's Guide for the Fairchild Channel F"

clean-checks:
	rm -rf build/ref build/refresults.json build/snippets
	$(MAKE) -C listings clean
