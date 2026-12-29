# Le Bazar des gobelins et la Grande Reserve : toiles rayees, laiton, bois peint. Execute par decor.py (memes outils).
OC, OC2, CR, VI, TU, RG, JA = '#e07a3a', '#a8442c', '#fff0d2', '#8a4fc0', '#35a89a', '#d8433a', '#ffc53d'
BZ, BZ2 = '#9a5f3c', '#5a3530'
def toile(p, x0, x1, y0, y1, z0, z1, c1, c2, n=8, creux=.16): # auvent raye, bord dentele
    for i in range(n):
        a, b = x0 + (x1 - x0) * i / n, x0 + (x1 - x0) * (i + 1) / n; m = (a + b) / 2; l = (b - a) / 2 * 1.02; c = (c1, c2)[i % 2]
        p.tube([(m, y0, z0), (m, (y0 + y1) / 2, (z0 + z1) / 2 - creux), (m, y1, z1)], [(l, .022)] * 3, c, haut=(0, 0, 1), n=8, sub=2)
        p.tour((m, y0 - .01, z0 - .20), [(.01, 0), (l * .75, .08), (l, .22)], c, ech=(1, .12), n=10)
def caisse_(p, x, y, z, t, c=BZ, a=0): p.bloc((x, y, z + t / 2), (t, t, t), c, bas=BZ2, rot=(0, 0, a), biseau=.05, cuts=2); [p.bloc((x + cos(a + pi / 2 * 3) * t * .51, y + sin(a + pi / 2 * 3) * t * .51, z + t * h), (t * 1.02, .05, t * .14), JA if h > .5 else BZ2, rot=(0, 0, a), biseau=.015, cuts=1) for h in (.14, .86)]
def pot(p, x, y, z, r, h, c, c2=None): p.tour((x, y, z), [(r * .6, 0), (r, h * .35), (r * .85, h * .7), (r * .5, h * .86), (r * .62, h)], c, bas=c2 or BZ2, n=14)
@modele
def rayonnage(gr=3): # casier de 2,6 m x 8 m, plein d'objets perdus
    p = Piece(); g = random.Random(gr); [p.bloc((k * 1.3, .05, 4.0), (.16, .7, 8.2), BZ2, biseau=.03, cuts=1) for k in (-1, 0, 1)]; p.bloc((0, .38, 4.0), (2.7, .08, 8.2), '#33203a', biseau=.02, cuts=1); cs = [OC, VI, TU, RG, JA, '#c9b48a', '#7f88a8']
    for i in range(6):
        z = .12 + i * 1.32; p.bloc((0, 0, z), (2.74, .80, .13), BZ, bas=BZ2, biseau=.03, cuts=1)
        for x in (-.95, -.38, .38, .95):
            t = g.random(); c = g.choice(cs); zz = z + .07; h = g.uniform(.35, .85)
            if t < .34: p.bloc((x, -.02, zz + h * .36), (.46, .46, h * .72), c, bas=BZ2, rot=(0, 0, g.uniform(-.2, .2)), biseau=.05, cuts=1)
            elif t < .62: p.tour((x, -.02, zz), [(.12, 0), (.21, h * .35), (.17, h * .7), (.09, h * .86), (.12, h)], c, bas=BZ2, n=8)
            elif t < .84: p.tour((x, 0, zz + .16), [(.15, -.24), (.16, -.2), (.16, .2), (.15, .24)], c, bas=BZ2, rot=(pi / 2, 0, 0), n=8)
            if t < .84 and i < 4: p.bloc((x, -.42, z), (.18, .03, .12), '#fff3d2', biseau=.01, cuts=1)
    return [p]
@modele
def rayonnage2(): return rayonnage(11)
@modele
def etal_bazar(c1=OC, c2=CR, gr=1): # 3,4 m de large, comptoir vers -Y
    p = Piece(); g = random.Random(gr); [p.tube([(x, y, 0), (x, y, h)], [.07, .06], BZ, bas=BZ2, n=8, sub=2) for x in (-1.6, 1.6) for y, h in ((-.95, 2.15), (.9, 2.75))]; toile(p, -1.85, 1.85, -1.35, 1.05, 2.15, 2.85, c1, c2)
    p.bloc((0, -.70, .48), (3.0, .75, .96), BZ, bas=BZ2, biseau=.06); [p.bloc((x, -1.09, .5), (.08, .05, .84), JA, biseau=.01, cuts=1) for x in (-1.2, -.4, .4, 1.2)]; p.bloc((0, -.72, 1.0), (3.25, .98, .10), '#c98a52', bas=BZ, biseau=.03); return [p]
@modele
def etal_colle(): # l'etal de Poisse : bocaux et louches
    p = etal_bazar(TU, CR, 2)[0]
    for i, c in enumerate(('#ffb02e', '#e88a1a', '#ffd76a', '#d8701a')): x = -1.1 + i * .66; p.tour((x, -.72, 1.05), [(.15, 0), (.17, .04), (.17, .26), (.12, .32), (.13, .36)], c, bas='#8a4308', n=14, m='lueur' if i % 2 else 'toon'); p.cyl((x, -.72, 1.40), .14, .13, .05, BZ2, n=12, b=.01)
    caisse_(p, 1.0, .35, 0, .7); caisse_(p, 1.0, .35, .7, .5, a=.3); return [p]
@modele
def etal_tissu(): # l'etal d'Ourlet : rouleaux et mannequin
    p = etal_bazar(VI, JA, 3)[0]
    for i, c in enumerate((RG, TU, JA, VI, OC)): p.tour((-1.15 + i * .5, -.72, 1.20), [(.02, -.42), (.15, -.40), (.15, .40), (.02, .42)], c, rot=(pi / 2 + .0, 0, 0), n=12)
    p.tour((1.05, .25, 0), [(.26, 0), (.05, .06), (.04, .9), (.16, .95), (.23, 1.2), (.17, 1.42), (.24, 1.66), (.12, 1.80), (.05, 1.92)], '#e8cfa8', bas=BZ2, n=14); p.tube([(.80, .1, 1.5), (1.05, -.02, 1.35), (1.28, .1, 1.2)], [(.05, .012)] * 3, RG, n=6); return [p]
