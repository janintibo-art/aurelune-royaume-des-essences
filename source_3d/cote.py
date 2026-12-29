# La Cote des Brumes. Execute par decor.py (memes outils). Noms de couleurs en CO_ pour ne rien ecraser.
CO_G, CO_G2, CO_G3, CO_E = '#e6fbff', '#a9e2f7', '#5fa8d8', '#f4ffff'
@modele
def glacon_mer(): # la galette de glace qui pousse sur un remous : 3 m de large, le dessus a 0
    p = Piece(); n = 9
    p.boule((0, 0, -.30), (1.52, 1.52, .34), CO_G2, bas=CO_G3, sub=3, bruit=.10, freq=1.6)
    p.boule((0, 0, -.12), (1.42, 1.42, .13), CO_G, bas=CO_G2, sub=3, bruit=.05, freq=2.0)
    for i in range(n): a = 2 * pi * i / n + .2 * sin(i * 2.3); h = .18 + .16 * abs(sin(i * 1.9)); p.tour((cos(a) * 1.38, sin(a) * 1.38, -.16), [(.13, 0), (.11, h * .6), (.004, h)], CO_E, rot=(-.35 * sin(a), .35 * cos(a), 0), n=5, carre=1)
    return [p]
@modele
def remous(): # une tache claire qui tourne sur l'eau : trois virgules d'ecume
    p = Piece()
    for k in range(3):
        P = []; R = []
        for i in range(11): t = i / 10; a = k * 2 * pi / 3 + t * 2.6; r = .28 + 1.05 * t; P.append((cos(a) * r, sin(a) * r, .03)); q = .015 + .10 * sin(pi * min(1, t * 1.05)); R.append((q, .02))
        p.tube(P, R, CO_E, haut=(0, 0, 1), n=6, m='lueur', sub=2)
    return [p]
CO_B, CO_B2, CO_V, CO_V2, CO_R, CO_R2, CO_T, CO_T2, CO_F, CO_F2, CO_S = '#a8845c', '#5f4636', '#f6efe0', '#c9bda6', '#e2583f', '#9c3233', '#3f9aa0', '#23606c', '#8b9bb0', '#4d5a72', '#f2dcae'
@modele
def rocher_mer(): # rocher rond, moussu en bas, blanchi en haut
    p = Piece(); p.boule((0, 0, .5), (1.05, .90, .95), CO_F, bas='#33506a', sub=3, bruit=.24, freq=1.5); p.boule((.75, -.35, .18), (.50, .44, .42), CO_F, bas='#33506a', sub=2, bruit=.18, freq=2.0); p.boule((-.1, .05, 1.18), (.52, .46, .26), '#e4ebee', bas=CO_F, sub=2, bruit=.14, freq=2.2)
    for a, z, r in ((-1.9, .28, .13), (-1.3, .20, .10), (.3, .30, .12), (2.4, .26, .12)): p.tour((cos(a) * .98, sin(a) * .86, z), [(r, -.02), (r * .8, r * .7), (r * .35, r * 1.1), (.01, r * .9)], CO_V, bas=CO_V2, rot=(-sin(a) * .9, cos(a) * .9, 0), n=8, carre=1)
    return [p]
@modele
def pin_mer(): # pin couche par le vent
    p = Piece(); p.tube([(0, 0, -.2), (.15, 0, 1.0), (.55, .05, 2.1), (1.15, .05, 2.9), (1.75, 0, 3.3)], [.30, .22, .17, .13, .05], '#8a6a55', bas='#4f3a3c', n=9, bruit=.03, sub=3); p.tube([(.45, 0, 1.9), (.10, .25, 2.7), (-.15, .3, 3.1)], [.12, .09, .03], '#8a6a55', n=6, sub=2)
    for x, y, z, q in ((1.5, 0, 3.55, 1.0), (.55, .1, 3.45, .78), (-.25, .3, 3.30, .55), (2.25, -.1, 3.25, .60)): p.boule((x, y, z), (q * .95, q * .75, q * .30), '#2c7a63', bas='#1a4a4c', sub=2, bruit=.10); p.cartes((x, y, z + .06), (q * 1.15, q * .95, q * .42), int(26 * q), .34, '#4fae7c', bas='#1f5f58')
    return [p]
