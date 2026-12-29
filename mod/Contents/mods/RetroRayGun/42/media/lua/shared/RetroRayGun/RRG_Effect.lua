-- Retro Ray Gun : l'effet du rayon et les réglages de la partie.
--
-- 1. Un zombie TUÉ par le rayon devient un squelette (son cadavre reste squelette).
-- 2. Option « Un tir tue un zombie » (activée par défaut) : un tir qui porte tue le zombie, quelle
--    que soit sa santé et l'endroit touché. La désintégration (option de partie, 10 % par défaut)
--    n'est alors plus qu'un effet visuel : le zombie tombe avec l'éclair et le son de désintégration.
-- 3. Option désactivée : comme avant la 0.2.8, chaque tir qui fait des dégâts a une petite chance de
--    désintégrer le zombie d'un coup. Un tir dont le jeu ignore les dégâts ne désintègre rien.
-- 4. Seulement un TIR (0.5.2) : un coup de crosse, un coup de pistolet ou un coup de pied donné
--    l'arme à rayon en main n'est pas un tir. Il compte comme une autre arme : dégâts du jeu, pas de
--    squelette, pas de désintégration (preuve dans le code du jeu : voir « Un tir tue un zombie »).
--
-- Pourquoi jamais de squelette vivant : quand un joueur vise avec une arme à feu, le moteur suit
-- les os du zombie visé (35 os). Le modèle squelette du jeu en a 45 : viser un squelette vivant fait
-- lire le moteur hors de son tableau et planter le jeu. Le jeu lui-même ne crée des squelettes
-- qu'au moment de la mort. Un zombie mort n'est plus jamais visé, donc plus de plantage.
--
-- Ce fichier est dans shared/ : en multijoueur, l'événement de coup arrive chez le tireur et sur le
-- serveur, qui décide de la mort. Le cadavre garde l'état squelette (le jeu le sauvegarde).
--
-- Chez les AUTRES joueurs (0.5.2) : la mort envoyée par le serveur (DeadZombiePacket, priorité
-- « immédiate ») arrive AVANT le coup relayé, qui sort alors sur isDead() : ils voyaient un cadavre
-- normal (essai local du 05/12/2026). Le paquet de mort donne le tueur (Kill appelle setAttackedBy
-- avant OnZombieDead) : un zombie tué par un autre joueur qui tient une arme à rayon devient squelette
-- chez eux aussi. Le cadavre ne peut plus être changé après coup : IsoDeadBody n'a pas de setSkeleton,
-- et l'IsoObjectChange BECOME_SKELETON du jeu viderait son inventaire chez les joueurs seulement
-- (IsoDeadBody.loadChange). Cas rare laissé : un zombie achevé d'un coup de pied par un joueur qui a
-- une arme à rayon en main sera squelette chez les autres, normal chez lui et au serveur. Le paquet de
-- mort ne dit pas le genre de coup, et isDoShove() du tueur chez les autres vient d'un autre paquet,
-- envoyé à part (NetworkPlayerVariables) : pas sûr au moment de la mort, il pourrait gâcher le
-- squelette d'un vrai tir.
--
-- Deux armes tirent ce rayon (0.5.0) : le pistolet à rayons et le pistolet de 1954, son « petit frère »
-- (même rayon, corps de jouet : voir RRG_Items.txt). Elles sont reconnues par leur nom complet.

RetroRayGun = RetroRayGun or {}
local RRG = RetroRayGun

-- Millisecondes pendant lesquelles un tir marque le zombie (RRG_rayHit) : la mort qu'il provoque arrive dans
-- l'image qui suit, chez le serveur comme dans le jeu du tireur. Passé ce délai la marque est périmée : un
-- zombie qui meurt ensuite d'autre chose (incendie, voiture, un autre zombie) ne devient pas un squelette.
RRG.RAY_HIT_MS = 4000

