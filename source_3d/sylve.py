# Foret de Sylve, Sylverine et le Coeur de l'Arbre-Mere. Execute par decor.py (memes outils).
ECO, ECO2, ECO3 = '#9a6a4e', '#6b4438', '#4b3036'   # ecorce claire, ombre, creux
FE, FE2 = '#56c48a', '#1f7566'                      # feuillage de Sylve
def racines(p, n, r0, r1, h, ep, g, col=ECO, bas=ECO3, porte=0): # porte : demi-angle laisse libre devant
    for i in range(n):
        a = i / n * 2 * pi + g.uniform(-.2, .2) if not porte else -pi / 2 + porte + (i + .5) / n * (2 * pi - 2 * porte); R = r1 * g.uniform(.8, 1.15); p.tube([(cos(a) * r0 * .55, sin(a) * r0 * .55, h), (cos(a) * (r0 + R) * .5, sin(a) * (r0 + R) * .5, h * .32), (cos(a + .2) * R, sin(a + .2) * R, -.12)], [ep, ep * .72, ep * .25], col, bas=bas, n=8, sub=3)
def geant(gr, H, r, amas, col, bas, nc=26): # grand arbre de Sylve : tronc nu, racines, haute ramure
    p = Piece(); g = random.Random(gr); p.tube([(0, 0, -.3), (.15, .05, H * .25), (-.12, .1, H * .55), (.05, 0, H * .86)], [r * 1.25, r * .82, r * .66, r * .42], ECO, bas=ECO3, n=12, bruit=.05, freq=1.6); racines(p, 6, r * 1.2, r * 3.0, H * .10, r * .42, g)
    p.boule((r * .75, -.1, H * .34), (r * .32, r * .3, .28), ECO2, sub=2); p.tour((-r * .7, -r * .55, H * .22), [(.02, 0), (.34, .02), (.30, .10), (.02, .13)], '#ffcf8a', bas='#d98a5a', n=10); p.tour((-r * .6, -r * .72, H * .27), [(.02, 0), (.25, .02), (.22, .08), (.02, .10)], '#ffcf8a', bas='#d98a5a', n=10)
    for i, (x, y, z, q) in enumerate(amas): p.tube([(0, 0, H * .58), (x * .5, y * .5, H * .70), (x * .85, y * .85, z - .1)], [r * .30, r * .20, .08], ECO2, n=7, sub=2); p.boule((x, y, z), (q * .82, q * .82, q * .56), bas, sub=2, bruit=.14, freq=1.2); p.cartes((x, y, z), (q, q, q * .72), int(nc * q * q), .46, col, bas, gr=gr * 10 + i, centre=(0, 0, H * .66))
    return [p]
@modele
def geant1(): return geant(31, 11.5, .62, [(0, 0, 11.4, 2.0), (2.2, .5, 9.6, 1.7), (-2.0, .9, 9.9, 1.75), (.3, -2.1, 9.3, 1.65), (-.4, 2.2, 9.8, 1.6)], FE, FE2)
@modele
def geant2(): return geant(47, 14.0, .74, [(0, 0, 14, 1.9), (1.8, -.9, 12.4, 1.75), (-1.9, -.5, 12.0, 1.8), (.5, 2.0, 11.4, 1.7), (-.8, -2.0, 10.3, 1.4), (2.3, 1.3, 10.6, 1.4)], '#8fd66a', '#2c7d58')
@modele
def geant3(): return geant(59, 10.0, .55, [(0, 0, 10, 1.8), (1.9, .4, 8.6, 1.5), (-1.7, -.7, 8.7, 1.6), (0, 1.9, 8.2, 1.4), (.2, -1.9, 7.9, 1.3)], '#ffd36b', '#c9803f')   # arbre d'or
@modele
def fougere():
    p = Piece(); g = random.Random(8)
    for i in range(9):
        a = i * .70 + g.uniform(-.15, .15); l = g.uniform(.55, .85); h = g.uniform(.38, .62); P = [(0, 0, 0), (cos(a) * l * .4, sin(a) * l * .4, h), (cos(a) * l, sin(a) * l, h * .55)]; p.tube(P, [(.03, .012), (.13, .012), (.006, .006)], '#6fcf72', bas='#27845a', n=5, sub=3)
    return [p]
@modele
def champi_geant(): # champignon lanterne, 2,6 m
    p = Piece(); p.tube([(0, 0, -.1), (.10, 0, 1.0), (-.04, 0, 2.1)], [.32, .20, .22], '#f4e7d2', bas='#b99a9a', n=12, bruit=.02); p.tour((-.04, 0, 1.95), [(.18, .14), (1.25, 0), (1.32, .10), (1.05, .50), (.55, .80), (.04, .90)], '#5ac8e0', bas='#5a62d8', n=24)
    for i in range(9): a = i * 2.4; r = .3 + (i % 3) * .3; z = 2.0 + .86 * (1 - (r / 1.3) ** 2) ** .6; p.boule((cos(a) * r - .04, sin(a) * r, z + .02), (.13, .13, .06), '#d9fbff', m='lueur', sub=1)
    p.tour((-.04, 0, 1.98), [(.20, .03), (1.08, .0), (1.08, .02), (.2, .06)], '#bff6ff', n=24, m='lueur'); p.tube([(.55, .2, -.1), (.62, .25, .55)], [.11, .08], '#f4e7d2', n=8, sub=2); p.tour((.62, .25, .5), [(.05, .04), (.38, 0), (.33, .14), (.02, .28)], '#7fd8e8', bas='#6a70e0', n=16); return [p]
@modele
def lierre(): # rideau de lianes, 3 m
    p = Piece(); g = random.Random(6)
    for i in range(7):
        x = -1.2 + i * .4; l = g.uniform(1.4, 2.8); p.tube([(x, 0, 0), (x + .1, -.08, -l * .5), (x, 0, -l)], [.03, .025, .01], '#3f8f5a', n=5, sub=2)
        for q in range(int(l / .28)): p.boule((x + g.uniform(-.1, .1), -.06, -.2 - q * .28), (.12, .04, .10), ['#6fcf72', '#4fae72'][q % 2], rot=(0, g.uniform(-.6, .6), 0), sub=1)
    return [p]
# ---------------- objets a enigmes
@modele
def souche(): # souche creuse : porte bien le REBOND
    p = Piece(); g = random.Random(2); p.tour((0, 0, 0), [(1.02, 0), (.92, .12), (.84, .55), (.86, .92), (.80, 1.0)], ECO, bas=ECO3, n=18, bruit=.05, freq=2.5); p.tour((0, 0, .985), [(.78, 0), (.78, .02), (.70, .03)], '#ecc895', n=24); [p.tour((0, 0, 1.012), [(r, 0), (r + .03, .012), (r + .06, 0)], '#c4925f', n=20) for r in (.18, .36, .54)]; racines(p, 5, .9, 1.45, .30, .20, g); p.boule((-.55, .45, .98), (.32, .28, .10), MO, sub=2); return [p]
