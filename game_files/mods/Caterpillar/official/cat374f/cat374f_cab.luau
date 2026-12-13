-- CAT 374F XMOR animated cab controls (2-axis joysticks, pedals, RPM needle)
local stick_l = machine.part("cab_stick_l")
local stick_r = machine.part("cab_stick_r")
local trav_l  = machine.part("cab_travel_l")
local trav_r  = machine.part("cab_travel_r")
local rev     = machine.part("cab_needle_rev")
local slx, sly, srx, sry, tl, tr, gauge = 0, 0, 0, 0, 0, 0, 0

local function ease(a, b, k) return a + (b - a) * k end

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.08)
    local kg = if fresh then 1 else 1 - math.exp(-dt / 0.15)
    local wlx, wly, wrx, wry, wtl, wtr = 0, 0, 0, 0, 0, 0
    local h = machine.hands()
    if h then
        wlx = h:lever("reach")
        wly = h:lever("slew")
        wrx = h:lever("lift")
        wry = h:lever("tilt")
        wtl = h:lever("track_l")
        wtr = h:lever("track_r")
    end
    slx = ease(slx, wlx, k); sly = ease(sly, wly, k)
    srx = ease(srx, wrx, k); sry = ease(sry, wry, k)
    tl  = ease(tl, wtl, k);  tr  = ease(tr, wtr, k)
    stick_l:turn(slx * 16, sly * 16)
    stick_r:turn(srx * 16, sry * 16)
    trav_l:turn(tl * 16)
    trav_r:turn(tr * 16)
    gauge = ease(gauge, math.clamp(machine.rpm() / 2200, 0, 1), kg)
    rev:turn(gauge * 270)
end
