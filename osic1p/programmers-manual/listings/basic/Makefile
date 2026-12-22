# The BASIC programs are typed in by their scenarios, so nothing is built:
# `make` checks every line fits the book's column (60 characters, well
# inside the ROM BASIC's input line) and that the line numbers go up, and
# copies in FujiNet BASIC's disk for weather.steps: FNBASIC is a fujinet-osi
# checkout's osi-65d-with-fujinet-basic, built (e97cf0d or later).
FNBASIC ?= $(HOME)/Workspace/fujinet-osi/osi-65d-with-fujinet-basic

all: build/os65d33-fujinet.65d
	@awk -f linecheck.awk *.bas && echo "basic: lines ok"

build/os65d33-fujinet.65d: $(FNBASIC)/build/os65d33-fujinet.65d
	mkdir -p build
	cp $< $@

clean:
	rm -rf build

.PHONY: all clean
