# La lune : craie, argent, papier et or. Execute par decor.py (memes outils). Noms de couleurs en LU_ pour ne rien ecraser.
LU_B, LU_B2, LU_B3, LU_OR, LU_OR2, LU_L, LU_N, LU_P, LU_R = '#f3f0ff', '#b9b2e6', '#7d76b8', '#ffd76a', '#c98f3a', '#cfeaff', '#2b2552', '#fff3dc', '#e8637a'
def lu_arc(cx, cz, r, a0, a1, n, y=0): return [(cx + cos(a) * r, y, cz + sin(a) * r) for a in (a0 + (a1 - a0) * i / (n - 1) for i in range(n))]
def lu_croissant(p, x, y, z, r, ep, col=LU_OR, m='lueur', ouv=1.0, n=9): # un croissant debout, face vers -Y
    P = lu_arc(x, z, r, pi * .5 + ouv, pi * 2.5 - ouv, n, y); R = [ep * max(.06, sin(pi * i / (n - 1))) for i in range(n)]; p.tube(P, [(q, q * .7) for q in R], col, haut=(0, 1, 0), n=8, m=m, sub=2)
@modele
def roche_lune(): # bloc de craie troue de petits crateres
    p = Piece(); p.boule((0, 0, .42), (1.0, .86, .72), LU_B, bas=LU_B3, sub=3, bruit=.20, freq=1.7); p.boule((.72, -.30, .16), (.42, .38, .30), LU_B, bas=LU_B3, sub=2, bruit=.12, freq=2.4)
    for a, z, r in ((-1.5, .62, .17), (-.7, .95, .13), (-2.4, .85, .12), (1.2, .7, .16), (2.7, .5, .13)): d = sqrt_lu(1 - ((z - .42) / .80) ** 2); p.boule((cos(a) * .93 * d, sin(a) * .80 * d, z), (r, r, r * .8), '#8f88c8', sub=2)
    return [p]
def sqrt_lu(x): return max(0.0, x) ** .5
@modele
def dent_lune(): # grande aiguille de craie, 5 m
    p = Piece(); p.tube([(0, 0, -.4), (.10, .05, 1.4), (.42, .05, 3.1), (1.05, .1, 4.6), (1.55, .1, 5.0)], [1.15, .92, .62, .28, .05], LU_B, bas=LU_B3, n=9, bruit=.13, freq=1.2, sub=3); p.tube([(-.9, .3, -.3), (-1.0, .3, 1.0), (-.80, .3, 2.2), (-.45, .3, 2.9)], [.60, .46, .26, .04], LU_B, bas=LU_B3, n=8, bruit=.09, freq=1.5, sub=3)
    for x, z, h in ((-.2, .5, .7), (.55, .2, .5), (-.5, .2, .42)): p.tour((x, -.95, z * .3), [(.06, 0), (.10, .08), (.08, h * .7), (.005, h)], LU_L, rot=(.35, x * .4, 0), n=6, carre=1, m='lueur')
    return [p]
@modele
def arbre_lune(): # tronc d'argent en croissant, houppes de coton pale
    p = Piece(); p.tube([(0, 0, -.2), (-.28, 0, 1.0), (-.36, 0, 2.2), (-.05, 0, 3.4), (.75, 0, 4.0), (1.45, 0, 3.7)], [.36, .25, .20, .16, .10, .03], '#a59cdc', bas='#4d4585', n=9, bruit=.02, sub=3); [p.tube([(0, 0, .15), (cos(a) * .5, sin(a) * .5, .05), (cos(a) * .85, sin(a) * .85, -.12)], [.17, .11, .03], '#8077bc', bas='#4d4585', n=6, sub=2) for a in (.5, 2.4, 4.4)]
    p.tube([(-.35, 0, 2.1), (-.95, .2, 2.7), (-1.25, .3, 3.2)], [.12, .08, .03], '#a59cdc', n=6, sub=2)
    for i, (x, y, z, q) in enumerate(((-.15, 0, 3.75, 1.0), (.85, .1, 4.25, .82), (-1.25, .3, 3.35, .70))): p.boule((x, y, z), (q * .72, q * .72, q * .55), '#a79fe4', sub=2, bruit=.08); p.cartes((x, y, z), (q, q, q * .74), int(26 * q * q) + 6, .36, '#f6f2ff', '#a9a0ea', gr=70 + i)
    for x, z in ((1.42, 3.3), (.65, 3.45), (-1.3, 2.55)): p.tube([(x, .1, z + .35), (x, .1, z)], [.010, .010], LU_OR2, n=5, sub=1); p.boule((x, .1, z - .08), .085, LU_OR, m='lueur', sub=1)
    return [p]
