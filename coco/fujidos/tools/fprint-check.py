#!/usr/bin/env python3
"""Print from FujiDOS with FPRINT ON, then fetch the printout.

    tools/fprint-check.py

Starts the rig (see rig.py), types a two-line program, LLISTs it and a
PRINT #-2 line to the FujiNet's printer, and downloads the printout from
the FujiNet's web server (/print).  Exit status 1 unless the printout holds
both.  Chapter 11 prints what came back.
"""
import os
import re
import subprocess
import sys
import threading
import time
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rig  # noqa: E402

run = rig.fresh_run_dir()
env = dict(os.environ, COCO_ROM_DIR=os.path.join(rig.RIG, "roms"))
p = subprocess.Popen(
    ["unshare", "-ru", "sh", "-c", 'hostname fujinet && exec "$0" "$@"',
     os.path.join(rig.RIG, "fdrig"), run, "coco2", str(rig.PORT)],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
    text=True, env=env)
log = []
threading.Thread(target=lambda: [log.append(line) for line in p.stdout],
                 daemon=True).start()


def send(*cmds):
    for c in cmds:
        p.stdin.write(c + "\n")
        p.stdin.flush()


send("w 2500", "o 10000", "k ff50",
     "l 10 REM A PROGRAM LISTING", "w 300",
     "l 20 PRINT \"HELLO, PRINTER\"", "w 300",
     "l FPRINT ON", "w 400", "l LLIST", "w 1500",
     "l PRINT #-2,\"THE END\"", "w 1500",
     "l FPRINT OFF", "w 3000", "x")
deadline = time.time() + 60
while time.time() < deadline and not any(line.strip() == "." for line in log):
    time.sleep(0.5)
port = next((m.group(1) for line in log
             for m in [re.search(r"Starting web server 127\.0\.0\.1:(\d+)", line)]
             if m), None)
data = urllib.request.urlopen(f"http://127.0.0.1:{port}/print", timeout=20).read()
send("q")
p.wait(timeout=30)
print(data.decode("latin-1").replace("\r", "\n"))
ok = b"HELLO, PRINTER" in data and b"THE END" in data
print("fprint-check:", "ok" if ok else "FAILED")
sys.exit(0 if ok else 1)