RRG.WEAPON = "RetroRayGun.RayGun"
RRG.PISTOL_1954 = "RetroRayGun.RayPistol1954"
RRG.RAY_WEAPONS = { [RRG.WEAPON] = true, [RRG.PISTOL_1954] = true }

-- Vrai pour un objet qui tire le rayon (n'importe quel objet du jeu, ou nil).
function RRG.isRayWeapon(item)
    return item ~= nil and RRG.RAY_WEAPONS[item:getFullType()] == true
end

-- Lignes de test dans ~/Zomboid/console.txt, seulement quand le jeu est lancé avec -debug.
local function debugLog(msg)
    if getDebug() then
        print("[RetroRayGun] " .. msg .. " (isClient=" .. tostring(isClient()) .. " isServer=" .. tostring(isServer()) .. ")")
    end
end

-- Lit une option de partie (page « Retro Ray Gun »), avec une valeur par défaut.
function RRG.sandbox(name, default)
    local vars = SandboxVars and SandboxVars.RetroRayGun
    if vars and vars[name] ~= nil then return vars[name] end
    return default
end

-- Tirage sur 100 pour l'effet visuel de la désintégration (« Un tir tue un zombie »). En solo :
-- vraiment au hasard. En multijoueur, chaque côté doit tomber sur le même résultat : on le calcule à
-- partir du seul identifiant réseau du zombie, le même partout. Jusqu'à la 0.5.1, les dégâts du coup
-- entraient dans le calcul ; ils ne sont pas les mêmes chez le tireur et au serveur (1,29 contre 3,47
-- pour un même tir, essai local du 05/12/2026 avec le Rayon de Knox Visitor, même calcul).
local function rollPercent(zombie)
    if not isClient() and not isServer() then
        return ZombRand(100)
    end
    local id = zombie:getOnlineID() or 0
    local h = (id * 7919 + 104729) % 2147483647
    h = (h * 48271) % 2147483647
    return h % 100
end

-- Option « Un tir tue un zombie » (activée par défaut ; une ancienne partie, qui ne connaît pas
-- l'option, prend aussi la valeur par défaut).
function RRG.oneHitKill()
    return RRG.sandbox("OneHitKill", true) == true
end

---------------------------------------------------------------------------------------------------
-- Un tir tue un zombie.
--
-- Augmenter les dégâts de l'arme ne suffirait pas : un zombie a jusqu'à 3,8 de santé
-- (IsoZombie.resetForReuse : « Résistants » 3,5 + jusqu'à 0,3), et le jeu multiplie les dégâts de toute
-- arme à feu par 0,05 dans un bras ou une jambe (CombatManager.applyRangeHitLocationDamage), puis
-- les réduit encore (IsoGameCharacter.processHitDamage, CombatManager.applyGlobalDamageReductionMultipliers).
--
-- À la place, au moment du coup (l'événement arrive AVANT que le jeu retire les dégâts :
-- IsoGameCharacter.Hit), on descend la santé du zombie à presque rien. Les dégâts du jeu, même
-- minuscules, la font passer à zéro, et c'est le jeu lui-même qui tue le zombie, par son chemin
-- normal (IsoGameCharacter.hitConsequences) : zombie compté dans les tués du tireur, OnZombieDead
-- (donc le squelette), et en multijoueur la mort décidée par le serveur puis envoyée aux joueurs.
-- Le mod n'appelle jamais Kill lui-même pour ça : pas de risque de double mort.
--
-- Si le jeu ignore les dégâts du tir (option du jeu « Chances d'infliger des dégâts » : un tir qui
-- rate son jet de précision touche à l'écran sans dégâts ; zombie invulnérable…), la santé n'a pas
-- bougé au tick suivant : on lui rend sa santé d'avant.
--
-- Fait de tous les côtés : en multijoueur l'événement arrive chez le tireur et sur le serveur (chez les
-- autres joueurs, le coup relayé arrive après la mort : voir l'en-tête, 0.5.2). Le serveur applique
-- les dégâts et tue ; chez un joueur, le jeu ignore les
-- dégâts d'un zombie qu'il ne contrôle pas (IsoZombie.hitConsequences) et rend la santé au tick
-- suivant, ce qui ne gêne pas : la mort envoyée par le serveur tue le zombie quelle que soit sa santé
-- (DeadCharacterPacket.processClient → IsoGameCharacter.dieNetwork → Kill).
--
-- Seulement un TIR (0.5.2) : un coup donné l'arme à rayon en main sans tirer (coup de crosse, coup de
-- pistolet, coup de pied au sol) arrive aussi dans OnWeaponHitCharacter avec l'arme à rayon. Par
-- prudence, le mod ne le compte jamais comme un tir ; option désactivée, un coup de pied qui fait des
-- dégâts ne lance plus le tirage de désintégration. (L'essai local du 05/12/2026 qui semblait montrer
-- un coup de crosse mortel comptait en fait de vrais tirs.) Le jeu lui-même distingue ces
-- coups par isDoShove() de l'attaquant (IsoLivingCharacter, exposé à Lua ; le Lua du jeu s'en sert
-- pour choisir entre tir et poussée avec une arme à feu : ISReloadWeaponAction.attackHook) :
--   - IsoGameCharacter.Hit, juste avant de déclencher OnWeaponHitCharacter : attaquant IsoPlayer avec
--     isDoShove() et qui ne vise pas le sol = coup sans dégâts (ignoreDamage) ;
--   - chez le tireur, CombatManager.attackCollisionCheck met setDoShove(true) dès que l'animation de
--     poussée joue (drapeau ShoveAnim des animations shoveAim, coup de pistolet compris), avant les
--     coups ; l'animation du tir (AnimSets player/ranged) exige bDoShove faux (bDoShove = isDoShove :
--     IsoLivingCharacter.registerVariableCallbacks) ;
--   - sur le serveur, qui décide de la mort, le paquet de coup transmet l'état :
--     fields.hit.Player.set lit isDoShove() (bit 2 de playerFlags, envoyé par write, relu par parse)
--     et Player.process le remet sur le joueur distant (setDoShove) dans PlayerHit.preProcess, avant
--     processHits → Hit.process → IsoGameCharacter.Hit.
-- Un tel coup est donc traité comme une autre arme : santé jamais touchée, marque d'un tir précédent
-- effacée, pas de tirage de désintégration (option désactivée comprise). isAiming() ne convient pas :
-- on peut pousser en visant (zombie trop près, CombatManager.calculateAttackVars).
RRG.KILL_HEALTH = 0.0001

-- Zombies tués envoyés au tueur (0.5.4). Quand le jeu du tireur n'applique pas lui-même le tir mortel, c'est le
-- serveur qui tue et compte le zombie dans les tués du joueur ; le jeu du joueur ne compte que les zombies qu'il tue lui-même et ne reçoit le compte du serveur
-- qu'à la connexion (ConnectedPacket) : sans cet envoi, l'écran du personnage (« Zombies tués ») oubliait ces zombies
-- jusqu'à la reconnexion (banc de pz-modkit du 09/12/2026, même mécanisme vérifié avec le Ray Saber : 3 sur le
-- serveur, 1 chez le joueur). Serveur seulement : en solo, le jeu compte lui-même. Chez le joueur
-- (client/RetroRayGun/RRG_KillsClient.lua), jamais en baisse.
RRG.CMD_KILLS = "kills"

