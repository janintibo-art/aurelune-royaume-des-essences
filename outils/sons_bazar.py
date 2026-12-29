# Bruitages et musiques du Bazar, de la Grande Reserve et de l'Encre. Python de Blender : sons_bazar.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
def acier(v=1.0, d=.5): t = T(d); return v * sum(np.sin(2 * np.pi * f * t + i) * np.exp(-(9 + i * 3) * t) for i, f in enumerate((1240, 1873, 2710, 3950, 5230))) * np.minimum(1, t * 2000) * .3
def nappe(L, Q, a, t, d, v=.12): [poser(L if i % 2 else Q, voix(F(n), d, v), t) for i, n in enumerate(a)]
def chant(L, Q, mel, o, b, ins, v, tr=0): [poser(Q if i % 2 else L, ins(F(n + tr), max(.12, d * b * .96), v), (o + t) * b) for i, (t, n, d) in enumerate(mel)]
def glisse(f0, f1, d, v=1.0): t = T(d); f = f0 * (f1 / f0) ** (t / d); return v * np.sin(2 * np.pi * np.cumsum(f) / SR) * np.minimum(1, t * 200) * np.exp(-4 * t / d) if 'SR' in globals() else v * np.sin(2 * np.pi * f * t) * np.exp(-4 * t / d)
ecrire('colle', suite([(0, glisse(180, 90, .22, .8)), (.02, bulle(240, .2, .8)), (.12, bulle(170, .2, .7)), (.2, glisse(110, 75, .18, .5))], .45), gain=.6)
ecrire('decolle', suite([(0, glisse(90, 420, .20, .7)), (.16, tamb(260, .10, .8)), (.18, bulle(520, .12, .6))], .4), gain=.6)
ecrire('maillet', suite([(0, tamb(70, .5, 1.0)), (0, tamb(210, .12, .9)), (.01, souffle(.25, 1800, 9) * .5), (.05, acier(.10, .3))], .6), gain=.8)
def bazar(L, Q, b): # une danse de foire qui boite, en re dorien
    acc = [(38, 57, 62, 65), (43, 55, 59, 62), (36, 55, 60, 64), (38, 57, 62, 65)]; mel = [[(0, 74, .5), (.5, 76, .5), (1, 77, .5), (1.5, 81, .5), (2, 79, .5), (2.5, 77, .5), (3, 76, 1)], [(0, 74, .5), (.5, 71, .5), (1, 74, 1), (2, 79, .75), (2.75, 77, .25), (3, 74, 1)], [(0, 76, .5), (.5, 79, .5), (1, 84, .5), (1.5, 83, .5), (2, 79, 1), (3, 76, .5), (3.5, 72, .5)], [(0, 77, .5), (.5, 76, .5), (1, 74, .5), (1.5, 69, .5), (2, 74, 1.5)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .07)
        for q in (0, 1.5, 3): poser(L, basse(F(a[0]), .6 * b, .36), (o + q) * b)
        for q in (.5, 1, 2, 2.5, 3.5): [poser(Q if i % 2 else L, pizz(F(n), .24), (o + q) * b) for i, n in enumerate(a[1:])]
        for q, v in ((0, .6), (1.5, .35), (2, .5), (3, .35), (3.5, .25)): poser(Q, tamb(120 if q in (0, 2) else 210, .16, v), (o + q) * b)
        if m % 4 == 3: poser(L, acier(.10, .4), (o + 3.5) * b)
        if m >= 2: chant(L, Q, mel[m % 4], o, b, flutiau if m < 9 else marimba_, .28, 0 if m < 9 else -12)
def marimba_(f, d, v): return marimba(f, v)
morceau('m_bazar', 116, 16, bazar)
def reserve(L, Q, b): # le donjon : une horloge, des tiroirs, un air de foire tres lent
    acc = [(38, 53, 57, 62), (34, 53, 58, 62), (43, 55, 58, 62), (45, 52, 57, 61)]; mel = [[(0, 77, 1.5), (1.5, 76, .5), (2, 74, 2)], [(0, 74, 1), (1, 77, 1), (2, 70, 2)], [(0, 70, 1.5), (1.5, 74, .5), (2, 79, 1), (3, 77, 1)], [(0, 76, 2), (2, 73, 2)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .12); poser(L, basse(F(a[0]), 1.9 * b, .30), o * b); poser(L, basse(F(a[0]), .9 * b, .18), (o + 2.5) * b)
        for q in range(4): poser(Q if q % 2 else L, tamb((900, 700)[q % 2], .03, .16), (o + q) * b)
        for q, n in ((.5, 1), (1.5, 3), (2.25, 2), (3.5, 3)): poser(L if n % 2 else Q, pizz(F(a[n] + 12), .20), (o + q) * b)
        if m >= 2: chant(L, Q, mel[m % 4], o, b, celesta if m < 10 else voix, .24, 0 if m < 10 else -12)
        if m % 4 == 3: poser(Q, udu(80, .3), (o + 3) * b)
morceau('m_reserve', 80, 16, reserve)
def encre(L, Q, b): # le monde sans nom : presque rien, et une note qui cherche la suivante
    acc = [(33, 52, 57, 60), (29, 53, 57, 60), (38, 53, 57, 62), (28, 52, 56, 59)]; mel = [[(0, 76, 3)], [(1, 72, 2)], [(0, 74, 2), (3, 77, 1)], [(1, 71, 3)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4.2 * b, .13); poser(L, basse(F(a[0] + 12), 3.4 * b, .22), o * b); poser(Q if m % 2 else L, souffle(3.2 * b, 420, 1.4) * .08, (o + .5) * b)
        if m >= 1: chant(L, Q, mel[m % 4], o, b, celesta, .22, 0 if m < 8 else 12)
morceau('m_encre', 60, 16, encre)