@modele
def etal_pik(): # l'etal que garde Zita : des cailloux ranges
    p = etal_bazar(JA, VI, 4)[0]; g = random.Random(8)
    for i in range(9): p.boule((-1.3 + i * .32, -.75 + (i % 2) * .16, 1.10), (g.uniform(.07, .12),) * 2 + (.07,), ('#8a90a8', '#b8a890', '#6f7698')[i % 3], sub=2, bruit=.02)
    p.bloc((0, -1.13, .66), (1.1, .04, .42), CR, biseau=.02); [p.tube([(-.36 + i * .18, -1.16, .60), (-.28 + i * .18, -1.16, .74)], [.012, .012], '#4a2c4a', n=5, sub=1) for i in range(5)]; return [p]
@modele
def mat_bazar(): # le mat des enseignes, 9 m, et le registre des dettes a son pied
    p = Piece(); p.tour((0, 0, 0), [(1.7, 0), (1.7, .22), (1.35, .26), (1.35, .48), (.9, .52)], '#c98a52', bas=BZ2, n=12, carre=1); p.tube([(0, 0, .4), (.06, 0, 3.2), (-.05, 0, 6.2), (0, 0, 9.0)], [.26, .22, .18, .10], BZ, bas=BZ2, n=12)
    for z, l, c in ((3.6, 2.6, RG), (5.4, 2.1, TU), (7.1, 1.5, JA)):
        p.tube([(-l, 0, z), (0, 0, z + .06), (l, 0, z)], [.05, .08, .05], BZ2, n=8); [p.tour((k * l * .92, 0, z - .58), [(.04, 0), (.17, .10), (.20, .24), (.15, .40), (.05, .46)], c, m='lueur', n=10) for k in (-1, 1)]
    p.boule((0, 0, 9.15), (.24, .24, .24), JA, m='lueur', sub=2); p.bloc((0, -1.05, .95), (.18, .18, .95), BZ2, biseau=.03); p.bloc((0, -1.12, 1.44), (1.15, .75, .10), BZ, rot=(.42, 0, 0), biseau=.03); [p.bloc((k * .26, -1.14, 1.53), (.50, .62, .09), '#fff3d2', bas='#e2cda0', rot=(.42, -k * .08, 0), biseau=.03) for k in (-1, 1)]
    return [p]
@modele
def enseigne(): # la grande enseigne, 4 m : un grelot et deux mains. Couchee tant qu'elle n'est pas recollee
    p = Piece(); p.bloc((0, 0, 0), (4.0, .20, 1.25), RG, bas='#8a2438', biseau=.10); p.bloc((0, -.06, 0), (3.7, .16, .98), JA, bas='#e0902a', biseau=.06); p.tour((0, -.16, -.32), [(.06, 0), (.26, .08), (.32, .30), (.20, .54), (.05, .62)], OC, bas=OC2, n=16); p.boule((0, -.32, -.22), .07, '#4a2430', sub=2)
    for k in (-1, 1): p.tube([(k * 1.55, -.18, -.05), (k * .95, -.20, 0), (k * .48, -.22, .04)], [(.13, .06), (.10, .05), (.17, .06)], '#8fcf4e', bas='#5f9e38', n=8); [p.boule((k * 1.85, -.02, z), .06, BZ2, sub=1) for z in (-.45, .45)]
    return [p]
@modele
def guirlande(): # 6 m de lampions entre deux points, creux au milieu
    p = Piece(); z = lambda x: -.75 * (1 - (x / 3.0) ** 2); p.tube([(x, 0, z(x)) for x in (-3, -2, -1, 0, 1, 2, 3)], [.022] * 7, BZ2, n=5, sub=2)
    for i, c in enumerate((RG, JA, TU, OC, VI)): x = -2.2 + i * 1.1; p.tour((x, 0, z(x) - .42), [(.05, 0), (.15, .08), (.16, .22), (.06, .34), (.02, .42)], c, m='lueur', n=8)
    return [p]
@modele
def tente(c1=RG, c2=CR): # tente ronde, 3,6 m, porte vers -Y
    p = Piece(); n = 12
    for i in range(n):
        a = i * 2 * pi / n; d = (cos(a), sin(a)); c = (c1, c2)[i % 2]; t = 2 * pi / n
        if i != 9: p.tube([(d[0] * 1.72, d[1] * 1.72, 0), (d[0] * 1.62, d[1] * 1.62, 1.0), (d[0] * 1.66, d[1] * 1.66, 1.75)], [(.46, .05)] * 3, c, haut=(d[0], d[1], 0), n=8, sub=2)
        p.tube([(d[0] * 1.95, d[1] * 1.95, 1.62), (d[0] * 1.05, d[1] * 1.05, 2.30), (d[0] * .10, d[1] * .10, 3.35)], [(.52, .04), (.29, .04), (.04, .04)], c, haut=(d[0], d[1], 1), n=8, sub=2)
    p.boule((0, 0, 3.5), (.13, .13, .16), JA, sub=2); p.tube([(0, 0, 3.4), (0, 0, 4.1)], [.03, .02], BZ2, n=6); p.tube([(0, .02, 4.0), (.35, .03, 3.92), (.75, .02, 4.02)], [(.12, .01), (.10, .01), (.01, .01)], TU, haut=(0, 1, 0), n=6); p.tour((0, 0, .02), [(1.5, 0), (1.5, .02)], '#4a2430', n=16); return [p]
@modele
def tente2(): return tente(VI, JA)
@modele
def chariot(): # roulotte de caravane, 3,2 m
    p = Piece(); p.bloc((0, 0, 1.25), (3.1, 1.7, 1.25), TU, bas='#1f6a68', biseau=.12); p.bloc((0, 0, .66), (3.3, 1.8, .18), BZ, bas=BZ2, biseau=.04)
    for i in range(7): x = -1.5 + i * .5; p.tube([(x, -1.02, 1.88), (x, -.62, 2.42), (x, 0, 2.62), (x, .62, 2.42), (x, 1.02, 1.88)], [(.27, .04)] * 5, (OC, CR)[i % 2], haut=(0, 0, 1), n=8, sub=2)
    for x in (-1.0, 1.0):
        for k in (-1, 1): p.tour((x, k * .98, .56), [(.44, -.05), (.56, -.05), (.56, .05), (.44, .05), (.44, -.05)], BZ2, rot=(pi / 2, 0, 0), n=20); p.cyl((x, k * .98 + .07, .56), .13, .13, .14, JA, rot=(pi / 2, 0, 0), n=10); [p.tube([(x + cos(a) * .1, k * .98, .56 + sin(a) * .1), (x + cos(a) * .48, k * .98, .56 + sin(a) * .48)], [.035, .03], BZ, n=6, sub=1) for a in (i * pi / 3 for i in range(6))]
    p.bloc((0, -.88, 1.40), (.85, .08, .60), '#ffd98a', m='lueur', biseau=.03); p.tube([(1.55, 0, .62), (2.4, 0, .45)], [.06, .05], BZ2, n=7); return [p]
@modele
def chariot_casse(): # epave : une roue au sol, bache dechiree
    p = Piece(); p.bloc((0, 0, .78), (3.0, 1.6, .95), '#6f5a68', bas='#3a2a40', rot=(.10, .20, 0), biseau=.12, bruit=.03); [p.tube([(x, -.80, 1.3 + x * -.2), (x, 0, 2.0 - x * .2), (x, .80, 1.3 - x * .2)], [.05] * 3, BZ2, n=6) for x in (-1.2, 0, 1.2)]
    p.tube([(-.6, -.85, 1.5), (-.6, 0, 2.15), (-.5, .75, 1.55)], [(.55, .03)] * 3, '#b88a6a', bas='#5a3a50', haut=(0, 0, 1), n=8); p.tour((1.9, -.9, .10), [(.44, -.05), (.56, -.05), (.56, .05), (.44, .05), (.44, -.05)], BZ2, rot=(.15, .1, 0), n=18); p.tour((-1.0, .92, .52), [(.44, -.05), (.56, -.05), (.56, .05), (.44, .05), (.44, -.05)], BZ2, rot=(pi / 2, 0, 0), n=18); return [p]
@modele
def marmite(): # la glu de Poisse, 1,5 m
    p = Piece(); [p.tube([(cos(a) * .95, sin(a) * .95, 0), (cos(a) * .72, sin(a) * .72, .55)], [.08, .07], BZ2, n=7, sub=1) for a in (.5, 2.6, 4.7)]; p.tour((0, 0, .30), [(.35, 0), (.80, .18), (.92, .55), (.80, .92), (.88, 1.0), (.90, 1.08), (.76, 1.08), (.70, .96), (.02, .96)], '#4a4a68', bas='#26263a', n=22)
    p.tour((0, 0, 1.24), [(.72, 0), (.70, .05), (.3, .10), (.02, .11)], '#ffb02e', bas='#d8701a', n=20, m='lueur'); [p.boule((x, y, 1.33), r, '#ffd76a', m='lueur', sub=2) for x, y, r in ((.2, .1, .13), (-.25, -.15, .10), (0, -.35, .07))]; p.tube([(.35, .2, 1.3), (.62, .4, 1.9), (.80, .5, 2.35)], [.045] * 3, BZ, n=7); [p.tube([(cos(a) * .88, sin(a) * .88, 1.32), (cos(a) * .95, sin(a) * .95, 1.0), (cos(a) * .92, sin(a) * .92, z)], [.07, .06, .08], '#ffb02e', bas='#d8701a', n=7) for a, z in ((-1.2, .72), (-2.0, .86), (.3, .8))]; return [p]
@modele
def croute(): # bouchon d'encre seche, 5,4 m de large
    p = Piece(); g = random.Random(12)
    for j in range(5):
        for i in range(6): x = -2.75 + i * 1.1 + (.5 if j % 2 else 0) + g.uniform(-.15, .15); z = -.1 + j * .82 + g.uniform(-.12, .12); r = g.uniform(.78, 1.05) * (1 - .06 * j); p.boule((x, g.uniform(-.2, .2), z), (r, r * .62, r * .86), ('#33206a', '#241648', '#43298c')[(i + j) % 3], bas='#160d2c', sub=2, bruit=.16, freq=2.0)
    [p.tube([(x, -.5, z), (x + .1, -.72, z - .35), (x + .05, -.62, z - .9)], [.12, .09, .03], '#4a2c98', bas='#1d1238', n=7) for x, z in ((-1.6, 2.4), (-.3, 3.0), (1.1, 2.2), (2.0, 2.8))]; [p.boule((x, -.62, z), (.10, .05, .13), '#c04fff', m='lueur', sub=2) for x, z in ((-1.0, 1.6), (.5, 2.1), (1.6, 1.3), (-.2, .8))]; return [p]