@modele
def tambour(): # grand champignon-tambour : il porte REBOND
    p = Piece(); p.tour((0, 0, 0), [(.9, 0), (.75, .2), (.62, .7), (.7, 1.15)], '#fff0dc', bas='#c9a0a8', n=20, bruit=.02); p.tour((0, 0, 1.0), [(.65, .12), (1.75, 0), (1.92, .16), (1.80, .44), (1.55, .60)], '#ff6f9a', bas='#c03a78', n=32); p.tour((0, 0, 1.55), [(1.56, .04), (1.50, .10), (.9, .16), (.02, .18)], '#ffd9ec', n=32)
    p.tour((0, 0, 1.70), [(.62, .0), (.70, .03), (.78, .0)], '#ff4f8b', m='lueur', n=28); [p.boule((cos(a) * 1.72, sin(a) * 1.72, 1.36), (.17, .17, .13), '#fff3d8', sub=2) for a in (i / 9 * 2 * pi for i in range(9))]; [p.tube([(cos(a) * .7, sin(a) * .7, .98), (cos(a) * 1.6, sin(a) * 1.6, 1.05)], [(.02, .05), (.02, .03)], '#ffc2d8', n=5, sub=1) for a in (i / 16 * 2 * pi for i in range(16))]; return [p]
@modele
def crache(): # plante qui crache des graines, bouche vers -Y
    p = Piece(); g = random.Random(1); racines(p, 5, .3, .95, .18, .14, g, '#4f9a5a', '#2a5f4a'); p.tube([(0, .25, 0), (0, .45, .55), (0, .20, 1.0)], [.16, .13, .15], '#5fb84e', bas='#2f7a4a', n=10)
    p.tour((0, .45, 1.05), [(.10, 0), (.42, .16), (.50, .46), (.38, .78), (.44, .92), (.40, .96)], '#ff9f4a', bas='#d8553a', rot=(pi / 2, 0, 0), n=20); p.tour((0, -.44, 1.05), [(.36, 0), (.30, .04), (.02, .03)], '#4a1f3a', rot=(pi / 2, 0, 0), n=20)
    for i in range(6): a = i / 6 * 2 * pi; p.tube([(cos(a) * .38, -.40, 1.05 + sin(a) * .38), (cos(a) * .62, -.52, 1.05 + sin(a) * .62), (cos(a) * .74, -.38, 1.05 + sin(a) * .74)], [(.12, .04), (.10, .03), (.01, .01)], '#ffd36b', bas='#ff8a4a', haut=(cos(a), 0, sin(a)), n=8, sub=2)
    for k in (-1, 1): p.boule((k * .27, .02, 1.42), (.10, .08, .12), '#fffdf4', sub=2); p.boule((k * .27, -.05, 1.43), (.05, .04, .07), '#2a1240', sub=1)
    return [p]
@modele
def noyau(): p = Piece(); p.boule((0, 0, 0), (.20, .20, .24), '#ffb84a', bas='#c8602a', sub=2); [p.tube([(cos(a) * .15, sin(a) * .15, 0), (cos(a) * .32, sin(a) * .32, .02)], [.05, .003], '#fff0c8', n=5, sub=1) for a in (i * pi / 3 for i in range(6))]; p.boule((0, 0, 0), (.22, .22, .10), '#ff7a3a', m='lueur', sub=2); return [p]
@modele
def cloche(): # clochette de seve sur sa crosse
    p = Piece(); p.tube([(0, .5, 0), (0, .62, 1.3), (0, .35, 2.25), (0, -.05, 2.15)], [.12, .09, .07, .04], '#5fb84e', bas='#2f7a4a', n=9); c = Piece('fleur', (0, -.05, 2.15)); c.tour((0, -.05, 1.35), [(.56, 0), (.48, .06), (.36, .40), (.26, .68), (.06, .80)], '#bfe6ff', bas='#7a8cff', n=18); c.tour((0, -.05, 1.34), [(.50, .02), (.44, .06), (.02, .10)], '#3a3f8f', n=18); c.boule((0, -.05, 1.36), .13, '#ffe27a', m='lueur', sub=2)
    [c.tube([(cos(a) * .5, -.05 + sin(a) * .5, 1.40), (cos(a) * .68, -.05 + sin(a) * .68, 1.28)], [(.14, .03), (.01, .01)], '#d9f0ff', n=6, sub=2) for a in (i / 6 * 2 * pi for i in range(6))]; return [p, c]
@modele
def bascule(): # racine-levier, 7 m, pivot a l'origine ; le socle est a part
    p = Piece('levier', (0, 0, .75)); p.bloc((0, 0, .78), (7.0, 1.5, .20), '#d99a56', bas='#9c5f35', biseau=.05, cuts=5); [p.bloc((x, 0, .78), (.22, 1.62, .30), '#9c5f35', biseau=.05) for x in (-3.2, 0, 3.2)]; p.tour((-2.5, 0, .88), [(.62, 0), (.62, .02), (.5, .04)], '#ff9c3a', m='lueur', n=24); p.tour((2.5, 0, .88), [(.62, 0), (.62, .02), (.5, .04)], '#ff6fae', m='lueur', n=24)
    s = Piece('socle'); s.tube([(0, -1.0, .35), (0, 1.0, .35)], [.42, .42], ECO, bas=ECO3, n=14); g = random.Random(4); racines(s, 6, .4, 1.3, .4, .2, g); return [s, p]
@modele
def porte_racine(): # porte de racines tressees 4 x 4,6 ; deux noeuds de seve
    p = Piece(); g = random.Random(9)
    for i in range(9): x = -1.9 + i * .475; p.tube([(x, g.uniform(-.1, .1), -.1), (x + g.uniform(-.35, .35), g.uniform(-.22, .22), 1.6), (x + g.uniform(-.35, .35), g.uniform(-.22, .22), 3.0), (x * .9, 0, 4.7)], [.26, .22, .20, .24], [ECO, ECO2][i % 2], bas=ECO3, n=8, sub=3, bruit=.02)
    for z in (1.1, 2.4, 3.6): p.tube([(-2.0, -.2, z), (0, -.38, z + .25), (2.0, -.2, z - .1)], [.13, .15, .12], ECO2, n=7, sub=3)
    for k in (-1, 1): p.tour((k * .75, -.45, 2.5), [(.40, 0), (.42, .05), (.32, .10)], '#d9b27a', rot=(pi / 2, 0, 0), n=18); c = None
    return [p] + [(lambda c: (c.boule((k * .75, -.56, 2.5), (.26, .12, .26), '#7affc0', m='lueur', sub=2), c)[1])(Piece('seve' + n, (k * .75, -.56, 2.5))) for k, n in ((-1, 'G'), (1, 'D'))]
