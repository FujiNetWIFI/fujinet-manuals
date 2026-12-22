-- c1pprog.lua -- the Programmer's Manual's step driver: fujinet-firmware's
-- pico/osic1p/emu/c1ptext.lua, grown for the listings (listings/rig.sh puts it in
-- c1ptext.lua's place). Added verbs:
--   shot NAME                 save $D000-$D3FF and the last $D800 value as $C1P_SHOTS/NAME.bin
--                             (1025 bytes), which common/osi.typ's osiscreen() typesets
--   typeln TEXT [SECS]        post TEXT and a RETURN, then wait until the natural keyboard
--                             has typed it all and SECS more (default 0.5), so BASIC has
--                             stored a long line before the next one starts: the C1P's
--                             keyboard is a matrix the ROM scans, and keys pressed while
--                             BASIC is busy are lost
--   typefile PATH [SECS]      typeln every line of the file at PATH
--   tap                       from here on, write every CPU access to the pipe ($C200-$C202)
--                             to $C1P_TAP, dummy reads included, with the PC that made it;
--                             STATUS and TICK reads are counted, not listed
--
-- c1ptext.lua -- drives a MAME Challenger 1P from a scenario's step lines and prints a verdict.
--
-- The steps file is $C1P_STEPS: lines starting with ';' are run.sh's, the rest are
--   config PORT FIELD VALUE   set a configuration switch before the first frame
--   wait TEXT [SECS]          until the screen shows TEXT (default 30 emulated seconds)
--   type TEXT                 post keys; \r is RETURN
--   key NAME [SECS]           hold a key by its port field name for SECS (default 0.2)
--   sleep SECS
--   must TEXT                 the screen shows TEXT now
--   dump                      print the screen
--   cmpmem HEXADDR FILE        memory from HEXADDR holds FILE
--   reset                     a soft reset: the machine starts over, the card keeps what it saved
--   d800 HEXVALUE             the last byte written to $D800 is HEXVALUE (bit 0: 48x12, bit 1: color)
--   pass                      print the verdict and exit ($C1P_KEEP=1: and keep running)
-- TEXT is matched exactly; quotes around it are dropped, and \" inside is a quote.
-- The screen is read as $D800 last set it: 32 rows of 32, or 16 rows of 64, and TEXT
-- may also run across the text window's rows.

-- A soft reset runs this script again: the run in progress carries on.
if C1PTEXT_RUNNING then
    return
end
C1PTEXT_RUNNING = true

local steps = {}
local path = os.getenv("C1P_STEPS")
if path then
    for line in io.lines(path) do
        if not line:match("^%s*;") and line:match("%S") then
            table.insert(steps, line)
        end
    end
end

local machine = manager.machine
local program = machine.devices[":m6502"].spaces["program"]
local step_idx = 1
local step_start = nil
local held_field = nil
local held_until = 0
local typing_until = nil
local file_lines = nil
local file_idx = 1
local verdict_given = false
local wide = false -- $D800 bit 0: 64 x 16
local last_d800 = 0

C1PTEXT_D800 = program:install_write_tap(0xD800, 0xD800, "c1ptext_d800",
    function(offset, data, mask)
        wide = (data & 1) ~= 0
        last_d800 = data
    end)

local function now_secs()
    return machine.time:as_double()
end

local function screen_lines()
    local cols, rows = 32, 32
    if wide then
        cols, rows = 64, 16
    end
    local lines = {}
    for row = 0, rows - 1 do
        local chars = {}
        for col = 0, cols - 1 do
            local byte = program:read_u8(0xD000 + row * cols + col)
            if byte < 0x20 or byte > 0x7E then
                byte = 0x20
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

-- The text window run together, so a line conio or the ROM wrapped still matches: 24x24
-- from row 4, column 5, or 48x12 from row 2, column 11.
local function window_text()
    local cols, first_row, first_col, width, height = 32, 4, 5, 24, 24
    if wide then
        cols, first_row, first_col, width, height = 64, 2, 11, 48, 12
    end
    local chars = {}
    for row = first_row, first_row + height - 1 do
        for col = first_col, first_col + width - 1 do
            local byte = program:read_u8(0xD000 + row * cols + col)
            if byte < 0x20 or byte > 0x7E then
                byte = 0x20
            end
            chars[#chars + 1] = string.char(byte)
        end
    end
    return table.concat(chars)
end

local function shows(text)
    return screen_text():find(text, 1, true) ~= nil or window_text():find(text, 1, true) ~= nil
end

-- How many times the text shows on the screen's rows (an echo repeats a typed line).
local function count_shown(text)
    local total, from = 0, 1
    local screen = screen_text()
    while true do
        local found = screen:find(text, from, true)
        if not found then
            return total
        end
        total, from = total + 1, found + #text
    end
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
    if os.getenv("C1P_KEEP") ~= "1" then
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
            print("c1ptext: no field " .. tostring(port_tag) .. " " .. tostring(field_name))
        end
    else
        remaining[#remaining + 1] = line
    end
end
steps = remaining

-- Pipe traffic to $C1P_TAP: "W C200 C0 pc=0F12", "R C200 06 pc=..."; STATUS and TICK reads
-- are counted and the count written before the next listed access.
local tap_file = nil
local tap_quiet = 0
local function start_tap()
    if tap_file then
        return
    end
    local path = os.getenv("C1P_TAP")
    if not path or path == "" then
        return
    end
    tap_file = io.open(path, "w")
    local pc_state = machine.devices[":m6502"].state["PC"]
    local function note(kind, offset, data)
        if kind == "R" and offset ~= 0xC200 then
            tap_quiet = tap_quiet + 1
            return
        end
        if tap_quiet > 0 then
            tap_file:write(string.format("(%d status/tick reads)\n", tap_quiet))
            tap_quiet = 0
        end
        tap_file:write(string.format("%s %04X %02X pc=%04X t=%.4f\n", kind, offset, data,
            pc_state.value, now_secs()))
    end
    C1PTAP_R = program:install_read_tap(0xC200, 0xC202, "c1ptap_read",
        function(offset, data, mask) note("R", offset, data & 0xFF) end)
    C1PTAP_W = program:install_write_tap(0xC200, 0xC201, "c1ptap_write",
        function(offset, data, mask) note("W", offset, data & 0xFF) end)
    C1PTAP_STOP = emu.add_machine_stop_notifier(function() tap_file:close() end)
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
    elseif verb == "twice" then
        if count_shown(text) >= 2 then
            advance = true
        elseif tnow - step_start > (secs or 30) then
            finish(false, "timeout waiting for a second " .. text)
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
    elseif verb == "cmpmem" then
        local addr, file = text:match("^(%x+)%s+(%S+)$")
        local blob = io.open(file, "rb"):read("a")
        local base = tonumber(addr, 16)
        for idx = 1, #blob do
            local have = program:read_u8(base + idx - 1)
            if have ~= blob:byte(idx) then
                finish(false, string.format("memory %04X is %02X, %s has %02X", base + idx - 1,
                    have, file, blob:byte(idx)))
                return
            end
        end
        advance = true
    elseif verb == "d800" then
        local want = tonumber(text, 16)
        if last_d800 ~= want then
            finish(false, string.format("$D800 is %02X, not %02X", last_d800, want))
            return
        end
        advance = true
    elseif verb == "reset" then
        wide = false
        last_d800 = 0
        machine:soft_reset()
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
            for raw in fh:lines() do
                local fl = raw:gsub("\r$", "")
                if fl:match("%S") then
                    file_lines[#file_lines + 1] = fl
                end
            end
            fh:close()
            file_idx = 1
        end
        if typing_until == nil then
            local ln = verb == "typeln" and text or file_lines[file_idx]
            kbd:post(ln .. "\r")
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
    elseif verb == "tap" then
        start_tap()
        advance = true
    elseif verb == "shot" then
        local dir = os.getenv("C1P_SHOTS") or "."
        local out = io.open(dir .. "/" .. text .. ".bin", "wb")
        local bytes = {}
        for idx = 0, 0x3FF do
            bytes[#bytes + 1] = string.char(program:read_u8(0xD000 + idx))
        end
        bytes[#bytes + 1] = string.char(last_d800)
        out:write(table.concat(bytes))
        out:close()
        print("shot " .. text)
        dump()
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

-- $C1P_TRACE names a file that gets every CPU access to $C000-$C011, with runs of
-- the same access collapsed into one line and a count, so polling loops stay short.
local trace_path = os.getenv("C1P_TRACE")
if trace_path == "" then
    trace_path = nil
end
if trace_path then
    local trace_file = io.open(trace_path, "w")
    local pc_state = machine.devices[":m6502"].state["PC"]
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
    C1PTRACE_READ = program:install_read_tap(0xC000, 0xC011, "c1ptrace_read",
        function(offset, data, mask)
            note("R", offset, data)
        end)
    C1PTRACE_WRITE = program:install_write_tap(0xC000, 0xC011, "c1ptrace_write",
        function(offset, data, mask)
            note("W", offset, data)
        end)
    C1PTRACE_STOP = emu.add_machine_stop_notifier(function()
        if last_key then
            trace_file:write(string.format("%s x%d\n", last_key, repeats))
        end
        trace_file:close()
    end)
end

-- $C1P_WATCH=HEXADDR prints the PC of every write there.
local watch = os.getenv("C1P_WATCH")
if watch and watch ~= "" then
    local pc_state = machine.devices[":m6502"].state["PC"]
    local addr = tonumber(watch, 16)
    C1PWATCH = program:install_write_tap(addr, addr, "c1pwatch", function(offset, data, mask)
        print(string.format("watch: %04X <- %02X at pc=%04X t=%.4f", offset, data, pc_state.value,
            now_secs()))
    end)
end

C1PTEXT_FRAME = emu.add_machine_frame_notifier(run_step)
