# Bruitages et musiques, fabriques par calcul. Python de Blender : sons.py <dossier>
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from instruments import *
def lame(d, f0, f1, k=9): t = T(d); return (bande(R.normal(size=len(t)), f0, .5) * np.exp(-((t - d * .25) / (d * .16)) ** 2) + bande(R.normal(size=len(t)), f1, .4) * np.exp(-((t - d * .45) / (d * .2)) ** 2)) * .6
def acier(v=1.0, d=.5): t = T(d); return v * sum(np.sin(2 * np.pi * f * t + i) * np.exp(-(9 + i * 3) * t) for i, f in enumerate((1240, 1873, 2710, 3950, 5230))) * np.minimum(1, t * 2000) * .3
def arpege(L, p=.07, ins=celesta, d=1.4): return suite([(i * p, ins(F(n), d)) for i, n in enumerate(L)], len(L) * p + d + .1)
ecrire('epee1', lame(.28, 1500, 3200), gain=.42); ecrire('epee2', lame(.28, 1900, 2600), gain=.42); ecrire('epee3', suite([(0, lame(.42, 900, 2600)), (.05, ton(300, 120, .3, 8) * .4)], .5), gain=.55)
ecrire('touche', suite([(0, tamb(170, .2)), (0, souffle(.12, 4200, 34)), (.005, acier(.35, .22))], .35), gain=.72); ecrire('clang', suite([(0, acier(1, .6)), (0, tamb(220, .15, .6))], .65), gain=.5)
ecrire('aie', suite([(0, tamb(120, .25)), (.02, ton(480, 260, .2, 8) * .6)], .35), gain=.65); ecrire('esquive', rafale(.34, 1400, 700), gain=.45); ecrire('parfait', arpege((79, 86, 91), .05), gain=.6); ecrire('croissant', suite([(0, lame(.5, 1200, 4200)), (0, ton(420, 1500, .5, 5) * .5), (.08, celesta(F(84), .9, .5))], 1.1), gain=.6)
ecrire('ronde', suite([(i * .12, celesta(F(n), 1.5, .8)) for i, n in enumerate((72, 76, 79, 84, 88, 91))] + [(0, voix(F(60), 2.0, .4))], 2.4), gain=.6); ecrire('ko', suite([(0, ton(420, 90, .35, 6)), (.02, souffle(.35, 1400, 9)), (.1, bulle(300, .25))], .5), gain=.65); ecrire('eclat', suite([(0, celesta(F(88), .6)), (.05, celesta(F(95), .8))], .95), gain=.42)
ecrire('niveau', suite([(t, flutiau(F(n), .3, .7)) for t, n in ((0, 67), (.12, 72), (.24, 76), (.36, 79), (.60, 76), (.72, 84))] + [(t, celesta(F(n + 12), 1.6, .5)) for t, n in ((0, 67), (.12, 72), (.24, 76), (.36, 79), (.72, 84))] + [(0, tamb(90)), (.36, tamb(90)), (.72, tamb(70))], 2.6), gain=.75)
ecrire('apprendre', suite([(i * .1, celesta(F(n), 2.0)) for i, n in enumerate((62, 69, 74, 78, 81, 86, 90))] + [(0, voix(F(50), 2.6, .6)), (.3, voix(F(62), 2.2, .4))], 3.0), gain=.72); ecrire('resolu', arpege((67, 74, 79, 83, 86), .09), gain=.62); ecrire('sceau', suite([(0, celesta(F(86), .9)), (0, ton(900, 300, .25, 10) * .5), (.06, cloche(F(74), 1.2, .4))], 1.3), gain=.55); ecrire('magie', suite([(0, ton(500, 1400, .3, 6) * .5), (0, rafale(.3, 2500, 1800) * .5)], .35), gain=.4); ecrire('effacer', suite([(0, ton(1200, 400, .3, 8)), (0, souffle(.3, 2500, 10) * .5)], .4), gain=.4)
ecrire('non', suite([(0, pizz(F(52), 1, .3)), (.11, pizz(F(47), 1, .35))], .5), gain=.5); ecrire('nav', bois(980, .8), gain=.28); ecrire('valide', suite([(0, celesta(F(79), .4)), (.06, celesta(F(84), .5))], .6), gain=.4); ecrire('mot', suite([(0, bois(620, .7)), (.04, bois(820, .4))], .2), gain=.22)
ecrire('pas', suite([(0, souffle(.09, 1100, 45)), (0, tamb(130, .08, .3))], .12), gain=.3); ecrire('saut', ton(240, 520, .18, 10) + souffle(.18, 1800, 16) * .5, gain=.35); ecrire('pousse', suite([(0, bande(R.normal(size=int(.32 * SR)), 260, .8) * np.hanning(int(.32 * SR)))], .34), gain=.5); ecrire('boum', suite([(0, tamb(62, .45)), (0, souffle(.4, 700, 10))], .5), gain=.8)
ecrire('dalle', suite([(0, tamb(70, .35)), (.03, bois(360, .6))], .45), gain=.75); ecrire('porte', suite([(i * .13, tamb(66 + i * 2, .3, .7)) for i in range(10)] + [(0, bande(R.normal(size=int(1.5 * SR)), 180, .8) * np.hanning(int(1.5 * SR)) * 1.2)], 1.8), gain=.75); ecrire('coffre', suite([(0, bois(420)), (.08, bois(300)), (.2, celesta(F(76), 1)), (.28, celesta(F(80), 1)), (.36, celesta(F(83), 1.4))], 1.9), gain=.6)
ecrire('arc', suite([(0, pizz(F(50), 1, .25)), (.01, rafale(.25, 2600, 1500) * .5)], .3), gain=.45); ecrire('encre', suite([(0, bulle(160, .28)), (.09, bulle(240, .22, .7)), (0, souffle(.2, 900, 14) * .4)], .4), gain=.5); ecrire('gobelin', gosier(.42, ((0, 170), (.12, 330), (.42, 190)), ((0, 420), (.15, 800), (.42, 500)), ((0, 1100), (.15, 1700), (.42, 1200)), ((0, 0), (.04, 1), (.3, .8), (.42, 0)), ((0, .4), (.42, .7))), gain=.5); ecrire('masque', suite([(0, acier(.6, .3)), (0, bois(700)), (.05, bois(1100)), (.09, bois(900)), (.12, bulle(300, .3, .6)), (.2, celesta(F(81), 1, .5))], 1.2), gain=.65); ecrire('pouf', souffle(.4, 1500, 9) + ton(500, 1200, .4, 9) * .3, gain=.5)
ecrire('golem', gosier(1.6, ((0, 48), (.5, 78), (1.6, 44)), ((0, 240), (.5, 480), (1.6, 260)), ((0, 700), (.5, 1000), (1.6, 700)), ((0, 0), (.2, 1), (1.1, .9), (1.6, 0)), ((0, .7), (1.6, .9))) + np.pad(bande(R.normal(size=int(1.4 * SR)), 140, .8) * np.hanning(int(1.4 * SR)) * .8, (0, len(T(1.6)) - int(1.4 * SR))), gain=.85); ecrire('golem_pas', suite([(0, tamb(48, .5)), (0, souffle(.3, 400, 12))], .55), gain=.75); ecrire('golem_poing', suite([(0, tamb(42, .9, 1.4)), (0, souffle(.9, 900, 6)), (.05, bois(200)), (.12, bois(260)), (.2, bois(180))], 1.1), gain=.95)
ecrire('bati', suite([(i * .1, bois(500 + 90 * (i % 3), .9)) for i in range(8)] + [(.1 * i, tamb(120, .2, .5)) for i in range(8)] + [(.85 + i * .07, celesta(F(n), 1.6)) for i, n in enumerate((67, 72, 76, 79, 84))], 3.0), gain=.75); ecrire('plouf', suite([(0, souffle(.7, 1300, 6)), (.05, bulle(200, .3)), (.18, bulle(320, .25, .6))], .8), gain=.65)
# ------------------------------------------------- musiques : flute, cordes pincees, choeur, celesta
def nappe(L, Q, a, t, d, v=.12): [poser(L if i % 2 else Q, voix(F(n), d, v), t) for i, n in enumerate(a)]
def chant(L, Q, mel, o, b, ins, v, tr=0): [poser(Q if i % 2 else L, ins(F(n + tr), max(.12, d * b * .96), v), (o + t) * b) for i, (t, n, d) in enumerate(mel)]
def prairie(L, Q, b): # re majeur, marche legere
    acc = [(50, 57, 62, 66), (47, 54, 59, 62), (43, 50, 59, 62), (45, 52, 57, 61)]; mel = [[(0, 78, 1), (1, 81, .5), (1.5, 83, .5), (2, 81, 1.5), (3.5, 78, .5)], [(0, 76, .5), (.5, 78, .5), (1, 74, 1), (2, 71, 2)], [(0, 74, 1), (1, 76, .5), (1.5, 78, .5), (2, 79, 1), (3, 78, 1)], [(0, 76, 1.5), (1.5, 74, .5), (2, 73, 1), (3, 69, 1)], [(0, 78, 1), (1, 81, .5), (1.5, 83, .5), (2, 86, 1.5), (3.5, 85, .5)], [(0, 83, 1), (1, 81, .5), (1.5, 78, .5), (2, 81, 2)], [(0, 79, 1), (1, 78, .5), (1.5, 76, .5), (2, 74, 1), (3, 76, 1)], [(0, 74, 3)]]
    for m in range(24):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .075)
        for q, n in enumerate((0, 2, 1, 3, 2, 3, 1, 2)): poser(L if q % 2 else Q, pizz(F(a[n] + (12 if n else 0)), .42 if q % 2 else .55), (o + q * .5) * b)
        for q in (0, 2): poser(L, tamb(80, .4, .5), (o + q) * b)
        for q in range(4): poser(Q, calebasse(.35), (o + q + .5) * b)
        if m >= 4: chant(L, Q, mel[(m - 4) % 8], o, b, flutiau if m < 12 or m >= 20 else celesta, .30 if m < 12 or m >= 20 else .34)
        if m >= 12: chant(L, Q, [(t, n, d) for t, n, d in mel[(m - 4) % 8] if d >= 1], o, b, voix, .16, -12)
morceau('m_prairie', 112, 24, prairie)
def aubeclaire(L, Q, b): # valse tendre en fa
    acc = [(41, 57, 60, 65), (38, 57, 62, 65), (46, 58, 62, 65), (48, 58, 64, 67)]; mel = [[(0, 72, 2), (2, 77, 1)], [(0, 81, 1.5), (1.5, 79, .5), (2, 77, 1)], [(0, 74, 2), (2, 77, 1)], [(0, 76, 2), (2, 72, 1)], [(0, 81, 2), (2, 84, 1)], [(0, 82, 1), (1, 81, 1), (2, 77, 1)], [(0, 79, 1.5), (1.5, 77, .5), (2, 76, 1)], [(0, 77, 3)]]
    for m in range(24):
        a = acc[m % 4]; o = m * 3; poser(L, basse(F(a[0]), 1.6 * b, .30), o * b); nappe(L, Q, a[1:], o * b, 3 * b, .07)
        for q in (1, 2): [poser(Q if i else L, pizz(F(n), .28), (o + q) * b) for i, n in enumerate(a[1:])]
        for q in range(6): poser(L if q % 2 else Q, celesta(F(a[1 + q % 3] + 12), 1.2, .11), (o + q * .5) * b)
        if m >= 4: chant(L, Q, mel[(m - 4) % 8], o, b, celesta if m % 16 < 8 else flutiau, .36 if m % 16 < 8 else .26)
