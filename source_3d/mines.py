# Mines des nains : roche bleutee, glace, bois et laiton. Execute par decor.py (memes outils).
RO, RO2, RO3 = '#7f88a8', '#565c82', '#34365a'      # roche claire, ombre, creux
GL, GL2, GL3 = '#d8f7ff', '#8fd4f5', '#5a96dc'      # glace
BO, BO2, LA, LA2 = '#a8683c', '#6b4030', '#ffcb52', '#b8792e'   # bois, laiton
BR, BR2 = '#ff9a3a', '#ff5a2a'                      # braise
def eclat_glace(p, x, y, z, r, h, rot=(0, 0, 0), m='toon'): p.tour((x, y, z), [(r * .75, 0), (r, h * .22), (r * .72, h * .72), (.01, h)], GL, bas=GL3, rot=rot, n=6, carre=1, m=m)
@modele
def paroi_mine(gr=21): # pan de roche taillee, 3 m x 8 m
    p = Piece(); g = random.Random(gr)
    for j in range(5):
        for i in range(3): p.bloc((-1.05 + i * 1.05 + (.35 if j % 2 else -.1), g.uniform(-.12, .22), .7 + j * 1.75), (1.25, g.uniform(.9, 1.35), 1.95), [RO2, '#626a92', '#4b5078'][(i + j) % 3], bas=RO3, rot=(g.uniform(-.10, .10), g.uniform(-.12, .12), g.uniform(-.16, .16)), biseau=.22, bruit=.10, freq=1.3)
    return [p]
@modele
def paroi_mine2(): # une autre taille, avec un filon de cristal
    p = paroi_mine(58)[0]; [p.boule((-.8 + i * .42, -.62 + .05 * (i % 2), 2.0 + i * .5 + .2 * (i % 2)), (.16, .10, .22), '#8ff0ff', m='lueur', sub=1) for i in range(4)]; return [p]
@modele
def stalactites(): # a accrocher en haut des murs
    p = Piece(); [eclat_glace(p, x, y, 0, r, h, (pi, 0, 0)) for x, y, r, h in ((0, 0, .26, 1.9), (.42, .05, .17, 1.1), (-.38, .04, .20, 1.4), (.72, .1, .12, .7))]; return [p]
@modele
def glacon(): # bouchon de glace 4,6 x 4,2 : BRULANT le fait fondre
    p = Piece(); g = random.Random(31) # des blocs de glace empiles, des stalagmites au pied, des stalactites en haut
    for x, z, l, h, y in ((-1.35, 1.0, 1.9, 2.3, .05), (.55, .95, 2.1, 2.1, -.10), (1.75, 1.5, 1.3, 3.0, .15), (-.55, 2.75, 2.0, 1.9, .0), (1.0, 2.9, 1.7, 1.9, .12), (-1.75, 2.9, 1.2, 2.0, .2)):
        p.bloc((x, y, z), (l, 1.3, h), GL2, bas=GL3, rot=(g.uniform(-.08, .08), g.uniform(-.10, .10), g.uniform(-.14, .14)), biseau=.30, bruit=.10, freq=1.1)
    for q in range(7): eclat_glace(p, -2.1 + q * .7, -.70 + g.uniform(-.12, .08), -.1, g.uniform(.22, .36), g.uniform(.7, 1.7), (g.uniform(-.05, .12), g.uniform(-.14, .14), 0))
    for q in range(5): eclat_glace(p, -1.6 + q * .8, -.72, 3.75, g.uniform(.15, .24), g.uniform(.7, 1.5), (pi, 0, 0))
    return [p]
@modele
def bloc_glace(): # glace a prendre pour marche ou pour prison, 1,6 m
    p = Piece(); p.bloc((0, 0, 0), (1.6, 1.6, 1.6), GL2, bas=GL3, biseau=.20, bruit=.06, freq=1.6); [eclat_glace(p, x, y, .6, .18, .55, (y * .4, x * .4, 0)) for x, y in ((.4, .3), (-.45, -.2), (.1, -.5))]; return [p]