@modele
def seve(): # coeur de seve a eveiller
    p = Piece(); g = random.Random(3); racines(p, 6, .4, 1.1, .5, .18, g); p.tour((0, 0, .2), [(.5, 0), (.42, .3), (.55, .62), (.62, .72), (.5, .74)], ECO, bas=ECO3, n=14); c = Piece('goutte', (0, 0, 1.4)); c.tour((0, 0, .95), [(.02, 0), (.28, .16), (.34, .38), (.20, .70), (.02, 1.0)], '#7affc0', bas='#2fd0a0', m='lueur', n=16); return [p, c]
@modele
def paroi(): # pan d'ecorce interieure, 3 m x 8 m
    p = Piece(); g = random.Random(12)
    for i in range(6): x = -1.5 + i * .6; p.tube([(x, 0, -.4), (x + g.uniform(-.2, .2), g.uniform(-.2, .25), 2.6), (x + g.uniform(-.25, .25), g.uniform(-.1, .3), 5.4), (x, .3, 8.4)], [(.42, .34), (.36, .3), (.38, .3), (.44, .3)], [ECO2, '#7d5242', '#5a3a3a'][i % 3], bas=ECO3, n=7, sub=2, bruit=.03)
    p.tube([(-1.4, -.2, .2), (-.3, -.42, 1.8), (.9, -.2, 4.2), (1.3, -.1, 6.5)], [.14, .11, .09, .05], '#4f9a6a', n=6, sub=3); [p.boule((-1.2 + i * .5, -.42 + .05 * (i % 2), .7 + i * .95), (.13, .05, .11), '#6fcf8a', sub=1) for i in range(5)]; return [p]
@modele
def arche_racine(): # passage, 5 m
    p = Piece(); g = random.Random(5)
    for k in range(3): r = 2.5 + k * .28; p.tube([(-r - .2, k * .3 - .3, -.3), (-r, k * .3 - .3, 1.8), (-r * .62, k * .3 - .3, 3.7), (0, k * .3 - .3, 4.5 + k * .15), (r * .62, k * .3 - .3, 3.7), (r, k * .3 - .3, 1.8), (r + .2, k * .3 - .3, -.3)], [.40, .32, .28, .27, .28, .32, .40], [ECO, ECO2, ECO][k], bas=ECO3, n=8, sub=3, bruit=.04)
    [p.boule((g.uniform(-2, 2), -.5, 4.2 - abs(g.uniform(0, .6))), (.16, .16, .13), '#bfe6ff', m='lueur', sub=1) for _ in range(5)]; p.boule((0, 0, 4.85), (1.2, .55, .22), MO, sub=3, bruit=.05, freq=4); return [p]
@modele
def pont(): # pont-levis, 9,4 m vers +X, pivot a l'origine
    p = Piece(); [p.bloc((.35 + i * .62, 0, 0), (.56, 3.0, .16), ['#c98d4e', '#b87840', '#d3a060'][i % 3], biseau=.04, cuts=1) for i in range(15)]; [p.tube([(0, y, -.14), (9.4, y, -.14)], [.12, .12], ECO2, n=7, sub=1) for y in (-1.2, 1.2)]
    for y in (-1.45, 1.45): [p.tube([(x, y, 0), (x, y, .95)], [.07, .06], ECO, n=7, sub=1) for x in (.6, 3.3, 6.0, 8.8)]; p.tube([(.6, y, .92), (2, y, .72), (3.3, y, .92), (4.6, y, .72), (6, y, .92), (7.4, y, .72), (8.8, y, .92)], [.035] * 7, '#ffe3b0', n=5, sub=2)
    return [p]
@modele
def treuil(): # mat du contrepoids
    p = Piece(); g = random.Random(3); p.tube([(0, 0, -.2), (0, 0, 4.3)], [.22, .16], ECO, bas=ECO3, n=10, sub=2); racines(p, 5, .25, .9, .35, .14, g); p.tube([(0, 0, 4.1), (1.5, 0, 4.35)], [.12, .09], ECO2, n=8, sub=2); p.tour((1.45, -.12, 4.2), [(.24, 0), (.26, .05), (.26, .19), (.22, .24)], '#ffcb52', rot=(-pi / 2, 0, 0), n=16); p.tube([(0, 0, 3.0), (.8, 0, 4.1)], [.08, .07], ECO2, n=7, sub=1); return [p]
# ---------------- Sylverine
def toit_feuille(p, x, y, z, r, h, col, bas, n=11): # grandes feuilles qui se recouvrent
    for et in range(3):
        k = 1 - et * .28
        for i in range(n - et * 2): a = i / (n - et * 2) * 2 * pi + et * .3; p.tube([(x + cos(a) * r * .15 * k, y + sin(a) * r * .15 * k, z + h * (.55 + et * .16)), (x + cos(a) * r * .62 * k, y + sin(a) * r * .62 * k, z + h * (.42 + et * .13)), (x + cos(a) * r * k, y + sin(a) * r * k, z + h * (.02 + et * .15))], [(.12, .04), (r * .27 * k, .05), (.02, .02)], [col, bas][(i + et) % 2], haut=(0, 0, 1), n=8, sub=3)
    p.tube([(x, y, z + h * .7), (x, y, z + h * 1.05), (x + .15, y, z + h * 1.25)], [.14, .06, .02], bas, n=8); p.boule((x + .18, y, z + h * 1.28), .11, '#ffe08a', m='lueur', sub=2)