-- 0.5.7 : le joueur de ce jeu qui a cet identifiant réseau, sinon le premier. Le serveur répond à une connexion, qui
-- peut avoir plusieurs joueurs (écran partagé) : les zombies tués par le deuxième étaient comptés au premier.
function RRG.localPlayer(onlineID)
    for i = 0, getNumActivePlayers() - 1 do
        local p = getSpecificPlayer(i)
        if p ~= nil and onlineID ~= nil and p:getOnlineID() == onlineID then return p end
    end
    return getSpecificPlayer(0)
end

function RRG.sendKills(character)
    if not isServer() or character == nil or not instanceof(character, "IsoPlayer") then return end
    sendServerCommand(character, "RetroRayGun", RRG.CMD_KILLS, { n = character:getZombieKills(),
                                                                       onlineID = character:getOnlineID() })
end

function RRG.receiveKills(player, args)
    local n = type(args) == "table" and tonumber(args.n) or nil
    if player == nil or n == nil or n <= player:getZombieKills() then return false end
    player:setZombieKills(n)
    return true
end

-- 0.5.8 : « Défense maximum des armures de zombies » (option du jeu, 85 d'origine) à 100 : un gilet pare-balles arrête tout
-- (dégâts à 0), la santé descendue à presque rien ne passait jamais à zéro, et le mod la rendait : le zombie ne mourait pas,
-- même en vingt coups. Un coup que le jeu ignore pour une autre raison garde ses dégâts : on ne tue pas à sa place.
function RRG.armorStops(attacker, damage)
    if (tonumber(damage) or 1) > 0 then return false end
    if instanceof(attacker, "IsoPlayer") and attacker:isDoShove() then return false end   -- poussée : jamais de dégâts
    local lore = SandboxVars and SandboxVars.ZombieLore
    return lore ~= nil and (tonumber(lore.ZombiesMaxDefense) or 85) >= 100
end

-- 0.5.10 : sur un serveur, le zombie est d'abord retiré au joueur dont le jeu le fait bouger. Sinon ce jeu, qui ne sait rien de cette
-- mort, renvoie aussitôt l'état d'avant, et le zombie revit pour tous un dixième de seconde plus tard (vu en jeu le 29/12/2026).
function RRG.killZombie(zombie, weapon, attacker)
    if isServer() then
        zombie:setOwner(nil)
        zombie:setOwnerPlayer(nil)
    end
    zombie:Kill(weapon, attacker)
end

-- Là où le jeu décide (solo, serveur) : le jeu transmet ensuite la mort aux joueurs.
function RRG.killArmored(zombie, hit)
    if instanceof(hit.attacker, "IsoPlayer") then hit.attacker:setZombieKills(hit.attacker:getZombieKills() + 1) end
    RRG.killZombie(zombie, hit.weapon, hit.attacker)
    RRG.sendKills(hit.attacker)
end

-- Zombies dont la santé a été descendue : zombie → santé d'avant le tir. Pas de next() en Kahlua :
-- on tient le compte nous-mêmes.
local doomed = {}
local doomedCount = 0

local function doom(zombie, attacker, weapon, damage)
    local health, d = zombie:getHealth(), doomed[zombie]
    -- Deux tirs avant le tick : on garde la santé d'avant le premier et tous les attaquants. Le jeu peut ignorer le
    -- premier et tuer avec le second (0.5.7).
    if d == nil then
        -- déjà presque mort : pas de santé à rendre ; l'attaquant compte quand même : l'arme d'un autre mod Knox a pu la
        -- descendre dans ce tick (0.5.7)
        d = { health = health > RRG.KILL_HEALTH and health or nil, attackers = {} }
        doomedCount = doomedCount + 1
        doomed[zombie] = d
    end
    if attacker ~= nil then d.attackers[attacker] = true end
    if RRG.armorStops(attacker, damage) then d.armored = { attacker = attacker, weapon = weapon } end
    if health <= RRG.KILL_HEALTH then return end
    zombie:setHealth(RRG.KILL_HEALTH)
end

-- La santé est un nombre à virgule du jeu (float) : 0.0001 revient en Lua comme 0.0000999999…,
-- d'où la petite marge.
local function healthUnchanged(zombie)
    return math.abs(zombie:getHealth() - RRG.KILL_HEALTH) < RRG.KILL_HEALTH * 0.01
end

---------------------------------------------------------------------------------------------------
-- Option désactivée : la désintégration d'avant la 0.2.8.
-- Zombies dont le tir a réussi le tirage de désintégration : on attend le tick suivant pour savoir
-- si le tir a vraiment fait des dégâts. Avec l'option du jeu « Chances d'infliger des dégâts », un
-- tir qui rate son jet de précision touche quand même à l'écran mais le jeu ignore ses dégâts : ce
-- raté ne doit pas désintégrer le zombie.
-- Le Lua du jeu (Kahlua) n'a pas la fonction next() : on tient le compte des zombies en attente.
local pending = {}
local pendingCount = 0

-- Coup de crosse, coup de pistolet ou coup de pied, l'arme en main, sans tirer (voir « Un tir tue un
-- zombie ») : le jeu le reconnaît à isDoShove() de l'attaquant au même moment (IsoGameCharacter.Hit).
-- Juste aussi sur le serveur pour le joueur distant (le paquet de coup transmet l'état). Seul un
-- IsoPlayer est regardé, comme le fait le jeu.
local function isShove(attacker)
    return attacker ~= nil and instanceof(attacker, "IsoPlayer") and attacker:isDoShove() == true
end

-- 0.5.10 : dans le jeu d'un joueur, le personnage d'un AUTRE joueur ? Son coup, relayé par le serveur, peut arriver entre
-- notre tir et la mort envoyée par le serveur : il ne pose ni n'efface plus la marque du rayon, et une mort de sa main se
-- lit à l'arme qu'il tient (killedByRemoteRay). Avant, à deux sur le même zombie, l'un voyait un squelette, l'autre non.
local function otherPlayer(chr)
    return isClient() and chr ~= nil and instanceof(chr, "IsoPlayer") and not chr:isLocalPlayer()
end

-- Appelé AVANT que le jeu applique les dégâts du coup.
local function onWeaponHitCharacter(attacker, target, weapon, damage)
    if not instanceof(target, "IsoZombie") or target:isDead() then return end
    local isRay = RRG.isRayWeapon(weapon)
    local shove = isRay and isShove(attacker)
    if not isRay or shove then
        -- Touché ensuite par une autre arme, ou par un coup qui n'est pas un tir : ce ne sera pas un
        -- « kill » du rayon.
        if not otherPlayer(attacker) and target:hasModData() then
            local md = target:getModData()
            if md.RRG_rayHit then md.RRG_rayHit = nil; md.RRG_rayHitAt = nil end
            if md.RRG_disintegrated then md.RRG_disintegrated = nil end
        end
        if shove then
            debugLog(string.format("shove zombie %d with a ray weapon in hand (not a shot): health %.2f left to the game",
                target:getOnlineID() or -1, target:getHealth()))
        end
        return
    end

    local md = otherPlayer(attacker) and {} or target:getModData()
    md.RRG_rayHit = true
    md.RRG_rayHitAt = getTimestampMs()   -- 0.5.5 : la marque expire (RRG.RAY_HIT_MS)

    local chance = tonumber(RRG.sandbox("DisintegrateChance", 10)) or 10
    -- Option coupée, la désintégration tue vraiment, et un seul côté la décide (la partie solo ou le
    -- serveur, disintegratePending) : un vrai tirage à chaque tir. Option activée : le tirage commun.
    local roll = RRG.oneHitKill() and rollPercent(target) or ZombRand(100)
    local lucky = chance > 0 and roll < chance
    debugLog(string.format("hit zombie %d: health %.2f, damage %.2f, roll %d/%d",
        target:getOnlineID() or -1, target:getHealth(), damage or 0, roll, chance))

    if RRG.oneHitKill() then
        -- La désintégration n'est plus qu'un effet visuel : onZombieDead la lit à la mort.
        -- Chaque tir du rayon refait le tirage (le même de tous les côtés en multijoueur).
        md.RRG_disintegrated = lucky or nil
        local before = target:getHealth()
        doom(target, attacker, weapon, damage)
        debugLog(string.format("one-hit kill: health %.2f -> %.4f, disintegrated=%s",
            before, target:getHealth(), tostring(lucky)))
        return
    end

    if lucky and not isClient() then   -- 0.5.7 : jamais chez un joueur, le serveur décide (voir disintegratePending)
        if pending[target] == nil then pendingCount = pendingCount + 1 end
        pending[target] = { health = target:getHealth(), attacker = attacker, weapon = weapon }
    end
end

-- Au tick suivant, le jeu a fini d'appliquer le coup (les dégâts sont retirés de la santé pendant
-- le coup lui-même).
-- « Un tir tue un zombie » : zombie mort = le jeu l'a tué ; encore vivant avec la santé laissée par
-- le mod = le jeu a ignoré ce tir : on lui rend sa santé.
local function restoreIgnored()
    if doomedCount == 0 then return end
    local list = {}
    for zombie, d in pairs(doomed) do
        table.insert(list, { zombie = zombie, health = d.health, attackers = d.attackers, armored = d.armored })
    end
    doomed = {}
    doomedCount = 0
    for _, e in ipairs(list) do
        local zombie = e.zombie
        if zombie:isDead() then
            for attacker in pairs(e.attackers) do RRG.sendKills(attacker) end   -- 0.5.4 : le tueur voit ce zombie dans ses tués
        elseif e.armored and not isClient() and healthUnchanged(zombie) then
            debugLog("one-hit kill: all the damage stopped by armor, killed by the mod")
            RRG.killArmored(zombie, e.armored)
        elseif e.health ~= nil and healthUnchanged(zombie) then
            zombie:setHealth(e.health)
            -- Là où le jeu décide de la mort (solo, serveur), le tir raté n'a rien désintégré.
            -- Pas chez un joueur en multijoueur : la mort envoyée par le serveur peut arriver après
            -- ce tick, et elle doit garder son effet visuel.
            if isClient() then
                debugLog(string.format("one-hit kill: health back to %.2f on this client, the server decides", e.health))
            else
                if zombie:hasModData() then
                    local md = zombie:getModData()
                    md.RRG_disintegrated, md.RRG_rayHit, md.RRG_rayHitAt = nil, nil, nil   -- 0.5.5 : le tir n'a rien fait
                end
                debugLog(string.format("one-hit kill cancelled: the game ignored this shot's damage, health back to %.2f", e.health))
            end
        end
    end