@modele
def porte_bazar(): # portique de cordes, 7 m ; la barriere est a part
    p = Piece()
    for k in (-1, 1): p.tube([(k * 3.4, 0, 0), (k * 3.3, 0, 2.6), (k * 3.5, 0, 5.2)], [.34, .28, .22], BZ, bas=BZ2, n=10, bruit=.03); [p.tour((k * 3.36, 0, z), [(.30, 0), (.36, .04), (.36, .16), (.30, .20)], RG, n=12) for z in (1.0, 2.8, 4.2)]; p.tour((k * 2.3, -.05, 3.55), [(.05, 0), (.22, .12), (.25, .36), (.10, .58)], JA, m='lueur', n=10)
    p.tube([(-4.0, 0, 4.7), (0, 0, 5.1), (4.0, 0, 4.7)], [.16, .20, .16], BZ, bas=BZ2, n=10); [p.tube([(-3.3 + i * 1.1, .02, 4.75), (-3.0 + i * 1.1, .02, 4.2 - .1 * (i % 2)), (-2.7 + i * 1.1, .02, 4.75)], [(.02, .02), (.20, .02), (.02, .02)], (RG, JA, TU, OC, VI, CR)[i], haut=(0, 1, 0), n=6) for i in range(6)]
    b = Piece('barriere', (-3.0, 0, 1.0)); b.tube([(-3.0, 0, 1.0), (3.0, 0, 1.0)], [.12, .10], CR, n=10, sub=1); [b.tube([(-2.6 + i * 1.1, 0, 1.0), (-2.1 + i * 1.1, 0, 1.0)], [.13, .13], RG, n=10, sub=1) for i in range(5)]; [b.tube([(-2.4 + i * 1.2, 0, 1.0), (-2.4 + i * 1.2, 0, .15)], [.05, .05], BZ, n=6, sub=1) for i in range(5)]; return [p, b]
@modele
def tonneau(): p = Piece(); p.tour((0, 0, 0), [(.38, 0), (.48, .3), (.50, .55), (.48, .8), (.38, 1.1), (.30, 1.08)], BZ, bas=BZ2, n=16); [p.tour((0, 0, z), [(.46, 0), (.50, .02), (.50, .08), (.46, .10)], '#7f88a8', n=16) for z in (.22, .78)]; return [p]
@modele
def bazar_vrac(): # caisses, pots et tapis roules
    p = Piece(); caisse_(p, 0, 0, 0, .9); caisse_(p, .95, .15, 0, .7, OC2, .25); caisse_(p, .1, .05, .9, .6, '#7a5a8a', .4); pot(p, -.8, -.1, 0, .28, .75, TU); pot(p, -.6, -.6, 0, .20, .5, JA); p.tour((.9, .1, .84), [(.02, -.5), (.13, -.48), (.13, .48), (.02, .5)], RG, rot=(0, pi / 2, 0), n=10); return [p]
@modele
def ardoise(): # l'etal vide de Pik : une ardoise sur pied
    p = Piece(); [p.tube([(k * .42, .10, 0), (k * .30, -.06, 1.35)], [.04, .035], BZ, bas=BZ2, n=6, sub=1) for k in (-1, 1)]; p.tube([(0, .5, 0), (0, 0, 1.2)], [.035, .03], BZ2, n=6, sub=1); p.bloc((0, -.06, .88), (.98, .07, .72), BZ, rot=(-.10, 0, 0), biseau=.03); p.bloc((0, -.10, .88), (.84, .05, .58), '#2f3a48', rot=(-.10, 0, 0), biseau=.02); [p.tube([(-.32, -.135, z), (x, -.135, z + .01)], [.010, .010], '#fff3d2', n=5, sub=2) for z, x in ((1.04, .22), (.92, .30), (.80, .10))]; return [p]
# ---------------------------------------------------------------- les creatures
@modele
def gluau(): # une goutte de glu qui a pris gout a la marche
    p = Piece(); vs = p.boule((0, 0, .38), (.48, .45, .38), '#b4d23a', bas='#6f8a1e', sub=4)
    for v in vs:
        if v.co.z > .5: q = (v.co.z - .5) / .26; v.co.x *= 1 - .30 * q; v.co.y *= 1 - .30 * q
        if v.co.z < .18: v.co.x *= 1.22; v.co.y *= 1.22; v.co.z = max(v.co.z, .03)
    for i in range(9): a = i * .7 + .2; p.boule((cos(a) * .56, sin(a) * .52, .05), (.13, .12, .055), '#8fae2a', sub=2)
    for k, z, r in ((-1, .50, .115), (1, .44, .085)): p.boule((k * .16, -.40, z), (r, .05, r * 1.1), '#fffdf4', sub=3); p.boule((k * .15, -.445, z - .01), (r * .5, .02, r * .6), '#2f3a10', sub=2)
    p.tube([(-.13, -.44, .26), (0, -.46, .22), (.15, -.43, .28)], [.018] * 3, '#3f5210', n=6, sub=2); p.bloc((.22, .06, .74), (.16, .16, .16), '#ff8a3a', rot=(.3, .5, .2), biseau=.03); p.tour((-.18, .05, .70), [(.07, 0), (.08, .02), (.08, .05), (.06, .07)], JA, rot=(1.2, .3, 0), n=14); p.boule((.05, -.14, .70), (.09, .05, .05), '#e2f58a', sub=2); return [p]
@modele
def faux_coffre(): # un coffre qui respire
    p = Piece(); p.bloc((0, 0, .28), (.98, .66, .52), '#a8603a', bas='#6d3a2c', biseau=.06); [p.bloc((x, 0, .30), (.10, .71, .58), '#e0a83a', biseau=.025) for x in (-.36, .36)]; p.bloc((0, 0, .53), (.84, .52, .06), '#4a1430', biseau=.01)
    [p.tour((-.40 + i * .16, -.29, .52), [(.055, 0), (.03, .10), (.004, .17)], CR, n=6) for i in range(6)]; [p.tour((k * .44, -.12 + i * .17, .52), [(.05, 0), (.004, .14)], CR, n=6) for k in (-1, 1) for i in range(3)]
    p.tube([(0, .05, .55), (.03, -.22, .60), (.08, -.44, .52), (.12, -.52, .34)], [(.15, .04), (.16, .045), (.13, .04), (.05, .03)], '#ff6f9a', bas='#d8406a', haut=(0, 0, 1), n=10)
    c = Piece('couvercle', (0, .3, .55)); c.tube([(-.49, 0, .55), (.49, 0, .55)], [(.33, .26), (.33, .26)], '#b8703c', haut=(0, 1, 0), n=20, sub=2); [c.tube([(x - .05, 0, .55), (x + .05, 0, .55)], [(.355, .285)] * 2, '#e0a83a', haut=(0, 1, 0), n=20, sub=1) for x in (-.36, .36)]
    [c.tour((-.40 + i * .16 + .08, -.30, .56), [(.05, 0), (.03, -.08), (.004, -.15)], CR, n=6) for i in range(5)]
    for k in (-1, 1): c.boule((k * .17, -.27, .76), (.095, .05, .10), '#ffe27a', m='lueur', sub=3); c.boule((k * .17, -.315, .76), (.022, .02, .07), '#3a1020', sub=2)
    return [p, c]
