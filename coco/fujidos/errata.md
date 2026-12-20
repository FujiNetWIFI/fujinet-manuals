# Findings while writing the FujiDOS manual

Things found in the FujiDOS 1.3 source, its README, the FujiNet firmware or
the rig while this book was written. Each says where it was seen and how.
"Rig" is `rig/` + `tools/rig.py`: FujiDOS 1.3 release ROM on XRoar (FujiNet
Go CoCo Desktop core) against libfujinet.so from fujinet-firmware a60742caf
(FujiNet-PC, COCO build).

## For the FujiNet firmware

**F1. A clock request before any Fuji command dereferences a null
pointer.** `systemBus::transaction_send()` (lib/bus/drivewire/drivewire.cpp)
does `dynamic_cast<virtualDevice *>(_activeDev)->setErrorCode(...)`, and
`systemBus::op_clock()` never sets `_activeDev`. If the first FujiNet request
after the FujiNet starts is `$E5` (FujiDOS `TIME$` or `DATE$`; disk reads
don't count), `_activeDev` is null. Rig: FujiNet-PC segfaults in
`fujiClock::send_bytes` -> `transaction_send` (gdb backtrace); running the
test disk's NETTEST on a fresh boot crashes it at line 110, and the same with
`PRINT IP$` first passes 30/30. Same code on master 5d41bc191. Not tried on
an ESP32 FujiNet; expected to crash there too. When `_activeDev` is not null,
the success code goes to whichever device ran last, not the clock.

**F2. FujiNet-PC: TNFS images in fnconfig `[MountN]` don't mount at
start-up.** `fujicore_mount_all_success()` opens `/COCO/NETCAT.DSK` on
tnfs.fujinet.online, then `fujicore_mount_disk_image_success()` fails
without a log line, and the remaining mounts are skipped. SD mounts work. The
same file mounts fine at run time (FUJIEXP). Rig, a60742caf.

## For FujiDOS (README or source)

**D1. The Becker ROM has no timeout.** README says a network command gives
`?IO ERROR` after about 30 s "over the serial port"; it doesn't say that on
the Becker port (`fujidos.rom`) DWRead never times out (dwread.asm), so any
command, and the power-up disk read, hangs with interrupts masked if the
FujiNet doesn't answer. The book says so (Chapters 1 and 9).

**D2. HEADER isn't limited to modes D, R and P.** README lists those modes;
the source doesn't check the mode, and the rig shows a header sent on an `I`
file arriving at httpbin.org/headers.

**D3. FUJIEXP saves the host-slot table.** When it adds tnfs.fujinet.online
to an empty host slot it sends WRITE_HOST_SLOTS, so the FujiNet keeps that
host. README says only that drive slots are left as they were.

**D4. `SD` host: FUJIEXP ignores case, BACKUP # and DSKINI # don't.** XFHCMP
compares host names case-insensitively; XBSD wants exactly `SD`.

**D5. FUJIEXP's ?NE can come after it has already written the host slots.**
Minor.

**D6. A second `FPRINT ON` during an open print job clears the job-open
flag** (`sta PRSTAT` with $80), so that job's flush may be skipped. From the
source only; not seen in the rig.

**D7. Variables that start with a FujiDOS word are taken for it.** The word
match is a prefix match: `CONFIGURED=5`, `LOBBYIST=3` give `?SN ERROR` (rig),
not only `CONFIG=1` as README says. `LET CONFIG=1` works. The book says so in
Chapter 8.

**D8. The test disk's NETTEST calls `TIME$` first,** which trips F1 on a
freshly started FujiNet-PC. Calling `IP$` before it would sidestep F1 until
the firmware is fixed.

## Checked and found as README says

- DriveWire disk access sets a CoCo 3 back to `CPUSPEED HI` (rig: `CPUSPEED
  LO`, `DIR`, `CPUSPEED` prints `HI`). One of the two source readings for this
  book said otherwise; the rig settles it.
- `COPY` asks `OVERWRITE? (Y/N)` only when the copy crosses drives; onto an
  existing file on the same drive it gives `?AE ERROR` (rig; AETEST compares
  the two names' drive bytes).

## For the FujiNet Go CoCo Desktop

**G1.** v0.10.0 embeds FujiDOS 1.0 (`tools/xroar/roms/fujidos.rom`), so
FINFO and FUJIEXP aren't there. The bus-controller firmware is on 1.3.