@modele
def oyat(): # touffe d'herbe de dune
    p = Piece(); g = random.Random(5)
    for i in range(9): a = g.uniform(0, 2 * pi); l = g.uniform(.35, .75); x, y = cos(a) * .06, sin(a) * .06; p.tube([(x, y, -.02), (x + cos(a) * l * .2, y + sin(a) * l * .2, l * .7), (x + cos(a) * l * .65, y + sin(a) * l * .65, l * .95)], [(.022, .006), (.016, .005), (.003, .002)], '#b9d07a', bas='#4f8a5a', n=4, sub=2)
    return [p]
@modele
def coquillage(): # une coquille en eventail et un bigorneau
    p = Piece()
    for i in range(7): a = (i - 3) * .30; p.tube([(0, 0, .02), (sin(a) * .10, -cos(a) * .10, .06), (sin(a) * .20, -cos(a) * .20, .03)], [(.012, .010), (.024, .014), (.020, .008)], '#ffd2c2', bas='#e08a80', n=5, sub=2)
    p.tour((.30, .10, 0), [(.07, 0), (.075, .04), (.05, .09), (.02, .14), (.003, .17)], '#e9c98a', bas='#a5743f', rot=(.5, .3, 0), n=8); return [p]
@modele
def bois_flotte():
    p = Piece(); p.tube([(-.8, 0, .06), (-.2, .10, .10), (.4, -.02, .08), (.9, .08, .16)], [.05, .09, .08, .03], '#d3c4ae', bas='#8a7a6c', n=7, sub=3); p.tube([(.1, .03, .1), (.25, .3, .26), (.30, .42, .42)], [.05, .035, .01], '#d3c4ae', n=6, sub=2); return [p]
@modele
def ponton(): # 4 m de planches sur pilotis ; le dessus a 0
    p = Piece(); g = random.Random(2)
    for i in range(9): p.bloc((g.uniform(-.05, .05), -1.78 + i * .445, -.06), (2.5 + g.uniform(-.1, .1), .40, .11), mix_hex(CO_B, CO_V2, g.random() * .5), bas=CO_B2, rot=(0, g.uniform(-.02, .02), g.uniform(-.02, .02)), biseau=.03, cuts=1)
    for x in (-1.05, 1.05): p.bloc((x, 0, -.20), (.16, 4.0, .18), CO_B2, biseau=.03, cuts=1)
    for x in (-1.12, 1.12):
        for y in (-1.6, 1.6): p.tube([(x, y, -3.2), (x, y, -1.0), (x, y, .28)], [.14, .12, .12], '#7d6250', bas='#2f4a50', n=8, sub=1); p.tube([(x + cos(a) * .135, y + sin(a) * .135, .08) for a in (i * pi / 4 for i in range(9))], [.03] * 9, CO_V2, n=5, sub=1)
    return [p]