def ronde(p, r, h, mur, porte): # corps de maison elfe
    p.tour((0, 0, 0), [(r * 1.12, 0), (r * 1.10, .22), (r, .30), (r * 1.05, h * .5), (r * .96, h)], mur, bas='#d8b89a', n=24, bruit=.02); [p.tube([(cos(a) * r * 1.04, sin(a) * r * 1.04, 0), (cos(a) * r * 1.09, sin(a) * r * 1.09, h * .5), (cos(a) * r * .98, sin(a) * r * .98, h + .1)], [.13, .10, .12], ECO, bas=ECO3, n=7, sub=2) for a in (i / 7 * 2 * pi + .45 - pi / 2 for i in range(7))]
    porteb(p, 0, -r * 1.04, porte); p.tour((0, -r * 1.08, 1.0), [(.66, 0), (.70, .02), (.70, .10), (.62, .12)], ECO, rot=(pi / 2, 0, 0), n=20) if False else None
    for a in (-.95, .95): x, y = sin(a) * r * 1.05, -cos(a) * r * 1.05; p.tour((x, y, 1.55), [(.40, 0), (.42, .03), (.42, .10), (.34, .12)], ECO, rot=(pi / 2, 0, a), n=16); p.tour((x + sin(a) * .06, y - cos(a) * .06, 1.55), [(.32, 0), (.32, .06), (.02, .08)], '#ffe59a', rot=(pi / 2, 0, a), m='lueur', n=16)
@modele
def maison_elfe(): p = Piece(); ronde(p, 1.75, 2.5, '#fff1dc', '#3f9f8a'); toit_feuille(p, 0, 0, 2.35, 2.75, 2.2, '#5fc98a', '#2f8f72'); p.boule((-1.6, 1.2, .3), (.5, .5, .4), '#4fae72', sub=2); return [p]
@modele
def maison_elfe2(): p = Piece(); ronde(p, 2.1, 2.7, '#ffe9d0', '#d8703f'); toit_feuille(p, 0, 0, 2.5, 3.2, 2.4, '#ffc25a', '#e0863f', 12); p.tube([(1.2, 1.0, 3.2), (1.35, 1.05, 4.6)], [.2, .16], ECO2, n=9, sub=1); return [p]
@modele
def halle(): # la maison d'Elowen, dans une souche geante
    p = Piece(); g = random.Random(7); p.tour((0, 0, 0), [(3.6, 0), (3.2, .5), (2.9, 2.2), (3.0, 4.0), (2.8, 4.5)], ECO, bas=ECO3, n=28, bruit=.12, freq=1.1); racines(p, 9, 3.2, 5.0, 1.0, .55, g, porte=.55); toit_feuille(p, 0, 0, 4.2, 4.6, 3.0, '#6fd6a0', '#2f8f82', 13)
    porteb(p, 0, -3.18, '#3f7fc9'); p.tube([(-1.1, -3.3, 0), (-1.0, -3.45, 1.7), (0, -3.5, 2.7), (1.0, -3.45, 1.7), (1.1, -3.3, 0)], [.20, .17, .16, .17, .20], ECO2, n=8)
    for a in (-1.0, -.55, .55, 1.0): x, y = sin(a) * 3.02, -cos(a) * 3.02; p.tour((x, y, 2.9), [(.46, 0), (.48, .03), (.48, .12), (.38, .14)], ECO2, rot=(pi / 2, 0, a), n=16); p.tour((x + sin(a) * .07, y - cos(a) * .07, 2.9), [(.36, 0), (.36, .07), (.02, .09)], '#ffe59a', rot=(pi / 2, 0, a), m='lueur', n=16)
    p.boule((2.4, -2.2, .5), (.6, .6, .45), '#4fae72', sub=2); return [p]
@modele
def lampion(): # fleur-lanterne des elfes
    p = Piece(); p.tube([(0, 0, -.2), (.05, 0, 1.4), (.28, 0, 2.25), (.62, 0, 2.2)], [.09, .06, .045, .025], '#4f9a6a', bas='#2a5f4a', n=8); p.tour((.62, 0, 1.62), [(.02, 0), (.20, .08), (.24, .28), (.14, .48), (.03, .56)], '#ffd98a', bas='#ff9f6a', m='lueur', n=14); [p.tube([(.62, 0, 2.18), (.62 + cos(a) * .2, sin(a) * .2, 2.05), (.62 + cos(a) * .30, sin(a) * .30, 1.80)], [(.03, .01), (.09, .015), (.005, .005)], '#5fc98a', n=6, sub=2) for a in (i / 5 * 2 * pi for i in range(5))]; return [p]
@modele
def comptoir(): # l'etal de Tilia
    p = Piece(); p.bloc((0, 0, .48), (2.4, .85, .96), '#b9855a', bas=ECO2, biseau=.08); p.bloc((0, 0, 1.0), (2.7, 1.1, .12), '#e3b67a', biseau=.05); [p.tube([(x, .4, 0), (x * 1.05, .45, 2.5)], [.09, .07], ECO, n=8, sub=1) for x in (-1.2, 1.2)]; [p.tube([(-1.5 + i * .5, .75, 2.75), (-1.5 + i * .5, 0, 2.68), (-1.5 + i * .5, -.95, 2.12)], [(.10, .03), (.33, .04), (.03, .02)], ['#5fc98a', '#ffd36b'][i % 2], n=8, sub=3) for i in range(7)]
    g = random.Random(4); [(p.tour((-.95 + i * .42, -.05 + .12 * (i % 2), 1.06), [(.09, 0), (.13, .05), (.12, .20), (.05, .26), (.06, .32)], ['#7affc0', '#ff9fc0', '#ffd36b', '#8fb4ff', '#c98aff'][i], n=10)) for i in range(5)]; return [p]
@modele
def panneau(): p = Piece(); p.tube([(0, 0, -.2), (0, 0, 1.75)], [.08, .07], ECO, bas=ECO3, n=8, sub=1); p.bloc((.12, -.08, 1.45), (1.05, .08, .32), '#e3b67a', bas='#b9855a', rot=(0, .06, 0), biseau=.03); p.bloc((-.10, -.08, 1.05), (.9, .08, .28), '#d99a56', bas='#a86a3a', rot=(0, -.08, 0), biseau=.03); p.boule((0, 0, 1.8), (.13, .13, .08), MO, sub=2); return [p]
@modele
def arbre_mere(): # l'Arbre-Mere : la porte du donjon est dans son pied
    p = Piece(); g = random.Random(77); p.tube([(0, 0, -1), (.4, .3, 6), (-.5, .8, 14), (.2, .5, 23)], [6.4, 4.4, 3.6, 2.6], ECO, bas=ECO3, n=28, bruit=.35, freq=.45); racines(p, 10, 5.8, 10.5, 3.2, 1.5, g, porte=.62)
    for i, (x, y, z, q) in enumerate(((0, 0, 28, 6), (7, 2, 24, 5), (-7, 3, 25, 5.2), (1, -6.5, 24, 4.8), (0, 8, 25, 5), (5.5, -5, 27, 4), (-5.5, -4.5, 27.5, 4.2))): p.tube([(0, .5, 17), (x * .5, y * .5, 20), (x * .85, y * .85, z - 1)], [1.4, 1.0, .5], ECO2, n=9, sub=3); p.boule((x, y, z), (q * .86, q * .86, q * .56), FE2, sub=3, bruit=.5, freq=.4); p.cartes((x, y, z), (q, q, q * .68), int(9 * q * q), 1.05, '#8fe6b0', FE2, gr=300 + i, centre=(0, 0, 22))
    p.tube([(-1.9, -5.9, -.3), (-1.8, -6.5, 2.4), (0, -6.6, 4.5), (1.8, -6.5, 2.4), (1.9, -5.9, -.3)], [.55, .45, .42, .45, .55], '#b98a62', bas=ECO3, n=10, bruit=.04); p.tour((0, -5.2, 1.6), [(1.95, 0), (1.95, 1.0), (.02, 1.02)], '#1c1236', rot=(pi / 2, 0, 0), n=24, ech=(1, 1.25))
    [p.boule((cos(a) * 2.2, -6.9, 2.0 + sin(a) * 2.6), (.16, .12, .16), '#7affc0', m='lueur', sub=1) for a in (.35, .8, 1.25, 1.9, 2.35, 2.8)]
    for i in range(16): a = i * .9; r = 4 + (i % 4) * 1.4; z = 17 + (i % 3) * 1.6; p.tube([(cos(a) * r, sin(a) * r, 23), (cos(a) * r, sin(a) * r, z)], [.03, .03], '#3f8f5a', n=4, sub=1); p.boule((cos(a) * r, sin(a) * r, z), (.32, .32, .42), ['#7affc0', '#ffe08a'][i % 2], m='lueur', sub=1)
    return [p]
