#!/usr/bin/env python3
"""refrun.py [NAME ...] -- run the Command Reference's examples on the rig.

For every entry of tools/commands.json (or the NAMEs given), not listed in
tools/refexempt.json: wrap ref/NAME.asm in ref/skel.asm, assemble it into a
claimed 16K cartridge, and run it with tools/pgshoot.sh in its own namespaces:
a fresh fujinet-pc with the book's fixtures (ref/rig.head, plus the entry's own
"rig" lines). The run ends when the skeleton marks RESULT done.

The cart's trace (FUJINET_DEBUG, in mame.log) names every transaction the
example sent. The last one with the entry's device and code is the subject:
its reply (ACK, NAK or none), its length, and -- when it was the example's last
transaction, so the reply window still holds it -- the reply's first bytes
are compared with the entry's "expect":

    reply  "ACK" | "NAK" | "NONE" | "ANY"
    len    n, or [min, max]
    head   hex the reply starts with
    text   a string within the reply's first 96 bytes
    boot   "READY" | "FAILED": the cart's boot state afterwards
    files  {path in the run: text it holds, or "present", or "absent"}: what the
           run left on the SD card (sd/...) or the TNFS server (tnfs/...)
    ini    {"Section.key": value}: the FujiNet's settings afterwards
    log    {"servers.log": text}: what a fixture server saw

Writes build/refresults.json, {name: {ok, ack, len, head_hex, note}}, and
prints a line per failure and the count. Exit 1 unless every entry passed.
Env: JOBS (parallel runs, default 6); CMDS and RESULTS, another list and results
file (for experiments); EXEMPT, another exempt list.
"""
import json
import os
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

PG = Path(__file__).resolve().parent.parent
LIST = PG / "listings"
BUILD = PG / "build" / "ref"
ASL = os.environ.get("ASL", str(Path.home() / "asl" / "asl"))
P2BIN = os.environ.get("P2BIN", str(Path.home() / "asl" / "p2bin"))
TRACE = re.compile(r"fujinet: dev=([0-9A-F]{2}) cmd=([0-9A-F]{2}) nparam=(\d+) "
                   r"txlen=(\d+) seq=(\d+) -> err=(-?\d+) reply=([0-9A-F]{2}) rxlen=(\d+)")


def dev_ids(text):
    hexes = [int(h, 16) for h in re.findall(r"([0-9A-Fa-f]{2})h", text)]
    if len(hexes) >= 2 and "-" in text:
        return set(range(hexes[0], hexes[1] + 1))
    return set(hexes)


def build(entry):
    name = entry["name"]
    out = BUILD / name
    out.mkdir(parents=True, exist_ok=True)
    src = (PG / "ref" / "skel.asm").read_text()
    src = src.replace("@EXAMPLE@", str(PG / entry["example"]))
    src = src.replace("@NAME@", name.replace("_", " ")[:23])
    (out / "wrap.asm").write_text(src)
    r = subprocess.run([ASL, "wrap.asm", "-L", "-i", str(LIST), "-q"], cwd=out,
                       capture_output=True, text=True)
    if r.returncode != 0 or not (out / "wrap.p").exists():
        return None, "assembly failed: " + (r.stdout + r.stderr).strip()[-600:]
    subprocess.run([P2BIN, "wrap.p", "wrap.bin", "-r", "0x800-0x47ff", "-l", "0xff", "-q"],
                   cwd=out, check=True)
    r = subprocess.run([sys.executable, str(PG / "tools" / "checkrom.py"),
                        str(out / "wrap.bin"), "--claim"], capture_output=True, text=True)
    if r.returncode != 0:
        return None, "checkrom: " + r.stdout + r.stderr
    return out / "wrap.bin", None


def run(entry):
    name = entry["name"]
    rom, err = build(entry)
    res = {"ok": False, "ack": None, "len": None, "head_hex": "", "note": ""}
    if err:
        res["note"] = err
        return name, res
    out = BUILD / name
    head = (PG / "ref" / "rig.head").read_text()
    steps = [head.rstrip("\n"),
             "; cart " + str(rom),
             *entry.get("rig", []),
             "untilram %X 5A %d" % (0xF700, entry.get("frames", 3600)),
             "dump F700 80 result",
             "wait 3",
             "shot " + name]
    (out / "run.steps").write_text("\n".join(steps) + "\n")
    rundir = out / "run"
    subprocess.run([str(PG / "tools" / "pgshoot.sh"), str(out / "run.steps"), str(rundir)],
                   capture_output=True, text=True)
    log = (rundir / "mame.log").read_text(errors="replace") if (rundir / "mame.log").exists() else ""
    txns = [m.groups() for m in TRACE.finditer(log)]
    hexfile = rundir / "result.hex"
    if not hexfile.exists():
        drive = (rundir / "drive.log").read_text(errors="replace") if (rundir / "drive.log").exists() else ""
        res["note"] = "no result: " + drive.strip()[-400:]
        return name, res
    blob = bytes.fromhex(hexfile.read_text().strip())
    status, reply = blob[0x10:0x20], blob[0x20:0x80]
    ids = dev_ids(entry["dev"])
    code = int(entry["code"][:2], 16)
    subj = [i for i, t in enumerate(txns) if int(t[0], 16) in ids and int(t[1], 16) == code]
    exp = entry["expect"]
    problems = []
    if not subj:
        problems.append("the example never sent %s" % name)
    else:
        i = subj[-1]
        dev, cmd, npar, txlen, seq, terr, rcmd, rxlen = txns[i]
        last = (i == len(txns) - 1)
        terr, rxlen = int(terr), int(rxlen)
        kind = "NONE" if terr != 0 else {"06": "ACK", "15": "NAK"}.get(rcmd, "?" + rcmd)
        res["ack"] = kind
        res["len"] = rxlen
        res["nparam"] = int(npar)
        res["txlen"] = int(txlen)
        if last:
            res["head_hex"] = reply[:min(rxlen, 32)].hex().upper()
        want = exp.get("reply", "ACK")
        if want != "ANY" and kind != want:
            problems.append("reply %s, wanted %s (err %d)" % (kind, want, terr))
        if "len" in exp:
            lo, hi = (exp["len"], exp["len"]) if isinstance(exp["len"], int) else exp["len"]
            if not lo <= rxlen <= hi:
                problems.append("length %d, wanted %s" % (rxlen, exp["len"]))
        if "head" in exp or "text" in exp:
            if not last:
                problems.append("the subject was not the last transaction: reply not kept")
            else:
                if "head" in exp and not reply.hex().upper().startswith(exp["head"].upper()):
                    problems.append("reply starts %s, wanted %s" % (reply[:16].hex().upper(),
                                                                     exp["head"]))
                if "text" in exp and exp["text"].encode() not in reply[:min(rxlen, 96)]:
                    problems.append("reply lacks %r: %r" % (exp["text"], reply[:min(rxlen, 96)]))
        for rel, want in exp.get("files", {}).items():
            f = rundir / rel
            if want == "absent":
                if f.exists():
                    problems.append("%s should be gone" % rel)
            elif not f.exists():
                problems.append("%s is missing" % rel)
            elif want != "present" and want.encode() not in f.read_bytes():
                problems.append("%s lacks %r" % (rel, want))
        for key, want in exp.get("ini", {}).items():
            section, field = key.split(".", 1)
            ini = (rundir / "fnconfig.ini").read_text(errors="replace").replace("\r", "")
            m = re.search(r"^\[%s\]\n(?:[^\[].*\n)*?%s=(.*)$" % (re.escape(section), re.escape(field)),
                          ini, re.M)
            if not m or m.group(1).strip() != want:
                problems.append("fnconfig.ini %s is %r, wanted %r" %
                                (key, m.group(1).strip() if m else None, want))
        for logname, want in exp.get("log", {}).items():
            text = (rundir / logname).read_text(errors="replace") if (rundir / logname).exists() else ""
            if want not in text:
                problems.append("%s lacks %r" % (logname, want))
        if "boot" in exp:
            state = {0: "IDLE", 1: "XFER", 2: "READY", 0x80: "FAILED"}.get(status[6], "?")
            if state != exp["boot"]:
                problems.append("boot state %s, wanted %s" % (state, exp["boot"]))
    res["ok"] = not problems
    res["note"] = "; ".join(problems) if problems else exp.get("note", "")
    res["trace"] = ["dev=%s cmd=%s np=%s tx=%s err=%s reply=%s rx=%s" %
                    (t[0], t[1], t[2], t[3], t[5], t[6], t[7]) for t in txns]
    return name, res


def main():
    cmds = json.loads(Path(os.environ.get("CMDS", PG / "tools" / "commands.json")).read_text())
    exempt = json.loads(Path(os.environ.get("EXEMPT", PG / "tools" / "refexempt.json")).read_text())
    want = set(sys.argv[1:])
    todo = [c for c in cmds if (not want or c["name"] in want) and c["name"] not in exempt]
    BUILD.mkdir(parents=True, exist_ok=True)
    resfile = Path(os.environ.get("RESULTS", PG / "build" / "refresults.json"))
    results = json.loads(resfile.read_text()) if (want and resfile.exists()) else {}
    with ThreadPoolExecutor(int(os.environ.get("JOBS", "6"))) as pool:
        for name, res in pool.map(run, todo):
            results[name] = res
            if not res["ok"]:
                print("refcheck: FAIL %-36s %s" % (name, res["note"]))
    resfile.write_text(json.dumps(results, indent=1, sort_keys=True) + "\n")
    ran = [c["name"] for c in cmds if c["name"] not in exempt]
    passed = sum(1 for n in ran if results.get(n, {}).get("ok"))
    print("refcheck: %d/%d examples ran and matched; %d exempt (tools/refexempt.json)"
          % (passed, len(ran), len(exempt)))
    return 0 if passed == len(ran) else 1


if __name__ == "__main__":
    sys.exit(main())
