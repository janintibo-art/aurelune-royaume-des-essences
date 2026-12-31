# Les petits temples des Premiers Relieurs : pierre blonde, faience bleu canard, laiton. Execute par decor.py (memes outils).
TE, TE2, TE3 = '#ead6ae', '#a98a7c', '#5f4a63'      # pierre blonde, ombre, creux
TF, TF2, TO, TO2, TL = '#2f9a9c', '#1c5f74', '#ffcb52', '#b8792e', '#9ff4ff'   # faience, laiton, lueur
def te_livre(p, x, y, z, e, c=TL, m='lueur'): # un livre ouvert, vu de face
    for k in (-1, 1): p.bloc((x + k * .27 * e, y, z), (.50 * e, .06, .62 * e), c, rot=(0, k * -.16, 0), biseau=.02, cuts=1, m=m); [p.bloc((x + k * .27 * e, y - .04, z + (.16 - j * .14) * e), (.32 * e, .03, .035 * e), TF2, rot=(0, k * -.16, 0), biseau=.01, cuts=0) for j in range(3)]
def te_assise(p, g, x0, x1, z, h, y, ep=.5): # un rang de pierres inegales
    x = x0
    while x < x1 - .01: l = min(g.uniform(.7, 1.15), x1 - x); l = x1 - x if x1 - x - l < .4 else l; p.bloc((x + l / 2, y + g.uniform(-.03, .03), z + h / 2), (l - .03, ep, h - .03), TE if g.random() < .6 else '#dcc59c', bas=TE2, biseau=.06, cuts=2, bruit=.02); x += l
@modele
def petit_temple(): # l'entree : un porche bas adosse a la pente, 4,4 m de large, 3,9 m de haut ; la porte regarde vers -Y
    p = Piece(); g = random.Random(4); p.bloc((0, .3, .06), (4.6, 2.6, .34), TE, bas=TE2, biseau=.08); p.bloc((0, -.9, .02), (3.0, .9, .18), '#dcc59c', bas=TE2, biseau=.06); p.bloc((0, 1.0, 1.7), (4.0, 1.4, 3.2), TE2, bas=TE3, biseau=.12)
    for k in (-1, 1):
        p.tour((k * 1.55, 0, .2), [(.50, 0), (.52, .16), (.40, .26), (.36, 1.2), (.38, 2.0), (.50, 2.14), (.52, 2.32)], TE, bas=TE2, n=10, carre=1); [p.tour((k * 1.55, 0, .75 + j * .55), [(.385, 0), (.41, .05), (.385, .10)], TF, n=14) for j in range(3)]
    p.bloc((0, -.02, 2.72), (4.3, 1.1, .48), TE, bas=TE2, biseau=.10, cuts=3); p.bloc((0, .05, 3.12), (3.4, 1.0, .40), '#dcc59c', bas=TE2, biseau=.10); p.tour((0, .1, 3.25), [(.95, 0), (.90, .20), (.60, .44), (.20, .58), (.01, .60)], TF, bas=TF2, n=18); p.boule((0, .1, 3.92), .13, TO, sub=2)
    [p.bloc((-1.8 + i * .45, -.60, 2.72), (.26, .05, .26), TF if i % 2 else TO, rot=(0, pi / 4, 0), biseau=.02, cuts=1) for i in range(9)]
    p.bloc((0, .16, 1.25), (2.2, .12, 2.3), TE3, bas='#2b1f4a', biseau=.04); [p.bloc((k * .50, .08, 1.25), (.96, .10, 2.16), TF2, bas='#163f56', biseau=.05) for k in (-1, 1)]; te_livre(p, 0, -.02, 1.55, .95); p.tube([(0, .0, .25), (0, .0, 1.1)], [.03, .03], TL, n=6, m='lueur', sub=1)
    for i in range(16): # la mousse et le lierre qui l'ont cachee
        a = g.random(); x = -2.1 + 4.2 * a; p.boule((x, -.35 + g.uniform(-.2, .25), 2.98 + .5 * sin(a * pi) - g.random() * .22), (g.uniform(.18, .34), g.uniform(.16, .26), g.uniform(.10, .18)), ('#7fc46a', '#5fa05a', '#a5dc78')[i % 3], bas='#3f7a4a', sub=2, bruit=.10)
    for x, l in ((-1.9, 1.5), (-1.25, .9), (1.75, 1.2), (2.05, 1.8), (.9, .5)): p.tube([(x, -.60, 2.95), (x + .06, -.68, 2.95 - l * .5), (x - .03, -.62, 2.95 - l)], [.035, .03, .012], '#5fa05a', n=5, sub=2); [p.boule((x + (.10 if j % 2 else -.10), -.68, 2.85 - j * .22), (.10, .04, .085), '#8fd46a', sub=1) for j in range(int(l / .22))]
    return [p]
