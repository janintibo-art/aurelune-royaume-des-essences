# Decor, objets, creatures et equipement : blender -b --factory-startup -P decor.py -- <dossier> [noms]
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode = True
from formes import *
M = {}
def modele(f): M[f.__name__] = f; return f
cos, sin, pi = math.cos, math.sin, math.pi
PI, PI2, PI3, MO = '#d2c3a8', '#a08e7e', '#766a80', '#6aa843'   # pierre claire, ombre, joint, mousse
# ---------------- equipement
@modele
def epee(): # la garde est a l'origine, la lame va vers -Y
    p = Piece(); p.tube([(0, .11, 0), (0, -.05, 0)], [.019, .021], '#7a3b2a', n=10); p.boule((0, .135, 0), .032, '#ffcb52', sub=2); p.tube([(0, -.07, -.13), (0, -.055, 0), (0, -.07, .13)], [(.022, .026), (.03, .034), (.018, .02)], '#ffcb52', haut=(1, 0, 0), n=10); p.boule((0, -.062, 0), (.034, .034, .034), '#4fd8ff', m='lueur', sub=2)
    p.tube([(0, -.08, 0), (0, -.3, 0), (0, -.62, 0), (0, -.80, 0)], [(.046, .014), (.052, .014), (.046, .012), (.004, .003)], '#eaf6ff', haut=(1, 0, 0), n=8); p.tube([(0, -.09, 0), (0, -.60, 0)], [(.014, .017), (.010, .015)], '#7fd4ff', haut=(1, 0, 0), n=8); return [p]
@modele
def arc():
    p = Piece(); L = [(0, .16 * (abs(z) / .5) ** 1.6 + (-.05 if abs(z) > .47 else 0), z) for z in (-.52, -.4, -.2, 0, .2, .4, .52)]; p.tube(L, [.008, .018, .022, .026, .022, .018, .008], '#4f8d6a', n=10); p.tube([(0, .0, -.07), (0, .0, .07)], [.031, .031], '#ffe27a', n=10); p.tube([(0, .12, -.5), (0, .12, .5)], [.004, .004], '#fff8e0', n=5, sub=1); return [p]
@modele
def fleche(): p = Piece(); p.tube([(0, .35, 0), (0, -.35, 0)], [.010, .010], '#fff0c8', n=6, sub=1); p.tube([(0, -.34, 0), (0, -.47, 0)], [.034, .002], '#7fffe0', m='lueur', n=8, sub=1); [p.tube([(0, .24, 0), (.055 * cos(a), .37, .055 * sin(a))], [(.02, .004), (.012, .002)], '#8fd45f', n=6, sub=1) for a in (0, 2.09, 4.19)]; return [p]
@modele
def gourdin(): p = Piece(); p.tube([(0, .10, 0), (0, -.15, 0), (0, -.42, 0), (0, -.60, 0)], [.024, .032, .075, .085], '#8a5638', bruit=.008, freq=14, n=12); [p.tube([(cos(a) * .06, -.36 - .06 * (i % 3), sin(a) * .06), (cos(a) * .13, -.37 - .06 * (i % 3), sin(a) * .13)], [.02, .003], '#f3ead4', n=7, sub=1) for i, a in enumerate(k * 1.05 for k in range(6))]; p.tube([(0, .02, 0), (0, -.08, 0)], [.036, .038], '#d8433a', n=10); return [p]
@modele
def masque(): # masque d'encre des gobelins possedes, devant le visage (origine : centre de la tete)
    p = Piece(); vs = bmesh.ops.create_uvsphere(p.bm, u_segments=28, v_segments=20, radius=1)['verts']; bmesh.ops.delete(p.bm, geom=[v for v in vs if v.co.y > -.12], context='VERTS'); vs = list(p.bm.verts)
    for v in vs: b = max(0, -v.co.z); v.co = V((v.co.x * .245 * (1 - .22 * b * b), v.co.y * .262, v.co.z * .252 - .01))
    p.fin(vs, '#2b1d45', bas='#160d26')
    for k in (-1, 1): p.boule((k * .095, -.232, .02), (.056, .03, .032), '#ff4f7b', rot=(0, k * .45, 0), m='lueur', sub=2); p.tube([(k * .13, -.13, .17), (k * .20, -.15, .29), (k * .17, -.21, .37)], [.04, .026, .004], '#4a3270', n=9)
    p.tube([(-.10, -.225, -.09), (-.05, -.252, -.115), (0, -.250, -.09), (.05, -.252, -.115), (.10, -.225, -.09)], [.010] * 5, '#ff4f7b', m='lueur', n=6, sub=2); p.boule((0, -.262, .115), (.02, .012, .036), '#ff4f7b', m='lueur', sub=2); return [p]
# ---------------- creatures
@modele
def encrier(): # goutte d'encre vivante
    p = Piece(); vs = p.boule((0, 0, .36), (.44, .42, .36), '#5a3aa8', bas='#24134e', sub=4)
    for v in vs:
        if v.co.z > .5: q = (v.co.z - .5) / .22; v.co.x *= 1 - .45 * q * q; v.co.y *= 1 - .45 * q * q; v.co.z += .24 * q * q
        if v.co.z < .15: v.co.x *= 1.12; v.co.y *= 1.12; v.co.z = max(v.co.z, .03)
    for i in range(7): a = i * .9 + .3; p.boule((cos(a) * .44, sin(a) * .42, .06), (.12, .12, .065), '#24134e', sub=2)
    for k in (-1, 1): p.boule((k * .14, -.385, .42), (.085, .04, .105), '#fffdf4', sub=3); p.boule((k * .13, -.420, .415), (.045, .02, .062), '#2a1240', sub=2); p.boule((k * .13 - .018, -.440, .445), .016, '#ffffff', m='lueur', sub=1); p.tube([(k * .05, -.41, .53), (k * .22, -.36, .60)], [.018, .014], '#24134e', n=7, sub=1)
    p.tube([(-.07, -.425, .26), (0, -.435, .235), (.07, -.425, .26)], [.014] * 3, '#ff6f9a', m='lueur', n=6, sub=2); p.boule((.17, -.12, .62), (.07, .04, .05), '#a78cff', sub=2); p.tube([(0, 0, .74), (.03, 0, .90), (.10, 0, .96)], [.05, .028, .01], '#ffe3a0', n=8); return [p]
