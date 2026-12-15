# The book's C programs, z88dk and fujinet-lib, each built two ways into build/:
#   NAME.CMD  a load module, for LDOS or another DOS
#   NAME.dsk  the same program on a boot disk: put it in slot 1 and switch on
#
#   FNLIB  fujinet-lib built for the Model I (`make trs80m1` in a checkout of
#          its main branch; release 5.1.1 has no trs80m1): include/ and
#          r2r/trs80m1/fujinet.trs80m1.lib
#   FW     a fujinet-firmware checkout, for the card's boot sector and mkjv1.py

Z88DK ?= $(HOME)/Workspace/z88dk
FNLIB ?= $(HOME)/Workspace/fujinet-lib
FW    ?= $(HOME)/Workspace/fujinet-firmware
export PATH := $(Z88DK)/bin:$(PATH)
export ZCCCFG := $(Z88DK)/lib/config

CC     := zcc
CFLAGS := +trs80 -subtype=disk -D__TRS80M1__ -I$(FNLIB)/include
LIBS   := -lndos -l$(FNLIB)/r2r/trs80m1/fujinet.trs80m1.lib
MKJV1  := python3 -I $(FW)/pico/trs80m1/tools/mkjv1.py
PROGS  := netcat weather mounter

all: $(foreach p,$(PROGS),build/$(p).dsk build/$(shell echo $(p) | tr a-z A-Z).CMD)

build/%.cmd: %.c | build
	$(CC) $(CFLAGS) -create-app -o build/$* $< $(LIBS)

build/NETCAT.CMD: build/netcat.cmd ; cp $< $@
build/WEATHER.CMD: build/weather.cmd ; cp $< $@
build/MOUNTER.CMD: build/mounter.cmd ; cp $< $@

build/boot.bin: $(FW)/pico/trs80m1/client/boot.asm | build
	$(Z88DK)/bin/z88dk-z80asm -b -Obuild -o$@ $<

build/%.dsk: build/%.cmd build/boot.bin
	$(MKJV1) cmdboot build/boot.bin $< $@ --tracks 35

build:
	mkdir -p build

clean:
	rm -rf build

.PHONY: all clean
.SECONDARY:
