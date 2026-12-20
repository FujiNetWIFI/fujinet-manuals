#!/usr/bin/env python3
"""defcheck.py -- every value in listings/bookdefs.inc against the firmware.

The mailbox's addresses and registers come from fujinet-firmware's
pico/channelf/firmware/include/fuji_mailbox.h and pico/common's
fuji_mailbox_proto.h, the command codes from include/fujiCommandID.h, the
devices from include/fujiDeviceID.h, all read with git show at FW_COMMIT
(default 0688d54c1). A name the book defines that has a source must equal it;
the console's own numbers (BIOS entry points, buttons, colours) are listed as
not checkable. Exit 1 on any mismatch.
"""
import os
import re
import subprocess
import sys
from pathlib import Path

PG = Path(__file__).resolve().parent.parent
REPO = os.environ.get("FUJINET_FIRMWARE", str(Path.home() / "Workspace" / "fujinet-firmware"))
COMMIT = os.environ.get("FW_COMMIT", "0688d54c1")


def show(rel):
    return subprocess.run(["git", "-C", REPO, "show", "%s:%s" % (COMMIT, rel)],
                          capture_output=True, text=True, check=True).stdout


def cvalue(expr, env):
    expr = re.sub(r"/\*.*?\*/", "", expr).split("//")[0].strip()
    expr = expr.replace("(", " ( ").replace(")", " ) ")
    toks = []
    for t in expr.split():
        if re.match(r"^0[xX][0-9A-Fa-f]+$|^\d+$", t):
            toks.append(str(int(t, 0)))
        elif t in env:
            toks.append(str(env[t]))
        elif re.match(r"^'.'$", t):
            toks.append(str(ord(t[1])))
        elif t in "()+-*":
            toks.append(t)
        else:
            return None
    try:
        return eval(" ".join(toks))
    except Exception:
        return None


def defines(text, env):
    for m in re.finditer(r"^#define\s+([A-Z0-9_]+)\s+(.+)$", text, re.M):
        v = cvalue(m.group(2), env)
        if v is not None:
            env[m.group(1)] = v
    return env


def asm_values(path):
    env = {}
    for line in Path(path).read_text().split("\n"):
        m = re.match(r"^([A-Z_][A-Z0-9_]*)\s+EQU\s+([^;]+)", line)
        if not m:
            continue
        e = m.group(2).strip()
        e = re.sub(r"\b([0-9][0-9A-F]*)H\b", lambda h: str(int(h.group(1), 16)), e)
        try:
            env[m.group(1)] = eval(e, {}, dict(env))
        except Exception:
            pass
    return env


fw = {}
defines(show("pico/common/include/fuji_mailbox_proto.h"), fw)
defines(show("pico/channelf/firmware/include/fuji_mailbox.h"), fw)
cmds = {m.group(1): int(m.group(2), 0) for m in re.finditer(
    r"^\s*([A-Z0-9_]+)\s*=\s*(0x[0-9A-Fa-f]+|\d+)", show("include/fujiCommandID.h"), re.M)}
devs = {m.group(1): int(m.group(2), 0) for m in re.finditer(
    r"^\s*([A-Z0-9_]+)\s*=\s*(0x[0-9A-Fa-f]+|\d+)", show("include/fujiDeviceID.h"), re.M)}

B = fw["FN_ARENA_BASE"]
SRC = {
    "FNACKSQ": B + fw["FN_R_ACKSEQ"], "FNSTATE": B + fw["FN_R_STATUS"],
    "FNERR": B + fw["FN_R_ERR"], "FNRCMD": B + fw["FN_R_REPLY_CMD"],
    "FNRXLO": B + fw["FN_R_RXLEN_LO"], "FNRXHI": B + fw["FN_R_RXLEN_HI"],
    "FNBSTAT": B + fw["FN_R_BOOT_STATE"], "FNBPCT": B + fw["FN_R_BOOT_PCT"],
    "FNBERR": B + fw["FN_R_BOOT_ERR"], "FNMAG0": B + fw["FN_R_MAGIC0"],
    "FNMAG1": B + fw["FN_R_MAGIC1"], "FNPVER": B + fw["FN_R_PROTO_VER"],
    "FNTICK": B + fw["FN_R_TICK_LO"], "FNREPLY": B + fw["FN_R_DATA"],
    "FNRSIZE": fw["FN_R_SLICE_LEN"], "FNREG": B + fw["FN_H_REGSEL"],
    "FNBANK": B + fw["FN_H_REGSEL"] + fw["FN_HOT_BANK"],
    "FNSWAP": B + fw["FN_H_REGSEL"] + fw["FN_HOT_SWAP"], "FNTX": B + fw["FN_H_DATA"],
    "FR_DEV": fw["FN_REG_DEVICE"], "FR_CMD": fw["FN_REG_CMD"], "FR_NPAR": fw["FN_REG_NPARAM"],
    "FR_DRST": fw["FN_REG_DATA_RST"], "FR_SEQ": fw["FN_REG_SEQ"],
    "FR_BLOK": fw["FN_REG_BOOTLOCK"], "FN_BLKM": fw["FN_BOOTLOCK_MAGIC"],
    "FN_ROM_BASE": fw["FN_ROM_BASE"], "FN_ROM_CLAIM": fw["FN_ROM_CLAIM"],
    "FN_WIN": fw["FN_APP_WIN"], "FN_PGSZ": fw["FN_APP_PAGE"],
    "FNB_IDL": fw["FN_BOOT_IDLE"], "FNB_XFR": fw["FN_BOOT_XFER"],
    "FNB_RDY": fw["FN_BOOT_READY"], "FNB_FAIL": fw["FN_BOOT_FAILED"],
    "FNE_OK": fw["FN_ERR_OK"], "FNE_NOL": fw["FN_ERR_NOLINK"], "FNE_TMO": fw["FN_ERR_TIMEOUT"],
    "FNE_BAD": fw["FN_ERR_BADFRAME"], "FNE_BIG": fw["FN_ERR_TOOBIG"],
    "DEV_FUJI": devs["FUJINET"], "DEV_N1": devs["NETWORK"], "DEV_N8": devs["NETWORK"] + 7,
    "DEV_CLOCK": devs["CLOCK"], "DEV_PRINTER": devs["PRINTER"], "DEV_DISK1": devs["DISK"],
    "DEV_MODEM": devs["SERIAL"],
}
book = asm_values(PG / "listings" / "bookdefs.inc")
bad, checked, unchecked = [], 0, []
for name, value in book.items():
    if name in SRC:
        want = SRC[name]
    elif name in cmds:
        want = cmds[name]
    else:
        unchecked.append(name)
        continue
    checked += 1
    if value != want:
        bad.append("%s is %Xh in bookdefs.inc, %Xh in the firmware" % (name, value, want))
for b in bad:
    print("defcheck:", b)
print("defcheck: %d values checked against fujinet-firmware %s, %d wrong; not checkable: %s"
      % (checked, COMMIT, len(bad), " ".join(sorted(unchecked))))
sys.exit(1 if bad else 0)
