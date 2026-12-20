# Makefile -- the Programmer's Guide's programs, built and run on the rig.
#
#   make          assemble every program (build.sh)
#   make check    the line, definition and copy checks, then every program's
#                 scenario on the rig: prints N/N
#   make clean
.PHONY: all check clean

all:
	./build.sh

check: all
	python3 ../tools/linelen.py
	python3 ../tools/defcheck.py
	python3 ../tools/vendorcheck.py
	python3 ../tools/listcheck.py

clean:
	rm -rf build