@modele
def fleur_craie(): # trois clochettes blanches
    p = Piece()
    for i in range(3):
        a = i * 2.1 + .4; h = .34 + .12 * i; x, y = cos(a) * .15, sin(a) * .15; p.tube([(x * .2, y * .2, 0), (x * .7, y * .7, h * .75), (x * 1.2, y * 1.2, h)], [.014, .012, .009], '#9a92d8', n=5, sub=2); p.tour((x * 1.35, y * 1.35, h - .11), [(.085, 0), (.075, .04), (.05, .09), (.012, .12)], '#ffffff', bas='#c9d6ff', n=8); p.boule((x * 1.35, y * 1.35, h - .11), .026, LU_OR, m='lueur', sub=1)
    for i in range(4): a = i * 1.57; p.tube([(0, 0, .01), (cos(a) * .14, sin(a) * .14, .13), (cos(a) * .26, sin(a) * .26, .05)], [(.015, .006), (.04, .008), (.004, .004)], '#b7b0ee', n=5, sub=2)
    return [p]
@modele
def touffe_lune(): # herbe d'argent
    p = Piece(); g = random.Random(6)
    for i in range(9): a = g.uniform(0, 6.28); r = g.uniform(.02, .14); h = g.uniform(.20, .42); p.tube([(cos(a) * r, sin(a) * r, 0), (cos(a) * r * 1.5, sin(a) * r * 1.5, h * .6), (cos(a) * r * 2.8, sin(a) * r * 2.8, h)], [(.016, .007), (.020, .007), (.003, .003)], '#e2defc', bas='#8f88cc', n=4, sub=1)
    return [p]
@modele
def cristal_lune():
    p = Piece(); p.boule((0, 0, .02), (.55, .5, .18), LU_B2, bas=LU_B3, sub=2, bruit=.07)
    for x, y, h, a, b in ((0, 0, 1.45, .06, 0), (.26, .08, .95, .38, .1), (-.26, 0, 1.05, -.34, .08), (.05, -.24, .72, .05, .5)): p.tour((x, y, .05), [(.09, 0), (.17, .16), (.14, h * .68), (.005, h)], '#eaf4ff', bas='#8f9cff', rot=(b, a, 0), n=6, carre=1, m='lueur')
    return [p]
def lu_livre(p, x, y, z, l, w, h, c, a=0): # un gros livre couche, dos vers -Y
    p.bloc((x, y, z + h / 2), (l * .95, w * .94, h * .74), LU_P, bas='#e0cfa8', rot=(0, 0, a), biseau=.02, cuts=1); [p.bloc((x, y, z + q), (l, w, h * .13), c, rot=(0, 0, a), biseau=.03, cuts=1) for q in (h * .065, h * .935)]
    p.bloc((x + sin(a) * w * .5, y - cos(a) * w * .5, z + h / 2), (l, .09, h), c, rot=(0, 0, a), biseau=.03, cuts=1); [p.bloc((x + sin(a) * w * .55 + cos(a) * k * l * .3, y - cos(a) * w * .55 + sin(a) * k * l * .3, z + h / 2), (.07, .04, h * .9), LU_OR, rot=(0, 0, a), biseau=.01, cuts=1) for k in (-1, 1)]
