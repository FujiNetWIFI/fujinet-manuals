-- drive.lua -- the whole game, against the live server.
--
-- Types a name if the keyboard comes up, picks BS_TABLE (default AI1) off
-- the table list BY READING THE SCREEN, readies up, places five ships, and
-- fires until a result comes back -- snapshotting the moments that matter
-- and, after every compose, reading the board cells the client sent the
-- cartridge back out of the k36text share (k36.lua) and requiring each to be
-- the glyph the reply window's gamefields, your hulls and the cursor say it
-- should be. That last check is the one nothing else can make: a board can
-- look right in a screenshot and be one row off.
--
-- THE 2600 CLIENTS ARE TESTED IN STELLA (the Go 2600 desktop's core); MAME's
-- TIA mis-draws the 36-column kernel's first columns. This harness reads the
-- cartridge's text model, not the picture, so it is not affected, but it is
-- kept building rather than relied on.
--
-- Every wait is on the CLIENT'S OWN state -- the console's bank (k36.lua's
-- write tap) and the zero-page cells -- never on frame numbers. A network round trip takes as
-- long as the server takes. Inputs are edge-detected by the client, so every
-- press is released again with frames in between.
--
--   BS_TABLE=AI3 ./run.sh battleship drive       four seats
--   PLAY_FRAMES=3000                              how long to play
--   DRIVE_MODE=resetleave   once at the table: the RESET switch opens the
--                           menu, LEAVE sends /leave then /tables, the lobby
--                           comes back with a list on it
--   DRIVE_MODE=resettest    once at the table: soft_reset() the 6507 and
--                           prove the cartridge's sequence carried across
--   DRIVE_MODE=sounds       play, and log every cue that starts

local K36 = dofile((os.getenv("A2600_EMU") or ".") .. "/k36.lua")

local want = (os.getenv("BS_TABLE") or "AI1"):upper():gsub("[^%w]", "")
local PLAY_FRAMES = tonumber(os.getenv("PLAY_FRAMES") or "6000")
local MODE = os.getenv("DRIVE_MODE") or "play"

-- soft_reset RE-RUNS this script, so the reset test's state lives in _G and
-- the second run of the script does only the checking.
_G._rt = _G._rt or { phase = "before" }
if MODE == "resettest" and _G._rt.phase == "after" then
    local ACKSEQ, BANK = 0x1F00, 0x1F0E
    local t = _G._rt
    t.n = 0
    _G._drive2 = emu.add_machine_frame_notifier(function()
        t.n = t.n + 1
        local sp = manager.machine.devices[":maincpu"].spaces["program"]
        if t.n == 1500 then
            -- The client makes several transactions on the way back to the
            -- lobby (the appkey, then /tables), so the sequence has moved on
            -- by more than one. What must be true: it moved on FROM where
            -- the cartridge had it, not from 1, and the lobby came back with
            -- a list on it -- a RAM counter's first transaction would have
            -- collided with an answered sequence and timed out.
            local now, before = sp:readv_u8(ACKSEQ), t.before
            local advanced = ((now - before) % 255) >= 1 and ((now - before) % 255) < 40
            local bank, cnt = K36.bank(), sp:readv_u8(0xAB)
            print(string.format("RESET: ACKSEQ %02X after the reset (was %02X), bank %d, %d tables",
                                now, before, bank, cnt))
            manager.machine.video:snapshot()
            print((advanced and bank == 0 and cnt > 0)
                  and "PASS -- the sequence came from the cartridge, not from RAM, and the lobby is back"
                  or "FAIL -- the client did not derive its sequence from the cart")
        elseif t.n == 1520 then
            manager.machine:exit()
        end
    end)
    return
end

local ZP = { ENT = 0xA3, CLASS = 0xB6, STAT = 0xA5, ACT = 0xA7, PCNT = 0xA4,
             CNT = 0xAB, SEL = 0xAA, CURX = 0xAC, CURY = 0xAD, CLK = 0xB1,
             MYST = 0xA6, POLL = 0xA1, MODE = 0xB4, LIVE = 0xB3, SHIP = 0xAB,
             SHIPS = 0xB7,
             REQ = 0x8F, ERR = 0x9A, STEP = 0x9B, ERR2 = 0xBE }
local RPLY = 0x1B00
local BANKLOB, BANKGAM, BANKNET, BANKMNU, BANKNAM, BANKPLC, BANKCMP = 0, 1, 2, 3, 4, 5, 6
local BANKQD, BANKDUO = 7, 8

local sp
local n, phase, mark = 0, "boot", 0
local hold, held, gap = 0, nil, 0
local seq, seqi = nil, 1
local did, fails, checks = {}, 0, 0
local shots, results, readied = 0, 0, nil   -- readied: the frame it happened
local lastbank, lastreq = 0, nil
local snaps = 0
local lastclass, lastact, laststat = -1, -1, -1
local seenleave, seentables = false, false
local placing = false

sp = manager.machine.devices[":maincpu"].spaces["program"]
local function rd(a) return sp:readv_u8(a) end

local function read_row(row) return K36.text(row) end

-- This client's glyph codes (src/bsdefs.inc).
local GLSMALL, GLSCUR, GLPIP, GLBWAT, GLBCUR, GLBHULL, GLBHHIT =
      0x80, 0xA0, 0xB0, 0xB4, 0xB7, 0xBA, 0xC0
local SIZES = { 5, 4, 3, 3, 2 }
local SLOTMAP = { [0] = 2, 0, 1, 3 }            -- player -> slot, quadrants
local PLOFSL = { [0] = 1, 2, 0, 3 }             -- slot -> player
local SLROW = { [0] = 2, 2, 8, 8 }
local SLCOL = { [0] = 2, 22, 2, 22 }

-- The fleets: five pips a seat, which must say shipsLeft[5] of that seat's
-- record -- afloat or sunk -- in the glyph for the side of the pair each
-- pip is on. Quadrants: the names rows 1 and 7, from columns 11 and 31. Two
-- seats: rows 9 (theirs) and 11 (yours), from column 24.
local fleetchecks = 0
local function pips_ok(row, col, player)
    for ship = 0, 4 do
        local afloat = rd(RPLY + 49 + player * 115 + 110 + ship) ~= 0
        local want = GLPIP + 2 * ((col + ship) & 1) + (afloat and 0 or 1)
        local got = K36.code(row, col + ship)
        if got ~= want then
            print(string.format("FAIL: player %d pip %d at row %d: %02X, want %02X",
                                player, ship, row, got, want))
            return false
        end
    end
    return true
end
local function check_fleets()
    local pcnt, stat, mode = rd(ZP.PCNT), rd(ZP.STAT), rd(ZP.MODE)
    if stat < 10 then return end                -- no gamefields yet
    fleetchecks = fleetchecks + 1
    local good = true
    if mode == 1 then
        for slot = 0, 3 do
            local player = PLOFSL[slot]
            if player < pcnt then
                good = pips_ok(slot < 2 and 1 or 7, (slot & 1) == 0 and 11 or 31, player) and good
            end
        end
    else
        if pcnt > 1 then good = pips_ok(9, 24, 1) and good end
        good = pips_ok(11, 24, 0) and good
    end
    if not good then fails = fails + 1 end
end

local function snap(why)
    snaps = snaps + 1
    print(string.format("SNAP %d at frame %d: %s", snaps, n, why))
    manager.machine.video:snapshot()
end

local function press(name)
    local tag = name:match("^P1") and ":joyport1:joy:JOY" or ":SWB"
    manager.machine.ioport.ports[tag].fields[name]:set_value(1)
    hold, held = 6, { tag = tag, name = name }
end

local function release()
    if held then
        manager.machine.ioport.ports[held.tag].fields[held.name]:set_value(0)
        held = nil
        gap = 6
    end
end

-- Every board cell the client sent the cartridge against the reply window:
-- the gamefields, your hulls (and the winner's at game over, which v=2 sends
-- as myShips[5-9]) and the cursor, on a live enemy -- which on a small board
-- blinks, so there either picture is right.
local function hulls(base)
    local out = {}
    for ship = 0, 4 do
        local place = rd(RPLY + 39 + base + ship)
        if place < 200 then
            local down, pos = (place >= 100) and 1 or 0, place % 100
            for seg = 0, SIZES[ship + 1] - 1 do
                local part = (seg == 0) and 0 or ((seg == SIZES[ship + 1] - 1) and 2 or 1)
                out[pos + (down == 1 and 10 * seg or seg)] = { down, part }
            end
        end
    end
    return out
end
local function sstate(value, hull)
    if value == 1 then return 3 elseif value == 2 then return 1 elseif hull then return 2 end
    return 0
end
local function check_cells()
    local pcnt, mode, cls = rd(ZP.PCNT), rd(ZP.MODE), rd(ZP.CLASS)
    local act, live, curx, cury = rd(ZP.ACT), rd(ZP.LIVE), rd(ZP.CURX), rd(ZP.CURY)
    if cls < 2 then return end
    checks = checks + 1
    local own = hulls(0)
    local win = (cls == 3 and act > 0 and act < pcnt) and hulls(5) or {}
    local function hulls_of(player)
        if player == 0 then return own end
        if cls == 3 and player == act then return win end
        return {}
    end
    local bad = 0
    local function miss(what, got, want)
        bad = bad + 1
        if bad <= 4 then print(string.format("CELL MISMATCH %s: %02X, want %02X", what, got, want)) end
    end
    local small = {}
    if mode == 1 then
        for player = 0, pcnt - 1 do
            small[#small + 1] = { player, SLROW[SLOTMAP[player]], SLCOL[SLOTMAP[player]] }
        end
    else
        small[1] = { 0, 2, 24 }
    end
    for slotno, board in ipairs(small) do
        local player, row0, col0 = board[1], board[2], board[3]
        local field, hull = RPLY + 49 + player * 115 + 10, hulls_of(player)
        for grow = 0, 4 do
            for col = 0, 9 do
                local upper = sstate(rd(field + 20 * grow + col), hull[20 * grow + col])
                local lower = sstate(rd(field + 20 * grow + 10 + col), hull[20 * grow + 10 + col])
                local plain = GLSMALL + 16 * (col & 1) + 4 * upper + lower
                local got = K36.code(row0 + grow, col0 + col)
                local good = got == plain
                if not good and (live & (1 << player)) ~= 0 and curx == col and (cury >> 1) == grow then
                    local half = cury & 1
                    good = got == GLSCUR + 8 * (col & 1) + 4 * half + (half == 0 and lower or upper)
                end
                if not good then
                    miss(string.format("player %d small r%d x%d", player, grow, col), got, plain)
                end
            end
        end
    end
    if mode == 0 and pcnt > 1 then
        local field, hull = RPLY + 49 + 115 + 10, hulls_of(1)
        for row = 0, 9 do
            for col = 0, 9 do
                local value, cell = rd(field + 10 * row + col), 10 * row + col
                local idx = (value == 1) and 2 or ((value == 2) and 1 or 0)
                local want
                if (live & 2) ~= 0 and col == curx and row == cury then
                    want = GLBCUR + idx
                elseif hull[cell] and value ~= 2 then
                    want = ((value == 1) and GLBHHIT or GLBHULL) + 3 * hull[cell][1] + hull[cell][2]
                else
                    want = GLBWAT + idx
                end
                local got = K36.code(2 + row, 2 + 2 * col)
                if got ~= want then miss(string.format("big (%d,%d)", col, row), got, want) end
            end
        end
    end
    if bad > 0 then fails = fails + 1 end
end

local function board_text(p)
    local base = RPLY + 49 + p * 115 + 10
    local out = {}
    for y = 0, 9 do
        local s = ""
        for x = 0, 9 do
            local v = rd(base + y * 10 + x)
            s = s .. (v == 1 and "X" or v == 2 and "O" or ".")
        end
        out[#out + 1] = s
    end
    return table.concat(out, " ")
end

-- The cues, by the script offset SNDFIRE stores in SNDPTR: a step advance
-- never lands on another cue's first step, so these values are starts.
local CUES = { [1] = "move", [6] = "select", [15] = "place", [24] = "shot",
               [53] = "miss", [66] = "hit", [91] = "sunk", [120] = "turn",
               [133] = "tick", [138] = "error", [143] = "over", [156] = "join" }
local cues = {}
if MODE == "sounds" then
    _G._sndtap = sp:install_write_tap(0x9F, 0x9F, "snd", function(off, data, mask)
        local name = CUES[data]
        if name then
            cues[name] = (cues[name] or 0) + 1
            print(string.format("CUE %s at frame %d (class %d status %d active %d)",
                                name, n, rd(ZP.CLASS), rd(ZP.STAT), rd(ZP.ACT)))
        end
    end)
end

local function done(ok)
    if MODE == "sounds" then
        local out = {}
        for k, v in pairs(cues) do out[#out + 1] = k .. "=" .. v end
        table.sort(out)
        print("CUES: " .. table.concat(out, " "))
    end
    print(string.format("DID: %s", table.concat(did, "; ")))
    print(string.format("shots %d, results %d, cell checks %d, mismatching %d",
                        shots, results, checks, fails))
    print(string.format("fleet checks %d", fleetchecks))
    print(ok and "PASS" or "FAIL")
    phase, mark = "exit", n
end

_G._reqtap = sp:install_write_tap(ZP.REQ, ZP.REQ, "req", function(off, data, mask)
    if data ~= lastreq then
        print(string.format("REQ %d at frame %d (bank %d)", data, n, K36.bank()))
        lastreq = data
    end
    if data == 5 then seenleave = true end
    if data == 0 and seenleave then seentables = true end
end)

_G._drive = emu.add_machine_frame_notifier(function()
    n = n + 1
    if hold > 0 then
        hold = hold - 1
        if hold == 0 then release() end
        return
    end
    if gap > 0 then gap = gap - 1; return end

    local bank = K36.bank()
    -- a poll just came back: the composers ran; check their work
    if (lastbank == BANKCMP or lastbank == BANKQD or lastbank == BANKDUO)
       and bank == BANKGAM then
        check_cells()
    end
    lastbank = bank

    if phase == "boot" then
        if n < 120 then return end
        if bank == BANKNAM then
            -- The keyboard is CONFIG's: the cursor position IS the
            -- character, ASCII 32 + row*32 + col. Down a row is '@', right
            -- of it A B C; SELECT opens ACCEPT / CANCEL / CLEAR, and FIRE
            -- takes ACCEPT.
            seq, seqi = { "P1 Down", "P1 Right", "P1 Button 1", "P1 Right",
                          "P1 Button 1", "P1 Right", "P1 Button 1",
                          "Select Game", "P1 Button 1" }, 1
            phase = "typing"
            did[#did + 1] = "typed a name"
        elseif bank == BANKLOB and rd(ZP.ENT) == 1 then
            phase = "lobby"
            did[#did + 1] = "the appkey had a name"
        elseif n > 1800 then
            print("FAIL: never reached the keyboard or the lobby; bank " .. bank)
            done(false)
        end
    elseif phase == "typing" then
        if seqi <= #seq then
            press(seq[seqi]); seqi = seqi + 1
        else
            phase, mark = "tolobby", n
        end
    elseif phase == "tolobby" then
        if bank == BANKLOB and rd(ZP.ENT) == 1 then
            phase = "lobby"
        elseif n - mark > 3600 then
            print("FAIL: the lobby never came up; bank " .. bank)
            done(false)
        end
    elseif phase == "lobby" then
        local cnt = rd(ZP.CNT)
        if cnt == 0 then
            if n - mark > 600 then print("FAIL: no tables listed"); done(false) end
            return
        end
        local target
        for r = 0, cnt - 1 do
            local tname = read_row(2 + r):upper():gsub("[^%w]", "")
            print(string.format("  table %d: %q", r, read_row(2 + r)))
            if tname:sub(1, #want) == want then target = r end
        end
        snap("the table list")
        if not target then
            print("FAIL: no table matching " .. want)
            done(false)
            return
        end
        seq, seqi = {}, 1
        for i = 1, target do seq[#seq + 1] = "P1 Down" end
        seq[#seq + 1] = "P1 Button 1"
        phase = "joining"
        did[#did + 1] = "joined row " .. target
    elseif phase == "joining" then
        if seqi <= #seq then
            press(seq[seqi]); seqi = seqi + 1
        elseif bank == BANKGAM or bank == BANKPLC then
            phase, mark = "game", n
        elseif n - mark > 3600 then
            print("FAIL: the game never came up; bank " .. bank)
            done(false)
        end
    elseif phase == "game" then
        local class, act, stat = rd(ZP.CLASS), rd(ZP.ACT), rd(ZP.STAT)
        if class ~= lastclass or stat ~= laststat or act ~= lastact then
            print(string.format("STATE frame %d: bank %d class %d status %d active %d players %d mode %d my %d clk %d",
                  n, bank, class, stat, act, rd(ZP.PCNT), rd(ZP.MODE), rd(ZP.MYST), rd(ZP.CLK)))
            print("  status row: " .. read_row(0) .. " | " .. read_row(1) .. " | " .. read_row(2))
            if stat ~= laststat and stat >= 11 and stat <= 13 then
                results = results + 1
                snap("result " .. stat)
            end
            if class ~= lastclass and class == 2 then snap("play began") end
            lastclass, lastact, laststat = class, act, stat
        end
        if n - mark > PLAY_FRAMES then
            snap("time is up")
            print("your board:  " .. board_text(0))
            print("enemy board: " .. board_text(1))
            done(results > 0 and fails == 0)
            return
        end
        if bank == BANKPLC then
            -- The fleet arrives rolled and legal, so the driver accepts it:
            -- five presses and nothing else. Walking the cursor would be
            -- wrong now as well as slower -- a blind step lands on another
            -- hull and the client refuses it, with a tone, and waits.
            if not placing then
                -- The roll is one candidate a frame and reads no input until
                -- the last ship is down, so WAIT for it: SHIPS[4] is $FF
                -- until then, and a press before that is simply not seen.
                if rd(ZP.SHIPS + 4) == 0xFF then return end
                placing = true
                seq, seqi = { "P1 Button 1", "P1 Button 1", "P1 Button 1",
                              "P1 Button 1", "P1 Button 1" }, 1
                did[#did + 1] = "accepted the rolled fleet"
                snap("placing")
                local ships, cells = {}, {}
                for i = 0, 4 do
                    local v = rd(ZP.SHIPS + i)
                    ships[#ships + 1] = v
                    local pos, dir = v % 100, v // 100
                    for k = 0, ({5, 4, 3, 3, 2})[i + 1] - 1 do
                        local c = pos + k * (dir == 1 and 10 or 1)
                        if cells[c] then
                            print("FAIL: rolled fleet overlaps at cell " .. c)
                            fails = fails + 1
                        end
                        cells[c] = true
                    end
                end
                print("  rolled: " .. table.concat(ships, " "))
            end
            if seqi <= #seq then press(seq[seqi]); seqi = seqi + 1 end
            return
        end
        -- The fleets are composed after the status row, so check them on a
        -- settled frame rather than on the state edge.
        if bank == BANKGAM and class == 2 and rd(ZP.ENT) == 9 and n % 64 == 0 then
            check_fleets()
        end
        if bank ~= BANKGAM then return end
        if MODE == "resetleave" then
            -- the RESET switch: menu, LEAVE, /leave, /tables, the lobby
            phase, mark = "rl_menu", n
            press("Reset Game")
            did[#did + 1] = "pressed RESET at the table"
            return
        elseif MODE == "resettest" then
            _G._rt.before = rd(0x1F00)
            _G._rt.phase = "after"
            print(string.format("RESET: ACKSEQ %02X before the reset, bank %d", _G._rt.before, bank))
            manager.machine:soft_reset()
            return
        end
        if class == 0 and rd(ZP.STAT) == 0 then
            -- /ready TOGGLES, and the server resets a finished table back to
            -- the lobby under us, so one press is not a guarantee of being
            -- ready. Press again if the status has not become PSREADY after
            -- a couple of polls -- a single shot left the run sitting in the
            -- lobby until it timed out, which reads exactly like a hang.
            if rd(ZP.MYST) ~= 3 then
                if not readied or n - readied > 300 then
                    press("P1 Button 1"); readied = n
                    did[#did + 1] = "readied up"
                end
            else
                readied = readied or n
            end
        elseif class == 2 then
            if act == 0 and rd(ZP.MYST) == 0 and rd(ZP.POLL) > 4 and rd(ZP.CLK) > 2 then
                -- our turn: walk the cursor to the first cell nobody has
                -- fired at on the enemy board, then fire
                if not seq or seqi > #seq then
                    local base = RPLY + 49 + 1 * 115 + 10
                    local tx, ty
                    for c = 0, 99 do
                        if rd(base + c) == 0 then tx, ty = c % 10, c // 10; break end
                    end
                    if not tx then
                        print("every enemy cell is resolved")
                        done(results > 0 and fails == 0)
                        return
                    end
                    local cx, cy = rd(ZP.CURX), rd(ZP.CURY)
                    seq, seqi = {}, 1
                    for i = 1, math.abs(tx - cx) do seq[#seq + 1] = tx > cx and "P1 Right" or "P1 Left" end
                    for i = 1, math.abs(ty - cy) do seq[#seq + 1] = ty > cy and "P1 Down" or "P1 Up" end
                    seq[#seq + 1] = "P1 Button 1"
                    shots = shots + 1
                    print(string.format("SHOT %d at (%d,%d) frame %d", shots, tx, ty, n))
                end
                if seqi <= #seq then press(seq[seqi]); seqi = seqi + 1 end
            end
        elseif class == 3 then
            snap("game over")
            print("enemy board: " .. board_text(1))
            done(shots > 0 and fails == 0)
            return
        end
    elseif phase == "rl_menu" then
        if bank == BANKMNU then
            snap("the menu")
            did[#did + 1] = "the menu opened"
            seq, seqi = { "P1 Down", "P1 Down", "P1 Button 1" }, 1
            phase, mark = "rl_leave", n
        elseif n - mark > 300 then
            print("FAIL: RESET did not open the menu; bank " .. bank)
            done(false)
        end
    elseif phase == "rl_leave" then
        if seqi <= #seq then
            press(seq[seqi]); seqi = seqi + 1
        elseif bank == BANKLOB and rd(ZP.ENT) == 1 then
            local cnt = rd(ZP.CNT)
            snap("back in the lobby")
            did[#did + 1] = "the lobby came back with " .. cnt .. " tables"
            done(cnt > 0 and seenleave and seentables)
        elseif n - mark > 3600 then
            print("FAIL: the lobby never came back; bank " .. bank)
            done(false)
        end
    elseif phase == "exit" then
        if n - mark > 20 then manager.machine:exit() end
    end
end)
