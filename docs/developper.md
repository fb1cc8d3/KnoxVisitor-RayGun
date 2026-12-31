# Pour développer

Organisation du dépôt, installation pour le développement, commandes qui régénèrent les modèles, les images et les
sons. Les bancs d'essai et les contrôles avant une version sont dans [essais.md](essais.md).

## Le dépôt

| Chemin | Rôle |
|---|---|
| `mod/` | le mod, au format d'un élément du Workshop (`workshop.txt`, `preview.png`, `Contents/mods/RetroRayGun/42/...`) |
| `mod/.../42/media/registries.lua` | déclare la munition `retroraygun:energy_cell` |
| `mod/.../42/media/scripts/RetroRayGun/` | objets, recettes, réparation, sons, modèles |
| `mod/.../42/media/lua/shared/RetroRayGun/RRG_Effect.lua` | effet du rayon (un tir tue, squelette, désintégration), précision des anciens pistolets et multiplicateur de dégâts |
| `mod/.../42/media/lua/client/RetroRayGun/RRG_ClientFX.lua` | éclairs verts et son de désintégration |
| `mod/.../42/media/lua/server/RetroRayGun/RRG_Loot.lua` | butin du pistolet, des cellules, de la boîte, de la revue et du pistolet de 1954 inachevé |
| `mod/.../42/media/lua/server/RetroRayGun/RRG_AmmoStrap.lua` | la cartouchière du jeu accepte les cellules (0.5.7) |
| `mod/.../42/media/sandbox-options.txt` | options de partie |
| `mod/.../42/media/lua/shared/Translate/` | traductions (EN, FR, ES, ES_MX, ES_CL, AR, PTBR, RU, CN) |
| `make_model.py` | le constructeur du pistolet : génère le modèle 3D (`.x`), sa texture peinte et les icônes du pistolet et de la cellule ; style A « émail passé » par défaut (`--style=B` ou `--style=C` pour les deux autres variantes montrées au joueur) |
| `texkit.py`, `icone.py`, `rendu3d.py` | utilisés par `make_model.py` : uv dépliées et peinture de la texture ; icônes en pixel art ; petit moteur de rendu des icônes |
| `make_assets.py` | génère les icônes de la boîte et de la revue, les textures de la cellule, de la boîte et de la revue, `icon.png`, l'affiche et les sons |
| `preview_model.py` | dessine un modèle `.x` en image, texture lissée comme en jeu, pour le vérifier sans Blender |
| `preview_RayGun.png` | rendu du modèle actuel (même image que `docs/images/rendu_pistolet.png`) |
| `dev/blender/pistolet1954.py` | le constructeur du pistolet de 1954, dans Blender (0.5.0) : modèles 3D des deux états (`.x`), textures peintes, `.blend`, mesures (`pistolet1954_mesures.json`) et rendus (`dev/blender/rendus/`, non versionné) |
| `dev/blender/pistolet1954_images.py` | icônes 32 x 32 du pistolet de 1954 et ses images des README, depuis les rendus |
| `dev/blender/p1954/` | pièces du constructeur : `modele.py` (les pièces du jouet), `geo.py` (maillages low-poly), `peinture.py` (la texture), `xfile.py` (écriture du `.x` dans le repère du jeu), `pngio.py` |
| `dev/blender/pistolet1954.blend`, `pistolet1954_inacheve.blend` | les modèles dans Blender, à ouvrir ou retoucher |
| `dev/` | outils de vérification : signatures des classes du jeu (`members.py`), bancs d'essai hors jeu, analyse des sons |
| `docs/` | la documentation technique, en français ([index](README.md)) |
| `docs/images/` | images des README et de `docs/` ; `docs/images/serie/` est écrit par `serie_sync.py` (bandeau de la série) |
| `docs/outils/visuels/` | historique : outils des images de la 0.3.0 (pistolet de politesse, icônes des papiers, planches de choix), passés avec le crash dans Knox Visitor ([leur README](outils/visuels/README.md)) |
| `docs/recherche/` | historique : recherches de la 0.3.0 (histoire, faisabilité du site, jeu et visuel), avec leurs croquis et leurs outils ; plan : [plan_0.3.md](plan_0.3.md) |
| `reports/`, `research_notes/` | recherche sur la création de mods B42, avec ses sources web |

