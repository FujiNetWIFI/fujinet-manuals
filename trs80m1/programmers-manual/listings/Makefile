# The Programmer's Manual's listings.
#
#   make           build the assembly and C programs, check BASIC's DATA lines
#   make check     prove every listing in the MAME trs80fn rig (rig.sh)
#   make frames    decode the FujiBus frames the last check's scenarios tapped
#
# Variables, passed down: Z88DK, FW (a fujinet-firmware checkout), FNLIB
# (fujinet-lib built for trs80m1); rig.sh reads FW, WORK, DISKS, FNPC,
# FUJINET_TCP, FNPC_WEB, PORT_HTTP, PORT_ECHO. See README.md.

SCENARIOS := basic/probe basic/term basic/webget basic/fujibus \
             asm/fujiinfo asm/netcat asm/netcat-ldos \
             c/netcat c/weather c/weather-ldos c/mounter

all:
	$(MAKE) -C basic
	$(MAKE) -C asm
	$(MAKE) -C c

check: all
	@pass=0; fail=0; \
	for s in $(SCENARIOS); do \
	    if ./rig.sh $$s.steps; then pass=$$((pass+1)); else fail=$$((fail+1)); fi; \
	done; \
	echo "listings: $$pass passed, $$fail failed"; [ $$fail -eq 0 ]

frames:
	@for t in $${WORK:-.rig}/taps/*.tap; do echo "== $$t"; python3 frames.py $$t; done

clean:
	$(MAKE) -C basic clean
	$(MAKE) -C asm clean
	$(MAKE) -C c clean

.PHONY: all check frames clean
