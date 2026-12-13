-- Hino 500 FM 260 JD animated cab steering wheel (hands rotate 1.25 turns lock-to-lock)
local wheel = machine.part("cab_wheel")
local ang = 0

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.06)
    local want = machine.joint("steer_joint.yaw")
    ang = ang + (want - ang) * k
    wheel:turn(ang * 12.5)
end