def mix_hex(a, b, t): A = [int(a[i:i + 2], 16) for i in (1, 3, 5)]; B = [int(b[i:i + 2], 16) for i in (1, 3, 5)]; return '#%02x%02x%02x' % tuple(int(x + (y - x) * t) for x, y in zip(A, B))
def co_cabane(c1, c2, gr=1): # cabane de Loutrin : une coque de bateau retournee sur des murs de planches, porte ronde vers -Y ; 4 m
    p = Piece(); g = random.Random(gr)
    for i in range(14): a = i * 2 * pi / 14 + .11; p.bloc((cos(a) * 1.72, sin(a) * 1.98, .85), (.12, .84, 1.75), mix_hex(CO_V, CO_V2, g.random()), bas='#9a8a7a', rot=(0, 0, math.atan2(sin(a) / 1.98, cos(a) / 1.72)), biseau=.03, cuts=1)
    p.tour((0, 0, 0), [(1.95, 0), (1.98, .14), (1.80, .20)], CO_F, bas=CO_F2, n=20, ech=(1, 1.12))
    N = 7
    for i in range(N): # les virures de la coque
        a = pi * (i + .5) / N; X, H = cos(a), sin(a); q = [(X * .35, -2.75, 1.75 + H * .75), (X * 1.55, -2.0, 1.62 + H * 1.35), (X * 2.02, -.4, 1.55 + H * 1.62), (X * 1.95, 1.2, 1.55 + H * 1.52), (X * 1.40, 2.45, 1.62 + H * 1.15)]; p.tube(q, [(.10, .05), (.36, .07), (.50, .08), (.48, .08), (.34, .06)], c1 if i % 2 else mix_hex(c1, c2, .35), bas=c2, haut=(X, 0, H), n=8, sub=3)
    p.tube([(0, -3.05, 2.35), (0, -2.1, 3.12), (0, -.4, 3.30), (0, 1.2, 3.20), (0, 2.55, 2.82)], [.09, .10, .11, .10, .08], CO_V, bas=CO_V2, n=8, sub=3)
    p.tour((0, -2.02, .86), [(.74, -.10), (.76, .08), (.60, .16), (.57, .14)], CO_V, bas=CO_B, rot=(pi / 2, 0, 0), n=22); p.tour((0, -1.98, .86), [(.58, 0), (.58, .10), (.01, .12)], c2, rot=(pi / 2, 0, 0), n=20); p.boule((.30, -2.14, .84), .05, '#ffd76a', sub=1)
    for k in (-1, 1): a = -pi / 2 + k * .95; x, y = cos(a) * 1.78, sin(a) * 2.05; p.tour((x, y, 1.12), [(.34, -.08), (.35, .05), (.26, .09), (.25, .05), (.01, .06)], CO_V, bas=CO_B, rot=(pi / 2, 0, a + pi / 2), n=14); p.tour((x, y, 1.12), [(.25, 0), (.25, .08), (.01, .09)], '#ffe9a8', rot=(pi / 2, 0, a + pi / 2), n=14, m='lueur')
    p.tube([(1.0, .9, 2.4), (1.05, .9, 3.5), (1.25, .8, 3.75)], [.13, .12, .14], CO_F2, n=8, sub=1); p.tube([(cos(a) * .30 - 1.05, -2.10 - .04 * i % 2, .95 + sin(a) * .30) for i, a in enumerate(i * pi / 6 for i in range(13))], [.055] * 13, CO_R, n=6, sub=1); p.bloc((0, -2.5, .05), (1.3, .7, .12), CO_B, biseau=.03, cuts=1); return [p]
@modele
def cabane(): return co_cabane(CO_T, CO_T2, 1)
@modele
def cabane2(): return co_cabane(CO_R, CO_R2, 2)
@modele
def cabane3(): return co_cabane('#e8b04a', '#a8702c', 3)
@modele
def barque(): # 3,6 m, la quille a 0
    p = Piece(); N = 7
    for i in range(N): a = pi + pi * (i + .5) / N; X, H = cos(a), sin(a); p.tube([(X * .12, -1.95, .78 + H * .25), (X * .62, -1.1, .70 + H * .56), (X * .78, 0, .66 + H * .60), (X * .70, 1.1, .68 + H * .55), (X * .42, 1.75, .74 + H * .42)], [(.06, .03), (.17, .035), (.20, .035), (.19, .035), (.12, .03)], CO_V if i in (0, N - 1) else CO_T, bas=CO_T2, haut=(X, 0, H), n=6, sub=3)
    p.tube([(-.12, -1.98, .82), (-.70, -1.1, .74), (-.86, 0, .70), (-.78, 1.1, .72), (-.46, 1.80, .78), (.46, 1.80, .78), (.78, 1.1, .72), (.86, 0, .70), (.70, -1.1, .74), (.12, -1.98, .82)], [.05] * 10, CO_B, bas=CO_B2, n=7, sub=2); [p.bloc((0, y, .50), (1.35, .30, .07), CO_B, bas=CO_B2, biseau=.02, cuts=1) for y in (-.7, .55)]
    [p.tube([(k * .3, -1.0, .60), (k * .5, .4, .72), (k * .75, 1.9, 1.0)], [.03, .03, .03], CO_B2, n=6, sub=1) for k in (-1, 1)]; return [p]