@modele
def baluchon(): p = Piece(); p.boule((0, 0, -.16), (.17, .15, .18), VI, bas='#4a2a78', sub=3, bruit=.05); p.tour((0, 0, -.03), [(.05, 0), (.07, .03), (.10, .08), (.03, .09)], VI, n=10); p.tour((0, 0, -.01), [(.06, 0), (.065, .02), (.06, .04)], JA, n=10); p.bloc((0, -.13, -.16), (.12, .05, .12), JA, rot=(0, 0, .3), biseau=.02); return [p]
# ---------------------------------------------------------------- la Grande Reserve
@modele
def passerelle(): # pont de planches, 2,6 x 9,4 m, dessus a zero
    p = Piece(); [p.bloc((0, -4.4 + i * .8, -.10), (2.6, .70, .16), (BZ, '#a86a44')[i % 2], bas=BZ2, rot=(0, 0, .015 * (-1) ** i), biseau=.04, cuts=1) for i in range(12)]; [p.tube([(k * 1.0, -4.7, -.26), (k * 1.0, 4.7, -.26)], [.10, .10], BZ2, n=8, sub=2) for k in (-1, 1)]; [p.tour((k * 1.22, y, -.1), [(.07, 0), (.06, .55), (.10, .62), (.02, .72)], JA, n=8) for k in (-1, 1) for y in (-4.4, 4.4)]; return [p]
@modele
def panneau_gens(): # un ecriteau pendu bas : les choses passent dessous, pas les gens
    p = Piece(); p.bloc((0, 0, 1.6), (5.0, .22, 3.0), BZ, bas=BZ2, biseau=.08); p.bloc((0, -.08, 1.6), (4.6, .14, 2.6), CR, bas='#e2c89a', biseau=.05); [p.tube([(k * 2.1, 0, 3.0), (k * 2.3, 0, 7.5)], [.05, .05], '#7f88a8', n=6, sub=1) for k in (-1, 1)]
    p.boule((0, -.18, 2.35), (.26, .05, .26), VI, sub=2); p.tour((0, -.17, 1.15), [(.42, 0), (.34, .5), (.22, .85)], VI, ech=(1, .12), n=12); p.tube([(cos(i * .3927) * 1.12, -.20, 1.72 + sin(i * .3927) * 1.12) for i in range(17)], [.09] * 17, RG, n=6, sub=1); p.tube([(-.78, -.22, .95), (.78, -.22, 2.5)], [.09, .09], RG, n=6, sub=1); return [p]
@modele
def dalle_poids(): # la dalle qui attend une caisse
    p = Piece(); p.bloc((0, 0, .02), (2.0, 2.0, .10), '#7f88a8', bas='#4c5478', biseau=.04); q = Piece('plateau', (0, 0, .07)); q.bloc((0, 0, .10), (1.6, 1.6, .10), JA, bas='#c07a2a', biseau=.04); [q.bloc((x, y, .155), (.22, .22, .02), OC2, biseau=.01, cuts=1) for x in (-.5, .5) for y in (-.5, .5)]; return [p, q]
@modele
def balance_poids(): # colonne et cadran de la Pesee
    p = Piece(); p.bloc((0, 0, .15), (1.3, .9, .30), BZ, bas=BZ2, biseau=.06); p.tube([(0, 0, .2), (0, 0, 2.2)], [.16, .12], '#7f88a8', bas='#4c5478', n=10); p.tour((0, .12, 2.7), [(.02, 0), (.80, 0), (.86, .08), (.80, .24), (.02, .24)], JA, bas='#c07a2a', rot=(pi / 2, 0, 0), n=28); p.tour((0, -.13, 2.7), [(.02, 0), (.68, 0), (.68, .03), (.02, .03)], CR, rot=(pi / 2, 0, 0), n=28); return [p]
@modele
def etiquette(): # une grande etiquette de consigne
    p = Piece(); p.bloc((0, 0, .55), (.66, .07, .90), CR, bas='#e2c89a', biseau=.05); p.tour((0, .05, .88), [(.05, 0), (.10, .01), (.10, .09), (.05, .10)], RG, rot=(pi / 2, 0, 0), n=14); p.tube([(0, 0, .90), (.10, 0, 1.12), (-.04, 0, 1.30), (0, 0, 1.45)], [.018] * 4, OC, n=6, sub=2); [p.bloc((-.02 * i, -.045, .60 - i * .14), (.42 - .08 * i, .02, .045), VI, biseau=.005, cuts=1) for i in range(3)]; return [p]
