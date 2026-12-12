-- Cat 140H motor grader, step script (mod format 2).
--
-- Each tick, on the game that simulates the grader:
--   the drawbar: the two lift levers and the centershift lever each own one cylinder's length, as on the real machine.
--   A length changes only by its own lever (both lift levers together on Both lifts); the drawbar's yaw, bank and lift
--   follow from all three and the saddle's turn (a damped Newton solve, steady through the ball's lock at a quarter
--   bank) and the gimbal's rams hold it there every tick, so nothing bleeds;
--   the saddle: the lift group turns about the front frame on its linkbar, locked by the saddle pin in one of seven
--   holes. Pin out (the machine stopped), the centershift lever turns the saddle and the drawbar rolls with it on its
--   locked lift cylinders; a second press seats the pin in the nearest hole. The saddle over is how the moldboard
--   reaches a vertical bank slope, as on the real machine;
--   the grade hold: with the game's hold engaged, its error drives the lift ram, and with the tilt locked its cross
--   error the bank ram, directly at their full rate; a hand on a lift lever, float or the saddle pin out lets it go;
--   the articulation's centring press;
--   float: the lift ram's valve in float, the moldboard riding the ground on its own weight; raising by hand ends it;
--   a clearance guard: a move that would carry the moldboard, the circle or the drawbar into a tyre, the frame, the
--   saddle, a lift cylinder or the cab is held, with a short message; the articulation is held the same way.
-- The circle, tip, sideshift and ripper rams follow their levers by their rows; the guard only holds them. With this
-- script stopped the grader still drives and works those four; the drawbar and saddle hold where they are.

local yawRam = machine.ram("yaw_ram")
local bankRam = machine.ram("bank_ram")
local liftRam = machine.ram("lift_ram")
local circleRam = machine.ram("circle_ram")
local tipRam = machine.ram("tip_ram")
local shiftRam = machine.ram("shift_ram")
local saddleRam = machine.ram("saddle_ram")
local pinRam = machine.ram("pin_ram")
local frameRam = machine.ram("frame_ram")
local hold = machine.grade("hold")

local sqrt, abs, cos, sin, rad = math.sqrt, math.abs, math.cos, math.sin, math.rad

-- Geometry, the item's frame at rest.
local BX, BY, BZ = 0.0, 0.9595, 3.251          -- the drawbar's ball
local CX, CZ = 0.0, 1.098                      -- the circle's pivot (across and along)
local TY, TZ = 0.197, 0.676                    -- the tip hinge
local AX, AZ = 0.0, -1.734                     -- the articulation
local SY = 1.69                                -- the saddle turns about z through (0, SY)
-- Cylinder pins: the lift barrels' trunnions on the saddle and the rods' pins on the drawbar; the centershift's barrel
-- pin on the drawbar and its rod's pin on the saddle's linkbar.
local LAX, LAY, LAZ = 0.7833, 1.99002, 1.24577
local LBX, LBY, LBZ = 0.6834, 1.01288, 1.05324
local CAX, CAY, CAZ = -0.7174, 1.00268, 0.86284
local CBX, CBY, CBZ = 0.35719, 1.3411, 0.92768
-- The cylinders' strokes, pin to pin, as drawn: a rod never longer than its barrel.
local LIFT_LO, LIFT_HI = 0.60, 1.70
local CS_LO, CS_HI = 0.80, 1.55
-- The linkbar's seven holes, the saddle's turn at each, degrees.
local HOLES = {-50, -33, -17, 0, 17, 33, 50}
local PIN_OUT = 0.145

local YAW_LO, YAW_HI = machine.joint_range("drawbar.yaw")
local BANK_LO, BANK_HI = machine.joint_range("drawbar.bank")
local LIFT_MIN, LIFT_MAX = machine.joint_range("drawbar.lift")
local CIRCLE_LO, CIRCLE_HI = machine.joint_range("circle")
local TIP_LO, TIP_HI = machine.joint_range("tip")
local SHIFT_LO, SHIFT_HI = machine.joint_range("shift")
local SADDLE_LO, SADDLE_HI = machine.joint_range("saddle")
local ARTIC_LO, ARTIC_HI = machine.joint_range("articulation")

local function clamp(v, lo, hi)
	if v < lo then return lo elseif v > hi then return hi end
	return v