@modele
def sechoir(): # filets et poissons qui sechent, 2,6 m
    p = Piece(); [p.tube([(k * 1.3, y, 0), (k * 1.25, 0, 2.2)], [.07, .05], CO_B, bas=CO_B2, n=7, sub=1) for k in (-1, 1) for y in (-.45, .45)]; p.tube([(-1.5, 0, 2.15), (0, 0, 2.10), (1.5, 0, 2.15)], [.055] * 3, CO_B, n=7, sub=1)
    for i in range(9): x = -1.05 + i * .20; p.tube([(x, 0, 2.1), (x + .03, .04, 1.4), (x + .10, .02, .75 + .12 * sin(i * 1.4))], [.012] * 3, '#e9dfc6', n=4, sub=2)
    for i in range(5): z = 1.85 - i * .24; p.tube([(-1.08, 0, z), (-.3, .05, z - .06), (.62, .02, z)], [.011] * 3, '#e9dfc6', n=4, sub=2)
    for x, c in ((.85, '#8fb8c8'), (1.05, '#e59a7a')): p.boule((x, 0, 1.68), (.06, .10, .22), c, bas='#f2efe4', sub=2); p.bloc((x, 0, 1.42), (.02, .16, .12), c, biseau=.01, cuts=1); p.tube([(x, 0, 2.1), (x, 0, 1.88)], [.01, .01], CO_V, n=4, sub=1)
    for x in (-.8, -.2, .4): p.boule((x, .03, .72), .07, CO_R, sub=1)
    return [p]
@modele
def fanal(): # lampe de quai, 2,4 m
    p = Piece(); p.tube([(0, 0, -.3), (0, 0, 1.6), (.05, 0, 2.2), (.35, 0, 2.42), (.55, 0, 2.30)], [.09, .07, .06, .05, .03], CO_B, bas=CO_B2, n=7, sub=2); p.tour((.55, 0, 1.78), [(.10, 0), (.13, .04), (.13, .06)], CO_T2, n=8); p.boule((.55, 0, 1.98), (.115, .115, .15), '#ffe49a', m='lueur', sub=2); p.tour((.55, 0, 2.10), [(.17, 0), (.10, .10), (.02, .16)], CO_T2, n=8); return [p]
@modele
def phare(): # le phare eteint, 13 m ; la flamme et le faisceau sont a part
    p = Piece(); p.tour((0, 0, -.3), [(2.6, 0), (2.65, .5), (2.2, .8)], CO_F, bas=CO_F2, n=16, carre=1)
    for i in range(5): z0, z1 = .5 + i * 1.75, .5 + (i + 1) * 1.75; r0, r1 = 1.95 - i * .16, 1.95 - (i + 1) * .16; p.tour((0, 0, 0), [(r0, z0), (r0 + .02, z0 + .05), (r1 + .02, z1)], CO_V if i % 2 else CO_R, bas=CO_V2 if i % 2 else CO_R2, n=26)
    p.tour((0, 0, 9.2), [(1.12, 0), (1.75, .12), (1.80, .34), (1.05, .36)], CO_V, bas=CO_F2, n=22); [p.tube([(cos(a) * 1.68, sin(a) * 1.68, 9.5), (cos(a) * 1.68, sin(a) * 1.68, 10.2)], [.035, .035], CO_F2, n=5, sub=1) for a in (i * pi / 6 for i in range(12))]; p.tube([(cos(a) * 1.68, sin(a) * 1.68, 10.2) for a in (i * pi / 10 for i in range(21))], [.045] * 21, CO_F2, n=5, sub=1)
    [p.tube([(cos(a) * .95, sin(a) * .95, 9.5), (cos(a) * .95, sin(a) * .95, 11.4)], [.05, .05], CO_F2, n=6, sub=1) for a in (i * pi / 4 for i in range(8))]; p.tour((0, 0, 11.4), [(1.25, 0), (1.20, .12), (.75, .75), (.18, 1.15), (.10, 1.5), (.01, 1.8)], CO_R, bas=CO_R2, n=20); p.tour((0, 0, 9.5), [(.55, 0), (.60, .30), (.80, .45), (.62, .45), (.5, .30)], '#d9a83a', bas='#8a6238', n=14)
    p.tour((0, -1.90, 1.45), [(.62, -.2), (.66, .06), (.50, .16), (.46, .12)], CO_V, bas=CO_F, rot=(pi / 2, 0, 0), n=18, ech=(1, 1.35)); p.tour((0, -1.84, 1.45), [(.48, 0), (.48, .10), (.01, .12)], CO_T2, rot=(pi / 2, 0, 0), n=18, ech=(1, 1.35)); [p.tour((sin(z) * 1.0 * (1.95 - z * .09), -cos(z) * (1.95 - z * .09), z), [(.22, -.1), (.24, .05), (.16, .09), (.01, .06)], CO_V, rot=(pi / 2, 0, z), n=12) for z in (3.9, 5.6, 7.4)]
    f = Piece('flamme', (0, 0, 10.3)); f.boule((0, 0, 10.35), (.42, .42, .62), '#ffb03a', m='lueur', sub=2); f.boule((0, 0, 10.25), (.26, .26, .38), '#fff6cf', m='lueur', sub=2); return [p, f]
