TYPST := $(shell command -v typst 2>/dev/null || echo $(HOME)/.local/bin/typst)
PDF   := fujinet-fujidos-manual-coco.pdf

# The FujiDOS 1.3 release (ROMs and test disk) and the FujiNet Go CoCo
# desktop the rig is built from.  See README.md.
FDREL  ?= $(HOME)/Workspace/fujidos-coco/release-1.3
FDSRC  ?= $(HOME)/Workspace/fujidos-coco
export FDREL FDSRC

all: $(PDF)

$(PDF): manual.typ style.typ $(wildcard ch/*.typ) $(wildcard fonts/*) \
        $(wildcard images/*) $(wildcard screens/*) $(wildcard listings/*) \
        $(wildcard examples/*)
	$(TYPST) compile --font-path fonts manual.typ $(PDF)

watch:
	$(TYPST) watch --font-path fonts manual.typ $(PDF)

preview: $(PDF)
	rm -rf preview && mkdir -p preview
	$(TYPST) compile --font-path fonts --format png --ppi 110 \
	    manual.typ "preview/p{0p}.png"

# The headless Color Computer the examples run on.
rig: rig/out/fdrig
rig/out/fdrig: rig/fdrig.c rig/setup.sh
	rig/setup.sh rig/out

# Run every example on the rig and save its screen.  The book prints
# those screens, so a figure is always what FujiDOS 1.3 really did.
screens: rig
	python3 tools/rig.py all
	python3 tools/fprint-check.py

# The checks: every word the ROM knows has a card, every error code is
# in Appendix A, no fallback font crept into the PDF, and the back
# cover lands on an even page.
check: $(PDF)
	python3 tools/wordcheck.py
	python3 tools/errcheck.py
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' \
	    | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e 'DejaVu' \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } \
	    || echo "fonts: ok"
	@n=$$(pdfinfo $(PDF) | awk '/^Pages:/{print $$2}'); \
	    echo "pages: $$n"; [ $$((n % 2)) -eq 0 ] \
	    || { echo "check: odd page count, the back cover is a right page" >&2; exit 1; }

clean:
	rm -rf $(PDF) preview

.PHONY: all watch preview rig screens check clean