def lu_maison(c1, c2, gr=1): # maison de Lunin : dome de craie, toit-livre ouvert, porte ronde vers -Y ; 4,2 m
    p = Piece(); p.tour((0, 0, 0), [(1.95, 0), (2.05, .18), (1.98, .30), (1.94, 1.0), (1.80, 1.75), (1.45, 2.35), (.8, 2.72)], LU_B, bas=LU_B2, n=26)
    for k in (-1, 1): p.tube([(k * .05, -2.25, 3.05), (k * .05, 0, 3.20), (k * .05, 2.25, 3.05)], [(.05, .14)] * 3, c1, n=6, sub=1); p.bloc((k * 1.22, 0, 2.62), (2.75, 4.3, .17), c1, bas=c2, rot=(0, k * .46, 0), biseau=.06, cuts=2); p.bloc((k * 1.14, 0, 2.52), (2.50, 4.0, .16), LU_P, bas='#e0cfa8', rot=(0, k * .46, 0), biseau=.03, cuts=1); [p.bloc((k * 1.27, y, 2.70), (2.0, .10, .04), LU_OR, rot=(0, k * .46, 0), biseau=.01, cuts=1) for y in (-1.8, 1.8)]
    p.tube([(-.05, -2.2, 3.1), (.12, -2.55, 2.75), (.02, -2.62, 2.15)], [(.10, .012), (.10, .012), (.08, .010)], LU_R, haut=(1, 0, 0), n=6, sub=2)
    p.tour((0, -1.90, .98), [(.86, -.10), (.88, .06), (.72, .16), (.68, .16)], LU_OR, bas=LU_OR2, rot=(pi / 2, 0, 0), n=24); p.tour((0, -1.86, .98), [(.70, 0), (.70, .12), (.01, .15)], c2, rot=(pi / 2, 0, 0), n=22); lu_croissant(p, .02, -2.06, 1.05, .28, .07); p.boule((.44, -2.06, .92), .06, LU_OR, sub=1)
    for k in (-1, 1): a = -pi / 2 + k * .92; x, y = cos(a) * 1.90, sin(a) * 1.90; p.tour((x, y, 1.42), [(.40, -.10), (.41, .05), (.31, .10), (.30, .05), (.01, .06)], LU_OR2, rot=(pi / 2, 0, a + pi / 2), n=16); p.tour((x, y, 1.42), [(.30, 0), (.30, .09), (.01, .11)], '#ffe9a8', rot=(pi / 2, 0, a + pi / 2), n=16, m='lueur')
    p.bloc((0, -2.35, .06), (1.5, .8, .16), LU_B2, biseau=.05); p.tube([(1.0, 1.0, 2.6), (1.05, 1.0, 3.7), (1.0, 1.0, 4.0)], [.20, .18, .24], LU_B2, bas=LU_B3, n=9, sub=1); return [p]
@modele
def maison_lune(): return lu_maison('#4f7fd8', '#33508f')
@modele
def maison_lune2(): return lu_maison('#c9577f', '#7d3560')
@modele
def maison_lune3(): return lu_maison('#4fa79a', '#2d6a70')
@modele
def lampe_lune(): # reverbere : un croissant qui porte sa bougie, 2,8 m
    p = Piece(); p.tour((0, 0, 0), [(.30, 0), (.30, .10), (.12, .20), (.07, .5)], LU_B3, bas=LU_N, n=12); p.tube([(0, 0, .3), (0, 0, 1.6), (0, 0, 2.05)], [.055, .05, .06], '#5a5296', n=8, sub=1); lu_croissant(p, 0, 0, 2.45, .42, .10, LU_OR, ouv=.95); p.boule((.06, 0, 2.42), (.10, .10, .14), '#fff6cf', m='lueur', sub=2); return [p]
@modele
def pile_livres(): # 1,6 m
    p = Piece(); [lu_livre(p, x, y, z, 1.35, 1.0, .34, c, a) for x, y, z, c, a in ((0, 0, 0, '#4f7fd8', .2), (.06, .04, .34, '#c9577f', -.25), (-.05, 0, .68, '#4fa79a', .4), (.02, .02, 1.02, '#d8a24a', -.1))]; p.bloc((.1, 0, 1.44), (.5, .36, .03), LU_P, rot=(.1, 0, .6), biseau=.01, cuts=1); return [p]
@modele
def pupitre(): # le bureau d'un copiste, encrier et plume
    p = Piece(); [p.tube([(x, y, 0), (x * .92, y * .9, .82)], [.06, .05], '#8077bc', bas='#4d4585', n=7, sub=1) for x in (-.62, .62) for y in (-.32, .32)]; p.bloc((0, 0, .90), (1.55, .95, .10), '#c9a06a', bas='#8a6238', rot=(.22, 0, 0), biseau=.03)
    for k in (-1, 1): p.bloc((k * .25, -.06, 1.00), (.48, .62, .05), LU_P, bas='#e8d8b4', rot=(.22, -k * .07, 0), biseau=.015, cuts=1); [p.bloc((k * .25, -.06 + (i - 2) * .10, 1.035 + (i - 2) * .022), (.34, .018, .012), '#6a5a86', rot=(.22, 0, 0), biseau=.003, cuts=1) for i in range(5)]
    p.tour((.62, .22, .98), [(.09, 0), (.11, .05), (.10, .13), (.05, .17), (.06, .20)], LU_N, n=10); p.tube([(.62, .22, 1.12), (.70, .26, 1.40), (.86, .30, 1.62)], [(.008, .008), (.06, .010), (.005, .004)], '#ffffff', haut=(0, 1, 0), n=6, sub=3); return [p]
