# B. Un site de crash d'OVNI dans le monde : est-ce faisable ? (Retro Ray Gun, PZ 42.22.2)

Recherche en lecture seule, faite le 29/11/2026. Je n'ai modifié aucun dépôt et je n'ai lancé ni le jeu ni Java.
- **V** = vérifié dans le code du jeu 42.22.2 : le jar (`projectzomboid.jar`, classes extraites et lues avec `jd.py`),
  les fichiers `media/` du jeu, ou les règles déjà prouvées dans `references/multijoueur.md` du skill `pz-mod-docs` (hors dépôt).
  `@n` = position dans le code compilé.
- **D** = déduit du code, à confirmer par un test en jeu.
- Les mods du Workshop sont lus comme des données (§ 6) : ils montrent ce qui se fait, ils ne prouvent rien.

## En bref

| Moyen | Faisable ? | Coût | Multijoueur | Verdict |
|---|---|---|---|---|
| 1. Scène posée en Lua (objets, sol brûlé, caisses, cadavres, zombies en tenue, fumée) | **Oui**, uniquement avec des appels du jeu vérifiés | petit à moyen | le serveur crée, le jeu envoie tout aux joueurs, tout est sauvegardé par le serveur | **base de tout** |
| 2a. Soucoupe en 3D comme **« véhicule » épave** (comme les voitures brûlées) | Oui (V pour le rendu et la création) | moyen | le serveur crée et sauvegarde le véhicule, chaque joueur le voit | **le plus sûr pour une grosse soucoupe** |
| 2b. Soucoupe en 3D comme **objet du monde** (`setSpriteModelName`, nouveauté B42) | Oui en principe (V pour la sauvegarde et l'envoi), rendu d'un grand modèle **D** | petit à moyen | comme un objet posé | à essayer en premier test, très propre si le rendu tient |
| 2c. `Render3DItem` (déjà utilisé par un autre mod du même auteur) | Oui (V) | moyen | dessin local à chaque joueur, rien de sauvegardé | pour les **effets** (traînée dans le ciel, lumières qui tournent), pas pour l'épave |
| 2d. Tuiles dessinées par le mod (pack de tuiles) | Oui, mais avec TileZed + cartes de profondeur B42 | gros | comme des tuiles du jeu | **non** pour l'instant |
| 3. Vraie carte (cellule ajoutée, WorldEd) | Oui techniquement | **très gros** | les joueurs doivent tous avoir la carte ; seulement pour les nouvelles parties | **non : trop lourd** |
| 4. Histoires au hasard du jeu (`RandomizedZoneStory`…) | **Non** pour en créer une nouvelle (écrites en Java) | — | — | on réutilise leur **boîte à outils** (`getRandomizedWorldBase()`) |
| 4. Carte annotée (`StashDescriptions`) | Oui, avec des limites (il faut un bâtiment) | petit | décidé par le serveur | bonus possible |
| 4. Radio (chaîne dynamique, comme l'AEBS) | Oui (V) | petit | la radio tourne sur le serveur | **bonne piste** pour annoncer le crash |
| 5. Événement pendant la partie (éclair, bruit, zombies attirés, fumée) | Oui (V pour l'éclair, le bruit et l'appel des zombies) | moyen | serveur → tous les joueurs | **oui**, c'est ce qui donne vie au lore |

Recommandation (détails au § 7) : **architecture moyenne**. Une scène Lua construite par le serveur, une seule fois par
monde. Une soucoupe 3D : on essaie d'abord en objet du monde, et on passe en « véhicule » épave si le rendu ne tient
pas. Un événement de crash annoncé par un éclair, un grondement et un message radio. Pas de carte ni de tuiles.

---

## 1. Construire la scène en Lua

### 1.1 Les briques, toutes vérifiées

| Brique | Appel Lua | Preuve | En multijoueur |
|---|---|---|---|
| Poser une tuile du jeu sur une case | `local o = IsoObject.new(sq, "sprite", "Nom")` puis `sq:AddTileObject(o)` puis `o:transmitCompleteItemToClients()` | V : c'est le code du jeu `server/Map/MapObjects/MOCampfire.lua:55-61` | serveur. `transmitCompleteItemToClients` envoie l'objet (paquet `AddItemToMap` → `writeToRemoteBuffer` → `IsoObject.save`) aux joueurs proches (`sendToRelative`) |
| Même chose en une ligne | `sq:transmitAddObjectToSquare(o, -1)` | V : `IsoGridSquare.transmitAddObjectToSquare` = `AddTileObject`, puis `transmitCompleteItemToClients` **seulement si `GameServer.server`** | sur un client, l'objet n'existe que chez lui (règle § 3 de multijoueur.md) |
| La boîte à outils des histoires du jeu | `local rwb = getWorld():getRandomizedWorldBase()` | V : `IsoWorld.getRandomizedWorldBase` ; utilisé par le jeu dans `server/RandomizedWorldContent/StoryClutter/StoryClutter_Initialization.lua` | — |
| Poser une tuile « à la façon des histoires » | `rwb:addTileObject(sq, "sprite")` | V : nettoie la case (`cleanSquareForStory`), salit le sol (`dirtStamp`), crée l'objet et, sur le serveur, appelle `transmitAddObjectToSquare` | serveur |
| Cratère de terre | `rwb:dirtBomb(sq)` | V : `cleanSquareAndNeighbors` + `dirtStamp` | serveur (D : le nettoyage n'envoie peut-être rien aux joueurs déjà présents, voir 1.4) |
| Objets au sol (débris, pistolet, cellules) | `sq:AddWorldInventoryItem("RetroRayGun.RayGun", 0.5, 0.5, 0)` ou `rwb:addItemOnGround(sq, "Type")` | V : la forme à 4 arguments mène, sur le serveur, à `IsoWorldInventoryObject.transmitCompleteItemToClients` (`AddWorldInventoryItem(String,F,F,F,Z,Z)@107-120`) | serveur |
| Cadavres en tenue | `RandomizedWorldBase.createRandomDeadBody(sq, IsoDirections.N, n1, n2, "HazardSuit")` (fonction **statique**) ; squelette : `rwb:createSkeletonCorpse(sq)` | V : signatures lues dans la classe | serveur (comme les histoires du jeu, qui ne tournent que si `not GameClient.client`, `IsoChunk.doLoadGridsquare@130`) |
| Zombies en tenue | `addZombiesInOutfit(x, y, z, nombre, "HazardSuit", 50)` ou `rwb:addZombiesOnSquare(nombre, "ArmyCamoGreen", 50, sq)` | V : `LuaManager$GlobalObject.addZombiesInOutfit` ne regarde ni client ni serveur : il crée de vrais zombies là où il tourne | **serveur seulement**, sinon ce sont des fantômes chez un seul joueur |
| Tenues utiles | `HazardSuit`, `ArmyCamoGreen`, `ArmyCamoDesert`, `ArmyInstructor`, `Agent` (costume noir façon « hommes en noir »), `MadScientist`, `Doctor`, `Police_SWAT` | V : noms présents dans `media/clothing/clothing.xml` | — |
| Sang | `rwb:addBloodSplat(sq, n)`, `rwb:addTrailOfBlood(x1, y1, x2, y2, n)` | V : méthodes de `RandomizedWorldBase` | serveur (D pour l'envoi) |
| Fumée sans incendie | `IsoFireManager.StartSmoke(getCell(), sq, true, 100, 500)` | V : sur un client, envoie un paquet au serveur ; le serveur crée | serveur |
| Vrai feu | `IsoFireManager.StartFire(getCell(), sq, true, 100, 500)` | V : le jeu fait le même appel dans `server/ClientCommands.lua:16` | **serveur**. Attention : le feu se propage aux arbres et aux maisons, la fumée est plus sûre |
| Lumière verte la nuit (épave qui luit) | `IsoLightSource.new(x, y, z, r, g, b, rayon)` + `getCell():addLamppost(l)` | V : déjà utilisé par le mod dans `client/RetroRayGun/RRG_ClientFX.lua:27-28` | **locale** : chaque joueur crée la sienne quand il est près du site |
| Retenir que le site existe | `ModData.getOrCreate("RetroRayGun_Crash")` | V : règle § 3 de multijoueur.md (seule la copie du serveur est sauvegardée) | les clients la demandent (`ModData.request`) ou reçoivent un `sendServerCommand` |

Tuiles du jeu utiles (V : noms et propriétés lus dans `media/tile_definitions/newtiledefinitions.tiles.txt`) :

| Rôle dans la scène | Tuiles |
|---|---|
| Sol brûlé, cendres | `floors_burnt_01_0` à `_26` (27 tuiles). Le mod météorite du § 6 prend `_1` pour les cendres et `_8`, `_13`, `_14`, `_15` pour le sol roussi |
| Caisses de l'armée (ce sont des conteneurs) | `location_military_generic_01_0` à `_5` et `_8` à `_13` : « Military Crate », conteneur `militarycrate` |
| Barils de l'armée | `location_military_generic_01_6`, `_7`, `_14`, `_15` |
| Panneaux « zone interdite », « danger », « propriété de l'armée » | `location_military_generic_01_19`, `_20`, `_27`, `_28` (zone interdite) ; `_21`, `_29` (danger) ; `_16`, `_17`, `_24`, `_25` (armée) |
| Barrages autour du site | `construction_01_8`, `_9` (barrage routier) ; `street_decoration_01_26`, `_27` (cônes) ; `_28`, `_29` (blocs de béton) |
| Débris | `d_trash_1_0` à `_25` (déchets) ; `crafted_01_24` à `_32` (fûts métalliques) |
| Voitures cassées, brûlées | scripts `Base.CarNormalBurnt`, `Base.PickUpVanBurnt`, `Base.NormalCarBurntPolice`, `Base.VanBurnt`… (V : `scripts/generated/vehicles/burntAndSmashedVehicles/burntvehicles.txt`), posés par `addVehicleDebug(script, IsoDirections.N, nil, sq)` sur le serveur |

Il n'existe pas de tuile « cratère » ni de pièce de soucoupe dans le jeu. La soucoupe vient donc du mod (§ 2).

### 1.2 Où mettre le site

| Façon | Comment | Pour | Contre |
|---|---|---|---|
| **Liste d'endroits choisis à la main** (6 à 10 clairières, champs, bords de forêt loin des villes) ; le serveur en tire **un par monde** | coordonnées dans le Lua ; tirage au début du monde, gardé dans le ModData | on vérifie chaque endroit à l'avance (pas d'eau, pas de maison, assez de place), on peut dessiner les cartes du README avec `pz_map.py` | il faut choisir les endroits (une petite recherche avec la carte) |
| Au hasard dans une zone du type voulu | `getZone(x, y, 0):getType()` rend le type de zone (« Forest », « DeepForest », « Farm »…) (V : fonction globale `getZone`) | chaque partie est différente | endroits bizarres possibles (au milieu des arbres, sur une route) ; il faut une recherche de place libre |
| Près d'un joueur, au moment de l'événement | à 250-1100 cases d'un joueur dans une direction au hasard (c'est ce que fait le mod météorite du § 6) | « ça tombe près de nous » | risque de tomber dans un lac ou sur un toit : il faut chercher la case libre la plus proche (le mod météorite cherche dans un rayon de 8 cases) |

Pour nettoyer la place avant de poser la scène, il faut enlever les arbres et les buissons. Le jeu offre deux appels :
`RandomizedZoneStoryBase.cleanSquareForStory(sq)` (statique) et `rwb:cleanSquareAndNeighbors(sq)` (V). Pour tester une
case, utiliser `sq:isOutside()`, `sq:getFloor()` et `RandomizedWorldBase.isSquareClear(sq)`. Ce dernier refuse les
escaliers, les arbres et quelques drapeaux (V).

### 1.3 Quand construire (une seule fois par monde)

- `Events.LoadGridsquare` est lancé pour **chaque case** chargée, dans `IsoChunk.doLoadGridsquare@886` (V). Il n'est pas
  dans le bloc « pas un client » (qui finit à `@626`) : il se déclenche **aussi sur les clients**.
- `Events.LoadChunk` est lancé une fois par morceau de carte, à la fin de la même fonction (`@1734`), avec le morceau
  (`IsoChunk`) en paramètre (V). C'est moins coûteux : il suffit de comparer `chunk.wx`/`wy` au site.
- **Le serveur dédié** les reçoit aussi : `ServerMap$ServerCell.RecalcAll2` appelle `IsoChunk.doLoadGridsquare` (V).
- Recette :
  1. Fichier dans `lua/server/`, qui commence par `if isClient() then return end`.
  2. Au début du monde, le serveur choisit le site et le note dans le ModData global (`site = {x, y, z}`, `built = false`).
  3. À chaque `LoadChunk`, si le morceau contient le site, que toutes les cases de la scène existent
     (`getCell():getGridSquare(...)` non nul) et que `built == false`, le serveur construit la scène, puis met
     `built = true`.
  4. En plus, une vérification de secours chaque minute de jeu (`EveryOneMinute`) pour une scène à cheval sur deux
     morceaux. C'est la méthode du mod météorite (§ 6).
- En solo, `LoadGridsquare` se redéclenche à chaque rechargement d'un morceau sauvegardé : le drapeau `built` empêche
  une deuxième scène.

### 1.4 Multijoueur : qui crée, qui voit, qui sauvegarde

| Quoi | Qui le fait | Ce que voient les autres | Sauvegarde |
|---|---|---|---|
| Tuiles, caisses, sol brûlé | serveur | envoyés par `transmitCompleteItemToClients` (V). Un joueur qui arrive plus tard reçoit le morceau de carte avec les objets dedans (le serveur charge le morceau avant de l'envoyer, `PlayerDownloadServer.queueUntilGenerated` : D) | dans les fichiers de carte du serveur |
| Objets au sol | serveur | envoyés (V) | carte |
| Cadavres, zombies | serveur | zombies : synchronisés par le jeu comme tous les zombies du serveur ; cadavres : D (les histoires du jeu les créent au chargement du morceau, côté serveur, et ça marche) | carte |
| Véhicule épave (§ 2a) | serveur (`addVehicleDebug`) | le système des véhicules l'envoie aux joueurs proches (D, même méthode que le jeu dans `server/Vehicles/ProfessionVehicles.lua:26`) | base des véhicules du serveur |
| Fumée, feu | serveur | répliqués (V pour la demande client → serveur) | carte |
| Lumière verte, effets dans le ciel, sons d'ambiance | **chaque joueur** | rien n'est partagé : chacun dessine les siens à partir de la position reçue du serveur | rien |
| « Le site existe, il est fouillé » | ModData du serveur | les clients reçoivent une copie | ModData global du serveur |

Une partie « Héberger » lance un serveur à part : l'hôte est un client comme les autres (règle § 1 de multijoueur.md).
En solo, `sendServerCommand` ne fait rien : il faut appeler directement le code client.

Le risque principal : poser des objets **pendant** qu'un joueur regarde déjà la place, au moment de l'événement. Les
appels qui envoient (`transmit…`) restent alors obligatoires, et les objets nettoyés (arbres) doivent être enlevés avec
`sq:transmitRemoveItemFromSquare(obj)` (V : la méthode existe). Si on attend que le morceau soit chargé par le serveur
avant d'y aller, le problème ne se pose presque pas.

### 1.5 Coût et risques

- **Coût : petit à moyen.** Un fichier Lua serveur d'environ 200 à 300 lignes, une liste d'endroits, des options de
  partie (site activé, jour du crash, nombre de zombies), des traductions. Aucune image ni aucun modèle n'est
  obligatoire si on reste aux tuiles du jeu.
- **Risques :**
  - une scène à cheval sur deux morceaux de carte (d'où la vérification chaque minute) ;
  - une place occupée (arbres, clôture, voiture) ;
  - le feu qui part en incendie de forêt (préférer la fumée) ;
  - une caisse créée après le chargement, qui reste vide ou que le jeu remplit au hasard. Il faut la créer avec
    `obj:createContainersFromSpriteProperties()` (V : la méthode existe), y mettre le butin avec
    `getContainer():AddItem(...)` **avant** `transmitCompleteItemToClients`, puis la marquer « déjà fouillée » (D) ;
  - l'érosion du jeu peut faire repousser de l'herbe sur le site avec les années (D).
- **Si le mod est retiré :** les tuiles du jeu restent, ce qui ne casse rien. Les objets du mod (pistolet, cellules,
  débris) disparaissent des conteneurs.

---

## 2. La soucoupe en 3D

Le Mac de l'utilisateur n'a pas Blender. Le mod sait déjà fabriquer un modèle en Python pur (`make_model.py` →
`RayGun.x`), et un autre mod du même auteur écrit des `.glb`. Le jeu lit les fichiers `.fbx`, `.glb` et `.x`
(V, recherche sur les formats 3D de cet autre mod, § 1). Règles à respecter : un seul maillage, une seule
texture PNG par modèle ; la texture intégrée au fichier est ignorée.

### 2a. Une épave-véhicule (comme les voitures brûlées du jeu)

- Une voiture brûlée du jeu est un **véhicule sans pièces**. Son script ne contient qu'un modèle, une texture, des
  dimensions (`extents`), une masse, une forme physique et deux points d'attelage (V, `burntvehicles.txt`, `CarNormalBurnt`).
- Le mod peut écrire le sien, par exemple `vehicle RRG_SaucerWreck { model { file = RetroRayGun_Saucer, scale = … }
  skin { texture = … } extents = …, physicsChassisShape = …, mass = …, neverSpawnKey = true }`. Il ne faut **pas**
  d'attachment `trailer`/`trailerfront`, pour qu'on ne puisse pas la remorquer : le menu de remorquage cherche ces
  points (V, `client/Vehicles/ISUI/ISVehicleMenu.lua:389`).
- Le serveur la pose avec `addVehicleDebug("RetroRayGun.RRG_SaucerWreck", IsoDirections.N, nil, sq)`. Cette fonction
  crée le véhicule, l'ajoute au monde et à la base des véhicules (V, `LuaManager$GlobalObject.addVehicleDebug`). Le jeu
  fait de même sur le serveur pour ses véhicules uniques, avec un ModData « déjà créé »
  (V, `ProfessionVehicles.lua:18-26`).
- Il ne faut pas mettre l'épave dans les listes d'apparition des véhicules : elle n'apparaît alors jamais ailleurs.
- Si son nom contient « Burnt » ou « Smashed », le jeu propose « Enlever l'épave » au chalumeau (V, `ISVehicleMenu.lua:619`).
  C'est à choisir : en faire une épave démontable, ou la laisser comme un monument.
- **Ce que voit le joueur (V, même recherche, § 2) :**
  - un vrai modèle 3D, redessiné à chaque image (pas d'image mise en cache, donc pas de modèle coupé au bord d'un
    morceau de carte) ;
  - une vraie profondeur, une ombre au sol (`shadowExtents`) et le brouillard ;
  - la lumière vient de la case sous l'épave : elle s'assombrit la nuit (une lampe verte locale la fait luire).
  - Sous un toit : la question ne se pose pas, le site est dehors.
- **Multijoueur :** le serveur crée et sauvegarde l'épave, le jeu l'envoie aux joueurs (D, comme toutes ses épaves).
  Le mod PoolPit pose de la même façon des épaves de voitures au fond des lacs, côté serveur (§ 6).
- **Risques (D) :**
  - un grand bloc physique (une soucoupe de 6 × 6 m) : les joueurs et les zombies le contournent, ce qui est bien ;
  - une voiture qui la percute peut la pousser (masse à mettre très haute) ;
  - le menu mécanique s'ouvre vide ;
  - un compartiment pour le butin (une pièce avec `container`) est possible mais à tester ;
  - si le mod est retiré, le véhicule n'a plus de script : on ne sait pas ce que fait le jeu.

### 2b. Un objet du monde dessiné en 3D (`setSpriteModelName`, nouveauté B42)

- Le B42 dessine certains objets (portes, meubles, radios) en 3D au lieu de leur image : `media/spriteModels.txt`
  associe une tuile à un modèle (V).
- **Deux portes d'entrée pour un mod :**
  - un fichier `spriteModels.txt` dans le dossier du mod, lu par `SpriteModelManager.init` (V ; le mod
    CommunityTilePack le fait, § 6). Il ne sert qu'aux tuiles du mod ou du jeu ;
  - plus simple : **`obj:setSpriteModelName("RetroRayGun.RRG_Saucer")`** sur n'importe quel objet posé
    (V, `IsoObject.setSpriteModelName`).
- Le nom renvoie à un **bloc de script** `spriteModel`, que le jeu sait lire dans les scripts des mods (V : type de
  script `spriteModel` dans `ScriptType`, recherché par `ScriptManager.getSpriteModel`). Ses clés sont `modelScript`,
  `texture`, `translate`, `rotate`, `scale`, `animation` et `animationTime` (V, `SpriteModel.Load`). Exemple :
  ```
  module RetroRayGun {
      spriteModel RRG_Saucer { modelScript = RetroRayGun.SaucerWreck, translate = 0 0 0, rotate = 0 0 0, scale = 1.0, }
  }
  ```
- **Ce qui est prouvé (V) :**
  - au dessin, `IsoObject.render` appelle `renderModel` ; si un modèle existe, il est dessiné **à la place** de
    l'image de la tuile (`IsoObjectModelDrawer.renderMain`) ;
  - la lumière vient de la case (`getLightInfo`) ;
  - le modèle devient transparent comme les objets du jeu (fondu des murs et toits) et peut être surligné au survol ;
  - `IsoObject.save` écrit `spriteModelName` (drapeau 8192). Le nom est donc **sauvegardé** et **envoyé** aux joueurs
    par `transmitCompleteItemToClients` (qui passe par `save`) ;
  - cela ne marche qu'avec le moteur de rendu B42 (`PerformanceSettings.fboRenderChunk`, qui est le réglage normal).
- **Idée :** poser une caisse de l'armée (`location_military_generic_01_0`, un conteneur) et lui donner le modèle de la
  soucoupe. La soucoupe **est** alors le conteneur où l'on trouve le pistolet. Si le mod est retiré, on revoit
  simplement une caisse : rien ne casse.
- **Ce qui n'est pas prouvé (D) :**
  - aucun code du jeu n'utilise `setSpriteModelName` depuis le Lua ;
  - les modèles du jeu dessinés ainsi tiennent sur une case. Un modèle de 5 ou 6 cases accroché à une seule case
    risque d'être coupé au bord du morceau de carte (ces objets sont dessinés dans une image mise en cache par
    morceau) ou mal trié avec les tuiles voisines. Pour éviter cela, on peut découper la soucoupe en **morceaux d'une
    case**, un objet par case, ce qui donne aussi la collision ;
  - seule la tuile d'accroche bloque le passage.
- **Premier test conseillé :** une caisse et un modèle simple, en mode debug, de jour, de nuit, au bord d'un morceau de
  carte, en multijoueur avec deux ordinateurs.

### 2c. `Render3DItem` (déjà utilisé par un autre mod du même auteur)

- `Render3DItem(objet, case, x, y, z, rotation)` appelé dans `Events.RenderOpaqueObjectsInWorld` dessine le modèle
  d'un objet caché, n'importe où, à chaque image (V, recherche sur les formats 3D, § 3, option 1).
- C'est un dessin **local** : rien n'est sauvegardé ni partagé. Il faut l'option « objets au sol en 3D » ; sinon le jeu
  dessine une icône 2D. Seule la rotation horizontale se dessine sûrement en 3D.
- **Utile pour :** la traînée verte qui traverse le ciel pendant l'événement, une soucoupe « mère » qui passe au loin,
  des lumières qui tournent sur l'épave.
- **Pas pour l'épave elle-même :** elle doit exister pour tout le monde et rester dans la sauvegarde.

### 2d. Débris : de vrais objets avec un modèle au sol

- Des objets du mod (« fragment de coque », « cellule fissurée », « plaque gravée ») avec un `WorldStaticModel`,
  posés au sol par `AddWorldInventoryItem`. Le joueur les voit en 3D et peut **les ramasser**, ce qui sert le lore et
  peut servir de matière pour une recette.
- Le mod fait déjà ainsi pour ses cellules (modèle `Base.Battery`, texture du mod).
- C'est dessiné dans l'image du morceau de carte (V, recherche sur les formats 3D, § 2) : bien pour des petites pièces.

### 2e. Des tuiles dessinées par le mod

- Possible : `mod.info` accepte `pack=` et `tiledef=` (V, `ChooseGameInfo`). Plysken Solar Revolution et
  CommunityTilePack le font en B42 (§ 6).
- Mais il faut TileZed pour fabriquer le `.pack` et le `.tiles`. Le B42 demande en plus des cartes de profondeur
  (`depthmaps/`, `tileDepthTextureAssignments.txt`, `tileGeometry.txt`, vus dans CommunityTilePack).
- Le numéro de `tiledef` doit être unique parmi tous les mods. Si le mod est retiré, les tuiles disparaissent du monde.
- **Non pour l'instant :** les modèles 3D (2a, 2b, 2d) donnent un meilleur résultat sans ces outils.

### Ce que voit le joueur, selon le moyen

| | 2a véhicule | 2b objet 3D | 2c Render3DItem | 2d débris au sol | Tuiles du jeu seules |
|---|---|---|---|---|---|
| Vrai volume 3D | oui | oui | oui | oui (petit) | non (images) |
| De nuit | sombre comme sa case, plus la lampe verte locale | idem | lumière de la case passée | idem | idem |
| Brouillard | oui | oui (D) | oui | oui | oui |
| Bâtiment proche, toit | n'arrive pas (site dehors) | fondu comme les objets du jeu (V) | à gérer | — | — |
| Grand modèle | sans problème (V) | **D** (coupe possible) | sans problème | — | — |
| Pareil pour tous les joueurs | oui (serveur) | oui (serveur) | **non** (local, mais même place) | oui | oui |
| Sauvegardé | oui (véhicules) | oui (carte) | non | oui (carte) | oui |
| Mod retiré | **D** | redevient une caisse | disparaît | objets supprimés | reste |

---

## 3. Une vraie carte ajoutée par le mod

- **Possible :** `mod.info` accepte `lots=` (V) et le dossier `media/maps/<NomDeCarte>/` contient les cellules
  (`.lotheader`, `.lotpack`, `map.info`, `objects.lua`). Le mod [B42] PROJECT RV Interior le fait : 40 cellules
  (87-96 × 46-49, loin de la carte du jeu), 18 Mo, `map.info` avec `lots=Muldraugh, KY` et `fixed2x=true` (§ 6).
- **Outils :** il faut WorldEd et TileZed pour le B42, sous Windows. L'équipe du jeu a annoncé la sortie de ses outils
  de cartographie B42 après la version 42.20 (juillet 2026, [blog du jeu](https://projectzomboid.com/blog/news/2026/07/build-42-stable-plans/)) ;
  ma recherche n'a pas trouvé de date de sortie confirmée.
- **Limites :**
  - une cellule modifiée ne change que les morceaux pas encore créés dans une sauvegarde. En pratique, il faut une
    nouvelle partie ;
  - en multijoueur, le serveur doit déclarer la carte (`Map=` dans les réglages du serveur) et chaque joueur doit
    avoir les fichiers ;
  - les cartes ne s'empilent pas bien avec les autres mods de carte.
- **Verdict : trop lourd.** Ce serait des semaines d'apprentissage d'outils absents du Mac, pour un résultat qu'une
  scène Lua (§ 1) obtient en grande partie. À garder seulement pour un « laboratoire secret » complet, plus tard.

---

## 4. Les systèmes d'histoires du jeu

### 4.1 Histoires au hasard (`RandomizedZoneStory`, `RandomizedVehicleStory`, `RandomizedBuilding`)

- **Toutes écrites en Java** : `RZSBurntWreck`, `RVSCarCrash`, `RBBurnt`… (V, dossier `zombie/randomizedWorld/`).
- La liste est **écrite en dur** dans `IsoWorld.init` (`new RBSafehouse`, `new RBBurnt`… puis `randomizedZoneList`,
  `randomizedVehicleStoryList`) (V).
- Le tirage se fait dans `RandomizedZoneStoryBase.doRandomStory`, qui parcourt `getRandomizedZoneList()` (V).
- Le Lua peut appeler ces classes : elles sont exposées dans `LuaManager$Exposer`, et `getWorld():getRandomizedZoneList()`
  rend la liste. Mais **Lua ne peut pas créer une nouvelle classe Java** : on ne peut donc pas ajouter une histoire
  « crash d'OVNI » au tirage du jeu.
- Aucune de ces classes ne lance un événement Lua quand elle crée une histoire. Elles n'appellent que quelques
  fonctions Lua précises du jeu : objets posés (`RandomizedBuildingBase.addWorldItem`) et véhicule de métier
  (`RVSRegionalProfessionVehicle.spawnElement`) (V).
- **Ce qu'on garde :** leur **boîte à outils**, `getWorld():getRandomizedWorldBase()` (§ 1.1). C'est le même code que
  les histoires du jeu, utilisable directement depuis le Lua du mod. L'histoire `RZSBurntWreck` (épave brûlée en forêt
  avec des bouteilles autour, V) montre le genre de scène que le jeu fait déjà.
- **Pas une piste non plus :** les « prefabs » de génération du monde (`lua/server/WorldGen/prefabs/`, lus par
  `WorldGenReader`). Ils ne servent qu'aux morceaux générés par le jeu ; le jeu de base ne s'en sert que pour des routes.

### 4.2 Cartes annotées et cachettes (`StashDescriptions`)

- Un mod ajoute une carte annotée en Lua avec `StashUtil.newStash(nom, "Map", "Base.MuldraughMap", "Stash_AnnotedMap")`,
  puis `addStamp(...)` pour les symboles et les textes (V, `shared/StashDescriptions/StashUtil.lua`). La table
  `StashDescriptions` est lue par `StashSystem.initAllStashes` (V).
- La carte est tirée quand une carte de ce type apparaît dans le butin (`ItemPickerJava.doRollItemInternal` →
  `StashSystem.checkStashItem`). Ce choix ne se fait **jamais sur un client** (`checkStashItem@0` : retour si
  `GameClient.client`), donc c'est bien pour le multijoueur (V).
- **Limite (V, `checkStashItem@206-322`) :** `buildingX`/`buildingY` doivent tomber dans une pièce d'un **bâtiment pas
  encore visité**. Les symboles, eux, peuvent être n'importe où (`doStashItem` les dessine aux coordonnées données).
  Donc : une ferme près du crash sert de « cachette » (par exemple les notes d'un témoin, avec `spawnTable`), et la
  carte entoure le site du crash dans le champ à côté.
- Les cachettes sont des tables fixes. Avec une liste d'endroits fixes, on écrit une carte par endroit. Avec un site au
  hasard, cela ne marche pas (D : les cachettes sont lues au lancement, avant que le site soit choisi).
- Autre solution, plus simple : une **note** ou un **rapport militaire** (objet du mod) trouvé sur un cadavre du site
  ou dans une base de l'armée, qui nomme le lieu (« la ferme près de la route 40 »). Pas besoin d'écrire sur la carte.

### 4.3 La radio

- Les chaînes « dynamiques » sont écrites en Lua : `server/radio/ISDynamicRadio.lua` remplit `DynamicRadio.channels`
  et crée `DynamicRadioChannel.new(nom, fréquence, catégorie, uuid)` à l'événement `OnLoadRadioScripts`. Chaque heure,
  les `DynamicRadio.scripts` reçoivent `OnEveryHour(chaîne, …)` (V).
- Le système d'urgence AEBS (`ISWeatherChannel.lua`) construit ses messages avec `RadioBroadCast.new(...)`,
  `bc:AddRadioLine(RadioLine.new(texte, r, g, b))` et `chaîne:setAiringBroadcast(bc)`. Il a déjà une ligne
  « hélicoptère » (`AEBS_Choppah`) (V).
- Un mod peut donc ajouter une **chaîne militaire ou radioamateur**, par exemple « … objet non identifié tombé au
  nord de Muldraugh … ne vous approchez pas … ». Il peut aussi glisser une ligne dans l'AEBS les jours qui suivent
  le crash (D : il faudrait envelopper `WeatherChannel.FillBroadcast`, ce qui touche au code du jeu ; une chaîne à
  part est plus propre).
- **Multijoueur :** en mode client, `ZomboidRadio.Init` demande les données au serveur et ne fait pas tourner les
  scripts (V, `@57-65` : `GameMode.Client` → `sendRadioServerDataRequest`). La radio tourne sur le serveur ; les
  joueurs reçoivent ce qui est diffusé. Le texte passe par les traductions (FR/EN), comme `getText("AEBS_Intro")`.
- Les catégories possibles sont `Radio`, `Television`, `Military`, `Amateur`, `Bandit`, `Emergency` et `Other` (V).
  L'`uuid` doit rester fixe d'une version du mod à l'autre.

---

## 5. Le crash comme événement pendant la partie

### 5.1 Le déroulé et ses appels

| Étape | Appel | Preuve | Qui |
|---|---|---|---|
| Choisir le moment (un jour fixé par une option, ou au hasard la nuit) | `Events.EveryHours` + `getGameTime():getTimeOfDay()` | V (le jeu et le mod s'en servent) | serveur |
| Éclair + grondement de tonnerre retardé selon la distance | `getClimateManager():getThunderStorm():triggerThunderEvent(x, y, true, true, true)` | V : sur le serveur, envoie l'événement à tous (`transmitClimatePacket`) ; en solo, le joue ; **ne fait rien sur un client** (`ThunderStorm.triggerThunderEvent@0-80`) | serveur |
| Gros boum au point d'impact | `playServerSound("RRG_CrashBoom", sq)` | V : `GameServer.PlayWorldSoundServer` | serveur (en solo : `getSoundManager()` côté client) |
| Attirer les zombies | `getWorldSoundManager():addSound(nil, x, y, 0, rayon, volume)` | V : sur le serveur, envoyé aux clients (`GameServer.sendWorldSound`) ; sur un client, envoyé au serveur. L'hélicoptère du jeu fait pareil (`Helicopter.update@876`) | serveur |
| Fumée sur le site | `IsoFireManager.StartSmoke(...)` sur 2-3 cases | V | serveur |
| Le site apparaît | « en attente » dans le ModData, puis construit au chargement de la place (§ 1.3) | V (événements) | serveur |
| Traînée verte dans le ciel, lueur | `sendServerCommand("RetroRayGun", "crash", {x=…, y=…})` → chaque client : `Render3DItem` d'un modèle lumineux qui file 2-3 s, ou une image 2D, plus un `IsoLightSource` vert | V pour les appels, D pour le rendu | chaque joueur |
| Indice de direction | client : petit texte au-dessus du joueur (« une lueur verte au nord-est ») calculé de sa position vers le site ; ou une flèche `getWorldMarkers():addDirectionArrow(joueur, x, y, z, texture, r, g, b, a)` pendant quelques minutes | V : le jeu l'utilise dans `client/DebugUIs/ISSpawnHordeUI.lua:407` | chaque joueur |
| Annonce radio les heures suivantes | chaîne dynamique (§ 4.3) | V | serveur |

### 5.2 Comment le joueur trouve le site

1. Il **voit** l'éclair et **entend** le grondement, qui arrive plus tard s'il est loin. Le son a une direction.
2. Il lit un **texte de direction** juste après, ou suit une flèche pendant quelques minutes (option de partie
   « aide à trouver le site »).
3. Il entend un **message radio** qui nomme une ville ou une route proche.
4. Sur place, il voit une colonne de fumée, un cordon de l'armée (barrages, panneaux « zone interdite »), des zombies
   en combinaison et en treillis, et l'épave qui luit en vert la nuit.
5. Plus tard (option), une **carte annotée** ou un **rapport militaire** mène à d'autres sites, ou au laboratoire où
   l'armée a emporté les « autres » pistolets. Cela relie le lore au butin actuel (laboratoires, armurerie de l'armée).

### 5.3 Risques

- Le site peut tomber dans un endroit déjà visité et chargé : la scène se construit sous les yeux du joueur. Il faut
  alors les appels qui envoient (§ 1.4), et c'est à tester.
- Le bruit attire une horde : c'est voulu, mais il faut le régler (rayon et volume en option).
- Plusieurs joueurs loin les uns des autres : l'éclair et le son sont envoyés à tous (V). L'indice de direction est
  calculé par chaque joueur pour lui-même.
- Limite de 300 paquets par seconde (règle § 2) : l'événement envoie moins de 10 messages, ce n'est pas un souci.

---

## 6. Mods du Workshop installés qui posent des scènes ou des structures

Lus en lecture seule, comme des données (copies locales dans `~/Library/Application Support/Steam/steamapps/workshop/content/108600/`).

| ID Workshop | Mod | Ce qu'il fait | Comment |
|---|---|---|---|
| 3813908957 | Project Viewpoint: True Weathers (sous-mod « Gameplay ») | **Météorites** : la nuit, de temps en temps, une météorite tombe à 250-1100 cases d'un joueur ; un petit cratère fumant apparaît avec la météorite (objet en fer) | `server/TWGameplay/TWG_Meteorite.lua` : `if isClient() then return end` ; le serveur choisit le point, le note « en attente » dans le ModData global et prévient tous les joueurs par `sendServerCommand`. Il pose le cratère quand la place est chargée (`LoadGridsquare` + vérification `EveryOneMinute`), avec `IsoObject.new` + `AddTileObject` + `transmitCompleteItemToClients`, `floors_burnt_01_1`/`_8`/`_13`/`_14`/`_15`, `AddWorldInventoryItem` et `StartSmoke(cell, sq, true, 100, 500)`. **C'est presque notre plan.** La boule de feu dans le ciel est dessinée par leur partie Java (ZombieBuddy) : on ne peut pas la reprendre en Lua pur |
| 3816856700 | « Yeah it's water bitch » (PoolPit) | Lacs profonds ; **épaves de voitures** posées au fond | serveur, `LoadGridsquare`, `IsoObject.new` + `transmitAddObjectToSquare`, `addVehicleDebug("Base.CarNormalBurnt"…)` + `v:transmitModData()`, registre dans le ModData par coordonnées avec un écart minimum. Ce mod a besoin de ZombieBuddy et Viewpoint (Java) : seule sa partie Lua nous intéresse |
| 3745718141 | US Military Grenades [B42] | Explosions avec feu | fichier serveur avec `if isClient() then return end`, `IsoFireManager.StartFire(getCell(), square, true, 100, 500)` |
| 3725311427 | Plysken Solar Revolution | Panneaux solaires posés dans le monde | pack de tuiles du mod (`pack=solarmod_tileset`, `tiledef=solarmodtiledefs 575`, fichiers `common/media/solarmodtiledefs.tiles` et `texturepacks/solarmod_tileset.pack`), `IsoThumpable.new`, `Events.LoadChunk` |
| 3628736763 | CommunityTilePack | Cinq packs de tuiles B42 pour les cartographes | `.tiles` + `.pack` + `depthmaps/`, `tileDepthTextureAssignments.txt`, `tileGeometry.txt` et un `spriteModels.txt` **de mod** (tuile → modèle 3D) |
| 3543229299 | [B42] PROJECT RV Interior | Intérieurs de camping-cars : **vraie carte** ajoutée | `media/maps/map_distanciado/` : 40 cellules, 18 Mo, `lots=Muldraugh, KY` |
| 3171167894 et les mods KI5 (ex. 2886833398 89fordBronco) | Véhicules | Modèles 3D de véhicules faits par des moddeurs : une chose courante | `.fbx` dans `models_X/vehicles/`, scripts `vehicle` ; `damnlib` pose des véhicules par `addVehicleDebug` dans `server/DAMN_Spawns.lua` |

Je n'ai trouvé dans ces mods aucun usage de `StashUtil.newStash`, `DynamicRadio`, `getRandomizedWorldBase` ou
`addZombiesInOutfit` : pour ces appels, la preuve vient du code du jeu seul.

---

## 7. Trois architectures

### A. Simple : « Le site du crash » (scène fixe, rien de nouveau en 3D)

**Le joueur :** il trouve, à un endroit tiré parmi 6 à 10 places choisies, un cratère de sol brûlé qui fume, des
débris du mod au sol, un cordon de l'armée (barrages, panneaux, caisses), des zombies en combinaison et en treillis,
le cadavre d'un « agent » et d'un savant. Dans une caisse, le pistolet chargé et des cellules.

**Étapes :**
1. Choisir les endroits (carte, `pz_map.py`).
2. Écrire `lua/server/RetroRayGun/RRG_Crash.lua`, côté serveur : tirage du site, ModData, `LoadChunk`, construction
   avec la boîte à outils du jeu (§ 1.1).
3. Ajouter 2-3 objets « débris » avec un modèle au sol (réutiliser des modèles du jeu avec une texture du mod, comme
   pour les cellules).
4. Options de partie : site activé, nombre de zombies.
5. Traductions FR/EN, README (section du site, carte, multijoueur).

**Coût :** petit, 1 à 2 séances de travail et un test en jeu (solo puis multijoueur).
**Multijoueur :** tout est fait par le serveur avec des appels qui envoient. Risques faibles : la scène à cheval sur
deux morceaux de carte, la caisse vide ou trop remplie.
**Limite :** pas de soucoupe visible, seulement des traces. Le lore passe par les objets et les textes.

### B. Moyenne : « Le crash arrive pendant la partie » (soucoupe 3D, événement, radio) — **recommandée**

**Le joueur :** une nuit, un éclair vert, un grondement, et les zombies qui partent vers le bruit. Un texte et la radio
lui disent où c'est. Sur place, en plus de A : **une soucoupe 3D éventrée** qui luit en vert la nuit, et dont la soute
contient le pistolet.

**Étapes :**
1. Faire tout A.
2. Un **test de rendu** en debug :
   - 2b : une caisse avec `setSpriteModelName` et un modèle simple de soucoupe, une fois entier et une fois découpé en
     morceaux d'une case ;
   - 2a : le même modèle en « véhicule » épave.
   - Regarder de jour, de nuit, au bord d'un morceau de carte, et à deux ordinateurs. Garder celui qui tient.
3. Modèle et texture faits en Python (comme `make_model.py`), avec **trois versions côte à côte dans une page à
   choisir** (règle de l'utilisateur), avant d'intégrer.
4. Événement serveur : moment (option), `triggerThunderEvent`, `playServerSound`, `addSound` réglable, fumée, site
   « en attente », construction au chargement.
5. Côté client : lueur verte (`IsoLightSource`) près de l'épave, texte de direction (option « aide »), traînée dans le
   ciel avec `Render3DItem` (facultatif, seulement si l'option 3D est active).
6. Chaîne radio dynamique avec 3-4 messages traduits.
7. Banc d'essai hors jeu serveur/clients séparés (modèle : le banc multijoueur d'un autre mod du même auteur).

**Coût :** moyen, 3 à 5 séances de travail et 2-3 tests en jeu, dont un à deux ordinateurs.

**Risques en multijoueur :**
- le rendu d'un grand objet 3D (2b, non prouvé) ou la physique de l'épave-véhicule (2a) ;
- une scène construite sous les yeux d'un joueur ;
- l'uuid de la radio à garder fixe ;
- le bruit qui attire trop de zombies (à régler en option).

Tous les appels réseau utilisés sont vérifiés (V) ; ce qui reste à tester, c'est le résultat visuel.

### C. Ambitieuse : « L'affaire du crash » (plusieurs sites, piste à suivre, effets animés)

**Le joueur :**
- plusieurs crashs au fil des mois ;
- des cartes annotées (une par endroit fixe) qui mènent au site ou à la ferme d'un témoin ;
- un rapport militaire qui mène à un laboratoire ;
- des « agents » qui gardent l'épave ;
- une trappe de la soucoupe qui s'ouvre (animation de type porte, clé `animation` d'un `spriteModel` : D) ;
- des lumières qui tournent (`Render3DItem`) ;
- un butin unique en plus du pistolet (pièces d'un « moteur » pour une recette du mod).

**Étapes :** faire B, plus : une liste de sites et un calendrier, les cartes annotées (`StashUtil`), une suite de
messages radio, des objets d'histoire, des animations, et plus d'options de partie. Une carte ou des tuiles du mod
seulement si la suite le demande vraiment (§ 2e, § 3).

**Coût :** gros, plusieurs semaines.

**Risques :**
- beaucoup de pièces à tester en multijoueur ;
- les cartes annotées limitées à des bâtiments fixes ;
- les animations en 3D non prouvées ;
- le risque de « trop » pour un pistolet : le mod deviendrait un mod d'histoire.

### Ma recommandation

**Faire B en deux temps.** D'abord A, qui ne prend aucun risque et dont tous les appels sont vérifiés : on peut le
livrer seul, en version 0.3.0. Ensuite la soucoupe 3D et l'événement, en 0.4.0, après le petit test de rendu qui
choisit entre 2b et 2a. Je penche pour 2a (véhicule) pour une grande soucoupe, parce que son rendu est prouvé, et pour
2b ou 2d pour les petites pièces. Le test en jeu décidera.

À éviter : une carte (trop lourde), des tuiles du mod (TileZed et les cartes de profondeur pour peu de gain), une
« histoire du jeu » (impossible en Lua), et un vrai feu (incendie de forêt).

Nom et look : rester sur un « crash de soucoupe des années 1950 » sans nom ni design de Mars Attacks!, qui est une
marque protégée (voir les rapports A et C).

---

## 8. À tester en jeu (quand on construira)

1. Scène construite une seule fois, en solo et sur un serveur (deux ordinateurs) ; un joueur qui arrive plus tard voit
   la même scène.
2. Caisse : butin présent, pas de butin au hasard en plus, rien en double entre deux joueurs.
3. Cadavres et zombies en tenue visibles par les deux joueurs.
4. Rendu 2b (`setSpriteModelName`) d'un grand modèle : coupe au bord d'un morceau de carte, tri avec les tuiles,
   fondu, nuit.
5. Rendu et physique 2a (véhicule) : poussé par une voiture ? menu ? retrait du mod ?
6. `triggerThunderEvent` en dehors d'un orage : éclair visible ? tonnerre entendu par un joueur à 1 km ?
7. `addSound` : rayon réel de l'appel des zombies.
8. Radio : la chaîne apparaît sur une radio du serveur, les messages arrivent, la fréquence reste après un redémarrage.
9. Mod retiré d'une sauvegarde : ce qui reste (caisse, véhicule, objets).

## Sources

- **Code du jeu 42.22.2** (classes extraites dans un dossier de travail, hors dépôt) :
  - histoires : `IsoWorld.init`, `IsoWorld.getRandomizedWorldBase`, `RandomizedWorldBase` (`addTileObject`,
    `dirtBomb`, `createRandomDeadBody`, `addZombiesOnSquare`, `addItemOnGround`), `RandomizedZoneStoryBase.doRandomStory`,
    `RZSBurntWreck` ;
  - chargement et événements : `IsoChunk.doLoadGridsquare` (`@130`, `@886`, `@1734`), `ServerMap$ServerCell.RecalcAll2`,
    `LuaEventManager` (noms des événements) ;
  - objets et envoi : `IsoGridSquare.transmitAddObjectToSquare`, `IsoGridSquare.AddWorldInventoryItem`,
    `IsoObject.transmitCompleteItemToClients` → `AddItemToMapPacket.write` → `IsoObject.writeToRemoteBuffer` → `IsoObject.save`,
    `IsoObject.setSpriteModelName`/`getSpriteModel`/`render`/`renderModel` ;
  - modèles 3D : `SpriteModel.Load`, `ScriptType`, `SpriteModelManager.init` ;
  - zombies, véhicules, feu, son : `LuaManager$GlobalObject` (`addZombiesInOutfit`, `addVehicleDebug`, `playServerSound`),
    `IsoFireManager.StartFire`/`StartSmoke`, `WorldSoundManager.addSound`, `Helicopter.update`, `ThunderStorm.triggerThunderEvent` ;
  - cartes annotées et radio : `StashSystem` (`checkStashItem`, `doStashItem`, `prepareBuildingStash`, `initAllStashes`),
    `ZomboidRadio.Init` ;
  - divers : `LuaManager$Exposer.exposeAll` (classes visibles du Lua), `ChooseGameInfo` (clés de `mod.info`),
    `PlayerDownloadServer`.
- **Fichiers du jeu** (`media/`) :
  - Lua : `lua/server/Map/MapObjects/MOCampfire.lua`, `lua/server/ClientCommands.lua`,
    `lua/server/Vehicles/ProfessionVehicles.lua`, `lua/server/RandomizedWorldContent/StoryClutter/StoryClutter_Initialization.lua`,
    `lua/server/metazones/metazoneHandler.lua`, `lua/server/radio/ISDynamicRadio.lua`, `lua/server/radio/ISWeatherChannel.lua`,
    `lua/shared/StashDescriptions/*.lua`, `lua/client/DebugUIs/ISSpawnHordeUI.lua`, `lua/client/Vehicles/ISUI/ISVehicleMenu.lua`,
    `lua/server/WorldGen/` ;
  - données : `clothing/clothing.xml`, `tile_definitions/newtiledefinitions.tiles.txt`, `spriteModels.txt`,
    `scripts/generated/vehicles/burntAndSmashedVehicles/burntvehicles.txt`.
- **Recherches de l'utilisateur :** `references/multijoueur.md` du skill `pz-mod-docs` (hors dépôt) ;
  recherche sur les formats 3D d'un autre mod du même auteur (hors dépôt) ;
  code du mod `RetroRayGun/mod/.../RRG_ClientFX.lua`, `RRG_Loot.lua`.
- **Mods du Workshop** (lecture seule) : 3813908957, 3816856700, 3745718141, 3725311427, 3628736763, 3543229299,
  3171167894, 2886833398.
- **Web :** [Build 42 stable plans](https://projectzomboid.com/blog/news/2026/07/build-42-stable-plans/) et
  [Build 42.20 released](https://projectzomboid.com/blog/news/2026/07/project-zomboid-build-42-20-released/) (outils de
  cartographie B42 annoncés) ; [PZ_Vanilla_map_b42](https://github.com/Unjammer/PZ_Vanilla_map_b42) (projet WorldEd non
  officiel de la carte B42).
