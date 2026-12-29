# Equipement des gobelins et pilier d'encre. Execute par decor.py (memes outils).
@modele
def bouclier(): # rond, planches et cuir ; tenu par la main gauche, face vers -Y
    p = Piece(); vs = p.boule((0, -.05, 0), (.36, .07, .36), '#a8683c', bas='#6b4030', sub=4, bruit=.01)
    for i in range(5): p.tube([(-.27 + i * .135, -.115, -.30 + .06 * abs(i - 2)), (-.27 + i * .135, -.125, 0), (-.27 + i * .135, -.115, .30 - .06 * abs(i - 2))], [.006] * 3, '#4a2c28', n=5, sub=1)
    p.tube([(cos(a) * .36, -.06, sin(a) * .36) for a in (k * pi / 12 for k in range(25))], [.034] * 25, '#d8433a', n=8, sub=1); p.boule((0, -.13, 0), (.12, .07, .12), '#ffcb52', bas='#b8792e', sub=3)
    [p.boule((cos(a) * .36, -.095, sin(a) * .36), .026, '#ffcb52', sub=1) for a in (k * pi / 4 for k in range(8))]; p.tube([(-.09, .02, 0), (0, .08, 0), (.09, .02, 0)], [.02] * 3, '#4a2c28', n=7); return [p]
@modele
def baton(): # baton du chaman, encre au bout
    p = Piece(); p.tube([(0, .42, 0), (.01, 0, 0), (-.02, -.42, 0), (.02, -.72, .02)], [.022, .026, .028, .034], '#6b4030', bruit=.01, freq=9, n=10)
    [p.tube([(0, -.68, 0), (cos(a) * .13, -.78, sin(a) * .13), (cos(a) * .08, -.95, sin(a) * .08)], [.028, .024, .006], '#6b4030', n=7) for a in (k * 2.09 + .3 for k in range(3))]; p.boule((0, -.84, 0), (.085, .10, .085), '#c04fff', m='lueur', sub=2)
    p.tube([(0, -.58, 0), (0, -.66, 0)], [.040, .042], '#ffcb52', n=9); [p.tube([(0, -.60, 0), (.10 * k, -.52, .05), (.13 * k, -.38, .06)], [.018, .03, .004], c, n=6) for k, c in ((-1, '#4fc9b0'), (1, '#ff8a4a'))]; return [p]
@modele
def coiffe(): # plumes et cornes du chaman (origine : centre de la tete)
    p = Piece(); p.tube([(cos(a) * .27, sin(a) * .28, .12) for a in (k * pi / 10 for k in range(21))], [.030] * 21, '#d8433a', n=8, sub=1)
    for i, c in enumerate(('#4fc9b0', '#ffcb52', '#ff5f8f', '#ffcb52', '#4fc9b0')): a = (i - 2) * .42; h = .52 - .05 * abs(i - 2); p.tube([(sin(a) * .22, .10, .14), (sin(a) * .36, .14, .14 + h * .55), (sin(a) * .46, .22, .14 + h)], [(.03, .012), (.062, .014), (.006, .004)], c, haut=(0, 1, 0), n=8)
    p.boule((0, -.29, .13), (.045, .03, .05), '#c04fff', m='lueur', sub=2); return [p]
@modele
def bandeau(): # capuche de l'archer
    p = Piece(); p.tube([(cos(a) * .275, sin(a) * .285, .10 + .02 * sin(a)) for a in (k * pi / 10 for k in range(21))], [(.022, .05)] * 21, '#3f8f7a', n=8, sub=1); [p.tube([(0, .28, .10), (k * .09, .40, .02), (k * .13, .46, -.16)], [(.03, .012), (.045, .012), (.05, .006)], '#3f8f7a', n=7) for k in (-1, 1)]; p.tube([(.20, .10, .12), (.27, .14, .32), (.25, .22, .52)], [(.02, .008), (.05, .01), (.005, .003)], '#ffe27a', haut=(0, 1, 0), n=7); return [p]
@modele
def pilier_encre(): # une faille plantee dans le sol, 2,6 m ; le coeur est a part
    p = Piece(); g = random.Random(5); p.tour((0, 0, 0), [(.95, 0), (.80, .10), (.46, .28), (.34, .60)], '#24134e', bas='#160d26', n=9)
    for i in range(6): a = i * pi / 3 + .2; p.tube([(cos(a) * .55, sin(a) * .55, .05), (cos(a) * .50, sin(a) * .50, .9), (cos(a + .5) * .30, sin(a + .5) * .30, 1.8), (cos(a + .9) * .10, sin(a + .9) * .10, 2.3 + g.uniform(-.2, .35))], [.17, .13, .09, .01], '#3b2378', bas='#160d26', n=8)
    c = Piece('coeur', (0, 0, 1.35)); c.boule((0, 0, 1.35), (.27, .27, .36), '#ff4f9b', m='lueur', sub=3); return [p, c]
