# C — L'épave de l'OVNI : le jeu et le visuel

Brainstorm pour Retro Ray Gun (B42.22.2). Agent C : la boucle de jeu, les concepts, l'équilibrage, le visuel.
L'histoire est le travail de l'agent A, la faisabilité technique celui de l'agent B. Ce qui dépend d'eux est
marqué **⏳ A** ou **⏳ B**. Rien n'a été modifié dans les dépôts.

**Droits** : *Mars Attacks!* sert d'ambiance seulement (science-fiction kitsch des années 50). Pas de nom, pas de
personnage, pas de dessin ni de logo de cette œuvre. La soucoupe « disque + dôme + hublots » est un motif de
genre, utilisé partout depuis 1947, et ne pose pas de problème. Ce qu'on évite : des visiteurs à gros cerveau
sous un casque de verre, un cri reconnaissable, un pistolet recopié d'un film.

## En bref

- **Trois concepts** :
  1. **L'épave du cordon**. Elle est là dès le début, cachée en forêt, entourée par un cordon de l'armée que
     l'épidémie a laissé à l'abandon.
  2. **Le crash en direct**. Une nuit, une lueur verte traverse le ciel : c'est une course contre la horde.
  3. **Les morceaux de l'astronef**. Trois pièces sont cachées dans trois lieux, et on les rassemble à l'épave.
- **Le visuel** : trois pistes pour l'épave (soucoupe plantée, coque éventrée, sous la bâche de l'armée) et trois
  pistes pour le pistolet « d'origine ». Les deux croquis sont dans ce dossier.
- **Ma recommandation** :
  - le concept 1, avec la piste 3 du visuel : la bâche et le cordon, d'où dépasse la soucoupe plantée ;
  - un pistolet « Nacre et verre » qui n'est **pas plus fort**, seulement différent ;
  - le butin actuel inchangé.

## 1. Ce qui décide de l'équilibrage

Ce que le mod fait déjà (README et CHANGELOG, version 0.2.8) :

| Point | Valeur | Conséquence pour l'épave |
|---|---|---|
| Puissance | un tir qui porte tue (option, activée par défaut) ; précision 90 | on ne peut pas faire « plus fort » sans casser le jeu |
| Munitions | 8 cellules, chargées une par une ; une batterie de voiture donne ≈ 200 cellules (2 % de charge pour 4), et elle se recharge | les cellules ne sont **pas rares** : en donner n'est pas une vraie récompense |
| Usure | 1 chance sur 80 par tir ; réparation avec 3 pièces électroniques, Électricité 4 | ne pas s'user est un confort, pas un gain de puissance |
| Où l'avoir | butin (camps, labos, commissariats, BD) et fabrication (Électricité 4 + revue) | l'épave ne doit pas être le seul moyen de l'avoir |

**La règle qui en découle** : l'épave donne une aventure (un lieu, un danger, une histoire), un trophée qui a son
propre aspect, du confort plutôt que de la puissance, et du savoir. Elle ne donne ni « plus fort » ni « plus de
munitions ».

Sur le Workshop, « quelque chose tombe du ciel avec du butin » est un thème saturé : météores, largages (recherche
du 28/11, `idees/I2_communaute.md`). Ce qui distingue ce mod doit donc être **le lieu et son histoire**, pas la
chute.

## 2. La boucle de jeu

**Entendre parler → trouver → approcher → entrer → repartir → après.**

### 2.1 Entendre parler (du plus vague au plus précis)

| Indice | Quand, où | Ce qu'il apprend au joueur | Ce qui existe déjà dans le jeu |
|---|---|---|---|
| Conseil de l'écran de chargement | toujours | une rumeur : « Les journaux de juillet parlaient d'une météorite tombée dans les bois. L'armée a fermé la route. » | les conseils d'un autre mod du même auteur |
| Flash d'info des premiers jours | radio et télé, jours 1 à 3 | la chute, l'armée qui boucle un secteur boisé, un nom de lieu-dit | les chaînes d'info du jeu (WBLN News, KnoxTalk Radio) ⏳ B |
| Coupure de journal | butin : bibliothèques, maisons, bureaux | la ville la plus proche, une photo floue | lecture par « Inspecter », comme les papiers d'un autre mod du même auteur |
| Carte de l'armée annotée | butin : camps militaires, archives des commissariats, labos | **un cercle** sur ta carte (≈ 150 cases de rayon), pas la croix exacte | les cartes de cachettes du jeu (`StashDescriptions`) ⏳ B |
| Balise radio | une fréquence amateur, comme « Unknown Frequency » (107.6) du jeu | un bip qui s'accélère quand on s'approche : c'est le jeu du « chaud ou froid » | radios et talkies-walkies du jeu ⏳ B |
| Ce qu'on voit sur place | à moins d'un écran | sillon de terre brûlée, arbres couchés, squelettes, lueur verte, projecteurs | tuiles du jeu |

Une contrainte du jeu : la caméra est proche. On ne voit pas une colonne de fumée à 2 km. Pour trouver
l'épave, il faut passer par la **carte**, la **radio** et les **traces au sol**. Il faut aussi doser les indices
généreusement : une épave que personne ne trouve n'existe pas. Tout le monde a la rumeur (écran de chargement et
flash d'info) ; la carte ou la balise la rendent précise.

### 2.2 Trouver

- La carte annotée réduit la recherche à un cercle.
- Dans ce cercle, on suit la **balise** (le bip s'accélère) ou **le sillon** : 30 à 60 cases de terre brûlée et
  d'arbres couchés, qui mènent à l'épave. Si tu tombes sur le sillon, suis-le.
- **Les squelettes** : la marque du mod (le rayon laisse des squelettes) devient un indice. Des squelettes au
  milieu des bois veulent dire que l'épave n'est pas loin : ce sont les zombies tués par sa dernière décharge.

### 2.3 Approcher : les dangers

| Danger | Détail | Comment s'y préparer | Réglage (option) |
|---|---|---|---|
| Zombies du cordon | 15 à 25 en tout, dispersés, certains dans les tentes : soldats (60 %), combinaisons jaunes (25 %), scientifiques et médecins (15 %). Tenues du jeu : `ArmyCamoGreen`, `ArmyServiceUniform`, `HazardSuit`, `MadScientist`, `Doctor` | comme un camp militaire du jeu : de jour, en silence, à plusieurs | peu / normal / beaucoup |
| Barbelés, sacs de sable | une seule entrée, ce qui rend la fuite difficile | repérer la sortie avant d'entrer ; garer la voiture plus loin | — |
| Projecteurs et groupe électrogène | s'il marche encore : de la lumière la nuit (on voit et on est vu), et un bruit qui attire les zombies alentour ⏳ B | l'éteindre ou venir de jour | — |
| Vapeurs dans la coque | sans masque à gaz avec filtre ni combinaison, la nausée monte ; dehors, elle redescend | le jeu a tout : masques, filtres qui s'usent, combinaison (`Hat_GasMask`, `GasmaskFilter`, `HazmatSuit`), et la « maladie des cadavres » fonctionne pareil | activée / désactivée |

Écarté :
- **les radiations** : le jeu n'en a pas, et c'est une punition invisible ;
- **un « gardien » ou un monstre** : thème saturé (mutants, boss), et il casse le ton du jeu ;
- **une tourelle qui tire sur le joueur** : frustrant.

Idée de réserve, **« la sentinelle »** : un appareil sur la coque qui désintègre les zombies (jamais le joueur)
à moins de 6 cases, la nuit. Il explique l'anneau de squelettes, et un joueur malin peut y attirer une horde.
C'est un outil, pas un ennemi.

### 2.4 Entrer et fouiller

- La coque a une seule brèche. L'intérieur est petit : un poste de pilotage, une console, et le pistolet
  d'origine **branché sur la console**.
- « Détacher le pistolet » est une action de quelques secondes, avec un tournevis (comme les recettes du mod).
- À côté, les caisses de l'armée (cellules, papiers) se fouillent comme n'importe quel meuble.

### 2.5 Repartir : le réveil (le temps fort)

En détachant le pistolet, on réveille la balise :
- une décharge verte part de l'épave ;
- les zombies à moins de 3 cases tombent en squelettes : c'est l'effet du mod, réutilisé ;
- un grand bruit attire les zombies des environs, ≈ 100 à 150 cases, réglable ⏳ B.

Il faut partir tout de suite, par le chemin qu'on a préparé. C'est le moment « on prend l'idole et le temple
s'écroule ». Le joueur choisit quand il le déclenche.

### 2.6 Après

- L'épave reste. C'est un repère : la nuit, une faible lueur verte en sort, car le cœur est toujours dedans.
- Les papiers trouvés racontent l'histoire ⏳ A.
- Faire de l'épave une base est déconseillé : elle n'a ni murs ni sol du jeu ⏳ B.

## 3. Les récompenses

| Récompense | Ce que c'est | Équilibrage | Avis |
|---|---|---|---|
| **Pistolet d'origine** | l'arme du pilote, avec son propre aspect (§ 7.5) | **pas plus fort, différent** (tableau ci-dessous) ; unique | ✅ la vedette |
| Papiers de l'épave | dossier de l'armée, journal du sergent, coupure de journal ⏳ A ; des « Notes techniques » apprennent la recette « Assembler un pistolet à rayons », comme la revue | utile à qui n'a pas trouvé la revue | ✅ |
| Cellules, boîte | dans les caisses de l'armée du cordon | butin ordinaire : elles ne sont pas rares | ✅ |
| Fragments de coque | morceaux légers ramassés autour de l'épave : souvenirs, et une réparation complète d'un pistolet à rayons (au lieu de 3 pièces électroniques) | petit bonus | ✅ (facultatif) |
| Cœur de l'épave | reste dans l'épave (lueur, balise) | un cœur à emporter deviendrait vite une source d'énergie gratuite, et casserait l'équilibre de l'électricité du jeu | ❌ comme objet à emporter ; ✅ comme pièce du concept 3 |
| Armure, combinaison | — | hors sujet ; une tenue argentée rappelle trop d'œuvres connues | ❌ |
| Nouvelle recette (cellule améliorée…) | — | rien à améliorer : les cellules sont déjà faciles | ❌ |

**Le pistolet d'origine comparé au pistolet actuel** (proposition) :

| | Pistolet à rayons (actuel) | Pistolet d'origine |
|---|---|---|
| Un tir qui porte | tue (option) | tue (même règle, même option) |
| Précision, portée, bruit | 90, 16, 50 cases | identiques |
| Munitions | 8 cellules, chargées une par une | **pas de cellules** : 6 charges internes, qui reviennent seules (+1 par heure de jeu, soit ≈ 3 min 45 réelles avec la journée par défaut) ⏳ B |
| Usure | 1 chance sur 80 par tir | ne s'use pas |
| Fabrication | oui | non |
| Combien | butin et fabrication | un par joueur en multijoueur, un par monde en solo (option) |

En combat, le pistolet actuel reste meilleur : 8 coups, et on recharge avec des cellules. Pour une longue
expédition sans matériel, c'est le pistolet d'origine. C'est un **autre** pistolet, pas un meilleur.

## 4. Solo et multijoueur

- **Combien d'épaves** : une par monde (option de 0 à 3 ; 0 = pas d'épave).
- **Qui a le pistolet d'origine** : **chaque joueur, une fois** (le serveur tient la liste par compte ; options
  « par personnage » ou « un seul pour tout le serveur »). Chaque joueur qui le détache déclenche son propre
  réveil.