end

-- Option désactivée. Santé en baisse = le tir a porté : on désintègre le zombie avec Kill, qui fait
-- tout le travail du jeu (santé à zéro, OnZombieDead, animation de mort). Santé inchangée = tir
-- ignoré par le jeu : rien. Zombie déjà mort de ce tir : il est déjà squelette (onZombieDead).
local function disintegratePending()
    if pendingCount == 0 then return end
    local list = {}
    for zombie, p in pairs(pending) do
        table.insert(list, { zombie = zombie, p = p })
    end
    pending = {}
    pendingCount = 0
    for _, e in ipairs(list) do
        local zombie, p = e.zombie, e.p
        local now = zombie:getHealth()
        if zombie:isDead() then
            -- mort de ce tir
        elseif now < p.health - 0.0001 then
            -- 0.5.7 : seuls la partie solo et le serveur arrivent ici ; le jeu transmet ensuite la mort aux joueurs.
            -- Jusqu'à la 0.5.6, le joueur qui contrôlait le zombie faisait aussi son propre tirage : le zombie se
            -- désintégrait chez lui et restait vivant sur le serveur et chez les autres (essai à trois, hors jeu).
            local md = zombie:getModData()
            md.RRG_rayHit = true
            md.RRG_rayHitAt = getTimestampMs()
            md.RRG_disintegrated = true
            if instanceof(p.attacker, "IsoPlayer") then
                p.attacker:setZombieKills(p.attacker:getZombieKills() + 1)
            end
            debugLog(string.format("disintegrate: health %.2f before the shot, %.2f after", p.health, now))
            RRG.killZombie(zombie, p.weapon, p.attacker)
            RRG.sendKills(p.attacker)   -- 0.5.4 : sur un serveur, le tueur voit ce zombie dans ses tués
        else
            debugLog(string.format("disintegrate cancelled: the game ignored this shot's damage (health %.2f before, %.2f after)", p.health, now))
        end
    end