morceau('m_aubeclaire', 104, 18, aubeclaire)
def combat(L, Q, b, base=(45, 45, 41, 43), haut=0):
    mel = [[(0, 81, .75), (.75, 84, .75), (1.5, 88, 1), (2.5, 86, .5), (3, 84, .5), (3.5, 83, .5)], [(0, 81, 1.5), (1.5, 76, .5), (2, 79, 1), (3, 76, 1)], [(0, 77, .75), (.75, 81, .75), (1.5, 84, 1), (2.5, 83, .5), (3, 81, .5), (3.5, 79, .5)], [(0, 79, 1), (1, 83, 1), (2, 86, 1), (3, 88, 1)]]
    for m in range(16):
        r = base[m % 4]; o = m * 4; nappe(L, Q, (r + 12, r + 19, r + 24), o * b, 4 * b, .08)
        for q in range(8): poser(L, basse(F(r - (0 if q % 4 else 12)), .45 * b, .42), (o + q * .5) * b); poser(Q if q % 2 else L, pizz(F(r + (12, 19, 24, 19)[q % 4]), .36), (o + q * .5) * b)
        for q in (0, .75, 1.5, 2, 2.75, 3.5): poser(L, tamb(70, .35, .85), (o + q) * b)
        for q in (1, 3): poser(Q, tamb(170, .2, .6), (o + q) * b); poser(Q, souffle(.16, 3800, 22) * .30, (o + q) * b)
        for q in range(16): poser(Q if q % 2 else L, calebasse(.22 + .15 * (q % 4 == 2), .06), (o + q * .25) * b)
        if m >= 4 or haut: chant(L, Q, mel[m % 4], o, b, flutiau if m < 12 else voix, .28 if m < 12 else .30, haut)
