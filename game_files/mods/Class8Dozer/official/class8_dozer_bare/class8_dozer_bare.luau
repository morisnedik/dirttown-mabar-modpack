--!strict
-- class 8-class dozer, step script: runs once a tick before the rams. A ram this script leaves alone follows its own lever.
--   Grade hold: while it is on, the lift (and the tilt, with tilt lock) chase the held grade instead of the hand.
--   Float: the lift ram's valve let go so the blade rides the ground; a blade floated in the air is lowered to it first.
--   Blade link: the blade keeps its angle to the hull as the push arms go up and down.
--   Ripper link: the shank keeps its angle as the beam goes down (two links, like the real one). The pitch lever (R / F)
--   moves that angle up to SHANK_MAX either side of upright and it stays where the lever leaves it (the rams' own travel).

local lift = machine.ram("lift_ram")
local tilt = machine.ram("tilt_ram")
local HAS_RIPPER = false   -- the build writes false here for the machine with no ripper (no ripper rams to ask for)
local shankRam = if HAS_RIPPER then machine.ram("ripper_pitch_ram") else nil
local level = machine.axis("blade_mount.level")
local hold = machine.grade("hold")

local LIFT_MIN = lift:range()
local cutLast = 0      -- what the blade cut last tick: the ground's answer comes a tick late
local shank = 0        -- the shank's angle to the hull that the ripper link holds, degrees (0 = upright)
local SHANK_MAX = 15   -- how far the pitch lever can set it either side of upright (build_dozer_mod.py, same number)
local SHANK_RATE = 15  -- degrees a second at a full lever

function step(dt: number)
	local cut = cutLast
	cutLast = machine.cut_force()
	local handLift = machine.lever("blade_lift")
	local handTilt = machine.lever("blade_tilt")

	-- raising the blade by hand switches float off
	local floatOn = machine.lever("float") > 0
	if floatOn and handLift > 0 then
		machine.release("float")
	end
	local floating = floatOn and handLift <= 0

	-- the hand takes over from the grade hold past a small lever movement, or when float goes on
	if math.abs(handLift) > tune.hold_release or (hold:locked() and math.abs(handTilt) > tune.hold_release) or floating then
		hold:let_go()
	end

	if floating then
		if cut <= 0 and machine.joint("lift") > LIFT_MIN + tune.float_at_stop_deg then
			lift:ask(-1)
		else
			lift:float()
		end
	elseif hold:engaged() then
		lift:ask(math.clamp(tune.hold_gain * hold:error(), -1, 1), 1)
		if hold:locked() then
			tilt:ask(math.clamp(tune.hold_gain * hold:cross_error(), -1, 1), 1)
		end
	end

	-- blade link: turn the blade back by what the arms turn this tick
	level:set(lift:command())

	-- ripper link
	if shankRam then
		local now = machine.joint("rip") + machine.joint("rip_pitch")
		local handShank = machine.lever("ripper_pitch")
		if math.abs(handShank) > 0.05 then
			shank = math.clamp(shank + handShank * SHANK_RATE * dt, -SHANK_MAX, SHANK_MAX)
		end
		shankRam:ask(math.clamp(tune.shank_gain * (shank - now), -1, 1), 1)
	end
end
