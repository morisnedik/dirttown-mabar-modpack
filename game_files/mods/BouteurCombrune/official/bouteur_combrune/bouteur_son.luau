--!strict
-- Bouteur Combrune, script sonore ([scripts] render du format 2 de Dirt Town 0.2.0).
-- render(dt) tourne à chaque tick sur toutes les parties qui voient l'engin, après la physique.
-- Il dit à la voix moteur synthétisée combien le diesel travaille : la traction des chenilles, plus
-- l'effort que la lame oppose au sol rapporté au poids de la caisse sur ses chenilles.

local moteur = machine.voice("engine_voice")
local POIDS = machine.body("hull"):mass() * 9.81

function render(dt: number)
	local coupe = machine.cut_force() / math.max(1, POIDS)
	moteur:load(math.clamp(machine.drive_load() + coupe, 0, 1))
end
