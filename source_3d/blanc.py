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
