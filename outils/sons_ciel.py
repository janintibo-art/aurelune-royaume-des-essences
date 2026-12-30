# Musiques des Iles Decousues. Python de Blender : sons_ciel.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
def nappe(L, Q, a, t, d, v=.12): [poser(L if i % 2 else Q, voix(F(n), d, v), t) for i, n in enumerate(a)]
def chant(L, Q, mel, o, b, ins, v, tr=0): [poser(Q if i % 2 else L, ins(F(n + tr), max(.12, d * b * .96), v), (o + t) * b) for i, (t, n, d) in enumerate(mel)]
def vent(d, v): t = T(d); return filtre(R.normal(size=len(t)), 1500) * np.sin(np.pi * t / d) ** 2.0 * v
def ciel(L, Q, b): # un vol a six temps, en re lydien : les pizzicati cousent, la flute plane
    acc = [(50, 62, 66, 69), (52, 64, 68, 71), (47, 59, 62, 66), (45, 61, 64, 69)]
    mel = [[(0, 78, 2), (2, 81, 1), (3, 80, 1.5), (4.5, 78, 1.5)], [(0, 76, 2), (2, 80, 1), (3, 83, 3)], [(0, 81, 1), (1, 80, 1), (2, 78, 1), (3, 74, 3)], [(0, 76, 1.5), (1.5, 73, 1.5), (3, 76, 3)]]
    mel2 = [[(0, 86, 3), (3, 85, 1), (4, 83, 2)], [(0, 83, 1.5), (1.5, 80, 1.5), (3, 83, 3)], [(0, 81, 1), (1, 83, 1), (2, 86, 2), (4, 83, 2)], [(0, 81, 6)]]
    for m in range(20):
        a = acc[m % 4]; o = m * 6; poser(L, basse(F(a[0] - 12), 2.6 * b, .26), o * b); poser(Q, basse(F(a[0] - 5), 1.4 * b, .16), (o + 3) * b)
        for q in range(6): poser(Q if q % 2 else L, pizz(F(a[1 + (0, 1, 2, 1, 2, 0)[q]] + (12 if q in (2, 4) else 0)), .20), (o + q) * b)
        if m % 4 == 0: poser(L if m % 8 else Q, vent(9 * b, .08), o * b)
        if m % 2: poser(L, calebasse(.22), (o + 3) * b)
        if 2 <= m < 18: chant(L, Q, (mel2 if m // 4 in (2, 3) else mel)[m % 4], o, b, flute if m < 14 else flutiau, .19)
        if m >= 8: nappe(L, Q, a[1:], o * b, 6.3 * b, .07)
        if m >= 10: chant(L, Q, [(1.5, a[2] + 12, .5), (2.5, a[3] + 12, .5), (4.5, a[1] + 24, .5)], o, b, celesta, .10)
morceau('m_ciel', 184, 20 * 6 // 4, ciel)
def livre(L, Q, b): # l'interieur du livre : un tic-tac de ciseaux, une aiguille qui passe, un choeur de papier
    acc = [(40, 59, 64, 67), (36, 60, 64, 67), (45, 57, 60, 64), (47, 59, 63, 66)]
    mel = [[(0, 71, 1.5), (1.5, 76, .5), (2, 79, 2)], [(0, 78, 1), (1, 76, 1), (2, 72, 2)], [(0, 76, 1.5), (1.5, 72, .5), (2, 69, 2)], [(0, 71, 1), (1, 75, 1), (2, 78, 2)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4.3 * b, .10); poser(L, basse(F(a[0]), 2.8 * b, .24), o * b)
        for q in range(4): poser(Q if q % 2 else L, calebasse(.24 if q % 2 else .14), (o + q) * b)
        for q in range(8): n = a[1 + (q + m) % 3] + (12 if q % 2 else 0); (q * 3 + m) % 7 == 0 or poser(L if q % 2 else Q, pizz(F(n), .13), (o + q * .5) * b)
        if m % 4 == 3: poser(Q, cloche(F(a[3] + 12), 3.0, .10), (o + 2) * b)
        if m >= 2: chant(L, Q, mel[m % 4], o, b, celesta if m < 8 else flute if m < 13 else kalimba, .17, 0 if m < 12 else 12)
morceau('m_livre', 84, 16, livre)
