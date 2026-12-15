# The C programs, cc65 and fujinet-lib, each a boot disk for drive A.
#
#   make     build/NAME.bin and build/NAME.65d for every program
#
# FNLIB is a fujinet-lib tree with the osic1p target built
# (r2r/osic1p/fujinet.osic1p.lib). FW is a fujinet-firmware tree with
# pico/osic1p, for the track-0 loader and mk65d.py. The programs load at
# $1000 and run to the top of the card's RAM ($8000): an 8K C1P with
# the card's RAM on.
FNLIB ?= $(HOME)/Workspace/fnlib-osic1p
FW    ?= $(HOME)/Workspace/fn-osic1p
C1P   := $(FW)/pico/osic1p
MK65D := python3 -I $(C1P)/tools/mk65d.py
PROGS := netcat weather mounter

CC      := cl65
CFLAGS  := -t osic1p -O -I $(FNLIB)/include
LDFLAGS := --start-addr 0x1000
LIBS    := $(FNLIB)/r2r/osic1p/fujinet.osic1p.lib

all: $(PROGS:%=build/%.65d)

build/boot.bin: $(C1P)/client/boot.s
	mkdir -p build
	ca65 -I $(C1P)/client -o build/boot.o $<
	ld65 -C $(C1P)/client/c1p.cfg -S 0x0E00 -o $@ build/boot.o

build/%.bin: %.c
	mkdir -p build
	$(CC) $(CFLAGS) $(LDFLAGS) -m build/$*.map -o $@ $< $(LIBS)

build/%.65d: build/%.bin build/boot.bin
	$(MK65D) boot build/boot.bin $< $@ --load 0x1000 --needs-ram > /dev/null

clean:
	rm -rf build

.PHONY: all clean
.SECONDARY:
