#import "lib.typ": *

#let snip(name, title) = codefile("/programmers-guide/snippets/" + name + ".asm", title: title)

#chapter("The F8 for FujiNet Programmers", cols: 2, span: 1, label: <f8>)[
The F8 is like no other 8-bit processor, and a few of its habits catch out anyone who knows
the 6502 or the Z80. Every one of them below cost real time in writing CONFIG and the
FujiNet games; the library and the programs in this guide are written around them.
#ix("F8")

#sect("The registers")
The accumulator, A, does all the arithmetic. Beside it are 64 bytes of scratchpad, r0 to r63,
but only r0 to r11 can be named in an instruction. r9 is also J, where the status flags can be
kept; r10-r11 are H, r12-r13 K and r14-r15 Q, the pairs that hold addresses. Everything above
r15 is reached through the ISAR, the indirect scratchpad address register:
#ix("scratchpad")
#ix("ISAR")

#snip("isar", "Reaching r16 and above")

The BIOS keeps its own things in the scratchpad: r40 to r58 are its stack of return addresses
and r59 the pointer to it. A FujiNet program has the cartridge's 30K of RAM for its variables,
so the scratchpad need hold only what a few instructions in a row are working on.

#sect("PI and JMP spoil A")
A call, #hx("PI"), and a jump, #hx("JMP"), both pass the target's address through A: when they
are done, A holds its high byte. Nothing can be handed to a routine in A.
#ix("PI", sub: "spoils A")

#snip("a-across-pi", "Passing a value to a routine")

Results come back in A without harm, because #hx("POP") does not touch it. The library's
routines take their arguments in r0 to r3 and give back A.

#sect("One return address")
#hx("PI") puts the return address in PC1 and #hx("POP") returns to it, but there is only one
PC1. A routine that calls another must save its own return address first. The BIOS keeps a
stack of nine for this, and the library's #hx("ENTER") and #hx("LEAVE") use it:
#ix("ENTER and LEAVE")

#codefile(L("bookdefs.inc"), from: "ENTER\tMACRO", to: "\tPK", title: "bookdefs.inc: ENTER and LEAVE")

#snip("enter-leave", "A routine that calls another")

Nine levels is not many. A routine that calls nothing (a _leaf_) needs no #hx("ENTER"). A
program's screens are best reached by #hx("JMP"), never #hx("PI"): nothing returns from a
screen, so a call would leave its address on the stack for good, and after nine screens the
stack runs over. CONFIG did exactly this until it was caught.

#sect("Compares and the flags")
The F8 compares with #hx("CI") (an immediate) and #hx("CM") (a byte of memory), each of which
subtracts A from the other operand, and with nothing at all for two registers.
#hx("BP") and #hx("BM") read bit 7 of the result as a sign: 181 minus 1 is 180, which has bit 7
set and reads as minus. For numbers that are not signed, use the carry, #hx("BC") and
#hx("BNC").
#ix("compares")

#snip("compare", "Unsigned compares")

Which operand is negated decides which way the test goes, and a wrong choice reads just as
right in the comment. Four of CONFIG's bugs were this one.

#sect("Adding sixteen bits")
#hx("LR") leaves the flags alone, so the carry from the low bytes survives to the high bytes'
#hx("LNK"):

#snip("add16", "A 16-bit add")

#sect("Short branches")
The branches reach 127 bytes either way, no further; the assembler says so when one does not.
Turn the test round and jump:

#snip("far-branch", "A branch that is too far")

#sect("Drawing spoils registers")
The screen routines use most of r0 to r8 as they work (Appendix B says which). Keep a loop's
counter in RAM, not in a register, when the loop draws: three of CONFIG's loops once never
ended, or drew one cell, for that reason.

#sect("r9 belongs to the mailbox")
#hx("FNGO") and #hx("FNDO") keep the request's number in r9 while they wait. Anything a program
keeps in r9 is gone after a request.
]
