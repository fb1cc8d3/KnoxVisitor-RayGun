# Comment ça marche (technique)

Le résumé pour les joueurs est dans « Comment ça marche » du [README](../README.fr.md). Ici, chaque mécanisme avec
sa preuve dans le code du jeu 42.22.2 (classes Java lues avec `dev/jdis.py` et `dev/members.py`, Lua et scripts du
jeu). La liste complète du code vérifié est dans [sources.md](sources.md#code-du-jeu-42222) ; le multijoueur dans
[multijoueur.md](multijoueur.md).

En une phrase : le mod écoute chaque coup d'une arme à rayon, descend la santé du zombie touché à presque rien juste
avant que le jeu retire les dégâts (le jeu le tue alors lui-même), rend sa santé au zombie si le jeu a ignoré le tir,
et change le zombie en squelette au moment de sa mort.

## Fichiers du mod

| Fichier (`mod/Contents/mods/RetroRayGun/42/media/`) | Rôle |
|---|---|
| `registries.lua` | déclare la munition `retroraygun:energy_cell` |
| `scripts/RetroRayGun/RRG_Items.txt` | les six objets (`RetroRayGun.RayGun`, `EnergyCell`, `EnergyCellBox`, `RayGunMagazine`, `RayPistol1954Unfinished`, `RayPistol1954`) |
| `scripts/RetroRayGun/RRG_Recipes.txt`, `RRG_Fixing.txt` | recettes et réparations |
| `scripts/RetroRayGun/RRG_Models.txt`, `RRG_Sounds.txt` | modèles 3D (points d'attache) et sons |
| `lua/shared/RetroRayGun/RRG_Effect.lua` | effet du rayon (un tir tue, squelette, désintégration), précision des anciens pistolets, multiplicateur de dégâts |
| `lua/client/RetroRayGun/RRG_ClientFX.lua` | éclairs verts et crépitement de la mort |
| `lua/client/RetroRayGun/RRG_KillsClient.lua` | multijoueur : reçoit du serveur le nombre de zombies tués du tireur (0.5.4) |
| `lua/server/RetroRayGun/RRG_Loot.lua` | butin |
| `sandbox-options.txt` | les 4 options de partie |

## Le rayon

- **Munition déclarée avant les scripts.** `media/registries.lua` enregistre `retroraygun:energy_cell` avec
  `AmmoType.register`, comme le demande la B42 depuis la 42.13 (vérifié : `ModRegistries.init`, 42.22.2).
- **Deux armes, un rayon** (0.5.0). `RRG_Effect.lua` reconnaît les armes à rayon par leur nom complet, dans une
  liste : `RRG.RAY_WEAPONS` (`RetroRayGun.RayGun` et `RetroRayGun.RayPistol1954`) et la fonction `RRG.isRayWeapon`.
  Le coup (`OnWeaponHitCharacter`), le multiplicateur de dégâts (script de chaque arme au démarrage, et chaque
  pistolet quand on le prend en main) et l'éclair vert du tir (`RRG_ClientFX.lua`) passent par elle. Le jouet
  inachevé n'est pas dans la liste.
- **Squelette à la mort, jamais vivant.** Chaque coup d'une arme à rayon marque le zombie (`RRG_rayHit` dans son
  ModData). À `OnZombieDead`, le mod libère la cible de visée (`releaseBallisticsTarget`) et appelle
  `setSkeleton(true)` ; le cadavre, créé ensuite, copie et sauvegarde cet état (vérifié : `IsoZombie.onKilled`,
  `IsoDeadBody`, 42.22.2). Pas de squelette vivant : quand on vise, le moteur suit 35 os par zombie alors que le
  modèle squelette en a 45, et viser un squelette vivant faisait planter le jeu (❌ en 0.1.0, corrigé en 0.2.0 ;
  vérifié : `libPZBullet`, `MaleBody.x`, `Male_Skeleton.x`). Un zombie touché ensuite par une autre arme perd la
  marque : il laisse un cadavre normal.
- **Squelette chez les autres joueurs** (0.5.2). En multijoueur, chez un joueur qui n'a pas tiré, la mort envoyée
  par le serveur (`DeadZombiePacket`, priorité « immédiate ») arrive avant le coup relayé, qui sort sur `isDead()` :
  pas de marque, donc un cadavre normal (❌ essai multijoueur local du 05/12/2026, sur la 0.5.1). Depuis la 0.5.2, à
  `OnZombieDead`, un zombie sans marque tué par un **autre** joueur qui tient une arme à rayon devient squelette chez
  ce joueur aussi (`killedByRemoteRay`, seulement si `isClient()`). Le tueur vient du paquet de mort :
  `IsoGameCharacter.Kill` pose `setAttackedBy` puis appelle `onKilled`, et `IsoZombie.onKilled` déclenche
  `OnZombieDead` (vérifié, 42.22.2) ; le mod le lit avec `getAttackedBy()` et regarde son arme en main
  (`getPrimaryHandItem`), connue de tous. Le cadavre ne peut pas être changé après coup : `IsoDeadBody` n'a pas de
  `setSkeleton`, et son changement `BECOME_SKELETON` viderait ses vêtements, ses objets attachés et son conteneur,
  chez les joueurs seulement (vérifié : `IsoDeadBody.loadChange`). Cas rare laissé : un zombie achevé d'un coup de
  pied par un joueur qui tient une arme à rayon sera squelette chez les autres, normal chez lui et au serveur. Même
  correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) : ✅ 3 sur 3 ; le pistolet lui-même ✅ le
  soir du 05/12/2026.
- **Un tir tue un zombie** (option, depuis la 0.2.8 ; ✅ vu en jeu le 2026-12-04 en 0.5.1, solo : 15 tirs, 9 zombies
  tués, tous en squelette, 6 tirs ignorés par le jeu et santé rendue).
  1. Monter les dégâts ne suffirait pas. Un zombie a jusqu'à 3,8 de santé (vérifié : `IsoZombie.resetForReuse`,
     42.22.2). Le jeu multiplie les dégâts d'une arme à feu par 0,05 dans un bras ou une jambe
     (`CombatManager.applyRangeHitLocationDamage`, `CombatConfigKey`), puis les réduit encore, jusqu'à environ ×0,2
     (`IsoGameCharacter.processHitDamage`, `CombatManager.applyGlobalDamageReductionMultipliers`). Un tir de 1,4 dans
     une jambe retire donc à peine 0,014.
  2. `OnWeaponHitCharacter` arrive avant que le jeu retire les dégâts (vérifié : `IsoGameCharacter.Hit`, puis
     `processHitDamage` et `hitConsequences`). Le mod y note la santé du zombie et la met à 0,0001 (`setHealth`). Le
     jeu retire ensuite ses dégâts, même minuscules, de la santé, la ramène à 0 et tue le zombie lui-même : il le
     compte dans les zombies tués du tireur, déclenche `OnZombieDead` (donc le squelette), et en multijoueur c'est le
     serveur qui tue (vérifié : `IsoGameCharacter.applyDamage`, `IsoGameCharacter.hitConsequences`). Le jeu ne lit
     pas la santé du zombie entre l'événement et ce calcul. Le mod n'appelle jamais `Kill` lui-même : pas de double
     mort.
  3. À l'image suivante (`OnTick`), si le zombie est encore vivant avec la santé laissée par le mod, le jeu a ignoré
     le tir (option « Chances d'infliger des dégâts », zombie invulnérable : vérifié : `CombatManager.getHitData`,
     `CombatManager.applyDamage`). Le mod lui rend la santé notée. La santé est un nombre à virgule du jeu (float) :
     0,0001 revient en Lua comme 0,0000999…, d'où une petite marge dans la comparaison.
  4. Deux tirs avant l'image suivante : la santé notée reste celle d'avant le premier.
  5. Désintégration : un tirage qui ne fait plus que choisir l'effet visuel de la mort (éclair plus long). Il est
     refait à chaque tir ; en multijoueur, il ne dépend que du zombie et donne donc le même résultat à chaque tir
     (voir « Tirage de la désintégration »). Un tir ignoré efface son résultat, là où le jeu décide de la mort (solo,
     serveur).
  6. **Le compte du tireur en multijoueur (0.5.4)** : quand le jeu du tireur n'applique pas lui-même le tir, c'est
     le serveur qui tue et compte le zombie (`getZombieKills()`) ; le jeu du tireur ne reçoit ce compte qu'à la
     connexion (`ConnectedPacket`) : l'écran du personnage (« Zombies tués ») pouvait oublier ces zombies jusqu'à
     la reconnexion. À l'image suivante,
     si le zombie est mort, le serveur envoie au tireur son compte (`RRG.sendKills`, commande `kills`, aussi
     après une désintégration) et son jeu le pose avec `setZombieKills` s'il est plus grand
     (`RRG_KillsClient.lua`). En solo, le jeu compte lui-même.
  7. Banc d'essai : `dev/test_effect.lua` (santé 0,5 à 3,8, bras ou jambe, corps, tête, dégâts minuscules, tirs
     ignorés, deux tirs, autre arme, côté joueur et côté serveur du multijoueur, option désactivée ; depuis la
     0.5.2, un autre joueur, le même tirage chez le tireur et au serveur, le coup de crosse). Voir
     [essais.md](essais.md).
- **Seulement un tir** (0.5.2). Un coup donné une arme à rayon en main sans tirer (coup de crosse, coup de pistolet,
  coup de pied) arrive aussi dans `OnWeaponHitCharacter` avec cette arme. Le mod le reconnaît comme le jeu, à
  `attacker:isDoShove()` (`isShove`), et le traite comme une autre arme : santé jamais touchée, pas de squelette, pas
  de tirage de désintégration, marque d'un tir d'avant effacée. Le jeu ne fait déjà pas de dégâts sur une poussée
  (`IsoGameCharacter.Hit` : `ignoreDamage` quand l'attaquant `isDoShove()` et ne vise pas le sol) : avec « Un tir tue
  un zombie », un coup de crosse ne tuait pas. Le cas réel fermé : option désactivée, un coup de pied qui faisait des
  dégâts pouvait lancer le tirage de désintégration (le `Kill` du mod). Chez le tireur, `CombatManager` pose
  `setDoShove(true)` dès que l'animation de poussée joue ; sur le serveur, l'état vient du paquet de coup
  (`fields.hit.Player`, bit 2 de `playerFlags`). `isAiming()` ne convient pas : on pousse aussi en visant. Banc :
  `dev/test_effect.lua` (cas 19). En jeu : vérifié seulement sans régression sur le Rayon du Visiteur (les tirs tuent
  toujours).
- **« Chances d'infliger des dégâts ».** Avec cette option du jeu (réglée sur « Zombies uniquement » dans les
  préréglages du jeu), un tir qui rate son jet de précision touche quand même à l'écran mais ne fait aucun dégât. Ce
  tir-là ne tue pas et ne désintègre jamais : le zombie garde toute sa santé. C'est la règle de toutes les armes à
  feu du jeu.
- **Précision.** La précision de départ des deux armes est 90 (script `HitChance`), sous le plafond du jeu de 95 ;
  s'y ajoutent la compétence Visée (+4 par niveau) et les malus de distance, de mouvement, de lumière et de panique
  (vérifié : `CombatManager.calculateHitChanceData`, `CombatConfigKey.MAXIMUM_START_TO_HIT_CHANCE`). Un pistolet
  sauvegardé garde sa propre précision (vérifié : `HandWeapon.save`, `HandWeapon.load`) : ceux d'avant la 0.2.8 ont
  encore 50, et le mod les passe à 90 quand on les prend en main (`OnEquipPrimary`) ou, depuis la 0.5.6, quand on
  arrive dans la partie en les tenant (voir « Multiplicateur de dégâts »).
- **Désintégration, option « Un tir tue un zombie » désactivée** (comme avant la 0.2.8).
  1. `OnWeaponHitCharacter` arrive avant que le jeu retire les dégâts (vérifié : `IsoGameCharacter.Hit`, 42.22.2).
     Le mod y fait le tirage et note la santé du zombie.
  2. À l'image suivante (`OnTick`) : si la santé a baissé, le tir a porté, et le mod appelle
     `zombie:Kill(arme, tireur)` puis ajoute le zombie au compteur du tireur (`Kill` ne le fait pas, vérifié :
     `IsoGameCharacter.Kill`). Si la santé n'a pas bougé, le jeu a ignoré le tir (vérifié :
     `CombatManager.getHitData`) : rien ne se passe.
  3. En multijoueur, seul le serveur fait le tirage et tue (`not isClient()`, 0.5.7) ; jusqu'à la 0.5.6, c'était
     `zombie:isLocal()`, vrai aussi chez le joueur qui contrôle le zombie. `isRemoteZombie()` ne convient pas non plus : il vaut vrai en solo, faute de propriétaire réseau (❌ en 0.2.4, corrigé en 0.2.5 ; vérifié :
     `NetworkZombieComponent.isRemote`, `NetworkComponent.isLocal`).
  4. Le Lua du jeu (Kahlua) n'a pas `next()` : le mod compte lui-même les zombies en attente (❌ en 0.2.2, corrigé
     en 0.2.3).
- **Tirage de la désintégration.** En solo, `ZombRand(100)`. En multijoueur, avec « Un tir tue un zombie », chaque
  côté (tireur, serveur, autres joueurs) doit tomber sur le même résultat : il est calculé à partir du seul numéro
  réseau du zombie (`getOnlineID`, `rollPercent`, 0.5.2). Jusqu'à la 0.5.1, les dégâts du coup entraient aussi dans
  le calcul ; ils ne sont pas les mêmes chez le tireur et au serveur (1,29 contre 3,47 pour un même tir, ❌ essai
  multijoueur local du 05/12/2026 avec le Rayon du Visiteur de Knox Visitor, même calcul). Option désactivée : la
  désintégration tue vraiment, et le serveur seul la décide (0.5.7) : un vrai `ZombRand(100)` à chaque tir. Avant de tuer,
  il retire le zombie au joueur dont le jeu le fait bouger (`RRG.killZombie`, 0.5.10), sinon il revit : ✅ vu en jeu le
  29/12/2026. Même correction du tirage, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) : ✅ même tirage chez le tireur
  et au serveur (53, 2, 4).
- **Éclairs verts.** Une lumière `IsoLightSource` ajoutée avec `getCell():addLamppost()` puis retirée après 140 ms
  (tir), 220 ms (mort) ou 380 ms (désintégration) ; six éclairs au plus en même temps, et un éclair à moins de 3 cases
  d'un éclair allumé le prolonge au lieu d'en ajouter un. Les armes n'ont pas de flamme de tir (pas de
  `MuzzleFlashModelKey`), mais le jeu ajoute toujours sa propre lumière de tir : l'éclair vert s'y ajoute (vérifié :
  `EffectsManager.startMuzzleFlash`). L'éclair du tir part d'`OnWeaponSwingHitPoint` chez le tireur ; chez les autres
  joueurs, le jeu ne déclenche que `OnWeaponSwing` (❌ essai multijoueur local du 05/12/2026 : jusqu'à la 0.5.1, seul
  le tireur voyait l'éclair). Depuis la 0.5.2, `OnWeaponSwing` d'un autre joueur qui vise avec une arme à rayon
  allume le même éclair chez l'observateur ; un joueur qui ne vise pas pousse au lieu de tirer : pas d'éclair. Même
  correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) : ✅ à chaque tir (9 sur 9) ; le pistolet
  lui-même ✅ le soir du 05/12/2026.
- **Crépitement de la mort** (0.5.1). Joué par chaque joueur qui reçoit la mort du zombie, pour lui seul : un
  émetteur libre du monde posé sur le zombie (`getWorld():getFreeEmitter(x, y, z)`) et
  `playSoundImpl("RRG_Disintegrate", false, nil)`, qui n'envoie rien sur le réseau. Détail et preuves dans
  [multijoueur.md](multijoueur.md).
- **Multiplicateur de dégâts.** Au démarrage, le mod change les dégâts du script des deux armes (`DoParam`). Un
  pistolet déjà sauvegardé garde ses propres dégâts (vérifié : `HandWeapon.save`) : le mod les met à jour quand on le
  prend en main (`OnEquipPrimary`). ✅ testé en 0.2.6 (pistolet à rayons). Avec « Un tir tue un zombie », il ne
  compte plus contre les zombies. En multijoueur, le serveur et le jeu du joueur font chacun la mise à jour de leur
  côté, avec la même option (✅ 17/12/2026, serveur dédié : ×2 et ×3).
- **Pistolet déjà en main à l'arrivée** (0.5.6). Le jeu ne lance pas `OnEquipPrimary` pour l'arme qu'un joueur tient
  déjà quand il arrive dans la partie (chargement, connexion) : jusqu'à la 0.5.5, elle gardait sa précision et ses
  dégâts enregistrés, dans son jeu et sur le serveur, jusqu'à ce qu'on la range et la reprenne (❌ 17/12/2026, serveur
  dédié, après une reconnexion). Le mod fait donc la même mise à jour dans `OnCreatePlayer` (`RRG.refreshHeld`). Le
  serveur ne reçoit ni `OnCreatePlayer` ni `OnPlayerUpdate` pour un joueur connecté (mesuré le même jour) : le jeu du
  joueur lui envoie une commande `refreshHeld` (`OnClientCommand`), à la première image du jeu (`OnTick`, une fois),
  car envoyée pendant le chargement elle n'arrive pas (mesuré). La commande remet seulement les valeurs de l'option :
  sans risque si un joueur la répète. ✅ 17/12/2026 : dédié, hébergé (hôte et invitée), solo (gestionnaire seul).

## Les chiffres des armes

Le Pistolet à rayons rétro reprend les réglages du revolver du jeu (cellules chargées une par une) : dégâts 0,9 à
1,4 (proches du Revolver M625, 0,95 à 1,4), portée 16, bruit entendu à 50 cases, jamais d'enrayage
(`JamGunChance = 0`), 1 chance sur 80 de perdre un point d'état par tir (`ConditionLowerChanceOneIn`), état maximal
10, poids 1,6. Valeurs du jeu comparées : `media/scripts/generated/items/weapon.txt` (Pistolet M9 : `HitChance 50`,
dégâts 0,6 à 1,0, portée 15, bruit 100, 1 sur 200, poids 1,5 ; réparé avec un autre M9 et Visée 3, `fixing.txt`).

Un zombie a au plus 3,8 de santé (option du jeu « Résistance » : « Résistants » 3,5 à 3,8 ; « Normaux » 1,8 à 2,1 ;
« Fragiles » 0,5 à 0,8 ; « Aléatoire » 0,5 à 3,8). Option « Un tir tue un zombie » désactivée : 2 à 3 tirs au
corps, souvent un seul à la tête ; dans un bras ou une jambe, un tir ne fait presque rien.

## Le pistolet de 1954 (0.5.0)

Essai du joueur du 2026-12-04 : « c'est ok » (solo, sans détail point par point ; voir [essais.md](essais.md)).

1. **Le jouet inachevé** est un objet normal de catégorie `Memento` avec le tag `base:ismemento`, comme le Jouet
   pistolet à capsules du jeu (vérifié : `Base.Revolver_CapGun`, `scripts/generated/items/weapon.txt`). Ce n'est pas
   une arme : on ne peut ni le charger ni tirer avec.
2. **La recette** est une `craftRecipe` ordinaire, sans code Lua : `item 2 [Base.Amplifier] flags[NoBrokenItems]` et
   `item 1 [Base.ElectricWire]`, comme les radios de fortune du jeu (vérifié : `recipes/recipes_radio.txt`). Sans
   `NeedToBeLearn`, elle est connue de tous.
3. **L'usure.** À chaque tir d'une arme à feu chargée, le jeu fait perdre un point d'état avec une chance sur
   `ConditionLowerChanceOneIn`, sans bonus de la compétence Entretien pour une arme à feu (vérifié :
   `CombatManager.attackCollisionCheck` → `InventoryItem.damageCheck`, 42.22.2). 40 au lieu de 80, avec le même état
   maximal (10) : environ 400 tirs au lieu de 800 avant de casser, sans réparation.
4. **Le modèle 3D** est fait dans Blender par `dev/blender/pistolet1954.py` (règle du skill `pz-mod-docs` : tout
   nouveau modèle se fait dans Blender), puis écrit en `.x`, le format du pistolet à rayons, dans le même repère que
   le M9 du jeu (`M9_Pistol.x`). Pourquoi pas un FBX : le `.x` de ce mod est vu en jeu, dans la main et au sol,
   depuis la 0.2.0, alors que l'export FBX des armes n'est pas encore calibré. Le bas de la crosse est calé sur celui
   du M9 (mesuré dans `M9_Pistol.x`) : le point d'attache `Bip01_Prop2` du M9, qui place l'arme dans la main, est
   repris tel quel. Le point `muzzle` est au bord du réflecteur. Le banc `dev/test_1954.lua` relit les deux `.x` et
   compare ces points aux mesures.
5. **Posé au sol.** Pour une arme, le jeu tourne d'abord le modèle de (0°, 180°, 90°), puis applique l'inverse du
   point d'attache `world` ; pour un objet normal, seulement l'inverse de `world` (vérifié :
   `ItemModelRenderer.init`, `ModelInstanceRenderData.makeAttachmentTransform`, 42.22.2). Le pistolet fini a `world`
   = (x le plus grand du modèle, milieu, 0), tourné de 180 0 180, comme le Marteau du jeu (`models_weapons.txt`) :
   il se couche sur son côté gauche, les coupelles en l'air. Le jouet inachevé, avec le même maillage dans le même
   repère, a `world` tourné de 0 0 90 : c'est le même calcul, fait en une fois, et il se couche donc exactement comme
   le pistolet fini. Le banc fait ce calcul sur tous les sommets.
6. **La texture** (128 x 128) est cuite dans Blender (occlusion ambiante, arêtes) puis peinte par
   `dev/blender/p1954/peinture.py` : impressions de tôle lithographiée, usure jusqu'au métal, rouille, crasse,
   grain ; le bout de ruban adhésif et ses traits de crayon sont peints sur la crosse. Les icônes 32 x 32 viennent
   d'un rendu Blender réduit, lissé, ramené à 9 couleurs, avec un contour de 1 pixel ; les deux supports d'amplis y
   sont redessinés pixel par pixel (`pistolet1954_images.py`). `pz_style.py` : 100/100 pour les textures, les icônes
   et les rendus (mesures au CHANGELOG de la 0.5.0).
7. **Le butin** passe par le même code que le reste du mod (`RRG_Loot.lua`, côté serveur, avec le multiplicateur de
   butin) : `Antiques` 0,6, `CrateToys` 0,4, `PawnShopCases` 0,3, `ComicStoreCounter` 0,1. Le pistolet fini n'est
   dans aucune liste.
8. **Les sons.** Lâché ou cassé, il fait les bruits du Jouet pistolet à capsules du jeu (`CapGunRevolverDrop`,
   `CapGunRevolverBreak`) ; pour le reste, les sons du pistolet à rayons.

## Le butin

Les objets sont ajoutés aux listes `ProceduralDistributions` à `OnPreDistributionMerge`. Quand les options de la
sauvegarde sont connues (`OnInitGlobalModData`), le mod remet ses lignes avec le bon multiplicateur et relance
`ItemPickerJava.Parse()`, seulement là où le butin se remplit (pas chez un joueur en multijoueur) (vérifié : ordre de
`IsoWorld.init`). Même méthode que le mod Legendary Tactical Weapons.

| Objet | Listes (poids) |
|---|---|
| Pistolet à rayons rétro | `TestingLab` 1, `ArmyStorageGuns` 1, `PawnShopGunsSpecial` 1, `PoliceEvidence` 0,5, `ComicStoreCounter` 0,1 |
| Cellule d'énergie | `TestingLab` 4, `ArmyStorageElectronics` 3, `RadioFactoryComponents` 2, `ElectronicStoreMisc` 1 |
| Boîte de cellules d'énergie | `TestingLab` 1, `ArmyStorageAmmunition` 1 |
| Récits palpitants du pistolet à rayons, vol. 1 | `ComicStoreMagazines` 2, `BookstoreFantasySciFi` 2, `CrateMagazines` 0,3, `TestingLab` 0,5 |
| Pistolet à rayons de 1954 (inachevé) | `Antiques` 0,6, `CrateToys` 0,4, `PawnShopCases` 0,3, `ComicStoreCounter` 0,1 |

Pour comparer : dans `PawnShopGunsSpecial`, les armes du jeu ont un poids de 1 à 10 ; les revues d'électronique du jeu
ont un poids de 1 à 2.

- Une liste ne sert que si une pièce de la carte la tire (`Distributions.lua`). `LaboratoryLockers`, utilisée
  jusqu'en 0.2.6, n'est tirée par aucune pièce en 42.22.2 : les laboratoires ne donnaient rien. Depuis la 0.2.7, le
  mod utilise `TestingLab`, la liste des pièces `laboratory` (❌ en 0.2.6, corrigé en 0.2.7 ; vérifié :
  `Distributions.lua`, jar, `pz_where.py`).
- La revue était dans `BookstoreMisc`, qui passe après onze listes obligatoires des librairies : 0 % sur les trois
  premières étagères. Depuis la 0.2.7, elle est sur l'étagère de science-fiction (`BookstoreFantasySciFi`, une par
  pièce de librairie), avec le poids des magasins de BD (2). Depuis la 0.4.4, plus sur les présentoirs
  (`MagazineRackMixed`).
- Un pistolet trouvé hors réserve d'armes (laboratoire, comptoir de BD) est chargé ou accompagné de munitions 9 fois
  sur 10 au plus ; en réserve d'armes (`gunStorage`), il est vide (vérifié : `ItemPickerJava.doRollItemInternal`).
- Chances par meuble et adresses : [ou-trouver.md](ou-trouver.md).

## La revue et les recettes

- **Revue.** Comme les revues du jeu, elle appelle `ItemCodeOnCreate.onCreateRecipeMagazine` à sa création, qui note
  son titre (`literatureTitle`). Une fois lue, le menu propose « Relire » (« Lu(e) récemment »), et la relire ne
  réduit plus l'ennui ni le stress. Une revue créée avant la 0.2.7 n'a pas ce titre. La coche sur l'icône, elle,
  vient des recettes déjà connues (vérifié : `ISReadABook.lua`, `IsoGameCharacter.ReadLiterature`,
  `ISInventoryPane.lua` ; ⏳ pas testé en jeu). ✅ La revue apprend bien la recette (essai de la 0.2.3).
- **Recettes.** Pour une entrée qui se vide (pile, batterie), le nombre compte des utilisations : `71 [Base.Battery]`
  = la moitié d'une pile (`UseDelta 0.007`), `2000` = 2 % d'une batterie de voiture (`UseDelta 0.00001`). Les 2 piles
  de l'assemblage portent `ItemCount` : ce sont des piles entières (vérifié : `InputScript.isUsesPartialItem`). Le
  pistolet assemblé hérite de l'état du pistolet utilisé (`InheritCondition`), qui doit être déchargé et sans accessoires
  (`OnTest`, `RRG_Recipes.lua` : la recette le détruit avec ce qu'il contient). Le double-clic sur la boîte demande le
  nom complet de la recette, `RetroRayGun.RRG_OpenEnergyCellBox` (❌ en 0.1.0, corrigé en 0.2.0 ; un nom sans module
  est cherché dans `Base` : `ScriptBucketCollection.getScript`).
- **Apprendre l'assemblage** : `NeedToBeLearn = true`, `AutoLearnAny = Electricity:8` (comme la radio HAM de fortune
  du jeu, `recipes/recipes_radio.txt`), et `Researchablerecipes` sur le pistolet à rayons (« Recherche
  d'artisanat » au clic droit, dès Électricité 3 ; ✅ 2026-12-28, serveur dédié ; ⏳ l'apprentissage à Électricité 8). Cette
  recette est dans `module Base` depuis la 0.5.7 : un objet et une revue ne donnent que son nom court, que le jeu ne cherche
  que là. Avant, la recherche n'apparaissait jamais et « Afficher les recettes » ouvrait une liste vide sur la revue.
- **Catégories** : recettes du pistolet, des cellules et du pistolet de 1954 dans « Électricité »
  (`category = Electrical`), celles de la boîte dans « Empaquetage » (`category = Packing`). La fenêtre de fabrication de
  B42 affiche `IGUI_CraftingCategories_<Catégorie>` (`ISWidgetRecipeCategories.lua`), « Électricité » et « Empaquetage »
  en français (`IG_UI.json`) ; « Électrique » et « Emballage » (`IGUI_CraftCategory_*`), que disait l'ancien README, ne
  sont plus utilisés par l'interface.

## Modèles, textures, icônes et sons du pistolet à rayons

Refaits en 0.4.1 (⏳ pas encore vus en jeu d'après le CHANGELOG ; la 0.4.1 se charge sans erreur).

1. Le pistolet est construit par `make_model.py` dans le repère du Pistolet M9 du jeu (`M9_Pistol.x`) : la crosse est
   au même endroit, l'axe du canon à la même hauteur. Les points d'attache de `RRG_Models.txt` (`Bip01_Prop2` dans la
   main, `world` au sol, `muzzle` au bout du canon) sont donc repris tels quels. En 0.4.1, la boîte qui entoure le
   modèle n'a pas bougé (vérifié : même boîte au dixième de millimètre près, bout du canon toujours à 0,147 m) : les
   points d'attache restent bons.
2. Avant la 0.4.1, la texture était une palette : chaque couleur dépendait seulement de l'orientation de la face.
   Maintenant, chaque pièce a sa propre place dans la texture, à l'échelle (`texkit.py`), soit 330 pixels par mètre
   dans une texture de 128 x 128. La Machette du jeu est à 294 pixels par mètre.
3. La texture est peinte pixel par pixel : la couleur de la matière ; des reflets en bandes sur le métal ; l'usure
   des arêtes, les éclats et les rayures ; la crasse dans les creux, calculée par l'occlusion ambiante ; un grain fin.
4. Le maillage est allégé de 2 672 à 920 triangles : 12 côtés au lieu de 16 ; les faces cachées dans une autre pièce
   sont retirées ; les bagues de la crosse et du canon, en relief de moins de 2 mm, sont maintenant peintes. Les armes
   du jeu en ont le plus souvent de 80 à 558, et 936 au plus.
5. Les icônes du pistolet et de la cellule sont dessinées en pixel art à partir du modèle (`icone.py`) : 3 ou 4 tons
   par matière, pris dans la texture ; un contour sombre de 1 pixel ; pas de pixel à moitié transparent. `icon.png`
   (64 x 64, l'image du mod dans le menu Mods) est l'icône du pistolet agrandie deux fois, sans flou.
6. La cellule, la boîte et la revue gardent les maillages du jeu (pile, boîte de balles, magazine) ;
   `make_assets.py` repeint leurs textures sur la même disposition que celles du jeu. Celle de la cellule suit la
   disposition relevée dans le maillage de la pile du jeu (`WorldItems/Battery`) par Knox Visitor
   (`charge_style.py`). La revue tenue en main a l'apparence d'une revue ordinaire du jeu (`StaticModel = Magazine`) ;
   sa couverture se voit quand elle est posée au sol.
7. Chaque image est mesurée par `pz_style.py` (skill `pz-mod-docs`), qui la compare aux fichiers du jeu 42.22.2 :
   couleurs, pixels fluo, blanc pur, grain, aplats. Le rendu au sol passe de 70 à 100 sur 100 ; toutes les mesures
   sont dans le CHANGELOG de la 0.4.1.

**Sons.** Tous synthétisés par `make_assets.py`, sans enregistrement : mise en main, visée, grésillement à vide,
cellule qui entre (trois variantes), cellule qui sort, capot, tir (trois variantes), refroidissement, mise hors
tension, crépitement de la mort. Les sons de rechargement n'ont aucune note de musique (refaits en 0.2.6). Plusieurs
`clip` dans un son = une variante au hasard. Le pistolet reprend aussi des sons du jeu (`M9Break`, `M9Drop`,
`BulletImpact`, sons de la boîte de balles) : liste dans [sources.md](sources.md#ressources-de-tiers).

**Conseil de l'écran de chargement.** Le jeu prend toutes les clés de traduction qui commencent par `UI_quick_tip` :
celle du mod (`UI.json`) s'y ajoute (vérifié : `GameLoadingState.loadQuickTipList`, jar 42.22.2).

## Traductions

Le jeu affiche le mod dans sa langue ; une phrase qui manque reste en anglais. Vérifié dans le code du jeu 42.22.2
(détails dans [sources.md](sources.md#code-du-jeu-42222)) :

| Langue | Code | Fichiers (`mod/.../42/media/lua/shared/Translate/`) |
|---|---|---|
| Anglais | EN | `EN/` (`ItemName`, `Recipes`, `Tooltip`, `Sandbox`, et `UI` pour l'écran de chargement) |
| Français | FR | `FR/` (mêmes fichiers, plus `Mod.json`) |
| Espagnol | ES, ES_MX, ES_CL, AR | `ES/`, copié tel quel dans `ES_MX/`, `ES_CL/` et `AR/` ; plus `Mod.json` |
| Portugais du Brésil | PTBR | `PTBR/` ; plus `Mod.json` |
| Russe | RU | `RU/` ; plus `Mod.json` |
| Chinois simplifié | CN | `CN/` ; plus `Mod.json` |

- les traductions espagnole, portugaise, russe et chinoise sont faites par IA, annoncées comme telles ;
- l'espagnol du Mexique, du Chili et d'Argentine (`ES_MX`, `ES_CL`, `AR`) ne reprend pas `ES` tout seul : sans la copie, ces joueurs
  verraient l'anglais ;
- `Mod.json` traduit la description dans la liste des mods ; le nom reste « Knox Retro Ray Gun » ;
- le jeu prend lui-même ses polices russe et chinoise ; sa police chinoise n'a pas tous les caractères simplifiés :
  certains ne s'affichent pas, dans le mod comme dans les textes du jeu (⏳ à voir en jeu) ;
- contrôle : `python3 -I -B <skill pz-mod-docs>/scripts/check_translations.py . --game "<dossier Java du jeu>"`.

## Compatibilité avec le jeu et les anciennes versions

- **Ce que le mod change dans le jeu de base** : aucun fichier du jeu n'est remplacé. Le mod ajoute des lignes aux
  listes de butin et écoute des événements. Il enveloppe une seule fonction du jeu, `AcceptItemFunction.AmmoStrap_Bullets`
  (`RRG_AmmoStrap.lua` : la cartouchière accepte les cellules), et `RRG_Volume.lua` appelle
  `SystemDisabler.setEnableAdvancedSoundOptions`. Ses fichiers de traduction portent
  les mêmes noms que ceux du jeu, mais le jeu les fusionne : le journal les signale comme « overrides » sans
  conséquence (vérifié : `Translator.loadFiles` → `tryFillMapFromMods`, 42.22.2).
- **Noms préfixés** : `RetroRayGun.`, `RRG_`, `retroraygun:`.
- **Partie d'avant la 0.2.8** : elle reçoit l'option « Un tir tue un zombie » activée (le jeu donne leur valeur par
  défaut aux options absentes de la sauvegarde, `SandboxOptions.load`, et le mod prend aussi « activée » si la valeur
  manque ; ⏳ pas testé), et ses pistolets passent à la précision 90 quand on les prend en main, ou dès l'arrivée
  dans la partie s'ils sont déjà en main (0.5.6).
- **Partie de la 0.3.0** : les pistolets de politesse et les papiers de l'histoire n'existent plus dans ce mod : ils
  disparaissent de la partie (comme les objets d'un mod retiré). Le site déjà construit, fait de tuiles du jeu, reste
  en place avec ses cellules ; la marque « Secteur 7 » de la carte risque d'afficher sa clé brute
  (`IGUI_RRG_MapNote`) : on peut l'effacer sur la carte. Les options du site et des papiers restent dans la
  sauvegarde sans effet. Seules les parties de test de l'auteur sont concernées. ⏳ pas testé.
- **Partie existante** : le mod peut être ajouté en cours de partie. Les recettes sont disponibles tout de suite ; le
  butin n'apparaît que dans les conteneurs pas encore générés (⏳ pas testé).
- **Passer de la 0.4.x à la 0.5.x** : rien ne change pour les pistolets à rayons, les cellules et la revue déjà dans
  la partie. Le pistolet de 1954 n'apparaît que dans les meubles pas encore ouverts (⏳ pas testé).
- **Retirer le mod** : les objets du mod disparaissent de la partie ; les cadavres squelettes restent des squelettes,
  car c'est un état du jeu de base (⏳ pas testé). Faire une copie de la sauvegarde avant.
- **Autres mods** : testé en même temps que le mod Ray Saber (alors appelé Plasma Saber), sans conflit (jusqu'à la
  0.2.8). Chargé sans erreur avec les quatre autres mods de la série et Dragon Bloodline (essai de la 0.4.1, le
  2026-12-01) ; essai de la 0.5.1 dans une partie de Knox Visitor (2026-12-04).
- **Pour jouer à plusieurs**, tout le monde doit avoir la même version (`modversion` dans `mod.info`).
