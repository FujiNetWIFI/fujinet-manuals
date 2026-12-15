# The BASIC listings are typed in, so nothing here is built but the USR
# routine TERM and WEBGET carry as DATA lines; `make` assembles it and checks
# those lines are its bytes.

Z88DK ?= $(HOME)/Workspace/z88dk

all: build/sendstr.bin
	python3 -I datacheck.py build/sendstr.bin term.bas webget.bas

build/sendstr.bin: sendstr.asm | build
	$(Z88DK)/bin/z88dk-z80asm -b -Obuild -o$@ $<

build:
	mkdir -p build

clean:
	rm -rf build

.PHONY: all clean
