# Chapitre 8 : les Iles Decousues
CI_H, CI_H2, CI_T, CI_T2 = '#a5dc78', '#74b85c', '#e8d3b4', '#a98a78'; CI_B, CI_B2, CI_F = '#c99a63', '#86603f', '#c9a2ff'
@modele
def ile_page(): # une ile a la derive : 5 m sur 5, le dessus a 0 ; dessous, des pages empilees
    p = Piece(); p.bloc((0, 0, -.16), (5.0, 5.0, .32), CI_H, bas=CI_H2, biseau=.14, cuts=5, bruit=.04, freq=1.2)
    for i, (t, h, a) in enumerate(((4.7, .20, .05), (4.2, .22, -.10), (3.6, .22, .14), (2.8, .26, -.06), (1.8, .30, .20))): p.bloc((0, 0, -.42 - i * .25), (t, t, h), '#fbf3df' if i % 2 else CI_T, bas=CI_T2, rot=(0, 0, a), biseau=.06, cuts=2, bruit=.03)
    for i in range(10): a = i * 2.4; r = 1.1 + .13 * i; p.tour((cos(a) * r, sin(a) * r, -.02), [(.07, 0), (.05, .14), (.003, .30)], CI_H2, rot=(.2 * sin(i), .2 * cos(i), 0), n=5)
    return [p]
@modele
def borne_fil(): # une bobine plantee dans le sol : on y noue le fil
    p = Piece(); p.tour((0, 0, -.05), [(.52, 0), (.55, .12), (.44, .20), (.20, .24)], CI_T, bas=CI_T2, n=16); p.cyl((0, 0, .15), .16, .16, 1.1, CI_B, bas=CI_B2, n=12); p.cyl((0, 0, .42), .34, .34, .52, CI_F, n=18)
    for i in range(5): p.tour((0, 0, .45 + i * .10), [(.34, 0), (.365, .035), (.34, .07)], '#b088ee', n=18)
    for z in (.30, .94): p.tour((0, 0, z), [(.42, 0), (.46, .05), (.42, .12), (.01, .13)], CI_B, bas=CI_B2, n=18)
    p.boule((0, 0, 1.30), (.13, .13, .13), '#ffe9a8', m='lueur', sub=2); return [p]
@modele
def caisse_cousue(): # un coussin de reliure : cube de 1,34 m, coutures violettes
    p = Piece(); p.bloc((0, 0, 0), (1.30, 1.30, 1.30), '#f3e6cf', bas='#cbb090', biseau=.20, cuts=4)
    for s in (-1, 1):
        for i in range(5): u = -.44 + i * .22; p.tube([(u - .05, s * .655, -.07), (u, s * .69, 0), (u + .05, s * .655, .07)], [.022, .026, .022], CI_F, n=6, sub=1); p.tube([(s * .655, u - .05, -.07), (s * .69, u, 0), (s * .655, u + .05, .07)], [.022, .026, .022], CI_F, n=6, sub=1)
    p.tour((0, 0, .62), [(.20, 0), (.18, .05), (.01, .06)], CI_F, n=14); return [p]
# --- le decor des iles : papier, fil et bois clair
def ci_page(p, c, u, v, l, h, col='#fbf3df', cambre=.10, **k): # une feuille qui ondule : u largeur, v longueur (vecteurs)
    u, v, c = V(u).normalized(), V(v).normalized(), V(c); w = u.cross(v); L = [c + v * h * (i / 4 - .5) + w * cambre * sin(i * 1.6) for i in range(5)]
    p.tube([tuple(q) for q in L], [(l / 2, .018)] * 5, col, haut=tuple(w), n=6, sub=2, **k)
@modele
def arbre_page(): # un pommier dont les feuilles sont des pages roses et creme, 4 m
    p = Piece(); p.tube([(0, 0, -.2), (.10, 0, .9), (-.06, .05, 1.7), (.05, 0, 2.5)], [.30, .20, .17, .10], '#a9805c', bas='#5f4252', n=9, bruit=.03, sub=3)
    for x, y, z in ((.85, .2, 2.7), (-.8, -.15, 2.6), (.1, -.7, 2.9)): p.tube([(0, 0, 1.6), (x * .5, y * .5, 2.1), (x, y, z)], [.11, .08, .03], '#a9805c', n=6, sub=2)
    for i, (x, y, z, q) in enumerate(((0, 0, 3.35, 1.05), (.95, .25, 2.95, .72), (-.9, -.15, 2.9, .76), (.1, -.8, 3.05, .62))): p.boule((x, y, z), (q * .74, q * .74, q * .56), '#e79fc0', bas='#9a5f9a', sub=2, bruit=.09); p.cartes((x, y, z), (q, q, q * .76), int(30 * q * q) + 7, .36, '#ffe3ea', '#e58fb6', gr=30 + i)
    return [p]
@modele
def linge(): # des pages qui sechent sur un fil, 3,4 m
    p = Piece(); [p.tube([(k * 1.7, 0, -.1), (k * 1.72, 0, 1.2), (k * 1.66, 0, 2.35)], [.08, .07, .05], CI_B, bas=CI_B2, n=7, sub=1) for k in (-1, 1)]; p.tube([(-1.66, 0, 2.25), (0, 0, 2.05), (1.66, 0, 2.25)], [.018] * 3, CI_F, n=5, sub=4)
    for i, (x, h, c) in enumerate(((-1.15, .95, '#fbf3df'), (-.38, .80, '#ffd9e4'), (.36, 1.0, '#fbf3df'), (1.12, .82, '#d9ecff'))):
        z = 2.05 + abs(x) * .10; ci_page(p, (x, .03, z - h / 2), (1, 0, 0), (0, 0, 1), .58, h, c, .06, bas='#d8bfa6'); [p.bloc((x + k * .2, 0, z + .01), (.04, .07, .12), CI_B, biseau=.01, cuts=0) for k in (-1, 1)]
        for j in range(4): p.bloc((x - .04 * (j % 2), -.045 + .06 * sin(j + i), z - .22 - j * .14), (.36 - .1 * (j == 3), .012, .025), '#9a8fb0', biseau=.004, cuts=0)
    return [p]