@modele
def brasero(): # coupe de laiton, 1,3 m ; la flamme est a part
    p = Piece(); p.tour((0, 0, 0), [(.52, 0), (.46, .10), (.16, .22), (.13, .62), (.30, .74)], RO2, bas=RO3, n=8, carre=1); p.tour((0, 0, .72), [(.22, 0), (.58, .22), (.66, .40), (.60, .44), (.46, .32)], LA, bas=LA2, n=24); [p.boule((cos(a) * .62, sin(a) * .62, 1.00), .07, LA, sub=1) for a in (i * pi / 4 for i in range(8))]
    [p.boule((cos(i * 2.4) * .26, sin(i * 2.4) * .26, 1.06), (.17, .15, .12), '#3a2a34', sub=1, bruit=.04) for i in range(7)]
    f = Piece('flamme', (0, 0, 1.08)); [f.tour((x, y, 1.05), [(.03, 0), (r, h * .28), (r * .62, h * .6), (.01, h)], c, bas=BR2, n=9, m='lueur') for x, y, r, h, c in ((0, 0, .32, 1.05, '#ffd36b'), (.20, .08, .18, .70, BR), (-.19, -.06, .19, .78, BR), (.02, -.20, .16, .60, '#ffb84a'))]; return [p, f]
@modele
def etai(): # cadre de mine, 5 m de large
    p = Piece(); [p.bloc((k * 2.5, 0, 1.9), (.42, .46, 4.0), BO, bas=BO2, rot=(0, -k * .05, 0), biseau=.07, bruit=.02) for k in (-1, 1)]; p.bloc((0, 0, 4.0), (6.0, .52, .46), BO, bas=BO2, biseau=.07, bruit=.02); [p.bloc((k * 1.95, 0, 3.4), (.26, .30, 1.5), BO2, rot=(0, k * .8, 0), biseau=.05) for k in (-1, 1)]
    [p.bloc((k * 2.45, 0, z), (.52, .56, .16), LA2, biseau=.03) for k in (-1, 1) for z in (.35, 3.5)]; p.tube([(0, -.1, 3.8), (0, -.1, 3.3)], [.02, .02], BO2, n=5, sub=1); p.tour((0, -.1, 2.85), [(.05, 0), (.20, .08), (.20, .34), (.06, .46)], '#ffd98a', bas=BR, m='lueur', n=8); return [p]
@modele
def rail(): # 3 m de voie, le long de Y
    p = Piece(); [p.bloc((0, -1.2 + i * .8, .03), (1.7, .26, .12), BO2, biseau=.03, cuts=1) for i in range(4)]; [p.bloc((k * .55, 0, .14), (.10, 3.02, .12), '#b9c0d8', bas=RO2, biseau=.02, cuts=1) for k in (-1, 1)]; return [p]
@modele
def wagonnet(): # 1,5 x 1,9 m, centre au milieu du bac
    p = Piece(); p.bloc((0, 0, .06), (1.40, 1.85, .82), BO, bas=BO2, biseau=.10); p.bloc((0, 0, .42), (1.12, 1.55, .14), '#2c2440', biseau=.04); [p.bloc((0, y, .06), (1.50, .14, .90), LA2, bas='#7a4a35', biseau=.03) for y in (-.72, .72)]; p.bloc((0, 0, .46), (1.52, 1.95, .10), LA, bas=LA2, biseau=.03) if False else None
    [p.tour((k * .60, y, -.46), [(.27, 0), (.29, .03), (.29, .10), (.22, .13)], '#9aa3c4', bas=RO2, rot=(0, k * pi / 2, 0), n=18) for k in (-1, 1) for y in (-.52, .52)]; [p.boule((g2, y, .50), (.26, .24, .20), c, sub=2, bruit=.05) for g2, y, c in ((-.3, -.4, RO), (.25, -.1, RO2), (-.1, .38, '#8ff0ff'), (.3, .5, RO))]; return [p]