@modele
def epave(): # la moitie d'un voilier echoue, 8 m, penche
    p = Piece(); N = 9; ro = .28
    def q(x, y, z): return (x * cos(ro) - z * sin(ro), y, x * sin(ro) + z * cos(ro))
    for i in range(N):
        if i == 2: continue
        a = pi * (.06 + .88 * (i + .5) / N) + pi; X, H = cos(a), sin(a); p.tube([q(X * w, y, 2.3 + H * h) for y, w, h in ((-4.2, .25, .5), (-3.0, 1.15, 1.5), (-1.2, 1.85, 2.2), (.8, 2.0, 2.3), (2.3 + .7 * sin(i * 2.1), 1.95, 2.25))], [(.12, .06), (.34, .08), (.44, .09), (.44, .09), (.40, .08)], mix_hex('#8a6a55', '#5a4a50', (i % 3) * .4), bas='#33403f', haut=q(X, 0, H), n=7, sub=3)
    for y in (-2.0, -.3, 1.4, 2.9, 4.0): P = [q(cos(a) * 1.75, y, 2.3 + sin(a) * 2.1) for a in (pi + pi * k / 8 for k in range(9))]; p.tube(P if y < 3.5 else P[2:], [.11] * (9 if y < 3.5 else 7), '#5f4636', bas='#2f3a3c', n=6, sub=1)
    p.tube([q(0, -3.6, 2.2), q(.1, -5.4, 3.2)], [.12, .06], CO_B, n=7, sub=1); p.tube([q(0, -.6, .6), q(.05, -.6, 4.4), q(.3, -.5, 6.6)], [.20, .16, .10], CO_B, bas=CO_B2, n=9, sub=2); p.tube([q(-1.5, -.6, 5.2), q(1.6, -.6, 5.0)], [.09, .07], CO_B, n=7, sub=1)
    for i in range(4): x = -1.2 + i * .62; p.tube([q(x, -.72, 5.1), q(x + .1, -.95, 4.2), q(x + .15 * sin(i * 2), -.7, 3.3 - .5 * (i % 2))], [(.32, .015), (.34, .015), (.16, .01)], '#e9dfc6', bas='#b3a68e', haut=(0, 1, 0), n=6, sub=3)
    p.bloc(q(0, -2.6, 2.35), (1.9, 1.9, .10), CO_B, bas=CO_B2, rot=(0, -ro, 0), biseau=.03); return [p]
@modele
def echelle(): # l'echelle de la falaise, 9 m, contre la roche
    p = Piece(); [p.tube([(k * .42, 0, 0), (k * .42, .25, 9.2)], [.06, .06], CO_B, bas=CO_B2, n=7, sub=1) for k in (-1, 1)]; [p.tube([(-.48, .03 * i * .55, .3 + i * .42), (.48, .03 * i * .55, .3 + i * .42)], [.04, .04], CO_V2, n=6, sub=1) for i in range(21)]; [p.boule((k * .42, .25, 9.3), .10, CO_R, sub=1) for k in (-1, 1)]; return [p]