@modele
def lumignon(): # petit esprit porte-lanterne
    p = Piece(); p.boule((0, 0, .19), (.10, .09, .11), '#fff6cf', bas='#ffd67a', m='lueur', sub=3); p.boule((0, 0, .36), (.135, .125, .125), '#fffbe6', sub=3)
    for k in (-1, 1): p.boule((k * .052, -.118, .365), (.018, .012, .028), '#3a2348', sub=2); p.boule((k * .088, -.10, .33), (.022, .01, .013), '#ffa08c', sub=1); p.tube([(k * .09, 0, .22), (k * .16, -.02, .17)], [.026, .018], '#fff6cf', n=7, sub=2); p.boule((k * .045, -.01, .07), (.04, .055, .035), '#ffb14f', sub=2)
    p.tour((0, .01, .43), [(.13, 0), (.165, .012), (.12, .06), (.05, .16), (.012, .24)], '#ff8a4a', bas='#ffc257', n=20); p.boule((.01, .01, .69), .036, '#8ff6ff', m='lueur', sub=2); return [p]
def runes(p, L):
    for a in L: p.tube(a, [.028] * len(a), '#5ff2ff', m='lueur', n=6, sub=1)
@modele
def golem(): # la Sentinelle. Pieces separees : corps, tete, coeur, plaque, brasG, brasD, jambeG, jambeD
    c = Piece('corps', (0, 0, 1.5)); c.boule((0, .05, 2.2), (1.02, .78, .92), PI, bas=PI2, sub=4, bruit=.10, freq=2.2); c.boule((0, .05, 1.35), (.62, .52, .45), PI2, bas=PI3, sub=3, bruit=.07); c.boule((0, .30, 2.78), (.85, .55, .32), MO, bas='#4f8f45', sub=4, bruit=.09, freq=4)
    for x, y, z, r in ((-.6, .3, 3.0, .10), (.4, .45, 3.05, .08), (.1, .2, 3.08, .07)): c.tube([(x, y, z - .1), (x, y, z + .15)], [.03, .025], '#fff4dc', n=8, sub=1); c.boule((x, y, z + .17), (r * 1.6, r * 1.6, r), '#ff8a6a', sub=2)
    c.tour((0, -.66, 2.1), [(.36, 0), (.42, .03), (.42, .10), (.34, .13)], PI3, rot=(pi / 2, 0, 0), n=24)
    t = Piece('tete', (0, -.15, 2.9)); t.bloc((0, -.30, 3.12), (.80, .70, .62), PI, bas=PI2, biseau=.16, bruit=.04); t.bloc((0, -.34, 3.42), (.92, .78, .16), PI2, biseau=.07); t.boule((0, -.2, 3.53), (.38, .32, .10), MO, sub=3, bruit=.05, freq=5)
    for k in (-1, 1): t.boule((k * .19, -.655, 3.13), (.085, .03, .055), '#5ff2ff', m='lueur', sub=2); t.tube([(k * .42, -.2, 3.3), (k * .66, -.2, 3.52), (k * .70, -.25, 3.80)], [.12, .09, .02], PI3, n=9)
    t.bloc((0, -.62, 2.92), (.5, .16, .16), PI2, biseau=.05); co = Piece('coeur', (0, -.72, 2.1)); co.boule((0, -.72, 2.1), (.30, .16, .30), '#ff5f8f', m='lueur', sub=3); pl = Piece('plaque', (0, -.86, 2.1)); pl.tour((0, -.80, 2.1), [(.44, 0), (.50, .04), (.48, .13), (.30, .20), (.05, .22)], PI, bas=PI2, rot=(pi / 2, 0, 0), n=8, carre=1); runes(pl, [[(-.16, -1.0, 2.0), (0, -1.03, 2.28), (.16, -1.0, 2.0)], [(-.12, -1.02, 2.1), (.12, -1.02, 2.1)]])
    L = [c, t, co, pl]
    for n, k in (('G', 1), ('D', -1)):
        b = Piece('bras' + n, (k * 1.02, 0, 2.55)); b.boule((k * 1.12, 0, 2.55), (.42, .42, .40), PI, bas=PI2, sub=3, bruit=.07); b.boule((k * 1.12, .05, 2.86), (.30, .28, .12), MO, sub=3, bruit=.05, freq=5); b.tube([(k * 1.2, 0, 2.4), (k * 1.38, -.05, 1.85), (k * 1.42, -.12, 1.35)], [.22, .22, .30], PI2, n=12, bruit=.03); b.bloc((k * 1.44, -.16, .92), (.72, .78, .78), PI, bas=PI2, biseau=.2, bruit=.05); runes(b, [[(k * 1.44 - .15, -.565, 1.0), (k * 1.44, -.585, .8), (k * 1.44 + .15, -.565, 1.0)]]); L.append(b)
        j = Piece('jambe' + n, (k * .42, 0, 1.15)); j.tube([(k * .42, 0, 1.2), (k * .46, 0, .5)], [.26, .30], PI2, n=12, bruit=.03); j.bloc((k * .48, -.06, .20), (.62, .78, .42), PI, bas=PI3, biseau=.14, bruit=.03); L.append(j)
    return L
# ---------------- enigmes
@modele
def rocher(): p = Piece(); p.boule((0, 0, 0), (1.42, 1.36, 1.38), '#c2b19d', bas='#776a84', sub=4, bruit=.20, freq=1.1); p.boule((-.1, .1, 1.05), (.85, .8, .36), MO, bas='#4f8f45', sub=4, bruit=.10, freq=3); return [p]
@modele
def caisse():
    p = Piece(); p.bloc((0, 0, 0), (1.22, 1.22, 1.22), '#d99a56', bas='#b87840', biseau=.04)
    for a in (-1, 1):
        for b in (-1, 1): p.bloc((a * .58, b * .58, 0), (.17, .17, 1.34), '#9c5f35', biseau=.03); p.bloc((a * .58, 0, b * .58), (.17, 1.34, .17), '#9c5f35', biseau=.03); p.bloc((0, a * .58, b * .58), (1.34, .17, .17), '#9c5f35', biseau=.03)
    for i in range(4): p.bloc(((.625, 0, 0), (-.625, 0, 0), (0, .625, 0), (0, -.625, 0))[i], (.03, .12, 1.45) if i < 2 else (.12, .03, 1.45), '#b87840', rot=((.78, 0, 0) if i < 2 else (0, .78, 0)), biseau=.012)
    return [p]
@modele
def enclume(): # l'enclume des anciens nains : elle porte LOURD
    p = Piece(); p.tour((0, 0, 0), [(.95, 0), (1.0, .05), (1.0, .28), (.9, .34)], PI, bas=PI2, n=8, carre=1); p.tour((0, 0, .34), [(.62, 0), (.60, .06), (.36, .22), (.32, .42), (.50, .62), (.52, .70)], '#59627e', bas='#3a3f58', n=4, carre=1, rot=(0, 0, 0)); p.bloc((0, 0, 1.20), (1.35, .62, .36), '#6d7898', bas='#4b5370', biseau=.05); p.tube([(-.6, 0, 1.24), (-1.0, 0, 1.28), (-1.25, 0, 1.34)], [(.24, .14), (.15, .10), (.03, .03)], '#6d7898', n=12); p.tube([(-.28, -.33, 1.10), (0, -.34, 1.30), (.28, -.33, 1.10)], [.032] * 3, '#ffb14a', m='lueur', n=6, sub=1); p.tube([(0, -.34, 1.30), (0, -.34, 1.08)], [.032] * 2, '#ffb14a', m='lueur', n=6, sub=1); return [p]
@modele
def pissenlit(): # le grand pissenlit : il porte LEGER
    p = Piece(); p.tube([(0, 0, 0), (.10, 0, .9), (.02, 0, 1.9)], [.10, .07, .06], '#7ccf5a', bas='#4f9a48', n=10); p.boule((.02, 0, 1.95), .17, '#cfe98a', sub=3)
    for i in range(6): a = i * 1.05; p.tube([(0, 0, .06), (cos(a) * .55, sin(a) * .55, .30), (cos(a) * 1.05, sin(a) * 1.05, .08)], [(.08, .03), (.17, .025), (.01, .01)], '#5fb84e', n=8)
    for i in range(70):
        z = 1 - 2 * (i + .5) / 70; a = i * 2.39996; d = V((cos(a) * math.sqrt(1 - z * z), sin(a) * math.sqrt(1 - z * z), z)); c = V((.02, 0, 1.95)); p.tube([c + d * .14, c + d * .72], [.009, .007], '#fffef2', n=4, sub=1); p.boule(c + d * .76, .085, '#ffffff', bas='#d9f6ff', m='lueur', sub=1)
    return [p]
@modele
def graine(): p = Piece(); p.boule((0, 0, 0), (.02, .02, .05), '#c98d4e', sub=1); p.tube([(0, 0, .03), (0, 0, .2)], [.005, .005], '#ffffff', n=4, sub=1); [p.tube([(0, 0, .2), (cos(a) * .1, sin(a) * .1, .27)], [.006, .012], '#ffffff', m='lueur', n=4, sub=1) for a in (i * .9 for i in range(7))]; return [p]
@modele
def dalle(): p = Piece(); p.tour((0, 0, 0), [(1.25, 0), (1.3, .03), (1.3, .10), (1.22, .14)], '#ffd98a', bas='#c99250', n=8, carre=1); p.tour((0, 0, .13), [(.95, 0), (.95, .03), (.90, .04)], '#fff0c4', n=32); p.tube([(-.35, -.2, .175), (0, .32, .175), (.35, -.2, .175)], [.04] * 3, '#ff9c3a', m='lueur', n=6, sub=1); p.tube([(0, .32, .175), (0, -.3, .175)], [.04] * 2, '#ff9c3a', m='lueur', n=6, sub=1); return [p]
@modele
def porte(): # vantail de pierre, 4 x 4,4
    p = Piece(); p.bloc((0, 0, 2.2), (4.0, .5, 4.4), PI2, bas=PI3, biseau=.08, cuts=5)
    for k in (-1, 1): p.tour((0, k * .26, 2.4), [(1.35, 0), (1.4, .02), (1.4, .06), (1.25, .08)], PI, rot=(-k * pi / 2, 0, 0), n=32); p.tour((0, k * .31, 2.4), [(.95, 0), (.95, .04), (.9, .05)], '#6a86c9', rot=(-k * pi / 2, 0, 0), n=32); p.tube([(-.05, k * .37, 3.2), (.22, k * .37, 2.75), (-.18, k * .37, 2.4), (.15, k * .37, 2.0), (-.05, k * .37, 1.6)], [.05] * 5, '#5ff2ff', m='lueur', n=6, sub=1)
    return [p]
@modele
def plateau(): p = Piece(); p.tour((0, 0, -.2), [(1.5, 0), (1.62, .05), (1.62, .16), (1.5, .2)], '#ffd98a', bas='#a9713c', n=32); p.tour((0, 0, -.005), [(1.3, 0), (1.3, .02), (1.2, .025)], '#fff0c4', n=32); [p.tube([(cos(a) * 1.45, sin(a) * 1.45, -.05), (cos(a) * .2, sin(a) * .2, 2.6)], [.03, .03], '#c98a3a', n=6, sub=1) for a in (pi / 4, 3 * pi / 4, 5 * pi / 4, 7 * pi / 4)]; p.boule((0, 0, 2.62), .22, '#ffcb52', sub=2); return [p]
@modele
def fleau(): # bras de balance, 9 m, pivot a l'origine
    p = Piece(); p.tube([(-4.5, 0, 0), (0, 0, .25), (4.5, 0, 0)], [.13, .26, .13], '#ffcb52', bas='#b9792f', n=12); p.boule((0, 0, .2), .45, '#e2a53c', sub=3); p.tour((0, -.42, .2), [(.30, 0), (.30, .04), (.2, .06)], '#5ff2ff', rot=(pi / 2, 0, 0), m='lueur', n=24); [p.boule((k * 4.5, 0, 0), .24, '#e2a53c', sub=2) for k in (-1, 1)]; return [p]
# ---------------- pierre
@modele
def pilier(): p = Piece(); p.bloc((0, 0, .2), (1.3, 1.3, .4), PI2, bas=PI3, biseau=.06); p.tour((0, 0, .4), [(.50, 0), (.48, .1), (.44, 1.6), (.42, 3.1), (.46, 3.2)], PI, bas=PI2, n=12, carre=1, bruit=.015); p.bloc((0, 0, 3.75), (1.25, 1.25, .34), PI, bas=PI2, biseau=.06); p.boule((.1, .1, 3.93), (.55, .5, .12), MO, sub=3, bruit=.05, freq=4); return [p]
@modele
def pilier_casse(): p = Piece(); p.bloc((0, 0, .2), (1.3, 1.3, .4), PI2, bas=PI3, biseau=.06); p.tour((0, 0, .4), [(.50, 0), (.48, .1), (.46, .9), (.44, 1.3), (.1, 1.5)], PI, bas=PI2, n=12, carre=1, bruit=.10, freq=3); p.tour((1.5, .3, .42), [(.40, 0), (.42, .1), (.42, 1.4), (.3, 1.6)], PI, bas=PI2, n=12, carre=1, rot=(pi / 2, .1, .7), bruit=.05); p.boule((.2, 0, .42), (.6, .5, .1), MO, sub=3, bruit=.06, freq=4); return [p]
@modele
def mur(): # 4 m de large, 4,6 de haut
    p = Piece(); r = random.Random(4); p.bloc((0, 0, 2.2), (3.9, .7, 4.4), PI3, biseau=.05)
    for y in range(6):
        x = -2.0; first = y % 2
        while x < 1.95:
            w = min(2.0 - x, r.uniform(.7, 1.25) * (.6 if first else 1)); first = 0
            if 2.0 - x - w < .35: w = 2.0 - x
            p.bloc((x + w / 2, 0, .38 + y * .74), (w - .03, .92 + r.uniform(-.05, .07), .71), mix(lin(PI), lin(PI2), r.random() * .6), biseau=.055, cuts=2); x += w
    p.bloc((0, 0, 4.55), (4.05, 1.15, .28), PI, bas=PI2, biseau=.06); [p.boule((r.uniform(-1.7, 1.7), r.uniform(-.2, .2), 4.70), (r.uniform(.3, .7), .45, .11), MO, sub=3, bruit=.05, freq=4) for _ in range(3)]; return [p]
@modele
def portail(): # l'arche du Seuil, la lune felee en clef de voute
    p = Piece(); r = random.Random(2)
    for i in range(13): a = pi * (i / 12); p.bloc((cos(a) * 2.35, 0, 1.9 + sin(a) * 2.35), (.80, .95, .60), mix(lin(PI), lin(PI2), r.random() * .5), rot=(0, -a, 0), biseau=.06, cuts=2)
    for k in (-1, 1): p.bloc((k * 2.35, 0, .95), (.84, 1.0, 1.9), PI, bas=PI2, biseau=.07); p.bloc((k * 2.35, 0, .16), (1.25, 1.4, .32), PI2, biseau=.06); p.boule((k * 2.3, -.1, 1.95), (.5, .55, .12), MO, sub=3, bruit=.06, freq=4)
    p.tour((0, -.55, 4.35), [(.42, 0), (.46, .03), (.46, .12), (.36, .16)], '#cfe2ff', rot=(pi / 2, 0, 0), n=28); p.tube([(.05, -.74, 4.75), (-.10, -.74, 4.45), (.10, -.74, 4.25), (-.04, -.74, 3.95)], [.035] * 4, '#5a48c8', m='lueur', n=6, sub=1); p.tour((0, 0, -.12), [(3.4, 0), (3.5, .05), (3.5, .14), (3.35, .2)], PI, bas=PI2, n=32); p.tour((0, 0, .08), [(2.6, 0), (2.6, .02), (2.4, .03)], '#cfd9f2', n=32); return [p]
@modele
def cristal(): p = Piece(); [p.tour((cos(a) * d, sin(a) * d, 0), [(r * .7, 0), (r, h * .3), (r * .8, h * .75), (.01, h)], '#a8f3ff', bas='#5a7cff', rot=(sin(a) * -.35 * (d > 0), cos(a) * .35 * (d > 0), 0), n=6, carre=1, m='lueur') for a, d, r, h in ((0, 0, .20, 1.3), (.5, .28, .13, .8), (2.4, .30, .15, .95), (4.3, .26, .11, .65))]; return [p]
@modele
def eclat(): p = Piece(); p.tour((0, 0, -.22), [(.005, 0), (.13, .17), (.13, .24), (.005, .44)], '#fff3a8', bas='#8fe0ff', n=6, carre=1, m='lueur'); return [p]
# ---------------- plantes
def arbre(gr, H, col, bas, amas, n=46):
    p = Piece(); g = random.Random(gr); p.tube([(0, 0, -.2), (.12, .05, H * .3), (-.05, 0, H * .62), (.05, 0, H * .85)], [.34, .22, .18, .10], '#8a5b45', bas='#5e3b3a', n=10, bruit=.02)
    for i in range(4): a = i * 1.6 + .3; p.tube([(0, 0, .25), (cos(a) * .42, sin(a) * .42, .02), (cos(a) * .7, sin(a) * .7, -.12)], [.16, .11, .03], '#6d4438', n=7, sub=2)
    c0 = (0, 0, H * .72)
    for i, (x, y, z, r) in enumerate(amas): p.tube([(0, 0, H * .55), (x * .8, y * .8, z)], [.10, .05], '#6d4438', n=6, sub=2); p.boule((x, y, z), (r * .80, r * .80, r * .66), bas, sub=2, bruit=.12, freq=1.5); p.cartes((x, y, z), (r, r, r * .85), int(n * r * r), .42, col, bas, gr=gr + i, centre=(x * .5, y * .5, z - r * .5))
    return [p]
@modele
def arbre1(): return arbre(1, 5.2, '#8ddb4c', '#2f8f52', [(0, 0, 4.9, 1.35), (1.25, .2, 4.0, 1.15), (-1.15, .45, 4.1, 1.1), (.1, -1.15, 3.9, 1.1), (-.2, 1.2, 4.2, 1.05)])
@modele
def arbre2(): return arbre(7, 6.6, '#b9e34f', '#4a9f4a', [(0, 0, 6.5, 1.15), (.7, .4, 5.4, 1.2), (-.8, -.2, 5.2, 1.25), (.3, -.9, 4.7, 1.1), (-.3, .95, 4.6, 1.1)])
@modele
def arbre3(): return arbre(13, 4.6, '#ffb3d1', '#d9669c', [(0, 0, 4.4, 1.25), (1.2, .1, 3.7, 1.05), (-1.1, .5, 3.6, 1.1), (-.1, -1.1, 3.5, 1.0)])   # arbre a petales
@modele
def sapin():
    p = Piece(); p.tube([(0, 0, -.2), (0, 0, 2.2)], [.24, .18], '#7a4d40', n=9)
    for i in range(5): z = 1.2 + i * 1.05; r = 1.75 - i * .30; p.tour((0, 0, z), [(r * .25, .12), (r, 0), (r * .72, .42), (r * .30, 1.05), (.03, 1.55)], '#4fb877', bas='#1d6b5e', n=14, bruit=.13, freq=2.4)
    return [p]
