# Historique des versions

Chaque version correspond à une itération : modifications, puis test en jeu. Le numéro est celui de `modversion` dans `mod.info`, et chaque version a son tag git (`v0.2.0`…).

Légende des tests : ✅ vérifié en jeu · ❌ problème trouvé · ⏳ pas encore testé

## 0.5.11 — 31/12/2026 (fichiers Blender du dépôt)

Rien ne change en jeu : le mod, ses modèles et ses textures sont les mêmes qu'en 0.5.10. Cette version ne touche que deux
fichiers de travail du dépôt, qui ne sont pas dans le mod envoyé sur le Workshop. Depuis la 0.5.0, les deux fichiers Blender du
pistolet de 1954 gardaient le chemin du dossier personnel de la machine qui les avait faits.

### Ce qui change pour les joueurs
- Rien. Le dossier `mod/` ne change que par son numéro de version.

### Technique
- `dev/blender/pistolet1954.blend` et `pistolet1954_inacheve.blend` : réenregistrés sans ce chemin. Blender écrit le dossier de son
  navigateur de fichiers dans le `.blend`, et le fichier est compressé : `grep` ne le voyait pas. Maillages, UV, matières et
  texture liée sont identiques ; seule une image de cuisson vide, que rien n'utilisait, n'y est plus.
- `dev/blender/pistolet1954.py` : `save_blend` vide ce dossier avant d'enregistrer, et n'écrit plus de copie `.blend1`. Contrôle :
  `zstd -dc dev/blender/pistolet1954.blend | strings | grep -c /Users/` donne 0 ([docs/developper.md](docs/developper.md)).
- Rejoué dans Blender 5.3 : le nouveau script écrit les mêmes `.x` et les mêmes mesures qu'un second passage de l'ancien, à l'octet
  près. L'ancien script ne donne pas deux fois le même résultat : la couverture UV varie à la troisième décimale, et la cuisson de
  Cycles a son bruit. Les modèles et les textures du mod n'ont donc pas été refaits.

### Tests en jeu
- ✅ 31/12/2026, jeu 42.23.0, banc de pz-modkit, filmé, avec le reste de la série Knox et Deadhide : solo, serveur dédié à deux et
  partie hébergée. La 0.5.11 est chargée sur le serveur et dans chaque jeu. Le pistolet à rayons est donné, pris en main et
  rechargé ; on le voit dans les mains et le joueur vise avec. Un tir en l'air fait passer les munitions de 8 à 7. Aucune erreur Lua
  du mod.
- ⏳ Pas de vrai tir sur un zombie : la souris n'était pas sur la fenêtre du jeu, et le banc ne la bouge pas. Le code du mod n'a pas
  changé depuis la 0.5.10, dont les tirs ont été vus en jeu le 29/12/2026 dans les trois modes.
- Bancs hors jeu : `test_effect.lua` 21 cas, `test_1954.lua` 24 cas, `test_volume.lua` 12 sons, `mutations_1954.py` 79 / 79.
  pz-modkit 0.5.172 : les mêmes trois notes qu'en 0.5.10, sans erreur ni avertissement.

## 0.5.10 — 28/12/2026 (à deux sur le même zombie)

### Ce qui change pour les joueurs
- **À plusieurs, un zombie tué par deux joueurs en même temps pouvait finir en squelette dans un jeu et en cadavre ordinaire dans
  l'autre** : l'un au pistolet à rayons, l'autre à la hache. Tout le monde voit maintenant la même chose, selon l'arme qui l'a tué.
- **Sur un serveur, avec « un tir tue un zombie » décochée, un zombie désintégré se relevait aussitôt**, sans une égratignure. La
  désintégration le tue vraiment.
- **Sur un serveur où l'armure des zombies peut tout arrêter** (*Défense maximum des armures de zombies* à 100), **un zombie en gilet
  pare-balles touché par un rayon se relevait aussi.** Il meurt.

### Technique
- Dans le jeu d'un joueur, le coup d'un autre joueur, relayé par le serveur, peut arriver entre son propre tir et la mort du zombie.
  Il posait ou effaçait la marque du rayon. Il ne la touche plus, et une mort de la main d'un autre se lit à l'arme qu'il tient
  (`otherPlayer`, `killedByRemoteRay`, `RRG_Effect.lua`).
- Mort donnée par le serveur (`RRG.killZombie`) : le zombie est d'abord retiré au joueur dont le jeu le fait bouger (`setOwner(nil)`,
  `setOwnerPlayer(nil)`). Sinon ce jeu, qui ne sait rien de cette mort, renvoie l'état d'avant, et le zombie revit pour tous en un
  dixième de seconde (mesuré en jeu, 42.23.0).
- `dev/test_effect.lua` : cinq cas de plus, où un zombie mal tué revit comme dans le jeu ; `dev/mutations_1954.py` : 79 mutations.

## 0.5.9 — 28/12/2026 (les sons)

### Ce qui change pour les joueurs
- **Les sons du mod suivent enfin le réglage *Volume des sons* du jeu.** Ils l'ignoraient : à 2 sur 10, ils arrivaient à
  pleine force, et même à 0 on les entendait. C'est un défaut du jeu, qui touche les sons de tous les mods. Ils se taisent
  maintenant à 0, et baissent avec le reste. À 8 sur 10, ils sont donc un peu moins forts qu'avant.
- **Des petits bruits s'entendaient très loin à pleine force : cellules, trappe, visée, clic à vide, refroidissement.**
  Ils portent maintenant à leur distance prévue.
- **Les deux pistolets ne faisaient aucun bruit quand on les rangeait à l'étui**, ni quand on les en décrochait. Ils prennent les
  bruits des pistolets du jeu.
- **En chinois, plusieurs phrases disaient le contraire** : la police chinoise du jeu n'a pas le caractère « 没 » (« pas ») et ne
  dessine rien à sa place. L'assemblage semblait demander un pistolet chargé, au lieu d'un pistolet vide. Ces textes emploient maintenant des mots qu'elle sait écrire.

### Technique
- Portée : le jeu affaiblit un son à partir de `distanceMin`, 10 cases d'origine. Un son réglé à 10 cases ou moins (`distanceMax`)
  n'était donc jamais affaibli. `distanceMin = 1` ajouté à 12 fichiers (10 sons).
- Volume : `lua/client/RetroRayGun/RRG_Volume.lua`. Le jeu joue un fichier `.wav` dans un groupe à part
  (`FMODManager.channelGroupInGameNonBankSounds`), dont il ne règle jamais le volume. On recopie le réglage dans le volume par son
  du jeu (`GameSound:setUserVolume`), qui ne compte que si `SystemDisabler.setEnableAdvancedSoundOptions(true)`. Le jeu
  remet cette option à faux en quittant la partie : son bouton *Advanced* ne doit pas apparaître dans les options (lu dans le code).
- Nouvel essai hors jeu `dev/test_volume.lua` : 12 sons, 5 mutations sur 5.
- `AttachSound` et `DetachSound` ajoutés aux deux armes : la barre rapide ne joue rien si l'objet n'en nomme pas.
- `dev/test_1954.lua` : portée de tous les sons, bruits de l'étui.

### Tests en jeu
- 42.23.0, solo, serveur dédié à deux et partie hébergée, sans erreur Lua du mod : [docs/essais.md](docs/essais.md).

## 0.5.8 — 28/12/2026 (zombies en gilet pare-balles)

### Ce qui change pour les joueurs

