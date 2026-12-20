#!/usr/bin/env python3
"""f8table.py MAME-F8DASM.cpp OUT.json ASM... -- the F8 instructions a book uses, for its appendix.

The operand forms come from MAME's F8 disassembler (src/devices/cpu/f8/f8dasm.cpp),
the same core the book's programs ran on; which instructions to list comes from the book's
own sources (every mnemonic any ASM file names); what each one does is written here, one line
apiece, checked against MAME's f8.cpp. Writes [{mn, forms, does}] in a sensible
order: loads, memory, arithmetic, logic, compares, branches, calls, I/O, the rest.
"""
import json
import re
import sys

DOES = [
    # (mnemonic, what it does; flags as F8: OVF, ZERO, CARRY, SIGN)
    ("LR", "copies a register to another: A, r0-r11, K, Q, H, DC, PC1 (P), PC0 (P0), ISAR "
           "(IS), status (W, J); flags unchanged"),
    ("LI", "A = the byte that follows; flags unchanged"),
    ("LIS", "A = 0 to 15 (short form); flags unchanged"),
    ("CLR", "A = 0; flags unchanged"),
    ("LISU", "the ISAR's upper octal digit = 0 to 7: picks a bank of eight registers"),
    ("LISL", "the ISAR's lower octal digit = 0 to 7"),
    ("DCI", "DC0 = the two bytes that follow"),
    ("XDC", "swaps DC0 and DC1"),
    ("ADC", "DC0 = DC0 + A, A taken as signed"),
    ("LM", "A = the byte at DC0; DC0 + 1; flags unchanged"),
    ("ST", "the byte at DC0 = A; DC0 + 1"),
    ("AM", "A = A + the byte at DC0; DC0 + 1; all four flags"),
    ("AMD", "A = A + the byte at DC0, decimal; DC0 + 1"),
    ("NM", "A = A AND the byte at DC0; DC0 + 1; OVF and CARRY cleared"),
    ("OM", "A = A OR the byte at DC0; DC0 + 1"),
    ("XM", "A = A XOR the byte at DC0; DC0 + 1"),
    ("CM", "flags from (the byte at DC0) - A; A unchanged; DC0 + 1"),
    ("AS", "A = A + a register; all four flags (carry: an unsigned overflow)"),
    ("ASD", "A = A + a register, decimal"),
    ("AI", "A = A + the byte that follows; all four flags"),
    ("LNK", "A = A + the carry; all four flags"),
    ("INC", "A = A + 1; all four flags"),
    ("DS", "a register - 1; all four flags, from the register"),
    ("NS", "A = A AND a register; ZERO and SIGN, OVF and CARRY cleared"),
    ("NI", "A = A AND the byte that follows"),
    ("XS", "A = A XOR a register"),
    ("XI", "A = A XOR the byte that follows"),
    ("OI", "A = A OR the byte that follows"),
    ("COM", "A = NOT A"),
    ("SL", "A shifted left 1 or 4 bits, zeros in"),
    ("SR", "A shifted right 1 or 4 bits, zeros in"),
    ("CI", "flags from (the byte that follows) - A; A unchanged: CARRY when it is >= A "
           "unsigned, ZERO when equal"),
    ("BR", "branches, -128 to +127 bytes"),
    ("BZ", "branches if ZERO"),
    ("BNZ", "branches unless ZERO"),
    ("BC", "branches if CARRY"),
    ("BNC", "branches unless CARRY"),
    ("BP", "branches if SIGN is set: the result's bit 7 was 0 (zero counts as plus)"),
    ("BM", "branches if SIGN is clear: the result's bit 7 was 1"),
    ("BNO", "branches unless OVF"),
    ("BT", "branches if any of the flags named by a 3-bit mask is set"),
    ("BF", "branches if none of the flags named by a 4-bit mask is set"),
    ("BR7", "branches unless the ISAR's lower digit is 7"),
    ("JMP", "PC0 = the two bytes that follow; A = their high byte"),
    ("PI", "PC1 = the return address, PC0 = the two bytes that follow; A = their high byte"),
    ("POP", "PC0 = PC1: returns"),
    ("PK", "PC1 = PC0, PC0 = K: calls the address in K"),
    ("INS", "A = I/O port 0 to 15; ZERO and SIGN"),
    ("OUTS", "I/O port 0 to 15 = A"),
    ("IN", "A = I/O port 0 to 255; ZERO and SIGN"),
    ("OUT", "I/O port 0 to 255 = A"),
    ("DI", "interrupts off"),
    ("EI", "interrupts on"),
    ("NOP", "nothing"),
]
ORDER = [m for m, _ in DOES]
DIRECTIVES = {"EQU", "DB", "DW", "DS", "ORG", "INCLUDE", "CPU", "END", "MACRO", "ENDM", "IF",
              "ELSE", "ENDIF", "BINCLUDE", "SET", "ALIGN", "RES", "SHARED", "FUNCTION", "IFDEF",
              "IFNDEF", "MESSAGE", "ERROR", "WARNING", "PAGE", "LISTING", "MACEXP", "LABEL",
              "PHASE", "DEPHASE", "SEGMENT", "RESTORE", "SAVE", "IRP", "REPT", "WHILE", "ENDW"}


def dasm_forms(path):
    """mnemonic -> (forms, opcodes) from f8dasm.cpp's switch."""
    text = open(path).read()
    out = {}
    for block in re.findall(r"((?:\s*case 0x[0-9a-f]{2}:[^\n]*\n)+)(.*?)break;", text, re.S):
        codes = [int(c, 16) for c in re.findall(r"case 0x([0-9a-f]{2}):", block[0])]
        fmt = re.search(r'stream_format\(stream, "([^"]*)"', block[1])
        if not fmt:
            continue
        mn = fmt.group(1).split()[0]
        form = fmt.group(1).replace("H'%04X'", "addr").replace("H'%02X'", "n")
        form = re.sub(r"\s+", " ", form.replace("%s", "r").replace("%d", "n")).strip()
        forms, ops = out.setdefault(mn, ([], []))
        if form not in forms:
            forms.append(form)
        ops.extend(codes)
    return out


def used(files):
    macros, seen = set(), set()
    for f in files:
        for line in open(f, errors="replace"):
            m = re.match(r"^\s*([A-Za-z_]\w*)\s+MACRO\b", line)
            if m:
                macros.add(m.group(1).upper())
    for f in files:
        for line in open(f, errors="replace"):
            code = line.split(";", 1)[0]
            m = re.match(r"^(?:[A-Za-z_]\w*:)?\s+([A-Za-z]\w*)", code)
            if not m:
                continue
            mn = m.group(1).upper()
            if mn not in DIRECTIVES and mn not in macros:
                seen.add(mn)
    return seen


def span(codes):
    codes = sorted(set(codes))
    parts, start = [], None
    for k, c in enumerate(codes):
        if start is None:
            start = c
        if k + 1 == len(codes) or codes[k + 1] != c + 1:
            parts.append("%02X" % start if start == c else "%02X-%02X" % (start, c))
            start = None
    return ", ".join(parts)


def main():
    dasm, out, files = sys.argv[1], sys.argv[2], sys.argv[3:]
    forms = dasm_forms(dasm)
    names = used(files)
    unknown = sorted(n for n in names if n not in dict(DOES))
    if unknown:
        sys.exit("f8table: no description for %s" % ", ".join(unknown))
    rows = []
    for mn in ORDER:
        if mn not in names:
            continue
        f, ops = forms.get(mn, ([mn], []))
        rows.append({"mn": mn, "forms": f[:6], "does": dict(DOES)[mn]})
    json.dump(rows, open(out, "w"), indent=1)
    print("f8table: %d instructions used, of %d" % (len(rows), len(ORDER)))


main()