@modele
def paroi_temple(gr=1): # un pan de mur de 2,6 m x 8,8 m
    p = Piece(); g = random.Random(gr); p.bloc((0, .30, 4.2), (2.72, .4, 8.9), '#c4a888', bas=TE2, biseau=.04, cuts=1); z = -.1
    for h in (.75, .62, .62): te_assise(p, g, -1.33, 1.33, z, h, 0); z += h
    p.bloc((0, -.06, z + .34), (2.68, .50, .68), TF, bas=TF2, biseau=.04, cuts=2); [p.bloc((-1.08 + i * .54, -.34, z + .34), (.30, .06, .30), TO, bas=TO2, rot=(0, pi / 4, 0), biseau=.02, cuts=1) for i in range(5)]; p.bloc((0, -.10, z + .02), (2.7, .56, .10), TO2, biseau=.02, cuts=1); p.bloc((0, -.10, z + .68), (2.7, .56, .10), TO2, biseau=.02, cuts=1); z += .72
    if gr != 1: # une niche, un livre, une petite lumiere
        [p.bloc((k * 1.05, 0, z + .95), (.58, .5, 1.9), TE, bas=TE2, biseau=.08) for k in (-1, 1)]; p.bloc((0, .14, z + .95), (1.6, .2, 1.9), TF2, bas='#163f56', biseau=.03); p.bloc((0, -.04, z + .10), (1.6, .5, .2), TE, bas=TE2, biseau=.04); te_livre(p, 0, .0, z + .75, 1.0); z += 1.9
    while z < 8.5: h = g.choice((.62, .75, .88)); te_assise(p, g, -1.33, 1.33, z, h, .02); z += h
    return [p]
@modele
def paroi_temple2(): return paroi_temple(2)
@modele
def grille_temple(): # la porte du fond : 6 m x 5 m, elle s'enfonce dans le sol
    p = Piece(); p.bloc((0, 0, 2.5), (6.2, .40, 5.0), TF2, bas='#163f56', biseau=.10, cuts=2); [p.bloc((k * 2.8, -.05, 2.5), (.62, .56, 5.04), TE, bas=TE2, biseau=.10) for k in (-1, 1)]; p.bloc((0, -.05, 4.78), (6.2, .56, .50), TE, bas=TE2, biseau=.10); p.bloc((0, -.05, .22), (6.2, .56, .50), TE, bas=TE2, biseau=.10)
    p.tour((0, -.20, 2.5), [(1.55, 0), (1.60, .08), (1.36, .12), (1.34, .04)], TO, bas=TO2, rot=(pi / 2, 0, 0), n=40); p.tour((0, -.20, 2.5), [(1.18, 0), (1.16, .06), (.01, .08)], TF, rot=(pi / 2, 0, 0), n=36); te_livre(p, 0, -.30, 2.5, 1.35)
    for i in range(12): a = i * pi / 6; p.boule((cos(a) * 1.46, -.32, 2.5 + sin(a) * 1.46), (.08, .05, .08), TO if i % 3 else TL, m='lueur' if i % 3 == 0 else 'toon', sub=1)
    return [p]
@modele
def souffleur(): # une bonne tete de pierre qui souffle vers -Y ; 2,4 m
    p = Piece(); p.bloc((0, .1, .2), (2.1, 1.5, .5), TE, bas=TE2, biseau=.10); p.boule((0, .15, 1.35), (.98, .80, 1.0), TE, bas=TE2, sub=4, bruit=.03); [p.boule((k * .56, -.36, 1.12), (.40, .36, .36), '#f3c9a4', bas='#c98f86', sub=3) for k in (-1, 1)]
    p.tour((0, -.62, 1.05), [(.34, 0), (.36, .12), (.27, .20), (.24, .08), (.01, .02)], TE, bas=TE2, rot=(pi / 2, 0, 0), n=22); p.boule((0, -.62, 1.05), (.23, .06, .23), TE3, sub=2); p.boule((0, -.62, 1.52), (.15, .20, .17), TE, bas=TE2, sub=2)
    for k in (-1, 1): p.tube([(k * .58, -.48, 1.66), (k * .38, -.62, 1.60), (k * .20, -.62, 1.68)], [.04] * 3, TE3, n=6, sub=2); p.tube([(k * .66, -.42, 1.90), (k * .40, -.60, 1.94), (k * .18, -.58, 1.84)], [.075, .085, .05], TF, bas=TF2, n=7, sub=2)
    for i in range(9): a = -.3 + i * (pi + .6) / 8; p.tube([(cos(a) * .82, .10, 1.45 + sin(a) * .82), (cos(a) * 1.12, .16, 1.48 + sin(a) * 1.08), (cos(a + .3) * 1.30, .10, 1.45 + sin(a + .3) * 1.22)], [.20, .16, .03], TF, bas=TF2, n=8, sub=2)
    return [p]
@modele
def plateau_temple(): # la grande balance du sol : 3 m de rayon, dessus a 0,12
    p = Piece(); p.tour((0, 0, -.30), [(2.9, 0), (3.02, .10), (3.02, .36), (2.92, .42), (.01, .42)], TE, bas=TE2, n=44); p.tour((0, 0, .115), [(2.72, 0), (2.70, .015), (2.42, .015), (2.40, 0)], TF, n=44); p.tour((0, 0, .115), [(1.30, 0), (1.28, .015), (1.14, .015), (1.12, 0)], TO, n=36)
    for i in range(8): a = i * pi / 4; p.tube([(cos(a) * 1.4, sin(a) * 1.4, .125), (cos(a) * 2.3, sin(a) * 2.3, .125)], [(.05, .012)] * 2, TO2, n=6, sub=1)
    return [p]
