;=====================================================================
; FUJNET.S -- FujiNet BASIC for OS-65D V3.3 (OSI Challenger 1P /
; Superboard II with the FujiNet card): the Apple II FujiNet BASIC
; extension's N-commands as OS-65D DOS commands, DISK!"NOPEN 1,U$,4,0"
; from BASIC or typed at the A* prompt, and the FujiNet printer as
; device 4.
;
; Copyright (C) 2026 Thomas Cherryhomes
; SPDX-License-Identifier: GPL-3.0-or-later
;=====================================================================

        .setcpu "6502"

        .include "os65d.inc"
        .include "install.inc"
        .include "util.inc"
        .include "fnbus.inc"
        .include "hook.inc"
        .include "args.inc"
        .include "cmds.inc"
        .include "printer.inc"