end

-- Chez un joueur, zombie tué par un AUTRE joueur qui tient une arme à rayon (voir l'en-tête : la mort
-- arrive avant le coup relayé). Le tueur vient du paquet de mort (IsoGameCharacter.Kill ->
-- setAttackedBy, puis OnZombieDead dans IsoZombie.onKilled) ; l'arme tenue par un autre joueur est
-- connue de tous (on la voit dans ses mains).
local function killedByRemoteRay(zombie)
    local killer = zombie:getAttackedBy()
    if not otherPlayer(killer) then return false end
    return RRG.isRayWeapon(killer:getPrimaryHandItem())
end

-- Appelé au moment où le zombie meurt, avant que son cadavre soit créé.
local function onZombieDead(zombie)
    local md = zombie:hasModData() and zombie:getModData() or nil
    local disintegrated, rayKill = nil, false
    if md and md.RRG_rayHit then
        local at = md.RRG_rayHitAt
        -- 0.5.5 : une marque trop vieille ne compte plus, le zombie meurt d'autre chose ; sans heure (partie d'avant), elle compte
        rayKill = at == nil or getTimestampMs() - at <= RRG.RAY_HIT_MS
        if otherPlayer(zombie:getAttackedBy()) then rayKill = false end      -- 0.5.10
        if rayKill then disintegrated = md.RRG_disintegrated == true end
        md.RRG_rayHit, md.RRG_disintegrated, md.RRG_rayHitAt = nil, nil, nil
    end
    if rayKill then
        -- squelette : voir plus bas
    elseif killedByRemoteRay(zombie) then
        local chance = tonumber(RRG.sandbox("DisintegrateChance", 10)) or 10
        disintegrated = chance > 0 and rollPercent(zombie) < chance
        debugLog(string.format("zombie %d killed by %s holding a ray weapon (another player): skeleton here too",
            zombie:getOnlineID() or -1, tostring(zombie:getAttackedBy():getUsername())))
    else
        return
    end

    zombie:releaseBallisticsTarget()
    zombie:setSkeleton(true) -- le cadavre, créé juste après, copie cet état
    debugLog("zombie dead -> skeleton=" .. tostring(zombie:isSkeleton()) .. " disintegrated=" .. tostring(disintegrated))

    if RRG.onSkeletonized then -- effets visuels et sonores, seulement chez les joueurs
        RRG.onSkeletonized(zombie, disintegrated)
    end
