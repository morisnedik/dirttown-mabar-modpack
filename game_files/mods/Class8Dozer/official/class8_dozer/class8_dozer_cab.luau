-- Class 8 Crawler Dozer animated cab controls (hands follow tiller & blade joystick live!)
local tiller = machine.part("cab_tiller")
local blade_lv = machine.part("cab_blade_lever")
local rev = machine.part("cab_needle_rev")
local s_tiller, s_blade, gauge = 0, 0, 0

local function ease(a, b, k) return a + (b - a) * k end

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.08)
    local kg = if fresh then 1 else 1 - math.exp(-dt / 0.15)
    local wt, wb = 0, 0
    local hands = machine.hands()
    if hands then
        wt = math.clamp(hands:lever("throttle") + 0.5 * hands:lever("steer"), -1, 1)
        wb = math.clamp(-hands:lever("blade_lift") + 0.5 * hands:lever("blade_tilt"), -1, 1)
    end
    s_tiller = ease(s_tiller, wt, k)
    s_blade = ease(s_blade, wb, k)
    tiller:turn(s_tiller * 18)
    blade_lv:turn(s_blade * 18)
    gauge = ease(gauge, math.clamp(machine.rpm() / 2500, 0, 1), kg)
    rev:turn(gauge * 270)
end
