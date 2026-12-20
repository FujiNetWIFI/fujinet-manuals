-- pgdrive.lua -- the Programmer's Guide's copy of channelf/tools/chfdrive.lua, with
-- one more step, dump. Runs a .steps scenario on the Channel F in MAME.
--
-- Env: STEPS (the scenario file), OUT (where shots and drive.log go), CHF_FONT (the Lua font
-- table from tools/mkfontlua.py). Lines of a .steps file (a ';' line is for shoot.sh):
--
--   wait N                  N frames
--   until TEXT [N]          until TEXT is on the screen (CONFIG's font), N frames at most
--   gone TEXT [N]           until it is not
--   stable N [MAX]          until the picture has not changed for N frames
--   pick TEXT [N]           CONFIG: move the cursor (paging down) to the row holding TEXT
--   press KEY [HOLD]        KEY down for HOLD frames (6), then up for 14
--   down KEY / up KEY       hold KEY down, or let it go
--   shot NAME               the video RAM to OUT/NAME.vram, its text to OUT/NAME.txt
--   text                    the screen's text into the log
--   ram ADDR                a byte of memory into the log
--   dump ADDR LEN NAME      LEN bytes of memory, as hex, to OUT/NAME.hex
--   expect ADDR VAL         fail unless memory ADDR holds VAL
--   untilram ADDR VAL [N]   until it does
--   poke ADDR VAL           store a byte
--   reset                   the console's RESET
--   quit
--
-- Keys are the console's own: time, mode, hold, start (buttons 1-4: the BIOS reads MODE
-- in bit 1 and HOLD in bit 2, which MAME's field names have the other way round);
-- the right hand-controller's push, pull, twl, twr (twist counter-clockwise / clockwise),
-- up, down, left, right; "l." before one for the left controller.
-- Addresses and values are hex.

local OUT = os.getenv("OUT") or "."
local FONT = dofile(os.getenv("CHF_FONT"))

if _G._chfd then _G._chfd:unsubscribe(); _G._chfd = nil end
local resume_at = _G.CHFD_RESUME or 1
_G.CHFD_RESUME = nil

local log = io.open(OUT .. "/drive.log", resume_at > 1 and "a" or "w")
local function say(fmt, ...)
    local s = string.format(fmt, ...)
    print("DRIVE: " .. s)
    log:write(s .. "\n"); log:flush()
end

local lines = {}
for l in io.lines(os.getenv("STEPS")) do
    l = l:gsub("\r", "")
    if l:match("%S") and not l:match("^%s*[;#]") then lines[#lines + 1] = l end
end

local machine = manager.machine
local sp = machine.devices[":maincpu"].spaces["program"]
local vram = machine.memory.regions[":vram"]

local PANEL = { time = "TIME (Button 1)", mode = "HOLD (Button 2)",
                hold = "MODE (Button 3)", start = "START (Button 4)" }
local CTL = { push = "Push Down", pull = "Pull Up", twl = "Twist Counterclockwise",
              twr = "Twist Clockwise", up = "Up", down = "Down", left = "Left",
              right = "Right" }

local function field(key)
    if PANEL[key] then return machine.ioport.ports[":PANEL"].fields[PANEL[key]] end
    local side, k = key:match("^(l)%.(.+)$")
    local port, p = ":RIGHT_C", "P1 "
    if side then port, p = ":LEFT_C", "P2 " else k = key end
    local f = CTL[k] and machine.ioport.ports[port].fields[p .. CTL[k]]
    if not f then error("no such key: " .. key) end
    return f
end

local function px(x, y) return vram:read_u8(y * 128 + x) & 3 end

-- The screen as text, in CONFIG's grid: 23 cells of 4 x 6 from (4, 4), 9 rows.
local function screen_text()
    local out = {}
    for r = 0, 8 do
        local row = {}
        for c = 0, 22 do
            local x0, y0 = 4 + c * 4, 4 + r * 6
            local bg = px(x0 + 3, y0 + 5)
            local pat = 0
            for y = 0, 4 do
                for x = 0, 2 do
                    pat = (pat << 1) | ((px(x0 + x, y0 + y) ~= bg) and 1 or 0)
                end
            end
            row[#row + 1] = (pat == 0) and " " or (FONT[pat] or "`")
        end
        out[#out + 1] = table.concat(row):gsub("%s+$", "")
    end
    return out
end
-- CONFIG's font draws a and m alike, g and o alike (lowercase is the capital squashed),
-- 0 and O, 5 and S: compare with each pair folded to one.
local function fold(s)
    return (s:gsub("a", "m"):gsub("g", "o"):upper():gsub("0", "O"):gsub("5", "S"))
end
local function on_screen(want)
    local w = fold(want)
    for _, l in ipairs(screen_text()) do
        if fold(l):find(w, 1, true) then return true end
    end
    return false
end
local function vram_string() return vram:read(0, 128 * 64) end

local function frames(n) for _ = 1, n do coroutine.yield() end end
local fail_flag = false
local function fail(fmt, ...)
    say("FAIL " .. string.format(fmt, ...))
    for _, l in ipairs(screen_text()) do say("  |%s", l) end
    fail_flag = true
    error("stop")
end
local function arg_text(rest)
    local q, n = rest:match('^"(.-)"%s*(%d*)$')
    if q then return q, tonumber(n) end
    return rest, nil
end

local function run()
    for i = resume_at, #lines do
        local line = lines[i]
        local cmd, rest = line:match("^%s*(%S+)%s*(.-)%s*$")
        if cmd == "wait" then
            frames(tonumber(rest))
        elseif cmd == "until" or cmd == "gone" then
            local want, n = arg_text(rest)
            n = n or 3600
            local t = 0
            while on_screen(want) ~= (cmd == "until") do
                frames(3); t = t + 3
                if t > n then fail("%s %q after %d frames", cmd, want, t) end
            end
            say("%s %q after %d frames", cmd, want, t)
        elseif cmd == "pick" then
            -- CONFIG's lists: walk the cursor (">" in the first cell) to the row holding
            -- TEXT, paging down (button 2) when it isn't on this page
            local want, n = arg_text(rest)
            n = n or 60
            local w = fold(want)
            for _ = 1, n do
                local rows = screen_text()
                local here, there = false, false
                for _, l in ipairs(rows) do
                    if fold(l):find(w, 1, true) then
                        there = true
                        if l:sub(1, 1) == ">" then here = true end
                    end
                end
                if here then break end
                if there then
                    field("down"):set_value(1); frames(6); field("down"):set_value(0); frames(20)
                else
                    field("mode"):set_value(1); frames(6); field("mode"):set_value(0)
                    frames(20)
                    local last, same = vram_string(), 0
                    while same < 40 do
                        frames(1)
                        local v = vram_string()
                        if v == last then same = same + 1 else same, last = 0, v end
                    end
                end
            end
            local ok = false
            for _, l in ipairs(screen_text()) do
                if l:sub(1, 1) == ">" and fold(l):find(w, 1, true) then ok = true end
            end
            if not ok then fail("pick %q: never reached", want) end
            say("pick %q", want)
        elseif cmd == "stable" then
            local n, max = rest:match("^(%d+)%s*(%d*)$")
            n, max = tonumber(n), tonumber(max) or 3600
            local last, same, t = vram_string(), 0, 0
            while same < n do
                frames(1); t = t + 1
                local v = vram_string()
                if v == last then same = same + 1 else same, last = 0, v end
                if t > max then fail("stable %d: still changing after %d frames", n, t) end
            end
        elseif cmd == "press" then
            local key, hold = rest:match("^(%S+)%s*(%d*)$")
            local f = field(key)
            f:set_value(1); frames(tonumber(hold) or 6)
            f:set_value(0); frames(14)
        elseif cmd == "down" or cmd == "up" then
            field(rest):set_value(cmd == "down" and 1 or 0)
            frames(2)
        elseif cmd == "shot" then
            local f = io.open(OUT .. "/" .. rest .. ".vram", "wb")
            f:write(vram_string()); f:close()
            local t = io.open(OUT .. "/" .. rest .. ".txt", "w")
            t:write(table.concat(screen_text(), "\n") .. "\n"); t:close()
            say("shot %s", rest)
        elseif cmd == "text" then
            for _, l in ipairs(screen_text()) do say("  |%s", l) end
        elseif cmd == "dump" then
            local a, n, name = rest:match("^(%x+)%s+(%x+)%s+(%S+)$")
            a, n = tonumber(a, 16), tonumber(n, 16)
            local hex = {}
            for k = 0, n - 1 do hex[#hex + 1] = string.format("%02X", sp:read_u8(a + k)) end
            local f = io.open(OUT .. "/" .. name .. ".hex", "w")
            f:write(table.concat(hex) .. "\n"); f:close()
            say("dump %04X %d %s", a, n, name)
        elseif cmd == "ram" then
            local a = tonumber(rest, 16)
            say("ram %04X = %02X", a, sp:read_u8(a))
        elseif cmd == "expect" or cmd == "untilram" then
            local a, v, n = rest:match("^(%x+)%s+(%x+)%s*(%d*)$")
            a, v = tonumber(a, 16), tonumber(v, 16)
            local t, max = 0, (cmd == "expect") and 0 or (tonumber(n) or 3600)
            while sp:read_u8(a) ~= v do
                if t >= max then fail("%04X is %02X, wanted %02X", a, sp:read_u8(a), v) end
                frames(1); t = t + 1
            end
        elseif cmd == "poke" then
            local a, v = rest:match("^(%x+)%s+(%x+)$")
            sp:write_u8(tonumber(a, 16), tonumber(v, 16))
        elseif cmd == "reset" then
            say("reset")
            _G.CHFD_RESUME = i + 1
            machine:soft_reset()
            frames(100000)       -- the script starts again after the reset
        elseif cmd == "quit" then
            break
        else
            fail("unknown step: %s", line)
        end
    end
    say("DONE")
end

local co = coroutine.create(run)
local finished = false
_G._chfd = emu.add_machine_frame_notifier(function()
    if finished then return end
    local ok, err = coroutine.resume(co)
    if not ok then
        if not fail_flag then say("FAIL lua: %s", tostring(err)) end
        finished = true
        machine:exit()
    elseif coroutine.status(co) == "dead" then
        finished = true
        machine:exit()
    end
end)