morceau('m_combat', 144, 16, combat)
morceau('m_gardien', 156, 16, lambda L, Q, b: combat(L, Q, b, (40, 43, 41, 47), -5))
def temple(L, Q, b):
    acc = [(38, 57, 62, 65), (36, 55, 60, 64), (34, 53, 58, 62), (33, 52, 57, 61)]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .13); poser(L, voix(F(a[0]), 4 * b, .22), o * b); poser(L, tamb(50, 1.2, .5), o * b)
        for q, n in ((0, 1), (.75, 2), (1.5, 3), (2.5, 2), (3.25, 3)): poser(Q if n == 2 else L, marimba(F(a[n] + 12), .34), (o + q) * b)
        if m % 4 == 3: poser(Q, cloche(F(a[3] + 12), 3, .16), (o + 2) * b)
        if m >= 8: chant(L, Q, [[(0, 81, 3), (3, 79, 1)], [(0, 76, 4)], [(0, 77, 2), (2, 74, 2)], [(0, 73, 4)]][m % 4], o, b, celesta, .25)
morceau('m_temple', 84, 16, temple)

# ------------------------------------------------- 0.3 : la foret de Sylve
ecrire('rebond', suite([(0, ton(180, 620, .34, 7)), (.02, bulle(260, .26, .8, 2.6)), (.10, celesta(F(86), .5, .35))], .6), gain=.62); ecrire('crache', suite([(0, souffle(.12, 1500, 26)), (0, bulle(190, .18, .9, 2.4))], .25), gain=.5); ecrire('cloche', suite([(0, cloche(F(79), 2.4, 1)), (.02, cloche(F(86), 2.0, .5)), (.24, celesta(F(91), 1.4, .4))], 2.6), gain=.62)
ecrire('tinte', suite([(0, celesta(F(93), .9, .7)), (.11, celesta(F(98), .9, .6)), (.24, celesta(F(95), 1.0, .5))], 1.4), gain=.34); ecrire('alerte', suite([(0, ton(520, 760, .12, 9)), (.09, ton(760, 1040, .16, 9))], .3), gain=.42); ecrire('quete', suite([(t, flutiau(F(n), .24, .7)) for t, n in ((0, 72), (.12, 76), (.24, 79))] + [(t, celesta(F(n), 1.4, .6)) for t, n in ((.24, 84), (.34, 88), (.44, 91))], 2.0), gain=.62)
ecrire('ronce', gosier(1.5, ((0, 92), (.4, 210), (.9, 150), (1.5, 70)), ((0, 380), (.4, 900), (1.5, 420)), ((0, 1300), (.4, 2300), (1.5, 1200)), ((0, 0), (.12, 1), (1.0, .8), (1.5, 0)), ((0, .4), (1.5, .8)), air=.25) + np.pad(bande(R.normal(size=int(1.3 * SR)), 900, .9) * np.hanning(int(1.3 * SR)) * .35, (0, len(T(1.5)) - int(1.3 * SR))), gain=.8)
def sylve(L, Q, b): # la dorien, flute sur harpe, un pas de promenade
    acc = [(45, 57, 60, 64, 66), (43, 55, 59, 62, 67), (50, 57, 62, 66, 69), (45, 57, 60, 64, 67)]; mel = [[(0, 76, 1.5), (1.5, 78, .5), (2, 79, 1), (3, 76, 1)], [(0, 74, 2), (2, 71, 1), (3, 74, 1)], [(0, 78, 1.5), (1.5, 76, .5), (2, 74, 1), (3, 69, 1)], [(0, 72, 1), (1, 71, .5), (1.5, 72, .5), (2, 69, 2)], [(0, 81, 1.5), (1.5, 79, .5), (2, 78, 1), (3, 76, 1)], [(0, 79, 1), (1, 78, .5), (1.5, 74, .5), (2, 71, 2)], [(0, 74, 1), (1, 76, .5), (1.5, 78, .5), (2, 81, 1), (3, 78, 1)], [(0, 76, 3.5)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:4], o * b, 4 * b, .10); poser(L, basse(F(a[0]), 2 * b, .30), o * b); poser(L, basse(F(a[0]), 1.6 * b, .22), (o + 2) * b)
        for q, n in ((0, 1), (.5, 2), (1, 3), (1.5, 4), (2, 3), (2.5, 2), (3, 4), (3.5, 3)): poser(Q if n % 2 else L, pizz(F(a[n] + 12), .26, 1.1), (o + q) * b)
        for q in (0, 1.5, 2.5): poser(L, udu(110, .22), (o + q) * b)
        if m >= 2: chant(L, Q, mel[m % 8], o, b, flute if m < 10 else flutiau, .30)
        if m % 4 == 3: poser(Q, celesta(F(93), 1.6, .12), (o + 3) * b)
