-- Retro Ray Gun : effets visuels et sonores, seulement chez les joueurs (pas sur un serveur).
--
-- - À chaque tir : un bref éclair de lumière verte autour du tireur (à la place de la flamme
--   orange des armes à poudre, retirée du script de l'arme).
-- - Quand un zombie tué par le rayon devient squelette : un crépitement et un éclair vert sur lui.
--   Chaque joueur joue son crépitement pour lui seul (0.5.1) : rien ne part sur le réseau.
--
-- Les lumières passent par getCell():addLamppost(), comme le mod Fletcher. Chaque ajout ou retrait
-- recalcule l'éclairage : on réutilise un éclair encore allumé tout près au lieu d'en ajouter un.

local RRG = RetroRayGun

local MAX_FLASHES = 6   -- éclairs allumés en même temps, au plus
local SHARE_DIST = 3    -- cases : un éclair aussi proche d'un éclair allumé le prolonge
local flashes = {}

local function addFlash(x, y, z, r, g, b, radius, ms)
    local fx, fy, fz = math.floor(x), math.floor(y), math.floor(z)
    local untilMs = getTimestampMs() + ms
    for _, f in ipairs(flashes) do
        if f.z == fz and math.abs(f.x - fx) <= SHARE_DIST and math.abs(f.y - fy) <= SHARE_DIST then
            if untilMs > f.untilMs then f.untilMs = untilMs end
            return
        end
    end
    if #flashes >= MAX_FLASHES then return end
    local ok, light = pcall(function()
        local l = IsoLightSource.new(fx, fy, fz, r, g, b, radius)
        getCell():addLamppost(l)
        return l
    end)
    if ok and light then
        table.insert(flashes, { light = light, x = fx, y = fy, z = fz, untilMs = untilMs })
    end
end

local function onTick()
    if #flashes == 0 then return end
    local t = getTimestampMs()
    for i = #flashes, 1, -1 do
        local f = flashes[i]
        if t >= f.untilMs then
            pcall(function() getCell():removeLamppost(f.light) end)
            table.remove(flashes, i)
        end
    end
end

-- Un tir (le jeu déclenche cet événement au moment où le coup part), d'une des deux armes à rayon.
local function onWeaponSwingHitPoint(character, weapon)
    if not RRG.isRayWeapon(weapon) then return end
    addFlash(character:getX(), character:getY(), character:getZ(), 0.25, 1.0, 0.35, 5, 140)
end

-- Appelé par RRG_Effect.lua quand un zombie tué par le rayon devient squelette (les deux armes à rayon).
-- Le crépitement est joué sur un émetteur libre du monde, à la place du zombie, avec playSoundImpl, qui ne part
-- pas sur le réseau (0.5.1). zombie:getEmitter():playSound l'envoyait aussi aux autres joueurs proches
-- (FMODSoundEmitter.playSound -> paquet PlaySound, relayé par PlaySoundPacket.processServer), qui jouent déjà
-- le leur : chacun reçoit la mort du zombie et passe ici. À deux, on l'entendait deux fois.
function RRG.onSkeletonized(zombie, disintegrated)
    if isServer() then return end
    local e = getWorld():getFreeEmitter(zombie:getX(), zombie:getY(), zombie:getZ())
    if e then e:playSoundImpl("RRG_Disintegrate", false, nil) end
    local ms = disintegrated and 380 or 220
    addFlash(zombie:getX(), zombie:getY(), zombie:getZ(), 0.3, 1.0, 0.4, 4, ms)
end

Events.OnTick.Add(onTick)
-- Le tir d'un AUTRE joueur (0.5.2). Chez les autres, le jeu ne déclenche pas OnWeaponSwingHitPoint, seulement
-- OnWeaponSwing (essai local du 05/12/2026) : jusqu'à la 0.5.1, seul le tireur voyait l'éclair. Un joueur qui ne vise
-- pas pousse au lieu de tirer : pas d'éclair. Le tireur lui-même garde l'éclair de onWeaponSwingHitPoint.
local function onWeaponSwing(character, weapon)
    if not instanceof(character, "IsoPlayer") or character:isLocalPlayer() then return end
    if not character:isAiming() or not RRG.isRayWeapon(weapon) then return end
    if character:isDoShove() then return end   -- 0.5.7 : on pousse aussi en visant (zombie trop près), sans tirer
    addFlash(character:getX(), character:getY(), character:getZ(), 0.25, 1.0, 0.35, 5, 140)
end

Events.OnWeaponSwingHitPoint.Add(onWeaponSwingHitPoint)
Events.OnWeaponSwing.Add(onWeaponSwing)
