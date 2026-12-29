# Bruitages de la Cote des Brumes. Python de Blender : sons_cote.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
ecrire('gel', suite([(0, souffle(.5, 6200, 7) * .5)] + [(.03 + i * .045, celesta(F(n), .7, .5)) for i, n in enumerate((93, 88, 95, 90, 98))] + [(.10, souffle(.12, 7500, 30) * .7), (.24, souffle(.08, 5200, 45) * .6)], 1.0), gain=.55)
def nappe(L, Q, a, t, d, v=.12): [poser(L if i % 2 else Q, voix(F(n), d, v), t) for i, n in enumerate(a)]
def chant(L, Q, mel, o, b, ins, v, tr=0): [poser(Q if i % 2 else L, ins(F(n + tr), max(.12, d * b * .96), v), (o + t) * b) for i, (t, n, d) in enumerate(mel)]
def vague(d, v): t = T(d); return filtre(R.normal(size=len(t)), 900) * np.sin(np.pi * t / d) ** 2.2 * v
def cote(L, Q, b): # une valse de port, en sol : flute, pizzicati, et la mer qui respire
    acc = [(43, 59, 62, 67), (40, 59, 64, 67), (48, 60, 64, 67), (50, 57, 62, 66)]; mel = [[(0, 74, 1.5), (1.5, 76, .5), (2, 79, 1)], [(0, 78, .5), (.5, 76, .5), (1, 71, 2)], [(0, 72, 1), (1, 76, 1), (2, 79, 1)], [(0, 78, 1.5), (1.5, 74, 1.5)]]; mel2 = [[(0, 83, 2), (2, 81, 1)], [(0, 79, 1), (1, 76, 2)], [(0, 76, .5), (.5, 79, .5), (1, 84, 2)], [(0, 81, 3)]]
    for m in range(24):
        a = acc[m % 4]; o = m * 3; poser(L, basse(F(a[0]), 1.4 * b, .30), o * b); [poser(Q if q == 1 else L, pizz(F(a[1 + (q + m) % 3]), .26), (o + q) * b) for q in (1, 2)]; poser(L, calebasse(.35), (o + 1) * b); poser(Q, calebasse(.35), (o + 2) * b)
        if m % 4 == 0: poser(L if m % 8 else Q, vague(5.2 * b, .10), o * b)
        if 4 <= m < 20: chant(L, Q, (mel if m % 16 < 12 else mel2)[m % 4], o, b, flutiau if m < 12 else flute, .20)
        if m >= 12: chant(L, Q, [(0, a[2] + 12, .5), (1, a[3] + 12, .5), (2, a[1] + 24, .5)], o, b, marimba if m % 2 else kalimba, .13)
        if m >= 16: nappe(L, Q, a[1:], o * b, 3.2 * b, .06)
morceau('m_cote', 132, 24 * 3 // 4, cote)
def abysse(L, Q, b): # sous la mer : trois notes qui montent, des gouttes, un choeur tres loin
    acc = [(38, 57, 62, 65), (36, 55, 60, 64), (34, 53, 58, 62), (33, 52, 57, 61)]; mel = [[(0, 69, 1), (1, 74, 1), (2, 77, 2)], [(0, 76, 1.5), (1.5, 72, 2.5)], [(0, 70, 1), (1, 74, 1), (2, 77, 2)], [(0, 76, 1), (1, 73, 3)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4.3 * b, .12); poser(L, basse(F(a[0]), 3.0 * b, .26), o * b)
        for q in range(8): n = a[1 + (q * 2 + m) % 3] + (12 if q % 3 else 24); (q + m) % 5 == 4 or poser(Q if q % 2 else L, celesta(F(n), .7 * b, .09), (o + q * .5) * b)
        for q in (1.5, 3.25): poser(L if q > 2 else Q, bulle(420 + 90 * (m % 3), .16, .07), (o + q) * b)
        if m % 4 == 0: poser(Q, cloche(F(a[2]), 4.0, .14), o * b)
        if m >= 3: chant(L, Q, mel[m % 4], o, b, voix if m < 8 or m > 11 else flute, .22, 0 if m < 8 else 12)
morceau('m_abysse', 70, 16, abysse)
