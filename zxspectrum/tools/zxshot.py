#!/usr/bin/env python3
"""zxshot.py ZXTEXT.lua -- give a copy of fujinet-firmware's emu/zxtext.lua a `shot NAME` step.

  shot NAME   $ZX_SHOTS/NAME.scr: the 6912 bytes of the screen (bitmap and attributes, as
              the Spectrum's SCREEN$), then the border colour; and NAME.txt, the screen as
              text, read the way the rig reads it (its 32, 64 or 42 columns, whichever reads
              more). The border is the last write to the ULA's port, which a program may make
              without BORDCR (CONFIG does), else BORDCR's.
Used by tools/shoot.sh and programmers-manual/listings/rig.sh (RIG_SHOTS).
"""
import sys

lua = sys.argv[1]
text = open(lua).read()
old = '    elseif verb == "pass" then\n'
assert old in text, "shoot.sh: zxtext.lua's pass step moved"
shot = '''    elseif verb == "shot" then
        local dir = os.getenv("ZX_SHOTS") or "."
        local bytes = {}
        for addr = 0x4000, 0x5AFF do
            bytes[#bytes + 1] = string.char(program:read_u8(addr))
        end
        bytes[#bytes + 1] = string.char(SHOT_BORDER or ((program:read_u8(0x5C48) >> 3) & 7))
        local file = io.open(dir .. "/" .. rest .. ".scr", "wb")
        file:write(table.concat(bytes))
        file:close()
        file = io.open(dir .. "/" .. rest .. ".txt", "w")
        local best = screen_lines()
        for _key, alt in ipairs({screen_lines64(), screen_lines42()}) do
            if readable(alt) > readable(best) then
                best = alt
            end
        end
        file:write(table.concat(best, "\\n") .. "\\n")
        file:close()
        print("SHOT " .. rest)
'''
text = text.replace(old, shot + old)
# the border: the last write to the ULA's port (A0 low), which a program may make without
# BORDCR, as CONFIG does
old = "ZXTEXT_FRAME = emu.add_machine_frame_notifier(run_step)"
assert old in text, "shoot.sh: zxtext.lua's frame notifier moved"
tap = """local io_space = machine.devices[":maincpu"].spaces["io"]
SHOT_BORDER_TAP = io_space:install_write_tap(0x0000, 0xFFFF, "shot_border",
    function(offset, data, mask)
        if offset & 1 == 0 then
            SHOT_BORDER = data & 7
        end
        return data
    end)
"""
text = text.replace(old, tap + old)
open(lua, "w").write(text)

open(lua, "w").write(text)