@modele
def lanterne_temple(): # une lanterne basse de pierre, 1 m ; la flamme est a part
    p = Piece(); p.tour((0, 0, -.05), [(.46, 0), (.48, .12), (.30, .20), (.24, .34), (.40, .44), (.42, .52)], TE, bas=TE2, n=8, carre=1); [p.tube([(cos(a) * .34, sin(a) * .34, .45), (cos(a) * .34, sin(a) * .34, .92)], [.035, .035], TO2, n=6, sub=1) for a in (pi / 4 + i * pi / 2 for i in range(4))]; p.tour((0, 0, .90), [(.46, 0), (.48, .06), (.26, .20), (.08, .28), (.01, .32)], TF, bas=TF2, n=8, carre=1)
    f = Piece('flamme', (0, 0, .48)); f.boule((0, 0, .68), (.22, .22, .24), '#ffd36b', m='lueur', sub=2); f.tour((0, 0, .50), [(.03, 0), (.15, .10), (.10, .26), (.01, .40)], '#fff2c0', n=9, m='lueur'); return [p, f]
@modele
def petit_feu(): # une flamme sur deux petits pieds, 0,9 m ; elle regarde vers -Y
    p = Piece(); p.tour((0, 0, .10), [(.05, 0), (.25, .08), (.31, .22), (.25, .42), (.12, .60), (.05, .74), (.01, .82)], '#ffb03a', bas='#ff5a2a', n=16, m='lueur'); p.tour((0, -.05, .14), [(.03, 0), (.17, .06), (.21, .18), (.14, .34), (.01, .48)], '#fff0a8', n=14, m='lueur')
    for k in (-1, 1): p.tour((k * .22, 0, .30), [(.02, 0), (.09, .06), (.05, .20), (.01, .30)], '#ff8a3a', bas='#ff5a2a', rot=(0, k * .5, 0), n=8, m='lueur'); p.boule((k * .085, -.235, .40), (.035, .022, .055), '#3a1a2a', sub=2); p.boule((k * .11, -.02, .06), (.085, .12, .06), '#c8402a', sub=2)
    p.tube([(-.04, -.255, .30), (0, -.265, .28), (.04, -.255, .30)], [.012] * 3, '#3a1a2a', n=5, sub=2); return [p]
@modele
def passerelle_temple(): # un petit pont de 4,6 m sur 1,5 ; l'origine est a un bout, il part vers -Y
    p = Piece(); [p.bloc((g, -.30 - i * .57, -.07), (1.5, .50, .14), '#c98f5a' if i % 2 else '#b87a4a', bas='#7a4a3a', biseau=.03, cuts=1) for i, g in enumerate((0, .03, -.02, .02, 0, -.03, .02, 0))]; [p.tube([(k * .62, .0, -.14), (k * .62, -4.6, -.14)], [.07, .07], TO, bas=TO2, n=8, sub=1) for k in (-1, 1)]; return [p]
@modele
def stele_temple(): # un lutrin de pierre et son livre, 1,3 m
    p = Piece(); p.tour((0, 0, -.05), [(.42, 0), (.44, .12), (.26, .20), (.20, .50), (.24, .80), (.34, .90)], TE, bas=TE2, n=8, carre=1); p.bloc((0, 0, 1.0), (1.05, .70, .14), TF, bas=TF2, rot=(.45, 0, 0), biseau=.05)
    for k in (-1, 1): p.bloc((k * .235, -.03, 1.10), (.46, .56, .07), '#fff6dc', bas='#d8c090', rot=(.45, k * -.12, 0), biseau=.03, cuts=1); [p.bloc((k * .235, -.13 + j * .11, 1.105 + j * .053), (.30, .035, .02), TL, rot=(.45, k * -.12, 0), biseau=.005, cuts=0, m='lueur') for j in range(4)]
    return [p]
@modele
def muret_temple(): # une bordure de 3 m, haute de 45 cm : une caisse s'y arrete
    p = Piece(); g = random.Random(9); te_assise(p, g, -1.5, 1.5, -.05, .42, 0, .42); p.bloc((0, 0, .40), (3.04, .50, .10), TF, bas=TF2, biseau=.03, cuts=2); return [p]
@modele
def ilot_temple(): # un socle rond qui sort de l'eau : 1,7 m de rayon, dessus a 0
    p = Piece(); p.tour((0, 0, -2.6), [(1.2, 0), (1.25, 1.6), (1.60, 2.1), (1.74, 2.3), (1.70, 2.56), (1.60, 2.6), (.01, 2.6)], TE, bas=TE3, n=26, bruit=.03); p.tour((0, 0, 0), [(1.36, 0), (1.34, .012), (1.10, .012), (1.08, 0)], TF, n=26); p.boule((0, 0, 0), (.22, .22, .03), TO, sub=2); return [p]