@modele
def buisson(): p = Piece(); [(p.boule((x, y, z), (r * .8, r * .8, r * .7), '#2f8f52', sub=2), p.cartes((x, y, z), r, int(44 * r / .5), .22, '#86d64c', '#2f8f52', gr=i, centre=(0, 0, 0), zmin=-.3)) for i, (x, y, z, r) in enumerate(((0, 0, .38, .55), (.5, .1, .28, .42), (-.45, .15, .3, .42)))]; return [p]
@modele
def herbe(): # une touffe
    p = Piece(); g = random.Random(3)
    for i in range(9):
        a = g.random() * 6.28; d = g.random() * .22; x, y = cos(a) * d, sin(a) * d; h = g.uniform(.20, .42); b = g.random() * 6.28; px, py = cos(b) * .028, sin(b) * .028; vx, vy = cos(a) * h * .45, sin(a) * h * .45
        q = [p.bm.verts.new(c) for c in ((x - px, y - py, 0), (x + px, y + py, 0), (x + px * .8 + vx * .35, y + py * .8 + vy * .35, h * .6), (x + vx, y + vy, h), (x - px * .8 + vx * .35, y - py * .8 + vy * .35, h * .6))]; p.bm.faces.new(q); p.fin(q, '#ffffff', bas='#8a8a8a', m='herbe', nuance=0)
    return [p]
def fleur(cols):
    p = Piece(); g = random.Random(5)
    for i in range(5):
        a = i * 1.4; x, y, h = cos(a) * .2, sin(a) * .2, g.uniform(.22, .40); p.tube([(x, y, 0), (x * 1.1, y * 1.1, h)], [.010, .008], '#5fb84e', n=4, sub=1); c = cols[i % len(cols)]
        for q in range(5): b = q * 1.2566; p.boule((x * 1.1 + cos(b) * .045, y * 1.1 + sin(b) * .045, h + .01), (.036, .036, .014), c, sub=1)
        p.boule((x * 1.1, y * 1.1, h + .02), .024, '#ffd84a', sub=1)
    return [p]
@modele
def fleurs(): return fleur(['#ffffff', '#ffe37a', '#ffffff'])
@modele
def fleurs2(): return fleur(['#ff8fb8', '#8fb4ff', '#ffd1e4'])
@modele
def champignon(): p = Piece(); [(p.tube([(x, y, 0), (x * 1.05, y, h)], [.07 * r, .05 * r], '#fff4dc', n=9, sub=2), p.tour((x * 1.05, y, h - .03), [(.02, .02), (.24 * r, 0), (.23 * r, .06 * r), (.13 * r, .17 * r), (.01, .20 * r)], '#4fc9e8', bas='#7a6cf0', n=18)) for x, y, h, r in ((0, 0, .45, 1.4), (.3, .12, .26, .9), (-.2, .2, .2, .7))]; return [p]
@modele
def roche(): p = Piece(); p.boule((0, 0, .3), (.95, .8, .62), '#c2b19d', bas='#776a84', sub=3, bruit=.22, freq=1.4); p.boule((.9, .3, .1), (.42, .4, .32), '#c2b19d', bas='#776a84', sub=3, bruit=.12, freq=2); p.boule((-.1, .1, .78), (.55, .45, .16), MO, sub=3, bruit=.06, freq=4); return [p]
@modele
def falaise(): # gros rochers des hauteurs
    p = Piece(); [p.boule(c, r, '#c4b096', bas='#74678a', sub=4, bruit=.38, freq=.75) for c, r in (((0, 0, 1.6), (2.2, 1.8, 2.6)), ((1.9, .4, .8), (1.4, 1.3, 1.6)), ((-1.8, .3, .9), (1.3, 1.4, 1.8)))]; p.boule((0, .1, 3.75), (1.5, 1.25, .5), MO, bas='#4f9a48', sub=4, bruit=.16, freq=2); p.boule((1.95, .4, 2.15), (.95, .85, .3), MO, sub=3, bruit=.1, freq=3); return [p]
# ---------------- Aubeclaire
def toit(p, c, l, w, h, col, bas, n=6): # deux pans courbes en tuiles rondes
    for k in (-1, 1):
        for i in range(n):
            t = i / n; y = w * (1 - t) ** .85; z = h * t ** 1.25
            for q in range(int(l / .34)): x = -l / 2 + (q + .5 + (i % 2) * .5) * .34; p.boule((c[0] + x, c[1] + k * y, c[2] + z), (.20, .25, .09), col if (q + i) % 3 else bas, rot=(-k * .7, 0, 0), sub=2)
    p.tube([(c[0] - l / 2 - .1, c[1], c[2] + h * .98), (c[0], c[1], c[2] + h * .92), (c[0] + l / 2 + .25, c[1], c[2] + h * 1.02)], [.13, .12, .13], bas, n=10)
def maison(p, l, w, h, mur, bois, tc, tb):
    p.bloc((0, 0, h / 2), (l, w, h), mur, biseau=.06); p.bloc((0, 0, .18), (l + .25, w + .25, .36), PI2, bas=PI3, biseau=.08)
    for x in (-1, 1):
        for y in (-1, 1): p.bloc((x * l / 2, y * w / 2, h / 2), (.2, .2, h + .05), bois, biseau=.04)
    for z in (.95, h - .06): [p.bloc((0, y * w / 2, z), (l, .14, .14), bois, biseau=.03) for y in (-1, 1)]
    vs = [p.bm.verts.new(c) for c in ((-l / 2, -w / 2, h), (-l / 2, w / 2, h), (-l / 2, 0, h + w * .62), (l / 2, -w / 2, h), (l / 2, w / 2, h), (l / 2, 0, h + w * .62))]; [p.bm.faces.new([vs[i] for i in f]) for f in ((0, 2, 1), (3, 4, 5), (0, 3, 5, 2), (1, 2, 5, 4))]; p.fin(vs, mur); toit(p, (0, 0, h - .22), l + .9, w / 2 + .55, w * .62 + .42, tc, tb)