@modele
def tunnel_nain(): # l'entree des mines, eboulee
    p = Piece(); [p.bloc((k * 2.2, 0, 1.7), (.9, 1.2, 3.4), PI2, bas=PI3, biseau=.12) for k in (-1, 1)]; p.bloc((0, 0, 3.75), (5.6, 1.4, .9), PI, bas=PI2, biseau=.14); p.tour((0, -.7, 3.75), [(.40, 0), (.44, .04), (.44, .10), (.34, .14)], '#ffb84a', rot=(pi / 2, 0, 0), n=6, carre=1); p.tour((0, .3, 1.6), [(2.0, 0), (2.0, .4), (.02, .42)], '#17102a', rot=(pi / 2, 0, 0), n=20)
    g = random.Random(2); [p.boule((k * g.uniform(1.75, 2.3), -.9 + g.uniform(-.3, .2), .15 + i * .1), g.uniform(.3, .5), '#8a7f90', bas='#4e4560', sub=2, bruit=.14, freq=1.4) for k in (-1, 1) for i in range(3)]; return [p]
# ---------------- a ramasser, a trouver
@modele
def bolet(): # champignon des lucioles
    p = Piece(); [(p.tube([(x, y, 0), (x * 1.1, y, h)], [.07, .05], '#f4f0ff', n=8, sub=2), p.tour((x * 1.1, y, h - .02), [(.04, .02), (.19, 0), (.17, .07), (.09, .15), (.01, .18)], '#8fb4ff', bas='#5a50d8', m='lueur', n=14)) for x, y, h in ((0, 0, .42), (.2, .08, .28), (-.16, .12, .24))]; return [p]
@modele
def resine(): # larme d'ambre sur sa racine
    p = Piece(); p.tube([(-.45, .1, -.1), (-.1, 0, .32), (.35, .05, .45), (.55, .1, -.1)], [.13, .15, .13, .08], ECO, bas=ECO3, n=8); p.tour((.05, -.04, .28), [(.02, 0), (.16, .10), (.19, .24), (.11, .44), (.01, .58)], '#ffb52e', bas='#ff7a2a', m='lueur', n=12); p.boule((.32, -.06, .46), (.09, .08, .12), '#ffc95a', m='lueur', sub=2); return [p]
@modele
def cerf_volant():
    p = Piece(); vs = [p.bm.verts.new(c) for c in ((0, 0, .75), (.5, 0, .15), (0, 0, -.75), (-.5, 0, .15), (0, -.12, .15))]; [p.bm.faces.new([vs[a], vs[b], vs[4]]) for a, b in ((0, 1), (1, 2), (2, 3), (3, 0))]; [p.bm.faces.new([vs[b], vs[a], vs[4]]) for a, b in ((0, 1), (1, 2), (2, 3), (3, 0))] if False else None; p.fin(vs, '#ff7a5a', bas='#ffd36b'); p.tube([(0, .01, .75), (0, .01, -.75)], [.02, .02], ECO, n=5, sub=1); p.tube([(-.5, .01, .15), (.5, .01, .15)], [.02, .02], ECO, n=5, sub=1)
    p.tube([(0, 0, -.75), (.2, 0, -1.1), (-.1, 0, -1.4), (.15, 0, -1.8)], [.015] * 4, '#fff3dc', n=4); [p.boule((x, 0, z), (.11, .03, .05), c, sub=1) for x, z, c in ((.16, -1.05, '#7fd4ff'), (-.06, -1.36, '#ffd36b'), (.12, -1.72, '#8fe6a0'))]; return [p]
@modele
def colis(): p = Piece(); p.bloc((0, 0, .22), (.55, .42, .42), '#d9b27a', bas='#a9793f', biseau=.05); p.bloc((0, 0, .22), (.58, .08, .45), '#b85ad6', biseau=.02); p.bloc((0, 0, .22), (.08, .45, .45), '#b85ad6', biseau=.02); [p.tube([(0, 0, .44), (k * .16, 0, .60), (k * .05, 0, .46)], [(.03, .02), (.06, .02), (.02, .02)], '#d98af0', n=6, sub=3) for k in (-1, 1)]; return [p]
# ---------------- creatures
@modele
def bogue(): # chataigne d'encre qui roule
    p = Piece(); p.boule((0, 0, .42), (.36, .36, .36), '#6a4a2a', bas='#3a2430', sub=3)
    for i in range(74):
        z = 1 - 2 * (i + .5) / 74; a = i * 2.39996; d = V((cos(a) * math.sqrt(1 - z * z), sin(a) * math.sqrt(1 - z * z), z))
        if d.y < -.72 and abs(d.x) < .62 and d.z > -.5: continue
        c = V((0, 0, .42)); p.tube([c + d * .30, c + d * .58], [.055, .004], '#b9d45a', bas='#6a8f3a', n=5, sub=1)
    p.boule((0, -.20, .42), (.27, .20, .25), '#ffe3b8', sub=3)
    for k in (-1, 1): p.boule((k * .10, -.385, .47), (.052, .03, .07), '#3a1450', sub=2); p.boule((k * .10 - .012, -.41, .495), .014, '#ffffff', m='lueur', sub=1); p.tube([(k * .03, -.39, .56), (k * .17, -.35, .61)], [.014, .012], '#5a3a1a', n=5, sub=1); p.boule((k * .16, -.10, .05), (.10, .13, .06), '#8a5638', sub=2)
    p.tube([(-.05, -.395, .33), (0, -.40, .315), (.05, -.395, .33)], [.010] * 3, '#5a3a1a', n=5, sub=1); return [p]
@modele
def noctuelle(): # papillon de nuit, crache de l'encre. Ailes separees
    c = Piece('corps', (0, 0, 0)); c.boule((0, 0, 0), (.20, .22, .24), '#8f7ad8', bas='#4a3a9a', sub=3); c.boule((0, .20, -.18), (.15, .26, .15), '#5a48b0', bas='#2f2470', sub=3); c.tour((0, -.02, .10), [(.16, 0), (.27, .05), (.24, .13), (.12, .16)], '#efe6ff', n=16)
    for k in (-1, 1): c.boule((k * .10, -.17, .04), (.085, .06, .10), '#ff8fc4', m='lueur', sub=2); c.boule((k * .10, -.225, .04), (.035, .02, .055), '#2a1240', sub=1); c.tube([(k * .06, -.05, .22), (k * .16, -.12, .42), (k * .30, -.10, .50)], [.018, .016, .03], '#c9b8ff', n=6); 
    L = [c]
    for k, n in ((1, 'G'), (-1, 'D')):
        a = Piece('aile' + n, (k * .14, .05, .06)); vs = a.boule((k * .56, .06, .18), (.46, .03, .34), '#b79bff', bas='#6a50d0', rot=(0, k * -.35, 0), sub=3); a.boule((k * .44, .08, -.20), (.30, .028, .24), '#8f7ad8', bas='#4a3a9a', rot=(0, k * .5, 0), sub=2); a.boule((k * .62, .02, .22), (.14, .03, .14), '#ffe08a', m='lueur', sub=2); a.boule((k * .62, -.005, .22), (.06, .03, .07), '#3a2470', sub=1); L.append(a)
    return L
@modele
def souchard(): # vieille souche en colere. Pieces : corps, brasG, brasD, piedG, piedD
    c = Piece('corps', (0, 0, .55)); g = random.Random(5); c.tour((0, 0, .45), [(.62, 0), (.74, .2), (.70, .9), (.78, 1.25), (.70, 1.32)], ECO, bas=ECO3, n=18, bruit=.06, freq=2.2); c.tour((0, 0, 1.75), [(.68, 0), (.66, .03), (.02, .05)], '#ecc895', n=20); [c.tour((0, 0, 1.795), [(r, 0), (r + .03, .012), (r + .06, 0)], '#c4925f', n=16) for r in (.2, .4)]
    c.tube([(.35, .2, 1.7), (.5, .3, 2.2), (.8, .25, 2.5)], [.12, .08, .03], ECO2, n=7); [c.boule((.8 + q * .1, .25, 2.5 + .1 * (q % 2)), (.16, .05, .11), '#8fd66a', sub=1) for q in (-1, 0, 1)]; c.boule((-.35, .3, 1.78), (.36, .3, .13), MO, sub=2)
    for k in (-1, 1): c.boule((k * .27, -.66, 1.28), (.16, .10, .13), '#1c1236', sub=2); c.boule((k * .27, -.735, 1.28), (.075, .04, .065), '#ff4f7b', m='lueur', sub=2); c.tube([(k * .08, -.74, 1.40), (k * .44, -.66, 1.54)], [.055, .045], ECO3, n=6, sub=1)
    c.boule((0, -.68, .88), (.30, .10, .15), '#1c1236', sub=2); [c.tube([(x, -.75, .99), (x, -.77, .88)], [.05, .008], '#f3ead4', n=5, sub=1) for x in (-.15, 0, .15)]; L = [c]
    for k, n in ((1, 'G'), (-1, 'D')):
        b = Piece('bras' + n, (k * .72, 0, 1.35)); b.tube([(k * .68, 0, 1.35), (k * 1.10, -.05, 1.1), (k * 1.20, -.20, .62)], [.15, .13, .19], ECO, bas=ECO2, n=9, bruit=.02); b.boule((k * 1.22, -.22, .50), (.28, .28, .25), ECO2, bas=ECO3, sub=2, bruit=.05); [b.tube([(k * 1.22 + q * .12, -.35, .42), (k * 1.22 + q * .15, -.55, .30)], [.07, .02], ECO, n=6, sub=1) for q in (-1, 0, 1)]
        j = Piece('pied' + n, (k * .35, 0, .5)); j.tube([(k * .35, 0, .6), (k * .42, 0, .1)], [.22, .26], ECO2, bas=ECO3, n=9, sub=2); [j.tube([(k * .42, 0, .12), (k * .42 + cos(a) * .42, sin(a) * .42, .02)], [.12, .03], ECO2, n=6, sub=1) for a in (-2.4, -1.57, -.7)]; L += [b, j]
    return L
@modele
def ronce(): # la Reine-Ronce : socle, bulbe, coeur, six petales
    s = Piece('socle'); g = random.Random(21); racines(s, 10, 1.4, 3.6, 1.0, .5, g, '#5a3a78', '#24134e'); s.tour((0, 0, 0), [(1.7, 0), (1.5, .4), (1.05, 1.1), (.85, 1.7)], '#4f3a78', bas='#24134e', n=20, bruit=.08); [s.tube([(cos(a) * 1.4, sin(a) * 1.4, .5), (cos(a) * 1.9, sin(a) * 1.9, .9)], [.12, .01], '#ffe3b8', n=5, sub=1) for a in (i * .7 for i in range(9))]
    c = Piece('coeur', (0, 0, 2.6)); c.boule((0, 0, 2.6), (.62, .62, .72), '#ff5f8f', m='lueur', sub=3); c.boule((0, 0, 1.9), (.9, .9, .35), '#8f3a78', bas='#4a2060', sub=3); [c.tube([(cos(a) * .4, sin(a) * .4, 3.1), (cos(a) * .7, sin(a) * .7, 3.6)], [.05, .08], '#ffe27a', m='lueur', n=6, sub=1) for a in (i / 7 * 2 * pi for i in range(7))]; L = [s, c]
    for i in range(6):
        a = i / 6 * 2 * pi; u = V((cos(a), sin(a), 0)); q = Piece(f'petale{i}', u * .75 + V((0, 0, 1.75))); q.tube([u * .7 + V((0, 0, 1.7)), u * 1.35 + V((0, 0, 2.5)), u * 1.05 + V((0, 0, 3.4)), u * .15 + V((0, 0, 4.1))], [(.40, .10), (.78, .12), (.62, .10), (.04, .04)], '#d8407f', bas='#5a2a78', haut=tuple(u), n=12, sub=4); q.tube([u * 1.5 + V((0, 0, 2.5)), u * 1.18 + V((0, 0, 3.4)), u * .25 + V((0, 0, 4.05))], [.05, .05, .02], '#ff9fc0', n=5); L.append(q)
    return L