@modele
def stalagmite():
    p = Piece(); [p.tour((x, y, -.1), [(r, 0), (r * .72, h * .3), (r * .34, h * .72), (.02, h)], RO, bas=RO3, rot=(a, b, 0), n=9, bruit=.05) for x, y, r, h, a, b in ((0, 0, .62, 2.3, .03, -.05), (.62, .2, .36, 1.2, -.05, .12), (-.5, .3, .32, .95, .06, -.14))]; return [p]
@modele
def cristaux_glace():
    p = Piece(); g = random.Random(17); [eclat_glace(p, cos(a) * d, sin(a) * d, -.1, r, h, (-sin(a) * i2, cos(a) * i2, 0)) for a, d, r, h, i2 in ((0, 0, .30, 1.7, .05), (.6, .42, .20, 1.1, .35), (2.2, .40, .22, 1.25, .38), (3.7, .44, .18, .85, .5), (5.1, .40, .20, 1.0, .42))]; return [p]
@modele
def source_vapeur(): # bouche de laiton dans la roche : BRULANT en fait un jet
    p = Piece(); g = random.Random(5); p.tour((0, 0, -.05), [(1.15, 0), (1.05, .12), (.86, .20), (.84, .12), (.02, .10)], LA, bas=LA2, n=24); p.tour((0, 0, .06), [(.80, 0), (.80, .03), (.02, .04)], '#8ff0ff', bas=GL3, n=24, m='lueur'); [p.boule((cos(a) * 1.15, sin(a) * 1.15, .05), (g.uniform(.2, .34), g.uniform(.2, .3), .2), RO, bas=RO3, sub=2, bruit=.06) for a in (i * .7 for i in range(9))]; return [p]
def maison_nain(l, w, h, porte, gr): # maison basse, pierre et laiton, cheminee
    p = Piece(); p.bloc((0, 0, h / 2), (l, w, h), RO, bas=RO2, biseau=.22, bruit=.05, freq=1.5); [p.bloc((x, y, h / 2), (.5, .5, h + .1), RO2, bas=RO3, biseau=.10) for x in (-l / 2, l / 2) for y in (-w / 2, w / 2)]
    p.bloc((0, 0, h + .18), (l + .7, w + .7, .40), LA2, bas='#7a4a35', biseau=.10); p.tour((0, 0, h + .35), [(1.0, 0), (.86, .5), (.52, 1.0), (.20, 1.2)], '#c8553d', bas='#8a3a3a', ech=(l * .52, w * .52), n=8, carre=1); p.bloc((l * .28, w * .2, h + 1.3), (.55, .55, 1.5), RO2, bas=RO3, biseau=.08); p.tour((l * .28, w * .2, h + 2.0), [(.34, 0), (.34, .14), (.24, .18)], BR, m='lueur', n=10)
    porteb(p, 0, -w / 2 - .06, porte); [fenetre(p, k * l * .33, -w / 2 - .04, 1.15, .8) for k in (-1, 1)]; p.tour((0, -w / 2 - .10, 2.15), [(.26, 0), (.28, .03), (.28, .08), (.18, .11)], LA, rot=(pi / 2, 0, 0), n=6, carre=1); return [p]
@modele
def maison_naine(): return maison_nain(3.6, 3.0, 2.2, '#3f7fc9', 1)
@modele
def maison_naine2(): return maison_nain(4.6, 3.4, 2.4, '#3f9f8a', 2)
@modele
def foyer(): # le grand feu de Braseval, 5 m ; flamme a part
    p = Piece(); p.tour((0, 0, 0), [(2.7, 0), (2.6, .25), (2.1, .30), (2.0, .62), (1.6, .66)], RO, bas=RO3, n=8, carre=1); p.tour((0, 0, .55), [(1.2, 0), (1.95, .55), (2.05, .85), (1.9, .92), (1.5, .55)], LA, bas=LA2, n=32); [p.bloc((cos(a) * 2.35, sin(a) * 2.35, .75), (.45, .45, 1.1), RO2, bas=RO3, rot=(0, 0, a), biseau=.08) for a in (i * pi / 2 + pi / 4 for i in range(4))]
    [p.boule((cos(i * 2.4) * (.4 + .1 * i), sin(i * 2.4) * (.4 + .1 * i), 1.22), (.42, .36, .26), '#3a2a34', sub=2, bruit=.08) for i in range(9)]; f = Piece('flamme', (0, 0, 1.2)); [f.tour((x, y, 1.15), [(.06, 0), (r, h * .26), (r * .6, h * .6), (.01, h)], c, bas=BR2, n=11, m='lueur') for x, y, r, h, c in ((0, 0, .85, 2.9, '#ffd36b'), (.6, .2, .48, 1.9, BR), (-.55, -.2, .50, 2.1, BR), (.05, -.62, .42, 1.6, '#ffb84a'), (-.1, .6, .44, 1.7, '#ffb84a'))]; return [p, f]
# ---------------- creatures
@modele
def givrelin(): # encrier pris dans la glace ; la carapace est a part
    p = encrier()[0]; c = Piece('armure'); g = random.Random(12); c.tour((0, .06, .10), [(.50, 0), (.56, .16), (.46, .42), (.20, .58), (.02, .62)], GL2, bas=GL3, n=9, carre=1, ech=(1, .88)); [eclat_glace(c, cos(a) * .34, .08 + sin(a) * .28, .34 + .1 * (i % 2), .11, g.uniform(.34, .5), (-sin(a) * .7, cos(a) * .7, 0)) for i, a in enumerate((.1, .8, 1.57, 2.3, 3.05))]
    eclat_glace(c, 0, .08, .58, .14, .52); return [p, c]
@modele
def grelon(): # boule de givre qui roule
    p = Piece(); p.boule((0, 0, .42), (.38, .38, .38), GL2, bas=GL3, sub=3, bruit=.05, freq=3)
    for i in range(46):
        z = 1 - 2 * (i + .5) / 46; a = i * 2.39996; d = V((cos(a) * math.sqrt(1 - z * z), sin(a) * math.sqrt(1 - z * z), z))
        if d.y < -.66 and abs(d.x) < .66 and d.z > -.55: continue
        c = V((0, 0, .42)); p.tube([c + d * .30, c + d * .47, c + d * (.60 + .06 * (i % 3))], [.10, .075, .004], GL, bas=GL2, n=5, sub=1)
    p.boule((0, -.20, .42), (.28, .20, .26), '#2c2a5e', sub=3)
    for k in (-1, 1): p.boule((k * .11, -.39, .47), (.060, .03, .075), '#8ff0ff', m='lueur', sub=2); p.tube([(k * .03, -.40, .57), (k * .19, -.35, .62)], [.016, .013], GL, n=5, sub=1)
    p.tube([(-.07, -.40, .31), (0, -.41, .34), (.07, -.40, .31)], [.012] * 3, GL, n=5, sub=1); return [p]
