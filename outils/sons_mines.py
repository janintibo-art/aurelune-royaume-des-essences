# Bruitages et musiques des mines. Python de Blender : sons_mines.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
def acier(v=1.0, d=.5): t = T(d); return v * sum(np.sin(2 * np.pi * f * t + i) * np.exp(-(9 + i * 3) * t) for i, f in enumerate((1240, 1873, 2710, 3950, 5230))) * np.minimum(1, t * 2000) * .3
def nappe(L, Q, a, t, d, v=.12): [poser(L if i % 2 else Q, voix(F(n), d, v), t) for i, n in enumerate(a)]
def chant(L, Q, mel, o, b, ins, v, tr=0): [poser(Q if i % 2 else L, ins(F(n + tr), max(.12, d * b * .96), v), (o + t) * b) for i, (t, n, d) in enumerate(mel)]
ecrire('fonte', suite([(0, souffle(1.1, 5200, 3.2) * .6)] + [(.05 + i * .11, bulle(300 + 140 * (i % 4), .16, .7)) for i in range(8)] + [(.2, celesta(F(96), .8, .3)), (.5, celesta(F(91), .8, .3))], 1.4), gain=.55)
ecrire('flamme', suite([(0, souffle(.7, 900, 4)), (0, tamb(90, .4, .8)), (.05, souffle(.5, 2600, 8) * .5)], .8), gain=.65)
ecrire('rails', suite([(0, acier(.35, .16)), (.10, acier(.22, .14)), (0, tamb(140, .1, .4))], .28), gain=.35)
def mines(L, Q, b): # les profondeurs : marimba, enclume au loin, si mineur
    acc = [(35, 54, 59, 62, 66), (43, 55, 59, 62, 67), (40, 52, 59, 64, 67), (42, 54, 58, 61, 66)]; mel = [[(0, 78, 1.5), (1.5, 79, .5), (2, 78, 1), (3, 74, 1)], [(0, 71, 3), (3, 74, 1)], [(0, 76, 1.5), (1.5, 74, .5), (2, 71, 2)], [(0, 73, 1), (1, 70, 1), (2, 66, 2)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:4], o * b, 4 * b, .12); poser(L, basse(F(a[0]), 1.8 * b, .30), o * b); poser(L, udu(80, .3), (o + 2.5) * b)
        for q, n in ((0, 1), (.75, 3), (1.5, 2), (2.25, 4), (3, 3)): poser(Q if n % 2 else L, marimba(F(a[n] + 12), .28), (o + q) * b)
        if m % 2: poser(Q, acier(.12, .6), (o + 2) * b); poser(L, acier(.07, .5), (o + 3) * b)
        if m >= 4: chant(L, Q, mel[m % 4], o, b, celesta if m < 10 else voix, .24 if m < 10 else .20, 0 if m < 10 else -12)
morceau('m_mines', 88, 16, mines)
def braseval(L, Q, b): # le village nain : une chanson de forge, en re, sur le marteau
    acc = [(38, 57, 62, 66), (43, 55, 59, 62), (38, 57, 62, 66), (45, 57, 61, 64)]; mel = [[(0, 74, 1), (1, 78, .5), (1.5, 79, .5), (2, 81, 1.5), (3.5, 78, .5)], [(0, 79, 1), (1, 78, .5), (1.5, 76, .5), (2, 74, 2)], [(0, 78, 1), (1, 76, .5), (1.5, 74, .5), (2, 69, 1), (3, 74, 1)], [(0, 76, 1.5), (1.5, 78, .5), (2, 73, 2)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .10)
        for q in (0, 2): poser(L, basse(F(a[0]), .9 * b, .36), (o + q) * b); poser(L, tamb(84, .35, .6), (o + q) * b)
        for q in (1, 3): poser(Q, acier(.16, .4), (o + q) * b); [poser(Q if i else L, pizz(F(n), .30), (o + q) * b) for i, n in enumerate(a[1:])]
        if m >= 2: chant(L, Q, mel[m % 4], o, b, flutiau if m < 10 else voix, .28 if m < 10 else .26, 0 if m < 10 else -12)
morceau('m_braseval', 100, 16, braseval)
ecrire('souffle', souffle(.5, 1600, 5) * .7, gain=.4)
def fourneau(L, Q, b): # le donjon : un soufflet qui respire, des enclumes, un chant grave ; mi mineur, puis la chaleur revient
    acc = [(28, 52, 55, 59), (36, 52, 55, 60), (33, 52, 57, 60), (35, 51, 54, 59)]; mel = [[(0, 71, 1.5), (1.5, 72, .5), (2, 71, 1), (3, 67, 1)], [(0, 64, 3), (3, 67, 1)], [(0, 69, 1.5), (1.5, 71, .5), (2, 72, 1), (3, 69, 1)], [(0, 66, 2), (2, 63, 1), (3, 59, 1)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .13); poser(L, basse(F(a[0] + 12), 1.9 * b, .34), o * b); poser(L, basse(F(a[0] + 12), .9 * b, .22), (o + 2.5) * b)
        poser(L if m % 2 else Q, souffle(1.6 * b, 700, 2) * .10, o * b); poser(Q if m % 2 else L, souffle(1.4 * b, 1100, 3) * .07, (o + 2) * b)
        for q in (1, 2.5, 3): poser(Q, acier(.13 if q != 3 else .20, .5), (o + q) * b)
        for q, n in ((.5, 1), (1.25, 2), (2, 3), (3.25, 2)): poser(L if n % 2 else Q, marimba(F(a[n]), .24), (o + q) * b)
        if m >= 2: chant(L, Q, mel[m % 4], o, b, voix if m < 10 else flutiau, .24, -12 if m < 10 else 0)
morceau('m_fourneau', 84, 16, fourneau)
def avant(L, Q, b): # l'Avant : une boite a musique, sol lydien, a trois temps
    acc = [(43, 59, 62, 66), (45, 57, 61, 64), (40, 59, 64, 67), (38, 57, 62, 66)]; mel = [[(0, 86, 1), (1, 85, .5), (1.5, 83, .5), (2, 78, 1)], [(0, 81, 2), (2, 76, 1)], [(0, 79, 1), (1, 83, 1), (2, 86, 1)], [(0, 85, 1.5), (1.5, 83, .5), (2, 81, 1)], [(0, 83, 1), (1, 86, 1), (2, 90, 1)], [(0, 88, 1.5), (1.5, 85, .5), (2, 81, 1)], [(0, 83, 1), (1, 79, .5), (1.5, 78, .5), (2, 76, 1)], [(0, 78, 3)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 3; nappe(L, Q, a[1:], o * b, 3 * b, .11); poser(L, basse(F(a[0]), 1.4 * b, .24), o * b)
        for q in (1, 2): [poser(Q if i % 2 else L, pizz(F(n), .20), (o + q) * b) for i, n in enumerate(a[1:])]
        chant(L, Q, mel[m % 8], o, b, celesta, .30, 0 if m < 8 else -12)
        if m >= 8: chant(L, Q, mel[m % 8], o, b, flutiau, .17, -12)
        if m % 4 == 3: poser(Q, celesta(F(102), .8, .12), (o + 2.5) * b)
morceau('m_avant', 96, 12, avant)
ecrire('monde', suite([(0, souffle(1.2, 2600, 1.6) * .5)] + [(.06 * i, celesta(F(n), .9, .34)) for i, n in enumerate((67, 74, 78, 81, 86, 90))] + [(.55, voix(F(62), 1.2, .3)), (.55, voix(F(69), 1.2, .25))], 2.0), gain=.6)
