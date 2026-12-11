# Makefile -- a convenience wrapper. build.sh is the real build.
#
# The root build (mekkogx) drives the cc65/cmoc-family C toolchains; this port
# is 6502 assembly under Macroassembler AS, which is a different toolchain
# entirely, so it stands alone next to intv/, arcadia/, astrocade/ and
# channelf/ rather than being forced through machinery it would only
# complicate.
#
# TEST IT IN STELLA -- the Go 2600 desktop's core. MAME's TIA mis-draws the
# cartridge's 36-column kernel. The MAME targets below drive the client
# through the cartridge's text model rather than the picture and are kept
# working; `make harness` at least proves they parse.

ENDPOINT ?= https://battleship.carr-designs.com/
FUJI_FIRMWARE ?= $(HOME)/Workspace/fujinet-firmware
MAME_DIR ?= $(HOME)/Workspace/mame-a2600
SECS ?= 240
BS_TABLE ?= AI1

SRC := $(wildcard src/*.asm src/*.inc)

.PHONY: all run drive drive4 frames frames4 resettest resetleave sounds emu \
        harness clean

all: build/battleship.bin

build/battleship.bin: $(SRC) build.sh tools/checkbanks.py tools/mktail.py \
                      tools/mkglyphs.py tools/dataranges.py
	ENDPOINT="$(ENDPOINT)" FUJI_FIRMWARE="$(FUJI_FIRMWARE)" ./build.sh

run: all
	MAME=$(MAME_DIR) ./run.sh battleship

# Headless, against a server. NOT -nothrottle: the server's countdown and
# move clock are wall clock.
drive: all
	MAME=$(MAME_DIR) SECS=$(SECS) BS_TABLE=$(BS_TABLE) ./run.sh battleship drive
drive4: all
	MAME=$(MAME_DIR) SECS=$(SECS) BS_TABLE=AI3 ./run.sh battleship drive
# Every frame must be 262 lines, through polls, shots and composes.
frames: all
	MAME=$(MAME_DIR) SECS=$(SECS) BS_TABLE=$(BS_TABLE) \
	    DRIVE_LUA=$(PWD)/emu/drive.lua ./run.sh battleship frames
frames4: all
	MAME=$(MAME_DIR) SECS=$(SECS) BS_TABLE=AI3 \
	    DRIVE_LUA=$(PWD)/emu/drive.lua ./run.sh battleship frames
# The cues, logged as they start, over a played game.
sounds: all
	MAME=$(MAME_DIR) SECS=$(SECS) BS_TABLE=$(BS_TABLE) DRIVE_MODE=sounds \
	    ./run.sh battleship drive
# A 6507 restart at the table: the cartridge's sequence must carry across.
resettest: all
	MAME=$(MAME_DIR) SECS=150 BS_TABLE=$(BS_TABLE) DRIVE_MODE=resettest \
	    ./run.sh battleship drive
# The RESET SWITCH, which is a different thing: it must give the seat up
# rather than abandon it.
resetleave: all
	MAME=$(MAME_DIR) SECS=150 BS_TABLE=$(BS_TABLE) DRIVE_MODE=resetleave \
	    ./run.sh battleship drive

# The harnesses parse. Running them needs a grafted MAME and a server.
harness:
	luac -p emu/*.lua

# Re-graft the cartridge device into MAME. Needed after ANY edit to a shared
# firmware source -- MAME compiles its own copies.
emu:
	$(FUJI_FIRMWARE)/pico/atari-2600/emu/apply.sh $(MAME_DIR)
	$(MAKE) -C $(MAME_DIR) -j$$(nproc) NOWERROR=1

clean:
	rm -rf build
