# The BASIC programs are typed in by their scenarios, so nothing is built:
# `make` only checks every line fits the book's column (60 characters, well
# inside the ROM BASIC's input line) and that the line numbers go up.
all:
	@awk -f linecheck.awk *.bas && echo "basic: lines ok"

clean:

.PHONY: all clean
