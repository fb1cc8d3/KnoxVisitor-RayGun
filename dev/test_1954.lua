-- Banc hors jeu du pistolet de 1954 (Knox Retro Ray Gun 0.5.0).
--
-- Vérifie, avec les fichiers du mod ET ceux du jeu (42.22.2, lecture seule) :
--   A. les objets (inachevé = souvenir, fini = « petit frère » : 4 cellules, portée 12, s'use 2 fois plus vite,
--      même rayon, mêmes cellules), leurs icônes, leurs noms et infobulles FR / EN ;
--   B. la recette pour le finir et la réparation, qui ne citent que des objets du jeu qui existent ;
--   C. les modèles 3D (.x écrits par dev/blender/pistolet1954.py) : sens des faces, budget, bout du canon, crosse
--      calée sur le M9 du jeu, main du M9, et la pose au sol (l'inachevé se couche comme le fini) ;
--   D. l'effet du rayon (RRG_Effect.lua) avec le pistolet de 1954 : un tir tue, squelette, tirs ignorés,
--      désintégration, multijoueur (côté joueur, côté serveur), multiplicateur de dégâts, précision ;
--   E. l'éclair vert du tir (RRG_ClientFX.lua) pour les deux armes, et rien sur un serveur ; le crépitement de la
--      mort joué chez chaque joueur pour lui seul, rien d'envoyé aux autres (0.5.1) ;
--   F. le butin (RRG_Loot.lua) chargé sur les vraies listes du jeu (ProceduralDistributions.lua) : bonnes listes,
--      bons poids, listes tirées par des pièces (Distributions.lua), multiplicateur, serveur / joueur ;
--   G. les limites du Lua du jeu (Kahlua) sur tous les fichiers Lua du mod : luac -p, pas de goto, de
--      math.random, d'os.clock ni de next(), chaînes en ASCII (les accents vont dans les JSON).
--
-- Usage (Lua 5.3 ou plus récent), depuis la racine du dépôt :
--   lua dev/test_1954.lua [<dossier media du mod>] [<dossier media du jeu>]
-- Par défaut : mod/Contents/mods/RetroRayGun/42/media et le jeu de Steam (variable PZ_MEDIA sinon).
-- dev/mutations_1954.py casse le mod de 48 façons et vérifie que ce banc échoue à chaque fois.

next = nil -- absent du Lua du jeu

local MEDIA = arg[1] or "mod/Contents/mods/RetroRayGun/42/media"
local GAME = arg[2] or os.getenv("PZ_MEDIA") or (os.getenv("HOME") ..
    "/Library/Application Support/Steam/steamapps/common/ProjectZomboid/Project Zomboid.app/Contents/Java/media")
local DEV = arg[0]:gsub("[^/]*$", "")

local n = 0
local function ok(name) n = n + 1; print("  ok " .. n .. " : " .. name) end

local function read(path)
    local f = assert(io.open(path, "rb"), "fichier absent : " .. path)
    local s = f:read("a"); f:close()
    return s
end
local function exists(path)
    local f = io.open(path, "rb")
    if f then f:close(); return true end
    return false
end
local function sh(cmd)
    local p = io.popen(cmd)
    local s = p:read("a"); p:close()
    return s
end
local function q(s) return "'" .. s:gsub("'", "'\\''") .. "'" end
local function near(a, b, eps) return math.abs(a - b) <= (eps or 1e-4) end
assert(exists(GAME .. "/scripts/generated/items/normal.txt"), "jeu introuvable : " .. GAME .. " (PZ_MEDIA)")

---------------------------------------------------------------------------------------------------
-- Lecture des scripts (.txt du jeu et du mod)
local function block(txt, head)
    -- le bloc { ... } qui suit « head » (accolades imbriquées comprises), ou nil
    local s = txt:find(head, 1, true)
    if not s then return nil end
    local b = txt:find("{", s, true)
    local depth, i = 0, b
    while i <= #txt do
        local c = txt:sub(i, i)
        if c == "{" then depth = depth + 1 elseif c == "}" then depth = depth - 1; if depth == 0 then break end end
        i = i + 1
    end
    return txt:sub(b + 1, i - 1)
end
local function strip_comments(txt) return (txt:gsub("/%*.-%*/", "")) end
local function param(b, key)
    local v = b:match("[\n{,]%s*" .. key .. "%s*=%s*([^,\n]+),")
    return v and v:match("^%s*(.-)%s*$")
end

local SCRIPTS = MEDIA .. "/scripts/RetroRayGun/"
local ITEMS = strip_comments(read(SCRIPTS .. "RRG_Items.txt"))
local RECIPES = strip_comments(read(SCRIPTS .. "RRG_Recipes.txt"))
local FIXING = strip_comments(read(SCRIPTS .. "RRG_Fixing.txt"))
local MODELS = strip_comments(read(SCRIPTS .. "RRG_Models.txt"))
local SOUNDS = strip_comments(read(SCRIPTS .. "RRG_Sounds.txt"))

local VAN_ITEMS = sh("cat " .. q(GAME) .. "/scripts/generated/items/*.txt")
local VAN_SOUNDS = sh("find " .. q(GAME .. "/scripts") .. " -name '*.txt' -path '*sounds*' -exec cat {} +")
local VAN_MODELS = read(GAME .. "/scripts/generated/models_weapons.txt")
local function vanilla_item(name) return VAN_ITEMS:find("\n%s*item " .. name .. "%s*\n") ~= nil end
local function sound_exists(name)
    return SOUNDS:find("sound " .. name .. "%s*{") ~= nil or VAN_SOUNDS:find("sound " .. name .. "%s*\n") ~= nil
end

-- Une clé par ligne (le format des fichiers du mod) : un \"…\": dans un texte n'est pas pris pour une clé.
local function json_keys(path)
    local t = {}
    for line in read(path):gmatch("[^\n]+") do
        local k = line:match('^%s*"([^"]+)"%s*:')
        if k then t[k] = true end
    end
    return t
end
local TR = MEDIA .. "/lua/shared/Translate/"
-- Langues livrées (décembre 2026) : EN, FR, puis ES (copié dans ES_MX, ES_CL et AR), PTBR, RU, CN.
local LANGS = { "EN", "FR", "ES", "ES_MX", "ES_CL", "AR", "PTBR", "RU", "CN" }
local function translated(file, key)
    for _, lang in ipairs(LANGS) do
        if not json_keys(TR .. lang .. "/" .. file .. ".json")[key] then return false end
    end
    return true
end
local function png_size(path)
    local s = read(path)
    assert(s:sub(1, 8) == "\137PNG\r\n\26\n", "pas un PNG : " .. path)
    return string.unpack(">I4", s, 17), string.unpack(">I4", s, 21)
end

print("== A. Les objets")
local ray = assert(block(ITEMS, "item RayGun"), "item RayGun")
local kit = assert(block(ITEMS, "item RayPistol1954Unfinished"), "item RayPistol1954Unfinished absent")
local p54 = assert(block(ITEMS, "item RayPistol1954\n"), "item RayPistol1954 absent")

assert(param(kit, "DisplayCategory") == "Memento", "inachevé : catégorie Memento (comme le pistolet à amorces)")
assert(param(kit, "ItemType") == "base:normal", "inachevé : objet normal, pas une arme")
assert((param(kit, "Tags") or ""):find("base:ismemento", 1, true), "inachevé : tag base:ismemento")
assert(param(kit, "WorldStaticModel") == "RetroRayGun.RayPistol1954Unfinished", "inachevé : modèle au sol")
local cap = assert(block(VAN_ITEMS, "item Revolver_CapGun"), "pistolet à amorces du jeu")
assert(param(cap, "DisplayCategory") == "Memento" and param(cap, "Tags"):find("base:ismemento", 1, true),
    "le pistolet à amorces du jeu est bien un Memento")
ok("inachevé : souvenir (Memento, base:ismemento) comme Base.Revolver_CapGun, objet normal, modèle au sol")

local function num(b, k) return tonumber(param(b, k)) end
assert(param(p54, "ItemType") == "base:weapon", "fini : une arme")
assert(num(p54, "MaxAmmo") == 4, "fini : 4 cellules par charge")
assert(num(p54, "MaxRange") == 12, "fini : portée 12")
assert(num(p54, "ConditionMax") == num(ray, "ConditionMax"), "fini : même état maximal que le pistolet à rayons")
assert(num(p54, "ConditionLowerChanceOneIn") * 2 == num(ray, "ConditionLowerChanceOneIn"),
    "fini : s'use deux fois plus vite (1 chance sur 40 au lieu de 80)")
assert(num(p54, "Weight") < num(ray, "Weight"), "fini : plus léger (jouet en tôle)")
assert(param(p54, "Researchablerecipes") == nil, "fini : pas de recherche de recette")
ok("fini : 4 cellules, portée 12, 1 chance sur 40 de s'user par tir (80 pour le pistolet à rayons), plus léger")

for _, k in ipairs({ "AmmoType", "AmmoBox", "MinDamage", "MaxDamage", "HitChance", "SwingSound", "ClickSound",
                     "InsertAmmoSound", "EjectAmmoSound", "EquipSound", "IsAimedFirearm", "SubCategory",
                     "WeaponReloadType", "SoundRadius", "JamGunChance", "CriticalChance", "CritDmgMultiplier" }) do
    assert(param(p54, k) == param(ray, k), "fini : même " .. k .. " que le pistolet à rayons (" ..
        tostring(param(p54, k)) .. " / " .. tostring(param(ray, k)) .. ")")
end
assert(param(p54, "AmmoType") == "retroraygun:energy_cell", "mêmes cellules")
assert(read(MEDIA .. "/registries.lua"):find('AmmoType.register%("retroraygun:energy_cell", "RetroRayGun.EnergyCell"%)'),
    "munition déclarée")
ok("fini : même rayon (dégâts, précision 90, sons) et mêmes cellules d'énergie que le pistolet à rayons")

for _, b in ipairs({ kit, p54 }) do
    for key, val in b:gmatch("[\n{,]%s*(%w+Sound)%s*=%s*([%w_]+),") do
        if val ~= "null" then assert(sound_exists(val), "son inconnu " .. key .. " = " .. val) end
    end
end
ok("chaque son des deux objets existe (sons du mod ou du jeu : CapGunRevolverDrop, CapGunRevolverBreak…)")

for _, it in ipairs({ { b = kit, id = "RayPistol1954Unfinished" }, { b = p54, id = "RayPistol1954" } }) do
    local icon = assert(param(it.b, "Icon"), "Icon")
    local w, h = png_size(MEDIA .. "/textures/Item_" .. icon .. ".png")
    assert(w == 32 and h == 32, "icône 32 x 32 : " .. icon)
    assert(translated("ItemName", "RetroRayGun." .. it.id), "nom dans chaque langue : " .. it.id)
    assert(translated("Tooltip", param(it.b, "Tooltip")), "infobulle dans chaque langue : " .. it.id)
end
local en = read(TR .. "EN/Tooltip.json"):match('"Tooltip_RRG_RayPistol1954Unfinished"%s*:%s*"(.-)",?\n')
local fr = read(TR .. "FR/Tooltip.json"):match('"Tooltip_RRG_RayPistol1954Unfinished"%s*:%s*"(.-)",?\n')
assert(en and en:find('in pencil: \\"2 amps\\"', 1, true), "infobulle EN : « 2 amps » au crayon")
assert(fr and fr:find("au crayon : « 2 amplis »", 1, true), "infobulle FR : « 2 amplis » au crayon")
-- Le ruban dans les autres langues (CN : « 扬声器 » est le nom chinois du jeu pour Base.Amplifier).
for lang, note in pairs({ ES = '\\"2 amplis\\"', ES_MX = '\\"2 amplis\\"', ES_CL = '\\"2 amplis\\"',
                          AR = '\\"2 amplis\\"', PTBR = '\\"2 amplis\\"', RU = "«2 усилка»", CN = '\\"2个扬声器\\"' }) do
    assert(read(TR .. lang .. "/Tooltip.json"):find(note, 1, true), "infobulle " .. lang .. " : la note du ruban " .. note)
end
for _, f in ipairs({ "ItemName", "Recipes", "Tooltip", "Sandbox", "UI" }) do
    local a = json_keys(TR .. "EN/" .. f .. ".json")
    for _, lang in ipairs(LANGS) do
        local b = json_keys(TR .. lang .. "/" .. f .. ".json")
        for k in pairs(a) do assert(b[k], f .. " : clé absente en " .. lang .. " : " .. k) end
        for k in pairs(b) do assert(a[k], f .. " : clé de " .. lang .. " absente en EN : " .. k) end
    end
end
ok("icônes 32 x 32, noms et infobulles en " .. #LANGS .. " langues ; le ruban dit « 2 amplis » / \"2 amps\" ; mêmes clés que EN partout")

print("== B. La recette et la réparation")
local rec = assert(block(RECIPES, "craftRecipe RRG_FinishRayPistol1954"), "recette RRG_FinishRayPistol1954 absente")
local inputs = assert(block(rec, "inputs"), "inputs")
local outputs = assert(block(rec, "outputs"), "outputs")
assert(inputs:find("item 1 tags%[base:screwdriver%] mode:keep"), "tournevis gardé")
assert(inputs:find("item 1 %[RetroRayGun.RayPistol1954Unfinished%]"), "le jouet inachevé")
assert(inputs:find("item 2 %[Base.Amplifier%] flags%[NoBrokenItems%]"), "2 amplificateurs non cassés")
assert(inputs:find("item 1 %[Base.ElectricWire%]"), "1 fil électrique")
local count = 0
for _ in inputs:gmatch("item %d+") do count = count + 1 end
assert(count == 4, "4 entrées seulement (" .. count .. ")")
assert(outputs:find("item 1 RetroRayGun.RayPistol1954%s*,"), "donne le pistolet fini")
assert(param(rec, "SkillRequired") == "Electricity:2", "Électricité 2")
assert(not rec:find("NeedToBeLearn"), "connue de tous : pas de livre")
assert(translated("Recipes", "RRG_FinishRayPistol1954"), "nom de la recette dans chaque langue")
ok("finir : jouet + 2 Base.Amplifier non cassés + 1 Base.ElectricWire, tournevis gardé, Électricité 2, sans livre")

local refs = 0
for _, txt in ipairs({ RECIPES, FIXING }) do
    for name in txt:gmatch("Base%.([%w_]+)") do
        assert(vanilla_item(name), "objet du jeu inconnu : Base." .. name)
        refs = refs + 1
    end
end
assert(VAN_ITEMS:find("base:screwdriver", 1, true), "tag base:screwdriver dans le jeu")
ok("les " .. refs .. " objets Base.* des recettes et réparations existent dans le jeu (scripts/generated/items)")

local fix = assert(block(FIXING, "fixing Fix RRG_RayPistol1954"), "réparation du pistolet de 1954 absente")
assert(param(fix, "Require") == "RetroRayGun.RayPistol1954", "réparation : le pistolet fini")
local fixers = {}
for f in fix:gmatch("Fixer%s*=%s*([^\n]+)") do fixers[#fixers + 1] = f end
assert(#fixers == 1 and fixers[1]:match("^Base%.Amplifier; Electricity=2,"), "réparation : 1 Amplificateur, Électricité 2 (" .. tostring(fixers[1]) .. ")")
ok("réparation : 1 Amplificateur (Base.Amplifier, sans =N), Électricité 2")

print("== C. Les modèles 3D")
local function read_x(path)
    local txt = read(path)
    local s
    for a, e in txt:gmatch("()%f[%w]Mesh%s+[%w_]*%s*{()") do       -- premier « Mesh » hors des templates
        if not txt:sub(math.max(1, a - 10), a - 1):find("template") then s = e; break end
    end
    local body = txt:sub((assert(s, "pas de Mesh : " .. path)))
    local nums = {}
    for v in body:gmatch("-?%d+%.?%d*[eE]?[-+]?%d*") do nums[#nums + 1] = v end
    local i = 1
    local function nx() local v = tonumber(nums[i]); i = i + 1; return v end
    local nv = nx()
    local V = {}
    for k = 1, nv do V[k] = { nx(), nx(), nx() } end
    local F = {}
    for k = 1, nx() do
        local c = nx(); local f = {}
        for j = 1, c do f[j] = nx() + 1 end
        F[k] = f
    end
    return V, F
end
local function bbox(V)
    local mn, mx = { 1e9, 1e9, 1e9 }, { -1e9, -1e9, -1e9 }
    for _, v in ipairs(V) do for k = 1, 3 do mn[k] = math.min(mn[k], v[k]); mx[k] = math.max(mx[k], v[k]) end end
    return mn, mx
end
local function signed_volume(V, F)
    local vol = 0
    for _, f in ipairs(F) do
        for k = 2, #f - 1 do
            local a, b, c = V[f[1]], V[f[k]], V[f[k + 1]]
            vol = vol + (a[1] * (b[2] * c[3] - b[3] * c[2]) - a[2] * (b[1] * c[3] - b[3] * c[1]) + a[3] * (b[1] * c[2] - b[2] * c[1])) / 6
        end
    end
    return vol
end
local function model(txt, name)
    local b = assert(block(txt, "model " .. name .. "\n"), "model " .. name)
    local m = { mesh = param(b, "mesh"), texture = param(b, "texture"), att = {} }
    for an in b:gmatch("attachment ([%w_]+)") do
        local ab = block(b, "attachment " .. an)
        local o = {}; for v in param(ab, "offset"):gmatch("%S+") do o[#o + 1] = tonumber(v) end
        local r = {}; for v in param(ab, "rotate"):gmatch("%S+") do r[#r + 1] = tonumber(v) end
        m.att[an] = { o = o, r = r }
    end
    return m
end
local M54, MKIT = model(MODELS, "RayPistol1954"), model(MODELS, "RayPistol1954Unfinished")
assert(param(p54, "WeaponSprite") == "RetroRayGun.RayPistol1954", "fini : WeaponSprite")
local meshes = {}
for _, m in ipairs({ M54, MKIT }) do
    local xp = MEDIA .. "/models_X/" .. m.mesh .. ".x"
    assert(exists(MEDIA .. "/textures/" .. m.texture .. ".png"), "texture absente : " .. m.texture)
    local w, h = png_size(MEDIA .. "/textures/" .. m.texture .. ".png")
    assert(w == 128 and h == 128, "texture 128 x 128")
    local V, F = read_x(xp)
    assert(#F <= 936, "budget : " .. #F .. " triangles (936 au plus, comme les armes du jeu)")
    assert(signed_volume(V, F) > 0, "faces dans le même sens que M9_Pistol.x (volume signé positif) : " .. m.mesh)
    meshes[m] = { V = V, F = F }
end
ok("modèles : .x et textures 128 x 128 présents, " .. #meshes[M54].F .. " et " .. #meshes[MKIT].F ..
    " triangles (≤ 936), faces orientées comme le M9 du jeu")

local mn, mx = bbox(meshes[M54].V)
local mu = M54.att.muzzle
assert(mu and near(mu.o[2], mx[2], 0.0006), "muzzle au bout du canon (y " .. tostring(mu and mu.o[2]) .. " / " .. mx[2] .. ")")
assert(near(mu.o[1], 0) and mu.o[3] < 0 and mu.o[3] > mn[3], "muzzle sur l'axe du canon, au-dessus de la crosse")
assert(mu.r[1] == -90 and mu.r[2] == 0 and mu.r[3] == 0, "muzzle tourné comme celui du M9")
local h3 = assert(block(VAN_MODELS, "model Handgun03"), "Handgun03")
local hp = block(h3, "attachment Bip01_Prop2")
local hpo = {}; for v in param(hp, "offset"):gmatch("%S+") do hpo[#hpo + 1] = tonumber(v) end
local hpr = {}; for v in param(hp, "rotate"):gmatch("%S+") do hpr[#hpr + 1] = tonumber(v) end
for k = 1, 3 do
    assert(near(M54.att.Bip01_Prop2.o[k], hpo[k], 1e-6) and near(M54.att.Bip01_Prop2.r[k], hpr[k], 1e-6), "Bip01_Prop2 = celui du M9")
end
-- crosse calée sur celle du M9 : bas de la crosse (z du jeu le plus grand) et son milieu en y
local m9V = read_x(GAME .. "/models_X/weapons/firearm/M9_Pistol.x")
local function grip(V)
    local _, hi = bbox(V)
    local y0, y1 = 1e9, -1e9
    for _, v in ipairs(V) do if v[3] >= hi[3] - 0.012 then y0 = math.min(y0, v[2]); y1 = math.max(y1, v[2]) end end
    return hi[3], (y0 + y1) / 2
end
local gz, gy = grip(meshes[M54].V)
local mz, my = grip(m9V)
assert(near(gz, mz, 0.001) and near(gy, my, 0.0025), string.format("crosse calée sur le M9 (bas %.4f / %.4f, milieu %.4f / %.4f)", gz, mz, gy, my))
ok(string.format("main et canon : Bip01_Prop2 du M9, crosse sur celle du M9 (bas z %.4f, milieu y %.4f), muzzle au bout (y %.4f)", gz, gy, mx[2]))

-- Pose au sol (ItemModelRenderer.init, 42.22.2) : une arme est tournée de rotateXYZ(0, 180°, 90°) puis reçoit
-- l'inverse de son « world » ; un objet normal reçoit seulement l'inverse de son « world ».
-- Matrices 4x4 comme JOML : translation(o) puis rotateXYZ(rx, ry, rz) en degrés.
local function mat_id() return { { 1, 0, 0, 0 }, { 0, 1, 0, 0 }, { 0, 0, 1, 0 }, { 0, 0, 0, 1 } } end
local function mul(a, b)
    local c = {}
    for i = 1, 4 do c[i] = {}; for j = 1, 4 do local s = 0; for k = 1, 4 do s = s + a[i][k] * b[k][j] end; c[i][j] = s end end
    return c
end
local function rot(axis, deg)
    local r, m = math.rad(deg), mat_id()
    local c, s = math.cos(r), math.sin(r)
    if axis == 1 then m[2][2], m[2][3], m[3][2], m[3][3] = c, -s, s, c
    elseif axis == 2 then m[1][1], m[1][3], m[3][1], m[3][3] = c, s, -s, c
    else m[1][1], m[1][2], m[2][1], m[2][2] = c, -s, s, c end
    return m
end
local function rotxyz(r) return mul(mul(rot(1, r[1]), rot(2, r[2])), rot(3, r[3])) end
local function trans(o) local m = mat_id(); m[1][4], m[2][4], m[3][4] = o[1], o[2], o[3]; return m end
local function rigid_inv(m)
    local r = mat_id()
    for i = 1, 3 do for j = 1, 3 do r[i][j] = m[j][i] end end
    for i = 1, 3 do r[i][4] = -(r[i][1] * m[1][4] + r[i][2] * m[2][4] + r[i][3] * m[3][4]) end
    return r
end
local function apply(m, v)
    return { m[1][1] * v[1] + m[1][2] * v[2] + m[1][3] * v[3] + m[1][4],
             m[2][1] * v[1] + m[2][2] * v[2] + m[2][3] * v[3] + m[2][4],
             m[3][1] * v[1] + m[3][2] * v[2] + m[3][3] * v[3] + m[3][4] }
end
local function world_weapon(a) return mul(rotxyz({ 0, 180, 90 }), rigid_inv(mul(trans(a.o), rotxyz(a.r)))) end
local function world_static(a) return rigid_inv(mul(trans(a.o), rotxyz(a.r))) end
local W54, WKIT = world_weapon(M54.att.world), world_static(MKIT.att.world)
local worst = 0
for _, v in ipairs(meshes[MKIT].V) do
    local a, b = apply(W54, v), apply(WKIT, v)
    for k = 1, 3 do worst = math.max(worst, math.abs(a[k] - b[k])) end
end
assert(worst < 1e-5, "l'inachevé doit se coucher comme le fini (écart " .. worst .. ")")
local function floor_check(V, W)
    local lo, right, left = 1e9, nil, nil
    local xmin, xmax = 1e9, -1e9
    for _, v in ipairs(V) do
        local p = apply(W, v)
        lo = math.min(lo, p[2])
        if v[1] < xmin then xmin = v[1]; right = p[2] end
        if v[1] > xmax then xmax = v[1]; left = p[2] end
    end
    return lo, right, left
end
for _, m in ipairs({ M54, MKIT }) do
    local W = (m == M54) and W54 or WKIT
    local lo, right, left = floor_check(meshes[m].V, W)
    assert(lo > -0.0005 and lo < 0.002, "posé sur le sol (y le plus bas " .. lo .. ")")
    assert(right > left, "côté droit (les coupelles) en l'air, côté gauche au sol")
end
-- le Marteau du jeu fait pareil : rotate 180 0 180 et offset x = son x le plus grand
local hammer = block(VAN_MODELS, "model Hammer\n")
assert(hammer and param(block(hammer, "attachment world"), "rotate") == "180.0 0.0 180.0", "Marteau du jeu : world 180 0 180")
ok("au sol : le fini (world 180 0 180, comme le Marteau du jeu) et l'inachevé (world 0 0 90) se couchent pareil, côté droit en l'air, posés sur le sol")

print("== D. L'effet du rayon avec le pistolet de 1954")
local handlers = {}
Events = setmetatable({}, { __index = function(t, k)
    local e = { Add = function(f) handlers[k] = handlers[k] or {}; table.insert(handlers[k], f) end,
                Remove = function(f)
                    for i, g in ipairs(handlers[k] or {}) do if g == f then table.remove(handlers[k], i); return end end
                end }
    rawset(t, k, e)
    return e
end })
-- Copie de la liste : un gestionnaire peut se retirer pendant l'appel (0.5.6, demande au serveur à la première image).
local function fire(ev, ...)
    local list = {}
    for i, f in ipairs(handlers[ev] or {}) do list[i] = f end
    for _, f in ipairs(list) do f(...) end
end
local function count(ev) return #(handlers[ev] or {}) end
getDebug = function() return false end
local CLIENT, SERVER = false, false
isClient = function() return CLIENT end
isServer = function() return SERVER end
ZombRand = function(n) return 0 end
local G = { now = 0 }   -- 0.5.5 : l'heure réelle (getTimestampMs), avancée à chaque image
getTimestampMs = function() return G.now end
SandboxVars = { RetroRayGun = {} }
local scriptItems = {}
local function ScriptItem(min, max)
    local s = { min = min, max = max }
    function s:getMinDamage() return self.min end
    function s:getMaxDamage() return self.max end
    function s:DoParam(p)
        local k, v = p:match("^(%w+) = ([%d.]+)$")
        if k == "MinDamage" then self.min = tonumber(v) elseif k == "MaxDamage" then self.max = tonumber(v) end
    end
    return s
end
scriptItems["RetroRayGun.RayGun"] = ScriptItem(num(ray, "MinDamage"), num(ray, "MaxDamage"))
scriptItems["RetroRayGun.RayPistol1954"] = ScriptItem(num(p54, "MinDamage"), num(p54, "MaxDamage"))
ScriptManager = { instance = { getItem = function(_, t) return scriptItems[t] end } }
instanceof = function(o, c) return type(o) == "table" and o.class == c end
local function float(v) return (string.unpack("f", string.pack("f", v))) end

local player = { class = "IsoPlayer", k = 0 }
function player:getZombieKills() return self.k end
function player:getOnlineID() return 20 end
function player:setZombieKills(v) self.k = v end
function player:isDoShove() return false end -- des tirs seulement (coup de crosse : dev/test_effect.lua)
function player:isAiming() return true end
function player:isLocalPlayer() return true end
local function Zombie(health)
    local z = { class = "IsoZombie", h = float(health), dead = false, md = {} }
    function z:isDead() return self.dead end
    function z:getHealth() return self.h end
    function z:setHealth(v) self.h = float(v); self.sets = (self.sets or 0) + 1 end
    function z:getModData() return self.md end
    function z:hasModData() return true end
    function z:getOnlineID() return 7 end
    function z:isLocal() return not self.remote end
    function z:getAttackedBy() return self.attackedBy end
    function z:setOwner() end
    function z:setOwnerPlayer() end
    function z:Kill() self.killed = (self.killed or 0) + 1; self:die() end
    function z:die() self.h = 0; self.dead = true; fire("OnZombieDead", self) end
    function z:releaseBallisticsTarget() end
    function z:setSkeleton(v) self.skel = v end
    function z:isSkeleton() return self.skel end
    function z:getX() return 10 end
    function z:getY() return 10 end
    function z:getZ() return 0 end
    function z:getEmitter() local zz = self; return { playSound = function(_, s) zz.sound = s end } end
    return z
end
local function weapon(t) return { getFullType = function() return t end } end
local W1954, WRAY, WAXE, WCAP = weapon("RetroRayGun.RayPistol1954"), weapon("RetroRayGun.RayGun"), weapon("Base.Axe"),
    weapon("Base.Revolver_CapGun")
SENT = {}   -- 0.5.4 : commandes envoyées par le serveur (nombre de zombies tués au tueur)
function sendServerCommand(p, module, command, args) table.insert(SENT, { p = p, m = module, c = command, a = args }) end
dofile(MEDIA .. "/lua/shared/RetroRayGun/RRG_Effect.lua")
local RRG = RetroRayGun
local fx = {}
RRG.onSkeletonized = function(z, dis) z.fx = dis; fx[#fx + 1] = z end

local WHERE = { body = 1.0, limb = 0.05, head = 3.0 }
local function hit(z, damage, applied, where, w)
    fire("OnWeaponHitCharacter", player, z, w or W1954, damage)
    if not applied or z.dead then return end
    if CLIENT and z.remote then return end
    z.h = float(z.h - damage * WHERE[where or "body"] * 0.2)
    if z.h < 0 then z.h = 0 end
    if z.h <= 0 then
        player:setZombieKills(player:getZombieKills() + 1)
        if not CLIENT then z:die() end
    end
end
local function tick() fire("OnTick") end

assert(RRG.isRayWeapon(W1954) and RRG.isRayWeapon(WRAY), "les deux armes tirent le rayon")
assert(not RRG.isRayWeapon(WAXE) and not RRG.isRayWeapon(WCAP) and not RRG.isRayWeapon(nil), "les autres non")
assert(not RRG.isRayWeapon(weapon("RetroRayGun.RayPistol1954Unfinished")), "le jouet inachevé ne tire pas")
ok("RRG.isRayWeapon : pistolet à rayons et pistolet de 1954 oui ; hache, pistolet à amorces, jouet inachevé, nil non")

SandboxVars.RetroRayGun.DisintegrateChance = 0
for _, h in ipairs({ 3.8, 1.8, 0.5 }) do
    for _, where in ipairs({ "limb", "body", "head" }) do
        local k = player.k
        local z = Zombie(h)
        hit(z, 0.9, true, where)
        tick()
        assert(z.dead and z.skel == true and z.killed == nil and player.k == k + 1, "un tir tue " .. h .. " " .. where)
    end
end
local b = Zombie(2.87); local before = b:getHealth()
hit(b, 1.2, false); tick()
assert(not b.dead and b:getHealth() == before and not b.skel, "tir ignoré : santé rendue")
local f = Zombie(2.5); hit(f, 1.0, false); tick(); hit(f, 0.8, true, "body", WAXE)
assert(f.md.RRG_rayHit == nil and not f.dead, "achevé à la hache : plus marqué")
ok("un tir du pistolet de 1954 tue (santé 0,5 à 3,8, bras ou jambe, corps, tête), squelette, tué par le jeu ; tir ignoré : santé rendue")

SandboxVars.RetroRayGun.DisintegrateChance = 100
local e = Zombie(3.8); hit(e, 1.0, true, "limb"); tick()
assert(e.dead and e.skel and e.fx == true and e.killed == nil, "désintégration visuelle")
CLIENT = true
local g = Zombie(3.2); g.remote = true
hit(g, 1.0, true, "limb"); tick()
assert(not g.dead and math.abs(g:getHealth() - float(3.2)) < 1e-6 and g.md.RRG_disintegrated == true, "joueur : santé rendue, effet en attente")
g:Kill()
assert(g.dead and g.skel and g.fx == true and g.killed == 1, "joueur : la mort envoyée par le serveur garde l'effet")
CLIENT = false; SERVER = true
local s = Zombie(3.8); hit(s, 1.0, true, "limb"); tick()
assert(s.dead and s.skel and s.killed == nil, "serveur : tué par le jeu")
SERVER = false
ok("désintégration visuelle ; multijoueur : chez un joueur santé rendue puis mort du serveur avec l'effet ; sur le serveur tué par le jeu")

SandboxVars.RetroRayGun.OneHitKill = false
local o = Zombie(3.0); hit(o, 1.2, true, "body"); tick()
assert(o.dead and o.killed == 1 and o.skel and o.fx == true, "option désactivée : désintégration par Kill du mod")
for _, remote in ipairs({ true, false }) do   -- 0.5.7 : le serveur seul, quel que soit le joueur qui contrôle le zombie
    CLIENT = true
    local r = Zombie(2.0); r.remote = remote; hit(r, 1.0, true); tick()
    assert(r.killed == nil and not r.dead, "option désactivée : pas de Kill chez un joueur")
    CLIENT = false; SERVER = true
    r = Zombie(2.0); r.remote = remote; hit(r, 1.0, true); tick()
    assert(r.killed == 1 and r.dead, "option désactivée : désintégration par le serveur")
    SERVER = false
end
SandboxVars.RetroRayGun.OneHitKill = nil
SandboxVars.RetroRayGun.DisintegrateChance = 0
ok("option « Un tir tue » désactivée : désintégration en solo et par le serveur, jamais chez un joueur, comme le pistolet à rayons")

SandboxVars.RetroRayGun.DamageMultiplier = 2.0
fire("OnInitGlobalModData")
local s54, sray = scriptItems["RetroRayGun.RayPistol1954"], scriptItems["RetroRayGun.RayGun"]
assert(near(s54.min, num(p54, "MinDamage") * 2, 1e-3) and near(s54.max, num(p54, "MaxDamage") * 2, 1e-3), "multiplicateur : script du 1954")
assert(near(sray.min, num(ray, "MinDamage") * 2, 1e-3), "multiplicateur : script du pistolet à rayons")
fire("OnGameStart")
assert(near(s54.min, num(p54, "MinDamage") * 2, 1e-3), "multiplicateur appliqué une seule fois")
local held = { hc = 50, min = 0, max = 0 }
function held:getFullType() return "RetroRayGun.RayPistol1954" end
function held:getHitChance() return self.hc end
function held:setHitChance(v) self.hc = v end
function held:setMinDamage(v) self.min = v end
function held:setMaxDamage(v) self.max = v end
fire("OnEquipPrimary", player, held)
assert(held.hc == num(p54, "HitChance") and held.hc == RRG.HIT_CHANCE, "précision 90 en main")
assert(near(held.min, num(p54, "MinDamage") * 2, 1e-3) and near(held.max, num(p54, "MaxDamage") * 2, 1e-3), "dégâts × 2 en main")
local other = { getFullType = function() return "Base.Pistol" end, setHitChance = function() error("pas une arme à rayon") end }
fire("OnEquipPrimary", player, other)

-- 0.5.6 : un pistolet déjà en main quand le joueur arrive dans la partie ne passe pas par OnEquipPrimary, ni dans son
-- jeu ni sur le serveur (essai du 17/12/2026, serveur dédié, après une reconnexion). Le jeu du joueur se met à jour
-- et demande au serveur d'en faire autant ; en solo, rien n'est envoyé.
local function oldGun(fullType)
    local g = { hc = 50, min = 0, max = 0 }
    function g:getFullType() return fullType end
    function g:getHitChance() return self.hc end
    function g:setHitChance(v) self.hc = v end
    function g:setMinDamage(v) self.min = v end
    function g:setMaxDamage(v) self.max = v end
    return g
end
local function updated(g, item)
    return g.hc == RRG.HIT_CHANCE and near(g.min, num(item, "MinDamage") * 2, 1e-3) and near(g.max, num(item, "MaxDamage") * 2, 1e-3)
end
local sent = {}
sendClientCommand = function(p, module, command, args) table.insert(sent, { p = p, module = module, command = command }) end
local arriving = { held = oldGun("RetroRayGun.RayGun") }
function arriving:getPrimaryHandItem() return self.held end
local ticks = count("OnTick")
fire("OnCreatePlayer", 0, arriving)
assert(updated(arriving.held, ray) and #sent == 0 and count("OnTick") == ticks, "solo : pistolet déjà en main mis à jour, rien envoyé")
CLIENT = true
arriving.held = oldGun("RetroRayGun.RayPistol1954")
fire("OnCreatePlayer", 0, arriving)
assert(updated(arriving.held, p54), "joueur : pistolet de 1954 déjà en main mis à jour dans son jeu")
-- Envoyée pendant le chargement, la demande n'arrivait pas au serveur (essai du 17/12/2026) : elle part à la
-- première image du jeu, une seule fois.
assert(#sent == 0 and count("OnTick") == ticks + 1, "joueur : rien d'envoyé pendant le chargement")
fire("OnTick")
assert(#sent == 1 and sent[1].p == arriving and sent[1].module == "RetroRayGun" and sent[1].command == RRG.CMD_REFRESH,
    "joueur : le serveur est prévenu à la première image")
fire("OnTick"); fire("OnTick")
assert(#sent == 1 and count("OnTick") == ticks, "joueur : une seule demande, puis plus rien à chaque image")
CLIENT = false; SERVER = true
arriving.held = oldGun("RetroRayGun.RayGun")
fire("OnClientCommand", "RetroRayGun", "autre", arriving, {})
assert(arriving.held.hc == 50, "serveur : une autre commande ne change rien")
fire("OnClientCommand", "RetroRayGun", sent[1].command, arriving, {})
assert(updated(arriving.held, ray), "serveur : le pistolet en main de ce joueur mis à jour")
arriving.held = nil
fire("OnClientCommand", "RetroRayGun", sent[1].command, arriving, {})
arriving.held = other
fire("OnClientCommand", "RetroRayGun", sent[1].command, arriving, {})
SERVER = false
SandboxVars.RetroRayGun.DamageMultiplier = nil
ok("multiplicateur de dégâts : scripts des deux armes (une fois), pistolet de 1954 mis à jour en main (précision 90, dégâts) ; autre arme intacte ; "
    .. "déjà en main à l'arrivée (0.5.6) : solo, joueur (+ commande au serveur), serveur ; mains vides ou autre arme sans effet")

print("== E. L'éclair vert du tir")
local lights = 0
getTimestampMs = function() return 1000 end
IsoLightSource = { new = function(x, y, z, r, g2, b2, rad) return { x = x } end }
local cell = { addLamppost = function() lights = lights + 1 end, removeLamppost = function() lights = lights - 1 end }
getCell = function() return cell end
dofile(MEDIA .. "/lua/client/RetroRayGun/RRG_ClientFX.lua")
local shooter = { getX = function() return 5 end, getY = function() return 5 end, getZ = function() return 0 end }
fire("OnWeaponSwingHitPoint", shooter, W1954)
assert(lights == 1, "éclair pour le pistolet de 1954")
fire("OnWeaponSwingHitPoint", shooter, WCAP)
fire("OnWeaponSwingHitPoint", { getX = function() return 50 end, getY = function() return 50 end, getZ = function() return 0 end }, WAXE)
assert(lights == 1, "pas d'éclair pour une autre arme")
getTimestampMs = function() return 5000 end
tick()
assert(lights == 0, "éclair éteint")
-- Le tir d'un autre joueur (0.5.2) : OnWeaponSwing. Pas d'éclair s'il ne vise pas, s'il pousse en visant (0.5.7), avec
-- une autre arme, ni pour le joueur de ce jeu (il a déjà le sien).
local later = 5000
local function swing(aim, shove, isLocal, weapon)
    later = later + 1000; getTimestampMs = function() return later end
    tick()                                               -- l'éclair d'avant s'éteint
    assert(lights == 0, "éclair d'avant éteint")
    fire("OnWeaponSwing", { class = "IsoPlayer", getX = function() return 5 end, getY = function() return 5 end,
        getZ = function() return 0 end, isAiming = function() return aim end, isDoShove = function() return shove end,
        isLocalPlayer = function() return isLocal end }, weapon)
    return lights
end
for _, w in ipairs({ W1954, WRAY }) do
    assert(swing(true, false, false, w) == 1, "éclair du tir d'un autre joueur")
    assert(swing(true, true, false, w) == 0, "un autre joueur pousse en visant : pas de tir, pas d'éclair")
    assert(swing(false, false, false, w) == 0, "un autre joueur ne vise pas : pas d'éclair")
    assert(swing(true, false, true, w) == 0, "joueur de ce jeu : un seul éclair, celui de OnWeaponSwingHitPoint")
end
assert(swing(true, false, false, WAXE) == 0, "autre arme : pas d'éclair")
getTimestampMs = function() return 5000 end
-- Crépitement de la mort (0.5.1) : émetteur libre du monde à la place du zombie (IsoWorld.getFreeEmitter(x, y, z),
-- qui pose setPlayRemoteEvents(false)) et playSoundImpl(nom, false, nil), qui reste chez ce joueur
-- (FMODSoundEmitter.playSoundImpl -> playClip, aucun paquet). zombie:getEmitter():playSound (z.sound ci-dessous)
-- envoie un paquet PlaySound que le serveur relaie aux joueurs proches (PlaySoundPacket.processServer) : chacun
-- joue déjà le sien en recevant la mort du zombie, on l'entendait donc deux fois à deux.
local played = {}
getWorld = function()
    return { getFreeEmitter = function(_, x, y, z)
        if SERVER then error("getFreeEmitter sur un serveur", 2) end
        if type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
            error("getFreeEmitter(x, y, z) attendu : sans place, le son part de l'ancienne place de l'émetteur", 2)
        end
        return { playSoundImpl = function(_, name, doWorld, parent)
            if doWorld ~= false or parent ~= nil then error("playSoundImpl(nom, false, nil) attendu (son local)", 2) end
            played[#played + 1] = { name = name, x = x, y = y, z = z }
            return 1
        end }
    end }
end
local zs = Zombie(1); RRG.onSkeletonized(zs, true)
assert(#played == 1 and played[1].name == "RRG_Disintegrate", "son de la mort chez un joueur")
SERVER = true
local zs2 = Zombie(1); RRG.onSkeletonized(zs2, true)
assert(zs2.sound == nil and #played == 1, "rien sur un serveur")
SERVER = false
ok("éclair vert au tir du pistolet de 1954 (pas pour une autre arme), éteint ensuite ; son de la mort chez un joueur, rien sur un serveur")

-- À deux joueurs proches, chez l'un d'eux (même chose chez l'autre) : le zombie tué au rayon par l'une ou l'autre
-- arme meurt chez lui par la mort envoyée par le serveur (DeadCharacterPacket -> Kill -> OnZombieDead), il joue son
-- crépitement une fois, à la place du zombie, et n'envoie rien aux autres.
assert(sound_exists("RRG_Disintegrate"), "le son RRG_Disintegrate existe (RRG_Sounds.txt)")
-- 0.5.9 : le jeu affaiblit un son à partir de distanceMin (10 par défaut) : réglé à 10 cases ou moins sans lui, il
-- arrivait à pleine puissance à n'importe quelle distance
do
    local clips = 0
    for clip in SOUNDS:gmatch("clip%s*(%b{})") do
        local function v(k) return tonumber(clip:match(k .. "%s*=%s*([%d%.]+)")) end
        clips = clips + 1
        assert(v("distanceMax") > (v("distanceMin") or 10), "portée : distanceMin manque à " .. tostring(clip:match("file%s*=%s*([^,]+)")))
    end
    assert(clips >= 12, "sons du mod lus : " .. clips)
end
CLIENT = true
for _, w in ipairs({ W1954, WRAY }) do
    played = {}
    local z = Zombie(3.0); z.remote = true
    hit(z, 1.0, true, "limb", w); tick()
    assert(#played == 0, "rien avant la mort envoyée par le serveur")
    z:Kill()
    assert(z.dead and z.skel, "squelette à la mort réseau")
    assert(z.sound == nil, "crépitement relayé aux autres joueurs (zombie:getEmitter():playSound) : entendu deux fois à deux")
    assert(#played == 1 and played[1].name == "RRG_Disintegrate", "un seul crépitement, joué chez ce joueur")
    assert(played[1].x == z:getX() and played[1].y == z:getY() and played[1].z == z:getZ(), "crépitement à la place du zombie")
end
CLIENT = false
ok("multijoueur : crépitement de la mort joué chez chaque joueur pour lui seul (émetteur libre, playSoundImpl), rien d'envoyé, pour les deux armes")

print("== F. Le butin")
-- le fichier du jeu cite des tables d'autres fichiers (ClutterTables.DeskJunk, BagsAndContainers…) : pendant sa
-- lecture, une globale inconnue est une table vide qui se remplit à la demande
local function auto() return setmetatable({}, { __index = function(t, k) local v = auto(); rawset(t, k, v); return v end }) end
setmetatable(_G, { __index = function(t, k) if type(k) == "string" and k:match("^%u") then local v = auto(); rawset(t, k, v); return v end end })
dofile(GAME .. "/lua/server/Items/ProceduralDistributions.lua")
setmetatable(_G, nil)
local L = ProceduralDistributions.list
require = function() end
ItemPickerJava = { parsed = 0, Parse = function(self) ItemPickerJava.parsed = ItemPickerJava.parsed + 1 end }
local printed = {}
local realprint = print
print = function(s) printed[#printed + 1] = tostring(s) end
dofile(MEDIA .. "/lua/server/RetroRayGun/RRG_Loot.lua")
fire("OnPreDistributionMerge")
print = realprint
for _, line in ipairs(printed) do assert(not line:find("not found"), "liste de butin inconnue du jeu : " .. line) end
local function entries(fullType)
    local t, c = {}, 0
    for name, list in pairs(L) do
        local items = list.items or {}
        for i = 1, #items - 1, 2 do
            if items[i] == fullType then t[name] = (t[name] or 0) + items[i + 1]; c = c + 1 end
        end
    end
    return t, c
end
local WANT = { Antiques = 0.6, CrateToys = 0.4, PawnShopCases = 0.3, ComicStoreCounter = 0.1 }
local got, c = entries("RetroRayGun.RayPistol1954Unfinished")
local nwant = 0
for name, w in pairs(WANT) do
    nwant = nwant + 1
    assert(got[name] and near(got[name], w, 1e-9), "butin : " .. name .. " poids " .. w .. " (trouvé " .. tostring(got[name]) .. ")")
end
assert(c == nwant, "butin : " .. c .. " entrées pour le jouet, " .. nwant .. " attendues")
local _, cfin = entries("RetroRayGun.RayPistol1954")
assert(cfin == 0, "le pistolet fini ne se trouve jamais : on le finit")
local DIST = read(GAME .. "/lua/server/Items/Distributions.lua")
for name in pairs(WANT) do
    assert(DIST:find('name="' .. name .. '"', 1, true), "liste tirée par aucune pièce : " .. name)
end
local _, cray = entries("RetroRayGun.RayGun")
assert(cray == 5, "le butin du pistolet à rayons ne change pas (" .. cray .. ")")
ok("butin du jouet : Antiques 0,6, CrateToys 0,4, PawnShopCases 0,3, ComicStoreCounter 0,1 (listes du jeu, tirées par des pièces) ; jamais le fini")

SandboxVars.RetroRayGun.LootMultiplier = 2
CLIENT = true
fire("OnInitGlobalModData")
got, c = entries("RetroRayGun.RayPistol1954Unfinished")
assert(c == nwant and near(got.Antiques, 1.2, 1e-9), "multiplicateur 2 : poids doublés, sans doublon")
assert(ItemPickerJava.parsed == 0, "chez un joueur : pas de ItemPickerJava.Parse")
CLIENT = false; SERVER = true
SandboxVars.RetroRayGun.LootMultiplier = 0
fire("OnInitGlobalModData")
_, c = entries("RetroRayGun.RayPistol1954Unfinished")
assert(c == 0 and ItemPickerJava.parsed == 1, "multiplicateur 0 : plus rien ; le serveur relit le butin")
-- 0.5.7 : l'option changée sur un serveur en marche
SandboxVars.RetroRayGun.LootMultiplier = 2
fire("EveryTenMinutes"); fire("EveryTenMinutes")
got, c = entries("RetroRayGun.RayPistol1954Unfinished")
assert(c == nwant and near(got.Antiques, 1.2, 1e-9) and ItemPickerJava.parsed == 2, "option changée en cours de partie : prise en 10 minutes, une relecture")
SandboxVars.RetroRayGun.LootMultiplier = 0
fire("EveryTenMinutes")
SERVER = false
ok("multiplicateur de butin (2 : poids doublés ; 0 : jamais) ; le serveur relit le butin, pas les joueurs")

-- 0.5.7 : la recette du jeu GatherGunpowder détruit tout objet base:ammo et rend de la poudre à canon
local gather = assert(block(read(GAME .. "/scripts/generated/recipes/recipes_ammunition.txt"), "craftRecipe GatherGunpowder"))
assert(gather:find("tags[base:ammo] mode:destroy", 1, true), "la recette de poudre du jeu a changé : à relire")
for name in read(MEDIA .. "/scripts/RetroRayGun/RRG_Items.txt"):gmatch("\n%s*item%s+([%w_]+)") do
    local tags = param(assert(block(read(MEDIA .. "/scripts/RetroRayGun/RRG_Items.txt"), "item " .. name .. "\n")), "Tags") or ""
    assert(not (";" .. tags:gsub("%s", "") .. ";"):find(";base:ammo;", 1, true), name .. " : changé en poudre à canon par la recette du jeu")
end
ItemTag = { AMMO = "base:ammo", SHOTGUN_SHELL = "base:shotgunshell" }
dofile(GAME .. "/lua/server/Items/AcceptItemFunction.lua")
dofile(MEDIA .. "/lua/server/RetroRayGun/RRG_AmmoStrap.lua")
local function thing(fullType, ...)
    local tags = {}
    for _, t in ipairs({ ... }) do tags[t] = true end
    return { getFullType = function() return fullType end, hasTag = function(_, t) return tags[t] == true end }
end
local accepts = AcceptItemFunction.AmmoStrap_Bullets
assert(accepts({}, thing("RetroRayGun.EnergyCell")) == true, "cartouchière : cellule refusée")
assert(accepts({}, thing("Base.Bullets9mm", "base:ammo")) == true, "cartouchière : balles du jeu refusées")
assert(accepts({}, thing("Base.ShotgunShells", "base:ammo", "base:shotgunshell")) == false, "cartouchière : cartouches de fusil acceptées")
assert(accepts({}, thing("RetroRayGun.EnergyCellBox")) == false, "cartouchière : boîte de cellules acceptée")
assert(AcceptItemFunction.AmmoStrap_Shells({}, thing("RetroRayGun.EnergyCell")) == false, "cartouchière à cartouches : cellule acceptée")
ok("cellules : pas changées en poudre à canon par la recette du jeu (étiquette base:ammo) ; la cartouchière du jeu les accepte")

-- 0.5.7 : l'assemblage détruit le pistolet qu'il prend, avec ce qu'il contient : seulement un pistolet déchargé et nu
do
    local asm = assert(block(RECIPES, "craftRecipe RRG_AssembleRayGun"), "recette RRG_AssembleRayGun absente")
    -- le jeu ne cherche le nom court donné par la revue et par la « Recherche d'artisanat » que dans le module Base
    assert(block(assert(block(RECIPES, "module Base"), "module Base absent"), "craftRecipe RRG_AssembleRayGun"),
        "assemblage hors du module Base : ni recherche d'artisanat, ni liste de la revue")
    assert(param(ray, "Researchablerecipes") == "RRG_AssembleRayGun", "pistolet à rayons : recherche d'artisanat absente")
    assert(asm:find("\n%s*OnTest%s*=%s*RetroRayGun%.emptyGun,"), "assemblage : pistolet pas vérifié")
    local tip = assert(asm:match("\n%s*Tooltip%s*=%s*([%w_]+),"), "assemblage : rien n'explique le refus d'un pistolet chargé")
    for dir in sh("ls " .. q(MEDIA .. "/lua/shared/Translate")):gmatch("[^\n]+") do
        assert(read(MEDIA .. "/lua/shared/Translate/" .. dir .. "/Tooltip.json"):find('"' .. tip .. '"', 1, true), "infobulle absente en " .. dir)
    end
    local realInstance = instanceof
    instanceof = function(o, class) return class == "HandWeapon" and o.weapon == true end
    dofile(MEDIA .. "/lua/shared/RetroRayGun/RRG_Recipes.lua")
    local function gun(ammo, chambered, clip, parts, melee)
        return { weapon = true, isRanged = function() return not melee end, getCurrentAmmoCount = function() return ammo end,
            isRoundChambered = function() return chambered end, isContainsClip = function() return clip end,
            getAllWeaponParts = function() return { isEmpty = function() return parts == 0 end } end }
    end
    local test = RetroRayGun.emptyGun
    assert(test(gun(0, false, false, 0)) == true, "pistolet vide refusé")
    assert(not test(gun(3, false, false, 0)), "pistolet avec des balles pris")
    assert(not test(gun(0, true, false, 0)), "pistolet avec une balle dans la chambre pris")
    assert(not test(gun(0, false, true, 0)), "pistolet avec son chargeur pris")
    assert(not test(gun(0, false, false, 1)), "pistolet avec un accessoire pris")
    assert(test(gun(0, false, false, 1, true)) == true and test({}) == true and test(nil) == true, "tournevis ou pièces refusés")
    instanceof = realInstance
end
ok("assemblage : un pistolet chargé, avec chargeur ou accessoire, n'est pas pris ; l'infobulle le dit dans toutes les langues")

print("== G. Limites du Lua du jeu (Kahlua)")
local files = {}
for line in sh("find " .. q(MEDIA) .. " -name '*.lua'"):gmatch("[^\n]+") do files[#files + 1] = line end
assert(#files >= 4, "fichiers Lua du mod")
local function code_and_strings(src)
    -- sépare le code (sans commentaires ni chaînes) et le contenu des chaînes
    local code, strs, i = {}, {}, 1
    while i <= #src do
        local c = src:sub(i, i)
        if src:sub(i, i + 1) == "--" then
            local lvl = src:match("^%-%-%[(=*)%[", i)
            if lvl then
                local e = src:find("]" .. lvl .. "]", i, true); i = (e or #src) + #lvl + 2
            else
                local e = src:find("\n", i, true); i = e or #src + 1
            end
        elseif c == '"' or c == "'" then
            local j = i + 1
            while j <= #src and src:sub(j, j) ~= c do if src:sub(j, j) == "\\" then j = j + 1 end; j = j + 1 end
            strs[#strs + 1] = src:sub(i + 1, j - 1); code[#code + 1] = '""'; i = j + 1
        elseif src:match("^%[=*%[", i) then
            local lvl = src:match("^%[(=*)%[", i)
            local e = src:find("]" .. lvl .. "]", i, true) or #src
            strs[#strs + 1] = src:sub(i, e); code[#code + 1] = '""'; i = e + #lvl + 2
        else
            code[#code + 1] = c; i = i + 1
        end
    end
    return table.concat(code), strs
end
for _, path in ipairs(files) do
    local out = sh("luac -p " .. q(path) .. " 2>&1")
    assert(out == "", "luac -p : " .. out)
    local code, strs = code_and_strings(read(path))
    for _, bad in ipairs({ "%f[%w]goto%f[%W]", "math%.random", "os%.clock", "%f[%w]next%s*%(" }) do
        assert(not code:find(bad), path .. " : interdit en Kahlua : " .. bad)
    end
    for _, s2 in ipairs(strs) do assert(not s2:find("[\128-\255]"), path .. " : accent dans une chaîne Lua : " .. s2) end
end
ok(#files .. " fichiers Lua : luac -p, ni goto, ni math.random, ni os.clock, ni next(), chaînes en ASCII")

-- 0.5.9 : un bruit quand on range l'arme à l'étui et quand on l'en décroche (ISAttachItemHotbar et ISDetachItemHotbar ne
-- jouent rien si l'objet n'en nomme pas ; toutes les armes du jeu en ont un, plus de 300)
do
    local text, seen = read(MEDIA .. "/scripts/RetroRayGun/RRG_Items.txt"), 0
    for _, name in ipairs({ "RayGun", "RayPistol1954" }) do
        local it = assert(block(text, "item " .. name .. "\n"))
        assert(param(it, "AttachmentType") and (param(it, "AttachSound") or ""):find("Attach$") and (param(it, "DetachSound") or ""):find("Detach$"),
            name .. " : muet à l'étui")
        seen = seen + 1
    end
    ok(seen .. " armes : un bruit à l'étui, dans les deux sens")
end

print("test_1954 : " .. n .. " cas OK")
