-- class 8-class dozer: the blade's and ripper's knocks, from what they touch (same script as the 8-ton's).
local voice, off = nil, false

function render(dt)
	if off then return end
	if voice == nil then
		local ok, v = pcall(machine.voice, "klonk")
		if not ok then off = true; print("klonk: " .. tostring(v)); return end
		voice = v
	end
	local ok, hits = pcall(machine.impacts)
	if not ok or type(hits) ~= "table" then off = true; print("impacts: " .. tostring(hits)); return end
	for _, h in hits do
		local speed = h.speed or 0
		if h.ground then
			if speed > 0.4 then voice:land(math.clamp((speed - 0.4) / 1.1, 0, 1)) end
		elseif speed > 0.7 then
			voice:hit(math.clamp((speed - 0.7) / 1.3, 0, 1))
		end
	end
end
