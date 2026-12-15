-- m1prog.lua -- fujinet-firmware's pico/trs80m1/emu/m1text.lua, grown for the
-- Programmer's Manual's listings: it drives a MAME Model I from a scenario's step lines
-- and prints a verdict. Added verbs:
--   typeln TEXT [SECS]        post TEXT and a RETURN, then wait until the natural
--                             keyboard has typed it all and SECS more (default 0.5), so a
--                             long BASIC line is tokenised before the next one starts
--                             (the Model I keyboard has no buffer: keys pressed while
--                             BASIC is busy are lost)
--   typefile PATH [SECS]      typeln every line of the file at PATH
--   presskeys TEXT [SECS]     press the keys for TEXT the way a person would, each
--                             held SECS (default 0.1) then let go for 0.06 s: the
--                             natural keyboard holds a key only 50 ms, too short for
--                             a program that looks at the keyboard between network
--                             calls. Letters, digits, space, '.', ':' and \r only
--   quickload PATH            load the /CMD at PATH into memory and jump to it, as if a
--                             DOS had run it (MAME's quickload), with 402Dh (the DOS's
--                             way back) pushed as the return address a DOS leaves: how
--                             the scenarios run a /CMD under LDOS without a tool to copy
--                             it onto LDOS's disk
--   tap                       from here on, write the pipe's bytes (IN and OUT on D0h,
--                             OUT on D1h) and the RS-232 board's (OUT E8h-EBh, IN EBh)
--                             to $M1_TAP; STATUS polls are left out
--   shot NAME                 write video RAM (3C00h-3FFFh, 1024 bytes as they are) to
--                             $M1_SHOTS/NAME.bin, and print the screen
--   softreset                 MAME's soft reset: the CPU from 0000h and the card's
--                             device_reset (its SYSRES*), as the Model I's RESET
--
-- The steps file is $M1_STEPS: lines starting with ';' are run.sh's, the rest are
--   config PORT FIELD VALUE   set a configuration switch before the first frame
--   wait TEXT [SECS]          until the screen shows TEXT (default 30 emulated seconds)
--   type TEXT                 post keys; \r is ENTER. A capital is the unshifted key,
--                             as on the Model I, and a small letter the shifted one
--   key NAME [SECS]           hold Break, Clear or Enter for SECS (default 0.2)
--   sleep SECS
--   must TEXT                 the screen shows TEXT now
--   dump                      print the screen
--   (and the verbs above)
--   pass                      print the verdict and exit ($M1_KEEP=1: and keep running)
-- TEXT is matched exactly; quotes around it are dropped, and \" inside is a quote.

-- MAME runs the autoboot script again after a soft reset: the first run's frame
-- notifier is still going, so a second run must do nothing (as in m1shots.lua).
if M1PROG_STARTED then
    return
end
M1PROG_STARTED = true

local steps = {}
local path = os.getenv("M1_STEPS")
if path then
    for line in io.lines(path) do
        if not line:match("^%s*;") and line:match("%S") then
            table.insert(steps, line)
        end
    end
end

local machine = manager.machine
local program = machine.devices[":maincpu"].spaces["program"]
local step_idx = 1
local step_start = nil
local held_field = nil
local held_until = 0
local verdict_given = false
local typing_until = nil
local file_lines = nil
local file_idx = 1
local press = nil -- presskeys: {text, idx, field, phase, until}
local KEYNAMES = {[" "] = "Space", ["\r"] = "Enter", ["."] = ". >", [":"] = ": *"}

local function now_secs()
    return machine.time:as_double()
end

-- The Model I has no lowercase without the mod: video RAM bit 6 is missing, so
-- 40h-5Fh read back as 00h-1Fh.
local function screen_lines()
    local lines = {}
    for row = 0, 15 do
        local chars = {}
        for col = 0, 63 do
            local byte = program:read_u8(0x3C00 + row * 64 + col)
            if byte >= 0x80 then
                byte = 0x23
            elseif byte < 0x20 then
                byte = byte + 0x40
            end
            chars[#chars + 1] = string.char(byte)
        end
        lines[#lines + 1] = table.concat(chars)
    end
    return lines
end

local function screen_text()
    return table.concat(screen_lines(), "\n")
end

local function dump()
    print("---- screen at " .. string.format("%.2f", now_secs()) .. " s ----")
    for _, line in ipairs(screen_lines()) do
        print("|" .. line .. "|")
    end
    io.stdout:flush()
end

local function shows(text)
    return screen_text():find(text, 1, true) ~= nil
end

local function finish(passed, why)
    if verdict_given then
        return
    end
    verdict_given = true
    if not passed then
        dump()
    end
    print("VERDICT " .. (passed and "PASS" or "FAIL") .. (why and (" " .. why) or ""))
    io.stdout:flush()
    if os.getenv("M1_KEEP") ~= "1" then
        machine:exit()
    end
end

local function unquote(text)
    return (text:gsub('^"(.*)"$', "%1"):gsub("\\r", "\r"):gsub('\\"', '"'))
end

-- Splits `verb rest`, and a trailing number off rest when `numbered`.
local function parse(line, numbered)
    local verb, rest = line:match("^%s*(%S+)%s*(.-)%s*$")
    local secs = nil
    if numbered then
        local body, num = rest:match('^(.-)%s+([%d%.]+)$')
        if body and (body:match('"$') or not rest:match('^"')) then
            rest, secs = body, tonumber(num)
        end
    end
    return verb, unquote(rest), secs
end

local function find_field(name)
    for _, port in pairs(machine.ioport.ports) do
        local field = port.fields[name]
        if field then
            return field
        end
    end
    return nil
end

-- config lines apply before the machine runs.
local remaining = {}
for _, line in ipairs(steps) do
    local verb, rest = line:match("^%s*(%S+)%s*(.-)%s*$")
    if verb == "config" then
        local port_tag, field_name, value = rest:match('^(%S+)%s+"(.-)"%s+(%S+)$')
        local port = machine.ioport.ports[port_tag]
        local field = port and port.fields[field_name]
        if field then
            field.user_value = tonumber(value)
        else
            print("m1text: no field " .. tostring(port_tag) .. " " .. tostring(field_name))
        end
    else
        remaining[#remaining + 1] = line
    end
end
steps = remaining

-- Port traffic to $M1_TAP: one line per access, "W D0 C0" or "R D1 AC", with a
-- time stamp whenever 50 ms have passed since the last line.
local tap_file = nil
local tap_last = -1
function start_tap()
    if tap_file then
        return
    end
    local path = os.getenv("M1_TAP")
    if not path or path == "" then
        return
    end
    tap_file = io.open(path, "w")
    local io_space = machine.devices[":maincpu"].spaces["io"]
    local function note(kind, port, data)
        local tnow = now_secs()
        if tnow - tap_last > 0.05 then
            tap_file:write(string.format("@%.3f\n", tnow))
        end
        tap_last = tnow
        tap_file:write(string.format("%s %02X %02X\n", kind, port, data))
    end
    M1TAP_R1 = io_space:install_read_tap(0xD0, 0xD0, "m1tap_rpipe",
        function(offset, data, mask) note("R", offset & 0xFF, data & 0xFF) end)
    M1TAP_W1 = io_space:install_write_tap(0xD0, 0xD1, "m1tap_wpipe",
        function(offset, data, mask) note("W", offset & 0xFF, data & 0xFF) end)
    M1TAP_R2 = io_space:install_read_tap(0xEA, 0xEB, "m1tap_ruart",
        function(offset, data, mask)
            if (offset & 0xFF) == 0xEB then note("R", offset & 0xFF, data & 0xFF) end
        end)
    M1TAP_W2 = io_space:install_write_tap(0xE8, 0xEB, "m1tap_wuart",
        function(offset, data, mask) note("W", offset & 0xFF, data & 0xFF) end)
    M1TAP_STOP = emu.add_machine_stop_notifier(function() tap_file:close() end)
end

local function run_step()
    local line = steps[step_idx]
    if not line then
        finish(true, "steps done")
        return
    end
    local verb, text, secs = parse(line, true)
    local tnow = now_secs()
    if not step_start then
        step_start = tnow
    end
    local advance = false
    if verb == "wait" then
        if shows(text) then
            advance = true
        elseif tnow - step_start > (secs or 30) then
            finish(false, "timeout waiting for " .. text)
            return
        end
    elseif verb == "type" then
        machine.natkeyboard:post(text)
        advance = true
    elseif verb == "key" then
        if not held_field then
            held_field = find_field(text)
            if not held_field then
                finish(false, "no key " .. text)
                return
            end
            held_field:set_value(1)
            held_until = tnow + (secs or 0.2)
        elseif tnow >= held_until then
            held_field:clear_value()
            held_field = nil
            advance = true
        end
    elseif verb == "sleep" then
        advance = tnow - step_start >= (tonumber(text) or 0)
    elseif verb == "must" then
        if not shows(text) then
            finish(false, "screen lacks " .. text)
            return
        end
        advance = true
    elseif verb == "dump" then
        dump()
        advance = true
    elseif verb == "typeln" or verb == "typefile" then
        local kbd = machine.natkeyboard
        if verb == "typefile" and not file_lines then
            file_lines = {}
            local fh = io.open(text, "r")
            if not fh then
                finish(false, "no file " .. text)
                return
            end
            for fl in fh:lines() do
                fl = fl:gsub("\r$", "")
                if fl:match("%S") then
                    file_lines[#file_lines + 1] = fl
                end
            end
            fh:close()
            file_idx = 1
        end
        if typing_until == nil then
            local line = verb == "typeln" and text or file_lines[file_idx]
            kbd:post(line .. "\r")
            typing_until = -1
        elseif typing_until < 0 then
            if kbd.empty then
                typing_until = tnow + (secs or 0.5)
            end
        elseif tnow >= typing_until then
            typing_until = nil
            if verb == "typefile" and file_idx < #file_lines then
                file_idx = file_idx + 1
            else
                file_lines = nil
                advance = true
            end
        end
    elseif verb == "presskeys" then
        if not press then
            press = {text = text, idx = 1, field = nil, phase = "next", till = 0}
        end
        if press.phase == "next" then
            if press.idx > #press.text then
                press = nil
                advance = true
            else
                local ch = press.text:sub(press.idx, press.idx)
                local field = find_field(KEYNAMES[ch] or ch)
                if not field then
                    finish(false, "no key for " .. ch)
                    return
                end
                field:set_value(1)
                press.field = field
                press.phase = "down"
                press.till = tnow + (secs or 0.1)
            end
        elseif press.phase == "down" and tnow >= press.till then
            press.field:clear_value()
            press.phase = "up"
            press.till = tnow + 0.06
        elseif press.phase == "up" and tnow >= press.till then
            press.idx = press.idx + 1
            press.phase = "next"
        end
    elseif verb == "quickload" then
        local image = machine.images[":quickload"]
        if not image then
            finish(false, "no quickload device")
            return
        end
        local cpu = machine.devices[":maincpu"]
        local stack = cpu.state["SP"].value - 2
        program:write_u8(stack, 0x2D)
        program:write_u8(stack + 1, 0x40)
        cpu.state["SP"].value = stack
        image:load(text)
        advance = true
    elseif verb == "tap" then
        start_tap()
        advance = true
    elseif verb == "shot" then
        local dir = os.getenv("M1_SHOTS") or "."
        local out = io.open(dir .. "/" .. text .. ".bin", "wb")
        local bytes = {}
        for addr = 0x3C00, 0x3FFF do
            bytes[#bytes + 1] = string.char(program:read_u8(addr))
        end
        out:write(table.concat(bytes))
        out:close()
        dump()
        advance = true
    elseif verb == "softreset" then
        machine:soft_reset()
        advance = true
    elseif verb == "pass" then
        finish(true)
        return
    else
        finish(false, "bad step " .. line)
        return
    end
    if advance then
        step_idx = step_idx + 1
        step_start = nil
    end
end

-- $M1_TRACE names a file that gets every CPU access to 37E0h-37EFh, with runs of
-- the same access collapsed into one line and a count, so polling loops stay short.
local trace_path = os.getenv("M1_TRACE")
if trace_path == "" then
    trace_path = nil
end
if trace_path then
    local trace_file = io.open(trace_path, "w")
    local pc_state = machine.devices[":maincpu"].state["PC"]
    local last_key = nil
    local repeats = 0
    local function note(kind, offset, data)
        local key = string.format("%s %04X %02X", kind, offset, data)
        if key == last_key then
            repeats = repeats + 1
            return
        end
        if last_key then
            trace_file:write(string.format("%s x%d\n", last_key, repeats))
        end
        last_key = key
        repeats = 1
        trace_file:write(string.format("@%.6f pc=%04X\n", now_secs(), pc_state.value))
    end
    M1TRACE_READ = program:install_read_tap(0x37E0, 0x37EF, "m1trace_read",
        function(offset, data, mask)
            note("R", offset, data)
        end)
    M1TRACE_WRITE = program:install_write_tap(0x37E0, 0x37EF, "m1trace_write",
        function(offset, data, mask)
            note("W", offset, data)
        end)
    M1TRACE_STOP = emu.add_machine_stop_notifier(function()
        if last_key then
            trace_file:write(string.format("%s x%d\n", last_key, repeats))
        end
        trace_file:close()
    end)
end

M1TEXT_FRAME = emu.add_machine_frame_notifier(run_step)