@modele
def miroir_lune(): # le miroir ou l'on lit son propre mot, 2,9 m ; la glace est a part
    p = Piece(); p.tour((0, 0, -.05), [(1.25, 0), (1.22, .16), (1.0, .22), (.98, .36), (.70, .42)], LU_B, bas=LU_B3, n=12, carre=1); p.tube(lu_arc(0, 1.72, 1.02, -pi / 2, pi * 1.5, 17), [(.15, .17)] * 17, LU_OR, bas=LU_OR2, haut=(0, 1, 0), n=9, sub=1); [p.tube([(k * .75, 0, .35), (k * .95, 0, .85), (k * .85, 0, 1.2)], [.15, .12, .08], LU_B2, bas=LU_B3, n=8) for k in (-1, 1)]; lu_croissant(p, 0, -.06, 3.05, .30, .085, LU_OR, ouv=.9)
    for i in range(8): a = i * pi / 4 + pi / 8; p.boule((cos(a) * 1.02, -.16, 1.72 + sin(a) * 1.02), .055, LU_L, m='lueur', sub=1)
    f = Piece('page', (0, 0, 1.72)); f.tour((0, .04, 1.72), [(.93, 0), (.93, .05), (.01, .06)], '#dff4ff', bas='#7fb0ff', rot=(pi / 2, 0, 0), n=30, m='lueur'); return [p, f]
@modele
def grande_lanterne(): # la lanterne de papier qui monte jusqu'a la lune : nacelle a 0, 7,4 m
    p = Piece()
    for i in range(12): a = i * pi / 6; c = ('#fff0cf', '#ffd98a')[i % 2]; p.tube([(cos(a) * .85, sin(a) * .85, 2.7), (cos(a) * 1.75, sin(a) * 1.75, 3.9), (cos(a) * 2.05, sin(a) * 2.05, 5.2), (cos(a) * 1.45, sin(a) * 1.45, 6.6), (cos(a) * .25, sin(a) * .25, 7.3)], [(.24, .03), (.48, .04), (.56, .04), (.40, .04), (.08, .03)], c, bas='#ffb35a', haut=(cos(a), sin(a), 0), n=8, sub=3)
    p.tube([(cos(a) * .95, sin(a) * .95, 2.68) for a in (i * pi / 8 for i in range(17))], [.06] * 17, LU_OR2, n=6, sub=1); p.tour((0, 0, 7.2), [(.40, 0), (.30, .12), (.05, .2)], '#c9577f', n=12); p.boule((0, 0, 7.5), .12, LU_OR, sub=1); lu_croissant(p, 0, -2.10, 5.1, .55, .12, '#e8637a', m='toon')
    p.tour((0, 0, 0), [(.95, 0), (1.15, .10), (1.20, .85), (1.28, .95), (1.10, .95), (1.02, .18), (.01, .16)], '#c98a52', bas='#7a4a34', n=18); [p.tube([(cos(a) * r, sin(a) * r, z) for a in (i * pi / 8 for i in range(17))], [.045] * 17, '#7a4a34', n=5, sub=1) for r, z in ((1.19, .35), (1.22, .62))]
    [p.tube([(cos(a) * 1.18, sin(a) * 1.18, .9), (cos(a) * .95, sin(a) * .95, 2.7)], [.025, .025], '#7a4a34', n=5, sub=1) for a in (i * pi / 2 + pi / 4 for i in range(4))]; f = Piece('braise', (0, 0, 2.35)); f.tour((0, 0, 2.15), [(.12, 0), (.30, .06), (.32, .16)], LU_OR2, n=12); f.boule((0, 0, 2.48), (.20, .20, .28), '#ff9a3a', m='lueur', sub=2); f.boule((0, 0, 2.42), (.12, .12, .16), '#fff3a8', m='lueur', sub=1); return [p, f]