end

local function onTick()
    restoreIgnored()
    disintegratePending()
end

Events.OnWeaponHitCharacter.Add(onWeaponHitCharacter)
Events.OnTick.Add(onTick)
Events.OnZombieDead.Add(onZombieDead)

---------------------------------------------------------------------------------------------------
-- Option de partie « multiplicateur de dégâts ».
-- Le script de chaque arme à rayon est modifié au démarrage (pour les pistolets créés ensuite), et
-- chaque pistolet existant est mis à jour quand on le prend en main (un pistolet sauvegardé garde ses
-- propres dégâts) ou, depuis la 0.5.6, quand on arrive dans la partie en le tenant déjà. Avec « Un tir
-- tue un zombie », il ne change plus rien contre les zombies (un tir qui porte tue quels que soient les
-- dégâts) ; il compte encore contre les joueurs.

-- Dégâts du script avant le multiplicateur, par arme : nom complet -> { min, max }.
local baseDamage = {}

local function damageMultiplier()
    local m = tonumber(RRG.sandbox("DamageMultiplier", 1.0)) or 1.0
    if m < 0.1 then m = 0.1 end
    return m
end

-- Lu une seule fois, avant que applyScriptDamage ne change le script : appelé aussi depuis
-- onEquipPrimary, qui peut passer avant (joueur qui arrive dans la partie, 0.5.6).
local function scriptBase(fullType)
    local b = baseDamage[fullType]
    if b then return b end
    local item = ScriptManager.instance:getItem(fullType)
    if not item then return nil end
    b = { item:getMinDamage(), item:getMaxDamage() }
    baseDamage[fullType] = b
    return b