end

local function dead(v)
	local a = abs(v)
	if a <= 0.08 then return 0 end
	return (v > 0 and 1 or -1) * (a - 0.08) / 0.92
end

------------------------------------------------------------------------------------------- the drawbar's rotation

-- The gimbal turns yaw about y, then bank about the turned z, then lift about the turned x: M = Ry * Rz * Rx.
local m11, m12, m13, m21, m22, m23, m31, m32, m33 = 1, 0, 0, 0, 1, 0, 0, 0, 1
local function drawbarTurn(yaw, bank, lift)
	local a, b, l = rad(yaw), rad(bank), rad(lift)
	local cy, sy = cos(a), sin(a)
	local cz, sz = cos(b), sin(b)
	local cx, sx = cos(l), sin(l)
	local r11, r12, r13 = cy * cz, -cy * sz, sy
	local r21, r22, r23 = sz, cz, 0
	local r31, r32, r33 = -sy * cz, sy * sz, cy
	m11, m12, m13 = r11, r12 * cx + r13 * sx, -r12 * sx + r13 * cx
	m21, m22, m23 = r21, r22 * cx + r23 * sx, -r22 * sx + r23 * cx
	m31, m32, m33 = r31, r32 * cx + r33 * sx, -r32 * sx + r33 * cx
end

-- The three cylinders' pin spans in a drawbar pose and saddle turn.
local function spans(yaw, bank, lift, psi)
	drawbarTurn(yaw, bank, lift)
	local cp, sp = cos(rad(psi)), sin(rad(psi))
	local ly = LAY - SY
	local lax, lay = cp * LAX - sp * ly, sp * LAX + cp * ly + SY
	local rax, ray = -cp * LAX - sp * ly, -sp * LAX + cp * ly + SY
	local x, y, z = LBX - BX, LBY - BY, LBZ - BZ
	local px, py, pz = m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ
	local l = sqrt((px - lax) ^ 2 + (py - lay) ^ 2 + (pz - LAZ) ^ 2)
	x = -LBX - BX
	px, py, pz = m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ
	local r = sqrt((px - rax) ^ 2 + (py - ray) ^ 2 + (pz - LAZ) ^ 2)
	local cyy = CBY - SY
	local cbx, cby = cp * CBX - sp * cyy, sp * CBX + cp * cyy + SY
	x, y, z = CAX - BX, CAY - BY, CAZ - BZ
	px, py, pz = m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ
	local c = sqrt((px - cbx) ^ 2 + (py - cby) ^ 2 + (pz - CBZ) ^ 2)
	return l, r, c
end

-- The drawbar angles that give spans tl, tr, tc: damped least squares (Levenberg-Marquardt) from yaw, bank, lift, so a
-- pose near the ball's lock, where two of its axes line up, still moves smoothly.
local function solve(yaw, bank, lift, psi, tl, tr, tc)
	local h = 0.05
	local lam = 2e-5
	for _ = 1, 6 do
		local g1, g2, g3 = spans(yaw, bank, lift, psi)
		local f1, f2, f3 = g1 - tl, g2 - tr, g3 - tc
		if abs(f1) + abs(f2) + abs(f3) < 0.0004 then break end
		local a1, a2, a3 = spans(yaw + h, bank, lift, psi)
		local b1, b2, b3 = spans(yaw, bank + h, lift, psi)
		local c1, c2, c3 = spans(yaw, bank, lift + h, psi)
		local j11, j21, j31 = (a1 - g1) / h, (a2 - g2) / h, (a3 - g3) / h
		local j12, j22, j32 = (b1 - g1) / h, (b2 - g2) / h, (b3 - g3) / h
		local j13, j23, j33 = (c1 - g1) / h, (c2 - g2) / h, (c3 - g3) / h
		local n11 = j11 * j11 + j21 * j21 + j31 * j31 + lam
		local n12 = j11 * j12 + j21 * j22 + j31 * j32
		local n13 = j11 * j13 + j21 * j23 + j31 * j33
		local n22 = j12 * j12 + j22 * j22 + j32 * j32 + lam
		local n23 = j12 * j13 + j22 * j23 + j32 * j33
		local n33 = j13 * j13 + j23 * j23 + j33 * j33 + lam
		local v1 = j11 * f1 + j21 * f2 + j31 * f3
		local v2 = j12 * f1 + j22 * f2 + j32 * f3
		local v3 = j13 * f1 + j23 * f2 + j33 * f3
		local k11 = n22 * n33 - n23 * n23
		local k12 = n13 * n23 - n12 * n33
		local k13 = n12 * n23 - n13 * n22
		local det = n11 * k11 + n12 * k12 + n13 * k13
		if abs(det) < 1e-18 then break end
		local k22 = n11 * n33 - n13 * n13
		local k23 = n12 * n13 - n11 * n23
		local k33 = n11 * n22 - n12 * n12
		local d1 = (k11 * v1 + k12 * v2 + k13 * v3) / det
		local d2 = (k12 * v1 + k22 * v2 + k23 * v3) / det
		local d3 = (k13 * v1 + k23 * v2 + k33 * v3) / det
		yaw = clamp(yaw - clamp(d1, -8, 8), YAW_LO, YAW_HI)
		bank = clamp(bank - clamp(d2, -8, 8), BANK_LO, BANK_HI)
		lift = clamp(lift - clamp(d3, -8, 8), LIFT_MIN, LIFT_MAX)
	end
	return yaw, bank, lift
