-- Class 8 Crawler Dozer 2-axis animated cab controls (native machine.stick polarity + RPM needle)
local tiller = machine.part("cab_tiller")
local blade_lv = machine.part("cab_blade_lever")
local rev = machine.part("cab_needle_rev")
local angles = {0, 0, 0, 0}
local cible  = {0, 0, 0, 0}
local gauge  = 0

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
    local h = machine.hands()
    if h then
        orienter("throttle",   h:lever("throttle"))
        orienter("steer",      h:lever("steer"))
        orienter("blade_lift", h:lever("blade_lift"))
        orienter("blade_tilt", h:lever("blade_tilt"))
    end
    for i = 1, 4 do
        local want = 18 * math.clamp(cible[i], -1, 1)
        angles[i] = ease(angles[i], want, k)
    end
    tiller:turn(angles[1], angles[2])
    blade_lv:turn(angles[3], angles[4])
    gauge = ease(gauge, math.clamp(machine.rpm() / 2500, 0, 1), kg)
    rev:turn(gauge * 270)
end