`dev/jdis.py`, un lecteur du bytecode des méthodes du jeu, a été retiré le 17/12/2026. Les notes et entrées du
CHANGELOG plus anciennes qui disent « lu avec `dev/jdis.py` » renvoient à cet outil ; le code du jeu se vérifie
maintenant par ses fichiers Lua et scripts, les signatures des classes (`dev/members.py`) et les essais en jeu.

Les scripts Python n'utilisent que Python standard (`python3 -I -B`). Les bancs Lua demandent un interpréteur Lua 5.3
ou plus récent (`brew install lua`), pour imiter la santé en nombre à virgule du jeu (`string.pack`).

## Installer le mod

**Pour le développement.** Le jeu lit le mod dans `~/Zomboid/Workshop/RetroRayGun`, un lien symbolique vers `mod/` :

```sh
ln -s "$PWD/mod" ~/Zomboid/Workshop/RetroRayGun
```

**Sans le Workshop, autre méthode.** Copier le dossier `mod/Contents/mods/RetroRayGun` (avec ses sous-dossiers
`common/` et `42/`) dans `Zomboid/mods/` : `C:\Users\<nom>\Zomboid\mods\` sous Windows, `~/Zomboid/mods/` sur Mac et
Linux. On doit obtenir `Zomboid/mods/RetroRayGun/42/mod.info`. Le jeu charge les mods depuis le Workshop, les
abonnements Steam et `~/Zomboid/mods` (`ZomboidFileSystem.getAllModFolders`).

## Regénérer les fichiers du pistolet à rayons

`make_assets.py` utilise le modèle 3D et l'icône du pistolet : lancer `make_model.py` d'abord.

```sh
python3 -I -B make_model.py mod/Contents/mods/RetroRayGun/42      # style A « émail passé », celui du mod
python3 -I -B make_assets.py mod/Contents/mods/RetroRayGun mod
python3 -I -B preview_model.py mod/Contents/mods/RetroRayGun/42/media/models_X/RetroRayGun/RayGun.x \
    mod/Contents/mods/RetroRayGun/42/media/textures/RetroRayGun/RayGun.png preview_RayGun.png