end

------------------------------------------------------------------------------------------- the clearance guard

-- Points watched, at rest: the moldboard's two edges at seven stations, the circle's rim, the drawbar's wide end and
-- its middle; flat x, y, z.
local BLADE = {}
for _, x in ipairs({-1.83, -1.22, -0.61, 0.0, 0.61, 1.22, 1.83}) do
	table.insert(BLADE, x); table.insert(BLADE, 0.035); table.insert(BLADE, 0.99)
	table.insert(BLADE, x); table.insert(BLADE, 0.69); table.insert(BLADE, 0.86)
end
local RIM = {}
for k = 0, 7 do
	local a = rad(45 * k)
	table.insert(RIM, 0.76 * sin(a)); table.insert(RIM, 0.85); table.insert(RIM, CZ + 0.76 * cos(a))
end
local BAR = {0.8, 0.95, 1.40, -0.8, 0.95, 1.40, 0.0, 1.0, 2.2}
-- Boxes, flat {cx, cy, cz, hx, hy, hz}. In the front frame: the main beam, the nose, the front axle and its knuckles,
-- the frame under the cab.
local FRONT = {
	0, 1.615, 1.60, 0.16, 0.29, 1.50,
	0, 1.23, 4.00, 0.45, 0.73, 0.90,
	0, 0.80, 3.35, 0.82, 0.40, 0.33,
	0, 0.95, -1.10, 0.72, 0.55, 0.90,
}
-- The saddle's arms, in the saddle's own turned frame.
local SADDLE = {0, 1.68, 0.86, 0.86, 0.40, 0.25}
-- In the rear frame: the cab's front and steps, the frame under the cab, the engine bay, the two tandem cases.
local REAR = {
	0, 2.10, -0.12, 0.98, 0.90, 0.18,
	0, 1.90, -0.60, 0.72, 1.10, 0.30,
	0, 1.85, -1.35, 0.79, 1.25, 0.45,
	0.68, 0.62, -2.79, 0.19, 0.28, 1.13,
	-0.68, 0.62, -2.79, 0.19, 0.28, 1.13,
}
-- Tyres, flat {x, z}, about their hubs' height; the front ones swept wider for the steer.
local TYRE_Y, TYRE_R = 0.6, 0.70
local FRONT_TYRES = {1.08, 3.469, -1.08, 3.469}
local REAR_TYRES = {1.08, -1.9385, -1.08, -1.9385, 1.08, -3.4615, -1.08, -3.4615}

-- The pose the points are tested against, set by interference before its loop.
local gm, gcp, gsp, gca, gsa = 0.03, 1, 0, 1, 0
local c1ax, c1ay, c1bx, c1by, c1bz = 0, 0, 0, 0, 0
local c2ax, c2ay, c2bx, c2by, c2bz = 0, 0, 0, 0, 0