end

local function applyScriptDamage()
    local m = damageMultiplier()
    for fullType in pairs(RRG.RAY_WEAPONS) do
        local item = ScriptManager.instance:getItem(fullType)
        if item then
            local b = scriptBase(fullType)
            item:DoParam("MinDamage = " .. string.format("%.3f", b[1] * m))
            item:DoParam("MaxDamage = " .. string.format("%.3f", b[2] * m))
        end
    end
end

-- Précision de base des armes à rayon : même valeur que HitChance dans RRG_Items.txt, pour les deux
-- armes (vérifié par dev/test_effect.lua et dev/test_1954.lua). Un pistolet sauvegardé garde sa propre
-- précision (HandWeapon.save) : ceux d'avant la 0.2.8 ont encore 50 et sont mis à jour quand on les
-- prend en main.
RRG.HIT_CHANCE = 90

local function onEquipPrimary(character, item)
    if not RRG.isRayWeapon(item) then return end
    if item:getHitChance() < RRG.HIT_CHANCE then
        item:setHitChance(RRG.HIT_CHANCE)
        debugLog("old ray gun: hit chance set to " .. RRG.HIT_CHANCE)
    end
    local b = scriptBase(item:getFullType())
    if not b then return end
    local m = damageMultiplier()
    item:setMinDamage(b[1] * m)
    item:setMaxDamage(b[2] * m)
