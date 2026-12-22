# OS-65D FUJINET BASIC USERS MANUAL (preliminary)
# In the style of Ohio Scientific's August 1978 "Superboard II / Challenger 1P Users
# Manual", as the other C1P books here. Needs Typst 0.14 or later; the fonts and the
# style are shared in ../
#
#   make            the PDF
#   make check      every command has its entry, every program and screen its run;
#                   the fonts; an even page count
#   make screens    run every program and capture every screen again (tools/rig.sh:
#                   MAME's c1pfn, fujinet-pc, private servers; FNOSI built)
#   make listing    copy FujiNet BASIC's source from FNOSI into listing/
#   make wiki       the GitHub-wiki edition, from wiki/template.md

TYPST := $(firstword $(wildcard /usr/bin/typst) $(shell command -v typst 2>/dev/null))
PDF   := fujinet-basic-users-manual-osic1p.pdf
TFLAGS := --root .. --font-path ../fonts --ignore-system-fonts
FNOSI ?= $(HOME)/Workspace/fujinet-osi/osi-65d-with-fujinet-basic

# owndisk before ownboot: ownboot boots the disk owndisk made
RUNS := start myip readall conventions fs wide library whereami echo logins http printer \
        owndisk ownboot

all: $(PDF)

$(PDF): $(wildcard *.typ) ../common/osi.typ $(wildcard screens/*) $(wildcard programs/*) \
        $(wildcard listing/*) $(wildcard ../fonts/*)
	$(TYPST) compile $(TFLAGS) manual.typ $(PDF)

watch:
	$(TYPST) watch $(TFLAGS) manual.typ $(PDF)

preview: $(PDF)
	mkdir -p preview
	$(TYPST) compile $(TFLAGS) --format png --ppi 72 manual.typ "preview/page-{0p}.png"

screens:
	@for run in $(RUNS); do FNOSI=$(FNOSI) ./tools/rig.sh $$run || exit 1; done

listing:
	cp $(FNOSI)/src/fujnet.s $(FNOSI)/src/*.inc $(FNOSI)/src/fujnet.cfg listing/

WIKI := wiki/OS-65D-FujiNet-BASIC-Users-Manual.md
wiki:
	python3 -I ../tools/mkwiki.py wiki/template.md $(WIKI)

check: $(PDF)
	@python3 -I tools/cmdcheck.py listing/hook.inc .
	@cmp -s listing/hook.inc $(FNOSI)/src/hook.inc 2>/dev/null || \
	    echo "check: listing/ differs from $(FNOSI)/src (make listing?)" >&2
	@pdffonts $(PDF) | awk 'NR>2{print $$1}' | sed 's/^[A-Z]*+//' | sort -u | tee /dev/stderr \
	    | grep -qi -e libertinus -e dejavu \
	    && { echo "check: a fallback font is embedded" >&2; exit 1; } || echo "fonts: ok"
	@pdfinfo $(PDF) | awk '/^Pages:/{print "pages:", $$2; if ($$2 % 2) {print "check: odd page count" > "/dev/stderr"; exit 1}}'

clean:
	rm -rf $(PDF) preview build

.PHONY: all watch preview screens listing wiki check clean
