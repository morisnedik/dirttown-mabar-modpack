-- Class 8 Crawler Dozer 2-axis animated cab controls (hands follow tiller & blade joystick live!)
local tiller = machine.part("cab_tiller")
local blade_lv = machine.part("cab_blade_lever")
local rev = machine.part("cab_needle_rev")
local s_thr, s_str, s_lift, s_tilt, gauge = 0, 0, 0, 0, 0

local function ease(a, b, k) return a + (b - a) * k end

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.08)
    local kg = if fresh then 1 else 1 - math.exp(-dt / 0.15)
    local w_thr, w_str, w_lift, w_tilt = 0, 0, 0, 0
    local h = machine.hands()
    if h then
        w_thr  = h:lever("throttle")
        w_str  = h:lever("steer")
        w_lift = -h:lever("blade_lift")
        w_tilt = h:lever("blade_tilt")
    end
    s_thr  = ease(s_thr,  w_thr,  k)
    s_str  = ease(s_str,  w_str,  k)
    s_lift = ease(s_lift, w_lift, k)
    s_tilt = ease(s_tilt, w_tilt, k)
    tiller:turn(s_thr * 18, s_str * 16)
    blade_lv:turn(s_lift * 18, s_tilt * 16)
    gauge = ease(gauge, math.clamp(machine.rpm() / 2500, 0, 1), kg)
    rev:turn(gauge * 270)
end