def fenetre(p, x, y, z, s=1): p.bloc((x, y, z), (.72 * s, .12, .80 * s), '#7a4a35', biseau=.04); p.bloc((x, y - .035 if y < 0 else y + .035, z), (.56 * s, .10, .64 * s), '#ffe59a', m='lueur', biseau=.03); p.bloc((x, y - .06 if y < 0 else y + .06, z), (.05, .1, .66 * s), '#7a4a35', biseau=.01); p.bloc((x, y - .06 if y < 0 else y + .06, z), (.58 * s, .1, .05), '#7a4a35', biseau=.01)
def porteb(p, x, y, col): p.bloc((x, y, .95), (1.05, .16, 1.8), '#7a4a35', biseau=.05); p.tour((x, y + .08, 1.80), [(.52, 0), (.52, .16)], '#7a4a35', rot=(pi / 2, 0, 0), n=24); p.bloc((x, y - .05, .95), (.82, .12, 1.7), col, biseau=.04); p.tour((x, y + .02, 1.78), [(.41, 0), (.41, .13)], col, rot=(pi / 2, 0, 0), n=24); p.boule((x + .28, y - .13, .95), .05, '#ffcb52', sub=2)
@modele
def auberge():
    p = Piece(); maison(p, 5.0, 3.8, 2.7, '#fff3dc', '#8f5a3c', '#ff8a5c', '#d9553f'); porteb(p, 0, -1.95, '#4f9ac9'); [fenetre(p, x, -1.93, 1.75) for x in (-1.6, 1.6)]; [p.bloc((x, -2.1, 1.22), (.85, .28, .18), '#8f5a3c', biseau=.04) for x in (-1.6, 1.6)]
    for x in (-1.6, 1.6): [p.boule((x + q * .16, -2.12, 1.38), .10, ['#ff7a9c', '#ffd84a', '#ffffff'][q % 3], sub=2) for q in (-2, -1, 0, 1, 2)]
    p.cyl((1.5, .7, 3.4), .34, .28, 1.9, PI, bas=PI2, n=10); p.tube([(-2.6, -2.0, 2.7), (-3.3, -2.0, 2.7)], [.05, .05], '#7a4a35', n=7, sub=1); p.bloc((-3.0, -2.0, 2.25), (.75, .08, .6), '#c98d4e', biseau=.05); p.tube([(-3.15, -2.06, 2.25), (-2.85, -2.06, 2.25)], [.12, .12], '#ffe08a', n=10, sub=1); return [p]
@modele
def forge():
    p = Piece(); [p.bloc((x, y, 1.35), (.26, .26, 2.7), '#6d4a3f', biseau=.05) for x in (-2, 2) for y in (-1.5, 1.5)]; p.bloc((0, .1, .10), (4.8, 3.8, .24), PI2, bas=PI3, biseau=.06); toit(p, (0, 0, 2.55), 5.2, 2.2, 1.7, '#7f8cb8', '#525c86'); p.bloc((-1.1, 1.0, 1.0), (1.7, 1.2, 1.8), PI, bas=PI3, biseau=.10, bruit=.03); p.cyl((-1.1, 1.0, 1.8), .55, .36, 2.8, PI, bas=PI2, n=10); p.bloc((-1.1, .42, .85), (.95, .2, .7), '#ff8a2a', m='lueur', biseau=.08); [p.boule((-1.1 + q * .22, .30, .58), .13, '#ffd23a', m='lueur', sub=2) for q in (-1, 0, 1)]
    p.cyl((.9, -.4, .2), .38, .34, .5, '#8f5a3c', n=14); p.bloc((.9, -.4, .92), (.95, .34, .24), '#6d7898', bas='#4b5370', biseau=.04); p.tube([(.45, -.4, .94), (.15, -.4, .98)], [.10, .02], '#6d7898', n=8, sub=1); p.cyl((1.6, 1.1, .2), .42, .46, .75, '#a8683c', n=16); [p.tube([(1.45 + q * .14, 1.1, .5), (1.4 + q * .2, 1.15 + q * .04, 1.7)], [.025, .025], c, n=6, sub=1) for q, c in ((0, '#eaf6ff'), (1, '#ffcb52'), (2, '#eaf6ff'))]; p.bloc((2.05, -1.62, 2.1), (.8, .08, .6), '#c98d4e', biseau=.05); p.bloc((2.05, -1.69, 2.18), (.4, .06, .16), '#59627e', biseau=.02); p.bloc((2.05, -1.69, 2.02), (.08, .06, .3), '#59627e', biseau=.02); return [p]
@modele
def arbre_lanterne():
    p = arbre(21, 7.4, '#7fe0c0', '#2a8f8a', [(0, 0, 7.4, 1.6), (1.7, .3, 6.2, 1.35), (-1.6, .6, 6.3, 1.4), (.1, -1.6, 6.0, 1.3), (-.3, 1.6, 6.2, 1.3)], 40)[0]; p.tube([(0, 0, 0), (.1, 0, 2.6)], [.62, .36], '#8a5b45', bas='#5e3b3a', n=12, bruit=.05)
    for i in range(9): a = i * .698; r = 1.5 + (i % 3) * .5; z = 4.1 - (i % 2) * .5; p.tube([(cos(a) * r, sin(a) * r, 5.8), (cos(a) * r, sin(a) * r, z + .2)], [.012, .012], '#6d4438', n=4, sub=1); p.boule((cos(a) * r, sin(a) * r, z), (.20, .20, .25), ['#ffe08a', '#ffb27a', '#a8f3ff'][i % 3], m='lueur', sub=2); p.cyl((cos(a) * r, sin(a) * r, z + .18), .13, .10, .08, '#8f5a3c', n=10, b=.02)
    porteb(p, .08, -.62, '#e9a24a'); return [p]
@modele
def etal(): # la boutique de Pik
    p = Piece(); p.bloc((0, 0, .5), (2.6, .9, 1.0), '#c98d4e', bas='#8d5a33', biseau=.05); [p.bloc((x, y, 1.3), (.13, .13, 2.6), '#8f5a3c', biseau=.03) for x in (-1.25, 1.25) for y in (-.4, .8)]
    for i in range(8): x = -1.4 + (i + .5) * .35; p.tube([(x, .95, 2.75), (x, .1, 2.65), (x, -.75, 2.28), (x, -.85, 2.08)], [(.18, .03)] * 4, ['#b85ad6', '#fff1d0'][i % 2], haut=(0, 0, 1), n=8, sub=3)
    g = random.Random(2); [p.boule((-1.0 + i * .28, -.05 + (i % 2) * .22, 1.08), .12, ['#ff6b5a', '#ffd84a', '#7fe08a', '#8fb4ff'][i % 4], sub=2) for i in range(5)]; p.tour((.75, 0, 1.0), [(.10, 0), (.17, .08), (.16, .22), (.06, .30), (.07, .38)], '#8ff6ff', m='lueur', n=14); p.tour((1.05, .15, 1.0), [(.08, 0), (.14, .07), (.13, .18), (.05, .26), (.06, .32)], '#ff8fb8', m='lueur', n=14); p.bloc((1.75, .1, .35), (.7, .7, .7), '#a8683c', biseau=.05); p.boule((1.75, .1, .75), (.28, .28, .18), '#ffcb52', sub=2, bruit=.05, freq=8); return [p]