- **Zombies en gilet pare-balles, option du jeu *Défense maximum des armures de zombies* à 100** (85 d'origine) :
  le pistolet à rayons ne les tuait jamais au torse, même en vingt tirs. Un tir tue maintenant aussi ceux-là. Au réglage d'origine,
  rien ne change.

### Technique

- `RRG_Effect.lua` (`RRG.armorStops`, `RRG.killArmored`) : à 100, les dégâts du jeu valent 0, la santé descendue à presque rien ne passe
  pas à zéro, et le mod la rendait. Là où le jeu décide (solo, serveur), le mod tue. Un tir raté (« Chances d'infliger des dégâts »)
  garde ses dégâts, que le jeu ignore : il ne tue toujours pas.
- `dev/test_effect.lua` : 21 cas. Essayé avec les vraies classes du jeu 42.23.0, sans fenêtre : gilet de l'armée, tir au torse.

### Tests en jeu

- ✅ Solo, serveur dédié et partie hébergée, 28/12/2026 (jeu 42.23.0, banc de pz-modkit, filmé), zombie en gilet pare-balles : à
  100, un tir sans aucun dégât (donné au moteur du jeu par le banc) tue, et compte pour le joueur ; un tir que le jeu ignore ne tue
  pas ; à 85, un tir sans dégât ne tue pas non plus. Aucune erreur Lua du mod.
- ⏳ Un vrai tir visé sur un zombie en gilet, armure à 100.

## 0.5.7 — 28/12/2026 (cellules à l'abri de la recette de poudre, zombies tués au bon joueur)

Trouvé en relisant la série par situations de jeu.

### Ce qui change pour les joueurs

- **Les cellules d'énergie ne se changent plus en poudre à canon.** La recette du jeu qui tire de la poudre des munitions
  les acceptait et les détruisait : en démontant ses balles, on pouvait perdre ses cellules. La cartouchière du jeu les
  accepte toujours.
- **Assembler un pistolet à rayons ne détruit plus un pistolet chargé.** La recette prenait le premier pistolet de
  l'inventaire, avec ses balles, son chargeur et ses accessoires, même quand un pistolet vide était à côté. Elle demande
  maintenant un pistolet déchargé et sans accessoires ; l'infobulle de la recette le dit.
- **« Recherche d'artisanat » sur un pistolet à rayons** n'apparaissait jamais. Dès Électricité 3, elle apprend maintenant
  l'assemblage, sans la revue. Et « Afficher les recettes » sur la revue ouvrait une liste vide.
- **Écran partagé**, en multijoueur : les zombies tués par le pistolet du joueur 2 étaient comptés au joueur 1.
- **Multijoueur** : deux joueurs tirent ensemble sur un zombie, le premier rate et le second le tue : le second ne voyait pas
  ce zombie dans ses tués avant de se reconnecter. Corrigé aussi quand l'autre tient l'arme d'un autre mod Knox.
- **Multijoueur, option « Un tir tue un zombie » désactivée** : un zombie pouvait se désintégrer chez un joueur et rester
  vivant pour le serveur et les autres. Le serveur décide maintenant seul.
- **Multijoueur** : un autre joueur qui repoussait un zombie en visant, un pistolet à rayons en main, faisait un éclair vert
  sans tirer.
- **Option *Multiplicateur de butin du pistolet à rayons* changée sur un serveur en marche** : elle ne comptait qu'au redémarrage suivant. Elle est maintenant
  prise en compte en 10 minutes de jeu, pour les meubles pas encore ouverts.

- Les infobulles de la revue et du pistolet de 1954 avaient des lignes trop longues, qui sortaient de l'écran. Elles sont
  coupées, dans les 9 langues.

### Technique

- `RRG_Items.txt` : `EnergyCell` sans l'étiquette `base:ammo`, que `GatherGunpowder` demande (`mode:destroy`).
  `RRG_AmmoStrap.lua` (nouveau, `lua/server`) enveloppe `AcceptItemFunction.AmmoStrap_Bullets`, qui la demandait aussi. Le
  réglage du butin des munitions suit `DisplayCategory = Ammo`, inchangé.
- `RRG_Recipes.lua` (nouveau, `lua/shared`) : `RetroRayGun.emptyGun`, `OnTest` de `RRG_AssembleRayGun`. Essayé avec les vraies
  classes du jeu 42.23.0, sans fenêtre : pistolet chargé seul, refusé et intact ; chargé et vide, le vide est pris dans
  les deux ordres.
- `RRG_Effect.lua` (`RRG.localPlayer`, `sendKills`) et `RRG_KillsClient.lua` : une connexion porte plusieurs joueurs et
  reçoit la réponse du serveur une seule fois ; elle dit maintenant le joueur visé (`onlineID`).
- `RRG_Recipes.txt` : `RRG_AssembleRayGun` dans `module Base`. Un objet ou une revue ne donne que le nom court d'une recette,
  et le jeu ne le cherche que dans `Base` (`getCraftRecipe`, `getResearchableRecipes`). Essayé avec les vraies classes du jeu
  42.23.0 : proposée à Électricité 3, 4 et 6, pas à 0 ni 2, puis apprise. La recette déjà apprise et son étoile de favori
  suivent le nom court : elles restent.
- `RRG_Effect.lua` (`doom`, `restoreIgnored`) : tous les tireurs d'un même tick sont gardés, plus seulement le premier ; un
  zombie déjà à 0,0001 est noté quand même, sans santé à rendre.
- `RRG_Effect.lua` (`disintegratePending`) : `Kill` seulement en solo et sur le serveur (`not isClient()`), plus d'après
  `isLocal()`, vrai aussi chez le joueur qui contrôle le zombie : chaque côté faisait son propre tirage.
- `RRG_ClientFX.lua` : `OnWeaponSwing` d'un autre joueur sort sur `isDoShove()`.
- `dev/test_effect.lua` : cas « écran partagé » et « seul le serveur désintègre ».
- README et page Workshop : un zombie touché par le rayon ne devient un squelette sans nouveau coup que dans les
  4 secondes (`RRG.RAY_HIT_MS`) ; recettes et réparation ne sont plus dites « pas vues en jeu » (vues le 17/12/2026).

### Tests en jeu

- Hors jeu ✅ : `dev/test_effect.lua` (20 cas), `dev/test_1954.lua` (23 cas), `dev/mutations_1954.py` (78 / 78).
- ✅ Serveur dédié, partie hébergée et solo (28/12/2026) : assemblage avec un pistolet chargé et un vide : le vide est pris, le
  chargé garde ses 10 balles.
- ✅ Serveur dédié : « Recherche d'artisanat » sur un pistolet à rayons (Électricité 3) ; « Afficher les recettes » sur la
  revue ; poudre tirée d'une balle, les 10 cellules intactes ; cellules et balles dans la cartouchière.
- ⏳ À deux : option « Un tir tue » désactivée et désintégration à 50 % ; pas d'éclair quand l'autre pousse en visant.
- ⏳ Écran partagé en jeu (il faut une seconde manette).

## 0.5.6 — 17/12/2026 (pistolet déjà en main à l'arrivée dans la partie)

Trouvé pendant la campagne d'essais du 17/12/2026 (banc de pz-modkit, serveur dédié, jeu 42.23.0). Un pistolet tenu
en main au moment où le joueur arrive dans la partie (chargement d'une sauvegarde, connexion à un serveur) ne passait
pas par la mise à jour de la prise en main : il gardait la précision et les dégâts enregistrés avec lui jusqu'à ce
qu'on le range et le reprenne, dans le jeu du joueur comme sur le serveur. Cela touchait les pistolets d'avant la
0.2.8 (précision 50) et ceux qu'on tenait quand l'administrateur a changé le multiplicateur de dégâts. Rien ne change
pour la partie, les objets ou les options.

### Ce qui change pour les joueurs

- Un pistolet à rayons (ou le pistolet de 1954) déjà en main à l'arrivée dans la partie prend tout de suite la
  précision 90 et les dégâts de l'option, en solo comme en multijoueur.

### Technique

- `RRG_Effect.lua` : `OnCreatePlayer` fait la mise à jour de la prise en main sur l'arme tenue (`RRG.refreshHeld`).
  Chez un joueur en multijoueur, une commande `refreshHeld` demande au serveur d'en faire autant (`OnClientCommand`).
  Elle part à la première image du jeu (`OnTick`, une seule fois) : envoyée pendant le chargement, elle n'arrivait
  pas au serveur (mesuré). Le serveur ne reçoit ni `OnCreatePlayer` ni `OnPlayerUpdate` pour un joueur connecté
  (mesuré). Les dégâts de base sont lus dans le script avant tout changement (`scriptBase`), même quand la prise en
  main passe avant `OnGameStart`.
- `dev/test_1954.lua` : cas « déjà en main à l'arrivée » (solo, joueur, serveur, mains vides, autre arme) ; le faux
  `Events` sait retirer un gestionnaire. `dev/mutations_1954.py` : 7 mutations de plus (65).
- `mod/workshop.txt` : version 0.5.6. README, `docs/technique.md`, `docs/multijoueur.md`, `docs/essais.md`.

### Tests en jeu

- Hors jeu ✅ : `dev/test_effect.lua` (20 cas), `dev/test_1954.lua` (21 cas), `dev/mutations_1954.py` (65 / 65).
- Serveur dédié ✅ (17/12/2026, jeu 42.23.0, banc de pz-modkit) : témoin, en 0.5.5 : pistolet faussé (précision 50,
  dégâts 5 à 6) en main de bob, gardé tel quel sur le serveur et chez bob après une reconnexion. Commande envoyée dans
  `OnCreatePlayer` (premier essai de correction) : bob corrigé, le serveur non (commande perdue). 0.5.6 : précision
  90 et dégâts 0,90 à 1,40 sur le serveur et chez bob, deux fois (redémarrage du serveur, puis reconnexion filmée).
- Partie hébergée ✅ : alice (invitée) reconnectée, et l'hôte après sauvegarde et relance de la partie : précision 90
  et dégâts de l'option des deux côtés.
- Solo ✅ en partie : le gestionnaire lancé dans le jeu (`triggerEvent("OnCreatePlayer")`) corrige le pistolet et
  n'envoie aucune commande ; le chargement d'une vraie sauvegarde ⏳ (le banc lance toujours une partie neuve).
- Vu le même jour, sans changement de code (0.5.5, serveur dédié) ✅ : multiplicateur ×2 puis ×3, pistolet repris en
  main : le serveur et le joueur font chacun la mise à jour ; la revue apprend la recette d'assemblage ; assemblage
  (état 10/10), 4 cellules d'une pile, cellules d'une batterie de voiture, réparation (3 débris électroniques, 3 → 4
  sur 10), pistolet de 1954 fini, boîte ouverte (+16) et refaite (−16). Une pile entamée par la recette de cellules
  peut afficher une utilisation de moins chez le joueur que sur le serveur (70 contre 71 sur 142) : le serveur fait
  foi et le jeu se réaligne au changement suivant (comportement du jeu, rien à corriger).
- Films de l'essai gardés hors du dépôt.
- Tir visé à la main ✅ (20/12/2026, serveur dédié, banc de pz-modkit, option « Un tir tue un zombie » désactivée) : le
  mod laisse les dégâts au jeu (aucun « one-hit kill » au journal du serveur) ; un zombie a pris deux tirs dans un
  membre (0,02 et 0,03), puis un à la tête (6,46) qui l'a tué. Chaque zombie tué compte une fois, sur le serveur comme
  chez le tireur, et devient un squelette chez le tireur et chez l'autre joueur. Désintégration réglée à 100 % : les
  dégâts du tir ont tué avant elle, zombie compté une fois ; ⏳ le cas où la désintégration elle-même tue (zombie
  resté en vie après le coup). Aucune erreur Lua du mod. Les zombies du banc ont 1,0 de santé (un zombie « normal »
  du jeu : 1,8 à 2,1) : un tir au corps leur suffisait.

## 0.5.5 — 12/12/2026 (la marque du Rayon expire)

Même défaut que dans Knox Visitor 0.5.9, corrigé le même jour : un zombie touché par un tir que le jeu ignore portait
la marque du rayon (`RRG_rayHit`) sans limite, et mourait ensuite en squelette pour une raison sans rapport (incendie,
voiture, un autre zombie). Trouvé pendant l'audit du 12/12/2026.

- En **solo et sur le serveur**, un tir ignoré efface la marque.
- Chez un **joueur en multijoueur**, la marque reste le temps que la mort du serveur arrive, puis expire au bout de
  4 s (`RRG.RAY_HIT_MS`).
- `mod/workshop.txt` : version 0.5.5.

### Ce qui change pour les joueurs

- Un zombie touché par un tir sans effet ne devient plus un squelette s'il meurt plus tard d'autre chose.

### Technique

- `RRG_Effect.lua` : `RRG_rayHitAt` posé à chaque tir ; `restoreIgnored` efface la marque quand le jeu a ignoré le tir
  et que c'est ce côté qui décide ; `disintegratePending` l'horodate aussi ; `onZombieDead` ignore une marque plus
  vieille que `RRG.RAY_HIT_MS`.
- `dev/test_effect.lua` : horloge simulée, cas « marque périmée », cas « marque fraîche » ; `dev/test_1954.lua` reçoit
  la même horloge.

**Tests** :

- Hors jeu ✅ : `dev/test_effect.lua` (20 cas), `dev/test_1954.lua` (21 cas).
- En jeu ✅ (16/12/2026, jeu 42.23.0, banc de pz-modkit, dédié, hébergé et solo) : sur le serveur (ou en solo), un tir
  du rayon que le jeu ignore rend sa santé au zombie et efface la marque au tick suivant ; une marque vieille de 5 s
  ne fait plus de squelette à la mort, une marque fraîche et un coup du rayon en font un. Dans le jeu d'un joueur, une
  marque fraîche donne le squelette à la mort envoyée par le serveur, une marque de plus de 4 s non. Aucune erreur Lua
  du mod. Le coup du rayon est lancé par le serveur (`OnWeaponHitCharacter`), pas par un vrai tir visé : le banc ne
  peut pas viser sans la souris (tir visé à la main : ✅ le 20/12/2026, voir la 0.5.6).

## 0.5.4 — 09/12/2026

**Les zombies tués au pistolet à rayons comptent tout de suite en multijoueur.** Sur un serveur, quand le jeu du joueur n'applique pas lui-même le coup mortel, c'est le serveur qui tue le zombie : il le comptait bien, mais l'écran du personnage (« Zombies tués ») du joueur ne l'apprenait qu'à sa prochaine connexion. Vu une fois sur le banc de pz-modkit, au milieu de 45 zombies : 3 tués pour le serveur, 1 dans le jeu du joueur (celui de la batte de baseball). Ailleurs (20 coups : joueur seul, autre joueur à côté, 40 zombies autour), le jeu appliquait le coup et comptait lui-même ; le correctif ne change rien quand les deux comptes sont déjà égaux. Trouvé en ré-essayant la série Knox avec la dernière version de pz-modkit ; sa règle `kills-not-sent` (0.5.46) le repère maintenant. Rien ne change dans le monde, ni en solo : une partie en cours prend la version telle quelle.

- `RRG_Effect.lua` : le tir mortel retient le tireur (`doom(zombie, attacker)`) ; à l'image suivante, si le zombie
  est mort, `RRG.sendKills` envoie au tireur son nombre de tués (`sendServerCommand`, module `RetroRayGun`, commande
  `kills`), aussi après une désintégration (`disintegratePending`). Serveur seulement.
- `client/RetroRayGun/RRG_KillsClient.lua` (nouveau) : `RRG.receiveKills` pose ce nombre avec `setZombieKills`,
  seulement s'il est plus grand (jamais vers le bas).
- `docs/technique.md` : étape 6 du tir mortel.
- `dev/test_effect.lua` : nouveau cas 20 (le tireur reçoit son nombre) ; `dev/test_1954.lua` adapté.

**Tests** :

- Hors jeu ✅ : `dev/test_effect.lua`, 20 cas ; `dev/test_1954.lua`, 21 cas.
- En jeu ⏳ : le banc ne sait pas viser ; le même mécanisme est vérifié en jeu avec le Ray Saber 0.2.8 et la Lame du
  Visiteur (Knox Visitor 0.5.7). Rechargement, fabrication, lecture du magazine et butin revérifiés en jeu le 09/12/2026 (serveur
  dédié, 42.22.2) ✅.

## 0.5.3 — 06/12/2026

**L'espagnol aussi pour l'Argentine.** Un joueur dont le jeu est en espagnol d'Argentine voyait le mod en anglais. La
langue « Español (Argentina) » du jeu (`AR`) ne reprend pas l'espagnol d'elle-même : son `language.json` n'a pas de
clé `base`, comme `ES_MX` et `ES_CL`, que le mod recopie déjà. Il manquait le dossier `AR`. Trouvé par pz-modkit
(`check_translations`), corrigé par son outil `fix_translations`. Rien d'autre ne change, ni dans le monde ni dans une
partie en cours.

- `Translate/AR/` : copie exacte de `ES` (6 fichiers), comme `ES_MX` et `ES_CL`.
- `dev/test_1954.lua` : `AR` dans les langues contrôlées (mêmes clés, note du ruban).
- README (langues), `docs/technique.md`, `docs/developper.md`, `docs/sources.md`, `workshop.txt`.

**Tests** :

- Hors jeu ✅ : `dev/test_1954.lua`, 21 cas.
- En jeu ⏳ : pas encore essayé avec un jeu en espagnol d'Argentine.

## 0.5.2 — 05/12/2026

**Le soir du 05/12/2026, le pistolet lui-même** (0.5.2, serveur dédié local, deux jeux sur le même Mac) : ✅ il tue
d'un tir ; le squelette est vu par le tireur, l'autre joueur et le serveur ; l'autre joueur voit l'éclair vert ; une
charge par tir.

**En jeu** : même correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) ; le pistolet lui-même
reste ⏳ en jeu. Essai du 05/12/2026 après-midi, serveur dédié local et deux jeux : le pistolet à rayons de ce mod
n'a pas été tiré, seulement le Rayon du Visiteur, qui porte exactement les mêmes corrections (même structure de code).
- squelette chez l'observateur : ✅ 3 sur 3 ;
- même tirage chez le tireur et au serveur : ✅ (53, 2, 4) ;
- éclair chez l'observateur : ✅ une lampe verte de rayon 5 à la place du tireur, à chaque tir ; `OnWeaponSwing` reçu
  avec la visée à vrai sur 9 tirs sur 9 ;
- aucune erreur Lua.

Correction d'un premier constat : ces 3 zombies n'ont pas été tués d'un coup de crosse, comme on l'a cru d'abord, mais
par de vrais tirs. Avec la visée tenue par le script d'essai, le jeu tire tout seul, comme un bouton maintenu ; les
charges « restées à 6 » étaient revenues entre-temps (la partie d'essai recharge environ une charge toutes les 25 s
réelles). Deuxième essai, vers 17 h, toujours avec le Rayon : 3 tirs tuent avec squelette et les charges baissent ;
`isDoShove()` est faux au coup, chez le tireur comme au serveur. Pour la sécurité du coup de crosse (plus bas), cet
essai montre seulement qu'il n'y a pas de régression : les tirs tuent toujours.

**Essai multijoueur local réel du 05/12/2026**, sur la 0.5.1 : un serveur dédié local et deux jeux sur le même Mac.
C'est le premier essai du mod à plusieurs. Il a trouvé trois bugs du rayon, vus chez le joueur qui ne tire pas ou
entre le tireur et le serveur ; certains ont été mesurés avec le Rayon du Visiteur de Knox Visitor, qui a le même
code. Tous sont corrigés ici. En solo, seule la sécurité du coup de crosse change quelque chose.

Ce qui change :
- **Squelette chez les autres joueurs** (`RRG_Effect.lua`, `killedByRemoteRay`). Chez un joueur qui n'a pas tiré, un
  zombie tué au rayon laissait un cadavre normal : la mort envoyée par le serveur (`DeadZombiePacket`, priorité
  « immédiate ») arrive avant le coup relayé, qui sort alors sur `isDead()`. Maintenant, à `OnZombieDead`, un zombie
  tué par un **autre joueur qui tient une arme à rayon** en main devient squelette chez lui aussi. Le tueur vient du
  paquet de mort : `IsoGameCharacter.Kill` pose le tueur (`setAttackedBy`) puis appelle `IsoZombie.onKilled`, qui
  déclenche `OnZombieDead` ; le mod le lit avec `getAttackedBy()`. L'arme qu'un autre joueur a en main est connue de
  tous. Seulement chez un joueur (`isClient()`) : le serveur et le tireur gardent la marque de leur propre coup. Les
  deux armes, pistolet de 1954 compris. Le cadavre ne peut pas être changé après coup : `IsoDeadBody` n'a pas de
  `setSkeleton`, et son changement `BECOME_SKELETON` viderait ses vêtements et son conteneur, chez les joueurs
  seulement (`IsoDeadBody.loadChange`). Cas rare laissé : un zombie achevé d'un coup de pied par un joueur qui a une
  arme à rayon en main sera squelette chez les autres, normal chez lui et au serveur.
- **Même tirage de désintégration chez le tireur et au serveur** (`RRG_Effect.lua`, `rollPercent`). Avec « Un tir tue
  un zombie », le tirage (un effet visuel) ne dépend plus que de l'identifiant réseau du zombie (`getOnlineID`), le
  même partout. Avant, les dégâts du coup entraient dans le calcul ; ils ne sont pas les mêmes chez le tireur et au
  serveur (1,29 contre 3,47 pour un même tir, mesurés avec le Rayon du Visiteur, même calcul) : les deux côtés
  pouvaient tomber sur deux résultats. En multijoueur, un même zombie a donc le même tirage à chaque tir ; chez les
  autres joueurs, un zombie tué par un autre est tiré avec le même calcul. Option désactivée : la désintégration tue
  vraiment et seul le côté qui contrôle le zombie la décide : un vrai tirage au hasard (`ZombRand`) à chaque tir,
  comme avant. En solo, toujours `ZombRand`.
- **Éclair vert du tir d'un autre joueur** (`RRG_ClientFX.lua`, `OnWeaponSwing`). Chez les autres joueurs, le jeu ne
  déclenche pas `OnWeaponSwingHitPoint`, seulement `OnWeaponSwing` : jusqu'à la 0.5.1, seul le tireur voyait
  l'éclair. Maintenant, quand un autre joueur vise avec une arme à rayon et tire, l'observateur voit le même éclair
  autour de lui. Un joueur qui ne vise pas pousse au lieu de tirer : pas d'éclair. Le tireur garde son éclair.
- **Un coup sans tirer n'est jamais compté comme un tir** (`RRG_Effect.lua`, `isShove`). Un coup de crosse, de
  pistolet ou de pied donné une arme à rayon en main arrive aussi dans `OnWeaponHitCharacter` avec cette arme. Le mod
  le reconnaît à `attacker:isDoShove()`, comme le jeu : il le traite comme une autre arme (pas de mort forcée, pas de
  squelette, pas de tirage de désintégration ; la marque d'un tir d'avant est effacée). Avec « Un tir tue un zombie »
  activée, un coup de crosse ne tuait déjà pas : le jeu ne fait pas de dégâts sur une poussée (`IsoGameCharacter.Hit`,
  `ignoreDamage` quand l'attaquant `isDoShove()` et ne vise pas le sol). Le cas réel fermé : option désactivée, un
  coup de pied qui faisait des dégâts pouvait lancer le tirage de désintégration (le `Kill` du mod). Sur le serveur,
  l'état vient du paquet de coup (`fields.hit.Player`, bit 2 de `playerFlags`). `isAiming()` ne convenait pas : on
  pousse aussi en visant.
- Code du jeu vérifié (42.22.2, `dev/jdis.py`, `dev/members.py`) : `IsoGameCharacter.Kill` → `setAttackedBy` puis
  `onKilled` ; `IsoZombie.onKilled` → `OnZombieDead` ; `IsoDeadBody` a `isSkeleton` sans `setSkeleton`, et
  `loadChange` (`BECOME_SKELETON`) vide `WornItems`, `AttachedItems` et le conteneur ; `OnWeaponSwing` part de
  `SwipeStatePlayer`, `OnWeaponSwingHitPoint` de `CombatManager`.
- README (EN, FR) : « Multijoueur » (tableau, état), « Limites connues » ; `docs/` : multijoueur.md, technique.md,
  essais.md, sources.md.

**Bancs** :
- ✅ `lua dev/test_effect.lua` : **19 cas OK** (16 avant). Nouveaux : chez un autre joueur, la mort envoyée par le
  serveur avant le coup relayé donne un squelette si le tueur tient le pistolet à rayons ou le pistolet de 1954, avec
  ou sans désintégration, et le coup en retard ne change rien ; cadavre normal pour un tueur à la hache (sans créer
  de modData), pour le joueur de ce jeu, pour un tueur inconnu, et sur le serveur ; même tirage chez le tireur
  (dégâts 1,29) et au serveur (3,47), à 61 et 62 % de chance ; coup de crosse ou coup de pied, arme à rayon en main
  (solo, serveur, tireur ; en visant ou non ; pistolet de 1954 ; option désactivée) : santé jamais touchée, pas de
  marque, pas de squelette ni de désintégration, et un tir juste après tue ;
- ✅ `python3 -I -B dev/mutations_1954.py` : **58 mutations sur 58 tuées** (48 avant), dont 10 nouvelles : plus de
  squelette chez les autres, squelette quelle que soit l'arme du tueur, joueur local compté comme un autre, squelette
  déduit de l'arme aussi sur le serveur, tirage qui dépend encore des dégâts, modData créée à chaque mort ; coup de
  crosse compté comme un tir, marque d'un tir d'avant gardée, coup de crosse reconnu à `isAiming()`, chaque coup du
  rayon pris pour un coup de crosse. Le script lance maintenant aussi `dev/test_effect.lua` sur la copie. Les 48
  d'avant : 46 changements de texte et 2 de fichiers (icône, modèle) ; le CHANGELOG de la 0.5.1 disait 46, sans les
  2 derniers ;
- ✅ `lua dev/test_1954.lua` : 21 cas OK (rien de nouveau ; `luac -p` et chaînes ASCII sur les 4 fichiers Lua) ;
- ✅ `check_readme.py` : 0 erreur.

**À tester en jeu avec le pistolet lui-même** (⏳ tout ; serveur dédié ou « Héberger », deux joueurs, mêmes fichiers
du mod) :
1. Le joueur 1 tue un zombie au rayon, avec chaque arme : le cadavre est un **squelette chez les deux joueurs**.
2. Le joueur 2 voit l'**éclair vert** de chaque tir du joueur 1 ; rien quand le joueur 1 pousse sans viser.
3. « Chance de désintégration » à 50 : pour chaque zombie, désintégré (éclair plus long) ou non **chez les deux à la
   fois**.
4. Recommencer en inversant les joueurs.
5. Un coup de crosse, pistolet en main : le zombie ne meurt pas d'un coup et ne devient pas squelette ; un tir juste
   après le tue.

## 0.5.1 — 04/12/2026

**Essai du joueur du 04/12/2026 (soir)**, solo, `-debug`, dans une partie de Knox Visitor rechargée : « crépitement ok
une fois » ✅ (point 1 des essais ci-dessous, en solo ; le journal ne nomme pas l'arme utilisée). Le journal, sans
erreur du mod : 15 tirs, 9 zombies tués, tous en squelette, dont 1 désintégré (tirage 4 pour un seuil de 10) ; 6 tirs
ratés au jet de précision du jeu (`one-hit kill cancelled`) : le zombie garde sa santé, comme prévu. ⏳ Pas encore
vu : les points 2 et 3 (à deux), les langues.

**Multijoueur : le crépitement de la mort n'est plus joué deux fois.** Trouvé par l'audit multijoueur des mods
« Knox » du 04/12/2026 (point M-1), sans essai en jeu. Rien ne change en solo.

Ce qui change :
- **Crépitement d'un zombie tué par le rayon** (`RRG_ClientFX.lua`, `RRG.onSkeletonized`) : il est joué sur un
  émetteur libre du monde, posé sur le zombie, avec `getWorld():getFreeEmitter(x, y, z)` puis
  `playSoundImpl("RRG_Disintegrate", false, nil)`, qui ne part pas sur le réseau. Avant, `zombie:getEmitter():playSound`
  l'envoyait aussi aux joueurs proches, qui jouaient déjà le leur : chaque joueur reçoit la mort du zombie et passe
  par là. À deux joueurs proches, on l'entendait donc deux fois. C'est la méthode de Knox Visitor (Rayon du Visiteur,
  bip de la balise).
- **Pistolet de 1954** : même chemin de code (`OnZombieDead` → `RRG.onSkeletonized`, pour toute arme de
  `RRG.isRayWeapon`) : corrigé lui aussi, sans code à part.
- Code du jeu vérifié (42.22.2, `dev/jdis.py`) : `FMODSoundEmitter.playSound` envoie un paquet `PlaySound` depuis un
  joueur, que `PlaySoundPacket.processServer` relaie à chaque joueur à portée du son ;
  `FMODSoundEmitter.playSoundImpl(nom, booléen, objet)` → `playSoundImpl(nom, objet)` → `playClip`, sans paquet ;
  `IsoWorld.getFreeEmitter(x, y, z)` donne un émetteur posé à cette place, avec `setPlayRemoteEvents(false)` ;
  `IsoZombie.onKilled` lance `OnZombieDead` chez chaque processus qui reçoit la mort. API dans Umbrella :
  `IsoWorld:getFreeEmitter(x, y, z)`, `BaseSoundEmitter:playSoundImpl(file, doWorldSound, parent)`.
- README : section Multijoueur (tableau, « Tester à plusieurs »), « Limites connues » (le risque est corrigé), « Pour
  développer », sources (code du jeu de la 0.5.1).

**Bancs** :
- ✅ `lua dev/test_1954.lua` : **21 cas OK** (20 avant). Nouveau cas : à deux joueurs, chez l'un d'eux, un zombie tué
  par le pistolet de 1954 puis par le pistolet à rayons meurt par la mort envoyée par le serveur ; un seul
  crépitement, joué chez ce joueur, à la place du zombie, et rien d'envoyé aux autres. Le cas d'avant (son chez un
  joueur, rien sur un serveur) passe aussi par l'émetteur libre. Avec le `RRG_ClientFX.lua` de la 0.5.0, le banc
  échoue (« son de la mort chez un joueur ») ;
- ✅ `python3 -I -B dev/mutations_1954.py` : **46 mutations sur 46 tuées** (43 avant), dont 3 nouvelles : le son
  relayé comme en 0.5.0, l'émetteur libre sans place, un nom de son qui n'existe pas ;
- ✅ `lua dev/test_effect.lua` : 16 cas OK (rien ne change dans l'effet) ;
- ✅ `luac -p` sur les 4 fichiers Lua ; chaînes Lua en ASCII ; `check_readme.py` : 0 erreur.

**À tester en jeu** (⏳ tout) :
1. **Solo** : tuer un zombie au rayon, avec chaque arme : le crépitement s'entend toujours, à la place du zombie (pas
   au joueur ni au milieu de la carte), un peu plus long quand il se désintègre.
2. **À deux** (« Héberger » + un deuxième ordinateur, mêmes fichiers du mod) : les deux joueurs côte à côte, l'un tue
   un zombie au rayon : chacun entend le crépitement **une seule fois**. Recommencer avec le pistolet de 1954, puis en
   inversant les joueurs.
3. **À deux, un peu plus loin** : le joueur 2 à 20 ou 30 cases : il entend le crépitement une seule fois au plus.

### Textes
- Infobulle « Multiplicateur de dégâts » (EN) : « update when equipped » au lieu de « when picked up » (le code et le
  français disent « quand on le tient en main ») ; noms d'options entre guillemets dans les infobulles anglaises.
- `Translate/FR/Mod.json` : la description de la liste des mods en français.

### Quatre langues de plus

**Quatre langues de plus : espagnol, portugais du Brésil, russe et chinois simplifié.** Traductions faites par IA,
annoncées comme telles sur la page Workshop (« corrections welcome »).

- `Translate/ES`, `PTBR`, `RU`, `CN` : les 28 textes des fichiers EN, mêmes paramètres (`%1`, `%%`) et
  balises (`<br>`) ; les noms du jeu sont repris tels que le jeu les écrit dans chaque langue, par exemple
  « Amplificador », « Усилитель » et « 扬声器 » (nom chinois du jeu pour l'Amplificateur, repris aussi dans la note du ruban), « Новая механика стрельбы » (nom russe de l'option « Chances d'infliger des dégâts »). Registre du jeu : tutoiement en espagnol, « você » en portugais, vouvoiement en russe, point décimal
  partout (le jeu écrit « 2.5 »), ponctuation demi-chasse en chinois comme le jeu. Le nom du mod reste en anglais.
- `Translate/ES_MX`, `ES_CL` : copies de `ES`. Vérifié dans le jeu 42.22.2 : la langue de secours d'une langue est la
  clé `base` de son `language.json` (`LanguageFile`, `Translator.forLanguageStack`) ; ES_MX et ES_CL n'en ont pas,
  donc sans copie ces joueurs verraient l'anglais. Le russe n'est pas copié en ukrainien ni le chinois simplifié en
  chinois traditionnel.
- `Mod.json` (ES, PTBR, RU, CN et copies) : la description de la liste des mods est traduite
  (`Translator.readModTranslation`, appelé à la lecture de chaque `mod.info`) ; sans clé `name`, le nom reste
  « Knox Retro Ray Gun ».
- Polices : rien à livrer, le jeu prend ses polices russe et chinoise selon la langue (`TextManager.Init`). Sa police
  chinoise (la même que pour le chinois traditionnel) n'a pas tous les caractères simplifiés : ceux qui manquent ne
  s'affichent pas, exactement comme dans les textes chinois du jeu (aucun caractère du mod ne manque en plus).
- Bancs : `dev/test_1954.lua` vérifie maintenant les 8 dossiers de langue (noms, infobulles, recette, mêmes clés que EN, la note du ruban dans chaque langue ; clés lues ligne par ligne, un `\"…\":` dans un texte n'est plus pris pour une clé) ; `dev/mutations_1954.py` : 2 mutations de plus (clé absente en russe, recette absente en `ES_MX`), **45 / 45 tuées**.
- README : section « Langues » et « Sources et outils » ; `mod/workshop.txt` : ligne « Languages: … ».

Contrôles hors jeu : `check_translations.py . --game …` 0 erreur ; `lua dev/test_1954.lua` 20 cas OK ; `lua dev/test_effect.lua` 16 cas OK ; `python3 -I -B dev/mutations_1954.py` 45 / 45 ; `check_readme.py` 0 erreur.

### ⏳ À essayer en jeu

1. Options > Langue > Español (España), puis Español (México) : noms, infobulles, menus et options de partie en
   espagnol ; description traduite dans la liste des mods.
2. Même chose en Português (Brasil), Russian et Chinese (Simplified) ; en chinois, des caractères peuvent manquer
   (police du jeu), comme dans les menus du jeu.

## 0.5.0 — 04/12/2026

**Essai du joueur du 04/12/2026** : « je testé et c'est ok » ✅ (solo). ⏳ Pas encore vu : en multijoueur.

**Le pistolet de 1954.** Étape 6 de la feuille de route de l'histoire de la série : le pistolet à rayons d'un enfant,
monté en 1954 sur un jouet en tôle d'après l'émission de télé, jamais fini. C'est l'écho de la note du programme télé
de Knox Visitor, « il manque deux amplis » : on le trouve, on y met deux Amplificateurs du jeu, et il marche. Le
03/12/2026, sur la page de choix, le joueur a pris l'aspect **V1 « tôle lithographiée »** (parmi trois maquettes
Blender) et le comportement **A « le petit frère »**. Branche `v0.5/pistolet1954` ; `modversion` reste 0.4.4 jusqu'à
la sortie, après le test en jeu.

Ce qui change :
- **Deux objets.**
  - `RetroRayGun.RayPistol1954Unfinished`, « Pistolet à rayons de 1954 (inachevé) » : un souvenir (`DisplayCategory =
    Memento`, tag `base:ismemento`), comme le Jouet pistolet à capsules du jeu ; pas une arme. Infobulle : « Un
    pistolet à rayons d'enfant, monté en 1954 sur un jouet en tôle d'après une émission de télé pour enfants, et
    jamais fini. Deux coupelles vides sur le dessus. Sur un bout de ruban adhésif, au crayon : « 2 amplis ». »
    (EN : "… On a strip of tape, in pencil: "2 amps"."). Le jouet montre lui-même ce qui lui manque.
  - `RetroRayGun.RayPistol1954`, « Pistolet à rayons de 1954 » : le même rayon que le pistolet à rayons (mêmes
    dégâts, précision 90, un tir qui porte tue, squelette, désintégration, mêmes cellules d'énergie, mêmes sons, même
    éclair vert), dans un corps de jouet : **4 cellules** par charge (8), **portée 12** (16), **1 chance sur 40** de
    perdre un point d'état à chaque tir (80) : il s'use deux fois plus vite. Poids 0,8 (1,6). Lâché ou cassé, il fait
    les bruits du Jouet pistolet à capsules. Pas de recherche de recette. Infobulle : « Il lui manquait deux amplis.
    Il a attendu trente-neuf ans. » puis ses chiffres.
- **Recette « Finir le pistolet à rayons de 1954 »** (`RRG_FinishRayPistol1954`, catégorie Électrique) : le jouet +
  2 `Base.Amplifier` non cassés + 1 `Base.ElectricWire`, tournevis gardé, **Électricité 2**, connue de tous (pas de
  livre). **Réparation** : 1 `Base.Amplifier`, Électricité 2.
- **Butin** (`RRG_Loot.lua`, serveur, multiplicateur de butin compris), seulement le jouet inachevé : `Antiques` 0,6,
  `CrateToys` 0,4, `PawnShopCases` 0,3, `ComicStoreCounter` 0,1. Chances (`loot_chance.py`, Apocalypse, un souvenir
  est tiré avec la rareté 0,6) : **vitrine des prêteurs sur gages ≈ 1,2 %** (1re), 0,2 % (2e) ; comptoir des magasins
  de BD ≈ 0,24 % ; meubles des chambres d'enfant ≈ 0,08 à 0,1 % ; casiers des placards et des salons ≈ 0,08 à
  0,09 % ; étagères des prêteurs ≈ 0,05 à 0,08 % ; greniers, couloirs ≈ 0,04 à 0,05 % ; garages, garde-meubles
  ≈ 0,01 à 0,02 %. **Pas de `JunkHoard`** (maisons d'accumulateurs, prévu par le rapport de design) : les pièces
  `hoarder*` qui la tirent ne sont sur aucune carte en 42.22.2 (ni `.lotheader`, ni `.pzby`, ni dans le jar) ; elle
  n'aurait été tirée que par des cuisines et des salons ordinaires.
- **Le rayon accepte une deuxième arme** : `RRG_Effect.lua` a `RRG.RAY_WEAPONS` et `RRG.isRayWeapon` ; le coup, le
  multiplicateur de dégâts (scripts des deux armes, et chaque pistolet en main) et l'éclair vert (`RRG_ClientFX.lua`)
  passent par elle. Rien d'autre ne change dans l'effet : le pistolet à rayons se comporte comme en 0.4.4.
- **Modèles 3D, dans Blender** (`dev/blender/pistolet1954.py`, sans fenêtre ; `.blend` dans le dépôt) : un jouet en
  tôle imprimée crème, rouge passé et gris-bleu, usé jusqu'au métal, deux coupelles de tôle rivées sur le dessus ;
  inachevé 608 triangles (coupelles vides, deux fils), terminé 728 (un ampli rond dans chaque coupelle). Textures
  128 x 128 cuites et peintes (le bout de ruban adhésif « 2 amplis » au crayon est sur la crosse). Écrits en `.x`,
  dans le repère du M9 du jeu, le bas de la crosse calé sur celui du M9 : `Bip01_Prop2` du M9 ; `muzzle` au bord du
  réflecteur (0 ; 0,1333 ; −0,0184). Au sol, couché sur le côté gauche, les coupelles en l'air : `world` = (0,0133 ;
  0,0542 ; 0), tourné de 180 0 180 pour l'arme (comme le Marteau du jeu) et de 0 0 90 pour l'objet inachevé, que le
  jeu ne tourne pas comme une arme (`ItemModelRenderer.init`, 42.22.2) : le calcul donne la même pose aux deux.
  Pourquoi un `.x` et pas un FBX : le `.x` du pistolet à rayons est vu en jeu depuis la 0.2.0, l'export FBX des armes
  n'est pas encore calibré.
- **Icônes** 32 x 32 (rendu Blender réduit, lissage bilatéral, 9 couleurs, contour de 1 px ; les deux supports
  d'amplis redessinés pixel par pixel : coupelles claires vides, ou amplis sombres).
- Textes : noms, infobulles, recette FR / EN ; infobulles des options « multiplicateur de dégâts » et « multiplicateur
  de butin » (elles comptent aussi pour le pistolet de 1954) ; description de `mod.info`.
- README : aperçu (icônes, rendu), la série (l'écho de « il manque deux amplis »), « Où le trouver » (tableau, carte
  des prêteurs et des magasins de BD, coordonnées), la recette, le mode d'emploi, le tableau comparé, « Comment ça
  marche » (8 points prouvés), multijoueur, limites, questions, « Pour développer », sources.

**Mesures** (`pz_style.py`, note sur 100 contre les fichiers du jeu 42.22.2) :

| Image | Note | Saturation p90 | Pixels vifs | Presque blancs | Lum. p99 |
|---|---|---|---|---|---|
| Texture, inachevé (contre le métal du jeu) | 100 | 55 % | 0 % | 0 % | 177 |
| Texture, terminé | 100 | 55 % | 0 % | 0 % | 174 |
| Icône, inachevé | 100 | 64 % | 0 % | 0 % | 186 |
| Icône, terminé | 100 | 64 % | 0 % | 0 % | 182 |
| Rendu, inachevé (contre les objets posés du jeu) | 100 | 59 % | 0 % | 0 % | 169 |
| Rendu, terminé | 100 | 59 % | 0 % | 0 % | 167 |

**Bancs** :
- ✅ `lua dev/test_1954.lua` : **20 cas OK** (objets, recette, réparation, modèles, pose au sol, effet du rayon avec
  le pistolet de 1954 en solo, côté joueur et côté serveur, multiplicateur de dégâts, éclair, butin chargé sur les
  listes du jeu, limites de Kahlua) ;
- ✅ `python3 -I -B dev/mutations_1954.py` : **43 mutations sur 43 tuées** (le banc échoue sur chaque version
  cassée : arme oubliée par l'effet, mauvais chiffres, objet du jeu inexistant, mauvaise liste ou mauvais poids de
  butin, pose au sol fausse, main décalée, son inconnu, accent dans une chaîne Lua, `math.random`…) ;
- ✅ `lua dev/test_effect.lua` : 16 cas OK (le pistolet à rayons ne change pas) ;
- ✅ `luac -p` sur les 4 fichiers Lua ; `kahlua_limits.py` : 19 locales au plus ; JSON valides, mêmes clés FR et EN ;
- ✅ `check_readme.py` : 0 erreur.

**À tester en jeu** (⏳ tout) :
1. **Le trouver en mode debug** : lancer le jeu en `-debug`, nouvelle partie avec le mod ; menu de debug >
   « Liste des objets » (`IGUI_DebugMenu_Main_Items`, `ISDebugMenu.lua`) > chercher « 1954 » > double-clic sur
   « Pistolet à rayons de 1954 (inachevé) » pour l'ajouter à l'inventaire. Ou aller à la vitrine d'un prêteur sur gages (Muldraugh, Perrine St, 10762,10336,0)
   avec « Multiplicateur de butin du pistolet à rayons » à 5.
2. **Le jouet** : son icône (deux coupelles claires), son nom, sa catégorie « Mémento », son infobulle avec « 2
   amplis » au crayon ; le poser au sol : il se couche sur le côté, les coupelles en l'air, sans s'enfoncer dans le
   sol ni flotter ; le bout de ruban clair se voit sur la crosse rouge.
3. **Le finir** : avec 2 Amplificateurs, 1 Fil électrique, un tournevis et Électricité 2 (debug : régler la
   compétence), menu de fabrication > Électrique > « Finir le pistolet à rayons de 1954 ». Le jouet disparaît, le
   pistolet fini apparaît, le tournevis reste. Sans Électricité 2, ou avec un Amplificateur cassé, la recette refuse.
4. **Le pistolet fini** : icône (deux amplis sombres) ; dans la main, la crosse dans la main comme le pistolet à
   rayons (pas décalée, pas tournée) ; posé au sol, couché comme le jouet ; recharger avec des cellules d'énergie :
   **4** au plus ; tirer : l'éclair vert part du bout (le réflecteur), le rayon tue un zombie d'un tir et le change en
   squelette ; portée plus courte (12) ; `console.txt` en `-debug` : lignes `[RetroRayGun] hit zombie …`.
5. **Usure et réparation** : après quelques dizaines de tirs, l'état baisse ; clic droit > « Réparer » avec 1
   Amplificateur (Électricité 2).
6. **Le butin** : nouvelle partie, ouvrir quelques vitrines de prêteurs sur gages et coffres à jouets de chambres
   d'enfant ; jamais de pistolet fini dans un meuble.
7. **Multijoueur** (« Héberger » + un deuxième ordinateur, ou serveur dédié avec `Mods=RetroRayGun`) : un joueur finit
   le jouet ; l'autre voit le pistolet fini dans sa main et posé au sol ; un tir du pistolet de 1954 tue et fait un
   squelette chez les deux joueurs ; un joueur qui rejoint après voit le jouet ou le pistolet posé au sol ; le
   butin se remplit sur le serveur.

## 0.4.4 — 01/12/2026

**Butin : la revue de 1954 quitte les présentoirs.** Le joueur a validé ce changement (relecture de l'histoire, point
m8) : une revue pulp de **1954** n'a rien à faire en juillet 1993 sur le présentoir d'une supérette ou d'une
station-service, à côté des magazines du mois. La liste `MagazineRackMixed` (poids 0,3) est retirée de
`RRG_Loot.lua`. La revue reste là où de vieux numéros sont crédibles :
- magasins de BD (`ComicStoreMagazines`, 2) : ≈ 1,9 % au 1er présentoir ;
- étagère de science-fiction des librairies (`BookstoreFantasySciFi`, 2) : ≈ 0,4 % ;
- laboratoires (`TestingLab`, 0,5) : ≈ 0,4 % ;
- cartons et caisses de vieux magazines des maisons (`CrateMagazines`, 0,3) : 0,02 à 0,25 %.

Chances recalculées avec `loot_chance.py` (algorithme `ItemPickerJava` de 42.22.2, préréglage Apocalypse). README
(« Où le trouver ») et `workshop.txt` mis à jour. Le code du pistolet ne change pas.

- ⏳ 0.4.4 : la revue ne sort plus des présentoirs des supérettes et stations-service ; elle sort toujours des
  magasins de BD, librairies, laboratoires et cartons de magazines.
- Bancs : `lua dev/test_effect.lua` 16 cas ✅ ; `check_readme` 0 erreur ✅ ; `kahlua_limits` 19 locales au plus ✅.

## 0.4.3 — 01/12/2026

**Textes de l'histoire de la série.** Le 01/12/2026, le joueur a validé l'histoire de la série Knox Visitor (relecture
de la bible, décisions 1A 2A 3A 4C 5A) : une seule promesse des années 50 et deux constructeurs. Des bricoleurs ont
monté, d'après les revues et la télé, des copies qui marchent à moitié ; les visiteurs ont fait les vrais objets. Le
pistolet à rayons n'est donc pas copié sur le Rayon du Visiteur : son plan date de 1954. Seuls des textes changent ;
le code, les objets, leurs noms, les clés de traduction et le butin ne changent pas.

- **Infobulle du pistolet** (`Tooltip_RRG_RayGun`, 1re ligne) : « Une copie, montée d'après une revue de 1954. »
  devient « Monté d'après les plans d'une revue pulp de 1954. » (EN "Built from the plans in a 1954 pulp
  magazine."). Pas « à la maison » : on le trouve aussi dans les réserves de l'armée et aux scellés de la police.
- **Infobulle de la revue** (`Tooltip_RRG_RayGunMagazine`) : « Une revue pulp de 1954. Ses pages centrales, signées
  « Docteur Mardi », expliquent comment transformer un pistolet en pistolet à rayons. En 1954, personne n'y est
  arrivé. » (EN avec "Doctor Tuesday"). Elle fait écho au programme télé de Knox Visitor sans le nommer, et se
  comprend seule.
- **Description dans la liste des mods** (`mod.info`) : « …where you find the alien original » devient « …where the
  visitors carry their own, better version ».
- **Section « La série Knox Visitor »** du README et de `workshop.txt`, la même mot pour mot dans les quatre mods
  (Knox Retro Ray Gun, Knox Ray Saber, Knox Ray Generator, Knox Parachute) : la phrase de la série (« Dans les
  années 50, les revues pulp et la télé pour enfants promettaient… », **cinq mods**), un paragraphe sur les vrais
  objets, et un tableau promesse / vrai objet / version humaine / mod / comment l'obtenir, avec la ligne de Knox
  Parachute. Ensuite, un paragraphe propre à ce mod. Noms longs « Knox … » dans `workshop.txt`. Plus de « les
  visiteurs sont arrivés avec trois objets, et les humains les ont copiés ».
- README : introduction, ligne de version, nom à cocher dans la liste des mods et nom de la page d'options
  (« Knox Retro Ray Gun »), source « Histoire de la série ».
- Pas changé, en attente de l'avis du joueur : la revue reste dans le butin des présentoirs à magazines.

Tests :
- ✅ 0.4.1 : se charge sans erreur (01/12/2026, solo, `-debug`, avec les autres mods de la série ; `console.txt`).
- ⏳ 0.4.2 et 0.4.3 : pas encore chargées en jeu.
- ⏳ en jeu : les deux nouvelles infobulles (pistolet, revue) en français et en anglais, la description dans la liste
  des mods.
- Bancs : `lua dev/test_effect.lua` 16 cas ✅ ; `kahlua_limits.py` 0 fonction au-dessus de 200 locales ✅ ;
  `check_readme` 0 erreur ✅ ; JSON lus, mêmes clés en FR et en EN ✅.

## 0.4.2 — 01/12/2026

**Nom du mod : « Knox Retro Ray Gun ».** Demande du joueur : les mods de la série Knox Visitor portent « Knox » devant
leur nom dans la liste des mods du jeu. Changent : `mod.info` (`name`), la page d'options de la partie
(`Sandbox_RetroRayGun`, FR et EN), le titre et la liste des mods liés de `workshop.txt`, le README. Ne changent pas :
le Mod ID `RetroRayGun`, les objets et leurs noms (« Pistolet à rayons »), donc une partie existante garde tout.

- ✅ 0.4.1 : se charge sans erreur (01/12/2026, solo, `-debug`, avec Knox Visitor, Ray Saber, Ray Generator,
  Knox Parachute et un autre mod ; `console.txt`).
- ⏳ 0.4.2 : le nom « Knox Retro Ray Gun » dans la liste des mods et sur la page d'options.
- Bancs : `lua dev/test_effect.lua` 16 cas ✅ ; `check_readme` 0 erreur ✅.

## 0.4.1 — 01/12/2026

**Nouvelle peinture, dans l'esprit du jeu.** Le joueur a demandé que tous ses mods ressemblent au style de Project Zomboid : des objets ordinaires, usés et sales, aux couleurs sourdes, sans néon. Le 01/12/2026, il a choisi sur la page de choix la version **A « émail passé »**, parmi trois. Le code du pistolet ne change pas.

- **Le pistolet** (`RayGun.x`, `RayGun.png`), refait par le nouveau constructeur `make_model.py` (avec `texkit.py`, `icone.py`, `rendu3d.py`) :
  - émail rouge 1950 (`#8a2a22`), passé sur les faces exposées, avec de petits éclats aux arêtes qui montrent l'apprêt gris et un peu de rouille ;
  - chromes ternis gris moyen, avec des reflets en bandes, des rayures et des piqûres ; bagues gris canon ; verres verts éteints (aucune lueur : rien n'est allumé) ;
  - texture vraiment peinte : chaque pièce a sa place dans la texture (128 x 128, 330 pixels par mètre), avec usure, crasse dans les creux et grain. Avant, c'était une palette de dégradés ;
  - maillage allégé de 2 672 à 920 triangles (12 côtés au lieu de 16, faces cachées retirées, bagues de moins de 2 mm peintes au lieu d'être modelées) ;
  - même repère, mêmes pièces aux mêmes endroits : la boîte qui entoure le modèle n'a pas bougé et le bout du canon est toujours à 0,147 m. `RRG_Models.txt` ne change pas (`Bip01_Prop2`, `world`, `muzzle`) ;
  - style A par défaut : `python3 -I -B make_model.py mod/Contents/mods/RetroRayGun/42`. `--style=B` (« tôle écaillée ») et `--style=C` (« bakélite ») refont les deux autres variantes de la page de choix.
- **Les icônes** du pistolet et de la cellule sont faites par le constructeur, en pixel art tiré du modèle (3 ou 4 tons par matière, contour sombre de 1 px, alpha tout ou rien). `make_assets.py` ne les écrase plus (ses deux lignes `Item_RRG_RayGun.png` et `Item_RRG_EnergyCell.png` sont retirées). `icon.png` (64 x 64) est maintenant l'icône du pistolet agrandie deux fois, sans flou.
- **La cellule posée au sol** (`EnergyCell.png`, sur le maillage de la pile du jeu) : elle était vert néon. C'est maintenant une fiole de verre terne au liquide vert pâle, avec des spires sombres vues à travers le verre, un reflet terne et de la poussière ; bouchons de métal sombre usé, cerclés d'un anneau d'émail rouge écaillé (le rouge du pistolet) ; contact de métal terni. Disposition relevée dans les uv du maillage `WorldItems/Battery` du jeu, comme la charge de Knox Visitor.
- **La boîte** (`EnergyCellBox.png` et son icône) : carton bleu marine passé, éraflé et sali ; étiquette de papier jauni (plus de blanc pur) ; la cellule dessinée sur l'étiquette a les couleurs de son icône ; éclair ocre au lieu de doré vif.
- **La revue** (`RayGunMagazine.png` et son icône) : même couverture, imprimée et vieillie : rouge et ocre passés, espace bleu nuit, étoiles ternes, planète couleur rouille, bords frottés, coin corné. Le pistolet de la couverture est sa nouvelle icône en pixel art ; celui de l'icône de la revue est cette icône réduite à 16 px.
- **L'affiche** (`poster.png`, `preview.png`) : le pistolet est rendu depuis le nouveau modèle, texture lissée ; planète couleur rouille, étoiles ternes, lueur vert pâle au bout du canon au lieu du vert fluo.
- `preview_model.py` lit la texture lissée (bilinéaire), comme le jeu : sans ça, les rendus agrandis montraient les pixels de la texture en gros carrés.
- **Sons** : inchangés, identiques à l'octet près.
- **Textes** : les infobulles, `mod.info` et `workshop.txt` ne décrivaient pas l'aspect : rien à changer. README : « rouge et chromé » devient « émail rouge passé » (affiche, tableau de la série).
- **README** : paragraphe « Nouvelle peinture » dans l'aperçu, images refaites (rendu, icônes, affiche, couverture de la revue), photo du test de la 0.2.0 gardée avec la légende « ancienne peinture (0.4.0) » ; « Comment ça marche » (modèle, texture, icônes), « Multijoueur », « Pour développer » (constructeur, `--style`) et « Sources et outils » (constructeur, `pz_style.py`) à jour.

**Mesures** (`pz_style.py` du skill `pz-mod-docs`, comparées aux fichiers du jeu 42.22.2 ; note sur 100, 90 visé) :

| Image | Note avant → après | Pixels vifs (néon) | Saturation p90 | Pixels presque blancs | Point le plus clair (lum. p99) |
|---|---|---|---|---|---|
| Pistolet au sol, caméra du jeu (contre les objets du jeu) | 70 → 100 | 21,5 % → 0 % | 82 % → 67 % | 0 % → 0 % | 199 → 113 |
| Texture du pistolet (contre le métal du jeu) | 82 → 100 | 19,5 % → 0 % | 78 % → 66 % | 17,0 % → 0 % | 251 → 137 |
| Texture de la cellule (contre le métal du jeu) | 79 → 100 | 40,3 % → 0 % | 63 % → 18 % | 3,6 % → 0 % | 249 → 131 |
| Texture de la boîte (contre les objets posés du jeu) | 86 → 100 | 8,7 % → 0 % | 62 % → 33 % | 21,5 % → 0 % | 246 → 198 |
| Texture de la revue (contre les objets posés du jeu) | 92 → 100 | 28,0 % → 0,1 % | 84 % → 67 % | 12,0 % → 0 % | 246 → 201 |
| Icône du pistolet | 98 → 100 | 18,8 % → 0 % | 80 % → 66 % | 0 % → 0 % | 209 → 138 |
| Icône de la cellule | 77 → 100 | 41,2 % → 0 % | 79 % → 69 % | 5,7 % → 0 % | 251 → 160 |
| Icône de la boîte | 90 → 100 | 3,1 % → 0 % | 62 % → 30 % | 1,3 % → 0 % | 249 → 200 |
| Icône de la revue | 83 → 100 | 25,6 % → 1,0 % | 84 % → 69 % | 5,6 % → 0 % | 246 → 204 |
| Affiche (512 x 512) | 58 → 99 | 10,7 % → 0 % | 81 % → 66 % | 0 % → 0 % | 206 → 111 |

Le pistolet : 2 672 → 920 triangles ; surface de la texture sans détail (dégradé selon la face) 100 % → 0 %.

**Tests** :
- ✅ le constructeur refait les 4 fichiers du pistolet (modèle, texture, deux icônes) identiques à l'octet près à la variante A de la page de choix ;
- ✅ `make_model.py` puis `make_assets.py` refont les 28 fichiers binaires du mod à l'octet près ; les 16 sons n'ont pas changé (aucune différence pour git) ;
- ✅ boîte englobante de `RayGun.x` identique à celle de la 0.4.0 ; bout du canon à y = 0,147 (point d'attache `muzzle`) ;
- ✅ `luac -p` sur les 4 fichiers Lua ; JSON des traductions valides ;
- ✅ `dev/test_effect.lua` : 16 cas OK (code inchangé) ;
- ✅ `check_readme.py` : 0 erreur, 0 avertissement ;
- ⏳ en jeu, à tester :
  - **dans la main** : le pistolet est tenu comme avant (même place dans la main), avec la nouvelle peinture ; de jour et de nuit, les couleurs ne sont ni trop sombres ni trop claires ;
  - **au sol** : le pistolet posé, la cellule (fiole terne, bouchons sombres), la boîte et la revue (couverture vieillie) ;
  - **le tir** : l'éclair vert part bien du bout du canon (la petite boule de verre) ;
  - au zoom maximum : pas de petit trou au talon de la crosse ni entre deux pièces (faces cachées retirées) ;
  - **icônes dans l'inventaire** : pistolet, cellule, boîte, revue ; l'image du mod (`icon.png`, `poster.png`) dans le menu Mods ;
  - **la revue** : sa couverture posée au sol, et sa lecture (apprend toujours la recette) ;
  - une partie existante : les pistolets, cellules et boîtes déjà là prennent la nouvelle peinture ;
  - **multijoueur** : l'autre joueur voit le nouveau modèle dans la main du tireur et au sol (les deux avec la 0.4.1).

## 0.4.0 — 30/11/2026

Décision du joueur (30/11/2026) : le crash de la soucoupe sort de Retro Ray Gun et devient un mod à part, **Knox Visitor**. Retro Ray Gun garde seulement le pistolet rouge, **la copie humaine**. Le dépôt s'appelle maintenant `fb1cc8d3/KnoxVisitor-RayGun` (dossier local `KnoxVisitor-RayGun`) ; le nom du mod (« Retro Ray Gun ») et son identifiant (`RetroRayGun`) ne changent pas.

- **Retiré** (passé dans Knox Visitor, qui le reprend depuis le tag `v0.3.0`) :
  - le site du crash « Secteur 7 » (`RRG_Site.lua`, `RRG_SiteServer.lua`, `RRG_SiteClient.lua`) ;
  - le pistolet de politesse et sa charge (`RRG_Courtesy.lua`, objets `CourtesyRayGun` et `CourtesyCharge`, modèle `CourtesyPistol.x`, sa texture et son icône, munition `retroraygun:courtesy_charge` de `registries.lua`) ;
  - les six papiers de l'histoire (`RRG_Lore.lua`, `RRG_LoreClient.lua`, `RRG_LoreLoot.lua`, `RRG_Lore.txt`, leurs icônes, `Print_Media.json`, `Print_Text.json`) ;
  - les textes du site et de la carte (`IG_UI.json`), les 4 options « Site du crash », « Zombies du site », « Recharge du pistolet de politesse » et « Objets de l'histoire dans le butin », et 2 conseils de l'écran de chargement (les « météores » du 7 juillet, et la blague sur les tout petits visiteurs) ;
  - les bancs `dev/test_site.lua` et `dev/test_lore.lua`, et les outils du site `dev/find_sites.py` et `dev/pz_tiles.py` ;
  - les images du README qui ne servaient qu'à eux (12 images de `docs/images/`).
- **Gardé** : le pistolet à rayons, les cellules d'énergie, leur boîte, la revue « Récits palpitants du pistolet à rayons », les recettes, le butin, la réparation, l'effet du rayon, les sons, les 4 options du pistolet et le conseil « le pistolet à rayons ne fait des merveilles que sur la chair morte ». L'infobulle du pistolet dit toujours « Une copie, montée d'après une revue de 1954 ».
- **Code** : `RRG_Effect.lua`, `RRG_ClientFX.lua` et `RRG_Loot.lua` reviennent exactement à leur code de la 0.2.8 (ne connaissent que le pistolet rouge : plus de `isRayWeapon`, plus de liste de deux armes). Les scripts `RRG_Items.txt`, `RRG_Models.txt`, `registries.lua` et `sandbox-options.txt` reviennent aussi à la 0.2.8.
- **Anciennes parties** : dans une partie de la 0.3.0, les pistolets de politesse et les papiers **disparaissent** (le jeu ne connaît plus ces objets). Le site déjà construit (des tuiles du jeu) reste, avec ses cellules ; la note « Secteur 7 » de la carte risque d'afficher sa clé brute (`IGUI_RRG_MapNote`). Seules les parties de test du joueur sont concernées.
- **Textes** : description de `mod.info` et de `workshop.txt` sans le site du crash, avec une ligne sur Knox Visitor (facultatif, on y trouve l'original extraterrestre).
- **README** : sections du site, des papiers et du pistolet de politesse retirées ; nouveau paragraphe « Knox Visitor » (ce pistolet est la copie humaine du Rayon du Visiteur trouvé sur le site du crash de Knox Visitor ; l'autre mod est facultatif) ; « Sources et outils » sans les sources qui ne servaient qu'au site et aux papiers. Les outils d'images `docs/outils/visuels/` et les recherches `docs/recherche/` restent, pour l'historique.
- `dev/test_effect.lua` se lance aussi sans argument (`lua dev/test_effect.lua` lit `RRG_Effect.lua` du mod).
- **Série** : section « La série Knox Visitor » du README, la même dans les quatre mods (tableau original ↔ copie avec les dépôts, chaque mod marche seul, caisse K-7, cellules acceptées ou refusées par Ray Generator), et une ligne sur la série dans `workshop.txt`.

**Tests** :
- ✅ `luac -p` sur les 4 fichiers Lua du mod ; aucune chaîne Lua avec des caractères non ASCII ;
- ✅ JSON des traductions valides, mêmes clés en FR et en EN ; chaque option, objet, infobulle, icône et modèle des scripts a sa traduction ou son fichier ;
- ✅ `dev/test_effect.lua` : 16 cas OK ;
- ✅ `grep` : plus aucune référence au site, aux papiers, au pistolet de politesse ni aux options retirées dans `mod/` (seuls le README et l'historique en parlent) ;
- ✅ `check_readme.py` : 0 erreur, 0 avertissement ;
- ⏳ en jeu, à tester :
  - nouvelle partie : pas d'erreur Lua au chargement ; la page « Retro Ray Gun » des options n'a plus que 4 options ; le pistolet tire et tue comme en 0.2.8 (squelette, désintégration, éclair vert) ;
  - partie de test de la 0.3.0 : les pistolets de politesse et les papiers ont disparu sans erreur ; ce que devient la note « Secteur 7 » sur la carte ;
  - avec Knox Visitor actif en même temps (pas encore publié).

## 0.3.0 — 30/11/2026

Demande du joueur (29/11/2026) : « ajouter du lore au pistolet laser ; on pourrait faire un crash d'OVNI et dedans on trouverait le pistolet ». Brainstorm à plusieurs agents (docs/recherche/), choix du joueur : histoire B « Quarante ans de retard » sur le fond de A, épave « sous la bâche », pistolet d'origine « Nacre et verre », version **« Goutte »**, icônes des papiers style **« le fil vert »** (plan : `docs/plan_0.3.md`).

- **L'histoire** : en juillet 1993, une soucoupe tombe dans les bois du comté de Knox ; l'armée l'abat, boucle le « secteur 7 » et parle d'une « pluie de météores ». Les pistolets des magasins de BD sont des copies, montées d'après une revue de 1954 ; l'original est dans l'épave.
- **Le site du crash « Secteur 7 »** : un seul par monde, tiré par le serveur parmi **9 endroits** choisis à la main et vérifiés case par case dans les fichiers de carte du jeu (`dev/find_sites.py`), dans des clairières à l'écart. Construit **une seule fois**, quand sa zone est chargée : cratère et sillon brûlés, bâche kaki sur l'épave, cordon de barbelés et de sacs de sable, 3 tentes, projecteurs éteints, caisses de l'armée, brancard sous un drap, débris. Zombies en tenue autour (soldats, combinaisons de protection, scientifiques ; option). Rien ne se recrée si on casse ou prend les objets.
- **La caisse « pièce à conviction K-7 »** : cellules, objets de l'histoire, et le **pistolet de politesse**.
- **Le pistolet de politesse** (le pistolet d'origine) : même rayon que le pistolet à rayons (un tir tue, mêmes dégâts, même précision) ; **pas de cellules** : 6 charges qui reviennent seules (une toutes les 20 minutes de jeu, option) ; **ne s'use pas** ; on ne peut pas le décharger ; ni recette, ni réparation, ni butin au hasard. **Un par compte** en multijoueur, **un par monde** en solo. Modèle 3D « Goutte » (goutte nacrée, fenêtre de verre verte, crosse fine, halo de cuivre) et son icône, choisis par le joueur sur une page de variantes.
- **Six objets à lire**, ouverts dans la fenêtre des imprimés du jeu (textes FR/EN) : programme télé de 1954, reçu du prêteur sur gages de 1984, note de l'armée du 8 juillet 1993, **rapport du secteur 7**, carnet de bord miniature, badge « Bonjour, je m'appelle : Junior ». Icônes du mod (style « le fil vert »).
- **Le rapport du secteur 7** : en le lisant, le joueur voit l'endroit du site marqué sur **sa carte du monde** (symbole et note). En multijoueur, chacun pour soi.
- **Butin** : les objets de l'histoire sont rares, dans des listes vraiment tirées par des pièces du jeu (vieilles affaires et magasins de BD, prêteurs sur gages, réserves et salles de contrôle de l'armée, casiers des tentes de l'armée, bureaux de police, laboratoires) ; le carnet et le badge sont aussi dans la caisse K-7.
- **Options de partie** (nouvelles) : « Site du crash » (activé), « Zombies du site » (18, de 0 à 60), « Recharge du pistolet de politesse » (20 minutes, de 5 à 240), « Objets de l'histoire dans le butin » (×1, de 0 à 5).
- 3 conseils pour l'écran de chargement.
- Outils (Python standard) : `docs/outils/visuels/` refait le modèle, la texture et les icônes à l'octet près.
- **Relecture du code par un agent neuf** (rien de bloquant ; corrigé avant la publication) :
  - la note « Secteur 7 » de la carte passe par `addUntranslatedText` : le jeu traduit la clé à l'affichage, comme les noms de sa carte ; avec `addTranslatedText`, la carte aurait affiché `IGUI_RRG_MapNote` ;
  - **arrêt brutal** (plantage, serveur arrêté de force) : le jeu enregistre la carte quand on s'éloigne, mais les données du site seulement en quittant, en dormant ou à la sauvegarde du serveur. Chaque objet de la scène porte maintenant une marque : une scène déjà là est reconnue, rien n'est posé deux fois, aucun zombie n'est ajouté, et personne ne reçoit un 2e pistolet (il en porte un, ou la caisse en contient un à son nom) ;
  - caisse K-7 : si sa case est occupée, 7 autres cases sont essayées ;
  - multijoueur : le serveur ne donne l'endroit qu'à un joueur qui a le rapport du secteur 7 ;
  - les abris en bâche de l'épave avaient des conteneurs que le jeu remplissait (canettes vides, bandages sales) : ils sont vides ;
  - option « site » coupée **après** la construction : le site reste et marche (caisse, carte) ; pas de site : le personnage dit « Les coordonnées de ce rapport ne mènent nulle part. » ;
  - le nettoyage du terrain n'enlève plus les cultures, plantes en pot, foin et haies d'un joueur (une ancienne partie peut avoir un potager à cet endroit).
- **Relecture du README** (agents du skill) :
  - les zombies du site n'étaient jamais des scientifiques : la tenue venait d'un calcul fixe ; elle est maintenant tirée au hasard (60 % soldats, 25 % combinaisons de protection, 8 % scientifiques, 7 % médecins) ;
  - un joueur qui portait le pistolet de politesse d'un autre était compté comme servi : seuls comptent maintenant les pistolets à son nom ;
  - textes : le rapport du secteur 7 dit que la caisse K-7 est « devant la tente de commandement » (et non « sous la tente ») ; son infobulle parle d'une clairière (et non d'un champ).
- **Description** de `mod.info` et du Workshop (`workshop.txt`) : le site du crash, le pistolet de politesse, les papiers, les nouvelles options.
- **README** (skill `pz-mod-docs`) : le site (où il peut tomber, comment le trouver, ce qu'il y a), le pistolet de politesse, les papiers et leurs chances, les options, le multijoueur, les limites, les sources ; nouvelles images (rendus, icônes, carte des endroits).

**Tests** :
- ✅ `luac -p` sur tous les fichiers Lua ; JSON des traductions valides (mêmes clés FR et EN) ;
- ✅ `dev/test_effect.lua` : 16 cas OK ;
- ✅ `dev/test_lore.lua` : 1 587 vérifications OK (textes FR/EN, mises en page, butin tiré par des pièces, icônes) ;
- ✅ `dev/test_site.lua` : 20 cas OK (jeu simulé : solo, serveur et deux joueurs, redémarrage, arrêt brutal, case K-7 occupée, options, tenues des zombies) ; 42 versions cassées exprès (`--mutations`), toutes attrapées ;
- ✅ les outils de `docs/outils/visuels/` refont le modèle, la texture et les icônes à l'octet près ;
- ⏳ en jeu, à tester (rien n'a encore été testé en jeu pour la 0.3) :
  - les nouvelles options dans les réglages de la partie (page « Retro Ray Gun ») ;
  - lire le rapport du secteur 7 (le trouver, ou le faire apparaître en mode debug) : symbole vert « ! » et note « Secteur 7 » sur la carte du monde, message « Secteur 7 marqué sur la carte » ;
  - aller au site : la scène (cratère, bâche, barbelés, tentes, caisses, brancard), les zombies en tenue, rien de bizarre (objets qui flottent, tuiles mal tournées) ;
  - la caisse « Pièce à conviction K-7 » : cellules, carnet, badge, et le pistolet de politesse qui arrive quand on s'approche ;
  - le pistolet de politesse : modèle « Goutte » en main et posé au sol, icône, tir (un tir tue), 6 charges, une charge revient toutes les 20 minutes, ne s'use pas, « décharger » refusé ;
  - les six papiers : icônes, ouverture, textes FR ;
  - quitter et recharger : rien ne se recrée ;
  - le multijoueur (serveur et deux joueurs), jamais testé.

## 0.2.8 — 28/11/2026

Demande du joueur : « le pistolet devrait être très puissant : un tir et le zombie est mort ».

- **Un tir tue un zombie** : nouvelle option de partie « Un tir tue un zombie » (`RetroRayGun.OneHitKill`), **activée par défaut**. Un tir qui porte tue le zombie, quelle que soit sa santé et l'endroit touché (tête, corps, bras, jambe). Une partie créée avant cette version reçoit l'option activée.
  - Pourquoi pas simplement plus de dégâts : un zombie a jusqu'à 3,8 de santé (`IsoZombie.resetForReuse`), et le jeu multiplie les dégâts de toute arme à feu par 0,05 dans un bras ou une jambe (`CombatManager.applyRangeHitLocationDamage`), puis les réduit encore. Un tir dans une jambe ne retirait que 0,01 environ.
  - Comment : au moment du coup, avant que le jeu retire les dégâts (`IsoGameCharacter.Hit`), le mod met la santé du zombie à 0,0001. Les dégâts du jeu, même minuscules, la font passer à 0 et c'est le jeu qui tue le zombie, par son chemin normal : compté dans les tués du tireur, squelette, et en multijoueur mort décidée par le serveur. Le mod n'appelle jamais `Kill` lui-même.
  - Si le jeu ignore les dégâts du tir (option du jeu « Chances d'infliger des dégâts »), le zombie garde sa santé : le mod la lui rend à l'image suivante.
  - Option désactivée : exactement le pistolet de la 0.2.7 (dégâts normaux, désintégration qui tue).
- **Désintégration** : avec l'option, elle ne tue plus (le tir tue déjà) ; elle choisit seulement l'effet de la mort, éclair et crépitement plus longs, pour 10 % des zombies tués par défaut (option « Chance de désintégration »).
- **Précision** : `HitChance` 50 → **90**. Avec « Chances d'infliger des dégâts », un tir qui rate son jet de précision ne fait aucun dégât, même s'il touche à l'écran : à 50, un personnage débutant en Visée aurait vu environ un tir sur deux ne rien faire. 90 reste sous le plafond du jeu pour la précision de départ (95) : la distance, la course, le noir ou la panique font encore rater, et la compétence Visée compense. Un pistolet sauvegardé garde sa précision (`HandWeapon.save`) : ceux d'avant la 0.2.8 passent à 90 quand on les prend en main.
- Textes : infobulles des options « Chance de désintégration » et « Multiplicateur de dégâts » (sans effet contre les zombies avec l'option), infobulle du pistolet, description de `mod.info` et de `workshop.txt` (FR et EN).
- Journal (`-debug`) : « one-hit kill: health … -> 0.0001 » à chaque tir, « one-hit kill cancelled » quand le jeu ignore un tir, « old ray gun: hit chance set to 90 ».
- **README** (skill `pz-mod-docs`, mise à jour) : option, mode d'emploi, tableau comparé au M9, « Comment ça marche » avec les preuves, sources du code du jeu, et nouvelle section **Multijoueur** (qui fait quoi, réglages de l'administrateur, comment tester, risques connus, qui étaient dans « Limites connues »).

**Tests** :
- ✅ `luac -p` sur tous les fichiers Lua ; JSON des traductions valides ;
- ✅ `dev/test_effect.lua` (Lua 5.5) : 16 cas OK. Nouveaux : un tir tue à 3,8, 3,5, 1,8 et 0,5 de santé, dans un bras ou une jambe, au corps, à la tête, avec des dégâts minuscules (multiplicateur 0,25) ; tir ignoré = santé rendue à l'identique ; deux tirs avant l'image suivante ; santé déjà sous 0,0001 laissée telle quelle ; désintégration seulement visuelle (jamais de `Kill` du mod, zombie compté une fois) ; une autre arme n'est pas touchée ; côté joueur et côté serveur du multijoueur ; option désactivée = les 5 cas de la 0.2.7 ; précision du script = celle du mod. La santé y est un float, comme dans le jeu ; le fichier de la 0.2.7 y échoue ;
- ✅ `check_readme.py` : 0 erreur ;
- ✅ en jeu (29/11/2026, avis du joueur) : le chargement des cellules dans le pistolet, avec les cellules rangées
  dans une boîte (un conteneur), « c'est ok » ;
- ⏳ en jeu, à tester :
  - un seul tir tue, dans un bras, une jambe, au corps et à la tête, sur des zombies « Résistants » (option du jeu « Résistance ») ;
  - le zombie tué compte une fois dans les zombies tués, son cadavre est un squelette ;
  - avec « Chances d'infliger des dégâts », un tir raté laisse le zombie vivant, avec sa santé (ligne « one-hit kill cancelled ») ;
  - « Chance de désintégration » à 100 : l'effet de désintégration à chaque mort ;
  - option désactivée : 2 à 3 tirs au corps, désintégration qui tue, comme en 0.2.7 ;
  - une partie d'avant la 0.2.8 : l'option est bien activée, un ancien pistolet passe à la précision 90 ;
  - le multijoueur, jamais testé (voir la section Multijoueur du README).

## 0.2.7 — 28/11/2026

Corrections trouvées pendant la refonte du README (skill `pz-mod-docs`) : du butin qui ne sortait jamais, et des textes inexacts.

- **Laboratoires** : la liste `LaboratoryLockers` n'est tirée par aucune pièce du jeu en 42.22.2, ni dans le Lua ni dans le jar. Le pistolet, les cellules, la boîte et la revue qui y étaient rangés n'apparaissaient jamais. Ils vont maintenant dans `TestingLab`, la liste des pièces `laboratory` : bureaux et autres meubles de 87 laboratoires, dans 13 bâtiments. Mêmes poids. Chances par meuble (préréglage Apocalypse) : pistolet ≈ 1,6 %, cellule ≈ 3,1 %, boîte ≈ 0,8 %, revue ≈ 0,4 %. Un pistolet trouvé là est parfois chargé, avec des cellules ou une boîte à côté, comme au comptoir des magasins de BD.
- **Librairies** : la revue était dans `BookstoreMisc`, qui passe après onze listes obligatoires (0 % sur les trois premières étagères). Elle est maintenant sur l'étagère de science-fiction (`BookstoreFantasySciFi`, une par pièce de librairie : 35 pièces dans 20 librairies), avec le poids 2 des magasins de BD : ≈ 4,7 % sur cette étagère.
- **Revue** : `OnCreate = ItemCodeOnCreate.onCreateRecipeMagazine`, comme les revues du jeu. Une revue déjà lue propose « Relire » (« Lu(e) récemment ») et ne réduit plus l'ennui à la relecture. Ne vaut que pour les revues créées après cette version.
- **Infobulles des options** : l'option du jeu s'appelle « Chances d'infliger des dégâts » (et non « chance de dégâts ») ; le multiplicateur de butin cite aussi la boîte, et précise qu'il ne change pas les cellules et la boîte posées à côté d'un pistolet trouvé (FR et EN).
- **Description Workshop** (`workshop.txt`) :
  - noms anglais du jeu (« Scrap Electronics », « Amplifiers », « Light Bulb », « Batteries », « Car Battery », « Patrol Revolver ») et liste exacte des six armes de poing acceptées ;
  - lieux mis à jour : laboratoires, étagère de science-fiction des librairies, magasins de BD ;
  - « éclair vert à chaque tir, sans flamme » au lieu de « à la place d'un éclair de poudre » : le jeu garde sa propre lumière de tir ;
  - plus de recharge de batterie sur un générateur, jamais vérifiée ;
  - plus de ligne « Mod ID », que le jeu ajoute lui-même à la publication.
- **README** : cartes de « Où le trouver » (vue du comté et 7 plans de quartier, dessinés avec `pz_map.py`), laboratoires et librairies dans le tableau des chances et les coordonnées.

**Tests** :
- ✅ `luac -p` sur tous les fichiers Lua, `dev/test_effect.lua` : 5 cas OK ;
- ✅ `pz_where.py` et `loot_chance.py` sur le nouveau fichier de butin : `TestingLab` et `BookstoreFantasySciFi` sont tirées par des pièces de la carte (87 et 35 pièces) ;
- ⏳ en jeu, à tester :
  - le butin des laboratoires et des librairies (nouvelle partie, ou conteneurs pas encore ouverts) ;
  - « Relire » sur une revue neuve après l'avoir lue ;
  - les infobulles des options.

## 0.2.6 — 27/11/2026

Nouveaux sons de rechargement, après une remarque du testeur : « on dirait le bruit des pièces de Mario ».

- La cellule qui entre faisait un clic puis deux notes pures montantes (880 puis 1 320 Hz), presque les notes d'une pièce de jeu de plateforme (988 puis 1 319 Hz). Comme le pistolet se recharge cellule par cellule, on l'entendait huit fois de suite.
- Les sons sont refaits sans aucune note de musique, comme une mécanique électrique :
  - **cellule qui entre** : frottement métallique, « clac » grave de verrou, bref grésillement électrique au contact. Trois variantes tirées au hasard (`RRG_CellIn1` à `3`) ;
  - **cellule qui sort** : petite décharge, déclic, frottement qui descend ;
  - **ouverture du capot** : loquet, grincement court, butée ;
  - **fermeture du capot** : claquement, loquet, bourdonnement grave. L'ancienne note de 1 480 Hz est supprimée.
- `make_assets.py` : nouveaux outils de synthèse (bruit filtré, choc métallique, grésillement, superposition).

**Tests** :
- ✅ analyse du spectre :
  - l'ancien son de cellule avait 83 % de son énergie dans ses deux notes, l'ancienne fermeture du capot 76 % sur sa note ;
  - dans les nouveaux sons, aucune bande ne dépasse 23 % : ce sont des bruits, pas des notes ;
- ✅ les autres fichiers générés (icônes, textures, autres sons) sont identiques à la 0.2.5 ;
- test en jeu (42.22.2, solo, `-debug`, 27/11 de 21 h 23 à 21 h 27, nouvelle partie : désintégration à 100 %, multiplicateur de dégâts du mod à 0,25 ; « Les armes à feu utilisent une chance de dégâts » resté sur « Zombies uniquement ») :
  - ✅ aucune erreur Lua, aucun plantage, sortie normale ;
  - ✅ **première désintégration en solo depuis la 0.2.1**, ce qui valide aussi la correction de la 0.2.5. Deux zombies désintégrés :
    - santé 3,35 → 2,74, puis mort, squelette, `disintegrated=true` ;
    - santé 1,50 → 1,06, même chose.
  - ✅ 2 tirs ignorés par le jeu, bien annulés (même santé avant et après) ;
  - ✅ 1 zombie tué par le tir lui-même, devenu squelette. Le tir n'affichait que 0,88 de dégâts sur 2,33 de santé : la mort vient du calcul du jeu, pas du mod ;
  - ✅ **l'option « Multiplicateur de dégâts » marche** (jamais testée avant) : à 0,25, les tirs font 0,31 au corps et 0,88 à 0,99 à la tête, contre 0,9 à 1,4 et 3 à 3,7 à 1,0 ;
  - la santé baisse moins que les dégâts annoncés au moment du coup (0,90 → −0,61 ; 0,99 → −0,44) : le jeu réduit encore les dégâts après l'événement Lua. C'est sans effet sur le mod, qui regarde seulement si la santé baisse ;
  - 37 lignes `DoubleConfigOption.setValue() "RetroRayGun.DamageMultiplier" 10.0 is greater than max=3.0` sur l'écran des options, avant la partie. C'est l'écran du jeu qui signale une valeur hors limites pendant la saisie (« 10 » en passant de « 1.0 » à « 0.25 »). La valeur enregistrée est bien 0,25 : sans conséquence ;
  - ✅ les nouveaux sons de rechargement sont mieux (avis du testeur) ;
  - ✅ à l'écran, les zombies désintégrés tombent bien en squelette (confirmé par le testeur) ;
  - ✅ le tir du pistolet (éclair vert à la place de la flamme orange, depuis la 0.2.0) est « beaucoup mieux » (avis du testeur).

## 0.2.5 — 27/11/2026

Correction après le test en jeu de la 0.2.4.

- **La désintégration marche enfin en solo.**
  - Le mod vérifie maintenant que le zombie est contrôlé ici avec `zombie:isLocal()` au lieu de `not zombie:isRemoteZombie()`.
  - `isLocal()` est la fonction du jeu faite pour ça : toujours vraie en solo ; en multijoueur, vraie seulement du côté qui contrôle le zombie.
  - En multijoueur, le comportement ne change pas (les deux tests y donnent le même résultat). Il n'est toujours pas testé.
- Nouvelle ligne de test en mode `-debug` quand la désintégration est laissée à l'autre côté : `disintegrate left to the side that controls this zombie`. Plus aucun cas silencieux.

**Tests** :
- ✅ simulation Lua hors jeu, avec `isRemoteZombie()` vrai comme dans le jeu en solo :
  - la 0.2.4 reproduit le bug : le tir qui porte ne donne aucune ligne et ne désintègre rien ;
  - la 0.2.5 passe : tir qui porte → désintégré, squelette, compteur +1 ; zombie mort du tir lui-même → squelette, sans double mort ; tir ignoré → annulé ; zombie contrôlé ailleurs → ligne `left to the side…`, pas de `Kill` ;
- ✅ `Kill(arme, tireur)` et `isLocal()` existent dans le jeu 42.22.2 (vérifié dans le code du jeu et dans Umbrella) ;
- test en jeu (42.22.2, solo, `-debug`, 27/11 de 21 h 04 à 21 h 06, même partie avec la désintégration à 100 %). Le mod a été rechargé à 21 h 04, donc c'est bien la 0.2.5 :
  - ✅ aucune erreur Lua, aucun plantage, sortie normale ;
  - ✅ 7 coups : 5 tirs ignorés par le jeu, bien annulés (santé 1,45 avant et après), et 2 zombies tués par le tir lui-même, devenus squelettes ;
  - ⏳ **test non concluant** pour la désintégration : aucun tir n'a fait des dégâts sans tuer.
    - Les zombies étaient faibles (1,22 et 1,45 de santé) et presque tous les tirs étaient à la tête (2,9 à 3,7) : un tir qui porte les tuait d'un coup.
    - Le seul tir au corps (1,35) a été ignoré par le jeu.
  - Pour le prochain test, dans une nouvelle partie :
    - désintégration à 100 % ;
    - multiplicateur de dégâts du mod à 0,25 : un tir qui porte ne tue presque plus ;
    - option du jeu « Les armes à feu utilisent une chance de dégâts » sur « Désactivé » : plus de tirs ignorés.

## 0.2.4 — 27/11/2026

Lignes de test plus précises après le test en jeu de la 0.2.3. Le comportement du mod ne change pas.

- En mode `-debug`, la décision de désintégration affiche la santé du zombie au moment du tir et au tick suivant :
  - `disintegrate: health X before the shot, Y after` ;
  - `disintegrate cancelled: the game ignored this shot's damage (health X before, X after)`.
- Elles montrent que le tir a porté (santé en baisse) ou qu'il a été ignoré (santé inchangée), même pour un tir dans un membre.

**Tests** :
- ✅ simulation Lua hors jeu, sans `next()` comme dans le jeu : tir qui porte → désintégré et squelette, tir ignoré → rien, compteur de zombies tués +1 ;
- test en jeu (42.22.2, solo, `-debug`, 27/11 de 20 h 49 à 20 h 54, nouvelle partie avec la désintégration à 100 %, « Les armes à feu utilisent une chance de dégâts » sur « Zombies uniquement », Plasma Saber activé aussi) :
  - ✅ aucune erreur Lua, aucun plantage, retour normal au menu ;
  - ✅ 2 tirs ignorés par le jeu, bien annulés, avec la même santé avant et après (3,16 → 3,16) ;
  - ✅ 1 zombie tué par le tir lui-même : squelette (`disintegrated=false`, normal : il était déjà mort au tick) ;
  - ❌ les 4 tirs suivants n'ont donné **aucune** ligne de décision et aucune désintégration.
    - Cause : `zombie:isRemoteZombie()` vaut **vrai en solo**. Dans le jeu, il renvoie « le zombie n'a pas de propriétaire réseau » (`NetworkZombieComponent.authOwner == null`), et en solo aucun zombie n'en a.
    - Le mod croyait donc que chaque zombie était contrôlé par un autre joueur, et laissait la désintégration à cet autre côté, sans rien écrire.
    - Ce bug existait depuis la 0.2.2 : en solo, aucune désintégration ne pouvait réussir. La simulation hors jeu le reproduit. Corrigé en 0.2.5.

## 0.2.3 — 27/11/2026

Correction après le test en jeu de la 0.2.2.

- **Erreur à chaque image corrigée** (`Object tried to call nil in onTick`, `RRG_Effect.lua:84`, une fois par image, 1 246 fois avant la sortie de la partie).
  - La 0.2.2 utilisait la fonction Lua `next()`, qui n'existe pas dans le Lua du jeu (Kahlua) : le jeu ne fournit que 18 fonctions de base, sans `next` (vérifié dans le code du jeu).
  - Les zombies en attente de désintégration sont maintenant comptés à part : plus besoin de `next()`.
- La désintégration de la 0.2.2 ne pouvait donc pas marcher en jeu : son test reste à faire.

**Tests** :
- ✅ simulation Lua hors jeu sans `next()` : l'ancienne version reproduit l'erreur de la ligne 84, la nouvelle passe (tir qui porte → désintégré, tir ignoré → rien, deux tirs avant le tick → un seul `Kill`)
- test en jeu (42.22.2, solo, `-debug`, 27/11 de 20 h 39 à 20 h 45, désintégration à 10 %, option du jeu « Les armes à feu utilisent une chance de dégâts » sur « Zombies uniquement ») :
  - ✅ aucune erreur Lua dans tout le journal, aucun plantage, sortie normale ;
  - ✅ 8 coups enregistrés, 1 zombie tué par le rayon : `skeleton=true`, dans la même image que le coup (tir à 3,60 sur un zombie à 1,46) ;
  - ✅ 2 tirages sous le seuil (4 et 2), tous deux annulés (`disintegrate cancelled`) :
    - le premier est un tir à la tête de 3,03 sur un zombie à 0,87 de santé, qui n'est pas mort : le jeu avait bien ignoré ce tir. La 0.2.2 aurait désintégré ce zombie avec un raté ;
    - le second est un tir dans un membre (0,07) : le journal ne montre pas si la santé avait baissé. Les lignes de test de la 0.2.4 l'affichent ;
  - un autre tir à la tête (3,35 sur un zombie à 2,92) ne l'a pas tué non plus : au moins 2 tirs sur 8 ignorés par le jeu. C'est la règle normale : le pistolet M9 du jeu a la même précision de base (`HitChance 50`) ;
  - ⏳ pas encore de désintégration réussie : à tester avec la désintégration à 100 %.
  - ✅ **la revue apprend la recette** : le testeur l'a lue pendant cette partie. La sauvegarde (`players.db`) contient `RRG_AssembleRayGun` dans la liste des recettes connues du personnage, juste après ses compétences. C'est la seule recette de la liste : elle vient donc de la revue, pas d'un apprentissage automatique (Électricité 8).

## 0.2.2 — 27/11/2026

Correction après le 2ᵉ test en jeu de la 0.2.1.

- **La désintégration ne joue plus sur un tir dont le jeu ignore les dégâts.**
  - Avec l'option du jeu « Les armes à feu utilisent une chance de dégâts », un tir qui rate son jet de précision touche quand même à l'écran, mais ne fait aucun dégât.
  - Le tirage reste fait au moment du coup, mais la décision attend le tick suivant :
    - si la santé du zombie a baissé, le tir a porté et le zombie est désintégré ;
    - sinon, rien ne se passe.
  - La désintégration passe maintenant par `zombie:Kill(arme, tireur)`, qui fait le travail du jeu : santé à zéro, `OnZombieDead`, animation de mort. Le compteur de zombies tués du tireur augmente.
  - En multijoueur, seul le côté qui contrôle le zombie le tue.
- Infobulle de l'option « Chance de désintégration » mise à jour.
- Nouvelle ligne de test en mode debug : `disintegrate cancelled: the game ignored this shot's damage`.

**Test en jeu du 27/11/2026** : ❌ erreur `Object tried to call nil in onTick` (`RRG_Effect.lua:84`) à chaque image, dès le chargement de la partie : `next()` n'existe pas dans le Lua du jeu (corrigé en 0.2.3).

Points à vérifier avec la 0.2.3, de préférence avec la désintégration à 100 % dans les options de la partie :
- certains tirs donnent `disintegrate`, d'autres `disintegrate cancelled` (ratés déguisés) ;
- chaque `disintegrate` est suivi de `zombie dead -> skeleton=true disintegrated=true`, avec l'animation de mort et un cadavre squelette ;
- aucun plantage.

## 0.2.1 — 26/11/2026

Corrections après le test en jeu de la 0.2.0.

- Option de partie « Chance de désintégration (%) » : le `%` est écrit `%%`, comme dans les traductions du jeu. Sans ça, le titre provoquait une erreur de formatage.
- Lignes de test dans `console.txt`, seulement en mode `-debug` :
  - `hit zombie … health … damage … roll …` à chaque coup du pistolet ;
  - `disintegrate` quand la désintégration réussit ;
  - `zombie dead -> skeleton=…` quand un zombie tué par le rayon se transforme.

**Test en jeu** (42.22.2, solo, `-debug`, 27/11 de 16 h 57 à 17 h 08, avec le mod Plasma Saber activé aussi) :
- ✅ le titre de l'option s'affiche : plus d'erreur de formatage ;
- ✅ aucun plantage : pas de nouveau rapport macOS ni de `hs_err`, sortie normale ;
- ✅ les tirs touchent : 8 coups enregistrés ;
  - santé des zombies touchés de 1,58 à 2,90 ;
  - dégâts par tir de 1,0 à 1,35, et un coup critique à 3,84 ;
  - il faut donc 2 à 3 tirs au corps pour tuer un zombie ;
- ✅ 2 zombies tués par le rayon → `skeleton=true`, et leurs cadavres sont bien des squelettes à l'écran ;
- ✅ éclair vert au tir et nouveaux sons (confirmé à l'écran par le testeur) ;
- ⏳ aucune désintégration sur 8 tirages (14, 75, 65, 23, 64, 68, 34, 76 pour un seuil de 10). Normal à 10 % : on en attendait 0,8 ;
- ✅ deux coups à 0,05 et 0,06 de dégâts : des tirs dans un bras ou une jambe, comportement normal du jeu.
  - Pour toute arme à feu de la B42, `CombatManager.applyRangeHitLocationDamage` multiplie les dégâts par 3 sur la tête (`HEAD_HIT_DAMAGE_SPLIT_MODIFIER`) et par 0,05 sur un membre (`LEG_HIT_DAMAGE_SPLIT_MODIFIER`).
  - Ce ne sont pas des coups de crosse, comme supposé d'abord : une poussée passe par l'arme « mains nues » (`SwipeStatePlayer.doAttack`), que le mod ne compte déjà pas ;
- un avertissement `skinningData is null` du jeu, une fois, au moment où le modèle squelette remplace l'autre. Sans conséquence.

**2ᵉ test en jeu** (27/11 de 18 h 09 à 18 h 16, même configuration) :
- ✅ aucun plantage, sortie normale ;
- ✅ première **désintégration** : tirage 1 sur 10, le zombie meurt sur le coup et devient squelette (`disintegrated=true`) ;
- ✅ 4 zombies tués par le rayon, tous en squelette, en 25 coups enregistrés ;
- plusieurs zombies semblaient insensibles : la même santé (0,79 ou 1,88) sur une dizaine de coups de 3 à 4.
  - Explication : la partie avait l'option du jeu « Les armes à feu utilisent une chance de dégâts » sur « Zombies uniquement » (`FirearmUseDamageChance = 2`).
  - Dans ce mode, un tir qui rate son jet de précision touche quand même à l'écran, mais le jeu ignore ses dégâts (`CombatManager.getHitData`, statistique « Bullets Damage Ignored »).
  - C'est le comportement normal de toutes les armes à feu ;
- ❌ ces tirs ignorés passaient quand même le tirage de désintégration : un raté pouvait désintégrer un zombie. Corrigé en 0.2.2 ;
- ✅ la boîte de cellules s'ouvre et donne bien 16 cellules (confirmé par le testeur) ;
- ⏳ la revue, les recettes, la réparation et les options de partie ne sont pas visibles dans le journal.

## 0.2.0 — 26/11/2026

Refonte après la revue par quatre agents (plantage, équilibrage, présentation, code et compatibilité 42.22).

- **Plantage corrigé** : plus jamais de squelette vivant.
  - La cause : le moteur suit 35 os quand on vise, alors que le modèle squelette en a 45. Viser un squelette vivant faisait planter `libPZBullet`.
  - Désormais, un zombie tué par le rayon devient un cadavre squelette, et chaque tir a 10 % de chance de le désintégrer.
- **Code** :
  - relais client vers serveur supprimé ;
  - double-clic sur la boîte corrigé (nom de recette avec son module) ;
  - tout est préfixé : module `RetroRayGun`, munition `retroraygun:energy_cell`, fichiers `RRG_*` ;
  - `versionMin=42.22`.
- **Équilibrage** :
  - dégâts 0,9 à 1,4, portée 16, bruit 50, cadence 12, critique 20 % ;
  - usure plus rapide (1 sur 80), poids 1,6 ;
  - pistolet moins fréquent dans les labos.
- **Recettes** :
  - la recette du pistolet s'apprend avec une revue (ou automatiquement à Électricité 8) ;
  - les cellules coûtent la moitié de la charge d'une pile ;
  - variante avec une batterie de voiture ;
  - réparation avec des débris électroniques.
- **Effets et sons** :
  - éclair vert au tir à la place de la flamme orange ;
  - 12 sons rétro ;
  - crépitement et éclair à la transformation en squelette.
- **Finitions** :
  - options de partie (désintégration, dégâts, butin) ;
  - textures de la cellule, de la boîte et de la revue ;
  - icônes et affiche rendues depuis le modèle 3D.
- **Vérifié avec les sources** : tous les appels Lua existent dans Umbrella 42.22. Les clés de script sont conformes à PZ-API-Docs ; trois clés que le jeu n'utilise pas ont été retirées.

**Test en jeu** (42.22.2, solo, `-debug`, 26/11 de 20 h 41 à 20 h 50) :
- ✅ le mod se charge, ainsi que les traductions FR/EN et la page d'options ;
- ✅ aucun plantage : pas de nouveau rapport macOS ni de `hs_err` ;
- ✅ le pistolet est bien tenu en main ;
- ❌ le titre de l'option « Chance de désintégration (%) » provoque une erreur de formatage (corrigé en 0.2.1) ;
- ❌ sur un groupe de zombies en train de manger un cadavre, environ 8 tirs sans qu'aucun ne tombe. La cause reste inconnue : les tirs ratent-ils ou ne font-ils pas assez de dégâts ? La partie avait la résistance des zombies sur « Aléatoire » et un multiplicateur de dégâts à 1,0 ;
- ⏳ pas encore vu en jeu :
  - la transformation en squelette à la mort et la désintégration ;
  - la boîte, la revue, les recettes et la réparation ;
  - les sons et l'éclair vert.

## 0.1.0 — 26/11/2026

Première version : pistolet à rayons fabricable et trouvable, cellules d'énergie et boîte de 16, modèle 3D, sons, traductions EN/FR.

**Test en jeu** (42.22.2, solo, `-debug`) :
- ✅ le mod se charge et apparaît dans la liste des mods ;
- ✅ les objets sont traduits ;
- ✅ modèle 3D en main, tir, transformation en squelette et rechargement fonctionnent ;
- ❌ plantage natif en visant un zombie squelette encore vivant (corrigé en 0.2.0) ;
- les morts et retours au menu observés venaient des raccourcis cachés Ctrl+D et Ctrl+A du mode debug (le mod n'y est pour rien). En mode debug, viser au clic droit.