@modele
def colosse(): # rocher de mine pris par le givre. Pieces : corps, brasG, brasD, piedG, piedD, armure
    c = Piece('corps', (0, 0, .55)); g = random.Random(6); c.bloc((0, 0, 1.15), (1.35, 1.05, 1.30), RO, bas=RO2, biseau=.26, bruit=.07, freq=1.6); c.bloc((0, -.08, 1.98), (.86, .78, .56), RO2, bas=RO3, biseau=.18, bruit=.05, freq=2); c.bloc((0, -.50, 2.10), (.80, .14, .14), RO, bas=RO2, biseau=.05)
    for k in (-1, 1): c.boule((k * .20, -.48, 1.96), (.085, .05, .06), '#8ff0ff', m='lueur', sub=2)
    c.tour((0, -.55, 1.25), [(.24, 0), (.26, .03), (.24, .07), (.10, .09)], '#8ff0ff', bas=GL3, rot=(pi / 2, 0, 0), n=6, carre=1, m='lueur'); L = [c]
    for k, n in ((1, 'G'), (-1, 'D')):
        b = Piece('bras' + n, (k * .82, 0, 1.55)); b.boule((k * .84, 0, 1.55), (.30, .30, .28), RO, bas=RO2, sub=2, bruit=.05); b.bloc((k * 1.02, -.06, 1.12), (.36, .38, .62), RO2, bas=RO3, biseau=.10, bruit=.04); b.bloc((k * 1.10, -.14, .62), (.54, .56, .52), RO, bas=RO2, biseau=.15, bruit=.05)
        j = Piece('pied' + n, (k * .38, 0, .5)); j.bloc((k * .40, -.04, .28), (.50, .62, .60), RO2, bas=RO3, biseau=.14, bruit=.04); L += [b, j]
    a = Piece('armure', (0, 0, 1.2)); [eclat_glace(a, x, y, z, r, h, (rx, ry, 0)) for x, y, z, r, h, rx, ry in ((0, .20, 1.75, .30, 1.0, -.35, 0), (.42, .10, 1.65, .26, .85, -.2, .55), (-.42, .10, 1.65, .26, .85, -.2, -.55), (.25, .45, 1.2, .24, .8, -.9, .3), (-.25, .45, 1.2, .24, .8, -.9, -.3))]
    a.bloc((0, -.50, 1.18), (1.10, .26, .74), GL2, bas=GL3, biseau=.12, bruit=.05); [a.boule((k * .84, -.02, 1.66), (.40, .38, .30), GL2, bas=GL3, sub=2, bruit=.06) for k in (-1, 1)]; return L + [a]
@modele
def lampe_naine(): # lanterne sur pied, la flamme est a part
    p = Piece(); p.tour((0, 0, 0), [(.26, 0), (.24, .08), (.08, .16), (.06, 1.25)], LA2, bas='#7a4a35', n=8, carre=1); p.tour((0, 0, 1.25), [(.20, 0), (.24, .05), (.20, .09)], LA, bas=LA2, n=8, carre=1); [p.tube([(cos(a) * .18, sin(a) * .18, 1.32), (cos(a) * .18, sin(a) * .18, 1.70)], [.018, .018], LA2, n=5, sub=1) for a in (i * pi / 2 + .78 for i in range(4))]; p.tour((0, 0, 1.68), [(.26, 0), (.20, .10), (.05, .22), (.02, .30)], LA, bas=LA2, n=8, carre=1)
    p.tour((0, 0, 1.34), [(.10, 0), (.11, .10), (.02, .12)], '#4a4468', n=8); f = Piece('flamme', (0, 0, 1.36)); f.tour((0, 0, 1.36), [(.03, 0), (.13, .10), (.08, .22), (.01, .34)], '#ffd36b', bas=BR, n=8, m='lueur'); return [p, f]
@modele
def piment(): # buisson de piments-braises
    p = Piece(); g = random.Random(8); [p.tube([(0, 0, 0), (cos(a) * .16, sin(a) * .16, .26), (cos(a) * .32, sin(a) * .32, .34 + .1 * (i % 2))], [.03, .024, .010], '#4f7a5a', n=5, sub=2) for i, a in enumerate(q * 1.05 for q in range(6))]; [p.boule((cos(a) * r, sin(a) * r, z), (.15, .11, .035), ['#5fae6a', '#7fd08a'][i % 2], bas='#2f6a4a', rot=(0, .4, a), sub=2) for i, (a, r, z) in enumerate((q * .7, .20 + .10 * (q % 3), .30 + .05 * (q % 3)) for q in range(9))]
    for i in range(6): a = i * 1.05 + .4; x, y = cos(a) * .27, sin(a) * .27; p.tube([(x, y, .36), (x * 1.12, y * 1.12, .26), (x * 1.02, y * 1.02, .10)], [.050, .046, .006], BR2, bas='#ff9a3a', n=8, sub=3, m='lueur'); p.boule((x, y, .37), (.045, .045, .025), '#2f6a4a', sub=1)
    return [p]