local function boxDepth(px, py, pz, b, i)
	local dx = b[i + 3] + gm - abs(px - b[i])
	if dx <= 0 then return 0 end
	local dy = b[i + 4] + gm - abs(py - b[i + 1])
	if dy <= 0 then return 0 end
	local dz = b[i + 5] + gm - abs(pz - b[i + 2])
	if dz <= 0 then return 0 end
	return math.min(dx, dy, dz)
end

-- The front axle's roll, sine of its angle, set each step: a front hub stands its x times this above the rest height.
local frontRoll = 0

local function tyreDepth(px, py, pz, t, i, halfWidth, roll)
	local dx = halfWidth + gm - abs(px - t[i])
	if dx <= 0 then return 0 end
	local dr = TYRE_R + gm - sqrt((py - TYRE_Y - t[i] * roll) ^ 2 + (pz - t[i + 1]) ^ 2)
	if dr <= 0 then return 0 end
	return math.min(dx, dr)
end

-- How far a point stands inside a lift cylinder's line, its radius 0.09.
local function rodDepth(px, py, pz, ax, ay, az, bx, by, bz)
	local ux, uy, uz = bx - ax, by - ay, bz - az
	local t = clamp(((px - ax) * ux + (py - ay) * uy + (pz - az) * uz) / (ux * ux + uy * uy + uz * uz), 0, 1)
	local d = sqrt((px - ax - t * ux) ^ 2 + (py - ay - t * uy) ^ 2 + (pz - az - t * uz) ^ 2)
	local e = 0.09 + gm - d
	return e > 0 and e or 0
end

-- The deepest a point of the front frame's stands in anything.
local function pointDepth(px, py, pz)
	local worst = 0
	for i = 1, #FRONT, 6 do
		local d = boxDepth(px, py, pz, FRONT, i)
		if d > worst then worst = d end
	end
	if pz > 0.2 and pz < 1.6 and py > 1.0 then
		local yy = py - SY
		local d = boxDepth(gcp * px + gsp * yy, -gsp * px + gcp * yy + SY, pz, SADDLE, 1)
		if d > worst then worst = d end
	end
	if pz > 2.4 then
		for i = 1, #FRONT_TYRES, 2 do
			local d = tyreDepth(px, py, pz, FRONT_TYRES, i, 0.30, frontRoll)
			if d > worst then worst = d end
		end
	end
	if pz > 0.6 and pz < 1.8 and py > 0.6 then
		local d = rodDepth(px, py, pz, c1ax, c1ay, LAZ, c1bx, c1by, c1bz)
		if d > worst then worst = d end
		d = rodDepth(px, py, pz, c2ax, c2ay, LAZ, c2bx, c2by, c2bz)
		if d > worst then worst = d end
	end
	if pz < 0.4 then
		-- into the rear frame: the turn back about the articulation's upright
		local rx, rz = px - AX, pz - AZ
		rx, rz = gca * rx - gsa * rz + AX, gsa * rx + gca * rz + AZ
		for i = 1, #REAR, 6 do
			local d = boxDepth(rx, py, rz, REAR, i)
			if d > worst then worst = d end
		end
		for i = 1, #REAR_TYRES, 2 do
			local d = tyreDepth(rx, py, rz, REAR_TYRES, i, 0.24, 0)
			if d > worst then worst = d end
		end
	end
	return worst
end