@modele
def grille_reserve(): # la grille du fond, 12,4 m, et ses trois crochets
    p = Piece(); [p.tube([(-6.0 + i * .8, 0, 0), (-6.0 + i * .8, 0, 5.4)], [.085, .085], '#7f88a8', bas='#3c4468', n=8, sub=1) for i in range(16)]; [p.bloc((0, 0, z), (12.4, .24, .26), JA, bas='#a8662a', biseau=.05) for z in (.35, 2.7, 5.1)]; [p.tour((-6.0 + i * .8, 0, 5.4), [(.10, 0), (.03, .22), (.005, .40)], JA, n=7) for i in range(16)]
    L = [p]
    for j, x in enumerate((-2.4, 0, 2.4)): p.tour((x, -.16, 2.7), [(.02, 0), (.42, 0), (.46, .06), (.40, .12), (.02, .12)], BZ, rot=(pi / 2, 0, 0), n=20); q = Piece('tag%d' % j, (x, -.3, 2.9)); q.bloc((x, -.32, 2.55), (.56, .07, .78), CR, bas='#e2c89a', biseau=.04); q.tour((x, -.27, 2.82), [(.04, 0), (.08, .01), (.08, .09), (.04, .10)], RG, rot=(pi / 2, 0, 0), n=12); q.bloc((x, -.37, 2.50), (.34, .02, .05), VI, biseau=.005, cuts=1); L.append(q)
    return L
@modele
def manege(): # trois etageres qui tournent autour d'un mat
    p = Piece(); p.tube([(0, 0, -2.4), (0, 0, 3.6)], [.30, .24], BZ, bas=BZ2, n=14); p.tour((0, 0, 3.4), [(2.3, 0), (2.2, .14), (.9, .75), (.16, 1.15), (.10, 1.5)], RG, bas='#8a2438', n=24); [p.tour((cos(i * pi / 4) * 2.2, sin(i * pi / 4) * 2.2, 3.05), [(.03, 0), (.14, .10), (.12, .28), (.05, .36)], (JA, TU, VI)[i % 3], m='lueur', n=8) for i in range(8)]; p.tour((0, 0, -.25), [(.55, 0), (.62, .12), (.55, .30), (.02, .30)], JA, bas='#a8662a', n=20)
    for k in range(3):
        a = k * 2 * pi / 3; p.tube([(cos(a) * .4, sin(a) * .4, -.10), (cos(a) * 2.6, sin(a) * 2.6, -.10)], [.14, .10], BZ2, n=8); p.bloc((cos(a) * 3.0, sin(a) * 3.0, -.09), (1.75, 1.75, .18), BZ, bas=BZ2, rot=(0, 0, a), biseau=.05); p.tube([(cos(a) * 2.2, sin(a) * 2.2, 3.4), (cos(a) * 2.3, sin(a) * 2.3, 0)], [.04, .04], JA, n=6, sub=1)
        if k: p.tour((cos(a) * 3.0, sin(a) * 3.0, 0), [(.28, 0), (.46, .30), (.40, .62), (.20, .76), (.28, .92)], (TU, VI)[k - 1], bas=BZ2, n=14)
    return [p]
@modele
def crachoir(): # canon a bouchons de foire, tourne vers -Y
    p = Piece(); p.bloc((0, .1, .22), (.9, 1.2, .40), BZ, bas=BZ2, biseau=.06); [p.tour((k * .52, .35, .26), [(.30, -.05), (.32, 0), (.32, .06), (.30, .10)], JA, rot=(0, k * pi / 2, 0), n=16) for k in (-1, 1)]; p.tube([(0, .75, .66), (0, .2, .76), (0, -.55, .85), (0, -.80, .85)], [.24, .30, .22, .30], RG, bas='#8a2438', n=16); p.boule((0, .80, .66), .14, JA, sub=2); p.tour((0, -.81, .85), [(.02, 0), (.19, 0), (.19, .02)], '#2a1240', rot=(pi / 2, 0, 0), n=16); return [p]
@modele
def poteau_colle(): # un poteau et sa tache de glu, a 3,5 m
    p = Piece(); p.tube([(0, 0, 0), (0, 0, 4.6)], [.20, .16], BZ, bas=BZ2, n=10); g = random.Random(4); [p.boule((cos(a) * .10, sin(a) * .10 - .04, 3.5 + g.uniform(-.35, .35)), (g.uniform(.16, .30), g.uniform(.14, .24), g.uniform(.18, .32)), '#b9e34a', m='lueur' if i % 3 == 0 else None, sub=2, bruit=.03) if i % 3 == 0 else p.boule((cos(a) * .10, sin(a) * .10 - .04, 3.5 + g.uniform(-.35, .35)), (.24, .20, .26), '#a4cc34', sub=2, bruit=.03) for i, a in enumerate(x * .8 for x in range(8))]; p.tube([(0, -.24, 3.3), (0, -.26, 2.9), (.02, -.24, 2.7)], [.06, .035, .05], '#a4cc34', n=7); return [p]
@modele
def caisse_haute(): p = Piece(); caisse_(p, 0, 0, 0, 1.4, OC2); return [p]
@modele
def comptoir_reserve(): # le guichet des objets perdus
    p = Piece(); p.bloc((0, 0, .55), (3.4, 1.0, 1.1), BZ, bas=BZ2, biseau=.06); p.bloc((0, -.05, 1.14), (3.7, 1.25, .12), '#a86a44', biseau=.04); [p.bloc((x, -.52, .55), (.8, .06, .7), CR if i % 2 else JA, bas=BZ2, biseau=.03) for i, x in enumerate((-1.15, 0, 1.15))]; p.tour((1.2, 0, 1.20), [(.22, 0), (.20, .10), (.05, .18), (.05, .24)], JA, n=14); p.bloc((-.7, -.05, 1.24), (.7, .5, .07), '#fff3d2', rot=(0, 0, .2), biseau=.01); [p.tube([(k * 1.65, .4, 1.1), (k * 1.65, .4, 3.0)], [.07, .06], BZ, n=8) for k in (-1, 1)]; p.bloc((0, .4, 3.1), (3.8, .16, .70), VI, bas='#4a2a78', biseau=.06); [p.boule((-1.2 + i * .6, .28, 3.1), .10, JA, m='lueur', sub=2) for i in range(5)]; return [p]
