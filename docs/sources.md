# Sources et outils

Toutes les sources du mod, vérifiées les 2026-11-27 et 2026-11-28 avec le jeu 42.22.2, puis complétées à chaque
version. La 0.4.0 retire le site du crash, le pistolet de politesse et les papiers de la 0.3.0 (passés dans Knox
Visitor), avec les sources qui ne servaient qu'à eux ; elle n'en ajoute aucune. La 0.4.1 ajoute les outils de la
nouvelle peinture : le constructeur (`make_model.py`, `texkit.py`, `icone.py`, `rendu3d.py`) et la mesure du style
(`pz_style.py`). La 0.5.0 (le pistolet de 1954) ajoute Blender, son constructeur (`dev/blender/`), son banc et ses
mutations, et le code du jeu vérifié le 2026-12-03 (lignes marquées 0.5.0). La 0.5.1 ajoute le code du jeu des sons
joués seulement chez soi (ligne marquée 0.5.1) et celui des traductions. La 0.5.2 ajoute le code du jeu de la mort
vue par les autres joueurs et de l'éclair du tir chez eux (lignes marquées 0.5.2), après l'essai multijoueur local du
2026-12-05. Quand elles se contredisent ou se taisent, c'est le code du jeu qui a raison.

## Ressources de tiers

Aucune. Tout ce que contient `mod/` vient de ce dépôt :

- le modèle 3D du pistolet, sa texture et les icônes du pistolet et de la cellule sont générés par `make_model.py`
  (avec `texkit.py`, `icone.py` et `rendu3d.py`) ;
- les deux modèles 3D du pistolet de 1954, leurs textures et leurs icônes sont faits dans Blender par
  `dev/blender/pistolet1954.py` et `pistolet1954_images.py` : formes et impressions originales (aucun jouet, film ou
  marque copié) ; le M9 du jeu n'est lu que pour la taille et le calage de la crosse ;
- les icônes de la boîte et de la revue, les textures de la cellule, de la boîte et de la revue, `icon.png`,
  l'affiche, l'aperçu et les 16 sons sont générés par `make_assets.py`. Les sons sont synthétisés en Python : aucun
  son enregistré ni importé ;
- les scripts, le Lua, les traductions, `mod.info` et `workshop.txt` sont écrits à la main (traductions espagnole,
  portugaise, russe et chinoise faites par IA).

Relancer `make_model.py` et `make_assets.py` redonne leurs 28 fichiers binaires de `mod/` à l'octet près ; ceux du
pistolet de 1954 sont refaits par `dev/blender/` avec les mêmes mesures (triangles, boîte, bout du canon, pose au
sol), mais pas à l'octet près : d'un lancement à l'autre, Blender range quelques sommets dans un autre ordre et la
cuisson change quelques pixels (vérifié le 2026-12-03). Les images des README et de `docs/` sont générées par les
outils cités plus bas, sauf la photo d'écran du test de la 0.2.0 (`docs/images/jeu_pistolet_en_main.jpg`, ancienne
peinture), prise par l'auteur et plus utilisée.

Le mod réutilise aussi des éléments du jeu, sans les copier. Il les désigne par leur nom, et le jeu les charge depuis
ses propres fichiers :

| Élément du jeu | Sert à | Où dans le mod |
|---|---|---|
| Maillage `WorldItems/Battery` (la pile) | Cellule d'énergie, avec une texture du mod | `RRG_Models.txt` |
| Maillage `WorldItems/HandGunAmmoBox` (boîte de balles) | Boîte de 16 cellules, avec une texture du mod | `RRG_Models.txt` |
| Maillage `WorldItems/Magazine` | Revue posée au sol, avec une texture du mod | `RRG_Models.txt` |
| Modèle `Magazine` (maillage et texture du jeu) | Revue tenue en main | `RRG_Items.txt` (`StaticModel`) |
| Points d'attache `world` et `Bip01_Prop2` du pistolet M9 (modèle `Handgun03`) | Position du pistolet dans la main et au sol : valeurs recopiées (pour le pistolet de 1954 : `Bip01_Prop2` seulement) | `RRG_Models.txt` |
| Sons `M9Break`, `M9Drop`, `BulletImpact`, `BoxOfRoundsPlaceAll`, `BoxOfRoundsPlaceOne` | Arme cassée, arme lâchée, impact, boîte posée | `RRG_Items.txt` |
| Sons `CapGunRevolverDrop`, `CapGunRevolverBreak` (le Jouet pistolet à capsules) | Pistolet de 1954 lâché ou cassé (0.5.0) | `RRG_Items.txt` |
| `M9_Pistol.x` (lu, jamais copié) | Taille et calage de la crosse du pistolet de 1954 ; rendu de contrôle `calage_m9` (non versionné) | `dev/blender/pistolet1954.py` |
| Disposition des textures `Battery.png`, `BoxOfRounds38Special.png`, `MagazineElectronics1.png` | Les textures du mod sont dessinées aux mêmes endroits, pour coller aux maillages du jeu. Celle de la pile a été relevée dans les uv de `models_X/WorldItems/Battery.fbx` (Knox Visitor, `docs/outils/visuels/charge_style.py`). Les images du jeu ne sont pas lues par les scripts. | `make_assets.py` |

Les recettes utilisent aussi des objets du jeu (pistolets, pièces électroniques, amplificateurs, ampoule, piles,
batteries de voiture, fil électrique), ses actions (`MakingElectrical`, `OpenAmmoBox`, `PlaceAmmoInBox`) et ses
animations (`Handgun`, `Run_Weapon2`).

## Documentation et API

Rangées dans `tools/`, qui n'est pas versionné : à re-télécharger sur une autre machine.

| Source | Rôle | Version |
|---|---|---|
| [Umbrella](https://github.com/PZ-Umbrella/Umbrella) | API Lua du jeu pour l'éditeur : autocomplétion et erreurs dans VS Code avec l'extension EmmyLua. `.emmyrc.json` (local, non versionné) pointe dessus. Ne signale pas les fonctions Lua standard absentes du jeu (`next`). | [release 42.22.2](https://github.com/PZ-Umbrella/Umbrella/releases) (tag 42.22.0, 2026-11-09), la même dans `tools/` |
| [PZ-API-Docs](https://pz-wiki-modding.github.io/PZ-API-Docs/) et ses données [pz-scripts-data](https://github.com/PZ-Wiki-Modding/pz-scripts-data) | Chaque clé de script (objets, recettes, sons, modèles…), avec les clés obsolètes ou inutiles | Site en ligne : 42.22.2. Copie dans `tools/` : données de la 42.21.0 |
| [ZomboidDecompiler](https://github.com/demiurgeQuantified/ZomboidDecompiler) | Transforme le Java du jeu en code lisible. Dépôt archivé par son auteur. Téléchargé, jamais lancé : le code du jeu est lu avec `dev/jdis.py`. | — |
| PZwiki (pzwiki.net) | Guides de modding. Bloque la lecture automatique (erreur 403) : à consulter dans le navigateur | — |
| Rapport de recherche (`reports/`, notes dans `research_notes/`) | Création d'un mod B42 de A à Z, écrit pendant la 0.1.0 avec le jeu 42.21 (voir « Sources web du rapport ») | — |

## Code du jeu (42.22.2)

Fichiers lus : scripts vanilla (`media/scripts/generated/`), Lua vanilla (`media/lua/`), `stdlib.lua`, fichiers de
carte et de tuiles (`media/maps/Muldraugh, KY/`, `media/tile_definitions/`) et les classes Java de
`projectzomboid.jar`, lues avec `dev/jdis.py` et `dev/members.py`.

| Comportement | Vérifié dans |
|---|---|
| Viser un squelette vivant fait planter le jeu : le modèle squelette a 45 os, le moteur en suit 35 | `libPZBullet` (`PZBallisticsTarget::updateSkeletonBoneTransforms`), `models_X/Skinned/Male_Skeleton.x` |
| `OnWeaponHitCharacter` se déclenche avant le calcul des dégâts (`processHitDamage`, qui ne lit pas la santé, puis `hitConsequences`) | `IsoGameCharacter.Hit`, `IsoZombie.Hit`, `IsoGameCharacter.processHitDamage` |
| Les dégâts sont encore réduits, puis retirés de la santé pendant le coup ; une santé qui passe sous 0 est ramenée à 0 ; un zombie invulnérable ne perd rien | `IsoGameCharacter.hitConsequences`, `CombatManager.applyGlobalDamageReductionMultipliers`, `CombatManager.applyDamage`, `IsoGameCharacter.applyDamage` |
| Santé d'un zombie : « Résistants » 3,5 à 3,8, « Normaux » 1,8 à 2,1, « Fragiles » 0,5 à 0,8, « Aléatoire » 0,5 à 3,8 | `IsoZombie.resetForReuse` |
| La santé se change depuis le Lua (`setHealth`, `getHealth`) ; un personnage est mort quand sa santé est à 0 ou moins | `IsoGameCharacter.setHealth`, `IsoGameCharacter.isDead` ; Umbrella (`IsoGameCharacter.lua`) |
| Un coup mortel compte le zombie tué, puis le tue : `Kill` en solo, `die()` sur un serveur, rien chez un joueur en multijoueur. `OnZombieDead` arrive avant la création du cadavre. | `IsoGameCharacter.hitConsequences`, `IsoGameCharacter.Kill`, `IsoZombie.onKilled` |
| En multijoueur, chez un joueur, les dégâts d'un zombie qu'il ne contrôle pas sont ignorés ; la mort envoyée par le serveur tue le zombie quelle que soit sa santé | `IsoZombie.hitConsequences`, `DeadCharacterPacket.processClient`, `IsoGameCharacter.dieNetwork` |
| L'état squelette fait partie des variables d'un zombie envoyées aux joueurs ; en pratique, les autres joueurs voyaient un cadavre normal jusqu'à la 0.5.1 (essai du 2026-12-05 : voir la ligne 0.5.2) | `NetworkZombieVariables` |
| Précision : `HitChance` du script plafonné à 95 au départ, + Visée × `AimingPerkHitChanceModifier`, puis malus ; la précision d'un pistolet est sauvegardée avec lui | `CombatManager.calculateHitChanceData`, `CombatConfigKey` (`MAXIMUM_START_TO_HIT_CHANCE`), `HandWeapon.save`, `HandWeapon.load` |
| Le cadavre copie l'état squelette du zombie et le sauvegarde | `IsoDeadBody` (constructeur, `save`, `load`) |
| Dégâts ×3 à la tête, ×0,05 dans un bras ou une jambe, pour toute arme à feu | `CombatManager.applyRangeHitLocationDamage`, `CombatConfigKey` |
| Tirs « ignorés » avec l'option « Chances d'infliger des dégâts » (« Zombies uniquement » ou « Toutes les cibles ») : ils ne tuent pas | `CombatManager.getHitData`, `IsoGameCharacter.hitConsequences` |
| Une poussée utilise l'arme « mains nues » | `SwipeStatePlayer.doAttack` |
| L'événement de coup part aussi quand un coup arrive par le réseau ; chez les autres joueurs, il arrive après la mort envoyée par le serveur (essai du 2026-12-05) | `IsoGameCharacter.Hit`, `zombie/network/fields/hit/Hit.process` |
| `isRemoteZombie()` vaut vrai quand le zombie n'a pas de propriétaire réseau, donc en solo ; `isLocal()` est la bonne fonction en solo. En multijoueur, le serveur reçoit aussi le propriétaire du zombie, donc `isLocal()` y vaut vrai (⏳ voir [multijoueur.md](multijoueur.md#risques-connus)) | `IsoZombie.isRemoteZombie`, `NetworkZombieComponent.isRemote`, `NetworkComponent.isLocal`, `NetworkZombieManager.moveZombie` |
| Le Lua du jeu n'a pas `next()` | `se/krka/kahlua/stdlib/BaseLib`, `TableLib`, `stdlib.lua` |
| Un pistolet garde ses propres dégâts dans la sauvegarde | `HandWeapon.save`, `HandWeapon.load` |
| `KnockdownMod`, `MultipleHitConditionAffected` et `ToHitModifier` sont lus mais jamais utilisés | `HandWeapon`, `Item` ; pz-scripts-data (`deprecated`) |
| La flamme de tir dépend de `MuzzleFlashModelKey` (on peut seulement la retirer) ; le jeu ajoute toujours sa propre lumière de tir ; la couleur de la trace n'est pas modifiable | `EffectsManager.startMuzzleFlash`, `CombatManager.attackCollisionCheck` |
| Un `%` dans une traduction s'écrit `%%` | `Translator` (`String.format`) |
| Une valeur hors limites tapée dans les options de partie est refusée et notée dans le journal | `DoubleConfigOption.setValue` |
| Un nom de recette sans module est cherché dans `Base` (d'où `RetroRayGun.RRG_OpenEnergyCellBox` pour le double-clic) | `ScriptBucketCollection.getScript`, `Item.DoParam`, `ISInventoryPane.lua` |
| Raccourcis cachés Ctrl+A, Ctrl+D… en mode `-debug` | `NetworkPlayerAI.checkDebugInput` |
| Le jeu charge les mods depuis le Workshop, les abonnements Steam et `~/Zomboid/mods` | `ZomboidFileSystem.getAllModFolders` |
| Déclarer la munition avant les scripts | `AmmoType.register` |
| Relire le butin après un changement d'option | `ItemPickerJava.Parse` |
| Éclairs de lumière | `IsoLightSource`, `IsoCell.addLamppost`, `IsoCell.removeLamppost` |
| `OnWeaponSwingHitPoint` part à chaque attaque, chez le tireur ; chez les autres joueurs, seul `OnWeaponSwing` part (essai du 2026-12-05, 0.5.2) | `CombatManager.attackCollisionCheck`, `SwipeStatePlayer` |
| Précision de base des pistolets du jeu (`HitChance 50`, le pistolet à rayons : 90), dégâts des armes (revolver de patrouille, modèle M625 : 0,95 à 1,4) | `media/scripts/generated/items/weapon.txt`, `models_weapons.txt` |
| Repère et points d'attache du pistolet M9 (`Handgun03`, fichier `M9_Pistol.x`) | `models_weapons.txt`, `models_X/weapons/firearm/M9_Pistol.x` |
| Recette apprise d'office à Électricité 8, comme la radio HAM de fortune | `recipes/recipes_radio.txt` |
| Charge d'une pile (`UseDelta 0.007`) et d'une batterie de voiture (`0.00001`) | `items/drainable.txt` |
| Réparations déclarées dans le module `Base` | `fixing.txt` |
| Poids du butin à comparer (armes des prêteurs sur gages : 1 à 10) | `media/lua/server/Items/ProceduralDistributions.lua` |
| Listes tirées par les pièces : `TestingLab` par `laboratory` (bureaux et autres meubles), `BookstoreFantasySciFi` par `bookstore` (une étagère, `min=1, max=1`) ; `LaboratoryLockers` par aucune, ni dans le Lua ni dans le jar | `media/lua/server/Items/Distributions.lua`, `ProceduralDistributions.lua`, `projectzomboid.jar` |
| Un pistolet trouvé hors réserve d'armes est chargé ou accompagné de munitions 9 fois sur 10 au plus ; vide en réserve d'armes (`gunStorage`) | `ItemPickerJava.doRollItemInternal`, `ItemPickerJava.doGunStorageContainer`, `HandWeapon.randomizeFirearmAsLoot` |
| Revue : titre noté à la création, « Relire », pas de nouvelle baisse d'ennui à la relecture | `ItemCodeOnCreate.onCreateRecipeMagazine`, `ISReadABook.lua` (`perform`, `complete`), `IsoGameCharacter.ReadLiterature`, `ISInventoryPaneContextMenu.lua`, `ISInventoryPane.lua` |
| Noms anglais des objets et de l'option du jeu (« Scrap Electronics », « Patrol Revolver », « Firearms Use Damage Chance ») ; noms français des options « Résistance » et « Chances d'infliger des dégâts » ; catégories de fabrication « Électricité » et « Empaquetage » (`IGUI_CraftingCategories_Electrical`, `_Packing`) | `media/lua/shared/Translate/EN/ItemName.json`, `Sandbox.json`, `media/lua/shared/Translate/FR/Sandbox.json`, `FR/IG_UI.json` |
| Au chargement d'une sauvegarde, le jeu ne change que les options qu'elle contient : une option ajoutée depuis garde sa valeur par défaut (⏳ pas testé en jeu pour ce mod ; le mod prend aussi « activée » si la valeur manque) | `SandboxOptions.load` |
| Conseil de l'écran de chargement : toutes les clés `UI_quick_tip*` | `GameLoadingState.loadQuickTipList` |
| 0.5.2 — Chez les autres joueurs, la mort envoyée par le serveur (`DeadZombiePacket`, priorité « immédiate ») arrive avant le coup relayé (essai du 2026-12-05) ; `Kill` pose le tueur (`setAttackedBy`) puis appelle `onKilled`, qui déclenche `OnZombieDead` : le tueur se lit avec `getAttackedBy()` ; `IsoDeadBody` n'a pas de `setSkeleton`, et son changement `BECOME_SKELETON` vide ses vêtements, ses objets attachés et son conteneur | `DeadZombiePacket` (annotation `PacketSetting`), `IsoGameCharacter.Kill`, `IsoZombie.onKilled`, `IsoDeadBody` (`isSkeleton`, `loadChange`) |
| 0.5.2 — Un coup sans tirer (crosse, pistolet, pied) passe aussi l'arme en main à `OnWeaponHitCharacter` ; le jeu le reconnaît à `isDoShove()` de l'attaquant et n'en fait pas de dégâts s'il ne vise pas le sol (`ignoreDamage`) ; chez le tireur, `setDoShove(true)` dès que l'animation de poussée joue ; sur le serveur, l'état vient du paquet de coup (bit 2 de `playerFlags`) | `IsoGameCharacter.Hit`, `CombatManager.attackCollisionCheck`, `IsoLivingCharacter.registerVariableCallbacks`, `zombie/network/fields/hit/Player` (`set`, `write`, `parse`, `process`), `media/lua/shared/TimedActions/ISReloadWeaponAction.lua` (`attackHook`) |
| 0.5.1 — `emitter:playSound` d'un client envoie un paquet `PlaySound`, que le serveur relaie à chaque joueur à portée du son ; `playSoundImpl(nom, false, nil)` joue le son sans rien envoyer ; `getWorld():getFreeEmitter(x, y, z)` donne un émetteur libre posé à cette place (`setPlayRemoteEvents(false)`) ; `OnZombieDead` part chez chaque processus qui reçoit la mort du zombie | `FMODSoundEmitter.playSound`, `FMODSoundEmitter.playSoundImpl`, `PlaySoundPacket.processServer`, `IsoWorld.getFreeEmitter`, `IsoZombie.onKilled` ; Umbrella (`IsoWorld.lua`, `BaseSoundEmitter.lua`) |
| 0.5.0 — Le Jouet pistolet à capsules est un souvenir : catégorie `Memento`, tags `base:ismemento` et `base:fakeweapon` | `scripts/generated/items/weapon.txt` (`Revolver_CapGun`) |
| 0.5.0 — `Base.Amplifier` et `Base.ElectricWire` existent ; les radios de fortune demandent 1 Amplificateur et du fil électrique, `flags[NoBrokenItems]` ; une Multiprise se démonte en 1 fil électrique | `scripts/generated/items/normal.txt`, `recipes/recipes_radio.txt`, `recipes/recipes_electrical.txt` (`DismantlePowerBar`) |
| 0.5.0 — Une arme à feu perd un point d'état à chaque tir avec une chance sur `ConditionLowerChanceOneIn`, sans bonus d'Entretien | `CombatManager.attackCollisionCheck`, `CombatManager.checkForConditionLoss`, `InventoryItem.damageCheck` |
| 0.5.0 — Posé au sol : une arme est tournée de rotateXYZ(0, 180°, 90°) puis reçoit l'inverse de son point `world` ; un objet normal (`WorldStaticModel`), seulement l'inverse de `world` ; un point d'attache = translation(offset) puis rotateXYZ(rotate en degrés) | `ItemModelRenderer.renderMain`, `ItemModelRenderer.init`, `ModelInstanceRenderData.makeAttachmentTransform` |
| 0.5.0 — Avec `rotate = 0 0 0`, le point `world` des armes est à leur x le plus petit (Barre d'haltères, Tuyau, Batte…) ; avec `180 0 180`, à leur x le plus grand (Marteau, Hachette…) : c'est le côté posé sur le sol | `scripts/generated/models_weapons.txt`, maillages `.x` mesurés |
| 0.5.0 — Les faces des `.x` du jeu ont un volume signé positif (`M9_Pistol.x`, `ToyGun_Hand.x`), comme `RayGun.x` | `models_X/weapons/firearm/` (mesuré) |
| 0.5.0 — Listes `Antiques` (greniers, placards, salons, couloirs, garde-meubles, vitrine des prêteurs sur gages), `CrateToys` (greniers, placards, chambres d'enfant, salons, garages), `PawnShopCases` (étagères des prêteurs), `ComicStoreCounter` ; les pièces `hoarder*` de `JunkHoard` ne sont sur aucune carte (ni `.lotheader`, ni `.pzby`, ni le jar) | `media/lua/server/Items/Distributions.lua`, `ProceduralDistributions.lua`, `media/maps/*/` , `media/binmap/*.pzby`, `projectzomboid.jar` ; `pz_where.py` |
| 0.5.0 — Un souvenir (`Memento`) est tiré avec le réglage de rareté 0,6 du préréglage Apocalypse | `loot_chance.py` (`ItemPickerJava.getActualSpawnChance`), `media/lua/shared/Sandbox/Apocalypse.lua` |
| Une phrase absente dans la langue du joueur reste en anglais ; `ES_MX`, `ES_CL` et `AR` n'ont pas de langue de base (d'où la copie de `ES`) ; `Mod.json` traduit la description du `mod.info` dans la liste des mods ; un `language.json` dans un mod remplacerait la langue du jeu (le mod n'en a pas) | `Translator.forLanguageStack`, `Translator.tryFillMapFromFile`, `Translator.readModTranslation` (appelé par `ChooseGameInfo.readModInfoAux`), `LanguageFile` (clé `base`), `Languages.loadTranslateDirectory` ; `media/lua/shared/Translate/*/language.json` (aucun n'a de `base`) |
| Le jeu charge lui-même ses polices selon la langue ; la police chinoise (la même que pour le chinois traditionnel, « Noto Sans TC », 15 862 caractères) n'a pas une partie des caractères simplifiés, qui ne sont pas dessinés | `TextManager.Init`, `TextManager.getFontFilePath`, `AngelCodeFont.render` ; `media/fonts/CN/fonts.txt`, `media/fonts/CN/1x/zomboidSmallChinese.fnt`, `media/fonts/RU/fonts.txt` |
| Noms du jeu repris dans les traductions (objets, compétences, artisanat, options, « option de partie ») et registre de chaque langue (tutoiement, guillemets, point décimal) | `media/lua/shared/Translate/ES/`, `PTBR/`, `RU/`, `CN/` (`ItemName.json`, `IG_UI.json`, `Sandbox.json`, `UI.json`, `ContextMenu.json`) |

## Sources web du rapport

Le rapport de recherche (`reports/`) cite ces pages, ouvertes le 2026-11-27.

| Source | Sur quoi |
|---|---|
| Notes de version de The Indie Stone sur Steam : [42.13.0](https://store.steampowered.com/news/app/108600/view/1818752592122972), [42.15.0](https://store.steampowered.com/news/app/108600/view/1826362059930323), [42.17.0](https://steamcommunity.com/games/108600/announcements/detail/573787410484167427), [42.18.0](https://store.steampowered.com/news/app/108600/view/1832065502820909), [42.20.0](https://store.steampowered.com/news/app/108600/view/1839676055882259), [42.20.1](https://steamcommunity.com/games/108600/announcements/detail/676254354515165255), [42.20.4](https://steamcommunity.com/games/108600/announcements/detail/715662120170029188), [42.21 Unstable](https://store.steampowered.com/news/app/108600/view/1844751498218925), [42.21 Stable](https://store.steampowered.com/news/app/108600/view/1844751498231307), [42.22 Pre-Release](https://store.steampowered.com/news/app/108600/view/1847286114049399), [42.22.2](https://store.steampowered.com/news/app/108600/view/1848664643355564) | Ce qui a changé pour les mods à chaque version : registres (42.13), traductions JSON (42.15), `%%` (42.20.1), dégâts calculés par le serveur (42.22) |
| [Plans de la B42 Stable](https://store.steampowered.com/news/app/108600/view/1839041357029453), [Patching a Zero Day Exploit](https://store.steampowered.com/news/app/108600/view/1829528821304702), [A Note on Java Mods and Modding](https://store.steampowered.com/news/app/108600/view/1847286114028340) | Branches du jeu, sécurité, position de The Indie Stone sur les mods Java |
| [PZ-API-Docs](https://pz-wiki-modding.github.io/PZ-API-Docs/) : [item](https://pz-wiki-modding.github.io/PZ-API-Docs/scripts/item.html), [craftRecipe](https://pz-wiki-modding.github.io/PZ-API-Docs/scripts/craftrecipe.html), [model](https://pz-wiki-modding.github.io/PZ-API-Docs/scripts/model.html), [sound](https://pz-wiki-modding.github.io/PZ-API-Docs/scripts/sound.html), [traductions](https://pz-wiki-modding.github.io/PZ-API-Docs/translations/translation_files.html), [butin](https://pz-wiki-modding.github.io/PZ-API-Docs/mapping/procedural_distributions.html) | Clés des scripts, traductions, butin |
| [PZ-JavaDocs](https://albion.codeberg.page/PZ-JavaDocs/) | Classes Java du jeu |
| Guides de demiurgeQuantified : [Modules](https://github.com/demiurgeQuantified/PZModdingGuides/blob/main/guides/Modules.md), [SandboxOptions](https://github.com/demiurgeQuantified/PZModdingGuides/blob/main/guides/SandboxOptions.md), [LoadOrder](https://github.com/demiurgeQuantified/PZModdingGuides/blob/main/guides/LoadOrder.md), [Optimisation](https://github.com/demiurgeQuantified/PZModdingGuides/blob/main/guides/Optimisation.md), [RemoteDebugging](https://github.com/demiurgeQuantified/PZModdingGuides/blob/main/guides/RemoteDebugging.md) (dépôt archivé) ; [PZEventStubs](https://github.com/demiurgeQuantified/PZEventStubs) (archivé, ancien) | Modules, options de partie, ordre de chargement, performances, débogage Java, événements |
| [pz-modding-guide](https://github.com/gotmayonase/pz-modding-guide) (gotmayonase) ; [guide Supercraft](https://wiki.supercraft.host/wiki/project-zomboid/build_a_project_zomboid_mod/) | Guides de modding B42 (avec quelques erreurs, relevées dans le rapport) |
| [Guide de ZombieBuddy](https://github.com/zed-0xff/ZombieBuddy/blob/master/doc/ModdingGuide.md), [ZBHelloWorld](https://github.com/zed-0xff/ZBHelloWorld) | Mods Java (non utilisés par ce mod) |
| [io_directx_x](https://github.com/SaintBaron/io_directx_x) | Module Blender pour les fichiers `.x` (non utilisé : les modèles sont écrits en `.x` par les scripts du dépôt) |
| Discussions Steam : [formats 3D](https://steamcommunity.com/workshop/discussions/18446744073709551615/4699034922677165346/?appid=108600), [[B42] Homemade Things](https://steamcommunity.com/workshop/filedetails/discussion/3391325510/592888305856614524), [Starlit Library, notes de version](https://steamcommunity.com/sharedfiles/filedetails/changelog/3378285185), [accord légal du Workshop](https://steamcommunity.com/sharedfiles/workshoplegalagreement) | Import des modèles, validation des recettes, mods cassés par la 42.13, publication |

Sept autres adresses du rapport n'ont pas pu être lues. Six sont sur des sites qui bloquent la lecture automatique :
2 pages PZwiki, un sujet du forum de The Indie Stone, la page « modding policy » de projectzomboid.com et 2 pages de
catalogue.smods.ru. La septième est une discussion Steam supprimée. Elles ne sont pas reprises ici.

## Mods d'autres auteurs étudiés

Lus dans le dossier du Workshop de Steam (`steamapps/workshop/content/108600/<numéro>`). Rien n'en est copié : les
seules lignes communes avec le mod sont des clés de script ou des tournures Lua courantes.

| Mod (auteur) | Ce qui a servi |
|---|---|
| [Fletcher: Archery Overhaul](https://steamcommunity.com/sharedfiles/filedetails/?id=3813857786) (Fletcher team) | `media/registries.lua` (enregistrer un identifiant avant les scripts, B42.13+), éclair lumineux temporaire (`BlastFX.lua` : `IsoLightSource` + `addLamppost`), scripts de modèles |
| [US Military Grenades [B42]](https://steamcommunity.com/sharedfiles/filedetails/?id=3745718141) (Corvus) | Éclair lumineux (`FlareHandler.lua`), scripts de modèles |
| [Legendary Tactical Weapons](https://steamcommunity.com/sharedfiles/filedetails/?id=3689524052) | Scripts de modèles d'armes (`LTW_Models.txt`), traductions, butin relu après le chargement des options (`LTW_sandbox.lua`) |
| [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853) (Zed, [GitHub](https://github.com/zed-0xff/ZombieBuddy)) | Lancer le jeu avec ZombieBuddy et `-debug` (son README) |
| ModTemplate (livré avec le jeu dans `Contents/Java/Workshop/`, copié dans `~/Zomboid/Workshop/`) | Structure d'un élément du Workshop (`workshop.txt`, `preview.png`, `Contents/mods/`). C'est un modèle de mod de carte, sans dossier `42/` ni `common/`. |

## Outils

Outils du dépôt, en Python standard (`python3 -I -B`) ou en Lua :

| Outil | Rôle |
|---|---|
| `make_model.py` | Constructeur du pistolet (0.4.1) : modèle 3D (`.x`) dans le repère du pistolet M9 du jeu, texture peinte, icônes du pistolet et de la cellule ; `--style=A` (par défaut), `B` ou `C` |
| `texkit.py` | Maillages aux uv vraiment dépliées (une place à l'échelle pour chaque pièce) et peinture de la texture texel par texel : matière, reflets, usure des arêtes, éclats, crasse par occlusion ambiante (grille de voxels), grain |
| `icone.py` | Icônes 32 x 32 en pixel art tirées du modèle : carte des matières, 3 ou 4 tons par matière pris dans la texture, contour sombre de 1 px, alpha tout ou rien (même méthode que l'icône de la Lame du Visiteur de Knox Visitor) |
| `rendu3d.py` | Petit moteur de rendu (caméra orthographique, éclairage de jour) utilisé par `icone.py` |
| `make_assets.py` | Génère les icônes de la boîte et de la revue, les textures de la cellule, de la boîte et de la revue, `icon.png`, l'affiche, l'aperçu et les sons (synthèse) |
| `preview_model.py` | Dessine un modèle `.x` texturé en image, texture lissée (bilinéaire) comme en jeu, pour le vérifier sans Blender |
| `dev/jdis.py` | Désassemble une méthode d'une classe du jeu : `python3 -I -B dev/jdis.py IsoZombie.class isRemoteZombie` |
| `dev/members.py` | Liste les champs et méthodes d'une classe du jeu |
| `dev/test_effect.lua`, `dev/test_1954.lua`, `dev/mutations_1954.py` | Bancs d'essai hors jeu : voir [essais.md](essais.md) |
| `dev/blender/pistolet1954.py`, `pistolet1954_images.py`, `p1954/` | Constructeur Blender du pistolet de 1954 (0.5.0) : modèles, textures, `.blend`, mesures, rendus, icônes, images des README |
| Blender 5.3.0 (blender.org) | Modèles, cuisson et rendus du pistolet de 1954, toujours sans fenêtre : `blender -b --factory-startup -P …` |
| `dev/analyse_sons.py` | Dit si un son est une note ou un bruit (part d'énergie des bandes les plus fortes) |
| `docs/outils/visuels/` | Historique (0.3.0, passé dans Knox Visitor en 0.4.0). Pistolet de politesse (`make_origin_model.py`, `icone_propre.py`), icônes des papiers (`papiers_style_c.py`), planches de choix montrées au joueur, petit moteur de rendu (`rendu3d.py`), images du README de la 0.3.0 (`rendu_deux_pistolets.py`, `plan_site.lua`, `plan_site.py`). Ils travaillent sur les fichiers du tag `v0.3.0`. Voir [leur README](outils/visuels/README.md). |
| `docs/recherche/outils/` | Historique (0.3.0). `croquis_epave.py` et `croquis_pistolet.py` : croquis des pistes de l'épave et du pistolet d'origine pour les recherches (`docs/recherche/images/`), rendus maison, aucune image du jeu |

Outils de documentation, hors du dépôt (skill `pz-mod-docs` de Claude Code, utilisé par l'auteur) :

- `pz_where.py` : liste de butin → pièces → villes et coordonnées, pour « Où le trouver » ;
- `loot_chance.py` : chance par meuble, calculée comme le jeu (choix de la liste, tirages, préréglage Apocalypse) ;
- `pz_map.py` : les cartes de « Où le trouver », dessinées depuis les fichiers de carte du jeu (`worldmap.xml`,
  `streets.xml`), avec `--point x,y,z,libellé --by-label` et les coordonnées de [ou-trouver.md](ou-trouver.md) ;
- `pz_lotheader.py` : lecture des pièces de la carte ;
- `png_tools.py` : agrandit les icônes sans flou, planches d'images ;
- `pz_style.py` et son guide `references/style-pz.md` : mesurent l'esprit graphique du jeu (couleurs sourdes, pas de
  fluo ni de blanc pur, grain, usure), en comparant une texture, une icône ou un rendu aux fichiers du jeu 42.22.2.
  Ils ont servi à la peinture de la 0.4.1 et au pistolet de 1954 (0.5.0 : textures, icônes et rendus à 100/100) ;
- `check_translations.py` : contrôle des traductions : dans chaque langue, mêmes clés, paramètres (`%1`, `%%`) et
  balises que EN, JSON valide sans clé en double, textes restés en anglais, caractères absents des polices du jeu
  (`--game`) ;
- `kahlua_limits.py` : nombre de variables locales par fonction (limite de Kahlua) ;
- `check_readme.py` et `serie_sync.py` : contrôle final des README et bandeau commun de la série Knox.

## Recherches

Historique : ces recherches ont mené au site du crash de la 0.3.0, passé dans le mod Knox Visitor en 0.4.0. La 0.4.0
n'a pas suivi la suite de ce plan.

- [Plan des versions 0.3 et 0.4](plan_0.3.md) : les choix du joueur (histoire, ampleur, épave, pistolet d'origine).
- [01 — Histoire du crash](recherche/01_histoire_crash.md), [02 — Faisabilité du site](recherche/02_faisabilite_site.md),
  [03 — Jeu et visuel](recherche/03_jeu_et_visuel.md) (2026-11-29), avec leurs [croquis](recherche/images/).
- **Histoire de la série** (2026-12-01) : la bible de l'histoire de la série Knox et sa relecture, faites par des
  agents et validées par le joueur (hors dépôt). Elles fixent la règle des textes : une seule promesse des années 50
  et deux constructeurs (les bricoleurs et les visiteurs), rien de repris d'un film, d'une série, d'un livre ou d'un
  jeu. Les textes de la 0.4.3 en viennent. Résumé : [histoire.md](histoire.md).
- **Le pistolet de 1954** (2026-12-03) : un rapport de design (hors dépôt) avec trois maquettes faites dans Blender
  (« tôle lithographiée », « kit en bakélite », « bricolage du jardin »), rendues avec la caméra du jeu à côté du M9,
  mesurées par `pz_style.py` et posées sur une capture du jeu, et une page de choix. Le joueur a choisi la tôle
  lithographiée et « le petit frère ». C'est l'étape 6 de la feuille de route de l'histoire (« il manque deux
  amplis »). Les outils de la maquette choisie sont devenus `dev/blender/`.
- `reports/` et `research_notes/` : recherche sur la création de mods B42, avec ses sources web (plus haut).