def ci_bobine(toit, fil, gr): # une maison-bobine : 3 m de large, 4,6 m de haut
    p = Piece(); g = random.Random(gr); p.tour((0, 0, -.25), [(1.72, 0), (1.78, .16), (1.70, .34), (1.30, .40)], CI_B, bas=CI_B2, n=26); p.cyl((0, 0, .1), 1.32, 1.32, 2.2, '#f6e8cf', bas='#cfae8e', n=26)
    for i in range(9): z = .42 + i * .20; p.tour((0, 0, z), [(1.33, 0), (1.40, .05), (1.40, .13), (1.33, .19)], fil, n=26, nuance=.10)
    p.tour((0, 0, 2.22), [(1.30, 0), (1.74, .06), (1.80, .20), (1.70, .32), (1.2, .36)], CI_B, bas=CI_B2, n=26)
    p.tour((0, 0, 2.55), [(1.62, -.05), (1.55, .10), (1.10, .75), (.55, 1.35), (.12, 1.75), (.01, 1.80)], toit, bas='#7a4a78', n=22)
    for r, z in ((1.42, .30), (1.02, .88), (.62, 1.36)):
        n = int(r * 9)
        for i in range(n): a = 2 * pi * (i + .5 * (z > .5)) / n; p.tour((cos(a) * r, sin(a) * r, 2.50 + z), [(.20, 0), (.21, .05), (.01, .09)], toit, bas='#a8628e', rot=(0, .85, a), n=8, ech=(1, .85), nuance=.14)
    p.tube([(0, 0, 4.2), (.05, 0, 4.7), (.3, 0, 5.0), (.5, 0, 4.85)], [.05, .035, .03, .02], '#d8dfe8', n=7, sub=3)   # une aiguille courbe pour girouette
    p.bloc((0, -1.30, .98), (.98, .34, 1.62), CI_B2, biseau=.12); p.bloc((0, -1.44, .92), (.78, .14, 1.42), '#8a5fb0', bas='#5a3f80', biseau=.10); p.boule((.24, -1.54, .92), .055, '#ffe08a', m='lueur', sub=1); p.tour((0, -1.36, 1.98), [(.001, 0), (.58, .02), (.50, .14), (.01, .22)], toit, n=14, ech=(1, .62))
    for a in (.55, 2.6): x, y = cos(a) * 1.36, sin(a) * 1.36; p.tour((x, y, 1.45), [(.36, 0), (.38, .05), (.30, .10)], CI_B, rot=(0, pi / 2, a), n=16); p.tour((x * 1.03, y * 1.03, 1.45), [(.29, 0), (.29, .06), (.01, .07)], '#ffe9a8', m='lueur', rot=(0, pi / 2, a), n=16); p.tube([(x * 1.09, y * 1.09, 1.15), (x * 1.09, y * 1.09, 1.75)], [.025, .025], CI_B, n=5, sub=1)
    for i in range(3): p.bloc((0, -1.95 - i * .34, -.02 - i * .04), (1.1 + i * .1, .30, .10), CI_T, bas=CI_T2, rot=(0, 0, g.uniform(-.1, .1)), biseau=.03, cuts=1)
    return [p]
@modele
def bobine_rose(): return ci_bobine('#f08aa8', '#e8c7f4', 1)
@modele
def bobine_bleue(): return ci_bobine('#7fb4f0', '#ffd98a', 2)
@modele
def bobine_menthe(): return ci_bobine('#8fd8b4', '#ffb09a', 3)
@modele
def nid_haut(): # un nid-maison perche sur un pique-aiguilles, 5 m
    p = Piece(); p.tube([(0, 0, -.2), (.05, 0, 1.4), (0, 0, 2.7)], [.26, .19, .24], CI_B, bas=CI_B2, n=10, sub=3); [p.tube([(0, 0, 1.9), (cos(a) * .6, sin(a) * .6, 2.35), (cos(a) * 1.05, sin(a) * 1.05, 2.8)], [.09, .07, .05], CI_B, n=6, sub=2) for a in (.4, 1.9, 3.5, 5.0)]
    p.tour((0, 0, 2.62), [(.5, 0), (1.15, .18), (1.42, .55), (1.34, .72), (1.1, .70)], '#c9a06a', bas='#7a5638', n=20, bruit=.05); [p.tube([(cos(a) * 1.36, sin(a) * 1.36, 2.92 + .12 * (i % 3)), (cos(a + .5) * 1.47, sin(a + .5) * 1.47, 3.0 + .1 * (i % 2)), (cos(a + 1.0) * 1.36, sin(a + 1.0) * 1.36, 3.05)], [.035, .045, .03], '#e0bd84', bas='#a87c4c', n=5, sub=2) for i, a in enumerate(i * .62 for i in range(10))]
    p.boule((0, 0, 3.75), (1.10, 1.10, .95), '#f6e8cf', bas='#d3b094', sub=3); p.tour((0, 0, 4.15), [(1.18, -.12), (1.0, .10), (.55, .42), (.10, .74), (.01, .76)], '#ffd07a', bas='#d88a4a', n=20)
    p.tour((0, -1.02, 3.72), [(.44, 0), (.47, .06), (.38, .12)], CI_B, rot=(pi / 2, 0, 0), n=18); p.tour((0, -1.11, 3.72), [(.37, 0), (.37, .05), (.01, .06)], '#4a3560', rot=(pi / 2, 0, 0), n=18); p.tube([(.75, -.95, 2.7), (1.0, -1.3, 1.4), (1.15, -1.5, 0)], [.03] * 3, CI_F, n=5, sub=2); p.tube([(1.25, -.75, 2.7), (1.5, -1.05, 1.4), (1.65, -1.25, 0)], [.03] * 3, CI_F, n=5, sub=2)
    [p.tube([(1.13 - i * .057, -1.47 + i * .078, .25 + i * .36), (1.63 - i * .057, -1.22 + i * .078, .25 + i * .36)], [.03, .03], CI_B, n=5, sub=1) for i in range(7)]; return [p]
