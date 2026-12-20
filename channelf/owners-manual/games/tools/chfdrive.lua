-- chfdrive.lua -- run a .steps scenario on the Channel F in MAME, one step at a time.
--
-- Env: STEPS (the scenario file), OUT (where shots and drive.log go), CHF_FONT (the Lua font
-- table from tools/mkfontlua.py). Lines of a .steps file (a ';' line is for shoot.sh):
--
--   wait N                  N frames
--   until TEXT [N]          until TEXT is on the screen (CONFIG's font), N frames at most;
--                           "A|B" waits for either
--   gone TEXT [N]           until it is not
--   stable N [MAX]          until the picture has not changed for N frames
--   pick TEXT [N]           CONFIG: move the cursor (paging down) to the row holding TEXT
--   type TEXT               CONFIG's on-screen keyboard: type TEXT with real presses
--   key CELL                ... and pick CASE, SPC, DEL, OK or ESC
--   grid TEXT               the card games' 13 x 3 name keyboard: TEXT, then OK
--   sh CMD                  run CMD in the rig's namespaces (e.g. curl a debug route)
--   kbdat X Y CASE          where `type` finds the keyboard's cursor and case (hex)
--   presswait KEY [MAX]     hold KEY until the picture changes (MAX frames, 600)
--   tryhold KEY [MAX]       the same, but carry on if nothing changes
--   press KEY [HOLD]        KEY down for HOLD frames (6), then up for 14
--   shot NAME               the video RAM to OUT/NAME.vram, its text to OUT/NAME.txt
--   text                    the screen's text into the log
--   ram ADDR                a byte of memory into the log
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
-- WANT may hold alternatives, "A|B": any one of them on the screen will do.
local function on_screen(want)
    local rows = screen_text()
    for alt in want:gmatch("[^|]+") do
        local w = fold(alt)
        for _, l in ipairs(rows) do
            if fold(l):find(w, 1, true) then return true end
        end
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

-- CONFIG's on-screen keyboard (fujinet-config channelf/src/edit.inc): four rows of sixteen
-- characters, then CASE SPC DEL OK ESC. The stick moves up and down, button 1 left, button 2
-- right, the plunger picks. Its cursor and case live at $8013 (x), $8014 (y), $8017.
local KBD = { "abcdefghijklmnop", "qrstuvwxyz012345", "6789.-_/:;!?@#$%", "&*()+=[]{}<>,'~ " }
local KCTL = { CASE = 0, SPC = 1, DEL = 2, OK = 3, ESC = 4 }
-- where the keyboard keeps its cursor and case: CONFIG's by default, `kbdat` for a game
-- that carries the same keyboard (5 Card Stud: 801C 801D 8020)
local KX, KY, KC = 0x8013, 0x8014, 0x8017
-- CONFIG redraws the whole keyboard after a move and reads no input while it draws, so every
-- press waits for the picture to settle first.
local function settle(n)
    local last, same, t = vram_string(), 0, 0
    while same < n and t < 600 do
        frames(1); t = t + 1
        local v = vram_string()
        if v == last then same = same + 1 else same, last = 0, v end
    end
end
local function tap(key)
    settle(8)
    local f = field(key); f:set_value(1); frames(6); f:set_value(0); frames(14)
    settle(8)
end
local function kbd_goto(row, col)
    for _ = 1, 60 do
        local x, y = sp:read_u8(KX), sp:read_u8(KY)
        if y < row then tap("down") elseif y > row then tap("up")
        elseif x < col then tap("mode") elseif x > col then tap("time")
        else return end
    end
    fail("keyboard: never reached row %d column %d", row, col)
end
local function kbd_cell(name)
    kbd_goto(4, KCTL[name]); tap("push"); frames(10)
end
local function kbd_char(ch)
    local upper = ch:match("%u") ~= nil
    local look = upper and ch:lower() or ch
    for r, s in ipairs(KBD) do
        local c = s:find(look, 1, true)
        if c then
            local want_case = upper and 1 or 0
            if r <= 2 and look:match("%l") and sp:read_u8(KC) ~= want_case then
                kbd_cell("CASE")
            end
            kbd_goto(r - 1, c - 1); tap("push"); frames(10)
            return
        end
    end
    fail("keyboard: no key for %q", ch)
end

-- The card games' name keyboard (fujinet-battleship channelf/src/nament.inc, and the
-- siblings copied from it): three rows of thirteen, the caret starting on A, the stick
-- moving it, the plunger picking; "<" deletes and ">" is OK.
local GRID = { "ABCDEFGHIJKLM", "NOPQRSTUVWXYZ", "0123456789-<>" }
local function grid_type(text)
    local r, c = 0, 0
    local function go(tr, tc)
        while r < tr do tap("down"); r = r + 1 end
        while r > tr do tap("up"); r = r - 1 end
        while c < tc do tap("right"); c = c + 1 end
        while c > tc do tap("left"); c = c - 1 end
    end
    for ch in (text .. ">"):gmatch(".") do
        local found = false
        for i, row in ipairs(GRID) do
            local j = row:find(ch, 1, true)
            if j then go(i - 1, j - 1); tap("push"); found = true; break end
        end
        if not found then fail("grid: no key for %q", ch) end
    end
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
                frames(1); t = t + 1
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
                -- down a line; where the list will not scroll (a directory page's last
                -- line), the next page (button 2)
                local before = vram_string()
                field("down"):set_value(1); frames(6); field("down"):set_value(0); frames(20)
                if not there and vram_string() == before then
                    field("mode"):set_value(1); frames(6); field("mode"):set_value(0)
                    frames(20)
                end
                local last, same = vram_string(), 0
                while same < 30 do
                    frames(1)
                    local v = vram_string()
                    if v == last then same = same + 1 else same, last = 0, v end
                end
            end
            local ok = false
            for _, l in ipairs(screen_text()) do
                if l:sub(1, 1) == ">" and fold(l):find(w, 1, true) then ok = true end
            end
            if not ok then fail("pick %q: never reached", want) end
            say("pick %q", want)
        elseif cmd == "type" then
            local s = arg_text(rest)
            for ch in s:gmatch(".") do kbd_char(ch) end
            say("type %q", s)
        elseif cmd == "presswait" or cmd == "tryhold" then
            -- hold KEY until the picture changes (the game took it), up to MAX frames:
            -- a game reads input only between its polls, and a poll outlasts a tap.
            -- presswait fails if nothing changed; tryhold just lets go.
            local key, max = rest:match("^(%S+)%s*(%d*)$")
            max = tonumber(max) or 600
            local f, before, t = field(key), vram_string(), 0
            f:set_value(1)
            while vram_string() == before and t < max do frames(1); t = t + 1 end
            f:set_value(0); frames(14)
            if t >= max and cmd == "presswait" then
                fail("presswait %s: nothing changed in %d frames", key, max)
            end
            say("%s %s: %d frames", cmd, key, t)
        elseif cmd == "kbdat" then
            local a, b, c = rest:match("^(%x+)%s+(%x+)%s+(%x+)$")
            KX, KY, KC = tonumber(a, 16), tonumber(b, 16), tonumber(c, 16)
        elseif cmd == "sh" then
            -- a shell command inside the rig's namespaces (a server's debug route, say)
            local ok = os.execute(rest)
            say("sh %s -> %s", rest, tostring(ok))
        elseif cmd == "grid" then
            local t = arg_text(rest)
            grid_type(t)
            say("grid %q", t)
        elseif cmd == "key" then
            if not KCTL[rest] then fail("keyboard: no cell %s", rest) end
            kbd_cell(rest)
            say("key %s", rest)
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
        elseif cmd == "shot" then
            local f = io.open(OUT .. "/" .. rest .. ".vram", "wb")
            f:write(vram_string()); f:close()
            local t = io.open(OUT .. "/" .. rest .. ".txt", "w")
            t:write(table.concat(screen_text(), "\n") .. "\n"); t:close()
            say("shot %s", rest)
        elseif cmd == "text" then
            for _, l in ipairs(screen_text()) do say("  |%s", l) end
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
