#!/usr/bin/env python3
"""listcheck.py [NAME ...] -- run the book's programs on the rig.

Each listings/NAME.steps is a scenario for listings/build/NAME.bin: tools/pgshoot.sh
runs it in its own namespaces (a fresh fujinet-pc and the fixtures its ';' lines
ask for), and it passes when every step ran (its 'until', 'expect' and 'untilram'
steps are the checks). The run's log, shots (.vram and .txt) and leftovers are
kept in listings/build/run/NAME. Prints a line a program and N/N; exit 1 unless
all passed. Env: JOBS (parallel runs, default 6).
"""
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

PG = Path(__file__).resolve().parent.parent
LIST = PG / "listings"
ORDER = ["hello", "adapter", "controls", "netget", "json", "netcat", "fujidir", "fujiboot",
         "appkey", "clock", "fujibank"]


def run(name):
    out = LIST / "build" / "run" / name
    r = subprocess.run([str(PG / "tools" / "pgshoot.sh"), str(LIST / (name + ".steps")),
                        str(out)], capture_output=True, text=True)
    log = (out / "drive.log").read_text(errors="replace") if (out / "drive.log").exists() else ""
    shots = sorted(p.stem for p in out.glob("*.vram"))
    fail = [l for l in log.split("\n") if l.startswith("FAIL")]
    return name, r.returncode == 0, shots, fail[0] if fail else ("" if r.returncode == 0 else
                                                                   "no DONE: see %s" % out)


def main():
    names = sys.argv[1:] or ORDER
    with ThreadPoolExecutor(int(os.environ.get("JOBS", "6"))) as pool:
        results = list(pool.map(run, names))
    passed = 0
    for name, ok, shots, why in results:
        passed += ok
        print("listcheck: %-9s %s  shots: %s%s" % (name, "PASS" if ok else "FAIL",
                                                  " ".join(shots), "" if ok else "  " + why))
    print("listcheck: %d/%d programs passed" % (passed, len(results)))
    return 0 if passed == len(results) else 1


if __name__ == "__main__":
    sys.exit(main())