@modele
def liane(): # fouet de la Reine, couche vers +X, 7 m
    p = Piece(); p.tube([(0, 0, .1), (1.6, .1, .45), (3.6, -.1, .40), (5.6, .1, .30), (7.0, 0, .12)], [.42, .38, .32, .22, .04], '#5a3a78', bas='#2f1c52', n=9); [p.tube([(x, y * .25, .5), (x + .1, y * .62, .85)], [.10, .008], '#ffe3b8', n=5, sub=1) for x, y in ((.8, 1), (1.6, -1), (2.5, 1), (3.3, -1), (4.2, 1), (5.0, -1), (5.8, 1))]; return [p]
# ---------------- la Lame de seve, et l'atelier du grand-pere (cinematique)
@modele
def epee_seve(): # Lame de seve : bois vivant et ambre, courbe comme une feuille
    p = Piece(); p.tube([(0, .13, 0), (0, -.05, 0)], [.019, .022], '#6b4438', n=10); p.boule((0, .15, 0), .034, '#ffb84a', m='lueur', sub=2); p.tube([(0, -.02, -.15), (0, -.09, -.08), (0, -.06, 0), (0, -.09, .08), (0, -.02, .15)], [(.004, .004), (.020, .024), (.028, .034), (.020, .024), (.004, .004)], '#4fae72', haut=(1, 0, 0), n=10)
    p.tube([(0, -.07, 0), (0, -.30, .035), (0, -.62, .02), (0, -.96, -.06)], [(.045, .014), (.085, .015), (.070, .013), (.004, .003)], '#ffd98a', bas='#e08a3a', haut=(1, 0, 0), n=8); p.tube([(0, -.10, .005), (0, -.40, .032), (0, -.78, -.012)], [(.014, .018), (.016, .018), (.004, .010)], '#7affc0', m='lueur', haut=(1, 0, 0), n=8); return [p]