```

Options du constructeur `make_model.py` :
- `--style=A` (par défaut), `--style=B` (« tôle écaillée ») ou `--style=C` (« bakélite ») : les trois variantes
  montrées au joueur le 2026-12-01. Seule A est dans le mod.
- `--sortie=<dossier>` : écrit `RayGun.x` et `RayGun.png` dans ce dossier, pour un essai, sans toucher au mod ni aux
  icônes.
- `--sans-icones` : refait le modèle et la texture, pas les deux icônes.

Ces commandes redonnent les fichiers du mod à l'octet près (vérifié pour la 0.4.1 : 28 fichiers binaires).

## Regénérer le pistolet de 1954

Il se refait dans Blender 5.3, sans fenêtre (environ 1 min 30 avec les rendus), puis ses icônes et images (Blender
sert ici pour numpy) :

```sh
blender -b --factory-startup -P dev/blender/pistolet1954.py              # --rapide, --sans-rendus
blender -b --factory-startup -P dev/blender/pistolet1954_images.py
```

Le premier écrit `RayPistol1954.x`, `RayPistol1954Unfinished.x`, leurs textures, les deux `.blend` et
`pistolet1954_mesures.json` ; si une mesure change (bout du canon, pose au sol), reporter le nombre dans
`RRG_Models.txt` : le banc `dev/test_1954.lua` le vérifie. Le second écrit les deux icônes du jeu
(`Item_RRG_RayPistol1954*.png`) et les images `rendu_pistolet1954.png` et `pistolet1954_au_sol.png`. Jamais `-y` ni
`--enable-autoexec`.

Les deux `.blend` ne gardent pas le dossier personnel de la machine qui les a faits. Blender l'écrit dans le fichier,
car c'est le dossier de son navigateur de fichiers : `save_blend` le vide avant d'enregistrer (0.5.11). Le fichier est
compressé, donc `grep` ne le voit pas. Contrôle :
`zstd -dc dev/blender/pistolet1954.blend | strings | grep -c /Users/` doit donner 0, de même pour
`pistolet1954_inacheve.blend`.

Les fichiers de la 0.3.0 (pistolet de politesse, son icône, icônes des papiers) ne sont plus dans ce mod depuis la
0.4.0. Leurs outils restent dans [docs/outils/visuels/](outils/visuels/README.md), pour l'historique : ils refont les
fichiers du tag `v0.3.0`.

## Regénérer les images des README

Dans `docs/images/`. Les icônes et la couverture sont agrandies sans flou avec `png_tools.py` du skill `pz-mod-docs`
de Claude Code (outil de l'auteur, hors dépôt ; `SKILL` ci-dessous = son dossier), le rendu avec `preview_model.py`
(texture lissée), les cartes avec `pz_map.py` du même skill. La photo d'écran `jeu_pistolet_en_main.jpg` (test de la
0.2.0, ancienne peinture) n'est pas regénérée ; elle n'est plus utilisée.

```sh
M=mod/Contents/mods/RetroRayGun/42/media/textures
X=mod/Contents/mods/RetroRayGun/42/media/models_X/RetroRayGun
PNG="$SKILL/scripts/png_tools.py"
cp mod/Contents/mods/RetroRayGun/42/poster.png docs/images/affiche.png
for f in RayGun:pistolet EnergyCell:cellule EnergyCellBox:boite RayGunMagazine:revue; do
    python3 -I -B $PNG upscale $M/Item_RRG_${f%%:*}.png docs/images/icone_${f##*:}.png 4
done
python3 -I -B $PNG upscale $M/RetroRayGun/RayGunMagazine.png docs/images/couverture_revue.png 6
python3 -I -B preview_model.py $X/RayGun.x $M/RetroRayGun/RayGun.png docs/images/rendu_pistolet.png
python3 -I -B $PNG upscale $M/Item_RRG_RayPistol1954Unfinished.png docs/images/icone_pistolet1954_inacheve.png 4
python3 -I -B $PNG upscale $M/Item_RRG_RayPistol1954.png docs/images/icone_pistolet1954.png 4
```

Les cartes de « Où le trouver » (0.2.7) ont été dessinées par `pz_map.py` avec `--point x,y,z,libellé --by-label` et
les coordonnées de [ou-trouver.md](ou-trouver.md#coordonnées). Celle du pistolet de 1954 (`carte_pistolet1954.png`,
0.5.0) : `pz_map.py --overview --by-label --markdown`, avec les 8 prêteurs sur gages et les 4 magasins de BD de son
tableau de coordonnées.

Chaque carte existe en deux langues : `carte_x.png` (libellés en français, `--lang fr`) pour `README.fr.md` et
`docs/`, `carte_x.en.png` (libellés en anglais, `--lang en`) pour `README.md`. Mêmes points, même cadrage : seuls les
libellés des points, l'échelle et la légende changent ; les noms de villes et de rues sont ceux du jeu dans les deux
langues. `--by-label` donne une couleur par libellé, dans l'ordre des `--point` : garder cet ordre. Depuis la racine du
dépôt (`--markdown` ne fait qu'afficher le tableau de coordonnées : il ne change pas l'image) :

```sh
carte() {   # carte <nom> <fr|en> <options de pz_map.py...> : écrit docs/images/<nom>.png ou <nom>.en.png
    n=$1; l=$2; shift 2; e=; [ "$l" = en ] && e=.en
    python3 -I -B "$SKILL/scripts/pz_map.py" --by-label --lang "$l" --out "docs/images/$n$e.png" "$@"
}
for l in fr en; do
    if [ "$l" = fr ]; then
        CAMP="Camp militaire"; LAB=Laboratoire; BD="Magasin de BD"; PSG="Prêteur sur gages"; LIB="Librairie (SF)"
        USINE="Usine de radios"; ELEC="Magasin électronique"; COM=Commissariat; SECRET="Complexe secret"
    else
        CAMP="Army camp"; LAB=Lab; BD="Comic store"; PSG="Pawn shop"; LIB="Bookstore (sci-fi)"
        USINE="Radio factory"; ELEC="Electronics store"; COM="Police station"; SECRET="Secret complex"
    fi
    carte carte_comte $l --overview \
        --point "12536,4240,0,$CAMP" --point "13436,4076,0,$CAMP" --point "15628,3920,0,$CAMP" \
        --point "1504,5524,0,$CAMP" --point "2618,10928,0,$CAMP" \
        --point "12401,3700,0,$LAB" --point "12380,2290,1,$LAB" --point "13593,1706,3,$LAB" \
        --point "12421,1755,0,$LAB" --point "12545,1637,0,$LAB" --point "5547,12473,0,$LAB" \
        --point "7148,8221,1,$LAB" --point "6489,5452,2,$LAB" --point "8362,11614,0,$LAB" \
        --point "11801,6804,-1,$LAB" --point "15397,3142,0,$LAB" --point "3802,14694,0,$LAB" \
        --point "10757,10358,0,$BD" --point "11786,6879,0,$BD" --point "12723,1538,7,$BD" \
        --point "1764,14786,0,$BD" --point "12482,1384,0,$PSG"
    carte carte_pistolet1954 $l --overview \
        --point "13122,2975,0,$PSG" --point "12373,1469,0,$PSG" --point "12323,1330,0,$PSG" \
        --point "12489,1384,0,$PSG" --point "8248,11866,0,$PSG" --point "8059,11598,0,$PSG" \
        --point "1996,6379,0,$PSG" --point "10762,10336,0,$PSG" \
        --point "10757,10358,0,$BD" --point "11786,6879,0,$BD" --point "12723,1538,7,$BD" \
        --point "1764,14786,0,$BD"
    carte carte_louisville_centre $l --scale 1.5 \
        --point "12723,1538,7,$BD" --point "12738,1532,7,$LIB" --point "12482,1384,0,$PSG" \
        --point "12421,1755,0,$LAB" --point "12545,1637,0,$LAB"
    carte carte_louisville_hopital $l --point "12401,3700,0,$LAB" --point "12552,3700,0,$USINE"
    carte carte_knox_boundary_camp $l \
        --point "12536,4240,0,$CAMP" --point "12496,4318,0,$CAMP" --point "12586,4242,0,$CAMP" \
        --point "12528,4348,2,$CAMP" --point "12528,4206,2,$CAMP"
    carte carte_west_point $l \
        --point "11786,6879,0,$BD" --point "11897,6881,0,$LIB" --point "11862,6818,0,$ELEC" \
        --point "11815,6812,1,$COM" --point "11801,6804,-1,$LAB"
    carte carte_muldraugh $l \
        --point "10757,10358,0,$BD" --point "10609,10370,0,$LIB" --point "10633,10398,-1,$COM"
    carte carte_complexe_secret $l --point "5547,12473,0,$SECRET"
    carte carte_irvington $l --point "1764,14786,0,$BD"
done
```

Ces commandes redonnent les neuf cartes françaises du dépôt à l'octet près, sous zsh comme sous sh (vérifié le
2026-12-05) ; les points de `carte_comte.png`, qui n'avaient pas été notés en 0.2.7, ont été retrouvés ainsi.
Libellés anglais : les mots du README anglais (« army camps », « labs », « comic stores »…).

Le bandeau de la série Knox (entre les marqueurs `KNOX-SERIES` des deux README) et ses vignettes
`docs/images/serie/*.png` sont écrits par `serie_sync.py` du même skill, depuis une source commune aux cinq dépôts :
ne pas les modifier à la main.

## README publics

`README.md` (anglais) et `README.fr.md` (français) ont les mêmes sections, les mêmes images et les mêmes chiffres ; les
cartes, qui contiennent du texte, sont en `.en.png` dans `README.md` (voir plus haut). Le technique va dans `docs/`, l'historique des versions et des essais au [CHANGELOG](../CHANGELOG.md). Contrôle :
`python3 -I -B "$SKILL/scripts/check_readme.py" .` puis `python3 -I -B "$SKILL/scripts/serie_sync.py" --check KnoxVisitor-RayGun`.

## Image Workshop (`mod/preview.png`)

Carré 512 × 512 au style de la série Knox (gabarit B, réclame pulp de 1954), comme les bannières des README. Il est
fait par `make_bannieres.swift`, l'outil de bannières du skill `pz-mod-docs` de l'auteur (hors dépôt), à partir de
l'image du mod : `CARRES=1 <binaire> <sortie>`, lancé depuis le dossier du script (il charge ses polices), puis
`B/<clé>_512.png` copié en `mod/preview.png`. Les scripts d'images du dépôt ne l'écrivent pas.
