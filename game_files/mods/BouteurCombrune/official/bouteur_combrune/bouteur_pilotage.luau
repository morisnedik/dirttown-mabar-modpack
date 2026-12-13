--!strict
-- Bouteur Combrune, script de pilotage ([scripts] step du format 2 de Dirt Town 0.2.0).
-- step(dt) tourne à chaque tick sur la partie qui simule l'engin, avant les vérins et la physique.
-- Sans lui, la lame se commande à la main ; il ajoute la tenue de cote, le flottement et la
-- tringlerie qui garde l'angle de coupe quand les bras montent. Réglages : table [tune] de l'item.

local levage = machine.ram("lift_ram")
local devers = machine.ram("tilt_ram")
local niveau = machine.axis("blade_mount.level")
local cote = machine.grade("hold")

local BUTEE_BASSE = levage:range()
-- Effort de coupe lu au tick précédent : celui du tick courant n'est pas encore établi.
local coupePrecedente = 0

local function borne(x: number): number
	return math.clamp(x, -1, 1)
end

function step(dt: number)
	local coupe = coupePrecedente
	coupePrecedente = machine.cut_force()

	local mainLevage = machine.lever("blade_lift")
	local mainDevers = machine.lever("blade_tilt")

	-- Lever la lame à la main coupe le flottement.
	local flottement = machine.lever("float") > 0
	if flottement and mainLevage > 0 then
		machine.release("float")
		flottement = false
	end

	-- La main reprend la cote au-delà du seuil de relâche, ou quand le flottement s'enclenche.
	local seuil = tune.lacher
	if flottement or math.abs(mainLevage) > seuil or (cote:locked() and math.abs(mainDevers) > seuil) then
		cote:let_go()
	end

	if flottement then
		-- Une lame mise en flottement en l'air descend d'abord jusqu'au sol, puis repose de son poids.
		if coupe <= 0 and machine.joint("lift") > BUTEE_BASSE + tune.flottement_butee_deg then
			levage:ask(-1)
		else
			levage:float()
		end
	elseif cote:engaged() then
		levage:ask(borne(tune.gain_cote * cote:error()), 1)
		if cote:locked() then
			devers:ask(borne(tune.gain_cote * cote:cross_error()), 1)
		end
	end

	-- Tringlerie : la plaque garde son angle dans le repère de la caisse quand les bras montent.
	niveau:set(levage:command())
end