end

-- 0.5.6 : un pistolet déjà en main quand le joueur arrive dans la partie (chargement, connexion) ne passe
-- pas par OnEquipPrimary, ni dans son jeu ni sur le serveur : il gardait sa précision et ses dégâts
-- sauvegardés jusqu'à ce qu'on le range et le reprenne (essai du 17/12/2026, serveur dédié : précision 50
-- et dégâts d'avant le changement du multiplicateur, des deux côtés, après une reconnexion). Le serveur
-- ne reçoit ni OnCreatePlayer ni OnPlayerUpdate pour un joueur connecté (même essai) : le jeu du joueur
-- le lui demande. La commande ne fait que remettre les valeurs de l'option : sans risque si elle est
-- répétée.
RRG.CMD_REFRESH = "refreshHeld"

function RRG.refreshHeld(character)
    if character then onEquipPrimary(character, character:getPrimaryHandItem()) end
end

-- La demande part à la première image du jeu, pas dans OnCreatePlayer : envoyée là, pendant le
-- chargement, le serveur ne la reçoit pas (même essai ; envoyée une fois en jeu, elle arrive).
local askServer = {}
local asking = false

local function sendAsks()
    Events.OnTick.Remove(sendAsks)
    asking = false
    local list = askServer
    askServer = {}
    for _, player in ipairs(list) do
        sendClientCommand(player, "RetroRayGun", RRG.CMD_REFRESH, {})
        debugLog("held ray gun: refresh asked to the server")
    end
end

local function onCreatePlayer(_, player)
    RRG.refreshHeld(player)
    if not isClient() then return end
    table.insert(askServer, player)
    if not asking then
        asking = true
        Events.OnTick.Add(sendAsks)
    end
end

local function onClientCommand(module, command, player)
    if module == "RetroRayGun" and command == RRG.CMD_REFRESH then RRG.refreshHeld(player) end
end

Events.OnInitGlobalModData.Add(applyScriptDamage)
Events.OnGameStart.Add(applyScriptDamage)
Events.OnEquipPrimary.Add(onEquipPrimary)
Events.OnCreatePlayer.Add(onCreatePlayer)
Events.OnClientCommand.Add(onClientCommand)