@modele
def porte_lune(): # l'entree de la Bibliotheque : deux livres geants et une page, 8 m
    p = Piece(); [p.bloc((k * 3.3, 0, 3.6), (2.0, 2.0, 7.3), ('#4a55a8', '#7a3f86')[k > 0], bas=LU_N, biseau=.12) for k in (-1, 1)]; [p.bloc((k * 3.3, .15, 3.6), (1.72, 2.05, 7.05), LU_P, bas='#cdb98c', biseau=.04) for k in (-1, 1)]
    for k in (-1, 1): [p.bloc((k * 3.3, -1.02, z), (2.06, .10, .20), LU_OR, biseau=.03, cuts=1) for z in (.8, 1.2, 6.0, 6.4)]; lu_croissant(p, k * 3.3, -1.06, 3.7, .62, .14, LU_OR, ouv=.9)
    p.bloc((0, 0, 7.6), (9.4, 2.4, .60), '#c9577f', bas='#6e2f58', biseau=.10); p.bloc((0, 0, 7.18), (9.0, 2.2, .30), LU_P, biseau=.03); p.tube([(-4.6, 0, 8.0), (-2.2, 0, 8.7), (0, 0, 8.15), (2.2, 0, 8.7), (4.6, 0, 8.0)], [(1.05, .10)] * 5, LU_P, bas='#e0cfa8', haut=(0, 0, 1), n=8, sub=3); lu_croissant(p, 0, -.2, 9.6, .85, .20, LU_OR, ouv=.9)
    for i in range(3): p.bloc((0, -1.4 - i * .45, .30 - i * .10), (5.4 + i * .8, .55, .16), LU_B, bas=LU_B2, biseau=.04)
    f = Piece('rideau', (0, 0, 3.4)); f.bloc((0, .5, 3.4), (4.7, .12, 7.0), '#241b4a', bas='#120c28', biseau=.02); [f.bloc((0, .42, 5.6 - i * .62), (3.4 - .8 * (i % 3 == 2), .04, .09), '#6f63c8', biseau=.01, cuts=1, m='lueur') for i in range(7)]; return [p, f]
@modele
def etagere_lune(): # fragments de colonnade : un pilier de livres, 3,8 m
    p = Piece(); g = random.Random(4); z = .25; p.tour((0, 0, 0), [(.85, 0), (.85, .16), (.70, .25)], LU_B, bas=LU_B3, n=8, carre=1); cs = ('#4f7fd8', '#c9577f', '#4fa79a', '#d8a24a', '#7a5ab8')
    for i in range(9): h = g.uniform(.30, .46); lu_livre(p, g.uniform(-.05, .05), g.uniform(-.05, .05), z, 1.05, .92, h, cs[i % 5], g.uniform(-.5, .5)); z += h
    p.tour((0, 0, z), [(.72, 0), (.85, .12), (.85, .26)], LU_B, bas=LU_B2, n=8, carre=1); return [p]
# --- la Bibliotheque et ses monstres
@modele
def rayon_lune(gr=5): # bibliotheque blanche de 2,6 m x 8 m, pleine de livres
    p = Piece(); g = random.Random(gr); [p.bloc((k * 1.3, .05, 4.0), (.18, .72, 8.2), LU_B2, bas=LU_B3, biseau=.03, cuts=1) for k in (-1, 0, 1)]; p.bloc((0, .38, 4.0), (2.7, .08, 8.2), LU_N, biseau=.02, cuts=1); cs = ('#4f7fd8', '#c9577f', '#4fa79a', '#d8a24a', '#7a5ab8', '#e8dcc8')
    for i in range(6):
        z = .12 + i * 1.32; p.bloc((0, 0, z), (2.74, .80, .13), LU_B, bas=LU_B2, biseau=.03, cuts=1)
        for k in (-1, 1):
            x = k * .65 - .50
            while x < k * .65 + .44:
                l = g.uniform(.16, .30); h = g.uniform(.62, .98)
                if g.random() < .86: p.bloc((x + l / 2, -.04 + g.uniform(-.04, .04), z + .07 + h / 2), (l * .92, .52, h), g.choice(cs), bas=LU_N, rot=(0, g.uniform(-.05, .05), 0), biseau=0, cuts=0)
                x += l
    p.bloc((0, -.02, 8.15), (2.9, .95, .24), LU_OR2, biseau=.05, cuts=1); return [p]
