# Musiques et bruitages de la lune felee et de sa Bibliotheque. Python de Blender : sons_lune.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
def nappe(L, Q, a, t, d, v=.12): [poser(L if i % 2 else Q, voix(F(n), d, v), t) for i, n in enumerate(a)]
def chant(L, Q, mel, o, b, ins, v, tr=0): [poser(Q if i % 2 else L, ins(F(n + tr), max(.12, d * b * .96), v), (o + t) * b) for i, (t, n, d) in enumerate(mel)]
def lune(L, Q, b): # trois temps lents qui flottent, en fa lydien
    acc = [(41, 57, 60, 64), (43, 55, 59, 62), (40, 55, 59, 64), (45, 57, 60, 64)]; mel = [[(0, 76, 1.5), (1.5, 79, .5), (2, 84, 2)], [(0, 83, 1), (1, 79, 1), (2, 74, 2)], [(0, 71, 1.5), (1.5, 74, .5), (2, 79, 2)], [(0, 76, 3), (3, 72, 1)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4.2 * b, .11); poser(L, basse(F(a[0]), 3.0 * b, .24), o * b)
        for q in range(8): n = a[1 + (q * 2) % 3] + (12 if q % 3 else 24); poser(Q if q % 2 else L, celesta(F(n), .5 * b, .10), (o + q * .5) * b)
        if m >= 2: chant(L, Q, mel[m % 4], o, b, celesta if m < 8 else voix, .24, 0 if m < 8 else -12)
        if m >= 10 and m % 2: poser(Q, pizz(F(a[2] + 12), .2), (o + 2.5) * b)
morceau('m_lune', 76, 16, lune)
def bibliotheque(L, Q, b): # des pas dans une salle trop grande ; la melodie de la lune, en mineur, qui s'arrete avant la fin
    acc = [(38, 53, 57, 60), (34, 53, 57, 62), (43, 55, 58, 62), (45, 52, 55, 61)]; mel = [[(0, 72, 1.5), (1.5, 74, .5), (2, 77, 2)], [(0, 76, 1), (1, 74, 1), (2, 70, 2)], [(0, 70, 1.5), (1.5, 72, .5), (2, 74, 2)], [(0, 73, 2)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4.2 * b, .12); poser(L, basse(F(a[0]), 1.8 * b, .28), o * b)
        for q in (0, 2): poser(Q if q else L, tamb(140 if q else 95, .12, .20), (o + q) * b)
        for q, n in ((.5, 1), (1, 2), (1.5, 3), (2.5, 2), (3, 1), (3.5, 3)): poser(L if n % 2 else Q, celesta(F(a[n] + 12), .5 * b, .12), (o + q) * b)
        if m >= 2: chant(L, Q, mel[m % 4], o, b, celesta if m % 8 < 4 else voix, .24, 12 if m < 8 else 0)
morceau('m_bibliotheque', 72, 16, bibliotheque)
