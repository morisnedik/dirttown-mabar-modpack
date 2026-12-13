-- Animated excavator cab controls (hands follow joysticks, feet follow travel pedals, RPM needle live!)
local stick_l = machine.part("cab_stick_l")
local stick_r = machine.part("cab_stick_r")
local trav_l  = machine.part("cab_travel_l")
local trav_r  = machine.part("cab_travel_r")
local rev     = machine.part("cab_needle_rev")
local sl, sr, tl, tr, gauge = 0, 0, 0, 0, 0

local function ease(a, b, k) return a + (b - a) * k end

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.08)
    local kg = if fresh then 1 else 1 - math.exp(-dt / 0.15)
    local wl, wr, wtl, wtr = 0, 0, 0, 0
    local hands = machine.hands()
    if hands then
        wl  = math.clamp(hands:lever("reach") + 0.5 * hands:lever("slew"), -1, 1)
        wr  = math.clamp(-hands:lever("lift") + 0.5 * hands:lever("tilt"), -1, 1)
        wtl = math.clamp(hands:lever("track_l"), -1, 1)
        wtr = math.clamp(hands:lever("track_r"), -1, 1)
    end
    sl = ease(sl, wl, k); sr = ease(sr, wr, k)
    tl = ease(tl, wtl, k); tr = ease(tr, wtr, k)
    stick_l:turn(sl * 18)
    stick_r:turn(sr * 18)
    trav_l:turn(tl * 16)
    trav_r:turn(tr * 16)
    gauge = ease(gauge, math.clamp(machine.rpm() / 2200, 0, 1), kg)
    rev:turn(gauge * 270)
end
