
local told = {}
local function note(what, err)
    if not told[what] then
        told[what] = true
        print("CAT395 swing " .. what .. ": " .. tostring(err))
    end
end
local function levier(nom: string): number
	local hw = (heavyworks :: any)
	if hw ~= nil and hw.levier ~= nil then
		local ok, h, choisi = pcall(hw.levier, nom)
		if ok and choisi == true and type(h) == "number" then return h end
	end
	return machine.lever(nom)
end

local SWING_RAMP = 2.5         -- levier : 0 -> plein en 0,4 s
local SWING_STOP = 3.5         -- relache : plein -> 0 en 0,3 s
local LIMIT = 172.0
-- du haut (la tourelle) vers le bas (le chassis)
local NOMS = { "slew2", "slew5", "slew4", "slew3", "slew" }
local swing = 0.0
local rams: any = nil
local function tourelle(dt: number)
	if rams == nil then
		rams = {}
		for _, n in NOMS do
			local ok, r = pcall(machine.ram, n .. "_ram")
			if not ok then note("couronne " .. n, r) rams = false return end
			table.insert(rams, { ram = r, joint = n .. "_joint" })
		end
	end
	if not rams then return end
	local want = levier("slew")
	local slowing = math.abs(want) < math.abs(swing) or want * swing < 0
	local maxd = (if slowing then SWING_STOP else SWING_RAMP) * dt
	swing += math.clamp(want - swing, -maxd, maxd)
	-- la premiere charniere (en partant du haut) qui a encore de la place dans ce sens travaille
	local actif = 0
	if swing ~= 0 then
		for i, c in rams do
			local a = machine.joint(c.joint)
			if (swing > 0 and a < LIMIT) or (swing < 0 and a > -LIMIT) then actif = i break end
		end
	end
	for i, c in rams do
		if i == actif then
			local a = machine.joint(c.joint)
			local rem = if swing > 0 then 175 - a else 175 + a
			-- la derniere charniere ralentit avant la vraie butee
			local f = if i == #rams then math.clamp((rem - 1) / 15, 0, 1) else 1
			c.ram:ask(swing * f)
		else
			c.ram:ask(0)
		end
	end
end

-- CAT 395 four-bar linkage, angles in stick-local Z/Y plane.
local SZ,SY = 3.1369152069091797, 0.04744410514831543
local JZ,JY = 3.1369152069091797, 1.1412394046783447
local BZ,BY = 3.8145904541015625, 0.0
local KZ,KY = 4.054590454101563, 0.56
local L = math.sqrt((JZ-SZ)^2+(JY-SY)^2)
local M = math.sqrt((KZ-JZ)^2+(KY-JY)^2)
local rest = math.atan2(JY-SY,JZ-SZ)
local ram = nil
function step(dt)
    tourelle(dt)
    if ram == nil then ram = machine.ram("rocker_ram") end
    local a = -math.rad(machine.joint("bucket_joint"))
    local c,s = math.cos(a),math.sin(a)
    local dz,dy = KZ-BZ,KY-BY
    local z,y = BZ+dz*c-dy*s-SZ,BY+dz*s+dy*c-SY
    local d = math.sqrt(z*z+y*y)
    if d < 0.0001 then ram:ask(0) return end
    local m = (L*L-M*M+d*d)/(2*d)
    local h = math.sqrt(math.max(0,L*L-m*m))
    local jz,jy = (m*z-h*y)/d,(m*y+h*z)/d
    local target = -math.deg(math.atan2(jy,jz)-rest)
    target = (target+180)%360-180
    local e = target-machine.joint("rocker_joint")
    ram:ask(math.clamp(e/8,-1,1))
end
