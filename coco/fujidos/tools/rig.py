#!/usr/bin/env python3
"""Run the manual's examples on a headless Color Computer with FujiDOS 1.3.

    tools/rig.py run examples/NAME.rig [...]   run scripts, save their screens
    tools/rig.py all                           run every examples/*.rig
    tools/rig.py show screens/NAME.bin         print a saved screen

A script is fdrig commands (see rig/fdrig.c), one per line, plus:

    @machine coco2|coco3     which Color Computer (default coco2)
    @sd FILE [PATH]          copy examples/FILE to PATH on the FujiNet's SD card;
                             fdtests-1.3.dsk, blank2.dsk (two empty disks) and
                             two.dsk (the test disk + an empty one) are made
    @mount D H PATH r|w      put PATH from host slot H (1-8) in drive D (0-3)
    @host H NAME             host slot H (1-8) is NAME (SD, or a TNFS server)
    @bas FILE                type examples/FILE in, a line at a time
    @blank ROW               erase a row (0-15) of every screen saved
    @expect TEXT             TEXT must be on the last screen saved
    @reject TEXT             TEXT must not be
    s NAME                   save the screen as screens/NAME.bin

Each run starts from a fresh copy of the rig (rig/setup.sh), so the SD
card holds only the FujiDOS test disk, mounted in drive 0, and whatever
the script adds.  Exit status is the number of failed expectations.
"""
import os
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
BOOK = os.path.dirname(HERE)
RIG = os.environ.get("FDRIG", os.path.join(BOOK, "rig", "out"))
PORT = int(os.environ.get("FDPORT", "65524"))
EMPTY = b"\xff" * 161280   # an empty Disk BASIC disk: every byte $FF


def text_of(buf):
    """The screen as 16 lines; inverse letters come out in lower case."""
    rows = []
    for r in range(16):
        s = ""
        for b in buf[r * 32:(r + 1) * 32]:
            if b >= 0x80:
                s += "#" if b not in (0x80, 0x8F) else " "
                continue
            c = b & 0x3F
            ch = chr(c + 0x40 if c < 0x20 else c)
            if b < 0x40 and ch.isalpha():
                ch = ch.lower()
            s += ch
        rows.append(s.rstrip())
    return rows


def fresh_run_dir():
    run = os.path.join(RIG, "run")
    shutil.rmtree(run, ignore_errors=True)
    os.makedirs(run)
    shutil.copytree(os.path.join(RIG, "fujinet"), os.path.join(run, "fujinet"))
    os.symlink(os.path.join(RIG, "libfujinet.so"), os.path.join(run, "libfujinet.so"))
    return run


