# The assembly programs, each a boot disk for the card's drive A.
#
#   make     build/NAME.bin and build/NAME.65d for every program
#
# FW names a fujinet-firmware tree with pico/osic1p: its client/boot.s
# is the track-0 loader the disks start with, and its tools/mk65d.py
# makes them. BOOTDISK is the exception: it is its own track 0.
FW    ?= $(HOME)/Workspace/fn-osic1p
C1P   := $(FW)/pico/osic1p
MK65D := python3 -I $(C1P)/tools/mk65d.py
PROGS := fujiinfo netcat index
LIB   := screen.inc pipe.inc fujibus.inc

all: $(PROGS:%=build/%.65d) build/bootdisk.65d

build/boot.bin: $(C1P)/client/boot.s
	mkdir -p build
	ca65 -I $(C1P)/client -o build/boot.o $<
	ld65 -C $(C1P)/client/c1p.cfg -S 0x0E00 -o $@ build/boot.o

build/%.bin: %.s $(LIB) c1p.cfg
	mkdir -p build
	ca65 -l build/$*.lst -o build/$*.o $<
	ld65 -C c1p.cfg -S 0x2000 -o $@ build/$*.o

# At $2000, in the card's RAM: the loader turns it on if it is off.
build/%.65d: build/%.bin build/boot.bin
	$(MK65D) boot build/boot.bin $< $@ --load 0x2000 --needs-ram > /dev/null

build/bootdisk.bin: bootdisk.s
	mkdir -p build
	ca65 -l build/bootdisk.lst -o build/bootdisk.o $<
	ld65 -C c1p.cfg -S 0x0E00 -o $@ build/bootdisk.o

build/bootdisk.65d: build/bootdisk.bin mkboot.py
	python3 -I mkboot.py $< $@ 0x0E00

clean:
	rm -rf build

.PHONY: all clean
