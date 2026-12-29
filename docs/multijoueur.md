# Multijoueur : qui exécute quoi

Le résumé pour les joueurs et l'administrateur est dans « Multijoueur » du [README](../README.fr.md). Règles du jeu
suivies : celles du skill `pz-mod-docs` (`references/multijoueur.md`, jeu 42.22.2).

## État

**Un essai multijoueur local réel, le 05/12/2026**, sur la 0.5.1 : un serveur dédié local et deux jeux sur le même
Mac. C'est le premier essai du mod à plusieurs (versions 0.4.1 à 0.5.1 : jamais essayé ; les autres essais du
CHANGELOG sont en solo). Il a trouvé trois bugs, corrigés en 0.5.2 (détail dans le tableau plus bas) :

1. chez les autres joueurs, un zombie tué au rayon laissait un **cadavre normal** au lieu d'un squelette ;
2. le **tirage de la désintégration** pouvait différer entre le tireur et le serveur (les dégâts entraient dans le
   calcul) ;
3. l'**éclair vert du tir** n'était vu que du tireur.

**Le soir du 05/12/2026, le pistolet lui-même** (0.5.2, serveur dédié local, deux jeux sur le même Mac) : ✅ il tue
d'un tir ; le squelette est vu par le tireur, l'autre joueur et le serveur ; l'autre joueur voit l'éclair vert ; une
charge par tir.

**En jeu, l'après-midi** : même correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) ; le pistolet lui-même
n'avait pas encore été tiré. Essai du 05/12/2026 après-midi (serveur dédié local, deux jeux) : le Rayon porte exactement les mêmes
corrections (même structure de code) ; squelette chez l'observateur ✅ 3 sur 3, même tirage chez le tireur et au
serveur ✅ (53, 2, 4), éclair chez l'observateur ✅ à chaque tir (`OnWeaponSwing` reçu avec la visée à vrai, 9 tirs sur
9), aucune erreur Lua. Ces 3 zombies ont été tués par de vrais tirs (un premier constat, « tués d'un coup de crosse »,
était faux : la visée tenue par le script d'essai fait tirer le jeu tout seul, et les charges étaient revenues
entre-temps) ; un deuxième essai, vers 17 h, l'a confirmé (`isDoShove()` faux au coup, chez le tireur comme au
serveur).

Hors jeu, le banc `dev/test_effect.lua` simule le tireur, le serveur et,
depuis la 0.5.2, un autre joueur (la mort reçue avant le coup relayé, le même tirage des deux côtés) ;
`dev/test_1954.lua` simule aussi, pour les deux armes, le crépitement de la mort chez un joueur (0.5.1). Les risques
connus sont listés plus bas.

Pour les joueurs, rien ne change : tout le monde doit avoir le mod, à la même version (`modversion` dans `mod.info`).
Depuis la 0.5.1, à deux joueurs proches, chacun entend **une seule fois** le crépitement d'un zombie tué par le rayon
(avant, deux fois).

## Qui exécute quoi