@modele
def rayon_lune2(): return rayon_lune(23)
@modele
def porte_livre(): # le grand livre ferme qui barre le fond : 13 m x 6 m, trois fermoirs
    p = Piece(); [p.bloc((k * 3.2, 0, 3.0), (6.3, .50, 6.0), ('#4a55a8', '#5a3f8f')[k > 0], bas=LU_N, biseau=.10) for k in (-1, 1)]; [p.bloc((k * 3.2, -.02, 3.0), (5.3, .56, 5.0), ('#5a67c4', '#6d4ea8')[k > 0], bas='#3a3576', biseau=.08) for k in (-1, 1)]; p.bloc((0, 0, 3.0), (.5, .62, 6.05), LU_OR2, biseau=.08)
    for k in (-1, 1): lu_croissant(p, k * 3.2, -.34, 3.3, .95, .20, LU_OR, ouv=.9); [p.bloc((k * x, -.28, z), (.7, .12, .7), LU_OR, bas=LU_OR2, biseau=.06) for x in (.85, 5.9) for z in (.5, 5.5)]
    L = [p]
    for i, c in enumerate(('#7ff0ff', '#ffd76a', '#ff9ad0')): f = Piece('tag%d' % i, ((i - 1) * 1.5, -.4, 3.0)); x = (i - 1) * 1.1; f.bloc((x, -.42, 1.9), (.34, .06, 2.4), c, bas=c, biseau=.03, m='lueur'); f.boule((x, -.46, 3.15), (.24, .12, .24), LU_OR, sub=2); L.append(f)
    return L
@modele
def marque_page(): # ce qu'on cherche : un ruban qui flotte, avec son gland d'or
    p = Piece(); p.tube([(0, 0, 1.55), (.10, 0, 1.15), (-.10, 0, .75), (.04, 0, .35)], [(.20, .02)] * 4, LU_R, haut=(0, 1, 0), n=6, sub=3, m='lueur'); lu_croissant(p, 0, 0, 1.75, .26, .07, LU_OR, ouv=.9); p.tour((.04, 0, .12), [(.02, 0), (.11, .02), (.07, .20), (.09, .26)], LU_OR, n=10, m='lueur'); return [p]
def lu_dalle(fele): # dalle de plafond de 3,8 m, dessus a 0
    p = Piece(); p.bloc((0, 0, -.25), (3.74, 3.74, .50), '#8a84bc' if fele else '#a49fd0', bas=LU_B3, biseau=.05); p.bloc((0, 0, -.03), (3.2, 3.2, .10), '#9c96cc' if fele else '#b9b4e0', biseau=.03)
    if fele:
        g = random.Random(3)
        for i in range(7): a = i * .9 + g.uniform(-.2, .2); r = g.uniform(1.0, 1.5); p.tube([(cos(a) * .12, sin(a) * .12, .025), (cos(a + .25) * r * .5, sin(a + .25) * r * .5, .025), (cos(a) * r, sin(a) * r, .025)], [(.055, .02), (.04, .02), (.01, .01)], '#ffe9a0', n=5, sub=1, m='lueur')
    else: p.tour((0, 0, .015), [(.72, 0), (.80, .02), (.88, 0)], LU_OR2, n=22)
    return [p]
@modele
def dalle_lune(): return lu_dalle(False)
@modele
def dalle_felee(): return lu_dalle(True)
@modele
def livre_vent(): # un livre geant grand ouvert, dont les pages soufflent vers -Y ; 4 m
    p = Piece()
    for k in (-1, 1): p.bloc((k * 1.25, .55, 1.9), (2.5, .22, 3.7), '#3f6fc0', bas='#24407c', rot=(0, 0, k * .42), biseau=.07); p.bloc((k * 1.18, .33, 1.9), (2.25, .30, 3.4), LU_P, bas='#d8c8a4', rot=(0, 0, k * .42), biseau=.05)
    p.bloc((0, .75, 1.9), (.55, .30, 3.8), LU_OR2, biseau=.08); [p.tube([(0, .1, z), (.35 * s, -.45, z + .1), (.10 * s, -1.0, z + .25)], [(.02, .50), (.02, .46), (.01, .34)], LU_P, n=5, sub=3) for z, s in ((1.0, 1), (1.9, -1), (2.8, 1))]; return [p]
@modele
def manege_lune(): # disque de pierre grave d'etoiles : il tourne et monte ; 3,6 m, dessus a 0
    p = Piece(); p.tour((0, 0, -.30), [(1.2, 0), (1.80, .10), (1.80, .27), (1.72, .30), (.02, .30)], LU_B, bas=LU_B3, n=30); [p.tour((0, 0, .0), [(r, 0), (r + .05, .02), (r + .10, 0)], LU_OR, n=30) for r in (1.45, .75)]
    for i in range(5): a = i * 2 * pi / 5; p.boule((cos(a) * 1.13, sin(a) * 1.13, .0), (.14, .14, .04), (LU_L, LU_OR, '#ff9ad0', '#b9f0c0', '#c0a0ff')[i], sub=2, m='lueur')
    p.boule((0, 0, .02), (.34, .34, .10), LU_OR, sub=2, m='lueur'); return [p]
