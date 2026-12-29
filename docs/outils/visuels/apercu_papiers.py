"""Planches de choix des icônes des papiers de l'histoire (une par style + une comparaison), d'après
un outil d'un autre mod du même auteur. Chaque planche : icônes x4 (pixels nets) avec leur nom ; taille réelle
32 px (zoom de l'inventaire) et 16 px (liste par défaut : ISInventoryPane dessine l'icône en min(hauteur de ligne - 2,
32), ligne = max(18, police) x zoom) ; 16 px agrandi x4 ; deux inventaires imités. Aucune image du jeu.
    python3 -I -B apercu_papiers.py <dossier icones_papiers> <dossier planches>"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pixlib import Img, Canvas
from papiers_commun import OBJETS

ROOT, OUTD = sys.argv[1], sys.argv[2]
STYLES = {
    'A': 'STYLE A - FIDELE AU JEU (EN BIAIS, APLATS, CONTOUR SOMBRE)',
    'B': 'STYLE B - IMPRIMES D\'EPOQUE (DE FACE, ROUGE ET BLEU MARINE)',
    'C': 'STYLE C - LE FIL VERT (COMME A + UNE TOUCHE DU VERT DU RAYON)',
}
CAT = 'LITTERATURE'
BG = (52, 50, 48); WORLD = (64, 74, 52); TXT = (230, 230, 230); DIM = (150, 150, 150)


def load(style, name):
    return Img.load(os.path.join(ROOT, 'style' + style, name + '.png'))


def inventory(cv, x, y, ims, row_h, width, title):
    tex = min(row_h - 2, 32)
    head = 22; n = len(ims)
    H = 20 + head + n * row_h + 6
    cv.rect(x - 10, y - 10, width + 20, H + 20, WORLD)
    cv.rect(x, y, width, H, (0, 0, 0), 0.5)
    cv.rect(x, y, width, 20, (28, 28, 28), 0.9)
    cv.text(title, x + 6, y + 6, (220, 220, 220))
    hy = y + 20
    cv.rect(x, hy, width, head, (40, 40, 40), 0.9)
    cv.text('TYPE', x + 46, hy + 8, (200, 200, 200))
    cv.text('CATEGORIE', x + width - 120, hy + 8, (200, 200, 200))
    col2 = x + 40
    for i, (im, name) in enumerate(ims):
        ry = hy + head + i * row_h
        if i % 2: cv.rect(col2, ry, width - 40, row_h, (255, 255, 255), 0.02)
        else: cv.rect(col2, ry, width - 40, row_h, (0, 0, 0), 0.2)
        ix = col2 - tex - (row_h - tex) // 2; iy = ry + (row_h - tex) // 2
        if tex == 32: cv.img(im, ix, iy)
        else: cv.img_scaled(im, ix, iy, tex)
        cv.text(name, col2 + 8, ry + (row_h - 7) // 2, (215, 215, 215))
        cv.text(CAT, x + width - 120, ry + (row_h - 7) // 2, (153, 153, 204))
    cv.border(x, y, width, H, (90, 90, 90))
    return H


def board(style):
    ims = [load(style, f) for f, _, _ in OBJETS]
    W, H = 1240, 740
    cv = Canvas(W, H, BG)
    cv.text(STYLES[style], 24, 18, TXT, 3)
    y = 64
    cv.text('OBJETS X4 (32 PX, PIXELS NETS)', 24, y, DIM, 2); y += 26
    x = 24
    for im, (_, _, s) in zip(ims, OBJETS):
        cv.rect(x, y, 136, 136, (44, 42, 40))
        cv.img(im, x + 4, y + 4, 4)
        cv.text(s, x + 4, y + 142, TXT)
        x += 200
    y += 166
    cv.text("TAILLE REELLE : 32 PX (ZOOM DE L'INVENTAIRE) ET 16 PX (LISTE PAR DEFAUT)", 24, y, DIM, 2); y += 26
    x = 24
    for im in ims:
        cv.img(im, x, y)
        cv.img_scaled(im, x + 40, y + 8, 16)
        x += 200
    y += 52
    cv.text('16 PX AGRANDI X4 : CE QUE L\'OEIL VOIT DANS LA LISTE PAR DEFAUT (FOND 30,30,30 ; MOYENNE DE SURFACE)', 24, y, DIM, 2); y += 26
    x = 24
    for im in ims:
        small = Canvas(16, 16, (30, 30, 30)); small.img_scaled(im, 0, 0, 16)
        for py in range(16):
            for px in range(16):
                o = (py * 16 + px) * 3
                cv.rect(x + px * 4, y + py * 4, 4, 4, tuple(small.b[o:o + 3]))
        x += 200
    y += 64 + 30
    inv = [(im, name.upper()) for im, (_, name, _) in zip(ims, OBJETS)]
    inventory(cv, 34, y, inv, 34, 560, 'INVENTAIRE - ZOOM, LIGNES 34 PX (ICONE 32)')
    inventory(cv, 650, y, inv, 18, 560, 'INVENTAIRE - LIGNES 18 PX (ICONE 16)')
    out = os.path.join(OUTD, 'P3_papiers_style%s.png' % style)
    cv.save(out); print(out)


def comparison():
    W, H = 1240, 560
    cv = Canvas(W, H, BG)
    cv.text('PAPIERS DE L\'HISTOIRE : LES TROIS STYLES COTE A COTE', 24, 18, TXT, 3)
    y = 60
    x = 24 + 150
    for _, _, s in OBJETS:
        cv.text(s, x, y, DIM); x += 172
    y += 16
    for st in 'ABC':
        ims = [load(st, f) for f, _, _ in OBJETS]
        cv.text(st, 30, y + 40, TXT, 4)
        cv.text(STYLES[st].split(' - ')[1].split(' (')[0], 24, y + 84, DIM)
        x = 24 + 150
        for im in ims:
            cv.rect(x, y, 100, 100, (44, 42, 40))
            cv.img(im, x + 2, y + 2, 3)
            cv.img(im, x + 108, y + 8)
            cv.rect(x + 108, y + 52, 20, 20, (30, 30, 30))
            cv.img_scaled(im, x + 110, y + 54, 16)
            x += 172
        y += 150
    cv.text('DANS CHAQUE CASE : X3, PUIS 32 PX ET 16 PX A DROITE.', 24, y, DIM)
    out = os.path.join(OUTD, 'P4_papiers_comparaison.png')
    cv.save(out); print(out)


if __name__ == '__main__':
    for s in 'ABC':
        board(s)
    comparison()
