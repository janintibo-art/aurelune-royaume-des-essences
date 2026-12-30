# Chapitre 9 : les Pages Blanches
BL_P, BL_P2, BL_E, BL_J = '#fbf6ea', '#cfc4d8', '#3a2f6a', '#ffd76a'
@modele
def planche(): # quatre metres de planches, le dessus a +0,09 ; elle est longue selon Y
    p = Piece(); [p.bloc((k * .39, 0, .0), (.37, 4.0, .13), '#d9a86a', bas='#8f6440', biseau=.03, cuts=3, bruit=.015, freq=1.4) for k in (-1, 0, 1)]
    for y in (-1.6, 0, 1.6): p.bloc((0, y, .055), (1.18, .20, .07), '#b98350', bas='#7a5236', biseau=.02, cuts=1); [p.tour((k * .39, y, .085), [(.035, 0), (.03, .015), (.002, .02)], '#f3d78c', n=8) for k in (-1, 0, 1)]
    return [p]
@modele
def bolet_rond(): # un gros champignon bien rond : 1,24 m de large, 0,84 m de haut
    p = Piece(); p.tour((0, 0, 0), [(.30, 0), (.34, .08), (.24, .28), (.26, .46), (.30, .50)], '#fbeed2', bas='#cfa986', n=16)
    p.tour((0, 0, .40), [(.30, .02), (.60, .0), (.64, .10), (.56, .26), (.36, .38), (.12, .435), (.003, .44)], '#ff7ac0', bas='#c04a92', n=24)
    for i in range(6): a = i * 1.047 + .3; p.boule((cos(a) * .44, sin(a) * .44, .675), (.10, .10, .055), '#fff6e2', sub=2)
    p.boule((0, 0, .825), (.13, .13, .03), '#fff6e2', sub=2); return [p]
def bl_boucle(p, pts, r, col, m=None): # un trait ferme
    p.tube(list(pts) + [pts[0]], [r] * (len(pts) + 1), col, n=6, sub=1, **({'m': m} if m else {}))
@modele
def derniere_page(): # la derniere page du livre, debout, qui se corne : 2,2 m x 3 m
    p = Piece(); p.bloc((0, 0, 1.55), (2.2, .07, 3.0), BL_P, bas=BL_P2, biseau=.03, cuts=3); p.tube([(.62, -.05, 3.05), (.90, -.22, 2.80), (1.10, -.05, 2.55)], [(.02, .02), (.30, .03), (.02, .02)], '#ffffff', bas=BL_P2, n=8, sub=3)
    p.tube([(-1.14, 0, .05), (-1.14, 0, 3.05)], [.06, .06], '#b83a5a', bas='#7a2440', n=8, sub=1); [p.boule((-1.14, -.06, .5 + i * .5), .045, BL_J, sub=1) for i in range(6)]
    q = Piece('lueur_page', (0, 0, 1.6)); q.tube([(-.55, -.07, 1.35), (-.2, -.08, 1.75), (.10, -.08, 1.30), (.36, -.08, 1.85), (.62, -.07, 1.50)], [.02, .045, .05, .045, .015], BL_J, m='lueur', n=6, sub=4); return [p, q]
@modele
def trait_or(): # le premier trait : une ligne d'or qui sort du sol, 1,6 m
    p = Piece(); p.boule((0, 0, .02), (.75, .75, .07), BL_E, bas='#241a48', sub=3); q = Piece('trait', (0, 0, .9)); q.tube([(-.5, 0, .10), (.35, .05, .50), (-.32, 0, .95), (.22, -.04, 1.30), (0, 0, 1.72)], [.03, .085, .085, .07, .01], BL_J, m='lueur', n=8, sub=6); return [p, q]
@modele
def trait_dalle(): # un pas du chemin cache : 2,3 m, le dessus a 0
    p = Piece(); p.bloc((0, 0, -.06), (2.3, 2.3, .12), BL_P, bas=BL_P2, biseau=.05, cuts=2); s = 1.0; bl_boucle(p, [(-s, -s, .012), (s, -s, .012), (s, s, .012), (-s, s, .012)], .03, BL_J, 'lueur'); [p.tube([(-.8, y, .012), (0, y + .05, .012), (.8, y - .03, .012)], [.018, .022, .012], '#8a7fb0', n=5, sub=2) for y in (-.5, 0, .5)]; return [p]