@modele
def casier(): # casier a homards, 0,8 m
    p = Piece(); [p.tube([(cos(a) * .34, y, .04 + sin(a) * .42) for a in (i * pi / 8 for i in range(9))], [.025] * 9, CO_B, n=5, sub=1) for y in (-.45, -.15, .15, .45)]; [p.tube([(cos(a) * .34, -.48, .04 + sin(a) * .42), (cos(a) * .34, .48, .04 + sin(a) * .42)], [.018, .018], CO_V2, n=4, sub=1) for a in (i * pi / 6 for i in range(7))]; p.bloc((0, 0, .03), (.75, 1.0, .06), CO_B2, biseau=.02, cuts=1); p.boule((.3, -.6, .12), .12, CO_R, sub=1); return [p]
@modele
def porte_mer(): # le Seuil englouti : une arche de nacre et deux conques, 7 m
    p = Piece(); W = '#dfeef0'; W2 = '#7fa8b8'
    p.tube([(cos(a) * 3.0, 0, 2.2 + sin(a) * 3.4) for a in (pi * i / 12 for i in range(13))], [(.62, .85)] * 13, W, bas=W2, haut=(0, 1, 0), n=10, sub=1); [p.tour((k * 3.0, 0, -.3), [(1.15, 0), (1.10, .5), (.75, .7), (.72, 2.5)], W, bas=W2, n=10, carre=1) for k in (-1, 1)]
    for i in range(9): a = pi * (i + .5) / 9; p.tube([(cos(a) * 3.2, -.1, 2.2 + sin(a) * 3.6), (cos(a) * 3.9, -.05, 2.2 + sin(a) * 4.4), (cos(a) * 4.2, .1, 2.2 + sin(a) * 4.8)], [(.40, .20), (.34, .16), (.10, .06)], '#ffd2c2', bas='#c9707a', haut=(0, 1, 0), n=7, sub=2)
    for k in (-1, 1): p.tour((k * 4.6, -.6, 0), [(.9, 0), (1.0, .4), (.72, .9), (.42, 1.4), (.18, 1.9), (.02, 2.2)], '#ffd2c2', bas='#b8607a', rot=(.2, k * .25, 0), n=12); p.tube([(k * 4.6 + cos(a) * (1.02 - a * .055), -.6 + sin(a) * (1.02 - a * .055), .25 + a * .13) for a in (i * pi / 5 for i in range(24))], [.10 - i * .003 for i in range(24)], '#fff3ea', n=5, sub=1)
    for i in range(3): p.bloc((0, -1.2 - i * .5, .24 - i * .12), (5.0 + i * .8, .6, .16), W, bas=W2, biseau=.04)
    f = Piece('voile', (0, 0, 2.6)); f.bloc((0, .2, 2.6), (5.0, .12, 5.6), '#123c4c', bas='#0a2230', biseau=.02); [f.tube([(-2.2 + .1 * i, .10, 4.6 - i * .75), (-.8, .08, 4.8 - i * .75), (.7, .08, 4.5 - i * .75), (2.2 - .1 * i, .10, 4.7 - i * .75)], [(.05, .02)] * 4, '#8fe6f0', haut=(0, 1, 0), n=5, sub=3, m='lueur') for i in range(6)]; return [p, f]
@modele
def nacre_or(): # une grande coquille ouverte et sa perle
    p = Piece()
    for k, rz in ((-1, .10), (1, 1.05)):
        for i in range(7): a = (i - 3) * .28; l = .30 - .02 * abs(i - 3); p.tube([(0, .10, .04), (sin(a) * l * .6, .10 - cos(a) * l * .6, .04 + rz * l * .55), (sin(a) * l, .10 - cos(a) * l, .04 + rz * l * .85)], [(.02, .014), (.048, .018), (.044, .010)], '#fff0f6', bas='#c78fb8', n=6, sub=2)
    p.boule((0, -.04, .13), .07, '#ffffff', m='lueur', sub=2); return [p]