@modele
def rature(): # un grand trait d'encre en forme de plume barbouillee, pointe vers -Y ; 1,7 m
    p = Piece(); N = '#1c1140'; V2 = '#4a2f9a'; p.tube([(0, 1.15, 1.30), (0, .70, 1.02), (0, .1, .82), (0, -.55, .74), (0, -1.05, .70)], [(.05, .05), (.26, .30), (.36, .40), (.24, .26), (.02, .02)], N, bas=V2, n=12, sub=4, bruit=.03)
    for s, z in ((1, .95), (-1, .95), (1, .55), (-1, .55)): p.tube([(s * .15, .5, z), (s * .62, .72, z + .10), (s * .85, 1.15, z + .22)], [(.16, .05), (.13, .04), (.01, .01)], V2, bas=N, n=6, sub=3)
    for i in range(5): y = .75 - i * .33; s = (-1) ** i; p.tube([(s * .30, y, 1.22), (0, y - .16, 1.34), (-s * .32, y - .32, 1.16)], [(.03, .03), (.055, .045), (.03, .03)], '#ff5f8f', n=6, sub=2, m='lueur')
    [p.boule((s * .17, -.50, .93), (.10, .08, .13), '#fff3dc', sub=2, m='lueur') for s in (-1, 1)]; [p.boule((s * .17, -.575, .93), (.045, .03, .07), N, sub=1) for s in (-1, 1)]
    [p.tube([(s * .20, .25, .55), (s * .34, .20, .28), (s * .30, .05, .02)], [.075, .06, .04], N, n=6, sub=2) for s in (-1, 1)]; [p.tube([(s * .16, -.30, .52), (s * .30, -.40, .26), (s * .26, -.55, .02)], [.07, .055, .04], N, n=6, sub=2) for s in (-1, 1)]; return [p]
@modele
def astre(): # une etoile tombee, toute en epines, avec un visage boudeur ; 1,3 m
    p = Piece(); p.boule((0, 0, .68), (.46, .46, .44), '#ffc94a', bas='#d8702a', sub=3)
    for i in range(16):
        t = acos_lu(1 - 2 * (i + .5) / 16); a = i * 2.39996; d = (sin(t) * cos(a), sin(t) * sin(a), cos(t))
        if d[1] < -.72 and abs(d[2]) < .55: continue
        p.tube([(d[0] * .36, d[1] * .36, .68 + d[2] * .36), (d[0] * .60, d[1] * .60, .68 + d[2] * .58), (d[0] * .84, d[1] * .84, .68 + d[2] * .80)], [.15, .075, .008], '#ffe9a0', bas='#e8863a', n=7, sub=2)
    [p.boule((s * .16, -.41, .74), (.075, .05, .10), LU_N, sub=2) for s in (-1, 1)]; [p.boule((s * .13, -.455, .78), (.022, .015, .03), '#ffffff', sub=1, m='lueur') for s in (-1, 1)]; [p.tube([(s * .27, -.36, .92), (s * .10, -.43, .85)], [.03, .025], LU_N, n=5, sub=1) for s in (-1, 1)]; p.tube([(-.10, -.45, .54), (0, -.465, .58), (.10, -.45, .54)], [.018, .022, .018], LU_N, n=5, sub=2); return [p]