def bl_maison(mur, mur2, toit, g): # une moitie batie, l'autre au crayon : 3,2 m de large
    p = Piece(); r = random.Random(g); p.bloc((-.80, 0, 1.15), (1.60, 2.6, 2.3), mur, bas=mur2, biseau=.08, cuts=3, bruit=.03, freq=1.2)
    p.bloc((-.88, -.74, 2.72), (1.76, 1.95, .16), toit, bas=mur2, rot=(.62, 0, 0), biseau=.05, cuts=2); p.bloc((-.88, .74, 2.72), (1.76, 1.95, .16), toit, bas=mur2, rot=(-.62, 0, 0), biseau=.05, cuts=2)
    p.bloc((-.95, -1.31, .85), (.78, .10, 1.7), '#8a5a3a', bas='#5a3626', biseau=.05); p.boule((-.68, -1.40, .85), .05, BL_J, sub=1); p.tour((-1.1, .4, 2.9), [(.20, 0), (.20, .75), (.26, .78), (.26, .90), (.01, .92)], mur2, n=10)
    c = '#5a5278'; t = .035 # la suite : des traits, un peu tremblants
    f = lambda a, b: p.tube([a, tuple((a[i] + b[i]) / 2 + r.uniform(-.04, .04) for i in range(3)), b], [t, t * 1.2, t * .8], c, n=5, sub=2)
    for y in (-1.3, 1.3): f((0, y, 0), (1.62, y, 0)); f((0, y, 2.3), (1.62, y, 2.3)); f((1.6, y, -.02), (1.6, y, 2.4)); f((1.6, y * 1.15, 2.2), (1.6, 0, 3.3))
    f((0, 0, 3.24), (1.72, 0, 3.30)); f((1.6, -1.3, 0), (1.6, 1.3, 0)); f((1.6, -1.3, 2.3), (1.6, 1.3, 2.3)); bl_boucle(p, [(.5, -1.32, 1.0), (1.15, -1.32, .98), (1.17, -1.32, 1.65), (.48, -1.32, 1.68)], .028, c); f((.82, -1.32, .98), (.83, -1.32, 1.68)); f((.5, -1.32, 1.33), (1.16, -1.32, 1.31)); return [p]
@modele
def ebauche_a(): return bl_maison('#ffd9a0', '#c98a5a', '#e8586a', 1)
@modele
def ebauche_b(): return bl_maison('#bfe4d0', '#6fa898', '#5a7ad0', 2)
@modele
def ebauche_c(): return bl_maison('#e4d0f4', '#9a80c0', '#f0a040', 3)
@modele
def crayon(): # un crayon plante dans le sol, en guise d'arbre : 4,6 m
    p = Piece(); p.tour((0, 0, 0), [(.40, 0), (.40, 3.2)], '#ffb63a', bas='#d8782a', n=6, carre=6); p.tour((0, 0, 3.2), [(.40, 0), (.12, .95)], '#f3d3a4', n=12); p.tour((0, 0, 4.12), [(.135, 0), (.01, .42)], BL_E, n=10); p.tour((0, 0, .35), [(.44, 0), (.44, .30)], '#cfd6e6', n=18); p.boule((0, 0, .04), (.8, .8, .12), BL_P, bas=BL_P2, sub=2); return [p]
@modele
def crayon_bleu():
    p = Piece(); p.tour((0, 0, 0), [(.34, 0), (.34, 2.4)], '#5a9af0', bas='#2f5ab0', n=6, carre=6); p.tour((0, 0, 2.4), [(.34, 0), (.10, .80)], '#f3d3a4', n=12); p.tour((0, 0, 3.17), [(.11, 0), (.01, .34)], '#3a78e0', n=10); p.boule((0, 0, .04), (.7, .7, .10), BL_P, bas=BL_P2, sub=2); return [p]
@modele
def taille_crayon(): # au milieu de la place, une fontaine de copeaux
    p = Piece(); p.tour((0, 0, 0), [(1.5, 0), (1.55, .12), (1.45, .45), (1.28, .47), (1.25, .30), (.01, .30)], '#c9cfe0', bas='#8a90b0', n=28); p.bloc((0, 0, 1.0), (1.0, .8, 1.5), '#8f9ad0', bas='#5a60a0', biseau=.12); p.tour((0, -.30, 1.45), [(.30, -.30), (.34, 0), (.01, .02)], BL_E, rot=(pi / 2, 0, 0), n=16); p.bloc((0, 0, 1.80), (.66, .12, .20), '#e6ecf8', rot=(0, .2, 0), biseau=.02)
    g = random.Random(4)
    for i in range(16): a = g.uniform(0, 6.28); r = g.uniform(.7, 1.15); p.tour((cos(a) * r, sin(a) * r, .34), [(.05, 0), (.20, .08), (.22, .09)], ('#ffb63a', '#f3d3a4', '#5a9af0', '#e8586a')[i % 4], rot=(g.uniform(-.7, .7), g.uniform(-.7, .7), a), n=9)
    return [p]
