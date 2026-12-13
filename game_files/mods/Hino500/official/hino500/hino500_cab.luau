-- Hino 500 FM 260 JD animated cab steering wheel (smooth +-55 deg lock-to-lock, no arm twist)
local wheel = machine.part("cab_wheel")
local ang = 0

function cab(dt, fresh)
    local k = if fresh then 1 else 1 - math.exp(-dt / 0.06)
    local want = machine.joint("steer_joint.yaw")
    ang = ang + (want - ang) * k
    wheel:turn(math.clamp(ang * 2.2, -55, 55))
end
