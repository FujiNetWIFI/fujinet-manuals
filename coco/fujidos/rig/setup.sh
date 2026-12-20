#!/bin/sh
# Build fdrig and provision a rig directory: FujiDOS 1.3 in the ROM dir,
# a private FujiNet runtime tree with the FujiDOS test disk on its SD card
# and mounted in drive 0, CONFIG off so the machine comes up in BASIC.
#
#   rig/setup.sh OUTDIR
#
# Needs a built FujiNet Go CoCo desktop (its core libraries, embedded
# system ROMs and libfujinet.so) at $GOCOCO, and the FujiDOS 1.3 release
# files (gh release download 1.3 -R RichStephens/fujidos-coco) at $FDREL.
set -e
here=$(cd "$(dirname "$0")" && pwd)
out=$1
GOCOCO=${GOCOCO:-$HOME/Workspace/fujinet-go-coco-desktop}
GOBUILD=${GOBUILD:-$GOCOCO/build-gnome}
FDREL=${FDREL:?set FDREL to the FujiDOS 1.3 release files}
[ -n "$out" ] || { echo "usage: $0 OUTDIR" >&2; exit 2; }

mkdir -p "$out"
cc -O2 -o "$out/fdrig" "$here/fdrig.c" \
    -I"$GOCOCO/core/include" \
    "$GOBUILD/core/libcocosession.a" "$GOBUILD/core/libxroar_core.a" \
    -lSDL3 -lz -ldl -lm -lpthread

rt=$GOCOCO/tools/fujinet/work/out
cp "$rt/libfujinet.so" "$out/"
rm -rf "$out/fujinet"
mkdir -p "$out/fujinet/SD"
cp -r "$rt/data" "$out/fujinet/data"
cp "$FDREL/fdtests-1.3.dsk" "$out/fujinet/SD/FDTESTS.DSK"
cat > "$out/fujinet/fnconfig.ini" <<EOF
[General]
devicename=fujinet
configenabled=0
boot_mode=0
status_wait_enabled=1
printer_enabled=1

[WiFi]
enabled=1
SSID=Dummy Cafe
passphrase=

[Network]
sntpserver=pool.ntp.org

[Host1]
type=SD
name=SD

[Host2]
type=TNFS
name=tnfs.fujinet.online

[Mount1]
hostslot=1
path=/FDTESTS.DSK
mode=w

[Printer1]
type=1
port=1

[BOIP]
enabled=1
host=127.0.0.1
port=${PORT:-65524}
EOF

# ROMs: the system ROMs materialise themselves; FujiDOS 1.3 is put in
# read-only so the embedded 1.0 can't replace it.
mkdir -p "$out/roms"
rm -f "$out/roms/fujidos.rom"
cp "$FDREL/fujidos-1.3.rom" "$out/roms/fujidos.rom"
chmod 444 "$out/roms/fujidos.rom"
echo "rig ready in $out"
