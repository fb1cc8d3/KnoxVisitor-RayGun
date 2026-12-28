# Où trouver les objets de Knox Retro Ray Gun

Adresses, rues, chance par meuble, plans de quartier et coordonnées. Le résumé pour les joueurs est dans
« Où le trouver » du [README](../README.fr.md).

Chances par meuble calculées avec `loot_chance.py` (skill `pz-mod-docs`, hors dépôt), qui refait l'algorithme
`ItemPickerJava` du jeu 42.22.2, pour le préréglage Apocalypse et les options du mod par défaut ; recalculées le
2026-12-04 avec le fichier de butin de la 0.5.1. Un meuble ne reçoit qu'une liste de butin parmi celles de sa pièce,
d'où des chances faibles. La carte du jeu (touche M) n'affiche pas de coordonnées : cherchez la ville et la rue
(option « Noms de rues » de la carte).

## Sur la carte

![Carte du comté : camps militaires en rouge, laboratoires en bleu, magasins de BD en violet, prêteur sur gages en orange](images/carte_comte.png)

*Où chercher le pistolet à rayons : camps militaires (rouge), laboratoires (bleu ; le complexe secret, au sud-est
d'Echo Creek, a aussi des réserves militaires), magasins de BD (violet) et prêteur sur gages (orange). Le centre de
Louisville est serré : les plans de quartier sont plus bas.*

## Le pistolet, les cellules, la boîte et la revue

| Objet | Où chercher | Villes et rues | Chance |
|---|---|---|---|
| **Pistolet à rayons rétro** | Casiers militaires des réserves des camps militaires | Knox Boundary Camp (Dixie Highway, entre Louisville et Valley Station) ; camps au sud-est de Louisville et au nord de Valley Station ; camp au nord-ouest de Brandenburg (KY-60) ; petit camp à l'ouest d'Echo Creek ; complexe souterrain secret, en forêt au sud-est d'Echo Creek | ≈ 4,7 % par casier |
| | Casier à armes du bureau du prêteur sur gages | Louisville, Scholars Lane (le casier est bien là : vérifié dans les fichiers de carte en 0.3.0) | ≈ 4,7 % |
| | Bureaux et autres meubles des laboratoires | 13 bâtiments : Louisville (hôpital St. Peregrin, université sur Geoffrey R. Rogers St, Dancer St, 2nd St, W Liberty St) ; complexe souterrain secret (surface et sous-sol) ; Fallas Lake (Victoria St) ; Riverside (Idrone Lane) ; Rosewood (Frederick Lane) ; West Point (sous-sol du commissariat) ; près de l'aéroport de Louisville (Midfield Access Road) ; abattoir à l'est d'Irvington | ≈ 1,6 % par meuble |
| | Salle des scellés, archives, armurerie et réserve des commissariats | Muldraugh (Wilson St), West Point (Mulberry St), Riverside (W Main St), Louisville, Rosewood, Brandenburg (Boyd Road), Fallas Lake (Main St), Irvington (1st Ave) | ≈ 0,6 % par meuble |
| | Premier comptoir des magasins de BD | Muldraugh (Perrine St), West Point (6th St), Louisville (Fresno St, 7e étage d'une tour), au sud-ouest d'Irvington (West St) | ≈ 0,5 % |
| **Cellule d'énergie** | Caisses militaires posées dans un bureau | camps militaires (⏳ bureaux non recensés) | ≈ 7 % |
| | Tous les meubles de l'usine de radios (atelier, expédition, réserve) et des salles d'expédition de radios | usine : Louisville, Dixie Highway, près du St. Peregrin Hospital ; expédition : West Point, et près de l'aéroport de Louisville (Terminal Dr) | ≈ 4,7 % |
| | Bureaux et autres meubles des laboratoires | les 13 laboratoires du pistolet | ≈ 3,1 % |
| | Réserves des camps militaires | mêmes camps que le pistolet | ≈ 3 % |
| | Magasins d'électronique : petites boîtes, comptoirs | 13 magasins : Louisville (4, dont W Market St), Riverside (3, dont Johannes Jr St), Brandenburg, Ekron, Fallas Lake (Main St), Muldraugh, West Point (5th St), et un hors ville vers Valley Station | ≈ 2,4 % (petite boîte), ≈ 0,8 % (comptoir) |
| | Prêteurs sur gages : comptoir, étagères, bureau, réserve | Louisville (4), Rosewood (2), Brandenburg, Muldraugh | 0,25 à 1,2 % |
| **Boîte de cellules d'énergie** | À côté d'un pistolet à rayons trouvé | camp militaire ou prêteur : 1 fois sur 4 ; comptoir de BD ou laboratoire : ≈ 27 % | — |
| | Bureaux et autres meubles des laboratoires | les 13 laboratoires du pistolet | ≈ 0,8 % |
| | Réserves des camps militaires | mêmes camps que le pistolet | ≈ 0,2 % |
| **Récits palpitants du pistolet à rayons, vol. 1** | Présentoirs à magazines des magasins de BD | les 4 magasins de BD ci-dessus | ≈ 1,9 % (1er présentoir), 1,4 % (2e), 0,9 % (3e) |
| | Étagère de science-fiction des librairies : une par pièce de librairie, environ 1 étagère sur 11 | 20 librairies : Louisville (11, dont une au 7e étage de la tour du magasin de BD), Rosewood (2), Brandenburg, Fallas Lake, Muldraugh (Wilson St), Riverside, Valley Station, West Point (Main St), et une hors ville vers Valley Station | ≈ 4,7 % sur cette étagère, soit ≈ 0,4 % par étagère de librairie |
| | Bureaux et autres meubles des laboratoires | les 13 laboratoires du pistolet | ≈ 0,4 % |
| | Cartons et caisses de vieux magazines des maisons (salle de bain, chambre, grenier, garde-meuble…) | partout | 0,02 à 0,25 % |

Les deux chiffres de l'étagère de science-fiction ne se contredisent pas : le CHANGELOG de la 0.2.7 donne la chance
sur cette étagère (4,7 %), celui de la 0.4.4 la chance par étagère de librairie (0,4 %), puisque environ une
étagère sur 11 est celle de science-fiction.

Un pistolet trouvé dans un camp militaire ou chez le prêteur est vide. Au comptoir d'un magasin de BD ou dans un
laboratoire, il est parfois chargé, avec une boîte ou 1 à 4 cellules à côté. L'option « Multiplicateur de butin du
pistolet à rayons » multiplie les chances des listes de butin, pas celles de la boîte ou des cellules posées à côté
d'un pistolet, qui sont fixées par le jeu.

Depuis la 0.4.4, la revue n'est plus sur les présentoirs des supérettes et des stations-service (liste
`MagazineRackMixed` retirée) : une revue de 1954 n'a rien à faire à côté des magazines de juillet 1993.

## Plans de quartier

Cartes dessinées par `pz_map.py` (skill `pz-mod-docs`) à partir des fichiers de carte du jeu ; nord en haut, vue de
dessus. La carte du jeu (touche M) peut être en vue isométrique : bouton de perspective.

**Centre de Louisville** : magasin de BD et librairie (même tour, 7e étage), prêteur sur gages, deux laboratoires.

![Plan du centre de Louisville : magasin de BD, librairie, prêteur sur gages et deux laboratoires](images/carte_louisville_centre.png)

**Sud de Louisville** : laboratoire de l'hôpital St. Peregrin, usine de radios (cellules).

![Plan du sud de Louisville : laboratoire de l'hôpital et usine de radios, de part et d'autre de la Dixie Highway](images/carte_louisville_hopital.png)

**Knox Boundary Camp**, entre Louisville et Valley Station : cinq réserves militaires.

![Plan de Knox Boundary Camp : cinq réserves militaires le long de la Dixie Highway](images/carte_knox_boundary_camp.png)

**West Point** : magasin de BD, librairie, magasin d'électronique, commissariat (scellés) avec un laboratoire au
sous-sol.

![Plan de West Point : magasin de BD, librairie, magasin d'électronique, commissariat et laboratoire](images/carte_west_point.png)

**Muldraugh** : magasin de BD, librairie, commissariat.

![Plan de Muldraugh : magasin de BD, librairie et commissariat](images/carte_muldraugh.png)

**Complexe souterrain secret**, en forêt au sud-est d'Echo Creek : bâtiment de surface ; réserves militaires et
laboratoires au sous-sol (étages −13 à −17).

![Plan du complexe secret : un bâtiment isolé en forêt, au bout d'une route](images/carte_complexe_secret.png)

**Magasin de BD au sud-ouest d'Irvington**, West St, près de la KY-79.

![Plan du magasin de BD près d'Irvington, à l'angle de West St et de la KY-79](images/carte_irvington.png)

## Coordonnées

Pour le mode debug ou un administrateur : Teleport, `/teleportto x,y,z` (x, y, étage).

| Lieu | Ville | Coordonnées |
|---|---|---|
| Réserves militaires | Knox Boundary Camp | 12536,4240,0 · 12496,4318,0 · 12528,4238,0 · 12528,4348,2 · 12528,4206,2 · 12586,4242,0 |
| Réserves militaires | autres camps de Louisville et de Valley Station | 13436,4076,0 · 13618,4098,2 · 14542,4013,0 · 15588,3911,0 · 15628,3920,0 · 15650,3944,2 · 12720,3969,0 |
| Réserves militaires | Brandenburg | 1504,5524,0 · 1515,5532,0 · 1516,5622,2 |
| Réserves militaires | Echo Creek | 2618,10928,0 |
| Réserves militaires | complexe souterrain | 5529,12486,-13 · 5563,12448,-16 |
| Bureau du prêteur sur gages | Louisville | 12482,1384,0 |
| Salles des scellés | plusieurs villes | 11815,6812,1 · 6088,5258,-1 · 12464,1602,3 · 10633,10398,-1 · 10631,10418,0 |
| Magasins de BD | Muldraugh, West Point, Louisville, Irvington | 10757,10358,0 · 11786,6879,0 · 12723,1538,7 · 1764,14786,0 |
| Usine de radios | Louisville | 12552,3700,0 |
| Salles d'expédition de radios | West Point, aéroport de Louisville | 12021,7134,0 · 15595,2786,0 |
| Magasins d'électronique | Louisville, Riverside, Brandenburg, Ekron, Fallas Lake, Muldraugh, West Point | 13414,1478,0 · 6191,5359,0 · 2015,6392,0 · 442,9794,0 · 7293,8347,0 · 10617,9604,0 · 11862,6818,0 |
| Laboratoires | Louisville | 12401,3700,0 (hôpital) · 12380,2290,1 (université) · 13593,1706,3 · 12421,1755,0 · 12545,1637,0 |
| Laboratoires | ailleurs | 5547,12473,0 et 5569,12433,-17 (complexe secret) · 7148,8221,1 (Fallas Lake) · 6489,5452,2 (Riverside) · 8362,11614,0 (Rosewood) · 11801,6804,-1 (West Point) · 15397,3142,0 (aéroport) · 3802,14694,0 (Irvington) |
| Librairies | Louisville | 12738,1532,7 · 12814,1312,0 · 12536,1258,0 · 12374,1511,0 · 12562,1932,0 · 13184,1253,0 · 13349,1289,0 · 13526,1398,0 · 13241,1659,0 · 13221,2976,0 · 13382,3050,0 |
| Librairies | autres villes | 8083,11512,0 · 8127,11592,0 (Rosewood) · 2123,5782,0 (Brandenburg) · 7256,8436,0 (Fallas Lake) · 10609,10370,0 (Muldraugh) · 6430,5264,0 (Riverside) · 13606,5671,0 (Valley Station) · 11897,6881,0 (West Point) · 13926,5872,0 (hors ville) |

Les cartes de cette page (0.2.7) ont été dessinées par `pz_map.py` avec `--point x,y,z,libellé --by-label` et ces
coordonnées.

## Le pistolet de 1954

On ne trouve que le **Pistolet à rayons de 1954 (inachevé)** : on le finit soi-même (recette « Finir le pistolet à
rayons de 1954 »). C'est un souvenir (catégorie « Mémento »), comme le Jouet pistolet à capsules du jeu : il est
rangé là où l'on garde les vieilles choses et les jouets. Il est rare. Le pistolet fini, lui, ne se trouve jamais.

![Carte du comté : les huit prêteurs sur gages en rouge, les quatre magasins de BD en bleu](images/carte_pistolet1954.png)

*Les meilleurs endroits : les vitrines des prêteurs sur gages (rouge) et le comptoir des magasins de BD (bleu). À
Muldraugh, le prêteur et le magasin de BD sont dans la même rue (Perrine St). Greniers, chambres d'enfant, placards
et salons sont partout.*

| Où chercher | Villes et rues | Chance par meuble |
|---|---|---|
| **Vitrines des prêteurs sur gages** (objets anciens) | 8 prêteurs : Louisville (Waverly St, 2nd St, Load Haul St, Scholars Lane), Rosewood (Rosewood Road, Frederick Lane), Brandenburg (Main St), Muldraugh (Perrine St) | ≈ 1,2 % (1re vitrine), ≈ 0,2 % (2e) |
| Premier comptoir des magasins de BD | Muldraugh (Perrine St), West Point (6th St), Louisville (Fresno St, 7e étage d'une tour), au sud-ouest d'Irvington (West St) | ≈ 0,24 % |
| Meubles des chambres d'enfant (jouets) | partout : 1 485 chambres d'enfant sur la carte | ≈ 0,08 à 0,1 % |
| Casiers des placards et des salons (objets anciens ou jouets) | partout | ≈ 0,08 à 0,09 % |
| Étagères des prêteurs sur gages | les 8 prêteurs | ≈ 0,05 à 0,08 % |
| Cartons, caisses et meubles des greniers ; meubles des couloirs et des salons | 60 greniers (Louisville 24, autour d'Ekron 10, Muldraugh, West Point…) ; couloirs et salons partout | ≈ 0,04 à 0,05 % |
| Rangements des garages, garde-meubles | partout | ≈ 0,01 à 0,02 % |

Dans le préréglage Apocalypse, un souvenir est tiré avec le réglage de rareté 0,6. Un meuble ne tire qu'une liste
de sa pièce : quand il peut tirer les « objets anciens » ou les « jouets », sa chance additionne les deux. Le
« Multiplicateur de butin du pistolet à rayons » compte aussi pour le pistolet de 1954.

Pas de maisons d'accumulateurs : le jeu prévoit des pièces « hoarder » (`Distributions.lua`), mais aucune n'est sur
la carte en 42.22.2 (ni dans les `.lotheader`, ni dans les sous-sols `.pzby`, ni dans le code Java : vérifié avec
`pz_where.py` et une recherche dans les fichiers du jeu). La liste `JunkHoard` n'aurait été tirée que par des pièces
ordinaires (cuisines, salons) : elle n'est pas utilisée.

**Coordonnées des prêteurs sur gages et des magasins de BD** (mode debug ou administrateur) :

| # | Lieu | Ville | Rue | x, y, étage |
|---|---|---|---|---|
| 1 | Prêteur sur gages | Louisville | Waverly St | 13122, 2975, 0 |
| 2 | Prêteur sur gages | Louisville | 2nd St | 12373, 1469, 0 |
| 3 | Prêteur sur gages | Louisville | Load Haul St | 12323, 1330, 0 |
| 4 | Prêteur sur gages | Louisville | Scholars Lane | 12489, 1384, 0 |
| 5 | Prêteur sur gages | Rosewood | Rosewood Road | 8248, 11866, 0 |
| 6 | Prêteur sur gages | Rosewood | Frederick Lane | 8059, 11598, 0 |
| 7 | Prêteur sur gages | Brandenburg | Main St | 1996, 6379, 0 |
| 8 | Prêteur sur gages | Muldraugh | Perrine St | 10762, 10336, 0 |
| 9 | Magasin de BD | Muldraugh | Perrine St | 10757, 10358, 0 |
| 10 | Magasin de BD | West Point | 6th St | 11786, 6879, 0 |
| 11 | Magasin de BD | Louisville | Fresno St | 12723, 1538, 7 |
| 12 | Magasin de BD | hors ville, côté Irvington | West St | 1764, 14786, 0 |

Rues et carte : `pz_map.py` (fichiers de carte du jeu), carte dessinée avec `--overview --by-label --markdown` et ces
12 points. Un prêteur sur gages n'a pas forcément de vitrine : la chance de la vitrine ne vaut que là où il y en a
une (⏳ vitrines non recensées).

## Les ingrédients des recettes

Les recettes elles-mêmes sont dans « Le fabriquer » du [README](../README.fr.md).

| Ingrédient | Endroits typiques |
|---|---|
| Pile | armoires à outils des garages et des magasins de pièces auto ; laboratoires, salles de classe, greniers ; boîtes de piles des magasins d'électronique |
| Amplificateur | étagères des magasins d'électronique ; caisses d'outils d'ingénieur (greniers, placards, garages) ; en démontant un haut-parleur, une radio ou une télévision |
| Pièces électroniques | étagères électriques des garages, magasins d'électronique, salles de sciences des écoles ; en démontant n'importe quel appareil au tournevis |
| Ampoule | locaux d'entretien, réserves des stations-service ; en démontant une radio ou une télévision |
| Batterie de voiture | magasins de pièces auto ; sous le capot de n'importe quelle voiture, au tournevis |
| Pistolet M9, Pistolet M1911, Pistolet D-E, Revolver M36, Revolver M625, Magnum | armureries, casiers à armes des commissariats et des postes de sécurité, casiers militaires |
| Tournevis | Tournevis, Tournevis improvisé, Couteau suisse ou Outil multifonction |
| Fil électrique (pour le pistolet de 1954) | étagères électriques des garages ; prêteurs sur gages ; salles des générateurs ; matériel électronique de l'armée ; en démontant une Multiprise |
| Pistolet à rayons de 1954 (inachevé) | voir [Le pistolet de 1954](#le-pistolet-de-1954) plus haut |

Une batterie de voiture peut se recharger, une pile non : la batterie est la source de cellules la plus durable
(⏳ recharge non vérifiée pour ce mod).