| Quoi | Qui l'exécute | Ce qui se passe à plusieurs |
|---|---|---|
| Un tir tue un zombie (santé à 0,0001 au coup, rendue si le tir est ignoré) | le serveur et le tireur (`shared/`) : l'événement de coup arrive chez le tireur et sur le serveur ; chez les autres joueurs, le coup relayé arrive après la mort et ne fait plus rien (essai du 05/12/2026). Un coup sans tirer (crosse, pistolet, pied), l'arme à rayon en main, n'est jamais compté comme un tir (0.5.2, `isShove` : `attacker:isDoShove()`) ; sur le serveur, cet état vient du paquet de coup (`fields.hit.Player`, bit 2 de `playerFlags`) | le serveur applique les dégâts et tue le zombie (`die()`), puis envoie sa mort aux joueurs. Chez un joueur, le jeu ignore les dégâts d'un zombie qu'il ne contrôle pas : le mod lui rend sa santé à l'image suivante, et la mort du serveur le tue quand même (vérifié : `IsoGameCharacter.hitConsequences`, `IsoZombie.hitConsequences`, `DeadCharacterPacket.processClient`, `IsoGameCharacter.dieNetwork`). ⏳ |
| Squelette à la mort | le serveur et chaque joueur (`OnZombieDead`) | le serveur et le tireur posent l'état squelette d'après la marque de leur propre coup (`RRG_rayHit`). Chez les **autres joueurs**, la mort envoyée par le serveur (`DeadZombiePacket`, priorité « immédiate ») arrive avant le coup relayé, qui sort alors sur `isDead()` : jusqu'à la 0.5.1, ils voyaient un cadavre normal (❌ essai du 05/12/2026 ; l'état squelette des variables réseau du zombie, `NetworkZombieVariables`, n'y a rien changé). Depuis la 0.5.2 (`killedByRemoteRay`), chez un joueur, un zombie sans marque tué par un autre joueur qui tient une arme à rayon devient squelette lui aussi : le tueur vient du paquet de mort (`IsoGameCharacter.Kill` pose `setAttackedBy` puis appelle `IsoZombie.onKilled`, qui déclenche `OnZombieDead`) et l'arme qu'il a en main est connue de tous. Le cadavre ne peut pas être changé après coup : `IsoDeadBody` n'a pas de `setSkeleton`, et son changement `BECOME_SKELETON` viderait ses vêtements et son conteneur chez les joueurs seulement (`IsoDeadBody.loadChange`). ✅ même correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) ; le pistolet lui-même reste ⏳ en jeu |
| Tirage de la désintégration | le serveur et chaque joueur | « Un tir tue un zombie » activée : même résultat partout, calculé à partir du **seul numéro réseau** du zombie (`getOnlineID`, 0.5.2), pas au hasard ; un même zombie a donc le même tirage à chaque tir, et les autres joueurs font le même calcul pour un zombie tué par un autre. Jusqu'à la 0.5.1, les dégâts du coup entraient dans le calcul ; ils ne sont pas les mêmes chez le tireur et au serveur (1,29 contre 3,47 pour un même tir, ❌ essai du 05/12/2026 avec le Rayon du Visiteur de Knox Visitor, même calcul) : les deux côtés pouvaient tomber sur deux résultats. Option désactivée : un vrai tirage au hasard (`ZombRand`) à chaque tir, par le serveur, seul à décider (0.5.7). ✅ même correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) ; le pistolet lui-même reste ⏳ en jeu |
| Modèle, texture et icônes (0.4.1) | chaque joueur, depuis ses propres fichiers du mod | chacun voit la peinture de sa version du mod : tout le monde doit avoir la même version pour voir la même chose. Rien ne passe par le réseau. ⏳ |
| Éclair vert et crépitement de la mort, éclair du tir | chaque joueur (`client/`), pour lui | lumières locales (`IsoLightSource`). Le crépitement (0.5.1) est joué par chaque joueur qui reçoit la mort du zombie, pour lui seul : un émetteur libre du monde posé sur le zombie et `playSoundImpl("RRG_Disintegrate", false, nil)` (`RRG_ClientFX.lua`, `RRG.onSkeletonized`), qui n'envoie rien sur le réseau (vérifié : `IsoWorld.getFreeEmitter`, `FMODSoundEmitter.playSoundImpl` → `playClip`). Jusqu'à la 0.5.0, `zombie:getEmitter():playSound` l'envoyait aussi aux joueurs proches (`FMODSoundEmitter.playSound` → paquet `PlaySound`, relayé par `PlaySoundPacket.processServer`), qui jouaient déjà le leur : deux crépitements à deux. Même chemin pour le pistolet de 1954 (`OnZombieDead` → `RRG.onSkeletonized`). C'est la méthode du Rayon du Visiteur de Knox Visitor et du bip de sa balise. **Éclair du tir d'un autre joueur** (0.5.2) : chez les autres joueurs, le jeu ne déclenche pas `OnWeaponSwingHitPoint` (lancé par `CombatManager`), seulement `OnWeaponSwing` (lancé par `SwipeStatePlayer`) : jusqu'à la 0.5.1, seul le tireur voyait l'éclair (❌ essai du 05/12/2026). Maintenant, `OnWeaponSwing` d'un autre joueur qui vise avec une arme à rayon allume le même éclair chez l'observateur ; un joueur qui ne vise pas pousse au lieu de tirer : pas d'éclair ; depuis la 0.5.7, pas d'éclair non plus s'il pousse en visant (`isDoShove()`). Le tireur garde l'éclair d'`OnWeaponSwingHitPoint`. Éclair du tir d'un autre joueur : ✅ même correction, vérifiée en jeu sur le Rayon du Visiteur (Knox Visitor 0.5.2) ; le pistolet lui-même reste ⏳ en jeu. Crépitement à plusieurs (0.5.1) : ⏳ |
| Désintégration, option « Un tir tue un zombie » **désactivée** | le **serveur** seul (0.5.7, `not isClient()`) | il fait le tirage, tue le zombie et envoie sa mort. Jusqu'à la 0.5.6, le joueur qui contrôlait le zombie faisait aussi son tirage : désintégré chez lui, vivant sur le serveur (essai à trois joueurs hors jeu, 27/12/2026). ✅ en jeu, 29/12/2026 (0.5.10 : jusque-là, le zombie désintégré se relevait) |
| Butin (pistolet, cellules, boîte, revue, pistolet de 1954 inachevé) | le serveur (`server/`) | les meubles se remplissent sur le serveur ; le serveur seul relit le butin quand l'option de butin change (`ItemPickerJava.Parse`, pas chez un joueur ; vérifié par `dev/test_1954.lua`) ⏳ |
| Pistolet de 1954 : le rayon (0.5.0) | les mêmes chemins que le pistolet à rayons (`shared/`, `client/`) | il passe par `RRG.isRayWeapon` : un tir tue, squelette, désintégration, éclair vert, exactement comme ci-dessus. Le banc simule le côté joueur (santé rendue, puis la mort envoyée par le serveur garde l'effet) et le côté serveur (tué par le jeu) avec cette arme ⏳ |
| Finir le pistolet de 1954 (0.5.0), autres recettes, réparation | la recette du jeu (`craftRecipe`, `fixing`), comme toutes les recettes | aucun code Lua, aucune donnée de partie : la fabrication passe par le chemin normal du jeu en multijoueur. ✅ 17/12/2026, serveur dédié : la revue apprend la recette (serveur et joueur d'accord), assemblage, 4 cellules d'une pile, cellules d'une batterie de voiture, réparation (3 débris électroniques, 3 → 4 sur 10), pistolet de 1954 fini, boîte ouverte et refaite, les mêmes objets des deux côtés. Une pile entamée par la recette de cellules peut afficher une utilisation de moins chez le joueur que sur le serveur (70 contre 71 sur 142) : le serveur fait foi, le jeu se réaligne au changement suivant (comportement du jeu) |
| Modèles, textures, icônes du pistolet de 1954 | chaque joueur, depuis ses fichiers du mod | tout le monde doit avoir la même version du mod pour voir le même jouet ⏳ |
| Multiplicateur de dégâts, précision des anciens pistolets | à la prise en main (`OnEquipPrimary`), sur le serveur et chez le joueur, chacun de son côté ; à l'arrivée dans la partie (0.5.6) : `OnCreatePlayer` chez le joueur, puis une commande `refreshHeld` au serveur à la première image | ✅ 17/12/2026, serveur dédié : prise en main avec ×2 puis ×3, le serveur et le joueur à jour. Arrivée en tenant le pistolet : jusqu'à la 0.5.5, les anciennes valeurs restaient des deux côtés (le jeu ne lance pas `OnEquipPrimary`, et le serveur ne reçoit ni `OnCreatePlayer` ni `OnPlayerUpdate` pour un joueur connecté) ; une commande envoyée dans `OnCreatePlayer` se perd (pendant le chargement) ; 0.5.6 : précision 90 et dégâts de l'option des deux côtés, en dédié et en partie hébergée (hôte et invitée) |

## Pour l'administrateur du serveur

- `Mods=RetroRayGun` dans `Zomboid/Server/<nom du serveur>.ini` et `WorkshopItems=3851402377` ;
- les options de partie sont dans `Zomboid/Server/<nom du serveur>_SandboxVars.lua`, table `RetroRayGun`
  (`OneHitKill = true`, `DisintegrateChance = 10`, `DamageMultiplier = 1.0`, `LootMultiplier = 1.0`), ou dans les
  options de partie à la création du serveur ;
- anti-triche : rien à régler (le mod ne déplace pas les joueurs et ne change pas leur vitesse).

## Risques connus

Lus dans le code du jeu, ⏳ à vérifier à plusieurs :

- option « Un tir tue un zombie » **désactivée** : un zombie contrôlé par le jeu d'un autre joueur et tué par les dégâts
  ordinaires du tir peut manquer dans les « Zombies tués » du tireur jusqu'à sa prochaine connexion. C'est le jeu : il le
  fait avec toutes ses armes ; le compte du serveur est juste ;
- un joueur qui contrôle le zombie retire lui aussi les dégâts de sa copie (sans la tuer). Si le serveur ignorait ce
  tir alors que ce joueur l'applique, sa copie resterait à 0 de santé, vivante, jusqu'à ce que le serveur la corrige ;
- chez les autres joueurs, le squelette est déduit de l'arme que le tueur a en main (0.5.2) : un zombie achevé d'un
  coup de pied par un joueur qui tient une arme à rayon sera squelette chez les autres, normal chez lui et au
  serveur (cas rare laissé) ;
- option « Un tir tue un zombie » **désactivée** : chez les autres joueurs, l'effet d'un zombie tué par un autre
  (désintégré ou non, donc un éclair plus ou moins long) est tiré à part, avec le calcul commun, et peut différer de
  ce qui s'est passé sur le serveur ; le tireur, lui, voit toujours l'éclair court (effet visuel seulement) ;
- un pistolet sauvegardé avant la 0.2.8 : sa nouvelle précision et le multiplicateur de dégâts sont posés à la prise
  en main, peut-être seulement chez le joueur.

## Tester à plusieurs

1. Menu principal > **Héberger** (un vrai serveur, mais l'hôte est administrateur et l'anti-triche est coupé), avec
   le mod coché ; lancer le jeu en `-debug` pour avoir les lignes `[RetroRayGun]`. L'essai du 05/12/2026 a pris un
   serveur dédié local et deux jeux sur le même Mac : c'est possible sans deuxième ordinateur.
2. Un deuxième ordinateur rejoint la partie, avec le même mod copié dans son dossier `Zomboid` (voir « Installer »
   dans le README).
3. À vérifier, pour chacun des deux joueurs (avec le pistolet à rayons, puis avec le pistolet de 1954) :
   - un tir dans un bras, une jambe, la tête tue le zombie ; le cadavre est un squelette **chez les deux** (0.5.2 :
     chez l'autre joueur, le journal `-debug` dit « killed by … holding a ray weapon (another player): skeleton here
     too ») ; le zombie compte une seule fois dans les tués du tireur ;
   - l'autre joueur voit l'éclair vert de chaque tir (0.5.2), et rien quand le tireur pousse sans viser ;
   - avec « Chance de désintégration » à 100, l'effet se voit chez les deux ; à 50, chaque zombie est désintégré (ou
     non) chez les deux à la fois (0.5.2 : même tirage partout) ;
   - un coup de crosse, pistolet en main (0.5.2) : le zombie ne meurt pas d'un coup et ne devient pas squelette ; un
     tir juste après le tue ;
   - avec « Chances d'infliger des dégâts », un tir raté laisse le zombie vivant chez les deux ;
   - option désactivée : la désintégration ne compte pas le zombie deux fois ;
   - les deux joueurs côte à côte, l'un tue un zombie au rayon : chacun doit entendre le crépitement **une seule
     fois** (0.5.1), avec les deux armes, puis en inversant les joueurs ; le joueur 2 à 20 ou 30 cases l'entend une
     seule fois au plus ;
   - pistolet de 1954 : un joueur finit le jouet (le pistolet fini apparaît chez lui, une seule fois, et l'autre
     joueur le voit dans sa main et au sol) ; un joueur qui rejoint la partie après voit aussi le pistolet posé au
     sol ; le butin se remplit sur le serveur.
4. Lire `~/Zomboid/console.txt` sur chaque ordinateur, et le journal du serveur. Noter les résultats au CHANGELOG.