@modele
def encrier_renverse(): # l'entree du donjon : un encrier grand comme une grange, couche, le goulot vers -Y
    p = Piece(); p.tour((0, 3.2, 3.0), [(.01, -3.1), (2.6, -3.0), (3.0, -2.5), (3.0, 1.6), (2.5, 2.5), (1.75, 2.9), (1.70, 3.7), (2.05, 3.8), (2.05, 4.3), (1.60, 4.32), (1.52, 3.4)], '#6a62c0', bas='#2f2666', rot=(pi / 2, 0, 0), n=36)
    p.tour((0, -.26, 3.0), [(1.58, 0), (.01, .02)], '#0f0826', rot=(pi / 2, 0, 0), n=28); p.boule((0, -1.6, .02), (2.5, 2.9, .10), '#1d1244', sub=3); p.boule((2.0, -3.3, .02), (.8, .7, .07), '#1d1244', sub=2)
    p.bloc((0, 3.6, 6.02), (2.6, 2.0, .10), BL_P, bas=BL_P2, biseau=.03, rot=(0, 0, .05)); [p.tube([(-.9, y, 6.10), (0, y + .08, 6.10), (.9, y - .05, 6.10)], [.03, .05, .02], BL_E, n=5, sub=2) for y in (3.1, 3.6, 4.1)]; return [p]
@modele
def chapeau_a(): # haut-de-forme
    p = Piece(); p.tour((0, 0, 0), [(.30, 0), (.31, .015), (.20, .03), (.185, .10), (.20, .30), (.01, .31)], '#5a4a9a', bas='#2f2660', n=24); p.tour((0, 0, .045), [(.196, 0), (.196, .05)], '#ff7a5a', n=24); return [p]
@modele
def chapeau_b(): # chapeau de paille, une fleur
    p = Piece(); p.tour((0, 0, 0), [(.36, -.02), (.37, 0), (.20, .035), (.18, .12), (.10, .16), (.01, .17)], '#ffd98a', bas='#c98a3a', n=24); p.tour((0, 0, .045), [(.20, 0), (.19, .04)], '#5ab48a', n=24); [p.boule((.17 + cos(a) * .04, -.10 + sin(a) * .04, .09), .028, '#ff9ab0', sub=1) for a in (i * 1.256 for i in range(5))]; p.boule((.17, -.10, .10), .025, BL_J, sub=1); return [p]
@modele
def chapeau_c(): # bonnet de nuit
    p = Piece(); p.tour((0, 0, 0), [(.225, 0), (.235, .02), (.225, .06)], '#fff6e4', n=24); p.tube([(0, 0, .04), (0, .02, .18), (.08, .06, .30), (.26, .08, .28)], [.215, .15, .08, .03], '#5ab0e0', bas='#2f6ab0', n=16, sub=4); p.boule((.29, .08, .26), .055, '#fff6e4', sub=2); return [p]
@modele
def cheval_trait(): # le cheval d'Ebauche, enfin dessine : 1,9 m au garrot, tout en traits epais
    p = Piece(); W, G, O = '#fbf6ea', '#b8aad0', '#ffb63a'
    p.boule((0, .1, 1.15), (.36, .72, .40), W, bas=G, sub=3); p.tube([(0, -.45, 1.35), (0, -.78, 1.75), (0, -.92, 2.05)], [.24, .17, .15], W, bas=G, n=12, sub=3); p.tube([(0, -.86, 2.10), (0, -1.12, 1.98), (0, -1.34, 1.84)], [.16, .13, .10], W, bas=G, n=10, sub=3)
    for x, y in ((-.2, -.38), (.2, -.38), (-.2, .58), (.2, .58)): p.tube([(x, y, 1.0), (x, y + .03, .5), (x, y, .08)], [.13, .075, .08], W, bas=G, n=9, sub=2); p.tour((x, y, 0), [(.11, 0), (.09, .13), (.01, .13)], '#6a5a9a', n=12)
    for i in range(6): t = i / 5; p.tube([(0, -.42 - .42 * t, 1.52 + .60 * t), (.06 * (-1) ** i, -.20 - .42 * t, 1.62 + .56 * t), (.10 * (-1) ** i, -.10 - .40 * t, 1.36 + .56 * t)], [.05, .06, .008], O, bas='#d8742a', n=6, sub=3)
    p.tube([(0, .78, 1.30), (0, 1.12, 1.25), (0, 1.22, .70)], [.06, .11, .01], O, bas='#d8742a', n=8, sub=4)
    for k in (-1, 1): p.tube([(k * .08, -.80, 2.18), (k * .11, -.78, 2.38)], [.05, .008], W, bas=G, n=6, sub=2); p.boule((k * .125, -1.02, 2.06), (.02, .03, .045), BL_E, sub=2)
    p.bloc((0, .08, 1.53), (.56, .56, .10), '#e8586a', bas='#a8304a', biseau=.05); return [p]
@modele
def trait_perdu(): # un morceau du cheval, envole : une courbe d'or
    p = Piece(); p.tube([(-.35, 0, .35), (-.10, .04, .75), (.18, 0, .55), (.40, -.04, .95)], [.015, .06, .06, .01], '#ffb63a', m='lueur', n=7, sub=5); return [p]