# --- les monstres de la mer
@modele
def bernicle(): # un chapeau chinois geant sur un pied goulu, deux yeux dessous ; 1,3 m
    p = Piece(); p.tour((0, 0, 0), [(.56, 0), (.66, .06), (.52, .22), (.42, .34), (.01, .36)], '#f0a48c', bas='#a84a62', n=20); [p.boule((cos(a) * .60, sin(a) * .60, .05), (.13, .13, .07), '#f0a48c', bas='#a84a62', sub=2) for a in (i * pi / 5 for i in range(10))]
    for k in (-1, 1): p.tube([(k * .16, -.38, .24), (k * .20, -.56, .30)], [.06, .07], '#f0a48c', n=7, sub=1); p.boule((k * .21, -.62, .32), (.12, .11, .13), '#fffaf0', sub=2); p.boule((k * .20, -.725, .32), (.055, .03, .075), '#241040', sub=2)
    [p.tour((x, -.62, .10), [(.05, 0), (.03, .07), (.003, .12)], '#fffaf0', n=5) for x in (-.18, -.06, .06, .18)]
    c = Piece('couvercle', (0, .45, .22)); c.tour((0, 0, .20), [(.70, .02), (.86, 0), (.82, .10), (.62, .40), (.36, .74), (.12, .98), (.01, 1.02)], '#8fa3b8', bas='#4d5a78', n=22)
    for i in range(11): a = i * 2 * pi / 11; c.tube([(cos(a) * .84, sin(a) * .84, .22), (cos(a) * .66, sin(a) * .66, .60), (cos(a) * .38, sin(a) * .38, .96), (cos(a) * .08, sin(a) * .08, 1.22)], [(.09, .05), (.075, .05), (.05, .04), (.02, .02)], '#d8e2e4' if i % 2 else '#6b7a98', bas='#4d5a78', haut=(cos(a), sin(a), .6), n=6, sub=2)
    c.boule((.40, -.36, .74), (.13, .12, .09), '#4fae7c', bas='#1f5f58', sub=2, bruit=.03); c.tour((-.45, -.25, .70), [(.10, -.02), (.08, .07), (.03, .10), (.01, .08)], CO_V, rot=(.5, -.7, 0), n=7, carre=1); return [p, c]
@modele
def voilette(): # une meduse en voile de mariee, qui crepite ; 1,5 m
    p = Piece(); p.tour((0, 0, .95), [(.02, .10), (.40, .02), (.58, -.04), (.62, .06), (.56, .26), (.38, .46), (.16, .56), (.01, .58)], '#b9a8ff', bas='#5a6ae0', n=24); p.tour((0, 0, .95), [(.36, .26), (.30, .40), (.16, .50), (.01, .52)], '#fff3ff', n=16, m='lueur')
    for i in range(12): a = i * pi / 6; p.boule((cos(a) * .59, sin(a) * .59, .93), (.075, .075, .10), '#8ff0ff', m='lueur', sub=1)
    for i in range(7): a = i * 2 * pi / 7 + .2; r = .34; p.tube([(cos(a) * r, sin(a) * r, .92), (cos(a) * (r + .10), sin(a) * (r + .10), .62), (cos(a + .3) * r, sin(a + .3) * r, .34), (cos(a + .1) * (r + .06), sin(a + .1) * (r + .06), .04)], [(.05, .018), (.065, .02), (.045, .016), (.006, .005)], '#ffb8ea', bas='#7a5ad8', haut=(cos(a), sin(a), 0), n=6, sub=3)
    for i in range(3): a = i * 2 * pi / 3; p.tube([(cos(a) * .10, sin(a) * .10, .96), (cos(a) * .16, sin(a) * .16, .60), (cos(a + .6) * .10, sin(a + .6) * .10, .22)], [(.10, .05), (.09, .04), (.01, .01)], '#fff3ff', bas='#c99af0', haut=(cos(a), sin(a), 0), n=8, sub=3)
    for k in (-1, 1): p.boule((k * .19, -.545, 1.08), (.075, .04, .10), '#241040', sub=2); p.boule((k * .165, -.585, 1.12), (.02, .012, .028), '#ffffff', m='lueur', sub=1); p.boule((k * .33, -.49, .99), (.06, .03, .03), '#ff9ac8', sub=1)
    p.tube([(-.05, -.60, .99), (0, -.605, .975), (.05, -.60, .99)], [.012] * 3, '#241040', n=5, sub=2); return [p]
