# The book's Z80 programs, each built two ways into build/:
#   NAME.dsk  a boot disk: put it in slot 1 and switch on
#   NAME.CMD  a load module, for LDOS or another DOS
# FW is a fujinet-firmware checkout: boot.asm (the card's boot sector) and
# mkjv1.py come from its pico/trs80m1.

Z88DK ?= $(HOME)/Workspace/z88dk
FW    ?= $(HOME)/Workspace/fujinet-firmware
ASM   := $(Z88DK)/bin/z88dk-z80asm
MKJV1 := python3 -I $(FW)/pico/trs80m1/tools/mkjv1.py
PROGS := netcat fujiinfo
LIB   := console.asm fnpipe.asm fujibus.asm

all: $(foreach p,$(PROGS),build/$(p).dsk build/$(shell echo $(p) | tr a-z A-Z).CMD)

build/boot.bin: $(FW)/pico/trs80m1/client/boot.asm | build
	$(ASM) -b -Obuild -o$@ $<

build/%.bin: %.asm $(LIB) | build
	$(ASM) -b -Obuild -o$@ $<

build/%.dsk: build/%.bin build/boot.bin
	$(MKJV1) boot build/boot.bin $< $@ --tracks 35

build/NETCAT.CMD: build/netcat.bin
	$(MKJV1) cmd $< $@
build/FUJIINFO.CMD: build/fujiinfo.bin
	$(MKJV1) cmd $< $@

build:
	mkdir -p build

clean:
	rm -rf build

.PHONY: all clean
.SECONDARY:
