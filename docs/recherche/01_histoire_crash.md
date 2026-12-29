# A — Univers (« lore ») du Retro Ray Gun : le crash d'OVNI et le pistolet

Agent A, 29/11/2026. Jeu 42.22.2. Lecture seule : aucun dépôt modifié.
Abréviations : `media/` = `~/Library/Application Support/Steam/steamapps/common/ProjectZomboid/Project Zomboid.app/Contents/Java/media/` ;
« moyen n° X » = la ligne X du tableau « Comment un mod peut raconter une histoire » de
la recherche « univers et histoire » d'un autre mod du même auteur (hors dépôt), § 3 (2 = conseil de chargement, 3 = description d'objet,
4 = objet lisible, 5 = prospectus, 6 = VHS/CD, 8 = radio en Lua / AEBS, 9 = carte annotée + cachette, 10 = scène dans
le monde) ; ⏳ = pas vérifié.

## 0. En bref

- Le jeu prépare déjà le terrain : la télé WBLN parle, **dans la même émission**, de la zone d'interdiction aérienne
  et des **pluies de météores** « qu'on voit en ce moment » ; un auditeur de KnoxTalk demande « Vous avez vu les
  météores ? ». Il y a aussi les « Louisville Lights » de 1991, le ciné-parc Onyx (ouvert depuis 1952), la BD
  *Saucer Sorcery* et la revue *Flying Saucer Journal*. Voir § 2.
- Une règle commune à toutes les directions explique le « un tir, un mort » et les squelettes : **le rayon ne fait
  des merveilles que sur la chair morte**. Sur un vivant, il ne fait pas mieux qu'un pistolet. C'est exactement le
  mod : un tir tue un zombie, dégâts normaux contre un joueur. Et ça n'explique pas le virus.
- Quatre directions, chacune avec une réponse différente à « qui a écrit les pages centrales de la revue ? » :
  - **A — Opération MOULE À TARTE** : vraie soucoupe tombée en 1957, l'armée copie l'outil de bord et cache le secret
    sous des jouets et une revue pour enfants ; en juillet 1993, la soucoupe s'écrase une deuxième fois, sous
    l'hélicoptère qui l'évacuait.
  - **B — Quarante ans de retard** : en juillet 1993, des visiteurs qui ne nous connaissent que par nos émissions des
    années 50 arrivent habillés comme des Américains de 1955, avec une tarte et des « pistolets de politesse »
    construits d'après une émission pour enfants ; la zone d'interdiction aérienne les abat la nuit des « météores ».
  - **C — Gare au Rayon-Squelette !** : aucun extraterrestre ; un film de série B tourné près de Rosewood en 1956,
    dont l'accessoiriste fabriquait des pistolets qui marchaient vraiment ; la « soucoupe écrasée » est le décor,
    resté dans un ravin.
  - **D — Le Grillon** : depuis le mardi 9 février 1954, un objet en orbite, là-haut avant Spoutnik, émet un schéma
    chaque mardi ; un radioamateur l'a publié dans la revue ; le 6 juillet 1993, sa petite-fille a appelé au secours
    sur cette fréquence, et le Grillon est tombé deux jours plus tard.
- **Recommandation : B pour le crash**, posé sur **le socle de A** (l'armée sait depuis 1962 que le pistolet de la
  revue marche, et qu'il « ne sert que contre les morts ») ; le nom de l'auteur de la revue, « Docteur Mardi », reste
  une énigme qui pourra mener plus tard au Grillon (D). Voir § 6.

## 1. Ce que l'histoire doit expliquer (le mod tel qu'il est, v0.2.8)

| Fait du mod (README, traductions, scripts) | Question pour l'histoire |
|---|---|
| Pistolet dans les **casiers militaires** des camps et du **complexe souterrain secret** (au sud-est d'Echo Creek) ; vide | Pourquoi l'armée en a, rangés, sans munitions ? |
| Dans les **laboratoires** (13 bâtiments : hôpital St. Peregrin, université, complexe secret, aéroport, **abattoir à l'est d'Irvington**…), parfois chargé, avec des cellules | Qui l'a étudié ? Pourquoi un abattoir ? |
| Dans les **salles des scellés** des commissariats | Qui s'est fait confisquer un pistolet à rayons ? |
| Dans le **casier à armes du prêteur sur gages** de Louisville ; cellules chez les prêteurs | Qui l'a mis en gage ? |
| Au **premier comptoir des magasins de BD**, parfois chargé | Jouet ? Réplique ? Vrai ? |
| Cellules à l'**usine de radios** de Louisville et dans les **salles d'expédition de radios**, les magasins d'électronique, les camps, les labos | Qui fabrique ces cellules ? |
| Cellule = la moitié de la charge d'une **pile** + 2 pièces électroniques ; boîte de **16** | La munition est banale : ce n'est pas une technologie extraterrestre |
| Revue pulp des années 50 *Récits palpitants du pistolet à rayons, vol. 1* : « Ses pages centrales expliquent comment transformer un pistolet en pistolet à rayons » ; magasins de BD, étagère de science-fiction des librairies, labos | Pourquoi une revue pour enfants contient-elle un plan **qui marche** ? |
| Assemblage : un **vrai pistolet** du jeu + 10 pièces électroniques + 2 amplificateurs + 1 ampoule + 2 piles, Électricité 4 ; s'apprend seul à Électricité 8 ; « Recherche d'artisanat » sur un pistolet trouvé | Rien d'extraterrestre dans les pièces : le secret est **dans le dessin** |
| Un tir tue un zombie ; dégâts normaux contre un joueur ; le zombie devient **squelette** ; 10 % se **désintègrent** ; **éclair vert** ; ne s'enraye jamais ; deux fois moins bruyant ; s'use 2,5 fois plus vite | Que fait le rayon ? Pourquoi seulement sur les morts ? |
| Pistolet **rouge et chromé** ; couverture de la revue : un pistolet devant une **planète rouge** | Le look rétro des années 50 |

La réponse commune proposée : **le rayon défait la chair morte et laisse l'os** (« il ne reste que la charpente »).
Sur la chair vivante, c'est une brûlure profonde, pas mieux qu'une balle. Pas de pièce mobile (il ne s'enraye jamais),
mais deux amplificateurs qui chauffent (il s'use vite). Un « un tir, un mort » réservé aux zombies, sans magie et sans
rien dire de l'origine du virus.

## 2. Accroches du jeu (canon vérifié dans `media/`)

- **Les météores, juste avant la partie** (la partie commence le vendredi 9 juillet 1993) :
  - WBLN (télé, `media/radio/RadioData.xml`, émission du jour 1) : « The no-fly zone will remain in place for the
    foreseeable future. » puis, dans *Talk the Night* : « … our planned interview with astronomer Jake Snow… on the
    meteorite showers we've been seeing has been postponed. » (`Translate/EN/RadioData.json`).
  - KnoxTalk Radio (101.2, jour 3) : un auditeur : « Knox Event could be in anything. The air. The food. Did you see
    the meteors? ». C'est un complotiste : le jeu laisse planer le doute, il faut le laisser planer.
  - Donc : **zone d'interdiction aérienne + météores, dans la même émission**. Parfait pour un engin abattu que l'armée
    fait passer pour des météores (B), ou un objet qui tombe (A, D).
- **Les « Louisville Lights »** : VHS *Strangely True* S2.04 (présentateur Edward Stack, `Recorded_Media.json`) : en
  mars 1991, un engin noir en V, silencieux, plane une heure au-dessus du siège de Spiff's puis file vers l'Ohio ;
  l'État parle de fusées éclairantes. Livre du jeu : *Louisville Lights: Aliens, or Mass Hysteria?* d'Edward Stack
  (`IG_UI.json`). À citer de loin (« certains y voient un lien »), sans expliquer.
- **Le ciné-parc Onyx** (prospectus, `Print_Text.json`) : « Operating continuously since **1952** », Fiddler's Trail,
  Rosewood ; zone du prospectus x 8360–8479, y 12160–12299 (`PrintMediaDefinitions.lua`). Idéal pour la série B (C).
- **Objets du jeu sur le thème** : BD *Saucer Sorcery*, *Atom Lizard Awakes!*, *Kentucky Mutants!*, revue *Flying
  Saucer Journal*, jeu de rôle *Planet Masters – Aliens Reference*, livres *UFOs: A Psychic Connection*, *Do Aliens
  Control Us?* (`IG_UI.json`). Le Kentucky de PZ adore déjà les soucoupes : notre revue s'y glisse naturellement.
- **VHS maison « conspiracy crap??? »** : un « laboratoire secret » dans la forêt à l'ouest de Rosewood, « essais
  militaires mystérieux » autour de Muldraugh, bétail mort. C'est le mystère du jeu : on peut s'en servir comme
  décor, jamais l'expliquer.
- **Bunker de March Ridge** (prospectus) : construit en 1960, 4 étages, fermé en 1991. **Knox Knews du 4 juillet** :
  un camion militaire de « déchets dangereux » secrets se renverse près de March Ridge. **Coupures de téléphone** dès
  le 2 juillet. Ces trois-là touchent au mystère du virus : **ne pas les relier au pistolet**.
- **AEBS** (`DynamicRadio.json`) : « Air Activity detected. », « … %1 activity in sector %2 … », « … escaped…
  moving to … », « … Operation Artemis … ». On peut ajouter nos lignes au même style, sans expliquer Artemis.
- **Dates** (vérifiées) : 4 octobre 1957, Spoutnik, vendredi ; 9 février 1954 et 6 juillet 1993 sont des **mardis** ;
  le Knox Knews du 6 juillet 1993 annonce la « maladie mystérieuse » (morsures, on parle de rage).

## 3. Quatre directions

### A — « Opération MOULE À TARTE » (EN *Operation PIE TIN*) : le secret de l'armée

*En une phrase : le dimanche 6 octobre 1957, deux jours après Spoutnik, un petit disque tombe dans la forêt au sud-est
d'Echo Creek ; l'armée le cache, copie l'outil trouvé à bord et noie le secret sous des jouets et une revue pour
enfants ; en juillet 1993, en l'évacuant sous un hélicoptère, elle le laisse tomber une deuxième fois.*

**Ce qui s'est passé**
- 6 octobre 1957 : tout le Kentucky regarde le ciel à cause de Spoutnik. Des chasseurs voient une lueur verte tomber.
  Officiellement : un météore. Le génie de Fort Knox ramasse un disque de 4 m, « comme deux moules à tarte collés »
  (le mot d'un sergent devient le nom de code). À bord : un outil à poignée, et un occupant mort, **le Passager**.
- 1958 : l'outil ne tire pas de balle : un rayon vert. L'atelier K en fait des copies sur des M1911A1, le pistolet de
  l'armée de l'époque (d'où la recette : un vrai pistolet + de l'électronique) : le **projecteur XM-58**.
- 1959 : le « bureau des rumeurs » applique la doctrine du moule à tarte : un vrai secret est plus en sûreté sous une
  montagne de faux. L'armée finance des jouets et une revue pulp de Louisville, *Récits palpitants du pistolet à
  rayons*. Un dessinateur du programme y met **le vrai plan** en pages centrales. « Aucun enfant n'aura un pistolet,
  dix pièces électroniques et deux amplificateurs. »
- Cellules : contrat 58-K avec l'usine de radios de Louisville, sous le nom de « pile pour prothèse auditive ».
  Personne n'a jamais annulé la commande : l'usine en fabrique encore en 1993.
- 3 mai 1962, rapport d'essai n° 14 : sur un vivant, une brûlure, pas mieux qu'un pistolet de service ; sur une
  carcasse (abattoir d'Irvington, d'où le labo de l'abattoir), la chair se défait, l'os reste. « Personne ne fait la
  guerre aux morts » : programme classé en 1963. Les XM-58 dorment dans les réserves des camps, le complexe souterrain,
  les labos sous contrat (université, hôpital).
- Les fuites : un déserteur arrêté en 1971 (salle des scellés) ; une veuve qui met en gage « le jouet de l'armée » de
  son mari (prêteur sur gages) ; une vente de surplus en 1979, lot « 12 jouets en métal », rachetée par des
  marchands de BD.
- 8 juillet 1993 : un officier se souvient du rapport n° 14. Note : « ressortez les XM-58 ». On les sort des réserves
  (ils sont dans les casiers, mais vides : pas de cellules en stock). Le même soir, un hélicoptère emporte le disque
  sous élingue vers une destination « à ne pas écrire » ; il s'écrase dans un champ. La radio dit : un météore.

**Les visiteurs** : un seul, le Passager, mort depuis 1957. L'annexe qui le décrit a été retirée du dossier. En 1993,
son conteneur, dans l'épave de l'hélicoptère, est ouvert. Et vide. On n'explique jamais.

**D'où viennent les pistolets** : casiers militaires et complexe = les XM-58 ressortis le 8 juillet ; labos = copies
sous contrat depuis 1958 ; scellés, prêteur = fuites ; **magasins de BD = de vrais XM-58** vendus comme jouets aux
surplus de 1979 (le marchand le croit jouet, ou le garde chargé « au cas où ») ; revue = le vrai plan, publié exprès.

**Lien avec les zombies** : aucun lien de cause. Le rayon a été classé en 1962 parce qu'il « ne servait que contre
les morts » ; en juillet 1993, c'est la seule chose dont l'armée a besoin. Trop tard, trop peu.

**Ton** : guerre froide, paranoïa, documents tamponnés, ironie administrative (la commande jamais annulée).

**Au crash** (un champ, de nuit, comme un événement d'hélicoptère du jeu) : un hélicoptère brûlé ; à côté, un disque
cabossé sur la tranche, une bâche à moitié brûlée, les câbles de l'élingue ; trois caisses olive « MOULE À TARTE — NE
PAS OUVRIR » ; des zombies en uniforme (l'escorte) ; un conteneur d'acier ouvert, étiqueté « P » ; dans le disque,
l'**Original** (n° 000) et une boîte de cellules ; un manifeste sur une planchette.

**Objets et indices**
1. **Fiche d'inventaire de 1957** (moyen n° 4 ; labos du complexe, caisses militaires)
   - FR : « FICHE D'INVENTAIRE — OBJET 57-E — SECRET / Trouvé le 6 octobre 1957, forêt au sud-est d'Echo Creek. /
     Disque de 4 m en deux pièces soudées (« deux moules à tarte », sergent Haskins). / À bord : 1 outil à poignée
     (voir XM-58) ; 1 passager (voir annexe P). / Annexe P retirée du dossier le 14/10/57. »
   - EN : "INVENTORY SHEET — OBJECT 57-E — SECRET / Recovered October 6, 1957, woods southeast of Echo Creek. /
     13-ft disc, two welded halves ('two pie tins,' Sgt. Haskins). / On board: 1 handled implement (see XM-58);
     1 passenger (see Annex P). / Annex P removed from file 10/14/57."
2. **Rapport d'essai n° 14, 1962** (moyen n° 4 ; labos, dont celui de l'abattoir)
   - FR : « RAPPORT D'ESSAI N° 14 — XM-58 — 3 mai 1962 / Cible vivante (porc endormi) : brûlure profonde. Pas mieux
     qu'un pistolet de service. / Carcasse (abattoir d'Irvington) : la chair se défait en deux secondes. L'os reste,
     propre. / Usage militaire : aucun. Personne ne fait la guerre aux morts. / Recommandation : classer. »
   - EN : "TEST REPORT No. 14 — XM-58 — May 3, 1962 / Live target (sedated hog): deep burn. No better than a service
     pistol. / Carcass (Irvington slaughterhouse): flesh comes apart in two seconds. Bone remains, clean. / Military
     use: none. Nobody fights a war against the dead. / Recommendation: shelve."
3. **Note de service du 8 juillet 1993** (moyen n° 4 ; bureaux des camps militaires)
   - FR : « NOTE — 8 juillet 1993 — DIFFUSION RESTREINTE / Ressortir des réserves tous les XM-58 (voir rapport 14,
     1962). / Ils ne servent qu'à une chose. C'est la chose dont on a besoin. / Pas de cellules en stock : relancer
     l'usine de radios de Louisville, contrat 58-K. / Le 57-E part ce soir par hélicoptère. Destination : ne pas
     l'écrire. »
   - EN : "MEMO — July 8, 1993 — RESTRICTED / Pull every XM-58 out of storage (see Report 14, 1962). / They're good
     for one thing only. It's the thing we need. / No cells in stock: chase the Louisville radio factory, contract
     58-K. / 57-E leaves tonight by helicopter. Destination: do not write it down."
4. **Bon de fabrication de l'usine de radios** (moyen n° 4 ; usine de radios, salles d'expédition)
   - FR : « OHIO VALLEY RADIO & ÉLECTRIQUE — BON DE FABRICATION / Article : pile BA-58/K « pour prothèse auditive »,
     boîtes de 16. Quantité : 2 caisses. / Client : Département de l'Armée. Commande permanente depuis le 2 juin
     1958. / Note du contremaître : 35 ans qu'on les fait. Personne n'a jamais vu la prothèse. »
   - EN : "OHIO VALLEY RADIO & ELECTRIC — WORK ORDER / Item: BA-58/K cell, 'hearing aid,' boxes of 16. Quantity:
     2 cases. / Customer: Department of the Army. Standing order since June 2, 1958. / Foreman's note: 35 years we've
     made these. Nobody's ever seen the hearing aid."
   - ⏳ Vérifier si l'usine de radios du jeu porte déjà un nom sur ses enseignes avant de garder ce nom inventé.
5. **Reçu du prêteur sur gages, 1984** (moyen n° 4 ; prêteurs sur gages)
   - FR : « PRÊTEUR SUR GAGES — REÇU N° 4471 — 12 mars 1984 / Objet : pistolet-jouet en métal, rouge et chromé, « de
     l'armée » selon la cliente. / Prêté : 15 $. / La cliente dit que son mari ne laissait personne y toucher. / Ne
     marche pas (pas de piles). »
   - EN : "PAWN TICKET No. 4471 — March 12, 1984 / Item: metal toy pistol, red and chrome, 'from the Army' per
     customer. / Loaned: $15. / Customer says her husband never let anybody touch it. / Does not work (no
     batteries)."
6. **Manifeste du vol** (moyen n° 4 ; au crash, sur une planchette)
   - FR : « MANIFESTE — vol du 8/7/93, 23 h 40 / Sous élingue : 57-E (bâché). / En soute : 1 caisse XM-58 (12),
     1 caisse BA-58/K, 1 conteneur P (scellé, NE PAS RÉCHAUFFER). / Escorte : 4 hommes. / Si vous lisez ceci et que
     le conteneur P est ouvert, ne cherchez pas. Partez. »
   - EN : "MANIFEST — flight of 7/8/93, 11:40 p.m. / Sling load: 57-E (tarped). / Cabin: 1 crate XM-58 (12), 1 crate
     BA-58/K, 1 container P (sealed, DO NOT WARM). / Escort: 4 men. / If you're reading this and container P is open,
     don't go looking. Leave."

**Points forts** : explique tout le butin actuel, lieu par lieu ; le rapport n° 14 est la meilleure réplique noire du
lot ; la double chute est drôle. **Points faibles** : très proche du mystère militaire du jeu (complexe secret, labo
de Rosewood) ; c'est l'histoire « Roswell » la plus attendue ; peu de kitsch à l'écran (le disque de 1957 est sobre) ;
le conteneur vide pousse à croire que le Passager a un rapport avec l'épidémie, à doser.

### B — « Quarante ans de retard » (EN *Forty Years Late*) : les Endimanchés

*En une phrase : dans la nuit du 7 au 8 juillet 1993, une soucoupe tout droit sortie d'une affiche de cinéma de 1955
est abattue au-dessus de la zone d'exclusion ; à bord, de petits visiteurs habillés comme des Américains des années 50,
qui ne nous connaissaient que par nos vieilles émissions, et dont les pistolets venaient d'une émission pour enfants.*

**Ce qui s'est passé**
- Années 50 : nos émissions de télé partent dans l'espace. Quelqu'un, loin, les regarde : feuilletons familiaux,
  publicités, westerns, films de soucoupes, émissions pour enfants. Conclusion : les Terriens sont polis, portent un
  chapeau, tondent leur pelouse, apportent une tarte aux nouveaux voisins, et dans l'espace **tout le monde a un
  pistolet à rayons**. Ne pas en porter serait impoli.
- Dimanche 14 mars 1954 : *Le Club de l'Espace de l'Oncle Fusée*, sur la chaîne 9 de Louisville, montre page par page
  les pages centrales de *Récits palpitants du pistolet à rayons, vol. 1* : « Construis ton pistolet à rayons ».
  Signé « Docteur Mardi », jamais retrouvé. Sur Terre, personne n'y arrive (il faut deux amplificateurs que 1954 n'a
  pas). Les visiteurs, eux, le construisent. Et le plan était juste depuis le début.
- Le temps que nos images leur parviennent et qu'ils fassent la route, quarante ans ont passé. Ils arrivent pour
  rencontrer l'Amérique de 1955. Ils trouvent le Kentucky du 7 juillet 1993 : zone d'exclusion, barrages, interdiction
  de vol.
- 0 h 52 : un engin non identifié entre dans la zone d'interdiction aérienne. Il est abattu. Communiqué : pluie de
  météores (c'est la WBLN du jeu, le lendemain). La soucoupe laboure un champ. À l'aube, un cordon militaire, des
  tentes, une remorque-labo. Deux jours plus tard, le cordon n'existe plus.

**Les visiteurs : les Endimanchés** (surnom donné par les soldats ; EN *the Sunday Best*). Quatre à bord, de la taille
d'un enfant de dix ans, dans des costumes, chapeaux et robes à jupons cousus d'après nos séries, trop parfaits pour être
vrais. Ils se donnent des noms entendus à la télé : **Cousin**, **Junior**, **Maman**, **Patron**. On ne décrit jamais
bien leur corps (« on aurait dit qu'ils portaient leur visage comme un chapeau »). Trois sont morts dans le crash ou
après. Le quatrième, Junior, manque : dans la remorque-labo, une housse mortuaire est ouverte. Le virus ne les prend
pas : leurs morts ne se relèvent pas.

**D'où viennent les pistolets**
- Au crash : la caisse de « pistolets de politesse » des Endimanchés.
- Casiers militaires : le cordon en a envoyé une caisse à Knox Boundary Camp le 8 au matin (« les gars disent qu'ils
  marchent »). Le reste du butin ancien vient du socle de A, version allégée (voir § 6) : depuis 1962, l'armée sait que
  le pistolet de la revue marche, et l'a rangé.
- **Magasins de BD** : depuis les années 70, quelques bricoleurs ont réussi le montage de la revue. Le marchand de BD
  garde au comptoir « la vraie réplique du Docteur Mardi » : il sait qu'elle marche, il ne l'a jamais dit, d'où les
  cellules à côté. Scellés : un ado de Muldraugh en 1987. Prêteur : un bricoleur fauché.
- Cellules : le bricolage du dos de la revue (« ta pile de lampe de poche suffit »), et une commande de l'armée à
  l'usine de radios, jamais annulée (socle de A).

**Lien avec les zombies** : aucun lien de cause : ils arrivent après le début de l'épidémie, et c'est la quarantaine
qui les abat. Ils sont venus dire bonjour, et le comité d'accueil, c'était les morts. Leur journal le raconte avec une
politesse terrible : ils ont offert la tarte. Leur pistolet ne « paralyse » pas, contrairement à ce que disait la
revue : il défait la chair morte. Ils s'excusent. Ils recommencent.

**Ton** : humour noir à la Mars Attacks, mais inversé : ici les visiteurs sont naïfs et polis, et c'est la Terre qui
fait peur. Drôle d'abord, triste ensuite, bien dans l'esprit de PZ (« This is how you died »).

**Au crash** : un long sillon de terre et d'arbres brûlés ; une soucoupe chromée à ailerons, fendue, comme une affiche de
1955 ; dedans, des sièges trop petits, un téléviseur qui grésille, une étagère de « documentation » (revues des années
50, disques, une tondeuse à gazon soigneusement fixée au mur) ; un tableau de pictogrammes « COMMENT SALUER UN
TERRIEN » ; une tarte dans son moule, intacte ; autour, le cordon abandonné : sacs de sable, ruban « ZONE
INTERDITE », tentes, zombies en uniforme, la remorque-labo avec trois housses fermées et une ouverte, et la caisse
« PIÈCES À CONVICTION K-7 — JOUETS ? ».

**Objets et indices**
1. **Guide de conversation des visiteurs** (moyen n° 4 ; à bord)
   - FR : « PHRASES POUR LA VISITE (d'après vos émissions) / « Bonsoir, voisin ! Quelle belle pelouse ! » / « Nous
     venons en amis. Nous avons apporté une tarte. » / « Prenez une cigarette, les médecins la recommandent. » /
     « Ceci est un pistolet à rayons. Là-haut, tout le monde en a un. » »
   - EN : "PHRASES FOR THE VISIT (from your broadcasts) / 'Good evening, neighbor! What a swell lawn!' / 'We come as
     friends. We brought a pie.' / 'Have a cigarette, doctors recommend it.' / 'This is a ray gun. Everybody up there
     has one.'"
2. **VHS maison filmée à bord, « POUR LA FAMILLE — LA TERRE »** (moyen n° 6 ; unique au monde ; au crash)
   - FR : « Jour un sur la Terre. Les habitants sont lents. Ils ne répondent pas aux salutations. / Nous avons offert
     la tarte. Ils ont mangé Cousin à la place. / <bzzt> / Le pistolet de politesse ne fait pas ce que dit la revue.
     Il ne « paralyse » pas. / Il ne reste que la charpente. Nous sommes désolés. Nous recommençons. »
   - EN : "Day one on Earth. The residents are slow. They do not return our greetings. / We offered the pie. They ate
     Cousin instead. / <bzzt> / The courtesy pistol does not do what the magazine said. It does not 'stun.' / Only
     the frame is left. We are sorry. We are doing it again."
3. **Rapport du cordon** (moyen n° 4 ; tente militaire au crash)
   - FR : « RAPPORT — 8 juillet 1993, 5 h 10 — Secteur 7 / Appareil non identifié abattu à 0 h 52 (interdiction
     aérienne). Communiqué : « pluie de météores ». / À bord : 3 occupants morts, 1 introuvable. Taille : un enfant de
     dix ans. Tenue : costume, chapeau, robe à jupons. / 1 caisse de pistolets « jouets » saisie, envoyée à Knox
     Boundary Camp. Les gars disent qu'ils marchent. »
   - EN : "REPORT — July 8, 1993, 0510 hrs — Sector 7 / Unidentified craft downed 0052 hrs (no-fly zone). Press line:
     'meteor shower.' / On board: 3 occupants dead, 1 unaccounted for. Size: a ten-year-old. Dress: suit, hat,
     petticoat dress. / 1 crate of 'toy' pistols seized, sent to Knox Boundary Camp. The men say they work."
4. **Programme télé de 1954** (moyen n° 4 ; maisons, magasins de BD)
   - FR : « PROGRAMME TÉLÉ — dimanche 14 mars 1954 — chaîne 9, Louisville / 9 h 30 : LE CLUB DE L'ESPACE DE L'ONCLE
     FUSÉE. / Cette semaine, l'Oncle Fusée vous montre, page par page, comment construire votre pistolet à rayons /
     avec la revue Récits palpitants, vol. 1 (25 ¢ chez votre marchand). / Demandez la permission avant d'emprunter le
     pistolet de papa ! »
   - EN : "TV LISTINGS — Sunday, March 14, 1954 — Channel 9, Louisville / 9:30 a.m.: UNCLE ROCKET'S SPACE CLUB. /
     This week Uncle Rocket shows you, page by page, how to build your own ray gun / with Thrilling Ray Gun Tales,
     Vol. 1 (25¢ at your newsstand). / Ask before you borrow Dad's pistol!"
5. **Badge « Bonjour, je m'appelle »** (moyen n° 4 ou nom d'objet ; sur un costume minuscule)
   - FR : « BONJOUR, JE M'APPELLE : / — Junior — / (écrit à la main, avec beaucoup de soin, en lettres de 1955) »
   - EN : "HELLO, MY NAME IS: / — Junior — / (hand-lettered with great care, in 1955-style letters)"
6. **Ligne de l'AEBS** (moyen n° 8 ; quelques jours, au hasard)
   - FR : « <bzzt> … tir confirmé, cible non identifiée, secteur 7 … <fzzt> Version publique : pluie de météores.
     <bzzt> Je répète : des météores. »
   - EN : "<bzzt> … confirmed hit, unidentified target, sector 7 … <fzzt> Public line: meteor shower. <bzzt> I
     repeat: meteors."

**Points forts** : le plus proche de l'ambiance demandée (soucoupe kitsch, petits visiteurs, rayons, humour noir) avec
une idée à nous (ils ont copié notre fiction, et c'est la quarantaine qui les abat) ; s'appuie sur deux faits du
jeu (météores, interdiction aérienne) ; crash tout frais en 1993, avec le pistolet dedans ; Junior disparu laisse une
suite possible. **Points faibles** : extraterrestres montrés franchement (moins de mystère) ; seul, il explique mal le
butin des labos, des camps et de l'usine : il lui faut le socle de A ; risque de tomber dans le loufoque : garder la
tristesse.

### C — « Gare au Rayon-Squelette ! » (EN *Beware the Bone Ray!*) : le tournage de 1956

*En une phrase : pas d'extraterrestres ; à l'été 1956, un petit studio de Louisville tourne un film de soucoupes dans
les bois au sud de Rosewood ; son accessoiriste, ancien technicien radar, fabrique des pistolets qui marchent
vraiment ; la « soucoupe écrasée » du film est toujours là, dans un ravin, et il y a laissé sa malle.*

**Ce qui s'est passé**
- Été 1956 : Pur-Sang Pictures tourne *Gare au Rayon-Squelette !* près de Fiddler's Trail, à deux pas du ciné-parc
  Onyx (ouvert depuis 1952, canon). Réalisateur : Harlan P. Moody. Héros : le capitaine Rex Galloway. Méchants : les
  Hommes de Chrome. Accessoiriste : August « Gus » Lindqvist, ancien technicien radar de la guerre, qui travaille la
  nuit à l'usine de radios de Louisville.
- Gus ne sait pas faire semblant. Il part de **vrais pistolets** achetés au prêteur sur gages (d'où la recette), y
  ajoute deux amplificateurs, une ampoule, deux piles. Ça siffle, ça brille vert, et ça marche. Le 9 août, un mannequin
  de cire fond jusqu'au fil de fer ; puis la vache d'un fermier, M. Ebbett : morte au premier tir, et le rayon continue,
  il ne reste que la carcasse.
- L'armée (Fort Knox est voisin) saisit les neuf accessoires après la plainte : casiers militaires ; deux partent à
  l'université pour analyse, conclusion « canular de bricoleur » : labos.
- Le studio ne paie pas Gus. Sa vengeance : il écrit les pages centrales de la revue du film, *Récits palpitants du
  pistolet à rayons, vol. 1*, avec le vrai plan ; et il glisse de vrais pistolets à la place des répliques en fer-blanc
  dans quelques colis du « Pistolet-Rayon officiel de Rex Galloway, 1,98 $ ».
- 1er septembre 1956 : première au ciné-parc Onyx. Retiré au bout d'une semaine (« la scène de la vache »). Les
  bobines se perdent ; une copie pirate circule en VHS.
- 1964 : Gus essaie de vendre son rayon à l'abattoir d'Irvington comme « désosseur industriel » (d'où le labo de
  l'abattoir). Refusé : « trop cher, la viande part avec ». Il meurt en 1979.
- Le décor : la grande soucoupe en contreplaqué et aluminium, enfoncée dans un ravin pour la scène du crash, est
  devenue le coin des fêtes du lycée depuis les années 60 : « la Soucoupe ». Le 4 juillet 1993, il y avait une fête.
- Juillet 1993 : le ciné-parc Onyx avait prévu une soirée rétro le samedi 17 juillet : « copie retrouvée ! ».

**Les visiteurs** : aucun. En option, une seule pincée de mystère (objet 6) : Gus dit avoir dessiné le pistolet
d'après une chose vue en janvier 1948 au-dessus de Godman Field (le terrain d'aviation de Fort Knox). Sans elle, C est
la seule direction sans aucun ovni réel.

**D'où viennent les pistolets** : **magasins de BD = de vrais accessoires de 1956**, arrivés par la poste à la place
des répliques, que les collectionneurs se revendent (le marchand en a chargé un pour voir) ; casiers militaires et
labos = les neuf saisis en 1956 ; scellés = des incidents avec ces « jouets » (la dinde de 1971) ; prêteur = mélange de
répliques et de vrais ; revue = le plan de Gus ; cellules = fabriquées par Gus à l'usine de radios, sous une référence
de « piles de rechange » que l'usine produit encore.

**Lien avec les zombies** : aucun. Le rayon fait aux morts ce qu'il faisait à la vache et à la dinde.

**Ton** : nostalgie de Hollywood fauché, kitsch sincère, comédie triste ; pas de paranoïa ; une petite histoire humaine
(un génie mal payé).

**Au crash** (le décor) : dans un ravin, une soucoupe en contreplaqué et aluminium à demi enterrée, peinte « DISQUE
CRAMOISI », faux rivets, ailerons ; trente ans de graffitis (« PROMO 78 »), canettes, glacières, pétards du 4 juillet
1993, une radio-cassette ; des zombies adolescents ; dans le faux cockpit, la malle cadenassée de Gus : deux vrais
pistolets (GL-3 et GL-7), une boîte de cellules, son carnet, une boîte de bobine vide.

**Objets et indices**
1. **Prospectus du ciné-parc Onyx, soirée rétro** (moyen n° 5 ou butin ; Rosewood)
   - FR : « CINÉ-PARC ONYX — Fiddler's Trail, Rosewood / SOIRÉE RÉTRO : samedi 17 juillet 1993, 21 h. / GARE AU
     RAYON-SQUELETTE ! (1956), tourné à deux pas d'ici ! / Copie retrouvée ! Interdit pendant 37 ans ! / Venez
     déguisés. Pistolets à rayons acceptés, sauf les vrais (ha ha). »
   - EN : "ONYX DRIVE-IN THEATER — Fiddler's Trail, Rosewood / RETRO NIGHT: Saturday, July 17, 1993, 9 p.m. / BEWARE
     THE BONE RAY! (1956), shot right down the road! / Print found! Banned for 37 years! / Come in costume. Ray guns
     welcome, except real ones (ha ha)."
2. **Carnet de l'accessoiriste** (moyen n° 4 ; dans la malle)
   - FR : « 9 août 1956. Moody veut un rayon « qui fasse vrai ». Je ne sais pas faire semblant. / Un vrai pistolet du
     prêteur, deux amplis, une ampoule, deux piles. Ça siffle, ça brille vert. / Le mannequin de cire a fondu jusqu'au
     fil de fer. / Ne plus jamais le pointer vers la vache d'Ebbett. Jamais. »
   - EN : "August 9, 1956. Moody wants a ray 'that looks real.' I don't know how to fake it. / A real pawn-shop
     pistol, two amps, a bulb, two batteries. It hums, it glows green. / The wax dummy melted down to the wire. /
     Never point it at Ebbett's cow again. Never."
3. **Bon de commande par correspondance** (moyen n° 4 ; magasins de BD, cartons des maisons)
   - FR : « PISTOLET-RAYON OFFICIEL DE REX GALLOWAY — 1,98 $ port compris ! / Comme dans le film ! Rouge et chrome,
     avec son étui. / Écrivez à : Pur-Sang Pictures, boîte postale 12, Louisville, Kentucky. / Livraison sous six
     semaines. Piles non fournies. »
   - EN : "REX GALLOWAY'S OFFICIAL RAY PISTOL — $1.98 postpaid! / Just like the movie! Red and chrome, with holster. /
     Write to: Thoroughbred Pictures, P.O. Box 12, Louisville, Kentucky. / Allow six weeks for delivery. Batteries not
     included."
4. **Procès-verbal de police, 1971** (moyen n° 4 ; salles des scellés)
   - FR : « POLICE DE MULDRAUGH — PROCÈS-VERBAL — 26 novembre 1971 / Le jeune D. Hollis, 14 ans, a « désossé » la
     dinde de Thanksgiving de M. et Mme Carver avec un « pistolet-jouet » commandé en 1956 par son père. / Il ne
     restait que la carcasse. La dinde était déjà cuite. / Objet placé sous scellés. Ne pas le rendre à la famille. »
   - EN : "MULDRAUGH POLICE — INCIDENT REPORT — November 26, 1971 / Juvenile D. Hollis, 14, 'deboned' Mr. and Mrs.
     Carver's Thanksgiving turkey with a 'toy pistol' his father mail-ordered in 1956. / Only the carcass remained.
     The turkey was already cooked. / Item held in evidence. Do not return to family."
5. **VHS maison : la copie pirate du film** (moyen n° 6 ; unique au monde)
   - FR : « Home VHS : GARE AU RAYON-SQUELETTE ! (copie pirate, mauvais son) / « Recule, envahisseur, ou goûte au
     rayon de la Terre ! » / *zap* <cris> / « Seigneur… il ne reste que les os ! » / *musique de thérémine* — FIN — /
     (Sur l'étiquette, à la main : « la scène de la vache est vraie ») »
   - EN : "Home VHS: BEWARE THE BONE RAY! (bootleg, bad sound) / 'Stand back, invader, or taste Earth's ray!' / *zap*
     <screams> / 'Good Lord… there's nothing left but bones!' / *theremin music* — THE END — / (Hand-written on the
     label: 'the cow scene is real')"
6. **Dernière page du carnet de Gus** (facultative : la pincée de mystère)
   - FR : « Ils m'ont demandé où j'avais trouvé l'idée. J'ai dit : dans les illustrés. / C'est faux. Je l'ai vue en
     janvier 48, au-dessus de Godman Field, et je l'ai dessinée en rentrant. / J'ai juste ajouté une crosse. »
   - EN : "They asked me where I got the idea. I said: the funny books. / Not true. I saw it in January '48, over
     Godman Field, and I drew it when I got home. / All I did was add a grip."

**Points forts** : explique très bien les magasins de BD (vrais accessoires vendus comme répliques), la revue, le
prêteur, les scellés, l'abattoir ; aucun risque pour le canon du virus ; le kitsch années 50 est réel (c'est un
film) ; s'accroche au ciné-parc Onyx du jeu. **Points faibles** : pas de vrai ovni, alors que le joueur en veut un ;
le « crash » est un décor en contreplaqué, moins impressionnant ; beaucoup de personnages.

### D — « Le Grillon » (EN *The Cricket*) : le signal du mardi

*En une phrase : depuis le mardi 9 février 1954, un objet en orbite, là-haut avant Spoutnik, émet chaque mardi un
schéma ; un radioamateur d'Irvington l'a décodé, n'a pas pu le construire et l'a publié comme un bricolage pour
enfants ; le mardi 6 juillet 1993, sa petite-fille a répondu « au secours » sur cette fréquence ; le jeudi 8, le
Grillon est tombé.*

**Ce qui s'est passé**
- Mardi 9 février 1954, 3 h 10 : Virgil Ames, radioamateur à Irvington, entend sur une bande morte un cri de grillon.
  En plein hiver. Chaque mardi, même heure, quatre minutes. Ralenti sur la bande magnétique, ça fait des traits ; les
  traits font un dessin ; le dessin fait un pistolet.
- Il ne peut pas le construire : le schéma demande deux amplificateurs que les lampes de 1954 ne donnent pas. Il
  l'envoie à une revue de Louisville sous le nom de « Docteur Mardi ». L'éditeur le publie en pages centrales,
  rubrique « Construis-le toi-même » : « nos lecteurs ont dix ans, ils ne le construiront jamais ».
- Années 60-80 : avec les transistors, ceux qui suivent la revue à la lettre obtiennent un pistolet qui marche. Le
  « Club du mardi » se réunit dans l'arrière-boutique d'un magasin de BD. Le fils de Virgil, contremaître à l'usine
  de radios, fabrique les cellules pour le club, de nuit. L'armée en confisque quelques-uns ; l'université note un
  petit objet en orbite « lancé par personne » et le classe en débris.
- Virgil meurt en 1989. En juin 1993, sa petite-fille Dee, 19 ans, remet la station en marche.
- Mardi 6 juillet 1993, 3 h 10 (le jour où le Knox Knews parle de la maladie mystérieuse) : Dee parle sur la fréquence
  du Grillon. Première réponse en trente-neuf ans. Le grillon se tait au milieu.
- Jeudi 8 juillet, 2 h : une boule de feu, une des « pluies de météores » de la télé. Pour la première fois, ce n'est
  pas un mardi. Le Grillon, gros comme un frigo, tombe dans le champ des Ames. Sa coque s'ouvre en pétales. Dedans,
  dans un berceau rembourré : un pistolet du même dessin, impeccable, et des cellules.
- Réponse ou hasard ? La fiche de l'université (1979) prévoyait sa chute « vers 1993, à deux ans près ». On ne
  tranche jamais.

**Les visiteurs** : jamais vus. Peut-être personne. Juste un objet patient qui répète un dessin, et une plaque avec
une main qui tient le pistolet.

**D'où viennent les pistolets** : **magasins de BD = des pistolets du Club du mardi**, construits d'après la revue
(le marchand était du club : le sien est chargé) ; prêteur, scellés = des bricoleurs ; labos = l'université (le signal
et un pistolet du club) ; casiers militaires = les confisqués ; cellules = l'usine de radios et les magasins
d'électronique, par le fils de Virgil ; Électricité 8 = à ce niveau, on comprend le schéma seul ; au crash : l'original.

**Lien avec les zombies** : seulement par l'appel de Dee, deux jours avant la chute. L'épidémie était déjà là le
6 juillet : le Grillon ne l'a pas apportée. A-t-il répondu ? Le jeu ne le dira pas.

**Ton** : nuits de radio, solitude, inquiétant et mélancolique ; peu d'humour ; le plus « mystère » des quatre.

**Au crash** : un petit cratère dans un champ près d'Irvington, la terre brûlée, l'objet ouvert en pétales, encore
tiède ; une radio posée là capte un faible « cri-cri » ; la voiture de Dee, portière ouverte, sa station dans le
coffre, son carnet ; Dee n'est pas loin, ou plus là ; dans le berceau, le pistolet et une boîte de cellules.

**Objets et indices**
1. **Carnet de station de Virgil Ames** (moyen n° 4 ; maison des Ames, ou au crash)
   - FR : « CARNET DE STATION — V. Ames, Irvington / Mardi 9 février 1954, 3 h 10. Bande morte. Un grillon. En plein
     hiver. / Mardi 16 février, 3 h 10. Encore. Même durée : 4 minutes. / Ralenti sur la bande, ça fait des traits.
     Les traits font un dessin. / Le dessin fait un pistolet. »
   - EN : "STATION LOG — V. Ames, Irvington / Tuesday, Feb. 9, 1954, 3:10 a.m. Dead band. A cricket. In the middle of
     winter. / Tuesday, Feb. 16, 3:10 a.m. Again. Same length: 4 minutes. / Slowed down on tape, it makes lines. The
     lines make a drawing. / The drawing makes a pistol."
2. **Lettre de l'éditeur, 1954** (moyen n° 4 ; magasins de BD, librairies)
   - FR : « RÉCITS PALPITANTS — Louisville, 3 mai 1954 / Cher « Docteur Mardi », votre schéma est très amusant. /
     Il passera en pages centrales, rubrique « Construis-le toi-même ». / Nos lecteurs ont dix ans : ils ne le
     construiront jamais. / Ci-joint 5 $. Continuez d'écouter les étoiles ! »
   - EN : "THRILLING TALES — Louisville, May 3, 1954 / Dear 'Doctor Tuesday,' your diagram is a hoot. / We'll run it
     as the centre spread, in our 'Build It Yourself' corner. / Our readers are ten years old: they'll never build
     it. / Enclosed find $5. Keep listening to the stars!"
3. **Fiche de l'université, 1979** (moyen n° 4 ; labo de l'université)
   - FR : « DÉPARTEMENT D'ASTRONOMIE — fiche d'objet n° 1979-0311 / Petit objet en orbite basse. Signal de 4 minutes
     chaque mardi. Lancé par : personne. / Visible sur des plaques photo de 1952. Avant Spoutnik. / Retombée prévue
     vers 1993, à deux ans près. / Classé « débris ». Le professeur ne veut plus en entendre parler. »
   - EN : "DEPARTMENT OF ASTRONOMY — object card No. 1979-0311 / Small object, low orbit. 4-minute signal every
     Tuesday. Launched by: nobody. / Visible on 1952 photo plates. Before Sputnik. / Reentry expected around 1993,
     give or take two years. / Filed as 'debris.' The professor won't hear another word about it."
4. **Carnet de Dee** (moyen n° 4 ; dans sa voiture, au crash)
   - FR : « Mardi 6 juillet 1993, 3 h 10, fréquence du Grillon. / J'ai dit : « Ici Irvington. Les gens tombent
     malades. Ils mordent. Quelqu'un ? » / Première fois en trente-neuf ans que quelqu'un lui parle. / Le grillon s'est
     tu au milieu. Il ne s'était jamais tu. »
   - EN : "Tuesday, July 6, 1993, 3:10 a.m., the Cricket's frequency. / I said: 'This is Irvington. People are
     getting sick. They bite. Anybody?' / First time in thirty-nine years anybody's talked back. / The cricket went
     quiet halfway through. It had never gone quiet before."
5. **Carte annotée de Dee** (moyen n° 9 ; cachette : le poste de Virgil, une boîte de cellules)
   - FR : « Le Grillon passe ici : mardi, 3 h 10 » / « Antenne de papy (toit de la grange) » / « Le 8 : boule de
     feu, vers le champ des Ames ! » / « J'y vais. — Dee »
   - EN : "The Cricket passes here: Tuesday, 3:10 a.m." / "Grandpa's antenna (barn roof)" / "The 8th: fireball,
     toward the Ames field!" / "Going. — Dee"
6. **La plaque du berceau** (moyen n° 4 ; au crash) et la **fréquence** (moyen n° 8 : quelques lignes « cri-cri »
   près du crash)
   - FR : « Une plaque lisse, tiède. Un seul dessin gravé : une main à cinq doigts qui tient le pistolet. / Pas de
     mots. Pas d'étoiles. Pas de visage. / Au dos, un trait par mardi : 2 057 traits. Le dernier est le 6 juillet
     1993. »
   - EN : "A smooth plate, still warm. One engraved drawing: a five-fingered hand holding the pistol. / No words. No
     stars. No face. / On the back, one mark for every Tuesday: 2,057 marks. The last one is July 6, 1993."
   - (2 057 mardis du 9 février 1954 au 6 juillet 1993 inclus, calculés.)

**Points forts** : le plus original et le plus « PZ » (la radio est au cœur du jeu) ; explique la revue, les
bricoleurs, les magasins de BD et d'électronique ; une vraie découverte possible à la radio. **Points faibles** : peu
de kitsch et pas de soucoupe avec équipage, alors que le joueur pense à Mars Attacks ; l'appel de Dee peut être lu comme
« ils savaient pour l'épidémie » (bien garder le doute) ; très proche, dans l'idée, de *La Nuit des morts-vivants*
(une sonde qui revient) : ne jamais relier le Grillon aux morts qui marchent.

## 4. Les quatre côte à côte

| | A — Moule à tarte | B — Quarante ans de retard | C — Rayon-Squelette | D — Le Grillon |
|---|---|---|---|---|
| Crash | vrai, 1957, puis 2ᵉ chute en 1993 sous un hélicoptère | vrai, nuit du 7 au 8 juillet 1993, abattu | faux : décor de film de 1956 | vrai, petite sonde, 8 juillet 1993 |
| Visiteurs | un mort, le Passager (conteneur vide) | les Endimanchés, montrés | aucun (sauf pincée en option) | jamais vus |
| Magasins de BD | vrais XM-58 vendus comme jouets aux surplus | montages de bricoleurs d'après la revue | vrais accessoires glissés à la place des répliques | pistolets du Club du mardi |
| Qui a écrit la revue | l'armée (désinformation, vrai plan) | « Docteur Mardi », inconnu | l'accessoiriste, par vengeance | le radioamateur, d'après le signal |
| Explique tout le butin actuel | oui, très bien | non seul ; oui avec le socle de A | oui | presque (l'armée en second plan) |
| Ambiance Mars Attacks (kitsch, humour noir) | faible | forte | moyenne (kitsch de cinéma) | faible |
| Risque pour le mystère du jeu | élevé (complexe secret, conteneur P) | faible | nul | moyen (l'appel de Dee) |

## 5. Noms

Tous inventés ; vérifiés de mémoire contre les œuvres connues listées au § 7 (pas de recherche web).

- **Opérations, engins, événements**
  - « Opération MOULE À TARTE » / *Operation PIE TIN* (dans les années 50, on truquait les photos de soucoupes avec des
    moules à tarte) ; « Objet 57-E » / *Object 57-E* ; « contrat 58-K » (ou « 62-K » dans le mélange du § 6).
  - « la Poêle » / *the Skillet* : surnom de la soucoupe de B chez les soldats ; « la nuit des météores » / *Meteor
    Night*.
  - « le Disque cramoisi » / *the Crimson Disc* (la soucoupe du film, C) ; « la Soucoupe », le coin des fêtes.
  - « le Grillon » / *the Cricket* ; « le signal du mardi » / *the Tuesday Signal* (D).
- **Visiteurs et personnages**
  - « le Passager » / *the Passenger* (A).
  - « les Endimanchés » / *the Sunday Best* (B) ; leurs noms de télé : Cousin, Junior, Maman / *Mom*, Patron / *Boss*.
  - « Docteur Mardi » / *Doctor Tuesday*, l'auteur des pages centrales (B, D, et le mélange).
  - « l'Oncle Fusée » / *Uncle Rocket*, animateur télé de 1954 (B).
  - C : capitaine Rex Galloway, les Hommes de Chrome / *the Chrome Men*, Harlan P. Moody, August « Gus » Lindqvist.
  - D : Virgil Ames, Dee Ames, le Club du mardi / *the Tuesday Club*.
- **Le pistolet** (le nom de l'objet reste « Pistolet à rayons rétro » / *Retro Ray Gun* ; ces noms vont dans les
  documents)
  - A : « projecteur portatif XM-58 » / *XM-58 Hand Projector* ; numéros « XM58-0113 » ; l'outil d'origine :
    « l'Original, n° 000 ».
  - B : « pistolet de politesse » / *courtesy pistol* ; étiquette de l'armée « pièce à conviction K-7 ».
  - C : « Pistolet-Rayon officiel de Rex Galloway » / *Rex Galloway's Official Ray Pistol* (la réplique à 1,98 $) ;
    les vrais : « GL-1 » à « GL-9 ».
  - D : « Ames n° 1 » / *Ames Mk. 1* ; gravé à la main « V.A. 54-1 ».
- **Les cellules**
  - A et le mélange : « pile BA-58/K » (ou « BA-62/K ») « pour prothèse auditive » / *hearing-aid cell* (BA- est le
    préfixe réel des piles militaires américaines, sans nom de marque) ; « boîte de 16 ».
  - C : « recharges Lindqvist » / *Lindqvist Refills*. D : « piles du mardi » / *Tuesday cells*.
- **Sociétés** : Ohio Valley Radio & Électrique / *Ohio Valley Radio & Electric* (⏳ nom de l'usine du jeu à
  vérifier) ; Pur-Sang Pictures / *Thoroughbred Pictures* ; éditeur de la revue : Éditions Bluegrass / *Bluegrass
  Pulp Publishing*.
- **Films fictifs des années 50**
  - *Gare au Rayon-Squelette !* / *Beware the Bone Ray!* (1956)
  - *Soucoupe sur le Bluegrass* / *Saucer Over the Bluegrass* (1957)
  - *Ils sont tombés sur Muldraugh* / *They Fell on Muldraugh* (1955)
  - *La Planète qui voulait nos pelouses* / *The Planet That Wanted Our Lawns* (1958)
  - *Le Rayon qui venait du maïs* / *The Ray from the Cornfield* (1954)
  - *Panique au ciné-parc* / *Drive-In Panic!* (1959)
  - Télé : *Le Club de l'Espace de l'Oncle Fusée* / *Uncle Rocket's Space Club* (1953-1957)
- **Revues et BD fictives des années 50**
  - *Récits palpitants du pistolet à rayons* / *Thrilling Ray Gun Tales* (déjà dans le mod) ; suite possible :
    *vol. 2 : La Revanche des Hommes de Chrome* / *Vol. 2: Revenge of the Chrome Men*
  - *Contes de la Soucoupe d'argent* / *Silver Saucer Tales*
  - *Chrome et Comètes* / *Chrome & Comets*
  - *Fusées et Cow-boys* / *Rockets & Rawhide*
  - *Histoires du Bluegrass atomique* / *Atomic Bluegrass Stories*
  - *Le Courrier des planètes* / *Planet Mail*

## 6. Recommandation : B pour le crash, sur le socle de A

**L'histoire complète, en un paragraphe.** En 1954, une revue pulp de Louisville publie en pages centrales
« Construis ton pistolet à rayons », signé Docteur Mardi, que personne n'a jamais retrouvé ; une émission pour enfants
le montre page par page. Personne n'y arrive : il faut deux amplificateurs que 1954 n'a pas. En 1962, un sergent de
Fort Knox le monte avec des transistors : il marche. Rapport d'essai n° 14 : sur un vivant, pas mieux qu'un pistolet ;
sur la chair morte, elle se défait, l'os reste. « Personne ne fait la guerre aux morts » : classé. Les copies (XM-62)
dorment dans les réserves des camps, du complexe et des labos sous contrat ; l'usine de radios de Louisville fabrique
encore les cellules en 1993, commande jamais annulée ; quelques bricoleurs ont réussi le montage (magasins de BD,
prêteurs, scellés). Pendant ce temps, nos émissions des années 50 voyagent. Dans la nuit du 7 au 8 juillet 1993, les
Endimanchés arrivent, habillés comme dans nos séries, avec une tarte et des pistolets de politesse construits d'après
l'Oncle Fusée. La zone d'interdiction aérienne les abat ; la télé parle de météores. Le 8 juillet, une note : « ressortez
les XM-62 ». Trop tard.

**Pourquoi ce mélange**
1. **C'est ce que le joueur demande** : un crash d'ovni frais, kitsch, avec le pistolet dedans, et l'humour noir de
   Mars Attacks, mais avec une idée à nous : les visiteurs ont copié notre science-fiction, et c'est la quarantaine
   qui les abat.
2. **Explique tout ce qui existe déjà** (§ 1) : labos, camps, complexe, scellés, prêteur, usine de radios, boîte de
   16, revue au plan juste, Électricité 8 (un très bon électricien voit que le schéma tient debout), « Recherche
   d'artisanat » (démonter un pistolet trouvé), et les magasins de BD : **un vrai pistolet, monté par un bricoleur
   d'après la revue, que le marchand garde au comptoir**.
3. **Explique les règles du mod sans magie** : le rayon ne fait des merveilles que sur la chair morte (un tir tue un
   zombie, dégâts normaux contre un joueur), il laisse l'os (squelettes), il brille vert, rien ne bouge dedans (ne
   s'enraye jamais), les amplis chauffent (usure).
4. **Ne touche pas au mystère du jeu** : les visiteurs arrivent après le début de l'épidémie, ne la causent pas et ne
   se relèvent pas ; on ne dit rien du complexe secret, d'Artemis, du camion de March Ridge ni des coupures de
   téléphone. Les « Louisville Lights » restent une rumeur à citer de loin.
5. **Garde des suites** : Junior a disparu ; « Docteur Mardi » n'a jamais été retrouvé, ce qui peut mener plus tard au
   Grillon (D) ; la copie pirate du film (C) peut devenir une VHS de plus.
6. **Ton de PZ** : drôle à la première lecture, triste à la deuxième ; mensonge officiel (« des météores »), ironie
   administrative, gens ordinaires.

On garde de A le rapport n° 14 (daté 1962 au lieu de 1957-58), la commande de cellules jamais annulée, la note du
8 juillet et le reçu du prêteur ; on laisse tomber le disque de 1957, le Passager et l'hélicoptère, qui doubleraient
le crash de B et toucheraient trop au mystère militaire du jeu.

**Textes proposés pour les objets existants** (les infobulles gardent leurs lignes de règles ; on ajoute une ligne
d'histoire au début)
- Pistolet : FR « D'après une revue pour enfants de 1954. Essayé par l'armée en 1962 : « sans intérêt contre les
  vivants ». » / EN "Built from a 1954 kids' magazine. Army test, 1962: 'no use against the living.'"
- Revue : FR « Une revue pulp de 1954. Ses pages centrales, signées « Docteur Mardi », expliquent comment transformer un
  pistolet en pistolet à rayons. Personne n'y a cru. » / EN "A 1954 pulp magazine. Its centre pages, signed 'Doctor
  Tuesday,' explain how to build a ray gun from a handgun. Nobody believed it."
- Cellule : FR « Munition pour le pistolet à rayons. Marquée « BA-62/K — pile pour prothèse auditive ». » / EN
  "Ammunition for the ray gun. Stamped 'BA-62/K — hearing-aid cell.'"
- Boîte : FR « Contient 16 cellules d'énergie. Tampon : « Département de l'Armée — commande permanente 62-K ». » / EN
  "Contains 16 energy cells. Stamped 'Department of the Army — standing order 62-K.'"

**Conseils d'écran de chargement** (moyen n° 2, clés `UI_quick_tip_RRG_…`)
- FR « Le pistolet à rayons ne fait des merveilles que sur la chair morte. Ça tombe bien. » / EN "The ray gun only
  works wonders on dead flesh. Lucky you."
- FR « La nuit du 7 juillet, la télé a parlé de météores. Officiellement. » / EN "On the night of July 7, the TV
  talked about meteors. Officially."
- FR « « Personne ne fait la guerre aux morts. » Rapport d'essai n° 14, 1962. » / EN "'Nobody fights a war against the
  dead.' Test Report No. 14, 1962."
- FR (blague) « Si quelqu'un vous offre une tarte en disant « Bonsoir, voisin ! », soyez poli. » / EN (joke) "If
  someone offers you a pie and says 'Good evening, neighbor!', be polite."

**Ordre conseillé** (du moins cher au plus cher) : (1) les infobulles et 4 conseils de chargement ; (2) 3 ou 4 pages
lisibles dans le butin actuel (rapport n° 14 dans les labos, bon de fabrication à l'usine de radios, reçu chez le
prêteur, programme télé de 1954 dans les magasins de BD) ; (3) la ligne AEBS « des météores » ; (4) le site du crash
avec le guide de conversation, le rapport du cordon, le badge et la VHS de bord (c'est le gros morceau : voir le
rapport de faisabilité B) ; (5) plus tard, Junior, et la piste du Docteur Mardi.

## 7. À éviter

- **Mars Attacks!** (cartes Topps de 1962, film de 1996) : les martiens à gros cerveau à l'air sous un casque de
  verre ; leur cri « Ack ! Ack ! » ; l'éclair rouge et vert qui montre le squelette en rayons X au moment du tir (le
  mod garde un cadavre-squelette et un éclair vert : décrire « la chair se défait, l'os reste », jamais « on voit le
  squelette en un éclair ») ; la chanson qui fait exploser les têtes (très tentant au Kentucky : ne pas faire de « la
  musique country les tue ») ; la colombe de la paix abattue ; « Nous venons en paix » suivi d'une fusillade ;
  l'ambassadeur martien, la martienne déguisée en femme, Las Vegas, la Maison-Blanche ; le style peint et gore des
  cartes. Le mot « martien » est un mot ordinaire, mais nos visiteurs ne viennent pas de Mars (« Tout le monde dit
  « les Martiens ». Ils ne viennent pas de Mars. »).
- **Autres œuvres à soucoupes et pistolets** : Fallout (« Alien Blaster », les Zetans, le Vaisseau-mère Zeta, la
  « microfusion cell » ; l'ovni écrasé qui contient un pistolet extraterrestre est un classique de Fallout : nos
  twists doivent rester visibles, et ne jamais écrire « blaster » ni « alien » dans un nom d'objet ; « cellule
  d'énergie » est un mot courant, on le garde) ; Destroy All Humans! (extraterrestres qui envahissent l'Amérique des
  années 50) ; *Plan 9 from Outer Space* (des extraterrestres qui relèvent les morts) et *Night of the Creeps*
  (une capsule tombée en 1959 qui fait des zombies) : raisons de plus pour ne **jamais** faire des visiteurs ou du
  Grillon la cause des morts-vivants ; *La Nuit des morts-vivants* (la sonde qui revient de Vénus) ; *The X-Files*
  (« La vérité est ailleurs », Mulder et Scully) ; *Men in Black* ; *V* (« les Visiteurs », d'où le nom
  « Endimanchés ») ; le film français *Les Visiteurs* (1993 !) ; *Independence Day* ; *Le Jour où la Terre s'arrêta*
  (Klaatu, Gort) ; *Planète interdite* (Robby) ; *La Guerre des mondes* (rayon ardent, tripodes, cylindres) ; Buck
  Rogers et Flash Gordon (les vrais jouets « XZ » : ne pas nommer un modèle « XZ ») ; Marvin le Martien ; les
  extraterrestres à trois yeux de Toy Story ; *Invasion of the Saucer Men* (ados et soucoupe sur un chemin des
  amoureux : la fête de C se passe en 1993, sur un décor de film, ça reste différent).
- **Noms déjà pris** : « Captain Comet » (DC, d'où « l'Oncle Fusée ») ; « Zenith » (vraie marque de télé des années
  50, d'où « Docteur Mardi ») ; « Lantern » (Green Lantern + éclair vert) ; « Project Echo », « Die Glocke », « The
  Watcher », « The Fly » ; titres de vrais pulps (*Amazing*, *Astounding*, *Weird Tales*, *Thrilling Wonder Stories*,
  *Planet Stories*, *Startling*, *Galaxy*) et de vraies BD (*Weird Science*, *Strange Adventures*, *Mystery in
  Space*, *Strange Tales*) ; « The Neighbors » (une série de 2012 sur des extraterrestres déguisés en voisins de
  banlieue). Le titre existant *Thrilling Ray Gun Tales* ne reprend qu'un mot courant : on le garde.
- **Personnes et faits réels** : on peut s'en inspirer, pas les mettre dans le jeu avec leur nom. L'affaire Mantell
  (un pilote mort en janvier 1948 en poursuivant une lueur au-dessus de Godman Field) : seulement un clin d'œil
  sans nom (objet 6 de C, facultatif). Les « petits hommes » de Kelly-Hopkinsville (Kentucky, 1955) : la famille est
  réelle, ne pas la citer. Roswell, la Zone 51, Majestic 12 : le jeu les cite déjà, ne pas les reprendre à notre
  compte. Pas d'indicatif de radioamateur au vrai format : il pourrait appartenir à quelqu'un.
- **Le canon du jeu** : ne pas expliquer le virus de Knox, l'opération Artemis, le camion de March Ridge, les coupures
  de téléphone, le labo secret de Rosewood, la station de chiffres « Classified M1A1 », les Louisville Lights ; ne pas
  faire parler McGrew ni Edward Stack (on peut écrire **à** Edward Stack, pas le faire parler).
- **Le ton** : pas de moquerie des gens du Kentucky ; pas de super-technologie qui sauve le monde (le pistolet tue
  des zombies, il n'arrête pas l'épidémie) ; pas de messages de 20 lignes (3 à 6 lignes, comme les papiers du jeu) ;
  garder un fond triste sous chaque blague.
- **Multijoueur** : tout objet de l'histoire doit naître sur le serveur (butin, scène du crash, cachette) ; les lignes
  radio écrites en Lua sont dans la langue du serveur (⏳), comme noté pour un autre mod du même auteur.

## 8. Sources consultées

- Mod : `RetroRayGun/README.md` (sections Aperçu, Où le trouver, Le fabriquer, Dans le jeu), `CHANGELOG.md` (0.2.7,
  0.2.8), `mod/workshop.txt`, `mod/Contents/mods/RetroRayGun/42/mod.info`,
  `…/42/media/lua/shared/Translate/{FR,EN}/{ItemName,Tooltip,Recipes,Sandbox}.json`,
  `…/42/media/scripts/RetroRayGun/RRG_Items.txt` (types et infobulles).
- Autre mod du même auteur (hors dépôt) : recherche « univers et histoire » (§ 2 canon, § 3 moyens de
  raconter, § 7 pièges) ; `PlasmaSaber/README.md` (en-tête, pour éviter un croisement involontaire).
- Jeu (`media/`) : `lua/shared/Translate/EN/Recorded_Media.json` (*Strangely True* S2.01, S2.02, S2.04 « The
  Louisville Lights », S2.05 ; VHS « conspiracy crap??? » ; *The Thompsons* ; *The Omega Department*),
  `RadioData.json` (WBLN : interdiction aérienne et pluies de météores ; KnoxTalk : « Did you see the meteors? »),
  `radio/RadioData.xml` (jours de diffusion de ces lignes), `Print_Text.json` (*Knox Knews* 2 et 4 juillet 1993,
  ciné-parc Onyx, bunker de March Ridge), `Print_Media.json`, `lua/shared/PrintMedia/PrintMediaDefinitions.lua`
  (zones du ciné-parc et du bunker), `IG_UI.json` (titres de livres, BD et revues : *Saucer Sorcery*, *Flying Saucer
  Journal*, *Louisville Lights…*, *Planet Masters*), `DynamicRadio.json` (lignes AEBS), `ItemName.json` (marques de
  radios du jeu), `UI.json` (format `UI_quick_tip…`).
- Dates et jours de la semaine : calculés avec Python (`python3 -I`, module `datetime`).
- Web : non utilisé.
