-- Animation visuelle du Combrune. Les repères grip et pad sont enfants des pièces mobiles.
local direction = machine.part("cab_tiller")
local lame = machine.part("cab_blade_stick")
-- Garder les noms historiques du maillage et les appuis de Drive_Dozer.
local frein = machine.part("cab_pedal_decel")         -- gauche
local accelerateur = machine.part("cab_pedal_brake")  -- droite
local tours = machine.part("cab_needle_rev")
local vitesseMax = math.max(machine.top_speed(), .1)
local angles = {0, 0, 0, 0}
local cible = {0, 0, 0, 0}
local appuiGauche, appuiDroit, regime = 0, 0, 0

-- Respecter un éventuel changement d'axe dans les commandes du joueur.
local function orienter(commande, valeur)
    local axe, sens = machine.stick(commande)
    if axe then
        cible[axe] += valeur * sens
    end
end

local function reponse(dt, delai, fresh)
    return if fresh then 1 else 1 - math.exp(-dt / delai)
end

function cab(dt, fresh)
    local k = reponse(dt, tune.lever_s, fresh)
    local vg, vd = machine.track_speed()
    local gauche, droite = vg / vitesseMax, vd / vitesseMax
    local gaz, freinage = 0, 0
    for i = 1, 4 do
        cible[i] = 0
    end
    local pilote = machine.hands()
    if pilote then
        gauche, droite = pilote:travel()
        orienter("blade_lift", pilote:lever("blade_lift"))
        orienter("blade_tilt", pilote:lever("blade_tilt"))
        -- Au relâchement, le frein gauche accompagne aussi la retenue hydrostatique.
        -- Cette animation n'applique aucune force supplémentaire à la transmission.
        local vitesse = math.max(math.abs(vg), math.abs(vd))
        local consigne = vitesseMax * pilote:lever("range") * math.max(math.abs(gauche), math.abs(droite))
        local retenue = (vitesse - consigne) / (vitesseMax / 3)
        freinage = math.clamp(math.max(pilote:brake(), retenue), 0, 1)
        -- Même appui en marche arrière. Un pivot sur place n'est pas une accélération.
        gaz = math.clamp(math.abs(gauche + droite) / 2, 0, 1) * (1 - freinage)
    end
    orienter("throttle", (gauche + droite) / 2)
    orienter("steer", (gauche - droite) / 2)
    for i = 1, 4 do
        local voulu = tune.lever_deg * math.clamp(cible[i], -1, 1)
        angles[i] += k * (voulu - angles[i])
    end
    direction:turn(angles[1], angles[2])
    lame:turn(angles[3], angles[4])

    appuiGauche += k * (freinage - appuiGauche)
    appuiDroit += k * (gaz - appuiDroit)
    frein:turn(tune.pedal_deg * appuiGauche)
    accelerateur:turn(tune.pedal_deg * appuiDroit)

    regime += reponse(dt, tune.gauge_s, fresh) * (machine.rpm() - regime)
    tours:turn(tune.gauge_sweep_deg * math.clamp(regime / tune.rev_full, 0, 1))
end