def acos_lu(x): return pi / 2 - __import__('math').asin(max(-1, min(1, x)))
@modele
def sans_nom(): # le Sans-Nom : manteau de pages noircies, capuche, masque blanc et vide ; 3,9 m
    g = random.Random(8); E2 = '#0d0820'; E1 = '#2a1c58'; p = Piece('corps'); p.tour((0, 0, .15), [(.02, 0), (1.05, .02), (.98, .5), (.74, 1.3), (.56, 1.95), (.66, 2.35), (.34, 2.62)], E1, bas=E2, n=22, bruit=.04)
    for r, (z, rr, n) in enumerate(((.55, 1.03, 12), (1.05, .90, 11), (1.55, .74, 9), (2.0, .66, 8))):
        for i in range(n):
            a = 2 * pi * (i + .5 * (r % 2)) / n - pi / 2; x, y = cos(a) * rr, sin(a) * rr; c = ('#e8dcc4', '#b8a8d0', '#fff3dc', '#8a7ab8')[g.randrange(4)]
            if abs(cos(a)) < .32 and y < 0 and r > 0: continue
            p.bloc((x, y, z), (.40, .05, .62), c, bas=E1, rot=(g.uniform(-.25, .05), g.uniform(-.25, .25), a + pi / 2), biseau=.015, cuts=1)
    [p.tube([(cos(a) * .95, sin(a) * .95, .30), (cos(a) * 1.18, sin(a) * 1.18, .02), (cos(a + .2) * 1.50, sin(a + .2) * 1.50, .05)], [(.17, .10), (.12, .06), (.01, .01)], E2, n=6, sub=2) for a in (i * 2 * pi / 9 for i in range(9))]
    q = Piece('coeur', (0, -.60, 1.62)); q.bloc((0, -.62, 1.62), (.52, .07, .72), '#fff3dc', biseau=.02, m='lueur'); q.bloc((0, -.67, 1.62), (.34, .03, .07), '#5a55b0', biseau=.01, cuts=1); L = [p, q]
    t = Piece('tete', (0, 0, 2.72)); t.boule((0, .06, 3.12), (.50, .50, .58), E1, bas=E2, sub=3); t.tube([(0, .30, 3.45), (0, .62, 3.72), (0, 1.0, 3.62), (0, 1.2, 3.38)], [.32, .20, .10, .01], E1, bas=E2, n=9, sub=3); t.boule((0, -.22, 3.08), (.36, .26, .44), '#f4efff', bas='#b9b2e6', sub=3); [t.tube([(s * .07, -.47, 3.13), (s * .15, -.455, 3.16), (s * .23, -.41, 3.13)], [.014, .022, .010], '#5a55b0', n=5, sub=2) for s in (-1, 1)]; t.tube([(.17, -.445, 3.08), (.19, -.43, 2.90), (.17, -.40, 2.76)], [.018, .012, .004], '#5a55b0', n=5, sub=2); L.append(t)
    for n, k in (('brasG', 1), ('brasD', -1)):
        b = Piece(n, (k * .58, 0, 2.36)); b.tube([(k * .58, 0, 2.36), (k * .98, -.05, 1.95), (k * 1.10, -.38, 1.55)], [.22, .24, .34], E1, bas=E2, n=11); [b.tube([(k * (1.10 + j * .11), -.42, 1.50), (k * (1.12 + j * .16), -.62, 1.30), (k * (1.10 + j * .15), -.78, 1.12)], [.05, .042, .008], '#e8e2ff', n=6, sub=2) for j in (-1, 0, 1)]
        if k < 0: b.tube([(-1.10, -.10, .55), (-1.10, -.50, 1.35), (-1.10, -.95, 2.35)], [.03, .05, .05], LU_OR2, n=8, sub=2); b.tube([(-1.10, -.95, 2.3), (-1.22, -1.15, 2.9), (-1.05, -1.30, 3.7)], [(.05, .02), (.30, .03), (.01, .01)], '#c9c2f4', bas=E1, haut=(0, 1, 0), n=8, sub=3); b.tour((-1.10, -.06, .30), [(.002, 0), (.06, .14), (.05, .28)], LU_OR, n=8)
        L.append(b)
    return L
@modele
def epee_lune(): # Lame de lune : un croissant de craie sur du ciel de nuit
    p = Piece(); p.tube([(0, .13, 0), (0, -.05, 0)], [.020, .023], '#35407f', n=10); p.boule((0, .155, 0), .036, LU_OR, sub=2); lu_croissant(p, 0, -.062, 0, .15, .05, LU_OR, ouv=.9); p.boule((0, -.068, 0), (.040, .040, .040), '#cfeaff', m='lueur', sub=2)
    p.tube([(0, -.09, 0), (0, -.34, .02), (0, -.76, .05), (0, -1.02, .13)], [(.060, .017), (.074, .017), (.074, .015), (.004, .003)], '#f4f1ff', bas='#a49ddc', haut=(1, 0, 0), n=8); p.tube([(0, -.13, .01), (0, -.45, .03), (0, -.88, .075)], [(.014, .021), (.020, .021), (.004, .012)], '#bfe4ff', m='lueur', haut=(1, 0, 0), n=8); return [p]