# ---------------------------------------------------------------- l'Encre et le Commissaire-Priseur
@modele
def page_noire(): # le passage : socle, stele creuse, page qui flotte au milieu (a part) ; 2,6 m
    p = Piece(); g = random.Random(5); p.tour((0, 0, -.1), [(1.15, 0), (1.12, .16), (.92, .20), (.90, .40), (.70, .44)], '#3a3450', bas='#1c1830', n=8, carre=1)
    p.tube([(-.80, 0, .30), (-.88, 0, 1.1), (-.70, 0, 1.95), (0, 0, 2.42), (.70, 0, 1.95), (.88, 0, 1.1), (.80, 0, .30)], [(.17, .22), (.15, .19), (.16, .20), (.22, .24), (.16, .20), (.15, .19), (.17, .22)], '#4a4266', bas='#221c38', haut=(0, 1, 0), n=8, bruit=.02, freq=3)
    p.tour((0, -.20, 2.44), [(.005, 0), (.17, .02), (.17, .07), (.005, .09)], '#c8c2dc', bas='#5c5678', rot=(pi / 2, 0, 0), n=20)
    for i in range(6): a = pi * (.12 + i * .152); p.boule((cos(a) * .86, -.17, .85 + sin(a) * 1.18), (.055, .03, .055), '#b48cff', m='lueur', sub=1)
    [p.boule((g.uniform(-1.0, 1.0), g.uniform(-.9, -.4), .10), (.20, .15, .07), '#2c2640', sub=2, bruit=.05) for _ in range(5)]
    f = Piece('page', (0, 0, 1.25)); f.bloc((0, 0, 1.25), (.86, .035, 1.18), '#17122a', bas='#2c2348', biseau=.012)
    for i in range(5): f.bloc((-.04 if i % 2 else 0, -.026, 1.62 - i * .17), (.58 - .10 * (i == 4), .012, .035), '#d8c8ff', biseau=.004, m='lueur')
    return [p, f]
@modele
def dalle_oubli(): # une dalle du pont perdu, 5,4 x 8,4 m, dessus a zero
    p = Piece(); g = random.Random(9); p.bloc((0, 0, -.22), (5.4, 8.4, .36), '#8d86a8', bas='#4a4468', biseau=.08)
    for i in range(3):
        for j in range(5): p.bloc((-1.72 + i * 1.72, -3.28 + j * 1.64, -.055), (1.60, 1.52, .11), ('#c9c2dc', '#b4accc', '#d8d2e6')[g.randrange(3)], bas='#8d86a8', rot=(0, 0, g.uniform(-.015, .015)), biseau=.04, cuts=1)
    [p.bloc((k * 2.62, 0, .06), (.22, 8.3, .22), '#ffcb52', bas='#b8792e', biseau=.04) for k in (-1, 1)]; return [p]
@modele
def bloc_oubli(): # une marche fantome, 2 x 2 x 2 m, centree
    p = Piece(); p.bloc((0, 0, 0), (1.96, 1.96, 1.96), '#b4accc', bas='#6a6288', biseau=.12); [p.bloc((x, y, .92), (.9, .9, .16), ('#d8d2e6', '#c9c2dc')[(i + j) % 2], biseau=.04, cuts=1) for i, x in enumerate((-.48, .48)) for j, y in enumerate((-.48, .48))]; [p.tour((0, k * .97, 0), [(.02, 0), (.44, 0), (.50, .05), (.40, .09), (.02, .09)], '#ffcb52', rot=(pi / 2 * (1 if k < 0 else -1), 0, 0), n=20) for k in (-1, 1)]; return [p]
@modele
def grille_oubli(): # une grille de 2,6 m : elle n'arrete que si elle porte un mot
    p = Piece(); [p.tube([(-1.2 + i * .4, 0, -1.3), (-1.2 + i * .4, 0, 1.2)], [.06, .06], '#7f88a8', bas='#3c4468', n=7, sub=1) for i in range(7)]; [p.bloc((0, 0, z), (2.6, .20, .18), '#ffcb52', bas='#b8792e', biseau=.04) for z in (-1.0, .1, 1.1)]; return [p]
