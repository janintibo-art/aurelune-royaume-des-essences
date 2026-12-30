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
