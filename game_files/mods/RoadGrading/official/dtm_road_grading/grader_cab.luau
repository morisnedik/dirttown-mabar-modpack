-- Cat 140H motor grader, cab script: what is seen from the seat and nowhere else.
-- cab(dt, fresh) runs only on a game whose eye is in this grader's cab. The two banks of five levers follow their
-- controls where this game drives the grader (machine.hands()), and rest upright elsewhere; the saddle pin's lever
-- shows the pin itself. The console's cluster shows the articulation (left), the moldboard's slope against level ground
-- (middle: needle up at level, to the right for the right end up, opened out near level) and the ground speed (right);
-- the grade display's rev needle shows the engine. The steering wheel is the driver's, turned by the game.
--
-- Left bank, outer to inner: left lift, centershift, circle, ripper, saddle pin.
-- Right bank, inner to outer: articulation, tip, sideshift, float, right lift.
-- A lift lever is pulled back to raise, as on the real machine; a lever's turn is forward for a positive control.

local LEVERS = {
	machine.part("cab_lever_l1"), machine.part("cab_lever_l2"), machine.part("cab_lever_l3"),
	machine.part("cab_lever_l4"), machine.part("cab_lever_l5"),
	machine.part("cab_lever_r1"), machine.part("cab_lever_r2"), machine.part("cab_lever_r3"),
	machine.part("cab_lever_r4"), machine.part("cab_lever_r5"),
}
local rev = machine.part("cab_needle_rev")
local articNeedle = machine.part("cab_needle_artic")
local slopeNeedle = machine.part("cab_needle_slope")
local speedNeedle = machine.part("cab_needle_speed")
local moldboard = machine.body("moldboard")
local PIN_OUT = 0.145

-- Kept between ticks, made once here so cab allocates nothing a tick.
local want = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
local shown = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
local gauge, artic, slope, speed = 0, 0, 0, 0

local function ease(from, to, k)
	return from + (to - from) * k
end

function cab(dt, fresh)
	local k = if fresh then 1 else 1 - math.exp(-dt / tune.lever_s)
	local kg = if fresh then 1 else 1 - math.exp(-dt / tune.gauge_s)
	for i = 1, 10 do
		want[i] = 0
	end
	local hands = machine.hands()
	if hands then
		local both = hands:lever("lift_both")
		want[1] = -math.clamp(hands:lever("lift_left") + both, -1, 1)
		want[2] = hands:lever("center_shift")
		want[3] = hands:lever("circle_turn")
		want[4] = -hands:lever("ripper_lift")
		want[6] = hands:lever("frame")
		want[7] = hands:lever("pitch_blade")
		want[8] = hands:lever("blade_shift")
		want[9] = hands:lever("float")
		want[10] = -math.clamp(hands:lever("lift_right") + both, -1, 1)
	end
	want[5] = -math.clamp(machine.joint("pin") / PIN_OUT, 0, 1)
	local deg = tune.lever_deg
	for i = 1, 10 do
		shown[i] = ease(shown[i], want[i], k)
		LEVERS[i]:turn(shown[i] * deg)
	end
	gauge = ease(gauge, math.clamp(machine.rpm() / tune.rev_full, 0, 1), kg)
	rev:turn(gauge * tune.gauge_sweep_deg)
	artic = ease(artic, machine.joint("articulation"), kg)
	articNeedle:turn(-artic * tune.dial_sweep_deg)
	local r = moldboard:right()
	slope = ease(slope, math.deg(math.asin(math.clamp(r.y, -1, 1))), kg)
	slopeNeedle:turn(math.sign(slope) * math.sqrt(math.min(math.abs(slope), 90) / 90) * tune.slope_sweep_deg)
	speed = ease(speed, math.clamp(math.abs(machine.forward_speed()) * 3.6 / tune.speed_full_kmh, 0, 1), kg)
	speedNeedle:turn((speed - 0.5) * tune.speed_sweep_deg)
end