@modele
def ballon(): # le ballon de Pepin : une enveloppe rapiecee, une nacelle d'osier, un bruleur qui fume. 9 m
    p = Piece(); T = ['#ff8a5c', '#fff0cf', '#5cc4e0', '#fff0cf']
    n = 16; prof = [(.62, 3.2), (1.15, 4.0), (2.05, 5.0), (2.55, 6.2), (2.45, 7.4), (1.75, 8.4), (.75, 8.95), (.02, 9.05)]
    for i in range(n): a = 2 * pi * i / n; p.tube([(cos(a) * r * .985, sin(a) * r * .985, z) for r, z in prof], [(max(r * .215, .03), .07) for r, z in prof], T[i % 4], haut=(cos(a), sin(a), .01), n=8, sub=2)
    p.tour((0, 0, 3.10), [(.60, 0), (.70, .08), (.62, .18)], '#a8703c', n=18)
    for a, z in ((.4, 5.6), (2.5, 6.9), (4.4, 5.2)): r = 2.62; p.bloc((cos(a) * r * (.93 if z < 5.5 else 1), sin(a) * r * (.93 if z < 5.5 else 1), z), (.10, .70, .62), '#b088ee', rot=(0, .25 if z > 6 else -.45, a), biseau=.03, cuts=2)
    for k in ((-1, -1), (-1, 1), (1, -1), (1, 1)): p.tube([(k[0] * .72, k[1] * .72, 1.0), (k[0] * .56, k[1] * .56, 2.1), (k[0] * .42, k[1] * .42, 3.2)], [.028] * 3, CI_B2, n=5, sub=1)
    p.bloc((0, 0, .10), (1.75, 1.75, .16), CI_B, bas=CI_B2, biseau=.05)
    for s, ax in ((-1, 0), (1, 0), (-1, 1), (1, 1)):
        for j in range(4):
            if s < 0 and ax == 1 and j > 1: continue   # l'ouverture, vers l'avant
            z = .28 + j * .19; q = [(-.84, s * .84, z), (0, s * .90, z), (.84, s * .84, z)]; p.tube([(b, a, c) if ax == 0 else (a, b, c) for a, b, c in q], [(.055, .105)] * 3, '#d9a765' if j % 2 else '#c08a4c', bas='#8a5a34', n=7, sub=2)
    p.cyl((0, 0, 1.85), .20, .15, .55, '#9aa4b8', bas='#4d5a78', n=14); p.tube([(-.6, 0, 1.75), (0, 0, 1.95), (.6, 0, 1.75)], [.035] * 3, '#7c86a0', n=6, sub=2); p.tube([(0, 0, 2.35), (.02, 0, 2.65), (0, 0, 2.95)], [.13, .10, .01], '#ffb84a', m='lueur', n=9, sub=2)
    [p.boule((cos(a) * 1.02, sin(a) * 1.02, .55), (.17, .17, .24), '#e8d3b4', bas='#a98a78', sub=2) for a in (.78, 2.36, 3.92, 5.5)]; return [p]
@modele
def moulin_vent(): # le moulin sans vent : une tour de papier plie, quatre ailes en pages. 8 m ; les ailes tournent a part
    p = Piece(); p.tour((0, 0, -.2), [(2.15, 0), (2.10, .5), (1.75, 2.6), (1.45, 4.6), (1.40, 5.0)], '#f4e6cc', bas='#c9a184', n=8, carre=1)
    for i in range(5): z = .9 + i * .85; r = 2.08 - i * .155; p.tour((0, 0, z), [(r, 0), (r + .05, .05), (r - .02, .10)], '#d0a57e', n=8, carre=1)
    p.tour((0, 0, 4.75), [(1.75, 0), (1.70, .16), (1.10, 1.0), (.35, 1.75), (.01, 1.95)], '#9a7ad8', bas='#5c4490', n=16); p.bloc((0, -2.0, 1.0), (1.05, .35, 1.9), CI_B, bas=CI_B2, biseau=.10); p.bloc((0, -2.14, .92), (.80, .16, 1.62), '#5a7fc0', bas='#3a4f88', biseau=.08); p.boule((.25, -2.26, .9), .06, '#ffe08a', m='lueur', sub=1)
    for z in (2.7, 3.8): p.tour((0, -1.74 + (z - 2.7) * .16, z), [(.34, 0), (.36, .05), (.01, .06)], '#ffe9a8', m='lueur', rot=(pi / 2 - .13, 0, 0), n=14)
    a = Piece('ailes', (0, -2.05, 5.0)); a.tube([(0, -1.2, 5.0), (0, -2.35, 5.0)], [.17, .14], CI_B, bas=CI_B2, n=9, sub=1); a.boule((0, -2.32, 5.0), .24, '#e2b04a', sub=2)
    for k in range(4):
        b = k * pi / 2 + .4; X, Z = cos(b), sin(b); a.tube([(0, -2.12, 5.0), (X * 3.3, -2.12, 5.0 + Z * 3.3)], [.09, .05], CI_B, bas=CI_B2, n=6, sub=1)
        for i in range(4): r = .95 + i * .66; ci_page(a, (X * r - Z * .46, -2.12, 5.0 + Z * r + X * .46), (X, 0, Z), (-Z, 0, X), .60, .86, ('#fbf3df', '#ffe3ea')[i % 2], .05, bas='#d8bfa6')
    return [p, a]
