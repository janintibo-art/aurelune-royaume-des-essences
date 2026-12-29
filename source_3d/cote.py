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
