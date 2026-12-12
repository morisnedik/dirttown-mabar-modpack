-- Cat 140H motor grader, render script: how hard the engine is heard to work, and the blade klonking on its pins.
-- Runs on every game that has the grader and reads only what every game has, so every game hears the same machine.

local engine = machine.voice("engine_voice")
local klonk = machine.voice("klonk")

local RAMS = {machine.ram("yaw_ram"), machine.ram("bank_ram"), machine.ram("lift_ram"),
	machine.ram("circle_ram"), machine.ram("tip_ram"), machine.ram("shift_ram")}
local WEIGHT = 17800 * 9.81
local RATE_FLOOR = 2.8647889757

local seen = {false, false, false, false, false, false}
local was = {0, 0, 0, 0, 0, 0}
local rates = {{0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}, {0, 0, 0, 0}}

local function share(x, from, hard)
	return math.clamp((x - from) / math.max(0.01, hard - from), 0, 1)
end

function render(dt)
	local held = machine.stream_held()
	local stop = 0
	for i, ram in RAMS do
		local r = rates[i]
		if held then
			r[1], r[2], r[3], r[4] = 0, 0, 0, 0
			seen[i] = false
			was[i] = 0
		else
			local at = ram:stroke()
			r[4], r[3], r[2] = r[3], r[2], r[1]
			r[1] = if seen[i] then (at - was[i]) / dt else 0
			was[i], seen[i] = at, true
			if math.abs(r[1]) < math.abs(r[4]) or r[1] * r[4] < 0 then
				stop = math.max(stop, math.abs(r[1] - r[4]) / math.max(RATE_FLOOR, ram:rate()))
			end
		end
	end
	if stop >= tune.klonk_from then
		klonk:hit(share(stop, tune.klonk_from, tune.klonk_hard))
	end
	for _, e in machine.impacts() do
		if e.kind == "landing" and e.speed >= tune.land_from and math.abs(machine.forward_speed()) <= 0.5 then
			klonk:land(share(e.speed, tune.land_from, tune.land_hard))
		end
	end
	engine:load(math.clamp(machine.drive_load() + machine.cut_force() / math.max(1, WEIGHT * tune.cut_grip), 0, 1))
end