@modele
def ruban_pont(): # un metre de pont en ruban plie, large de 2,2 m, le dessus a 0
    p = Piece(); p.bloc((0, 0, -.07), (2.2, 1.0, .14), '#fff6e2', bas='#cfb090', biseau=.03, cuts=2); [p.bloc((k * .98, 0, .02), (.16, 1.0, .08), CI_F, bas='#8a66c8', biseau=.02, cuts=1) for k in (-1, 1)]
    [p.tube([(k * .98 - .07, -.28 + i * .28, .05), (k * .98, -.25 + i * .28, .085), (k * .98 + .07, -.22 + i * .28, .05)], [.018] * 3, '#fff6e2', n=5, sub=1) for k in (-1, 1) for i in range(3)]; p.bloc((0, .48, .005), (1.7, .03, .02), '#cfb090', biseau=.005, cuts=0); return [p]
@modele
def reliure(): # la Reliure : un livre geant entrouvert, debout. 9 m
    p = Piece()
    for k in (-1, 1):
        p.bloc((k * 2.65, .55, 4.2), (4.4, .42, 8.8), '#6b4bb0', bas='#3f2a78', rot=(0, 0, k * .32), biseau=.12, cuts=4); p.bloc((k * 2.45, -.02, 4.2), (4.0, .62, 8.2), '#fbf0d6', bas='#d3b48e', rot=(0, 0, k * .32), biseau=.10, cuts=4)
        for i in range(7): x = k * (.95 + i * .5); p.bloc((k * 2.45 + (x - k * 2.45) * .95, -.36 + (abs(x) - 2.45) * .33, 4.2), (.03, .03, 7.9), '#c9a88a', rot=(0, 0, k * .32), biseau=.01, cuts=0)
        for z in (.9, 7.5): p.tour((k * 4.55, .92, z), [(.42, 0), (.40, .10), (.01, .16)], '#e2b04a', rot=(pi / 2, 0, 0), n=16)
        for j in range(9): z = 7.4 - j * .5; p.bloc((k * 2.75, -.36 + .02, z), (2.5 - .5 * ((j * 7) % 3), .06, .10), '#a899c0', rot=(0, 0, k * .32), biseau=.02, cuts=1)
        p.tour((k * 3.6, -1.3, -.1), [(.52, 0), (.46, .25), (.34, .34), (.30, 1.5), (.44, 1.6), (.40, 1.8), (.01, 1.86)], CI_T, bas=CI_T2, n=14); p.boule((k * 3.6, -1.3, 2.05), .24, CI_F, m='lueur', sub=2)
    p.tube([(0, .72, -.1), (0, .85, 4.2), (0, .72, 8.7)], [(.62, .40)] * 3, '#54389a', bas='#33205f', haut=(0, 1, 0), n=12, sub=2)
    p.bloc((0, -1.02, 1.75), (2.3, 1.7, 3.6), '#e2b04a', bas='#a8702c', biseau=.14); p.bloc((0, -1.84, 1.68), (1.75, .20, 3.1), '#2a1a50', bas='#120a28', biseau=.10); [p.bloc((0, -2.1 - i * .5, .20 - i * .10), (2.8 + i * .6, .55, .16), CI_T, bas=CI_T2, biseau=.04, cuts=1) for i in range(3)]
    p.tube([(0, .4, 8.6), (.15, -.5, 8.0), (.05, -.75, 6.2), (.25, -.62, 4.6)], [(.20, .03)] * 3 + [(.16, .02)], '#f0607c', haut=(0, 1, 0), n=6, sub=4); return [p]
@modele
def nuage(): # un paquet de coton, 6 m
    p = Piece(); [p.boule((x, y, z), (r, r * .9, r * .62), '#ffffff', bas='#c3cdf0', sub=2, bruit=.12, freq=1.0, z01=(-1.2, 1.4)) for x, y, z, r in ((0, 0, 0, 1.9), (1.9, .3, -.2, 1.35), (-1.9, -.2, -.15, 1.45), (.8, -.9, .5, 1.1), (-.8, .8, .55, 1.15), (3.0, 0, -.45, .8), (-3.0, .2, -.4, .85))]; return [p]
@modele
def page_vol(): # une feuille perdue dans le vent, 1,6 m
    p = Piece(); ci_page(p, (0, 0, 0), (1, 0, .2), (0, 1, .1), 1.2, 1.6, '#fbf3df', .22, bas='#e3c9a8'); return [p]
@modele
def boutons(): # une touffe de fleurs-boutons
    p = Piece(); g = random.Random(4)
    for i in range(6):
        x, y, h = g.uniform(-.35, .35), g.uniform(-.35, .35), g.uniform(.25, .5); p.tube([(x, y, -.05), (x + .04, y, h)], [.018, .012], CI_H2, n=4, sub=1); p.tour((x + .04, y, h), [(.10, 0), (.12, .025), (.09, .05), (.05, .035)], ('#ff9ab8', '#ffd070', '#9ac8ff')[i % 3], rot=(g.uniform(-.4, .4), g.uniform(-.4, .4), 0), n=9)
    return [p]
@modele
def aiguille_plantee(): # une aiguille haute comme un reverbere, avec son fil et sa lampe
    p = Piece(); p.tube([(0, 0, -.2), (0, 0, 1.6), (.02, 0, 3.0)], [.05, .075, .07], '#dfe6f0', bas='#8f9ab4', n=8, sub=1); p.tube([(.02 + cos(a) * .10, 0, 3.22 + sin(a) * .24) for a in (2 * pi * i / 10 - pi / 2 for i in range(11))], [.035] * 11, '#dfe6f0', n=6, sub=1)
    p.tube([(.02, 0, 3.25), (.35, 0, 3.1), (.55, 0, 2.7)], [.02] * 3, CI_F, n=5, sub=3); p.boule((.55, 0, 2.52), (.17, .17, .20), '#ffe9a8', m='lueur', sub=2); p.tour((.55, 0, 2.66), [(.20, 0), (.12, .08), (.02, .12)], CI_B, n=12); return [p]
@modele
def epee_ciel(): # l'Aiguille du ciel : une aiguille longue comme le bras, enfilee
    p = Piece(); p.tube([(0, .13, 0), (0, -.05, 0)], [.020, .023], '#5a3f80', n=10); p.boule((0, .155, 0), .036, CI_F, m='lueur', sub=2); p.tour((0, -.05, 0), [(.030, 0), (.085, .008), (.085, .022), (.030, .030)], '#ffd98a', bas='#c98a3a', rot=(pi / 2, 0, 0), n=16)
    p.tube([(0, -.08, 0), (0, -.60, 0), (0, -1.12, 0)], [(.030, .022), (.026, .020), (.002, .002)], '#f4f0ff', bas='#a9b4d8', haut=(1, 0, 0), n=9, sub=3); p.tube([(cos(a) * .030, -.20 + sin(a) * .07, 0) for a in (2 * pi * i / 10 for i in range(11))], [.012] * 11, '#dfe6f0', n=6, sub=1)
    p.tube([(.10 * sin(i * 1.15) * (1 - i / 16), -.20 - i * .055, .10 * cos(i * 1.15) * (1 - i / 16)) for i in range(15)], [.008] * 15, CI_F, m='lueur', n=6, sub=3); return [p]
@modele
def lettre_vol(): # une lettre perdue, prise dans l'herbe
    p = Piece(); p.bloc((0, 0, .30), (.52, .05, .36), '#fffaf0', bas='#e8d8c0', rot=(.25, .12, 0), biseau=.015); p.tube([(-.25, -.045, .47), (0, -.055, .30), (.25, .015, .50)], [.012] * 3, '#cbb090', n=5, sub=1); p.boule((0, -.06, .29), (.05, .025, .05), '#e8455a', sub=2)
    [p.tube([(k * .27, .02, .34), (k * .42, .08, .52), (k * .62, .10, .50)], [(.09, .015), (.08, .012), (.01, .005)], '#ffffff', bas='#c3d4f0', haut=(0, 1, 0), n=7, sub=3) for k in (-1, 1)]; return [p]
# --- les creatures
def ci_yeux(p, y, z, e=.14, r=.085): [(p.boule((k * e, y, z), (r, r * .55, r * 1.25), '#fffaf0', sub=2), p.boule((k * e * .92, y - r * .42, z - .01), (r * .45, r * .3, r * .7), '#241040', sub=2), p.boule((k * e * .92 - .02, y - r * .66, z + r * .35), (r * .16, r * .1, r * .2), '#ffffff', m='lueur', sub=1)) for k in (-1, 1)]
@modele
def ciseau(): # une paire de ciseaux de couture qui marche sur ses anneaux ; 2,3 m
    zp = .98; c = Piece(); c.tour((0, -.10, zp), [(.20, 0), (.24, .04), (.20, .10), (.01, .12)], '#ffcf6a', bas='#b8742a', rot=(pi / 2, 0, 0), n=18); ci_yeux(c, -.27, zp + .06, .12, .10); [c.tube([(k * .24, -.27, zp + .27), (k * .06, -.30, zp + .20)], [.03, .024], '#241040', n=6, sub=1) for k in (-1, 1)]; L = [c]
    for k, n in ((1, 'brasG'), (-1, 'brasD')):
        p = Piece(n, (0, 0, zp)); y = .045 * k
        p.tube([(k * .05, y, zp - .10), (k * .10, y, zp + .30), (k * .12, y, zp + .80), (-k * .01, y, zp + 1.32)], [(.13, .035), (.16, .035), (.115, .03), (.006, .006)], '#eef3ff', bas='#8f9cc4', haut=(0, 1, 0), n=8, sub=4)
        p.tube([(-k * .02, y - .02 * k, zp + .10), (-k * .03, y - .02 * k, zp + .70), (-k * .01, y, zp + 1.26)], [(.03, .022), (.025, .02), (.004, .004)], '#c9a2ff', m='lueur', haut=(0, 1, 0), n=6, sub=3)
        p.tube([(k * .02, y, zp), (-k * .14, y, zp - .28), (-k * .26, y, zp - .52)], [.085, .07, .075], '#7a4fc0', bas='#4a2f86', n=9, sub=3)
        p.tube([(-k * .32 + cos(a) * .24, y, .26 + sin(a) * .22) for a in (i * pi / 8 for i in range(17))], [.068] * 17, '#8a5fd0', bas='#4a2f86', n=9, sub=1); p.bloc((-k * .32, y - .06, .05), (.44, .34, .10), '#5a3a9a', bas='#3a2468', biseau=.04); L.append(p)
    return L
@modele
def bourrasque(): # un coup de vent joufflu, voleur de bourrasques ; 1,6 m
    p = Piece(); H, B = '#dfeaff', '#7f92d8'
    for x, y, z, r in ((0, 0, .95, .50), (.42, .05, .90, .32), (-.42, .05, .92, .34), (.18, .18, 1.32, .34), (-.24, .14, 1.28, .30), (0, .35, 1.0, .36)): p.boule((x, y, z), (r, r * .92, r * .86), H, bas=B, sub=3, bruit=.03)
    for k in (-1, 1): p.boule((k * .33, -.38, .82), (.17, .14, .15), '#ffb3cf', bas='#e08ab8', sub=2)
    ci_yeux(p, -.47, 1.08, .17, .085); [p.tube([(k * .34, -.42, 1.30), (k * .10, -.50, 1.20)], [.035, .026], '#3a3470', n=6, sub=1) for k in (-1, 1)]; p.tour((0, -.47, .84), [(.05, 0), (.10, .03), (.095, .09), (.05, .07), (.01, .02)], '#3a3470', rot=(pi / 2, 0, 0), n=14)
    p.tube([(.30 * (1 - i / 13) * cos(i * .95), .10 + .30 * (1 - i / 13) * sin(i * .95), .62 - i * .045) for i in range(13)], [(.20 * (1 - i / 14), .13 * (1 - i / 14)) for i in range(13)], H, bas=B, n=9, sub=3)
    for k in (-1, 1): p.tube([(k * .62, .1, 1.02), (k * .92, .12, 1.12), (k * 1.06, .05, .96), (k * .94, 0, .84)], [.10, .08, .06, .012], '#b9c8ff', bas=B, n=8, sub=3)
    p.tube([(-.42, -.25, .60), (0, -.44, .56), (.42, -.25, .60), (.62, .20, .50), (.95, .42, .42)], [(.10, .035), (.11, .04), (.10, .035), (.11, .03), (.13, .02)], CI_F, bas='#8a5fd0', haut=(0, 0, 1), n=7, sub=4); return [p]
@modele
def jumeau(): # un guillemet d'encre : il en faut toujours deux ; 1,5 m
    p = Piece(); H, B = '#6a48d0', '#241050'; p.boule((0, 0, .46), (.48, .44, .46), H, bas=B, sub=3); p.tube([(.10, .10, .62), (.34, .06, 1.02), (.30, 0, 1.34), (.04, -.06, 1.52)], [.30, .21, .12, .015], H, bas='#4a2f9a', n=12, sub=4)
    ci_yeux(p, -.40, .54, .16, .115); p.tube([(-.13, -.44, .29), (0, -.455, .25), (.15, -.42, .33)], [.022, .026, .018], '#fff3ff', n=6, sub=2); p.tour((0, 0, 0), [(.40, 0), (.54, .03), (.44, .09), (.01, .10)], '#3a2080', bas=B, n=18, bruit=.03)
    [p.boule((x, y, z), (r, r * .5, r), '#a58cff', m='lueur', sub=1) for x, y, z, r in ((-.28, -.30, .74, .05), (-.20, -.36, .80, .03))]; return [p]
# --- le donjon : l'interieur de la Reliure
LI_P, LI_P2, LI_C, LI_C2, LI_O = '#fbf1dc', '#cfae90', '#7a3f8f', '#452058', '#e8b850'
@modele
def paroi_page(gr=1): # un pan de mur de 2,6 m x 8,6 m : des cahiers cousus, des lignes d'ecriture
    p = Piece(); g = random.Random(gr); p.bloc((0, .25, 4.2), (2.72, .5, 8.9), LI_P2, bas='#8a6a70', biseau=.04, cuts=1)
    for i in range(4): z = .95 + i * 2.05; p.bloc((g.uniform(-.05, .05), -.04, z), (2.5, .16, 1.92), LI_P if (i + gr) % 2 else '#f1dfc4', bas='#d9bfa0', rot=(0, g.uniform(-.02, .02), 0), biseau=.05, cuts=2)
    if gr == 1:
        for i in range(4):
            for j in range(4): z = .95 + i * 2.05 + .55 - j * .36; l = g.uniform(1.2, 1.9) if j < 3 else .8; p.bloc((-.98 + l / 2, -.135, z), (l, .03, .07), '#b49ac0', biseau=.01, cuts=1)
    else: p.tube([(sin(i * 1.3) * .5, -.16, .9 + i * .62) for i in range(12)], [.03] * 12, '#c99adf', n=5, sub=3); p.boule((sin(11 * 1.3) * .5, -.18, .9 + 11 * .62), .13, '#ffe27a', m='lueur', sub=2)
    for k in (-1, 1):
        p.tube([(k * 1.32, -.06, -.1), (k * 1.32, -.06, 8.6)], [.13, .13], LI_C, bas=LI_C2, n=8, sub=1); [p.tube([(k * 1.32 - .17, -.17, .8 + i * 1.3), (k * 1.32, -.24, .9 + i * 1.3), (k * 1.32 + .17, -.17, 1.0 + i * 1.3)], [.03] * 3, CI_F, n=5, sub=1) for i in range(6)]
    return [p]
@modele
def paroi_page2(): return paroi_page(2)
@modele
def plateau_bouton(): # une balance : un grand bouton pendu a un fil ; dessus a 0,12
    p = Piece(); p.tour((0, 0, -.14), [(1.10, 0), (1.42, .06), (1.46, .16), (1.40, .24), (1.28, .26), (1.22, .20), (.01, .20)], '#ff9ab8', bas='#a84a7a', n=32)
    [p.tour((x, y, .055), [(.17, 0), (.16, .03), (.01, .035)], '#5a2350', n=12) for x, y in ((.35, .35), (-.35, .35), (.35, -.35), (-.35, -.35))]; [p.tube([(k * .35, .35 * k, .09), (0, 0, .13), (-k * .35, -.35 * k, .09)], [.05] * 3, CI_F, n=6, sub=2) for k in (-1, 1)]
    [p.tube([(cos(a) * 1.34, sin(a) * 1.34, .08), (cos(a) * 1.25, sin(a) * 1.25, 3.0), (cos(a) * .35, sin(a) * .35, 5.6), (0, 0, 6.6), (0, 0, 13.0)], [.028] * 5, CI_F, n=5, sub=2) for a in (pi / 4 + i * pi / 2 for i in range(4))]; return [p]
