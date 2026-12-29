"""Mutations du pistolet de 1954 (Knox Retro Ray Gun 0.5.0 ; crépitement local en 0.5.1) : le banc dev/test_1954.lua doit échouer sur chacune.

    python3 -I -B dev/mutations_1954.py [--garder]

Pour chaque mutation : copie le dossier media du mod dans un dossier temporaire, y casse une seule chose (un
mauvais nombre, une liste de butin fausse, l'effet qui oublie le pistolet de 1954…), lance le banc sur la copie et
vérifie qu'il échoue (« tuée »). Le mod lui-même n'est jamais modifié. Avant tout, le banc doit passer sur une copie
intacte. Sortie : une ligne par mutation, puis le compte ; code de sortie 1 si une mutation survit.
--garder : garde les copies (pour lire ce qui a été cassé).
"""
import os, shutil, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MEDIA = os.path.join(ROOT, "mod", "Contents", "mods", "RetroRayGun", "42", "media")
EFFECT = "lua/shared/RetroRayGun/RRG_Effect.lua"
FX = "lua/client/RetroRayGun/RRG_ClientFX.lua"
LOOT = "lua/server/RetroRayGun/RRG_Loot.lua"
STRAP = "lua/server/RetroRayGun/RRG_AmmoStrap.lua"
TEST = "lua/shared/RetroRayGun/RRG_Recipes.lua"
ITEMS = "scripts/RetroRayGun/RRG_Items.txt"
REC = "scripts/RetroRayGun/RRG_Recipes.txt"
FIX = "scripts/RetroRayGun/RRG_Fixing.txt"
MOD = "scripts/RetroRayGun/RRG_Models.txt"