morceau('m_sylve', 92, 16, sylve)
def sylverine(L, Q, b): # berceuse elfique, trois temps deguises
    acc = [(48, 60, 64, 67, 74), (45, 57, 64, 69, 72), (53, 60, 65, 69, 76), (55, 59, 62, 67, 74)]; mel = [[(0, 79, 2), (2, 76, 1), (3, 74, 1)], [(0, 72, 2), (2, 76, 2)], [(0, 81, 1.5), (1.5, 79, .5), (2, 77, 1), (3, 76, 1)], [(0, 74, 3), (3, 76, 1)], [(0, 79, 1), (1, 84, 2), (3, 83, 1)], [(0, 81, 2), (2, 76, 2)], [(0, 77, 1), (1, 76, 1), (2, 74, 1), (3, 72, 1)], [(0, 74, 1), (1, 71, 1), (2, 72, 2)]]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:4], o * b, 4 * b, .15); poser(L, voix(F(a[0]), 4 * b, .16), o * b)
        for q, n in ((0, 0), (.5, 1), (1, 2), (1.5, 3), (2, 4), (2.5, 3), (3, 2), (3.5, 1)): poser(Q if n % 2 else L, kalimba(F(a[n] + 12), 1.5, .16), (o + q) * b)
        if m % 16 >= 4: chant(L, Q, mel[m % 8], o, b, celesta if m >= 12 else flute, .28)