@modele
def plateau_plomb(): # le meme, charge d'un plomb de relieur
    p = plateau_bouton()[0]; p.tour((0, 0, .06), [(.62, 0), (.78, .10), (.74, .55), (.50, .95), (.20, 1.08), (.01, 1.10)], '#6f7896', bas='#383f5e', n=22); p.tour((0, 0, 1.08), [(.10, 0), (.10, .14)], '#4a5274', n=10); p.tube([(cos(a) * .17, 0, 1.36 + sin(a) * .17) for a in (i * pi / 6 for i in range(13))], [.05] * 13, LI_O, n=6, sub=1); p.tour((0, 0, .42), [(.775, 0), (.80, .05), (.765, .11)], LI_O, n=22); return [p]
def ci_fil(c, c2): # une grosse bobine de fil, sur son socle
    p = Piece(); [p.tour((0, 0, z), [(.40, 0), (.46, .05), (.42, .12), (.01, .13)], '#e8c08a', bas='#a8743a', n=20) for z in (0, .86)]; p.cyl((0, 0, .10), .33, .33, .78, c, bas=c2, n=20)
    for i in range(7): p.tour((0, 0, .13 + i * .105), [(.33, 0), (.365, .05), (.33, .10)], c, bas=c2, n=20)
    p.tube([(.36, 0, .5), (.62, -.10, .42), (.74, .05, .16), (.95, 0, .03)], [.03] * 4, c, m='lueur', n=6, sub=3); return [p]
@modele
def fil_rouge(): return ci_fil('#ff5a5a', '#a8243c')
@modele
def fil_or(): return ci_fil('#ffcf4a', '#b8742a')
@modele
def fil_bleu(): return ci_fil('#5ab4ff', '#2a5aa8')
@modele
def grille_livre(): # la couverture du fond : 13 m x 6 m, un fermoir et trois fils
    p = Piece(); p.bloc((0, 0, 3.0), (13.0, .36, 6.0), LI_C, bas=LI_C2, biseau=.10, cuts=2); [p.bloc((k * 6.1, -.05, 3.0), (.9, .46, 6.05), LI_O, bas='#a8742a', biseau=.10) for k in (-1, 1)]
    for s, l in ((1.0, 5.2), (.86, 4.8)): [p.tube([(-l, -.20, 3 + k * 2.4 * s), (l, -.20, 3 + k * 2.4 * s)], [.05, .05], LI_O, n=6, sub=1) for k in (-1, 1)]; [p.tube([(k * l, -.20, 3 - 2.4 * s), (k * l, -.20, 3 + 2.4 * s)], [.05, .05], LI_O, n=6, sub=1) for k in (-1, 1)]
    [p.tour((k * 1.6, -.17, 3.0), [(.62, 0), (.60, .10), (.44, .16), (.01, .16)], '#3a1a4a', rot=(pi / 2, 0, 0), n=22) for k in (-1, 0, 1)]; L = [p]
    for k in range(3):
        c = ('#ff5a5a', '#ffcf4a', '#5ab4ff')[k]; q = Piece('tag%d' % k, ((k - 1) * 1.6, 0, 3.0)); x = (k - 1) * 1.6; [q.tube([(x - .55, -.36, 3 + d), (x, -.44, 3 + d * .5), (x + .55, -.36, 3 - d * .2)], [.05] * 3, c, m='lueur', n=6, sub=2) for d in (-.3, 0, .3)]; q.tour((x, -.30, 3.0), [(.30, 0), (.26, .10), (.01, .12)], c, rot=(pi / 2, 0, 0), n=16, m='lueur'); L.append(q)
    return L
@modele
def ilot_livre(): # un tas de livres qui sort de l'encre : 3,4 m, dessus a 0
    p = Piece(); g = random.Random(6)
    for i, (t, c) in enumerate(((3.4, LI_P), (3.3, '#8fb8e8'), (3.5, '#e88aa0'), (3.3, LI_C), (3.6, '#8fd0a8'), (3.4, '#e8b850'), (3.6, '#7a6ac8'), (3.5, '#c86a5a'), (3.6, '#5a8ac8'))): z = -.10 - i * .62 if i else -.06; a = (0 if i == 0 else g.uniform(-.25, .25)); p.bloc((0, 0, z - (.31 if i else 0)), (t, t, .12 if i == 0 else .58), c, bas=c if i == 0 else LI_C2, rot=(0, 0, a), biseau=.05, cuts=2)
    [p.bloc((0, -1.76, -.41 - i * .62), (3.0, .08, .36), LI_P, bas=LI_P2, biseau=.02, cuts=1) for i in range(1, 8)]; return [p]
@modele
def epingle(): # une epingle a tete ronde, pointe en bas ; 1,6 m
    p = Piece(); p.tube([(0, 0, 0), (0, 0, .3), (0, 0, 1.45)], [.004, .045, .05], '#e4ebf8', bas='#8f9cc4', n=8, sub=1); p.boule((0, 0, 1.55), .20, '#ff5a7a', sub=2); return [p]
@modele
def agrafe(): # un point de couture qui ferme la page : 5 m en z
    p = Piece(); [p.tube([(x, -2.4, .06), (x * .4, -1.1, .26), (x * -.4, 1.1, .26), (-x, 2.4, .06)], [.11, .13, .13, .11], CI_F, m='lueur', n=8, sub=3) for x in (-.42, .42)]; [p.tour((0, y, 0), [(.42, 0), (.40, .07), (.01, .08)], '#8a5fd0', n=16) for y in (-2.4, 2.4)]; return [p]
