# Plan des versions 0.3 et 0.4 : le crash de la soucoupe

Demande du joueur (2026-11-29) : « ajouter du lore au pistolet laser, type Mars Attacks ; on pourrait faire un crash
d'OVNI et dedans on trouverait le pistolet ; fais un brainstorm avec plusieurs agents ». Trois recherches :
[01](recherche/01_histoire_crash.md) (quatre histoires, textes FR/EN, noms, ce qu'il faut éviter),
[02](recherche/02_faisabilite_site.md) (comment poser un site dans le monde en 42.22.2, multijoueur, trois
architectures), [03](recherche/03_jeu_et_visuel.md) (boucle de jeu, trois concepts, épave, pistolet d'origine,
[croquis](recherche/images/)). Page de choix privée ; **choix du joueur** (les recommandations) :

| Choix | Version retenue |
|---|---|
| Histoire | **B « Quarante ans de retard »** (les Endimanchés, juillet 1993, abattus par l'armée : « pluie de météores »), sur le fond de **A** (l'armée connaît le pistolet depuis 1957 : XM-58, objet 57-E ; les pistolets des magasins de BD sont des copies montées d'après la revue) — rapport 01 § 4 B, § 6 |
| Ampleur | **2** : d'abord l'**épave du cordon** (0.3), puis la **soucoupe 3D et le crash en direct** (0.4) — rapport 02 § 8-11, rapport 03 concept 1 puis 2 |
| Épave | **3 « Sous la bâche »** : soucoupe presque couverte d'une bâche kaki de l'armée, sacs de sable, tentes, projecteurs, brancard sous un drap (le visiteur n'est jamais montré) ; la soucoupe dépasse comme la piste 1 |
| Pistolet d'origine | **1 « Nacre et verre »** : goutte nacrée, fenêtre de verre verte, crosse fine trop longue, halo de cuivre |

Contraintes de toujours : univers **original** (Mars Attacks! et les autres œuvres listées au rapport 01 § 7 :
jamais leurs noms, personnages, dessins, répliques) ; solo et **multijoueur** (le serveur crée la scène et décide du
butin ; skill pz-mod-docs, `references/multijoueur.md`) ; Kahlua (pas de `next`, `ZombRand`) ; chaînes du code en
ASCII (un caractère non ASCII dans une chaîne Lua s'affiche « ? » en jeu ; les textes passent par les traductions) ;
jamais d'élément d'interface plein écran ; tout choix d'image (pistolet d'origine en 3D, icônes, soucoupe) passe par
une page de variantes montrée au joueur avant d'être intégré ; équilibrage : le pistolet est déjà très fort (un tir
tue, cellules faciles à recharger) : l'épave donne **un lieu, un danger, un trophée**, pas plus de puissance.

## 0.3.0 : l'épave du cordon, l'histoire, le pistolet d'origine

### Le site
- **Un seul site par monde**, choisi par le serveur au début du monde parmi **6 à 10 endroits** choisis à la main :
  clairières ou champs à l'écart (forêts de Knox County, loin des villes), cases dehors, sans bâtiment, accessibles à
  pied ; vérifiés dans les données de carte du jeu. Construit **une seule fois** (drapeau dans le ModData global),
  quand son morceau de carte se charge (`LoadGridsquare` / chargement du morceau, côté serveur ; en solo, même code).
  Option de partie pour le couper.
- **Scène** (objets et tuiles du jeu seulement en 0.3 ; rapport 02 § 1) : cordon de l'armée abandonné (barbelés, sacs
  de sable, barrières), 2 ou 3 tentes de l'armée, projecteurs éteints, caisses de l'armée (conteneurs), sol brûlé et
  sillon, débris de métal, arbres couchés si possible, brancard sous un drap ; la soucoupe elle-même représentée par
  une grande bâche kaki et des débris (la vraie soucoupe 3D vient en 0.4). Pas de vrai feu (risque d'incendie de
  forêt). Rien ne doit se recréer si le joueur casse ou prend les objets.
- **Danger** : zombies en tenue autour (soldats `ArmyCamoGreen`, combinaisons de protection `HazardSuit`,
  scientifiques), nombre réglable par option ; créés par le serveur à la construction.
- **Butin** : dans une caisse « pièce à conviction K-7 » : le **pistolet d'origine** ; quelques cellules ; 1 ou 2
  objets de l'histoire. Les autres caisses : matériel de l'armée ordinaire.

### Le pistolet d'origine (« pistolet de politesse », pièce à conviction K-7)
- Nouvel objet (nom FR/EN à prendre au rapport 01 § 5), **même dégâts et même règle « un tir tue »** que le pistolet
  actuel ; **pas de cellules** : **6 charges qui reviennent seules** (une toutes les 20 minutes de jeu, option) ; **ne
  s'use pas** (pas de perte d'état) ; son propre son de tir possible.
- **Un par joueur** en multijoueur (le serveur garde la liste par compte ; la caisse en donne un à chaque joueur qui
  l'ouvre la première fois, ou un objet qui apparaît pour lui) ; **un par monde** en solo.
- Les pistolets actuels (magasins de BD, laboratoires…) ne changent pas : ce sont les « copies » (histoire).
- Modèle 3D et icône : choisis par le joueur sur une page de variantes « Nacre et verre » : **V1 « Goutte »**, icône
  retouchée en aplats ; icônes des six papiers : **style C « le fil vert »** (outils : `docs/outils/visuels/`).

### Trouver le site (les indices)
- **Objets à lire** de l'histoire B + A (rapport 01 § 4 B et § 6 : programme télé de 1954, « Bonjour, je m'appelle »,
  journal d'un visiteur, rapport de l'armée du 8 juillet 1993, note du 8 juillet sur les XM-58…), 4 à 6, textes FR/EN,
  trouvés dans le butin (bureaux de l'armée, maisons, ciné-parc, librairies…) et sur le site.
- **Le rapport de l'armée** (« Secteur 7 ») : en le lisant, le joueur voit l'endroit du site marqué sur **sa carte du
  monde** (symbole et note sur la carte du jeu, si l'API des symboles le permet ; sinon une description précise par
  rapport à un lieu connu). En multijoueur, chacun pour lui.
- **Conseils de l'écran de chargement** (2 ou 3).

### Tests de la 0.3
Bancs hors jeu (le mod n'a aujourd'hui que `dev/test_effect.lua` : créer un banc du site) : choix du site parmi la
liste, construction une seule fois (rechargement, multijoueur : serveur seulement), objets et conteneurs posés,
zombies créés, pistolet d'origine (charges, recharge, pas d'usure, un par joueur / par monde), indices (textes FR/EN,
marque sur la carte), options. En jeu : tout (le joueur testera).

## 0.4.0 : la soucoupe en 3D et le crash en direct
- **Soucoupe 3D** sous la bâche (générée en Python comme les modèles d'un autre mod du même auteur ; dessin : véhicule épave ou
  objet 3D posé, à choisir après un test de rendu en jeu, rapport 02 § 3) ; **page de variantes** avant intégration.
- **Crash en direct** (option) : une nuit, éclair et tonnerre pour tous (`triggerThunderEvent`), grand bruit qui attire
  les zombies (`addSound`), fumée (`StartSmoke`), lueur verte locale, coque brûlante quelques heures.
- **Chaîne radio** (comme le système d'urgence du jeu) qui parle des « météores » et du secteur 7 ; une aide pour
  trouver la direction (balise « chaud / froid »).
- Plus tard peut-être : les morceaux de l'astronef (concept 3).