# (nom, fichier, avant, après, n-ième occurrence (0 = doit être unique))
MUTATIONS = [
    ("effet : le pistolet de 1954 absent des armes à rayon", EFFECT,
     "RRG.RAY_WEAPONS = { [RRG.WEAPON] = true, [RRG.PISTOL_1954] = true }", "RRG.RAY_WEAPONS = { [RRG.WEAPON] = true }", 0),
    ("effet : mauvais nom complet du pistolet de 1954", EFFECT,
     'RRG.PISTOL_1954 = "RetroRayGun.RayPistol1954"', 'RRG.PISTOL_1954 = "RetroRayGun.Pistol1954"', 0),
    ("effet : le coup ne reconnaît que le pistolet à rayons", EFFECT,
     "local isRay = RRG.isRayWeapon(weapon)", "local isRay = weapon ~= nil and weapon:getFullType() == RRG.WEAPON", 0),
    ("effet : multiplicateur de dégâts sur le pistolet à rayons seulement", EFFECT,
     "for fullType in pairs(RRG.RAY_WEAPONS) do", "for _, fullType in ipairs({ RRG.WEAPON }) do", 0),
    ("effet : mise à jour en main du pistolet à rayons seulement", EFFECT,
     "    if not RRG.isRayWeapon(item) then return end",
     "    if not item or item:getFullType() ~= RRG.WEAPON then return end", 0),
    ("effet : précision de base 85 au lieu de 90", EFFECT, "RRG.HIT_CHANCE = 90", "RRG.HIT_CHANCE = 85", 0),
    ("multijoueur : un joueur efface l'effet que la mort du serveur doit garder", EFFECT,
     "            if isClient() then\n", "            if false then\n", 0),
    ("Kahlua : math.random au lieu de ZombRand", EFFECT, "return ZombRand(100)", "return math.random(100) - 1", 0),
    ("cellule : étiquette base:ammo revenue (poudre à canon)", ITEMS,
     "        WorldStaticModel = RetroRayGun.EnergyCell,\n", "        WorldStaticModel = RetroRayGun.EnergyCell,\n        Tags = base:ammo,\n", 0),
    ("assemblage : n'importe quel pistolet", REC, "        OnTest = RetroRayGun.emptyGun,\n", "", 0),
    ("assemblage : balles perdues", TEST, "item:getCurrentAmmoCount() == 0 and ", "", 0),
    ("assemblage : balle de la chambre perdue", TEST, "not item:isRoundChambered() and ", "", 0),
    ("assemblage : chargeur perdu", TEST, " and not item:isContainsClip()", "", 0),
    ("assemblage : accessoires perdus", TEST, "\n        and item:getAllWeaponParts():isEmpty()", "", 0),
    ("assemblage : tournevis refusé", TEST, " or not item:isRanged()", "", 0),
    ("cartouchière : cellules refusées", STRAP, 'item:getFullType() == "RetroRayGun.EnergyCell" or ', "", 0),
    ("cartouchière : les balles du jeu refusées", STRAP, " or gameAccepts(container, item)", "", 0),
    # 0.5.2 : les autres joueurs (essai local du 05/12/2026)
    ("multijoueur : chez les autres joueurs, plus de squelette", EFFECT,
     "    elseif killedByRemoteRay(zombie) then", "    elseif false then", 0),
    ("multijoueur : chez les autres, squelette quelle que soit l'arme du tueur", EFFECT,
     "    return RRG.isRayWeapon(killer:getPrimaryHandItem())", "    return true", 0),
    ("multijoueur : le joueur local compté comme un autre", EFFECT,
     " and not chr:isLocalPlayer()\n", "\n", 0),
    ("multijoueur : squelette déduit de l'arme aussi sur le serveur", EFFECT,
     "    return isClient() and chr ~= nil and", "    return chr ~= nil and", 0),
    ("0.5.10 : tué par le serveur sans être retiré à son conducteur : il revit", EFFECT,
     "        zombie:setOwner(nil)\n        zombie:setOwnerPlayer(nil)\n", "", 0),
    ("multijoueur : le tirage dépend encore des dégâts", EFFECT,
     "local roll = RRG.oneHitKill() and rollPercent(target) or ZombRand(100)",
     "local roll = RRG.oneHitKill() and (rollPercent(target) + math.floor((damage or 0) * 1000)) % 100 or ZombRand(100)", 0),
    ("modData créée à chaque mort de zombie", EFFECT,
     "local md = zombie:hasModData() and zombie:getModData() or nil", "local md = zombie:getModData()", 0),
    # 0.5.2 : le coup de crosse, l'arme à rayon en main (essai local du 05/12/2026, Rayon de Knox Visitor)
    ("coup de crosse compté comme un tir (tue, squelette)", EFFECT,
     "    local shove = isRay and isShove(attacker)\n", "    local shove = false\n", 0),
    ("coup de crosse : la marque d'un tir d'avant reste", EFFECT,
     "    if not isRay or shove then\n", "    if shove then return end\n    if not isRay then\n", 0),
    ("coup de crosse reconnu à isAiming() (on pousse aussi en visant)", EFFECT,
     "attacker:isDoShove() == true", "not attacker:isAiming()", 0),
    ("chaque coup du rayon pris pour un coup de crosse", EFFECT,
     "local shove = isRay and isShove(attacker)", "local shove = isRay", 0),
    ("Kahlua : accent dans une chaîne Lua", EFFECT,
     'debugLog("old ray gun: hit chance set to " .. RRG.HIT_CHANCE)',
     'debugLog("vieux pistolet : précision " .. RRG.HIT_CHANCE)', 0),
    ("éclair : seulement pour le pistolet à rayons", FX,
     "    if not RRG.isRayWeapon(weapon) then return end",
     "    if not weapon or weapon:getFullType() ~= RRG.WEAPON then return end", 0),
    ("option désactivée : chaque joueur désintègre de son côté", EFFECT,
     "    if lucky and not isClient() then ", "    if lucky then ", 0),
    ("option désactivée : personne ne désintègre en multijoueur", EFFECT,
     "    if lucky and not isClient() then ", "    if lucky and not isClient() and not isServer() then ", 0),
    ("éclair : un autre joueur qui pousse en visant", FX,
     "    if character:isDoShove() then return end", "", 0),
    ("éclair : le son de la mort joué aussi sur le serveur", FX, "    if isServer() then return end\n", "", 0),
    ("crépitement : relayé aux autres joueurs, entendu deux fois à deux (0.5.0)", FX,
     '    local e = getWorld():getFreeEmitter(zombie:getX(), zombie:getY(), zombie:getZ())\n'
     '    if e then e:playSoundImpl("RRG_Disintegrate", false, nil) end\n',
     '    zombie:getEmitter():playSound("RRG_Disintegrate")\n', 0),
    ("crépitement : émetteur libre sans place (part de son ancienne place)", FX,
     "getWorld():getFreeEmitter(zombie:getX(), zombie:getY(), zombie:getZ())", "getWorld():getFreeEmitter()", 0),
    ("crépitement : son qui n'existe pas", FX,
     'e:playSoundImpl("RRG_Disintegrate", false, nil)', 'e:playSoundImpl("RRG_Disintegration", false, nil)', 0),
    ("objet : 8 cellules au lieu de 4", ITEMS, "MaxAmmo = 4,", "MaxAmmo = 8,", 0),
    ("objet : portée 16 au lieu de 12", ITEMS, "MaxRange = 12.0,", "MaxRange = 16.0,", 0),
    ("objet : s'use comme le pistolet à rayons (80)", ITEMS,
     "ConditionLowerChanceOneIn = 40,", "ConditionLowerChanceOneIn = 80,", 0),
    ("objet : fini plus lourd que le pistolet à rayons", ITEMS, "Weight = 0.8,", "Weight = 1.8,", 0),
    ("objet : autres cellules que le pistolet à rayons", ITEMS,
     "AmmoType = retroraygun:energy_cell,", "AmmoType = base:bullets_9mm,", 2),
    ("objet : précision 50 sur le pistolet de 1954", ITEMS, "HitChance = 90,", "HitChance = 50,", 2),
    ("objet : son qui n'existe pas", ITEMS, "DropSound = CapGunRevolverDrop,", "DropSound = CapGunRevolverFall,", 0),
    ("objet : mauvais modèle en main", ITEMS,
     "WeaponSprite = RetroRayGun.RayPistol1954,", "WeaponSprite = RetroRayGun.RayGun,", 0),
    ("objet : recherche de recette ajoutée", ITEMS, "WeaponSprite = RetroRayGun.RayPistol1954,",
     "WeaponSprite = RetroRayGun.RayPistol1954,\n        Researchablerecipes = RRG_AssembleRayGun,", 0),
    ("objet : l'inachevé n'est plus un souvenir (catégorie)", ITEMS,
     "DisplayCategory = Memento,", "DisplayCategory = Junk,", 0),
    ("objet : l'inachevé sans le tag base:ismemento", ITEMS,
     "Tags = base:ismemento;base:hasmetal,", "Tags = base:hasmetal,", 0),
    ("recette : assemblage hors du module Base", REC, "module Base\n", "module RetroRayGun\n", 0),
    ("recette : 1 amplificateur au lieu de 2", REC,
     "item 2 [Base.Amplifier] flags[NoBrokenItems],\n            item 1 [Base.ElectricWire],",
     "item 1 [Base.Amplifier] flags[NoBrokenItems],\n            item 1 [Base.ElectricWire],", 0),
    ("recette : objet du jeu qui n'existe pas", REC, "item 1 [Base.ElectricWire],", "item 1 [Base.ElectricWires],", 0),
    ("recette : Électricité 4 au lieu de 2", REC,
     "SkillRequired = Electricity:2,\n        xpAward = Electricity:15,",
     "SkillRequired = Electricity:4,\n        xpAward = Electricity:15,", 0),
    ("recette : à apprendre dans un livre", REC,
     "category = Electrical,\n        SkillRequired = Electricity:2,\n        xpAward = Electricity:15,",
     "category = Electrical,\n        NeedToBeLearn = true,\n        SkillRequired = Electricity:2,\n        xpAward = Electricity:15,", 0),
    ("recette : donne le pistolet à rayons", REC, "item 1 RetroRayGun.RayPistol1954,", "item 1 RetroRayGun.RayGun,", 0),
    ("réparation : 3 pièces électroniques au lieu d'1 amplificateur", FIX,
     "Fixer = Base.Amplifier; Electricity=2,", "Fixer = Base.ElectronicsScrap=3; Electricity=2,", 0),
    ("réparation : 2 amplificateurs", FIX,
     "Fixer = Base.Amplifier; Electricity=2,", "Fixer = Base.Amplifier=2; Electricity=2,", 0),
    ("modèle : bout du canon recopié du pistolet à rayons", MOD,
     "offset = 0.0 0.1333 -0.0184,", "offset = 0.0 0.147 -0.026,", 0),
    ("modèle : l'inachevé posé au sol sans le premier demi-tour", MOD,
     "rotate = 0.0 0.0 90.0,", "rotate = 0.0 0.0 0.0,", 0),
    ("modèle : le fini couché sur les coupelles", MOD, "rotate = 180.0 0.0 180.0,", "rotate = 0.0 0.0 0.0,", 0),
    ("modèle : main décalée (Bip01_Prop2)", MOD, "offset = -0.0338 0.0424 0.0,", "offset = -0.0338 0.0524 0.0,", 2),
    ("modèle : texture qui n'existe pas", MOD,
     "texture = RetroRayGun/RayPistol1954Unfinished,", "texture = RetroRayGun/RayPistol1954Kit,", 0),
    ("butin : poids 6 au lieu de 0,6 dans les objets anciens", LOOT, '{ 0.6, "Antiques" },', '{ 6, "Antiques" },', 0),
    ("butin : liste qui n'existe pas", LOOT, '{ 0.4, "CrateToys" },', '{ 0.4, "CrateToy" },', 0),
    ("butin : le pistolet fini dans le butin", LOOT,
     '["RetroRayGun.RayPistol1954Unfinished"] = {', '["RetroRayGun.RayPistol1954"] = {', 0),
    ("butin : liste des maisons d'accumulateurs remise", LOOT,
     '{ 0.3, "PawnShopCases" },', '{ 0.3, "PawnShopCases" },\n        { 0.2, "JunkHoard" },', 0),
    ("butin : les joueurs relisent aussi le butin", LOOT,
     "    if not isClient() then\n        ItemPickerJava.Parse()", "    if true then\n        ItemPickerJava.Parse()", 0),
    ("traduction : nom français de l'inachevé absent", "lua/shared/Translate/FR/ItemName.json",
     '    "RetroRayGun.RayPistol1954Unfinished": "Pistolet à rayons de 1954 (inachevé)",\n', "", 0),
    ("traduction : le ruban ne dit plus « 2 amps »", "lua/shared/Translate/EN/Tooltip.json",
     'in pencil: \\"2 amps\\"', 'in pencil: \\"two amps\\"', 0),
    ("traduction : nom russe de l'inachevé absent (langues)", "lua/shared/Translate/RU/ItemName.json",
     '    "RetroRayGun.RayPistol1954Unfinished": "Лучевой пистолет 1954 года (незаконченный)",\n', "", 0),
    ("traduction : ES_MX sans la recette pour finir (langues)", "lua/shared/Translate/ES_MX/Recipes.json",
     '    "RRG_FinishRayPistol1954": "Terminar la pistola de rayos de 1954"', '    "RRG_Finish": "Terminar"', 0),
    # 0.5.6 : pistolet déjà en main à l'arrivée dans la partie (essai du 17/12/2026)
    ("arrivée : le pistolet déjà en main n'est plus mis à jour", EFFECT,
     "Events.OnCreatePlayer.Add(onCreatePlayer)", "", 0),
    ("arrivée : le serveur n'est pas prévenu", EFFECT,
     '        sendClientCommand(player, "RetroRayGun", RRG.CMD_REFRESH, {})\n', "", 0),
    ("arrivée : le serveur ignore la commande", EFFECT,
     "Events.OnClientCommand.Add(onClientCommand)", "", 0),
    ("arrivée : demande préparée aussi en solo", EFFECT,
     "    if not isClient() then return end\n    table.insert(askServer, player)", "    table.insert(askServer, player)", 0),
    ("arrivée : demande envoyée pendant le chargement (perdue)", EFFECT,
     "    table.insert(askServer, player)\n    if not asking then",
     "    table.insert(askServer, player)\n    sendClientCommand(player, \"RetroRayGun\", RRG.CMD_REFRESH, {})\n    if not asking then", 0),
    ("arrivée : demande renvoyée à chaque image", EFFECT,
     "    Events.OnTick.Remove(sendAsks)\n", "", 0),
    ("arrivée : dégâts lus dans le script déjà multiplié", EFFECT,
     "    local b = scriptBase(item:getFullType())\n    if not b then return end",
     "    local it = ScriptManager.instance:getItem(item:getFullType())\n    local b = it and { it:getMinDamage(), it:getMaxDamage() }\n    if not b then return end", 0),
]
# opérations sur des fichiers entiers
FILE_OPS = [
    ("icône du pistolet fini absente", "delete", "textures/Item_RRG_RayPistol1954.png", None),
    ("modèle du pistolet fini remplacé par celui du pistolet à rayons", "copy",
     "models_X/RetroRayGun/RayGun.x", "models_X/RetroRayGun/RayPistol1954.x"),
]