@modele
def chantier(): p = Piece(); [p.bloc((x, y, .35), (.14, .14, .8), '#c98d4e', biseau=.03) for x in (-2, 2) for y in (-1.6, 1.6)]; [p.tube([(-2, y, .62), (2, y, .62)], [.018, .018], '#fff1d0', n=5, sub=1) for y in (-1.6, 1.6)]; [p.tube([(x, -1.6, .62), (x, 1.6, .62)], [.018, .018], '#fff1d0', n=5, sub=1) for x in (-2, 2)]; [p.bloc((-.6 + (i % 3) * .1, .4 + (i % 2) * .15, .12 + i * .16), (1.9, .32, .14), '#d99a56', rot=(0, 0, .06 * (i % 3)), biseau=.03) for i in range(4)]; [p.bloc((1.0 + (i % 2) * .45, -.3 + i * .12, .16 + (i // 3) * .3), (.42, .32, .3), PI, biseau=.05) for i in range(5)]; p.bloc((0, -1.75, .85), (1.2, .08, .65), '#fff1d0', biseau=.04); p.bloc((0, -1.72, .4), (.1, .08, .9), '#8f5a3c', biseau=.03); p.tube([(-.25, -1.81, .85), (0, -1.81, 1.05), (.25, -1.81, .85)], [.03] * 3, '#ff8a5c', n=6, sub=1); return [p]
@modele
def cloture(): p = Piece(); [p.tube([(x, 0, -.2), (x, 0, .95)], [.085, .075], '#a8683c', bas='#7a4a35', n=8, sub=2) for x in (-1, 0, 1)]; [p.tube([(-1.1, -.02, z), (0, .02, z + .03), (1.1, 0, z)], [.05] * 3, '#c98d4e', n=7, sub=2) for z in (.4, .75)]; return [p]
@modele
def lanterne(): p = Piece(); p.tube([(0, 0, -.2), (0, 0, 2.0), (.12, 0, 2.35), (.45, 0, 2.38)], [.075, .06, .05, .035], '#7a4a35', n=9); p.tube([(.42, 0, 2.38), (.42, 0, 2.2)], [.012, .012], '#4b3040', n=5, sub=1); p.cyl((.42, 0, 2.12), .16, .08, .09, '#4b3040', n=8, b=.02); p.boule((.42, 0, 1.95), (.14, .14, .18), '#ffe08a', m='lueur', sub=2); p.cyl((.42, 0, 1.74), .10, .13, .06, '#4b3040', n=8, b=.02); return [p]
@modele
def banniere(): p = Piece(); p.tube([(0, 0, -.2), (0, 0, 3.6)], [.07, .05], '#8f5a3c', n=8, sub=1); p.boule((0, 0, 3.68), .10, '#ffcb52', sub=2); p.tube([(-.5, -.04, 3.4), (.5, -.04, 3.4)], [.035, .035], '#8f5a3c', n=7, sub=1); p.tube([(0, -.09, 3.38), (0, -.10, 2.5), (0, -.08, 1.75), (0, -.08, 1.45)], [(.44, .02), (.42, .02), (.38, .02), (.03, .01)], '#4b5fd0', bas='#3a3f9c', haut=(0, 1, 0), n=10); p.tour((0, -.125, 2.75), [(.24, 0), (.24, .02)], '#ffe9b0', rot=(pi / 2, 0, 0), n=24); p.tube([(.03, -.16, 2.99), (-.06, -.16, 2.80), (.06, -.16, 2.68), (-.02, -.16, 2.52)], [.022] * 4, '#4b5fd0', n=5, sub=1); return [p]
@modele
def coffre(): p = Piece(); p.bloc((0, 0, .28), (.95, .62, .52), '#b8703c', bas='#8d5230', biseau=.05); [p.bloc((x, 0, .30), (.10, .67, .58), '#ffcb52', biseau=.025) for x in (-.36, .36)]; c = Piece('couvercle', (0, .3, .55)); c.tube([(-.47, 0, .55), (.47, 0, .55)], [(.31, .24), (.31, .24)], '#c98046', haut=(0, 1, 0), n=20, sub=2); [c.tube([(x - .05, 0, .55), (x + .05, 0, .55)], [(.335, .265)] * 2, '#ffcb52', haut=(0, 1, 0), n=20, sub=1) for x in (-.36, .36)]; c.bloc((0, -.33, .55), (.18, .08, .2), '#ffcb52', biseau=.03); return [p, c]
@modele
def epee_aube(): # Lame d'aube : or rose, large, croissant a la garde
    p = Piece(); p.tube([(0, .12, 0), (0, -.05, 0)], [.018, .021], '#3f3a7a', n=10); p.boule((0, .145, 0), .034, '#8ff6ff', m='lueur', sub=2); p.tube([(0, -.135, -.17), (0, -.075, -.12), (0, -.045, 0), (0, -.075, .12), (0, -.135, .17)], [(.004, .004), (.022, .026), (.03, .034), (.022, .026), (.004, .004)], '#ffb84a', haut=(1, 0, 0), n=10); p.boule((0, -.062, 0), (.038, .038, .038), '#ffd9f0', m='lueur', sub=2)
    p.tube([(0, -.08, 0), (0, -.30, .012), (0, -.66, .018), (0, -.92, -.03)], [(.050, .015), (.062, .015), (.056, .013), (.004, .003)], '#fff0e0', bas='#ffc7a8', haut=(1, 0, 0), n=8); p.tube([(0, -.10, 0), (0, -.40, .012), (0, -.74, .012)], [(.016, .018), (.016, .017), (.004, .010)], '#ff9f7a', m='lueur', haut=(1, 0, 0), n=8); return [p]
@modele
def epee_pierre(): # Lame de la Sentinelle : pierre claire et runes
    p = Piece(); p.tube([(0, .14, 0), (0, -.05, 0)], [.021, .024], '#5a4a55', n=10); p.boule((0, .165, 0), .040, PI2, sub=2); p.bloc((0, -.065, 0), (.07, .075, .34), PI, bas=PI2, biseau=.03); p.boule((0, -.068, 0), (.046, .042, .046), '#ff5f8f', m='lueur', sub=2)
    p.tube([(0, -.09, 0), (0, -.40, 0), (0, -.78, 0), (0, -.98, 0)], [(.070, .022), (.080, .023), (.078, .020), (.006, .004)], PI, bas=PI2, haut=(1, 0, 0), n=8, bruit=.006, freq=9); [p.tube([(k * .027, -.22 - i * .17, -.028), (k * .027, -.27 - i * .17, .0), (k * .027, -.22 - i * .17, .028)], [.007] * 3, '#5ff2ff', m='lueur', n=5, sub=1) for i in range(4) for k in (-1, 1)]; return [p]
@modele
def pierre_lune(): # point de voyage : pierre dressee percee d'une lune
    p = Piece(); p.tour((0, 0, 0), [(.95, 0), (1.0, .06), (.96, .18), (.80, .22)], PI2, n=10, carre=1); p.tour((0, 0, .18), [(.70, 0), (.72, .05), (.66, .14)], PI, n=10, carre=1)
    L = [(cos(a) * .52, 0, 1.42 + sin(a) * .62) for a in [(-90 + 24 + q * 52) * pi / 180 for q in range(7)]]; p.tube([(.18, 0, .25)] + L + [(-.18, 0, .25)], [(.15, .17)] + [(.15, .17), (.17, .17), (.17, .17), (.17, .17), (.17, .17), (.17, .17), (.15, .17)] + [(.15, .17)], PI, bas=PI2, haut=(0, 1, 0), n=10, bruit=.03, freq=4); p.boule((-.12, .02, 2.12), (.30, .20, .08), MO, sub=3, bruit=.04, freq=6)
    for i in range(6): a = i / 6 * 2 * pi; p.tube([(cos(a) * .80, sin(a) * .80, .225), (cos(a) * .90, sin(a) * .90, .19)], [.035, .035], '#5ff2ff', m='lueur', n=6, sub=1)
    c = Piece('lune', (0, 0, 1.42)); c.tube([(cos(a) * .26, 0, 1.42 + sin(a) * .26) for a in [(60 + q * 40) * pi / 180 for q in range(7)]], [.006, .05, .085, .10, .085, .05, .006], '#dffaff', m='lueur', haut=(0, 1, 0), n=9); return [p, c]
@modele
def fleur_lune(): # a cueillir
    p = Piece(); g = random.Random(4)
    for i in range(3):
        a = i * 2.1; x, y, h = cos(a) * .13, sin(a) * .13, .42 + .13 * i; p.tube([(x * .3, y * .3, 0), (x, y, h * .6), (x * 1.5, y * 1.5, h)], [.018, .015, .012], '#4fae72', n=6)
        for q in range(5): b = q / 5 * 2 * pi; p.tube([(x * 1.5, y * 1.5, h), (x * 1.5 + cos(b) * .09, y * 1.5 + sin(b) * .09, h + .07), (x * 1.5 + cos(b) * .17, y * 1.5 + sin(b) * .17, h + .04)], [(.02, .008), (.045, .010), (.004, .004)], '#cfe0ff', bas='#8f9cff', n=7, sub=2)
        p.boule((x * 1.5, y * 1.5, h + .035), .036, '#fff3a8', m='lueur', sub=2)
    for i in range(5): a = i / 5 * 2 * pi; p.tube([(0, 0, .02), (cos(a) * .16, sin(a) * .16, .12), (cos(a) * .30, sin(a) * .30, .04)], [(.02, .008), (.05, .010), (.004, .004)], '#6fc97a', n=6, sub=2)
    return [p]
@modele
def minerai(): # a ramasser : roche etoilee
    p = Piece(); p.boule((0, 0, .20), (.46, .40, .30), PI3, bas='#4e4560', sub=3, bruit=.10, freq=3)
    for x, y, h, a, b in ((0, 0, .58, .1, 0), (.20, .05, .40, .5, .1), (-.20, -.04, .44, -.45, .1), (.05, -.20, .36, .1, .55), (-.05, .20, .34, -.1, -.5)): p.tour((x, y, .22), [(.05, 0), (.085, .06), (.075, h * .6), (.004, h)], '#ffe27a', bas='#ff9f5a', rot=(b, a, 0), n=6, carre=1, m='lueur')
    return [p]
@modele
def faille(): # dechirure d'encre, debout
    p = Piece(); L = [(.05, 0, .10), (-.22, 0, .70), (.16, 0, 1.25), (-.12, 0, 1.85), (.10, 0, 2.55)]; p.tube(L, [(.05, .03), (.36, .06), (.44, .07), (.30, .06), (.01, .01)], '#ff4f9b', haut=(0, 1, 0), m='lueur', n=10); p.tube([(x, y, z) for x, y, z in L], [(.03, .05), (.28, .09), (.35, .10), (.22, .09), (.006, .01)], '#1c1033', bas='#0f0820', haut=(0, 1, 0), n=10)
    for i in range(9): a = i / 9 * 2 * pi; p.boule((cos(a) * (.5 + .2 * (i % 2)), sin(a) * (.4 + .2 * (i % 2)), .04), (.24, .20, .06), '#24134e', sub=2)
    return [p]
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'sylve.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mines.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'avant.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'combat.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'bazar.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'lune.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cote.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'royaume.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'troupes.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ciel.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'blanc.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'lumignons.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'temples.py'), encoding='utf8').read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'steppe.py'), encoding='utf8').read())
for n, f in M.items():
    if not SEULS or n in SEULS: ecrire(n, f)