@modele
def lac_glace(): # nappe gelee, rayon 10
    p = Piece(); g = random.Random(4); n = 40; p.tour((0, 0, 0), [(10.3, -.02), (10.0, .05), (6.0, .06), (.02, .06)], '#a9e2fb', bas=GL2, n=n)
    for i in range(9): # felures
        a = i * .7; L = [(cos(a) * 1.0, sin(a) * 1.0, .065)]; [L.append((L[-1][0] + cos(a + g.uniform(-.6, .6)) * 2.1, L[-1][1] + sin(a + g.uniform(-.6, .6)) * 2.1, .065)) for q in range(4)]; p.tube(L, [(.05, .008)] * 4 + [(.01, .004)], '#eaffff', haut=(0, 0, 1), n=5, sub=1)
    for i in range(22): a = i * 2.39996; r = 9.7 + g.uniform(-.2, .5); p.boule((cos(a) * r, sin(a) * r, .02), (g.uniform(.4, .9), g.uniform(.3, .7), g.uniform(.08, .2)), GL, bas=GL2, rot=(0, 0, a), sub=2, bruit=.05)
    return [p]
@modele
def porte_fourneau(): # la gueule du Grand Fourneau, 5 m
    p = Piece(); p.tour((0, .2, 2.4), [(3.0, 0), (3.1, .3), (2.7, .7), (2.3, .8)], RO2, bas=RO3, rot=(pi / 2, 0, 0), n=12, carre=1); p.tour((0, -.35, 2.4), [(2.35, 0), (2.45, .10), (2.45, .30), (2.0, .38), (1.9, .20)], LA, bas=LA2, rot=(pi / 2, 0, 0), n=28); p.tour((0, -.20, 2.4), [(1.95, 0), (1.95, .06), (.02, .07)], '#171029', rot=(pi / 2, 0, 0), n=28)
    [p.boule((cos(a) * 2.2, -.72, 2.4 + sin(a) * 2.2), .13, LA, sub=2) for a in (i * pi / 6 for i in range(12))]; [p.bloc((k * 3.1, .1, 1.5), (.9, 1.2, 3.2), RO, bas=RO3, biseau=.16, bruit=.05) for k in (-1, 1)]; p.bloc((0, 0, 5.3), (3.4, 1.0, .7), RO, bas=RO2, biseau=.16)
    p.tour((0, -.55, 5.3), [(.30, 0), (.34, .05), (.30, .10), (.10, .12)], BR, bas=BR2, rot=(pi / 2, 0, 0), n=6, carre=1, m='lueur'); [eclat_glace(p, -1.5 + i * .75, -.5, 4.55 + .12 * (i % 2), .2, .7 + .25 * (i % 3), (pi, 0, 0)) for i in range(5)]; return [p]
@modele
def epee_braise(): # Lame de braise : acier noir et coeur rouge
    p = Piece(); p.tube([(0, .13, 0), (0, -.05, 0)], [.020, .023], '#3a2a34', n=10); p.boule((0, .155, 0), .036, LA, sub=2); p.bloc((0, -.065, 0), (.060, .060, .32), LA, bas=LA2, biseau=.02); [p.bloc((0, -.10, k * .15), (.05, .12, .05), LA, bas=LA2, biseau=.015) for k in (-1, 1)]; p.boule((0, -.066, 0), (.042, .040, .042), BR2, m='lueur', sub=2)
    p.tube([(0, -.09, 0), (0, -.34, 0), (0, -.76, .01), (0, -1.0, 0)], [(.062, .018), (.072, .018), (.078, .016), (.004, .003)], '#5a5478', bas='#3a3454', haut=(1, 0, 0), n=8); p.tube([(0, -.12, 0), (0, -.45, .01), (0, -.86, .006)], [(.018, .021), (.022, .021), (.004, .012)], BR, bas=BR2, m='lueur', haut=(1, 0, 0), n=8); return [p]