def replace_nth(s, old, new, nth):
    if nth == 0:
        assert s.count(old) == 1, "pas unique : %r" % old
        return s.replace(old, new)
    i = -1
    for _ in range(nth):
        i = s.index(old, i + 1)
    return s[:i] + new + s[i + len(old):]


def run_bench(media):
    # 0.5.2 : aussi dev/test_effect.lua sur l'effet de la copie (les mutations du multijoueur, autres joueurs)
    for cmd in (["lua", "dev/test_1954.lua", media], ["lua", "dev/test_effect.lua", os.path.join(media, EFFECT)]):
        p = subprocess.run(cmd, cwd=ROOT, capture_output=True, text=True, timeout=300)
        last = (p.stdout + p.stderr).strip().splitlines()
        err = [l for l in last if l.startswith("lua:")]
        msg = err[0] if err else (last[-1] if last else "")
        if p.returncode != 0:
            return p.returncode, msg
    return 0, msg


def main():
    keep = "--garder" in sys.argv
    base = tempfile.mkdtemp(prefix="rrg1954_mut_")
    try:
        clean = os.path.join(base, "intact", "media")
        shutil.copytree(MEDIA, clean)
        code, msg = run_bench(clean)
        if code != 0:
            print("le banc échoue sur le mod intact : " + msg)
            return 2
        print("mod intact : le banc passe (" + msg + ")")
        killed = total = 0
        jobs = [(m[0], "edit", m) for m in MUTATIONS] + [(f[0], f[1], f) for f in FILE_OPS]
        for k, (name, op, m) in enumerate(jobs, 1):
            media = os.path.join(base, "m%02d" % k, "media")
            shutil.copytree(MEDIA, media)
            if op == "edit":
                path = os.path.join(media, m[1])
                s = open(path, encoding="utf-8").read()
                open(path, "w", encoding="utf-8").write(replace_nth(s, m[2], m[3], m[4]))
            elif op == "delete":
                os.remove(os.path.join(media, m[2]))
            elif op == "copy":
                shutil.copyfile(os.path.join(media, m[2]), os.path.join(media, m[3]))
            code, msg = run_bench(media)
            total += 1
            if code != 0:
                killed += 1
                print("  tuée    %2d  %s\n             -> %s" % (k, name, msg.replace(media, "<copie>")[:150]))
            else:
                print("  SURVIT  %2d  %s" % (k, name))
        print("mutations tuées : %d / %d" % (killed, total))
        return 0 if killed == total else 1
    finally:
        if not keep:
            shutil.rmtree(base, ignore_errors=True)
        else:
            print("copies gardées dans " + base)


if __name__ == "__main__":
    sys.exit(main())
