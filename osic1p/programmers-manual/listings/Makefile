# The Programmer's Manual's listings.
#
#   make           build the assembly and C programs, check the BASIC lines
#   make check     prove every listing in the MAME c1pfn rig (rig.sh), once
#                  as it is and once with --async (emulated time runs on
#                  while the link waits, as a real C1P's does)
#   make frames    decode the FujiBus traffic the last check's scenarios tapped
#
# Variables, passed down: FW (a fujinet-firmware tree with pico/osic1p),
# FNLIB (fujinet-lib with the osic1p target built), FNBASIC (fujinet-osi's
# FujiNet BASIC, built); rig.sh reads FW, WORK,
# FNPC, FUJINET_TCP, FNPC_WEB, PORT_HTTP, PORT_ECHO. See README.md.

SCENARIOS := basic/poketest basic/probe basic/fujibus basic/webget basic/weather \
             asm/fujiinfo asm/netcat asm/bootdisk asm/index \
             c/netcat c/weather c/mounter

all:
	$(MAKE) -C basic
	$(MAKE) -C asm
	$(MAKE) -C c

check: all
	@pass=0; fail=0; failed=""; \
	for mode in "" --async; do \
	    for s in $(SCENARIOS); do \
	        if ./rig.sh $$s.steps $$mode; then pass=$$((pass+1)); \
	        else fail=$$((fail+1)); failed="$$failed $$s$$mode"; fi; \
	    done; \
	done; \
	echo "listings: $$pass passed, $$fail failed$$failed"; [ $$fail -eq 0 ]

frames:
	@for t in $${WORK:-.rig}/taps/*.tap; do echo "== $$t"; python3 frames.py $$t; done

clean:
	$(MAKE) -C asm clean
	$(MAKE) -C c clean

.PHONY: all check frames clean
