# Essais : bancs hors jeu et essais en jeu

L'historique détaillé des essais (date, version, journal, résultat) reste au [CHANGELOG](../CHANGELOG.md). Ici : les
bancs, les contrôles avant une version, l'état de chaque fonction en jeu et les fichiers à lire après un essai.

## Bancs hors jeu

| Banc | Ce qu'il vérifie |
|---|---|
| `dev/test_effect.lua` (21 cas) | Simule l'effet du rayon hors jeu, avec le comportement vérifié du jeu : un tir tue (santé 0,5 à 3,8, bras ou jambe, corps, tête, dégâts minuscules), tir ignoré, deux tirs, désintégration visuelle, autre arme, côtés joueur et serveur du multijoueur ; option désactivée (tir qui porte, tir ignoré, mort du tir, zombie contrôlé ailleurs) ; précision du script = celle du mod ; 0.5.2 : chez un autre joueur, la mort reçue avant le coup relayé (squelette si le tueur tient le pistolet à rayons ou celui de 1954 ; pas pour une hache, le joueur de ce jeu, un tueur inconnu, ni sur le serveur) et le même tirage chez le tireur et au serveur malgré des dégâts différents (1,29 et 3,47) ; coup de crosse ou coup de pied, arme à rayon en main (solo, serveur, tireur ; en visant ou non ; pistolet de 1954 ; option désactivée) : jamais compté comme un tir. La santé y est un float, comme dans le jeu (`string.pack`). Les bugs des 0.2.2 et 0.2.4 y échouent. Sans argument, il lit `mod/.../RRG_Effect.lua`. |
| `dev/test_1954.lua` (24 cas) | Le pistolet de 1954, avec les fichiers du mod et ceux du jeu (chemin réglable par `PZ_MEDIA`) : objets et stats (4 cellules, portée 12, usure 40, même rayon), sons, icônes, traductions des 8 dossiers de langue ; recette et réparation (objets du jeu qui existent) ; modèles (`.x` relus : sens des faces, budget, bout du canon, crosse sur le M9, pose au sol calculée comme `ItemModelRenderer.init`) ; effet du rayon avec cette arme (un tir tue, tirs ignorés, désintégration, côtés joueur et serveur, multiplicateur, précision, pistolet déjà en main à l'arrivée : solo, joueur, serveur, 0.5.6) ; éclair vert ; crépitement de la mort joué chez chaque joueur pour lui seul, pour les deux armes (0.5.1) ; butin chargé sur `ProceduralDistributions.lua` du jeu ; limites de Kahlua sur tous les fichiers Lua (`luac -p`, `goto`, `math.random`, `os.clock`, `next()`, chaînes ASCII). |
| `dev/mutations_1954.py` (79 mutations) | Casse le mod de 79 façons, sur une copie, et vérifie que `dev/test_1954.lua` ou `dev/test_effect.lua` (0.5.2) échoue à chaque fois : arme oubliée par l'effet, mauvais chiffres, objet du jeu inexistant, mauvaise liste ou mauvais poids de butin, pose au sol fausse, main décalée, son inconnu, accent dans une chaîne Lua, `math.random`, une clé absente en russe ou en espagnol du Mexique, 3 mutations du crépitement (0.5.1), 6 du multijoueur (0.5.2 : squelette chez les autres joueurs, tirage qui dépend des dégâts…), 4 du coup de crosse (0.5.2), 7 du pistolet déjà en main à l'arrivée (0.5.6)… |
| `dev/test_volume.lua` | (0.5.9) Les sons du mod suivent le réglage *Volume des sons* du jeu, et eux seuls ; 5 versions cassées, toutes attrapées |

Lua 5.3 ou plus récent (`brew install lua`) pour imiter la santé en nombre à virgule du jeu. Le compte des mutations
comprend les 2 mutations de fichiers (`FILE_OPS` : icône absente, modèle remplacé) : 77 changements de texte + 2 =
79 (compté le 2026-12-29 ; 74 le 2026-12-27, 65 le 2026-12-17, 58 le 2026-12-05). En 0.5.1, il y en avait 48 (46 + 2) : le CHANGELOG de la 0.5.1 et l'ancienne version de
cette page disaient 46, sans les 2 mutations de fichiers.

## Avant chaque version

- `luac -p` sur chaque fichier Lua du mod ;
- `lua dev/test_effect.lua` doit passer (21 cas) ;
- `lua dev/test_1954.lua` doit passer (24 cas) ;
- `lua dev/test_volume.lua` doit passer ;
- `python3 -I -B dev/mutations_1954.py` : les 79 mutations doivent être tuées (un des deux bancs échoue sur chacune) ;
- `python3 -I -B <skill pz-mod-docs>/scripts/kahlua_limits.py mod` : aucune fonction au-dessus de 200 locales ;
- `python3 -I -B <skill pz-mod-docs>/scripts/check_translations.py . --game "<dossier Java du jeu>"` ;
- les appels Lua sont vérifiés contre Umbrella et contre les fonctions de base du jeu (Kahlua et `stdlib.lua`) ;
- les scripts sont vérifiés contre pz-scripts-data ;
- `python3 -I -B <skill pz-mod-docs>/scripts/check_readme.py .` sans erreur.

Le 2026-12-05, sur la 0.5.2 : `test_effect.lua` 19 cas OK, `test_1954.lua` 21 cas OK, `mutations_1954.py` 58 / 58
tuées.
Le 2026-12-17, sur la 0.5.6 : `test_effect.lua` 20 cas OK, `test_1954.lua` 21 cas OK, `mutations_1954.py` 65 / 65
tuées.
Le 2026-12-31, sur la 0.5.11 : `test_effect.lua` 21 cas OK, `test_1954.lua` 24 cas OK, `test_volume.lua` OK,
`mutations_1954.py` 79 / 79 tuées. En jeu (42.23.0, solo, dédié, hébergé) : version chargée partout, pistolet rechargé,
tir en l'air compté, aucune erreur Lua ; pas de vrai tir sur un zombie (souris hors de la fenêtre du jeu).

## État des essais en jeu

Les essais en jeu du joueur sont en **solo** (jeu 42.22.2, souvent en `-debug`). Un essai multijoueur local réel a
eu lieu le 2026-12-05 (serveur dédié local et deux jeux sur le même Mac). Le détail de chacun est au CHANGELOG.

| Fonction | État | Version, date |
|---|---|---|
| Chargement du mod, traductions FR/EN, page d'options | ✅ | 0.1.0 à 0.2.0 ; 0.4.1 se charge sans erreur avec les autres mods de la série (2026-12-01) |
| Pistolet en main, tir, rechargement cellule par cellule | ✅ | 0.1.0, 0.2.0 |
| Squelette à la mort, éclair vert, sons | ✅ | 0.2.1 |
| Boîte : double-clic, 16 cellules ; charger depuis une boîte rangée dans un conteneur | ✅ | 0.2.1 ; 0.2.8 (2026-11-29) |
| La revue apprend la recette d'assemblage | ✅ | 0.2.3 (recette lue dans `players.db`) |
| Désintégration (option désactivée) | ✅ | 0.2.6 ; multijoueur 0.5.10, 2026-12-29 (42.23.0), vrais tirs à 100 % : squelette sur le serveur et chez les deux joueurs, dédié et hébergé (❌ avant la correction : le zombie se relevait) |
| Tir visé, option « Un tir tue » désactivée (dégâts du jeu, membres ×0,05, tête ×3) | ✅ | 0.5.6, 2026-12-20, serveur dédié : 0,02 et 0,03 dans un membre, 6,46 à la tête ; squelette chez le tireur et chez l'autre joueur |
| Multiplicateur de dégâts | ✅ | 0.2.6 (à 0,25) ; multijoueur 2026-12-17 (×2, ×3 : serveur et joueur à jour à la prise en main ; à l'arrivée depuis la 0.5.6) |
| Nouveaux sons de rechargement | ✅ | 0.2.6 (avis du testeur) |
| Sons qui suivent le réglage *Volume des sons* du jeu ; petits bruits qui baissent avec la distance | ✅ | 0.5.9, 2026-12-28, solo, serveur dédié, partie hébergée (42.23.0), son enregistré : silence à 0, un quart de la force à 2 par rapport à 8 ; cellule et visée plus entendues à 30 cases |
| Un tir tue un zombie ; tirs ignorés rendus ; désintégration visuelle | ✅ | 0.5.1, 2026-12-04 : 15 tirs, 9 zombies tués en squelette dont 1 désintégré, 6 tirs ignorés |
| Zombie touché par le pistolet et par la hache d'un autre joueur : même corps dans tous les jeux | ✅ | 0.5.10, 2026-12-28 (42.23.0), vrai tir puis coup de hache rejoué : squelette sur le serveur et chez les deux joueurs, dédié et hébergé |
| Zombie en gilet pare-balles, *Défense maximum des armures de zombies* à 100 : un tir tue | ✅ | 0.5.10, 2026-12-29 (42.23.0) : mort et reste mort sur le serveur et chez les deux joueurs (dédié, hébergé), et en solo ; avant, il revivait en 0,1 s. Vrai tir en hébergé : squelette partout |
| Crépitement de la mort, une seule fois (solo) | ✅ | 0.5.1, 2026-12-04 (« crépitement ok une fois ») |
| Pistolet de 1954 | ✅ général | 0.5.0, 2026-12-04 : « c'est ok », sans détail des 7 points du CHANGELOG |
| Peinture de la 0.4.1 (main, sol, tir depuis le bout du canon, cellule, boîte, revue, icônes) | ⏳ | pas notée au CHANGELOG |
| Recettes d'assemblage et de cellules, rangement dans une boîte, réparation | ✅ | 0.5.5, 2026-12-17, serveur dédié (banc de pz-modkit, Électricité 4) : assemblage (état 10/10), 4 cellules d'une pile, cellules d'une batterie de voiture, réparation 3 → 4 sur 10 (3 débris), boîte ouverte (+16) et refaite (−16) ; la revue apprend la recette (serveur et joueur d'accord) ; pistolet de 1954 fini |
| Apprentissage par « Recherche d'artisanat » (Électricité 3) ; « Afficher les recettes » sur la revue | ✅ | 2026-12-28, serveur dédié (0.5.7) ; la recherche n'apparaissait jamais avant |
| Assemblage avec un pistolet chargé et un vide : le vide est pris | ✅ | 2026-12-28, dédié, hébergé et solo (0.5.7) |
| Poudre tirée des balles, cellules intactes ; cellules dans la cartouchière | ✅ | 2026-12-28, serveur dédié (0.5.7) |
| Apprentissage à Électricité 8 | ⏳ | — |
| Multiplicateur de butin, butin des laboratoires et des librairies (0.2.7) | ⏳ | — |
| « Relire » sur la revue (0.2.7) ; infobulles de la 0.4.3 | ⏳ | — |
| Partie d'avant la 0.2.8 (option activée, précision 90), partie de la 0.3.0 | ⏳ en partie | précision 90 ✅ 0.5.6, 2026-12-17 (pistolet faussé à 50 : à la prise en main, et en main à l'arrivée : dédié, hébergé, solo) ; l'option et la partie de la 0.3.0 ⏳ |
| Espagnol, portugais du Brésil, russe, chinois simplifié (0.5.1) | ⏳ | — |
| Liens avec Knox Visitor (cellules de la caisse K-7) et Knox Ray Generator (cellules acceptées) | ⏳ | écrits dans les autres mods, pas notés au CHANGELOG de ce mod |
| **Multijoueur** | ❌ puis ✅ | essai local du 2026-12-05 sur la 0.5.1 : cadavre normal chez l'autre joueur, éclair du tir vu du seul tireur, tirage différent entre le tireur et le serveur ; corrigés en 0.5.2. Même correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2, 2026-12-05 après-midi : squelette 3 sur 3, même tirage, éclair 9 tirs sur 9) ; le pistolet lui-même ✅ le soir du 2026-12-05 (serveur dédié : tue d'un tir, squelette chez le tireur, l'autre joueur et le serveur, éclair vu de l'autre joueur, une charge par tir). Protocole : [multijoueur.md](multijoueur.md#tester-à-plusieurs) |
| Coup de crosse, arme à rayon en main : jamais compté comme un tir (0.5.2) | ⏳ | vérifié seulement sans régression sur le Rayon du Visiteur (Knox Visitor 0.5.2, 2026-12-05 vers 17 h : les tirs tuent toujours) ; pas avec ce pistolet ([technique.md](technique.md#le-rayon)) |

## Fichiers à lire après un essai

Lus en lecture seule. Les résultats vont dans le [CHANGELOG](../CHANGELOG.md).

| Fichier | Ce qu'on y trouve |
|---|---|
| `~/Zomboid/console.txt` | Journal de la dernière partie, avec les lignes `[RetroRayGun]` (celles des tirs en mode `-debug`) |
| `~/Zomboid/Logs/<date>_DebugLog.txt` | Le même journal, avec l'heure de chaque ligne : sert à savoir quelle version du mod était chargée |
| `~/Zomboid/Saves/<mode>/<partie>/players.db` | Recettes connues du personnage (le jeu n'écrit rien dans le journal quand on lit une revue) |
| `~/Zomboid/Saves/<mode>/<partie>/map_sand.bin` | Options de la partie |
| `~/Library/Logs/DiagnosticReports/`, `hs_err_pid*.log` (dossier `Contents/Java/` du jeu) | Rapports de plantage natif (macOS, Java) |

**Lignes du mod dans `console.txt`** : une quand le multiplicateur de butin de la sauvegarde change (« loot multiplier
from the save options »), une par liste de butin introuvable (« loot list not found ») ; avec le jeu lancé en `-debug`, deux par coup
d'une arme à rayon (« hit zombie… » puis « one-hit kill: health … -> 0.0001 »), « one-hit kill cancelled » quand le
jeu a ignoré le tir, « zombie dead -> skeleton=… » à la mort, « old ray gun: hit chance set to 90 » pour un ancien
pistolet. En multijoueur, chez un joueur qui n'a pas tiré (0.5.2) : « zombie … killed by … holding a ray weapon
(another player): skeleton here too ». Coup de crosse ou de pied, arme à rayon en main (0.5.2) : « shove zombie …
with a ray weapon in hand (not a shot) ». Option désactivée : « disintegrate… », « disintegrate cancelled… », en
solo et sur le serveur seulement (0.5.7).

**Mode debug.** Avec `-debug`, Ctrl+A et Ctrl+D sont des raccourcis cachés du jeu : apparition d'un taureau (plante
en solo) et mort instantanée (`NetworkPlayerAI.checkDebugInput`). Si Ctrl sert à viser, visez au clic droit. Pour
trouver vite un objet : menu de debug > « Liste des objets », chercher « 1954 » ou « rayons ».