@modele
def grand_ciseau(): # le meilleur outil de Bobine : 4,8 m, deux lames, un ruban de couturiere au cou
    zp = 2.1; c = Piece('corps', (0, 0, zp)); c.tour((0, -.30, zp), [(.46, 0), (.56, .08), (.48, .22), (.01, .26)], LI_O, bas='#a8642a', rot=(pi / 2, 0, 0), n=26); c.tour((0, .30, zp), [(.46, -.30), (.40, .04), (.01, .06)], LI_O, bas='#a8642a', rot=(-pi / 2, 0, 0), n=20)
    ci_yeux(c, -.66, zp + .10, .26, .20); [c.tube([(k * .52, -.64, zp + .42), (k * .10, -.74, zp + .36)], [.07, .05], '#241040', n=7, sub=1) for k in (-1, 1)]; c.tube([(-.16, -.66, zp - .22), (0, -.68, zp - .18), (.16, -.66, zp - .22)], [.03, .035, .03], '#241040', n=6, sub=2); L = [c]
    for k, n in ((1, 'lameG'), (-1, 'lameD')):
        p = Piece(n, (0, 0, zp)); y = .11 * k
        p.tube([(k * .10, y, zp - .25), (k * .24, y, zp + .60), (k * .30, y, zp + 1.60), (k * .10, y, zp + 2.75)], [(.28, .08), (.36, .08), (.27, .07), (.01, .012)], '#eef3ff', bas='#7f8cb8', haut=(0, 1, 0), n=10, sub=5)
        p.tube([(-k * .05, y - .05 * k, zp + .2), (-k * .06, y - .05 * k, zp + 1.5), (k * .06, y, zp + 2.6)], [(.07, .05), (.055, .045), (.008, .008)], '#c9a2ff', m='lueur', haut=(0, 1, 0), n=7, sub=4)
        [p.tour((k * .26, y - .09, zp + .7 + i * .42), [(.07, 0), (.06, .04), (.01, .05)], LI_O, rot=(pi / 2, 0, 0), n=10) for i in range(3)]
        p.tube([(k * .05, y, zp), (-k * .30, y, zp - .55), (-k * .55, y, zp - 1.05)], [.18, .15, .16], '#5a3a9a', bas='#2f1c60', n=11, sub=4); p.tube([(-k * .72 + cos(a) * .50, y, .58 + sin(a) * .48) for a in (i * pi / 10 for i in range(21))], [.145] * 21, '#7a4fc0', bas='#3a2468', n=10, sub=1)
        for i in range(5): a = -.6 - i * .45; p.tour((-k * .72 + cos(a) * .50, y, .58 + sin(a) * .48), [(.16, -.05), (.18, 0), (.16, .05)], CI_F, rot=(0, a + pi / 2, 0), n=10)
        L.append(p)
    c.tube([(-.55, -.30, zp - .42), (0, -.50, zp - .52), (.55, -.30, zp - .42), (.72, .25, zp - .60), (1.05, .60, zp - 1.10), (1.0, .85, zp - 1.7)], [(.15, .03)] * 5 + [(.16, .02)], '#ffd76a', bas='#c98a3a', haut=(0, 0, 1), n=7, sub=4); return L
def ci_marge(n): # un morceau de page de 3,4 m, dessus a 0, avec 1, 2 ou 3 boutons
    p = Piece(); p.bloc((0, 0, -.06), (3.4, 3.4, .12), LI_P, bas=LI_P2, biseau=.04, cuts=2); [p.bloc((d, e, -.18 - i * .11), (3.3, 3.3, .09), '#f1dfc4', bas=LI_P2, rot=(0, 0, r), biseau=.03, cuts=1) for i, (d, e, r) in enumerate(((.05, .03, .02), (-.05, .04, -.03), (.03, -.05, .03)))]
    p.boule((0, 0, -.9), (1.2, 1.2, .75), '#b9a0d8', bas='#5a4590', sub=3)
    for k in (-1, 1): p.bloc((k * 1.52, 0, .005), (.05, 3.0, .02), '#d86a78', biseau=.005, cuts=1)
    for i in range(n): x = (i - (n - 1) / 2) * .98; p.tour((x, 0, -.01), [(.40, 0), (.42, .05), (.36, .09), (.30, .07), (.01, .07)], LI_O, bas='#a8742a', n=22, m='lueur'); [p.tour((x + a, b, .055), [(.055, 0), (.01, .015)], '#5a2350', n=8) for a, b in ((.10, .10), (-.10, .10), (.10, -.10), (-.10, -.10))]
    return [p]
@modele
def marge1(): return ci_marge(1)
@modele
def marge2(): return ci_marge(2)
@modele
def marge3(): return ci_marge(3)
@modele
def couture(): # un point de couture au sol, 0,6 m
    p = Piece(); p.tube([(-.30, 0, .0), (-.18, 0, .05), (.18, 0, .05), (.30, 0, .0)], [.045, .055, .055, .045], '#c0608a', bas='#6a2f60', n=6, sub=2); return [p]
@modele
def dechirure(): # la page fendue : 14 m de long, des bords releves, la nuit dessous
    p = Piece(); g = random.Random(11); n = 15; X = [-7 + i for i in range(n)]; W = [0 if i in (0, n - 1) else .55 + .35 * (i % 2) + g.uniform(-.1, .15) for i in range(n)]
    for i in range(n - 1): p.bloc(((X[i] + X[i + 1]) / 2, 0, .0), (1.06, (W[i] + W[i + 1]), .03), '#1a0f3a', bas='#1a0f3a', biseau=.005, cuts=1); p.bloc(((X[i] + X[i + 1]) / 2, 0, .02), (1.0, (W[i] + W[i + 1]) * .5, .02), '#7a4ad8', m='lueur', biseau=.005, cuts=1)
    for k in (-1, 1):
        for i in range(n - 1): w = (W[i] + W[i + 1]) / 2; p.bloc(((X[i] + X[i + 1]) / 2, k * (w + .16), .10), (1.04, .42, .05), LI_P, bas=LI_P2, rot=(k * -.55, 0, g.uniform(-.22, .22)), biseau=.02, cuts=1)
    return [p]