def run_script(path):
    name = os.path.splitext(os.path.basename(path))[0]
    machine = "coco2"
    cmds, expects, rejects, last_screen = [], [], [], None
    blanks, saved = [], []
    run = fresh_run_dir()
    for raw in open(path):
        line = raw.rstrip("\n")
        if not line.strip() or line.startswith("//"):
            continue
        if line.startswith("@machine "):
            machine = line.split()[1]
        elif line.startswith("@sd "):
            # @sd FILE [SDPATH]: FILE from examples/ (or the release's
            # fdtests-1.3.dsk) to SDPATH on the card (default: its name)
            a = line.split()[1:]
            dst = os.path.join(run, "fujinet", "SD",
                               (a[1] if len(a) > 1 else os.path.basename(a[0]).upper()).lstrip("/"))
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            fdtests = os.path.join(os.environ["FDREL"], "fdtests-1.3.dsk")
            if a[0] == "fdtests-1.3.dsk":
                shutil.copy(fdtests, dst)
            elif a[0] == "blank2.dsk":      # two empty disks
                open(dst, "wb").write(EMPTY * 2)
            elif a[0] == "two.dsk":         # the test disk, then an empty one
                open(dst, "wb").write(open(fdtests, "rb").read() + EMPTY)
            else:
                shutil.copy(os.path.join(BOOK, "examples", a[0]), dst)
        elif line.startswith("@mount "):
            # @mount DRIVE HOSTSLOT PATH r|w   (drive 0-3, host slot 1-8)
            d, hs, pth, mode = line.split()[1:5]
            with open(os.path.join(run, "fujinet", "fnconfig.ini"), "a") as f:
                f.write(f"\n[Mount{int(d) + 1}]\nhostslot={hs}\npath={pth}\nmode={mode}\n")
        elif line.startswith("@host "):
            # @host SLOT NAME   (host slot 1-8; SD for the SD card)
            hs, nm = line.split()[1:3]
            kind = "SD" if nm == "SD" else "TNFS"
            with open(os.path.join(run, "fujinet", "fnconfig.ini"), "a") as f:
                f.write(f"\n[Host{hs}]\ntype={kind}\nname={nm}\n")
        elif line.startswith("@bas "):
            f = line.split(None, 1)[1]
            for bl in open(os.path.join(BOOK, "examples", f)):
                bl = bl.rstrip("\r\n")
                if bl:
                    cmds.append("l " + bl)
                    cmds.append("w 350")
        elif line.startswith("@blank "):
            # @blank ROW: erase a row of every screen this script saves
            # (for a row that shows where the rig is, such as a town)
            blanks.append(int(line.split()[1]))
        elif line.startswith("@expect "):
            expects.append(line[8:])
        elif line.startswith("@reject "):
            rejects.append(line[8:])
        elif line.startswith("s "):
            out = os.path.join(BOOK, "screens", line[2:].strip() + ".bin")
            cmds.append("s " + out)
            last_screen = out
            saved.append(out)
        else:
            cmds.append(line)
            # The CoCo has no type-ahead: let the line run before typing on.
            if line.startswith("l "):
                cmds.append("w 300")
    cmds.append("q")
    env = dict(os.environ, COCO_ROM_DIR=os.path.join(RIG, "roms"))
    # A UTS namespace of its own, so FINFO's host name is the book's and
    # not this computer's.
    argv = ["unshare", "-ru", "sh", "-c", 'hostname fujinet && exec "$0" "$@"',
            os.path.join(RIG, "fdrig"), run, machine, str(PORT)]
    proc = subprocess.run(argv,
                          input="w 2500\no 10000\n" + "\n".join(cmds) + "\n",
                          capture_output=True, text=True, env=env, timeout=900)
    log = proc.stdout + proc.stderr + f"\n[exit {proc.returncode}]\n"
    with open(os.path.join(RIG, name + ".log"), "w") as f:
        f.write(log)
    for out in saved:
        if blanks and os.path.exists(out):
            b = bytearray(open(out, "rb").read())
            for r in blanks:
                b[r * 32:r * 32 + 32] = b"\x60" * 32
            open(out, "wb").write(bytes(b))
    bad = 0
    if last_screen and os.path.exists(last_screen):
        rows = text_of(open(last_screen, "rb").read())
        print(f"--- {name} ({machine})")
        for r in rows:
            print("|" + r.ljust(32) + "|")
        screen = "\n".join(rows)
        for e in expects:
            if e not in screen:
                print(f"FAIL {name}: expected {e!r}")
                bad += 1
        for e in rejects:
            if e in screen:
                print(f"FAIL {name}: found {e!r}")
                bad += 1
    elif expects or rejects:
        print(f"FAIL {name}: no screen saved")
        bad += 1
    return bad


def main(argv):
    if len(argv) < 2:
        print(__doc__)
        return 2
    if argv[1] == "show":
        for p in argv[2:]:
            for r in text_of(open(p, "rb").read()):
                print("|" + r.ljust(32) + "|")
        return 0
    if argv[1] == "all":
        scripts = sorted(os.path.join(BOOK, "examples", f)
                         for f in os.listdir(os.path.join(BOOK, "examples"))
                         if f.endswith(".rig"))
    else:
        scripts = argv[2:]
    bad = sum(run_script(s) for s in scripts)
    print(f"{len(scripts)} scripts, {bad} failed expectations")
    return min(bad, 125)


if __name__ == "__main__":
    sys.exit(main(sys.argv))