@modele
def harpon(): # l'arme du harponneur, pointe en bas de la main
    p = Piece(); p.tube([(0, .62, 0), (0, 0, 0), (0, -.80, 0)], [.022, .026, .024], CO_B, bas=CO_B2, n=8, sub=1); p.tour((0, -.80, 0), [(.05, 0), (.045, .06), (.02, .30), (.002, .40)], '#dfe8ee', bas='#7f93a8', rot=(pi / 2, 0, 0), n=6, carre=1)
    [p.tube([(0, -1.02, 0), (x, -.90, z), (x * 1.5, -.78, z * 1.5)], [.022, .018, .003], '#dfe8ee', n=5, sub=1) for x, z in ((.08, 0), (-.08, 0), (0, .08), (0, -.08))]; p.tube([(cos(a) * .05, .20 + a * .012, sin(a) * .05) for a in (i * pi / 4 for i in range(25))], [.012] * 25, CO_V, n=4, sub=1); return [p]
@modele
def algue(): # la coiffe du harponneur : varech et coquillage
    p = Piece(); p.tube([(cos(a) * .275, sin(a) * .285, .11 + .02 * sin(a * 3)) for a in (k * pi / 10 for k in range(21))], [(.028, .05)] * 21, '#2f8a6a', bas='#1a5450', n=8, sub=1)
    for i in range(9): a = pi * .02 + i * pi / 8; l = .38 + .12 * sin(i * 2.2); p.tube([(cos(a) * .27, sin(a) * .28, .12), (cos(a) * .36, sin(a) * .37, -.04), (cos(a) * .33, sin(a) * .35, .10 - l)], [(.045, .012), (.055, .012), (.01, .006)], ('#2f8a6a', '#4fae7c')[i % 2], bas='#1a5450', haut=(cos(a), sin(a), 0), n=6, sub=3)
    for i in range(5): b = (i - 2) * .32; p.tube([(.10, -.29, .16), (.10 + sin(b) * .08, -.32, .16 + cos(b) * .10), (.10 + sin(b) * .15, -.29, .16 + cos(b) * .17)], [(.012, .012), (.028, .014), (.024, .008)], '#ffd2c2', bas='#e08a80', n=5, sub=2)
    return [p]
@modele
def epee_maree(): # Lame des marees : une dent de nacre et un filet d'ecume
    p = Piece(); p.tube([(0, .13, 0), (0, -.05, 0)], [.020, .023], '#23606c', n=10); p.boule((0, .155, 0), .036, '#fff0f6', m='lueur', sub=2)
    for i in range(5): a = (i - 2) * .55; p.tube([(0, -.05, 0), (sin(a) * .10, -.05 - cos(a) * .05, 0), (sin(a) * .17, -.05 - cos(a) * .09 + .02, 0)], [(.018, .018), (.034, .020), (.022, .010)], '#ffd2c2', bas='#c9707a', haut=(0, 0, 1), n=7, sub=2)
    p.tube([(0, -.09, 0), (.03, -.34, 0), (-.03, -.68, 0), (.05, -1.02, .02)], [(.058, .017), (.070, .017), (.066, .015), (.004, .003)], '#e6fbff', bas='#7fc4e0', haut=(1, 0, 0), n=8, sub=4); p.tube([(0, -.13, .012), (.03, -.34, .012), (-.03, -.66, .012), (.03, -.90, .015)], [(.012, .016), (.020, .017), (.018, .015), (.003, .010)], '#8fb8ff', m='lueur', haut=(1, 0, 0), n=8, sub=4); return [p]
