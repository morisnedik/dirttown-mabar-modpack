-- CAT 374F XMOR animated cab controls (native machine.stick polarity, pedals, RPM needle)
local stick_l = machine.part("cab_stick_l")
local stick_r = machine.part("cab_stick_r")
local trav_l  = machine.part("cab_travel_l")
local trav_r  = machine.part("cab_travel_r")
local rev     = machine.part("cab_needle_rev")
local angles = {0, 0, 0, 0}
local cible  = {0, 0, 0, 0}
local tl, tr, gauge = 0, 0, 0

local function orienter(cmd, val)
    local axe, sens = machine.stick(cmd)
    if axe then
        cible[axe] += val * sens
    end
end

local function ease(a, b, k) return a + (b - a) * k end

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.08)
    local kg = if fresh then 1 else 1 - math.exp(-dt / 0.15)
    for i = 1, 4 do cible[i] = 0 end
    local wtl, wtr = 0, 0
    local h = machine.hands()
    if h then
        orienter("reach", h:lever("reach"))
        orienter("slew",  h:lever("slew"))
        orienter("lift",  h:lever("lift"))
        orienter("tilt",  h:lever("tilt"))
        wtl = h:lever("track_l")
        wtr = h:lever("track_r")
    end
    for i = 1, 4 do
        local want = 16 * math.clamp(cible[i], -1, 1)
        angles[i] = ease(angles[i], want, k)
    end
    tl = ease(tl, wtl, k); tr = ease(tr, wtr, k)
    stick_l:turn(angles[1], angles[2])
    stick_r:turn(angles[3], angles[4])
    trav_l:turn(-tl * 14)
    trav_r:turn(-tr * 14)
    gauge = ease(gauge, math.clamp(machine.rpm() / 2200, 0, 1), kg)
    rev:turn(gauge * 270)
end
