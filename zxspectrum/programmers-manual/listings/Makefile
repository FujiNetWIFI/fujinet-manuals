# The Programmer's Manual's programs.
#   make          build them all into build/
#   make check    run every program on the 48K, the 128K and the +3, each at MAME's full
#                 speed and at real speed (the card's service on a thread of its own),
#                 through rig.sh: a PASS/FAIL table, and non-zero on any FAIL
#   make check PROGS="basic/webget c/weather" MODELS=spec128 MODES=sync
# Needs z88dk ($(Z88DK)), fujinet-lib with the zxspectrum target built ($(FNLIB)), and a
# fujinet-firmware tree with pico/zxspectrum built ($(FW)); rig.sh lists the rest.

Z88DK ?= $(HOME)/Workspace/z88dk
FNLIB ?= $(HOME)/Workspace/fnlib-zx
FW    ?= $(HOME)/Workspace/fn-zx
ZXT   := $(FW)/pico/zxspectrum/tools
ASM   := $(Z88DK)/bin/z88dk-z80asm
export PATH := $(Z88DK)/bin:$(PATH)
export ZCCCFG := $(Z88DK)/lib/config

BASIC := webget netcat codesave survey printer
TAPES := fujiinfo netcat cardinfo spectranet
CARTS := clock
CPROG := mounter weather netcat

PROGS  ?= $(addprefix basic/,$(BASIC)) $(addprefix asm/,$(TAPES) $(CARTS)) \
          $(addprefix c/,$(CPROG))
MODELS ?= spectrum spec128 specpls3
MODES  ?= sync async
JOBS   ?= 3

OUT := $(addprefix build/basic/,$(addsuffix .tap,$(BASIC))) \
       $(addprefix build/asm/,$(addsuffix .tap,$(TAPES)) $(addsuffix .rom,$(CARTS))) \
       $(addprefix build/c/,$(addsuffix .tap,$(CPROG)))

all: $(OUT)

build/basic/%.tap: basic/%.bas
	@mkdir -p $(@D)
	python3 -I $(ZXT)/mktap.py --basic $< $@ --name $*

build/gen/font.inc: $(FW)/pico/zxspectrum/rom/font.txt
	@mkdir -p $(@D)
	python3 -I $(ZXT)/mkfont.py $< $@ build/gen/font.bin

build/asm/%.bin: asm/%.asm asm/fnzx.inc asm/print.inc asm/cartscr.inc build/gen/font.inc
	@mkdir -p $(@D)
	$(ASM) -b -Iasm -Ibuild/gen -O$(@D) -o$@ $<

build/asm/%.tap: build/asm/%.bin
	python3 -I $(ZXT)/mktap.py $< $@ --at 32768 --name $*

build/asm/%.rom: build/asm/%.bin
	python3 -I $(ZXT)/mkcart.py $< $@

build/c/%.tap: c/%.c
	@mkdir -p $(@D)
	cd $(@D) && zcc +zx -create-app -O2 -I$(FNLIB)/include -I$(FNLIB)/bus/zxspectrum \
	    $(CURDIR)/$< -L$(FNLIB)/r2r/zxspectrum -lfujinet.zxspectrum.lib -lndos -o $*.bin

# One line per run: "PROG MODEL MODE PASS|FAIL", then the table.
check: all
	@mkdir -p build/logs
	@for p in $(PROGS); do for m in $(MODELS); do for d in $(MODES); do \
	    echo "$$p $$m $$d"; done; done; done > build/runs.txt
	@xargs -P $(JOBS) -L 1 sh -c 'if ./rig.sh "$$0.steps" --model "$$1" \
	    $$( [ "$$2" = async ] && echo --async ) >/dev/null 2>&1; \
	    then echo "$$0 $$1 $$2 PASS"; else echo "$$0 $$1 $$2 FAIL"; fi' \
	    < build/runs.txt > build/results.txt
	@python3 -I table.py build/results.txt

clean:
	rm -rf build

.PHONY: all check clean