morceau('m_sylverine', 78, 16, sylverine)
def coeur(L, Q, b): # le coeur de l'arbre : goutte a goutte
    acc = [(40, 59, 64, 67, 71), (38, 57, 62, 66, 69), (36, 55, 60, 64, 71), (35, 54, 59, 63, 66)]
    for m in range(16):
        a = acc[m % 4]; o = m * 4; nappe(L, Q, a[1:4], o * b, 4 * b, .13); poser(L, voix(F(a[0]), 4 * b, .22), o * b); poser(L, udu(72, .35), o * b); poser(L, udu(84, .2), (o + 2.5) * b)
        for q, n in ((0, 3), (.75, 4), (1.5, 2), (2.25, 4), (3, 1), (3.5, 3)): poser(Q if (q * 4) % 2 else L, bulle(F(a[n] + 12), .22, .15, 1.0) if m % 2 else kalimba(F(a[n] + 12), 1.4, .20), (o + q) * b)
        if m >= 6: chant(L, Q, [[(0, 83, 2), (2, 79, 2)], [(0, 81, 3), (3, 78, 1)], [(0, 76, 2), (2, 79, 2)], [(0, 78, 4)]][m % 4], o, b, celesta if m < 11 else flute, .22)
morceau('m_racines', 80, 16, coeur)
def atelier(L, Q, b): # la pluie, une boite a musique
    n = len(L); pl = bande(R.normal(size=n), 3200, 1.1) * .035 + bande(R.normal(size=n), 700, .8) * .018; L += pl; Q += np.roll(pl, 5000)
    for t in R.random(110) * (n / SR - .1): poser(L if R.random() < .5 else Q, bulle(700 + 900 * R.random(), .07, .05 * R.random()), t)
    mel = [[(0, 76, 1), (1, 79, 1), (2, 84, 1.5), (3.5, 83, .5)], [(0, 81, 2), (2, 76, 2)], [(0, 77, 1), (1, 81, 1), (2, 79, 1.5), (3.5, 77, .5)], [(0, 76, 3)]]
    for m in range(8):
        a = [(57, 60, 64), (53, 57, 60), (50, 57, 65), (52, 59, 64)][m % 4]; o = m * 4; nappe(L, Q, a, o * b, 4 * b, .09); chant(L, Q, mel[m % 4], o, b, celesta, .34)
        for q, k in ((0, 0), (1, 1), (2, 2), (3, 1)): poser(Q, celesta(F(a[k] + 12), 1.4, .13), (o + q) * b)
morceau('m_atelier', 66, 8, atelier)
def chute(L, Q, b): # le vent, le choeur, la lune
    n = len(L); v = bande(R.normal(size=n), 420, .9) * .11; L += v; Q += np.roll(v, 9000)
    for m in range(6):
        a = [(38, 62, 66, 69, 76), (43, 62, 67, 71, 78), (45, 61, 64, 69, 76)][m % 3]; o = m * 4; nappe(L, Q, a[1:], o * b, 4 * b, .22); poser(L, voix(F(a[0]), 4 * b, .3), o * b); poser(L, tamb(56, 1.1, .6), o * b)
        for q in range(8): poser(Q if q % 2 else L, celesta(F(a[1 + (q * 3) % 4] + 24), 1.2, .15), (o + q * .5) * b)
        chant(L, Q, [[(0, 81, 2), (2, 86, 2)], [(0, 83, 3), (3, 81, 1)], [(0, 85, 4)]][m % 3], o, b, flute, .34)
morceau('m_chute', 96, 6, chute)
