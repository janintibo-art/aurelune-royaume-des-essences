# L'Avant : ce qui sert a changer de monde, et ce qui a pousse entre les deux. Execute par decor.py.
@modele
def page_pierre(): # le passage : socle, stele creuse, page qui flotte au milieu (a part) ; 2,6 m
    p = Piece(); g = random.Random(5); p.tour((0, 0, -.1), [(1.15, 0), (1.12, .16), (.92, .20), (.90, .40), (.70, .44)], PI, bas=PI3, n=8, carre=1)
    p.tube([(-.80, 0, .30), (-.88, 0, 1.1), (-.70, 0, 1.95), (0, 0, 2.42), (.70, 0, 1.95), (.88, 0, 1.1), (.80, 0, .30)], [(.17, .22), (.15, .19), (.16, .20), (.22, .24), (.16, .20), (.15, .19), (.17, .22)], PI, bas=PI2, haut=(0, 1, 0), n=8, bruit=.02, freq=3)
    p.tour((0, -.20, 2.44), [(.005, 0), (.17, .02), (.17, .07), (.005, .09)], '#ffcb52', bas='#b8792e', rot=(pi / 2, 0, 0), n=20)
    for i in range(6): a = pi * (.12 + i * .152); p.boule((cos(a) * .86, -.17, .85 + sin(a) * 1.18), (.055, .03, .055), '#ffe08a', m='lueur', sub=1)
    [p.boule((g.uniform(-1.0, 1.0), g.uniform(-.9, -.4), .10), (.20, .15, .07), MO, sub=2, bruit=.05) for _ in range(5)]
    f = Piece('page', (0, 0, 1.25)); f.bloc((0, 0, 1.25), (.86, .035, 1.18), '#fff3cf', bas='#ffd98a', biseau=.012, m='lueur')
    for i in range(5): f.bloc((-.04 if i % 2 else 0, -.026, 1.62 - i * .17), (.58 - .10 * (i == 4), .012, .035), '#e0913a', biseau=.004)
    return [p, f]
@modele
def terre(): # terre meuble, 1,8 m
    p = Piece(); p.boule((0, 0, .02), (.92, .86, .16), '#8a5a3c', bas='#5d3a2c', sub=3, bruit=.05, freq=2.5); g = random.Random(3); [p.boule((g.uniform(-.7, .7), g.uniform(-.7, .7), .13), (.10, .09, .07), '#a8704a', sub=1) for _ in range(10)]
    [p.boule((cos(i * .7) * .98, sin(i * .7) * .92, .05), (.15, .13, .11), PI2, sub=2, bruit=.04) for i in range(9)]; return [p]
@modele
def jeune_pousse(): # deux feuilles et beaucoup d'espoir
    p = Piece(); p.tube([(0, 0, 0), (.03, 0, .22), (0, .02, .46)], [.035, .028, .018], '#7ac74f', bas='#3f8f4a', n=8)
    for k in (-1, 1): p.tube([(0, .02, .42), (k * .16, 0, .56), (k * .34, -.02, .50)], [(.02, .01), (.10, .014), (.004, .004)], '#b9f06a', bas='#58b04e', n=6)
    p.boule((0, .02, .52), (.05, .05, .07), '#ffe27a', m='lueur', sub=1); return [p]
@modele
def tuteur(): # petite cloture ronde et sa pancarte, autour d'une pousse
    p = Piece()
    for i in range(7): a = .5 + i * .88; x, y = cos(a) * .85, sin(a) * .85; p.tube([(x, y, -.1), (x, y, .52)], [.045, .03], '#c98f58', bas='#8a5a38', n=6)
    p.tube([(cos(a) * .85, sin(a) * .85, .36) for a in [.5 + i * .44 for i in range(13)]], [.022] * 13, '#e0b070', n=6)
    p.tube([(1.15, -.55, -.1), (1.15, -.55, .72)], [.05, .04], '#8a5a38', n=6); p.bloc((1.15, -.60, .82), (.74, .06, .42), '#ffe9c0', bas='#e0b070', rot=(.15, 0, 0), biseau=.03); [p.bloc((1.15 - .04 * i, -.655 + .02 * i, .90 - i * .10), (.48 - .1 * i, .02, .028), '#8a5a38', rot=(.15, 0, 0), biseau=.004) for i in range(3)]
    return [p]
@modele
def arbre_marches(): # il a pousse en spirale : trois grands champignons servent de marches (dessus a 1,2 ; 2,4 et 3,5)
    p = Piece(); g = random.Random(12); H = 9.0
    p.tube([(0, 0, -.3), (.16, .08, 1.8), (-.12, .14, 3.8), (.08, -.06, 6.0), (0, 0, 7.6)], [1.05, .74, .62, .46, .26], '#a8764a', bas='#5f3d34', n=14, bruit=.05, freq=1.5); racines(p, 7, 1.0, 2.1, .9, .30, g)
    for a, h, r in ((ANG[0], 1.2, 1.12), (ANG[1], 2.4, 1.10), (ANG[2], 3.5, 1.10)):
        x, y = cos(a) * 1.75, sin(a) * 1.75; p.tube([(cos(a) * .5, sin(a) * .5, h - .85), (cos(a) * 1.1, sin(a) * 1.1, h - .45), (x, y, h - .20)], [.30, .24, .34], '#f4dfc0', bas='#c49a78', n=10)
        p.tour((x, y, h - .30), [(.30, .02), (r * .8, 0), (r, .10), (r * .96, .22), (r * .70, .29), (.01, .30)], '#ffb45a', bas='#d9663c', n=28); [p.boule((x + cos(q * 2.3) * r * .62, y + sin(q * 2.3) * r * .62, h - .02), (.13, .13, .025), '#fff3d8', sub=1) for q in range(5)]
    for i, (x, y, z, q) in enumerate(((0, 0, H, 1.8), (1.7, .6, 7.9, 1.5), (-1.6, .7, 8.1, 1.5), (.2, -1.7, 7.8, 1.45), (-.3, 1.8, 7.7, 1.4))):
        p.tube([(0, 0, 5.4), (x * .5, y * .5, 6.6), (x * .85, y * .85, z - .2)], [.24, .16, .07], '#a8764a', n=7, sub=2); p.boule((x, y, z), (q * .8, q * .8, q * .55), '#e08a4a', sub=2, bruit=.14, freq=1.2); p.cartes((x, y, z), (q, q, q * .72), int(26 * q * q), .46, '#ffe27a', '#e8964a', gr=300 + i, centre=(0, 0, 6.2))
    return [p]
ANG = (math.radians(162), math.radians(237), math.radians(312))  # Godot : x = cos, z = -sin