@modele
def commissaire(): # 3,8 m : manteau de masques, haut-de-forme, coffre au ventre, maillet au poing
    g = random.Random(12); MA = ('#efe4d0', '#d8a4b8', '#a4c8d8', '#e8c878', '#b8a4d8', '#c8d8a4'); NO = '#2a1a4a'; N2 = '#140c28'; OR = '#ffcb52'; O2 = '#b8792e'; RO = '#a8243c'
    p = Piece('corps'); p.tour((0, 0, .10), [(.05, 0), (1.22, .05), (1.10, .7), (.86, 1.4), (.74, 1.95), (.92, 2.35), (.42, 2.68)], NO, bas=N2, n=24, bruit=.02)
    for r, (z, rr, n) in enumerate(((.45, 1.17, 13), (.95, 1.03, 11), (1.42, .88, 10))):
        for i in range(n):
            a = 2 * pi * (i + .5 * (r % 2)) / n - pi / 2
            if r > 0 and abs(a + pi / 2) < .62 or r > 0 and abs(a - 1.5 * pi) < .62: continue
            x, y = cos(a) * rr, sin(a) * rr; c = MA[g.randrange(6)]; p.boule((x, y, z), (.21, .21, .27), c, sub=2); u = V((cos(a), sin(a), 0)); s = V((-sin(a), cos(a), 0)); [p.boule(tuple(V((x, y, z + .06)) + u * .165 + s * k * .08), (.045, .045, .055), N2, sub=1) for k in (-1, 1)]; p.boule(tuple(V((x, y, z - .10)) + u * .17), (.07, .07, .03), N2, sub=1)
    [p.tube([(k * .30, -.62, 2.55), (k * .52, -.84, 1.9), (k * .56, -.98, 1.2), (k * .50, -1.16, .35)], [(.12, .05), (.16, .05), (.13, .05), (.05, .03)], RO, bas='#5a1028', n=8) for k in (-1, 1)]; p.tour((0, 0, 2.42), [(.60, 0), (.86, .10), (.80, .22), (.40, .30)], CR, bas='#c8b48c', n=18)
    q = Piece('coeur', (0, -.80, 1.45)); q.boule((0, -.80, 1.45), (.26, .16, .32), '#ff5f8f', m='lueur', sub=2); L = [p, q]
    for n, k in (('porteG', 1), ('porteD', -1)): d = Piece(n, (k * .46, -.86, 1.45)); d.bloc((k * .23, -1.00, 1.45), (.45, .14, .96), BZ, bas=BZ2, biseau=.05); [d.bloc((k * .23, -1.08, z), (.45, .05, .09), OR, bas=O2, biseau=.015) for z in (1.10, 1.80)]; d.boule((k * .05, -1.11, 1.45), (.07, .05, .09), OR, sub=2); L.append(d)
    t = Piece('tete', (0, 0, 2.70)); t.boule((0, 0, 3.05), (.42, .40, .50), N2, sub=3); t.boule((0, -.16, 3.05), (.40, .30, .52), '#fff3dc', bas='#d8c4a0', sub=3); [t.tube([(k * .27, -.42, 3.16), (k * .16, -.47, 3.24), (k * .05, -.47, 3.17)], [.03, .045, .03], N2, n=6) for k in (-1, 1)]; [t.boule((k * .16, -.44, 3.10), (.055, .03, .05), '#ff5f8f', m='lueur', sub=2) for k in (-1, 1)]; t.tube([(cos(i * .4488) * .12 - .16, -.48, 3.10 + sin(i * .4488) * .12) for i in range(15)], [.018] * 15, OR, n=6, sub=1); t.tube([(-.04, -.46, 3.06), (0, -.60, 2.98), (.03, -.47, 2.90)], [.04, .07, .04], '#e8d4b0', n=7); t.tube([(-.20, -.42, 2.80), (0, -.45, 2.73), (.20, -.42, 2.82)], [.02, .04, .02], RO, n=7)
    t.tour((0, .02, 3.42), [(.02, 0), (.72, 0), (.74, .05), (.40, .08), (.38, .60), (.46, .86), (.02, .88)], NO, bas=N2, n=24); t.tour((0, .02, 3.50), [(.405, 0), (.41, .02), (.40, .16), (.385, .18)], RO, n=24); t.bloc((.30, -.30, 3.66), (.22, .04, .30), CR, rot=(0, .2, .75), biseau=.02); L.append(t)
    for n, k in (('brasG', 1), ('brasD', -1)):
        b = Piece(n, (k * .72, 0, 2.38)); b.boule((k * .82, 0, 2.38), (.32, .30, .28), NO, bas=N2, sub=2); b.tour((k * .82, 0, 2.52), [(.30, 0), (.34, .05), (.10, .16)], OR, bas=O2, n=14); b.tube([(k * .90, 0, 2.3), (k * 1.14, -.08, 1.85), (k * 1.12, -.40, 1.45)], [.19, .16, .24], NO, bas=N2, n=12); b.tour((k * 1.12, -.42, 1.36), [(.20, 0), (.25, .05), (.24, .15), (.18, .17)], CR, n=14); b.boule((k * 1.12, -.50, 1.28), (.17, .19, .15), '#fff3dc', sub=2)
        if k < 0: b.tube([(-1.12, .15, 1.24), (-1.12, -.6, 1.28), (-1.12, -1.75, 1.36)], [.07, .06, .07], BZ, bas=BZ2, n=10); b.tour((-1.12, -1.85, .72), [(.02, 0), (.40, 0), (.44, .08), (.36, .20), (.36, 1.08), (.44, 1.20), (.40, 1.28), (.02, 1.28)], '#a8583a', bas='#5a2c20', n=22); [b.tour((-1.12, -1.85, z), [(.37, 0), (.42, .02), (.42, .09), (.37, .11)], OR, bas=O2, n=22) for z in (.98, 1.60)]
        L.append(b)
    return L
@modele
def estrade(): # un lot : disque de vente vissé au sol, 3,4 m
    p = Piece(); p.tour((0, 0, -.04), [(1.72, 0), (1.70, .08), (1.52, .11), (.02, .11)], BZ, bas=BZ2, n=30); p.tour((0, 0, .05), [(1.40, 0), (1.42, .03), (1.30, .04), (1.28, 0)], JA, n=30); p.tour((0, 0, .06), [(.02, 0), (.62, 0), (.62, .025), (.02, .025)], RG, bas='#8a2438', n=24); [p.boule((cos(a) * 1.55, sin(a) * 1.55, .08), (.07, .07, .04), JA, m='lueur', sub=1) for a in (i * pi / 5 for i in range(10))]; return [p]
@modele
def epee_glu(): # Lame de glu : une regle de relieur, et sa colle d'ambre vert
    p = Piece(); p.tube([(0, .13, 0), (0, -.05, 0)], [.021, .024], BZ, bas=BZ2, n=10); p.boule((0, .155, 0), .036, JA, sub=2); p.bloc((0, -.065, 0), (.062, .055, .26), JA, bas='#b8792e', biseau=.02); p.boule((0, -.066, 0), (.044, .044, .044), '#b9e34a', m='lueur', sub=2)
    p.tube([(0, -.09, 0), (0, -.34, 0), (0, -.80, 0), (0, -.98, 0)], [(.066, .017), (.070, .017), (.078, .016), (.006, .005)], '#e8dcc0', bas='#b8a47c', haut=(1, 0, 0), n=8); p.tube([(0, -.12, .03), (0, -.45, .05), (0, -.88, .02)], [(.016, .022), (.024, .022), (.006, .014)], '#b9e34a', m='lueur', haut=(1, 0, 0), n=8); [p.boule((0, -.3 - i * .19, -.075 - .012 * (i % 2)), (.016, .032, .026 + .008 * (i % 2)), '#a4cc34', sub=2) for i in range(3)]; return [p]