BO, BO2, MU = '#b8794a', '#7a4a35', '#8b86b8'
@modele
def atelier(): # 6 x 5 m, haut de 2,9 ; la fenetre est au fond (+Y), la porte a droite
    p = Piece(); g = random.Random(12); [p.bloc((-2.7 + i * .6, 0, -.05), (.58, 5.0, .1), ['#a06a44', '#94603c', '#aa7450'][i % 3], biseau=.01) for i in range(10)]
    p.bloc((-3.05, 0, 1.45), (.1, 5.1, 2.9), MU, bas='#5f5a8c'); p.bloc((3.05, 0, 1.45), (.1, 5.1, 2.9), MU, bas='#5f5a8c'); p.bloc((0, -2.55, 1.45), (6.1, .1, 2.9), MU, bas='#5f5a8c'); p.bloc((0, 0, 2.95), (6.1, 5.1, .1), '#6a5a78')
    p.bloc((-2.0, 2.55, 1.45), (2.1, .1, 2.9), MU, bas='#5f5a8c'); p.bloc((2.0, 2.55, 1.45), (2.1, .1, 2.9), MU, bas='#5f5a8c'); p.bloc((0, 2.55, .52), (2.0, .1, 1.04), MU, bas='#5f5a8c'); p.bloc((0, 2.55, 2.65), (2.0, .1, .5), MU); [p.bloc((x, 0, 2.82), (.16, 5.0, .18), BO2, biseau=.02) for x in (-2, 0, 2)]; [p.bloc((x, 2.46, .10), (.05, .06, .2), BO2) for x in (-2.9, 2.9)]
    # la nuit derriere la vitre : ville, pluie, une lune entiere
    p.bloc((0, 3.3, 1.7), (4.6, .05, 3.2), '#1f2a5c', m='lueur'); p.tour((.45, 3.26, 2.05), [(.01, 0), (.20, .01), (.20, .02), (.01, .03)], '#fff6d8', rot=(pi / 2, 0, 0), n=28, m='lueur')
    for i in range(9):
        x = -2 + i * .5; h = g.uniform(.5, 1.05); p.bloc((x, 3.2, .8 + h / 2), (.42, .06, h), '#141a3e'); [p.bloc((x + u, 3.15, .95 + v * .2), (.06, .03, .09), '#ffd27a', m='lueur') for u in (-.1, .1) for v in range(int(h / .22)) if g.random() < .6]
    for x in (-1.0, 0, 1.0): p.bloc((x, 2.5, 1.72), (.08 if x else .05, .14, 1.4), BO2, biseau=.015)
    for z in (1.04, 1.72, 2.4): p.bloc((0, 2.5, z), (2.1, .16 if z != 1.72 else .10, .07), BO2, biseau=.015)
    for k in (-1, 1): p.tube([(k * 1.18, 2.42, 2.55), (k * 1.15, 2.38, 1.7), (k * 1.25, 2.42, .75)], [(.24, .06), (.16, .06), (.24, .07)], '#c8505a', bas='#8a2f4a', haut=(0, 1, 0), n=10)
    p.tube([(-1.5, 2.38, 2.58), (1.5, 2.38, 2.58)], [.025, .025], '#ffcb52', n=8)
    # etabli, tabouret, outils
    p.bloc((0, 1.55, .76), (2.1, .9, .08), BO, bas=BO2, biseau=.025); [p.bloc((x, y, .37), (.09, .09, .74), BO2, biseau=.02) for x in (-.95, .95) for y in (1.2, 1.9)]; p.bloc((.6, 1.55, .60), (.7, .75, .22), BO, biseau=.02); [p.boule((x, 1.15, .60), .03, '#ffcb52', sub=1) for x in (.45, .75)]
    p.tour((1.25, .55, .50), [(.02, 0), (.21, 0), (.21, .05), (.02, .06)], BO, n=20); [p.tube([(1.25 + cos(a) * .12, .55 + sin(a) * .12, .5), (1.25 + cos(a) * .2, .55 + sin(a) * .2, 0)], [.02, .018], BO2, n=6) for a in (.5, 2.1, 3.7, 5.2)]
    p.tour((.72, 1.72, .80), [(.13, 0), (.12, .03), (.03, .05)], '#3f8f7a', n=20); p.tube([(.72, 1.72, .84), (.80, 1.75, 1.10), (.66, 1.66, 1.30)], [.014, .014, .014], '#ffcb52', n=8, sub=3); p.tour((.62, 1.63, 1.20), [(.15, 0), (.13, .05), (.05, .14), (.02, .15)], '#3f8f7a', n=22); p.boule((.62, 1.63, 1.20), .065, '#fff0b8', m='lueur', sub=2)
    p.tour((-.72, 1.78, .80), [(.05, 0), (.055, .08), (.03, .10), (.035, .12)], '#2b1f4a', n=14); p.tube([(-.72, 1.78, .88), (-.60, 1.86, 1.14)], [.006, .02], '#f4f0ff', n=6); p.tour((-.5, 1.85, .80), [(.06, 0), (.06, .11), (.05, .11)], '#e8dcc8', n=14); [p.tube([(-.5 + a, 1.85, .84), (-.5 + a * 2.5, 1.85, 1.08)], [.007, .012], c, n=6) for a, c in ((-.03, '#c98d4e'), (.0, '#d8553a'), (.03, '#5a7cff'))]
    for i, (c, w) in enumerate((('#8a3f5a', .36), ('#3f6a9a', .32), ('#c98a3a', .28))): p.bloc((-.78, 1.42, .83 + i * .06), (w, .26, .055), c, rot=(0, 0, .12 * i), biseau=.01); p.bloc((-.78, 1.425, .83 + i * .06), (w - .02, .265, .035), '#fff1cf', rot=(0, 0, .12 * i))
    # deux murs de livres
    C = ['#8a3f5a', '#3f6a9a', '#c98a3a', '#3f8f6b', '#6a4a9a', '#c8553a', '#e0c890', '#2f4a6a']
    def rayon(x0, y0, dx, dy, n, L):
        for z in (.05, .55, 1.05, 1.55, 2.05): p.bloc((x0 + dx * L / 2, y0 + dy * L / 2, z), (.30 if dy else L, L if dy else .30, .04), BO, bas=BO2, biseau=.01)
        for e in (0, 1): p.bloc((x0 + dx * L * e, y0 + dy * L * e, 1.05), (.30 if dy else .05, .05 if dy else .30, 2.1), BO2, biseau=.01)
        for z in (.07, .57, 1.07, 1.57, 2.07):
            t = .08
            while t < L - .08:
                e = g.uniform(.035, .075); h = g.uniform(.26, .40)
                if g.random() < .86: p.bloc((x0 + dx * (t + e / 2), y0 + dy * (t + e / 2), z + h / 2), (.20 if dy else e, e if dy else .20, h), g.choice(C), biseau=.006)
                t += e + .004
    rayon(-2.84, -2.1, 0, 1, 5, 2.6); rayon(-2.84, .75, 0, 1, 5, 1.5); rayon(1.35, 2.32, 1, 0, 5, 1.5)
    # presse a relier, porte, tapis, feuilles qui sechent
    p.bloc((2.55, .2, .45), (.7, .8, .9), BO, bas=BO2, biseau=.03); [p.tube([(2.55, .2 + k * .28, .9), (2.55, .2 + k * .28, 1.7)], [.04, .04], '#8d93b0', n=10) for k in (-1, 1)]; p.bloc((2.55, .2, 1.68), (.24, .8, .12), '#6a6f90', biseau=.03); p.bloc((2.55, .2, 1.08), (.5, .7, .06), '#6a6f90', biseau=.02); p.tube([(2.55, .2, 1.1), (2.55, .2, 1.95)], [.035, .035], '#c9d0e8', n=10); p.tube([(2.55, -.05, 1.92), (2.55, .45, 1.92)], [.025, .025], '#ffcb52', n=8)
    p.bloc((2.98, -1.4, 1.02), (.08, .95, 2.04), '#7a4a35', biseau=.03); [p.bloc((2.93, -1.4, z), (.04, .68, .72), '#94603c', biseau=.02) for z in (.55, 1.45)]; p.boule((2.90, -1.05, 1.0), .035, '#ffcb52', sub=2)
    p.tour((0, -.2, .003), [(1.35, 0), (1.35, .012), (.02, .014)], '#5a4a9a', n=36); p.tour((0, -.2, .010), [(1.08, 0), (1.12, .010), (1.16, 0)], '#ffcb52', n=36); p.tour((0, -.2, .010), [(.02, .008), (.7, .008), (.72, 0)], '#7a64c0', n=30)
    p.tube([(-2.95, .3, 2.35), (0, .3, 2.22), (2.95, .3, 2.35)], [.006, .006, .006], '#e8dcc8', n=5, sub=4)
    for i in range(8): x = -2.1 + i * .6; p.bloc((x, .3, 2.24 - .14 - .03 * (1 - abs(x) / 3)), (.24, .008, .32), ['#fff1cf', '#ffe3c0', '#f0f4ff'][i % 3], rot=(g.uniform(-.1, .1), 0, 0)); p.bloc((x, .3, 2.25 - .03 * (1 - abs(x) / 3)), (.03, .03, .07), '#c98d4e')
    return [p]
@modele
def livre(): # le grand livre, ouvert, 0,62 m
    p = Piece(); p.bloc((0, 0, .015), (.66, .46, .03), '#4a2f7a', bas='#2b1f4a', biseau=.01); [p.bloc((x, y, .018), (.07, .07, .034), '#ffcb52', biseau=.01) for x in (-.31, .31) for y in (-.21, .21)]
    for k in (-1, 1): p.tube([(k * .01, 0, .040), (k * .10, 0, .078), (k * .22, 0, .066), (k * .30, 0, .044)], [(.21, .012)] * 4, '#fff1cf', bas='#e0c890', haut=(0, 0, 1), n=8, sub=4)
    for k in (-1, 1): [p.bloc((k * .16, .14 - i * .045, .083), (.17 - .03 * (i % 3), .010, .003), '#6a4a9a', rot=(0, k * .10, 0)) for i in range(7) if not (k > 0 and i < 3)]
    p.tour((.16, .10, .084), [(.045, 0), (.05, .002), (.045, .004)], '#5a7cff', n=20); return [p]
@modele
def page(): # page arrachee
    p = Piece(); p.bloc((0, 0, 0), (.24, .34, .004), '#fff1cf', cuts=3, bruit=.004) if False else p.bloc((0, 0, 0), (.24, .34, .005), '#fff1cf'); [p.bloc((0, .11 - i * .045, .004), (.17 - .04 * (i % 2), .010, .003), '#6a4a9a') for i in range(6)]; return [p]