-- The deepest any watched point stands in anything, in a pose. `ra` turns the front frame's points into the rear
-- frame's, degrees about +y: the articulation's negative.
local function interference(yaw, bank, lift, circle, tip, shift, ra, psi)
	gm = tune.guard_margin
	gca, gsa = cos(rad(ra)), sin(rad(ra))
	gcp, gsp = cos(rad(psi)), sin(rad(psi))
	drawbarTurn(yaw, bank, lift)
	-- the lift cylinders' lines, from their saddle pins to their drawbar pins
	local ly = LAY - SY
	c1ax, c1ay = gcp * LAX - gsp * ly, gsp * LAX + gcp * ly + SY
	c2ax, c2ay = -gcp * LAX - gsp * ly, -gsp * LAX + gcp * ly + SY
	local x, y, z = LBX - BX, LBY - BY, LBZ - BZ
	c1bx, c1by, c1bz = m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ
	x = -LBX - BX
	c2bx, c2by, c2bz = m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ
	local cc, sc = cos(rad(circle)), sin(rad(circle))
	local ct, st = cos(rad(tip)), sin(rad(tip))
	local worst = 0
	for i = 1, #BLADE, 3 do
		-- sideshift, then the tip about x through its hinge, then the circle about y through its pivot
		x, y, z = BLADE[i] + shift, BLADE[i + 1] - TY, BLADE[i + 2] - TZ
		y, z = ct * y - st * z + TY, st * y + ct * z + TZ
		x, z = x - CX, z - CZ
		x, z = cc * x + sc * z + CX, -sc * x + cc * z + CZ
		x, y, z = x - BX, y - BY, z - BZ
		local d = pointDepth(m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ)
		if d > worst then worst = d end
	end
	for i = 1, #RIM, 3 do
		x, z = RIM[i] - CX, RIM[i + 2] - CZ
		x, y, z = cc * x + sc * z + CX - BX, RIM[i + 1] - BY, -sc * x + cc * z + CZ - BZ
		local d = pointDepth(m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ)
		if d > worst then worst = d end
	end
	for i = 1, #BAR, 3 do
		x, y, z = BAR[i] - BX, BAR[i + 1] - BY, BAR[i + 2] - BZ
		local d = pointDepth(m11 * x + m12 * y + m13 * z + BX, m21 * x + m22 * y + m23 * z + BY, m31 * x + m32 * y + m33 * z + BZ)
		if d > worst then worst = d end
	end
	return worst
end

------------------------------------------------------------------------------------------- state

local started = false
local heldL, heldR, heldC = 0, 0, 0
local pinTarget = -1
local seatHole = 0
local blockedAt = -10
local centering = false
local lastErr, lastCross = 0, 0
local wasHolding = false
local pinWasDown = false
local centreWasDown = false
local pinAt = -10

local function nearestHole(angle)
	local best = 1
	for i = 2, #HOLES do
		if abs(angle - HOLES[i]) < abs(angle - HOLES[best]) then best = i end
	end
	return best
end

-- A length moved by its lever: never wound more than `lead` past where its cylinder really stands, so a stalled ram
-- does not store up travel, and never pulled back toward it either. A length left outside its stroke (the saddle
-- turned under it) is only ever brought back toward the stroke.
local function wind(held, now, lever, sense, speed, dt, lo, hi)
	if lever == 0 then return held end
	local step = lever * sense * speed * dt
	local lead = tune.lead
	if (step > 0 and held - now >= lead) or (step < 0 and now - held >= lead) then return held end
	local v = held + step
	if step > 0 then return math.min(v, math.max(held, hi)) end
	return math.max(v, math.min(held, lo))
end