- **Le reste** (cellules, papiers, fragments) : premier arrivé, premier servi, comme tout meuble du jeu.
- **Le serveur décide** de tout ce qui compte : où est l'épave, les zombies, les objets donnés, le bruit du
  réveil, le feu. **Chaque joueur dessine** chez lui le modèle 3D, les lumières, la fumée, la lueur dans le ciel
  et le bip de la radio (règles de `pz-mod-docs/references/multijoueur.md`).
- **Un joueur qui arrive tard** trouve une épave déjà visitée, mais il a toujours droit à son pistolet, et les
  indices restent dans le butin.
- **En JcJ**, le pistolet d'origine se vole sur un cadavre, comme tout objet.

## 5. Que devient le butin actuel (magasins de BD, camps, labos) ?

1. **Ne rien changer (recommandé)**. Les pistolets actuels sont des **copies terrestres** ⏳ A (par exemple un
   programme de l'armée après le crash). Les sauvegardes restent valides, et l'épave ajoute sans rien retirer.
2. **Un jouet dans les magasins de BD**. Le pistolet des magasins de BD deviendrait un *jouet* de collection :
   plus fréquent, il ne tire pas, et il remplace le pistolet du jeu dans la recette d'assemblage.
   - Pour : c'est cohérent (une boutique de BD vend des jouets), et la recette devient plus « dans le thème ».
   - Contre : ça change le jeu de ceux qui ont déjà le mod. À garder pour une version majeure, si l'histoire
     d'A va dans ce sens.
3. **Pour un serveur « tout par l'épave »** : l'option existante « Multiplicateur de butin » à 0 retire le
   pistolet du butin. Mais elle retire aussi les cellules, la boîte et la revue. Il resterait la fabrication
   (recette apprise à Électricité 8 ou par les Notes techniques) et l'épave.

## 6. Trois concepts

### Concept 1 — « L'épave du cordon » (cachée, déjà là)

**En une phrase** : quelques jours avant l'épidémie, quelque chose est tombé dans les bois. L'armée a bouclé le
secteur, tendu une bâche, monté des tentes. Puis l'épidémie est arrivée, et le cordon est resté avec ses
soldats et ses scientifiques, devenus zombies.

**Étapes**
1. La rumeur (écran de chargement, flash d'info des premiers jours).
2. La coupure de journal ou la carte de l'armée, trouvées dans le butin, mettent un cercle sur la carte.
3. On suit la balise radio ou le sillon jusqu'à l'épave.
4. Le cordon : zombies, barbelés.
5. La brèche (il faut un masque à gaz), puis on détache le pistolet.
6. Le réveil, et la fuite.

**Le lieu** : il est tiré au sort à la création du monde parmi 5 à 8 clairières choisies à la main. Elles sont en
forêt, on y arrive en voiture par un chemin, et elles sont loin des villes de départ ⏳ B. Ainsi, chaque partie a
son épave, mais toujours à un endroit soigné.

| | |
|---|---|
| Récompenses | pistolet d'origine (un par joueur), papiers, caisses de cellules, fragments |
| Danger | moyen, comme un camp militaire du jeu ; pas de horde, sauf au réveil |
| Ce que ça apporte | un vrai lieu à explorer ; un but pour les semaines 1 à 4 ; une histoire racontée par le décor, comme les histoires aléatoires du jeu (`RZS…`, `RDS…`) ; aucun problème d'horaire en multijoueur |
| Risques | une épave jamais trouvée (indices à doser) ; de longs trajets ; poser un décor complet à un endroit précis (collisions, meubles) ⏳ B ; un mod ajouté en cours de partie, sur une zone déjà visitée ⏳ B |
| Travail | **moyen** : 1 modèle 3D, un décor en tuiles du jeu, 4 à 6 objets, des textes |

### Concept 2 — « Le crash en direct »

**En une phrase** : une nuit, entre le jour 7 et le jour 30 (option), une lueur verte traverse le ciel au-dessus
de tous les joueurs, puis un grondement : quelque chose vient de tomber, à quelques centaines de cases.

**Étapes**
1. **La chute** :
   - une traînée verte est dessinée sur l'écran, dans la direction de l'impact ;
   - un éclair, un grondement ;
   - un texte au-dessus du personnage : « Une lueur verte, vers le nord-est… » ;
   - un grand cercle apparaît sur la carte (≈ 300 cases).
2. **L'impact** :
   - un feu de forêt autour, avec les règles de feu du jeu (option) ;
   - une **coque brûlante**, qu'on ne peut pas fouiller avant qu'elle refroidisse (≈ 6 h de jeu, soit 22 min
     réelles). Elle cliquette en refroidissant, et sa lueur passe de l'orange au vert ;
   - un grand bruit, puis une pulsation toutes les heures, qui attire les zombies du coin.
3. **Le choix** :
   - y aller tout de suite : peu de zombies, mais il faut tenir jusqu'au refroidissement, près du feu ;
   - ou attendre : le feu est éteint et la coque froide, mais les zombies se sont rassemblés autour.
4. La fouille, le réveil et la fuite, comme dans le concept 1.

| | |
|---|---|
| Récompenses | les mêmes, plus des fragments semés le long du sillon |
| Danger | élevé, mais c'est le joueur qui choisit son moment |
| Ce que ça apporte | un **moment partagé** : en multijoueur, tout le monde voit la lueur en même temps, et c'est une course ou une expédition commune. Une épave à un endroit différent à chaque partie. De la tension. |
| Risques | thème saturé (« ça tombe du ciel ») ; poser l'épave n'importe où (sol plat, pas d'eau ni de bâtiment, cases pas encore chargées) ⏳ B ; le feu peut tout brûler ; en solo, un joueur à l'autre bout de la carte sera frustré (d'où le cercle et la balise qui restent) ; difficile à tester sans commande de débogage |
| Travail | **grand** |

### Concept 3 — « Les morceaux de l'astronef » (la chasse aux pièces)

**En une phrase** : la soucoupe s'est brisée. La coque est dans les bois, mais vide : l'armée et d'autres ont
emporté ce qui comptait. Trois pièces, dans trois lieux, et trois papiers qui y mènent.

**Les pièces** (proposition, ⏳ A pour les raisons) :

| Pièce | Où | Danger |
|---|---|---|
| L'émetteur (cristal vert dans un anneau) | un laboratoire déjà dans le butin du mod (université de Louisville, ou celui du complexe secret) | scientifiques, portes fermées |
| La bobine (tube de verre et cuivre) | la grange d'un fermier qui l'a ramassée (sa lettre est le papier qui y mène) | zombies de ferme, isolement |
| Le cœur | les réserves du complexe souterrain secret | soldats, sous-sols |

**Étapes**
1. Trouver la coque. Elle est vide, mais un papier oriente vers les trois pièces.
2. Faire les trois expéditions, dans l'ordre qu'on veut.
3. Revenir à la coque et remonter le pistolet d'origine (Électricité 6 ?).
4. Le réveil.

Fin facultative, **« le dernier signal »** : une fois les pièces remontées, la console envoie un signal. La nuit
suivante, une lumière répond dans le ciel, et la radio grésille. Personne ne débarque : c'est une fin sans
combat.

| | |
|---|---|
| Récompenses | le pistolet d'origine ; en multijoueur, chaque joueur reçoit sa propre pièce en fouillant un lieu (le serveur tient la liste), ou le groupe partage un jeu de pièces |
| Danger | réparti sur trois lieux qui existent déjà |
| Ce que ça apporte | un but à long terme ; il fait visiter les lieux déjà liés au mod (labos, complexe secret) ; idéal en coopération (on se répartit les pièces) ; peu de décor à poser, car les pièces sont dans des bâtiments du jeu |
| Risques | un effet « course aux objets » si les papiers ne racontent rien ; beaucoup de textes ; une pièce rangée dans un meuble déjà ouvert si le mod est ajouté en cours de partie (mieux vaut la donner par une action, « Fouiller l'établi ») ⏳ B ; long à tester |
| Travail | **moyen à grand** |

### Comparaison

| | 1. Épave du cordon | 2. Crash en direct | 3. Morceaux de l'astronef |
|---|---|---|---|
| Moment de la partie | semaines 1 à 4 | une nuit, entre les jours 7 et 30 | semaines 2 à 8 |
| Sensation | exploration, infiltration | course, siège | enquête, voyage |
| Multijoueur | simple (rien ne dépend de l'heure) | moment partagé, mais les joueurs absents le ratent | coopération |
| Originalité sur le Workshop | bonne (un lieu et une histoire) | faible (« ça tombe du ciel ») | bonne |
| Travail | moyen | grand | moyen à grand |
| Risque principal | épave jamais trouvée | placement n'importe où, et le feu | course aux objets |

## 7. Le visuel

### 7.1 Règles de style

- **Les tons du jeu.** Le jeu éclaire un objet 3D posé avec 0,4 fois la lumière de sa case, plus 0,375 fois
  cette lumière venue d'en haut, sans reflet (vérifié pour les modèles d'un autre mod du même auteur). Un chrome
  brillant y devient gris plat. Il faut donc peindre les reflets dans la texture, comme pour ces modèles :
  alu terne, suie vers le sol, poussière, rivets oxydés.
- **La nuit**, la texture devient noire. Les hublots et la fente du dôme doivent être de **vraies lumières du
  jeu** (`IsoLightSource`, comme l'éclair vert du pistolet), qui éclairent aussi le sol et la bâche en vert.
- **Une seule couleur vive : le vert du rayon.** Tout ce qui vient de l'épave a ce vert (lueur, cristal),
  et rien d'autre. Le rouge reste la couleur des copies humaines (le pistolet actuel).
- Pas de visiteur montré, pas de cerveau sous un casque de verre, pas de logo (voir « Droits » en haut).

### 7.2 Trois pistes pour l'épave

![Trois croquis isométriques : 1 soucoupe plantée au bout de son sillon brûlé ; 2 soucoupe éventrée, une part arrachée posée à côté ; 3 soucoupe sous une bâche kaki, dans un carré de sacs de sable avec tentes, projecteurs et zombies](images/croquis_epave_3_pistes.png)

*Croquis faits par `croquis_epave.py` (Python standard, petit moteur 3D maison, caméra isométrique du jeu, fin
d'après-midi). Ce n'est pas un rendu du jeu : des formes simples pour comparer les idées. La soucoupe fait
8 cases de large ; le petit personnage donne l'échelle.*

| | 1. « Plantée » | 2. « Éventrée » | 3. « Sous la bâche » |
|---|---|---|---|
| Ce qu'on voit | soucoupe argentée inclinée à ≈ 20°, un bord enfoncé dans un cratère ; dôme fendu qui luit en vert ; derrière, le sillon de terre brûlée, des arbres couchés et calcinés, des débris ; un anneau de squelettes | coque ouverte : une part de 80° arrachée, posée à l'envers plus loin ; on voit l'intérieur (siège du pilote, console qui luit, câbles) ; cratères, cendres, petits feux | la soucoupe presque couverte par une bâche kaki tendue sur cordes et piquets ; un pan relevé laisse voir le bord et le dôme ; tout autour, sacs de sable, barbelés, tentes, caisses, projecteurs, groupe électrogène, brancard |
| Ambiance | crash frais, nature, mystère | violence du choc, « on peut entrer » | l'armée a été là : l'histoire est racontée par le décor, très « Project Zomboid » |
| Pour quel concept | 2 (crash en direct) | 3 (morceaux de l'astronef) | 1 (épave du cordon) |
| Part de modèle 3D | grande (toute la soucoupe) | grande (deux morceaux, l'intérieur) | moyenne (soucoupe et bâche en un seul modèle) ; le reste en tuiles et objets du jeu |
| Avantage | silhouette iconique, lisible de loin | intérieur visible, fouille crédible | le moins cher, le plus dans le style du jeu ; la bâche cache les défauts d'un modèle simple |
| Inconvénient | l'intérieur ne se voit pas ; fouiller « dans » une coque fermée est moins crédible | modèle le plus complexe ; une soucoupe cassée est moins iconique | la soucoupe se voit moins (d'où le pan relevé) |

### 7.3 Modèle 3D, tuile ou objet du jeu ?

| Élément | Comment | Pourquoi |
|---|---|---|
| Soucoupe (coque, dôme, hublots), bâche | **modèle 3D du mod** généré en Python (comme le pistolet), dessiné par `Render3DItem`, ou posé comme un gros objet ⏳ B | aucune tuile du jeu ne s'en approche |
| Lueurs vertes, projecteurs | lumières du jeu (`IsoLightSource`) | la nuit, seule une vraie lumière se voit |
| Fumée | fumée des feux du jeu, ou particules dessinées par le mod | — |
| Sol brûlé, sillon | tuiles du jeu (planche `floors_burnt_01`) | elles existent |
| Arbres couchés | arbres calcinés du jeu et bûches posées au sol | — |
| Cordon | tuiles et objets du jeu : tentes (`location_military_tent_01`), décor militaire (`location_military_generic_01`), barbelés et sacs de sable (objets `BarbedWire`, `Sandbag` ; tuiles exactes à trouver ⏳ B), caisses militaires (meubles), projecteurs, groupe électrogène (`Generator`) | le jeu a tout ce qu'il faut |
| Brancard et drap | `Mov_Gurney` du jeu ; drap : petit modèle 3D, ou un drap du jeu posé dessus | — |
| Fragments de coque | objets du mod posés au sol (petit modèle 3D), ramassables | — |
| Zombies, cadavres | tenues du jeu (§ 2.3) ; cadavres de soldats ; squelettes (l'état squelette que le mod utilise déjà ; le jeu pose aussi des squelettes dans son histoire `RDSSkeletonPsycho`) | — |

### 7.4 Le visiteur, avec goût

- **On ne le voit jamais.** Dans la tente médicale, une forme est couchée sous le drap d'un brancard, un peu trop
  longue. Clic droit « Soulever le drap » : seulement un texte, « Tu reposes le drap. Tu n'avais pas besoin de
  savoir. »
- Variante plus inquiétante : le brancard est **vide**, les sangles arrachées. Ça ouvre une suite ⏳ A.
- Deux clins d'œil au jeu :
  - près du cordon, le cadavre d'un survivant coiffé du **chapeau en papier alu** du jeu (`Hat_TinFoilHat` ; le
    jeu a déjà une histoire `RDSTinFoilHat`). Il avait raison ;
  - dans une tente, la **Grosse météorite** du jeu (`Base.LargeMeteorite`, 40 kg, une trouvaille « légendaire »
    de la fouille du sol) porte une étiquette « Pour la presse ». C'est la version officielle.

### 7.5 Le pistolet d'origine

![Planche : A le pistolet actuel rouge et chrome ; 1 un pistolet nacré en forme de goutte, fenêtre de verre verte, crosse fine et halo de cuivre ; 2 un pistolet en bronze patiné avec trois lampes de verre et un pavillon en cloche ; 3 un pistolet vert armée avec une sphère de verre sanglée devant. Sous chacun, son icône 32 × 32 agrandie](images/croquis_pistolet_origine.png)

*Croquis faits par `croquis_pistolet.py` : vue de côté, puis la même arme réduite à une icône 32 × 32 (bords nets,
contour sombre, comme les icônes du mod), agrandie 4 fois. En jeu, dans la main, on ne lit que la silhouette et
la couleur : l'icône le montre.*

| | Idée | Pour | Contre |
|---|---|---|---|
| **A** | le pistolet actuel : rouge, chrome, ailerons, anneaux | — | — |
| **1. Nacre et verre** (recommandé) | une seule pièce lisse en forme de goutte, couleur nacre ; une fenêtre de verre montre une bobine qui luit en vert ; une crosse fine, trop longue et trop inclinée, avec trois encoches ; une détente en anneau ; un halo de cuivre et un cristal vert à l'avant | silhouette tout autre (goutte, halo, crosse fine) ; à 32 px, blanc contre rouge, on ne les confond pas ; on sent qu'il n'a pas été fait pour une main humaine ; le vert seul fait le lien avec l'épave | la nacre est très claire : la texture devra être un peu salie pour ne pas « briller » dans les tons du jeu |
| **2. Bronze et lampes** | bronze patiné de vert-de-gris, trois lampes de radio en verre sur le dessus, pavillon en cloche, crosse en bakélite | très années 50, rappelle les radios (et la recette des cellules) | il a l'air fait par un humain (steampunk) : plutôt une « copie » qu'un original |
| **3. Prototype de l'armée** | carcasse de pistolet vert armée, pochoir blanc, chatterton, câble, et la sphère d'origine sanglée devant | raconte l'histoire de l'armée qui bricole avec l'épave | c'est une copie, pas l'original ; à 32 px, il ressemble à un pistolet ordinaire. Idée à garder pour un autre objet (ex. une variante des camps militaires), sans changer les sauvegardes |

Le modèle 3D serait fait comme l'actuel : `make_model.py`, dans le même repère que le pistolet M9 (mêmes points
d'attache pour la main), avec une nouvelle texture.

### 7.6 Icônes des nouveaux objets

Même style que les icônes du mod : 32 × 32, rendues depuis le modèle 3D quand l'objet en a un, sinon dessinées
pixel par pixel comme les papiers d'un autre mod du même auteur. Contour sombre, et le vert comme seul accent.

| Objet | Icône |
|---|---|
| Pistolet d'origine | rendu du modèle, penché comme l'icône actuelle (voir la planche) |
| Coupure de journal | papier jauni, une photo grise floue d'un disque dans le ciel, titre illisible |
| Carte de l'armée annotée | carte pliée du jeu, un cercle vert dessiné dessus |
| Dossier de l'armée, Notes techniques | chemise kraft, tampon rouge « CLASSÉ », un coin de schéma qui dépasse |
| Fragment de coque | plaque argentée tordue, deux rivets, un bord cassé qui luit vert |
| Concept 3 : émetteur, bobine, cœur | cristal vert dans un anneau de cuivre ; tube de verre et bobine de cuivre ; sphère verte dans une cage de cuivre |

### 7.7 Sons (en plus)

Tous synthétisés en Python, comme les autres sons du mod :
- l'impact (grondement grave), pour le concept 2 ;
- la coque qui **cliquette** en refroidissant ;
- la balise : une pulsation grave et un grésillement. **Pas de notes de musique** : c'est la leçon de la 0.2.6, où
  le son de recharge rappelait « les pièces de Mario » ;
- le bourdonnement près de la console ;
- la décharge du réveil.

## 8. Recommandation

1. **Concept 1, « L'épave du cordon »**, avec le visuel **piste 3** (bâche et cordon), où l'on voit dépasser la
   silhouette de la **piste 1** (soucoupe plantée, dôme fendu, lueur verte).
   - C'est le plus « Project Zomboid » : un lieu figé au moment où tout a basculé, raconté par le décor.
   - Le décor est surtout fait de tuiles et d'objets du jeu.
   - Rien ne dépend de l'heure en multijoueur, et le thème n'est pas saturé.
2. **Le pistolet d'origine « Nacre et verre »** (piste 1 de la planche), un autre pistolet plutôt qu'un
   meilleur : pas de cellules, 6 charges qui reviennent seules, ne s'use pas. **Un par joueur.**
3. **Le butin actuel ne change pas** : ce sont les copies.
4. **Le temps fort** : détacher le pistolet réveille la balise, et il faut fuir.
5. **Ordre de travail proposé** :
   1. l'épave, ses indices (écran de chargement, coupure, carte de l'armée) et la récompense ;
   2. la balise radio « chaud ou froid » ;
   3. plus tard, l'option « L'épave tombe pendant la partie » (concept 2), qui réutilise le même modèle et le
      même lieu ;
   4. le concept 3, en extension, si l'envie reste.

**À faire choisir à l'utilisateur** (règle « au moins 3 versions côte à côte dans un artefact ») :
- l'épave : les 3 pistes du croquis, refaites ensuite en vrai modèle 3D ;
- le pistolet d'origine : les pistes 1, 2 et 3 ;
- le visiteur : sous le drap, ou brancard vide.

## Sources lues

- Dépôts (lecture seule) :
  - `RetroRayGun/README.md`, `CHANGELOG.md` (0.2.8), `docs/images/rendu_pistolet.png`, `icone_pistolet.png` ;
  - README d'un autre mod du même auteur (rendu `Render3DItem`, lumière des objets 3D, objets de l'histoire, conseils
    d'écran de chargement) ;
  - le début des README de `PlasmaSaber` et de `KnoxParachute`.
- Fichiers du jeu installé (42.22.2), en lecture seule. Le jeu, Java et le décompilateur n'ont jamais été
  lancés : la liste des classes du jar a été lue avec le module `zipfile` de Python.

  | Fichier | Ce qu'on y a lu |
  |---|---|
  | `media/clothing/clothing.xml` | tenues `HazardSuit`, `ArmyCamoGreen`, `ArmyServiceUniform`, `MadScientist`, `Doctor` |
  | `media/scripts/generated/items/normal.txt` | `LargeMeteorite` : 40 kg, catégorie « Mémento » |
  | `media/lua/shared/Foraging/Categories/Junk.lua` | la météorite est une trouvaille « légendaire » de la fouille du sol |
  | scripts d'objets | `Hat_TinFoilHat`, `HazmatSuit`, `Hat_GasMask`, `GasmaskFilter`, `Sandbag`, `BarbedWire`, `Mov_Gurney`, `Generator` |
  | `media/lua/shared/defines.lua` | `CorpseSicknessFilterDrainMultiplier` : les filtres s'usent près des cadavres |
  | `media/radio/RadioData.xml` | chaînes « Unknown Frequency » 107.6, « Classified M1A1 », WBLN News, KnoxTalk Radio |
  | `media/lua/shared/StashDescriptions/` | les cartes de cachettes annotées |
  | `projectzomboid.jar`, `zombie/randomizedWorld/` | classes des histoires aléatoires (`RZSBurntWreck`, `RDSTinFoilHat`, `RDSSkeletonPsycho`…) |
  | `media/tile_definitions/*.tiles.txt` | planches de tuiles `floors_burnt_01`, `location_military_tent_01`, `location_military_generic_01`, `fencing_burnt_01`, `trash&junk_01` |

- Recherche d'idées du 28/11 : `idees/I1_jeu.md` (idée « Visiteurs nocturnes ») et `I2_communaute.md` (notes de travail, hors dépôt)
  (thèmes saturés du Workshop).
- Croquis : `croquis_epave.py` et `croquis_pistolet.py`, dans ce dossier (`python3 -I -B <script> <dossier>`).
  Aucune image de tiers.