function step(dt)
	local yaw = machine.joint("drawbar.yaw")
	local bank = machine.joint("drawbar.bank")
	local lift = machine.joint("drawbar.lift")
	local circle = machine.joint("circle")
	local tip = machine.joint("tip")
	local shift = machine.joint("shift")
	local artic = machine.joint("articulation")
	local psi = machine.joint("saddle")
	frontRoll = math.sin(math.rad(machine.joint("front_oscillation")))
	local pin = machine.joint("pin")
	local nowL, nowR, nowC = spans(yaw, bank, lift, psi)
	if not started then
		heldL, heldR, heldC = nowL, nowR, nowC
		started = true
	end
	local now = machine.time()

	-- The articulation: its ram follows its lever by its row; the centring press brings it straight.
	-- The pin / centring axis: its plus end the saddle pin's button, its minus end the centring press.
	local pinAxis = machine.lever("pin_center")
	local centreDown = pinAxis < -0.5
	local frameLever = machine.lever("frame")
	local frameAsk = frameLever
	if centreDown and not centreWasDown then centering = true end
	centreWasDown = centreDown
	if frameLever ~= 0 then centering = false end
	if centering then
		if abs(artic) < 0.15 then
			centering = false
			frameAsk = 0
		else
			frameAsk = clamp(-artic / (frameRam:rate() * tune.artic_center_s), -1, 1)
		end
		frameRam:ask(frameAsk, 1)
	end

	-- The saddle pin's button. For a moment after its press the hold is let go and a float is dropped, so the blade
	-- stays where the pin leaves it.
	local pinDown = pinAxis > 0.5
	local pinPressed = pinDown and not pinWasDown
	pinWasDown = pinDown
	if pinDown then pinAt = now end
	local pinRecent = now - pinAt < 0.4

	local both = machine.lever("lift_both")
	local handL = clamp(machine.lever("lift_left") + both, -1, 1)
	local handR = clamp(machine.lever("lift_right") + both, -1, 1)
	local handC = dead(machine.lever("center_shift"))

	-- Float: a raise by hand drops the switch, as the game's dozer does; so does the pin's press.
	local latched = machine.lever("float") > 0
	if latched and (handL > 0.08 or handR > 0.08 or pinRecent) then
		machine.release("float")
	end
	local floating = latched and handL <= 0.08 and handR <= 0.08 and not pinRecent

	-- The saddle and its pin.
	local closest = nearestHole(psi)
	if pinTarget < 0 then
		pinTarget = pin > PIN_OUT / 2 and PIN_OUT or 0
	end
	if pinPressed then
		if pinTarget == 0 then
			if abs(machine.forward_speed()) < 0.42 then
				pinTarget = PIN_OUT
				seatHole = 0
				machine.toast("Saddle pin out: centershift turns the saddle")
			else
				machine.toast("Stop the grader to pull the saddle pin")
			end
		elseif abs(psi - HOLES[closest]) < 5 then
			seatHole = closest
		else
			machine.toast("Turn the saddle to a linkbar hole, then seat the pin")
		end
	end
	local pinOut = pin >= PIN_OUT - 0.014
	local saddleAsk = 0
	if seatHole > 0 and pinOut then
		local err = HOLES[seatHole] - psi
		if abs(err) < 0.25 then
			pinTarget = 0
			machine.toast("Saddle pinned in hole " .. seatHole .. " of 7")
			seatHole = 0
		else
			saddleAsk = clamp(err * 1.5, -1, 1)
		end
	elseif pinTarget > 0 and pinOut then
		-- the lever's right turns the saddle so the moldboard's right end rises
		saddleAsk = -handC
	end
	local pinErr = pinTarget - pin
	pinRam:ask(abs(pinErr) > 0.004 and clamp(pinErr * 10, -1, 1) or 0, 1)
	local seated = pinTarget == 0 and pin < 0.012

	-- The grade hold lets go to a hand on either lift lever, to float, to the pin's press and while the pin is out.
	if abs(handL) > tune.hold_release or abs(handR) > tune.hold_release or floating or pinRecent or not seated then
		hold:let_go()
	end
	local holding = hold:engaged()
	local left, right = dead(handL), dead(handR)
	local shiftLever = seated and handC or 0

	-- The drawbar's three rams.
	local yawAsk, bankAsk, liftAsk = 0, 0, 0
	local direct = false
	if floating then
		direct = true
	elseif holding then
		-- Grade control: the lift ram on the edge's error, the bank ram on the cross error, at full rate, with a little
		-- of each error's rate added so the servo leads the ground rather than trailing it.
		direct = true
		local err = hold:error()
		local derr = (err - (wasHolding and lastErr or err)) / dt
		lastErr = err
		liftAsk = clamp(tune.hold_gain * (err + tune.hold_damp_s * derr), -1, 1)
		if hold:locked() then
			local cross = hold:cross_error()
			local dcross = (cross - (wasHolding and lastCross or cross)) / dt
			lastCross = cross
			-- the edge's +x end rises with the bank; past a quarter turn of the circle it is the other end
			local sense = cos(rad(circle)) >= 0 and -1 or 1
			bankAsk = clamp(sense * tune.hold_cross_gain * (cross + tune.hold_damp_s * dcross), -1, 1)
		end
		if shiftLever ~= 0 then yawAsk = shiftLever end
	else
		-- With the pin out the centershift cylinder follows the drawbar, which rolls with the saddle on its locked
		-- lift cylinders.
		if not seated then heldC = nowC end
		-- A lift cylinder hangs from above: shortening it raises its side.
		heldL = wind(heldL, nowL, left, -1, tune.lift_speed, dt, LIFT_LO, LIFT_HI)
		heldR = wind(heldR, nowR, right, -1, tune.lift_speed, dt, LIFT_LO, LIFT_HI)
		local _, _, rightC = spans(yaw + 0.5, bank, lift, psi)
		heldC = wind(heldC, nowC, shiftLever, rightC > nowC and 1 or -1, tune.shift_speed, dt, CS_LO, CS_HI)
		local ty, tb, tl = solve(yaw, bank, lift, psi, heldL, heldR, heldC)
		local k = tune.track_s
		if abs(ty - yaw) > 0.01 then yawAsk = clamp((ty - yaw) / (yawRam:rate() * k), -1, 1) end
		if abs(tb - bank) > 0.01 then bankAsk = clamp((tb - bank) / (bankRam:rate() * k), -1, 1) end
		if abs(tl - lift) > 0.01 then liftAsk = clamp((tl - lift) / (liftRam:rate() * k), -1, 1) end
	end
	wasHolding = holding

	-- The guard: the moves asked, looked ahead, against where the points stand now.
	local look = tune.guard_look_s
	local circleAsk = machine.lever("circle_turn")
	local tipAsk = machine.lever("pitch_blade")
	local shiftAsk = machine.lever("blade_shift")
	local ra = -artic
	local moving = yawAsk ~= 0 or bankAsk ~= 0 or liftAsk ~= 0 or circleAsk ~= 0 or tipAsk ~= 0 or shiftAsk ~= 0
		or saddleAsk ~= 0 or frameAsk ~= 0
	if moving then
		local py = clamp(yaw + yawAsk * yawRam:rate() * look, YAW_LO, YAW_HI)
		local pb = clamp(bank + bankAsk * bankRam:rate() * look, BANK_LO, BANK_HI)
		local pl = clamp(lift + liftAsk * liftRam:rate() * look, LIFT_MIN, LIFT_MAX)
		local pc = clamp(circle + circleAsk * circleRam:rate() * look, CIRCLE_LO, CIRCLE_HI)
		local pt = clamp(tip + tipAsk * tipRam:rate() * look, TIP_LO, TIP_HI)
		local ps = clamp(shift + shiftAsk * shiftRam:rate() * look, SHIFT_LO, SHIFT_HI)
		local pp = clamp(psi + saddleAsk * saddleRam:rate() * look, SADDLE_LO, SADDLE_HI)
		local pa = -clamp(artic + frameAsk * frameRam:rate() * look, ARTIC_LO, ARTIC_HI)
		local here = interference(yaw, bank, lift, circle, tip, shift, ra, psi) + 0.0005
		if interference(py, pb, pl, pc, pt, ps, pa, pp) > here then
			local blocked = false
			if (yawAsk ~= 0 or bankAsk ~= 0 or liftAsk ~= 0 or saddleAsk ~= 0)
				and interference(py, pb, pl, circle, tip, shift, ra, pp) > here then
				yawAsk, bankAsk, liftAsk, saddleAsk = 0, 0, 0, 0
				-- the cylinders stop where they stand
				heldL, heldR, heldC = nowL, nowR, nowC
				blocked = true
			end
			if circleAsk ~= 0 and interference(yaw, bank, lift, pc, tip, shift, ra, psi) > here then
				circleRam:ask(0)
				blocked = true
			end
			if tipAsk ~= 0 and interference(yaw, bank, lift, circle, pt, shift, ra, psi) > here then
				tipRam:ask(0)
				blocked = true
			end
			if shiftAsk ~= 0 and interference(yaw, bank, lift, circle, tip, ps, ra, psi) > here then
				shiftRam:ask(0)
				blocked = true
			end
			if frameAsk ~= 0 and interference(yaw, bank, lift, circle, tip, shift, pa, psi) > here then
				frameRam:ask(0)
				centering = false
				blocked = true
			end
			if blocked and now - blockedAt > 4 then
				blockedAt = now
				machine.toast("Held: the blade would hit the machine")
			end
		end
	end

	saddleRam:ask(saddleAsk, 1)
	if floating then
		yawRam:ask(0)
		bankRam:ask(0)
		liftRam:float()
	else
		yawRam:ask(yawAsk, 1)
		bankRam:ask(bankAsk, 1)
		liftRam:ask(liftAsk, 1)
	end
	-- Under float or the grade hold the rams, not the levers, set the pose: the cylinders take up whatever it is.
	if direct then
		heldL, heldR, heldC = nowL, nowR, nowC
	end
end
