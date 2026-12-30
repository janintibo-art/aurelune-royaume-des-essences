# Le studio d'Aurelune : les instruments qui ne sont pas dans l'orchestre. Guitares, accordeon, cornemuse, flutes a bec, orgue, saxophone, percussions du monde, batterie, machines.
# Deux bibliotheques libres (CC0) : VCSL (Versilian Community Sample Library) et FreePats, rangees dans BIB. Seule la musique finie va dans le jeu.
import sys, os; sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import orchestre as O
from orchestre import *
from orchestre import _t, _pc
BIB = os.environ.get('BIBLIOTHEQUE', 'D:/aurelune_outils/bibliotheque'); V = BIB + '/vcsl/'; F = BIB + '/freepats/'
AE = V + 'Aerophones/Edge-blown Aerophones/'; AF = V + 'Aerophones/Free Aerophones/'; AR = V + 'Aerophones/Reed Aerophones/'; CZ = V + 'Chordophones/Zithers/'; IP = V + 'Idiophones/Plucked Idiophones/'; IS = V + 'Idiophones/Struck Idiophones/'; ME = V + 'Membranophones/Struck Membranophones/'
def sfz(d, mot=''): # la banque depliee dans F/d : son fichier .sfz
    L = [os.path.join(r, f).replace('\\', '/') for r, _, fs in os.walk(F + d) for f in fs if f.endswith('.sfz') and mot in f]; return sorted(L, key=lambda p: (len(p), p))[0] if L else F + d + '/absent.sfz'
# nom : (dossier, tenu, place, eloignement, volume, relache)
I.update({
 'guitare': (sfz('guitare'), 0, -.25, .16, 0.8, .35), 'guitare2': (sfz('guitare'), 0, .35, .2, 1.25, .35), 'electrique': (sfz('electrique'), 0, .3, .2, .9, .25), 'saturee': (sfz('electrique'), 0, -.45, .15, 1, .12), 'saturee2': (sfz('electrique'), 0, .45, .15, 1, .12), 'solo': (sfz('electrique'), 0, .05, .25, 1, .15),
 'basse_e': (sfz('basse_doigts'), 0, .05, .08, 1.1, .12), 'basse_m': (sfz('basse_mediator'), 0, .05, .08, 1.1, .1), 'ukulele': (sfz('ukulele'), 0, .2, .18, 0.75, .3), 'accordeon': (sfz('accordeon'), 1, .12, .25, 1.0, .09), 'cornemuse': (sfz('cornemuse'), 1, .1, .35, .7, .05), 'hang': (sfz('hang'), 0, .1, .35, 1.1, 1.5), 'orgue_e': (sfz('orgue_e'), 1, -.3, .3, .6, .06), 'guimbarde': (sfz('guimbarde'), 1, -.4, .3, .6, .1),
 'bec_alto': (AE + 'Baroque Alto Recorder/SusVib', 1, -.1, .35, .8, .1), 'bec': (AE + 'Baroque Soprano Recorder/Sustain', 1, -.1, .35, .65, 0.8), 'bec_basse': (AE + 'Baroque Bass Recorder/SusVib', 1, .3, .35, .9, .12), 'bec_tenor': (AE + 'Baroque Tenor Recorder/SusVib', 1, .15, .35, .85, .11), 'ocarina': (AE + 'Ocarina, Typical/Sustains/SusVib', 1, 0, .4, .8, .12),
 'orgue': (AE + 'Pipe Organ/Loud', 1, 0, .5, .9, .25), 'orgue_d': (AE + 'Pipe Organ/Quiet', 1, 0, .5, .8, .25), 'pedalier': (AE + 'Pipe Organ/Loud Pedal', 1, 0, .5, 1.0, .25),
 'harmonica': (AF + 'Harmonica-Hohner-Super64/Sustains/Vib', 1, .1, .3, .85, .12), 'sax': (AR + 'Tenor Saxophone/Vibrato', 1, .15, .3, .95, .1), 'sax_st': (AR + 'Tenor Saxophone/Staccato', 0, .15, .3, .9, .1),
 'cithare': (CZ + 'Dan Tranh/Normal', 0, -.2, .22, 1.0, 1.6), 'cithare_v': (CZ + 'Dan Tranh/Vibrato', 0, -.2, .22, 1.0, 1.5), 'cithare_t': (CZ + 'Dan Tranh/Tremolo', 1, -.2, .3, .8, .4), 'dulcimer': (V + 'Chordophones/Composite Chordophones/Strumstick/Finger', 0, .3, .2, .9, 1.3), 'clavecin': (CZ + 'Harpsichord, French/Sustains', 0, -.15, .3, .85, 1.1), 'psalterion': (CZ + 'Psaltery, Bowed and Plucked/Pluck', 0, .3, .35, .8, 1.2),
 'electropiano': (V + 'Electrophones/TX81Z/FM Piano', 0, -.1, .22, .95, .3), 'verres': (V + 'Idiophones/Friction Idiophones/Wine Glasses/Sustains/Slow', 1, .2, .6, .5, .8), 'mbira': (IP + 'Kalimba, Tanzania', 0, -.2, .25, .95, 1.6), 'balafon': (IS + 'Balafon/Traditional Mallet', 0, .3, .3, .85, 1.3), 'vibra': (IS + 'Vibraphone/Soft Mallets', 0, .3, .3, .85, .7), 'cloches': (IS + 'Tubular Bells 1', 0, -.3, .6, .7, 2.5)})
TESS.update({'guitare': (40, 84), 'guitare2': (40, 84), 'electrique': (40, 86), 'saturee': (35, 72), 'saturee2': (35, 72), 'solo': (45, 91), 'basse_e': (26, 60), 'basse_m': (26, 60), 'ukulele': (59, 86), 'accordeon': (53, 86), 'cornemuse': (55, 81), 'hang': (48, 77), 'orgue_e': (36, 91), 'bec_alto': (65, 91), 'bec': (72, 98), 'bec_basse': (50, 78), 'bec_tenor': (57, 85), 'ocarina': (69, 89), 'orgue': (36, 91), 'orgue_d': (36, 91), 'pedalier': (24, 53), 'harmonica': (48, 91), 'sax': (44, 82), 'sax_st': (44, 86), 'cithare': (45, 86), 'cithare_v': (45, 86), 'dulcimer': (50, 86), 'clavecin': (31, 88), 'psalterion': (67, 92), 'electropiano': (28, 96), 'mbira': (47, 91), 'balafon': (48, 86), 'vibra': (53, 89), 'cloches': (58, 78)})
P.update({k: ((IS if a[0] == 'i' else ME) + a[1:], *b) for k, (a, *b) in {
 'charley_f': ('iHi-Hat Cymbal/HiHat_HitC', .3, .15, 0.55), 'charley_o': ('iHi-Hat Cymbal/HiHat_HitO_', .3, .15, .34), 'claire': ('mSnare Drum, Modern 3/Snare4_HitSN', .05, .2, .75), 'claire_v': ('mSnare Drum, Modern 1/Snare2_HitSN', .05, .2, .8), 'bord': ('mSnare Drum, Modern 3/Snare4_Xstick', .1, .2, 0.8), 'tom_a': ('mTom 1/Stick/TomH_HitS', -.3, .25, .9), 'tom_g': ('mTom 2/Stick/TomL_HitS', .4, .25, 1.0),
 'cajon': ('iCajon/Cajon_hit1', 0, .12, 1.0), 'cajon_c': ('iCajon/Cajon_hit2', .08, .12, .7), 'cajon_d': ('iCajon/Cajon_hit3', .08, .12, .5), 'mains': ('iClaps/Clap_', -.2, .35, .6), 'main': ('iClaps/SoloClap', .3, .25, .5), 'darb': ('mDarbuka/Darbuka_1', -.1, .2, 1.0), 'darb_t': ('mDarbuka/Darbuka_3', .05, .2, .7), 'darb_c': ('mDarbuka/Darbuka_5', .05, .2, 0.9),
 'bodhran': ('mFrame Drum/HDrumL_Hit_', -.1, .25, 1.0), 'bodhran_e': ('mFrame Drum/HDrumL_HitMuted', -.1, .25, .7), 'cadre': ('mFrame Drum/HDrumS_Hit_', .25, .3, .7), 'bongo': ('mBongos/BongoH_Hit1', -.35, .2, .6), 'bongo_g': ('mBongos/BongoL_Hit1', -.25, .2, .7), 'secoueur': ('iShaker, Small/Mid_ShakerHighFaster_Down', .4, .2, 1.3), 'secoueur_r': ('iShaker, Small/Mid_ShakerHighFaster_Up', .4, .2, 1.0), 'tambourin': ('iTambourine 1/Tamb1_Hit', -.35, .25, 0.6), 'crotale': ('iFinger Cymbals/Fing_Cymb', .4, .5, 0.5), 'ride': ('iSuspended Cymbal 1/susCymb1_hit_stick', .35, .3, 0.45), 'crash': ('iSuspended Cymbal 1/susCymb1_hit_f', -.35, .4, .42), 'ouada': ('mBass Drum 2/bassdrum_hit', 0, .5, 1.3), 'agogo': ('iAgogo Bells/Agogo_High', .4, .3, .3), 'agogo_g': ('iAgogo Bells/Agogo_Low', .4, .3, .3), 'claquoir': ('iSlapstick/slapstick_rr', .2, .4, .5), 'vibraslap': ('iVibraslap/Legacy/vibraslap', .4, .4, .4), 'woodblock': ('iWoodblock/wood_click_', .3, .3, .5), 'corde': ('mSnare Drum, Rope Tension/Low/RopeSnare_low_sn', .1, .35, .7), 'maracas': ('iCabasa/Cabasa1_Rub', .4, .25, 1.0)}.items()})
# ---- les machines : ce qui se calcule mieux que ca ne s'enregistre
def _env(t, a, r): return np.minimum(1, t / a) * np.minimum(1, np.maximum(0, t[-1] - t) / r)
def _bande(y, bas, haut): n = len(y); q = np.fft.rfftfreq(n, 1 / SR); return np.fft.irfft(np.fft.rfft(y) / (1 + (q / haut) ** 4) ** .5 * (q ** 2 / (q ** 2 + bas ** 2 + 1e-9)), n)
def _harm(f, t, amp, ph=None): return sum(a * np.sin(2 * np.pi * f * k * t + (0 if ph is None else ph[k % len(ph)])) for k, a in ((k, amp(k)) for k in range(1, int(min(60, 15000 / f)) + 1)) if abs(a) > 1e-4)
def grosse(f, d, R): t = _t(.42); ph = 2 * np.pi * np.cumsum(48 + 130 * np.exp(-t * 38)) / SR; return .95 * np.sin(ph) * np.exp(-t * 9) + .22 * R.normal(size=len(t)) * np.exp(-t * 320)
def grosse8(f, d, R): t = _t(1.0); return .9 * np.sin(2 * np.pi * np.cumsum(44 + 90 * np.exp(-t * 26)) / SR) * np.exp(-t * 4.2)
def taiko(f, d, R): t = _t(1.5); x = np.sin(2 * np.pi * np.cumsum(62 + 34 * np.exp(-t * 14)) / SR) * np.exp(-t * 3.6) + .45 * np.sin(2 * np.pi * 101 * t) * np.exp(-t * 6) + .22 * np.sin(2 * np.pi * 163 * t) * np.exp(-t * 10); return .8 * np.minimum(1, t * 700) * x + .30 * _bande(R.normal(size=len(t)) * np.exp(-t * 60), 200, 2600)
def charley_m(f, d, R): t = _t(.09); return .5 * _bande(R.normal(size=len(t)), 7000, 15000) * np.exp(-t * 60)
def charley_l(f, d, R): t = _t(.35); return .45 * _bande(R.normal(size=len(t)), 6500, 15000) * np.exp(-t * 13)
def claque_m(f, d, R): t = _t(.3); e = sum(np.where(t >= a, np.exp(-(t - a) * 110), 0) for a in (0, .011, .023)) * .6 + np.where(t > .03, np.exp(-(t - .03) * 22), 0); return .6 * _bande(R.normal(size=len(t)), 900, 5200) * e
def claire_m(f, d, R): t = _t(.32); return .45 * np.sin(2 * np.pi * np.cumsum(185 + 90 * np.exp(-t * 50)) / SR) * np.exp(-t * 20) + .5 * _bande(R.normal(size=len(t)), 1200, 9000) * np.exp(-t * 17)
def pouls(r): # l'onde carree des vieilles consoles, un vibrato qui arrive tard
    def g(f, d, R): t = _t(d); v = f * (1 + .006 * np.sin(2 * np.pi * 6 * t) * np.clip((t - .25) * 5, 0, 1)); x = np.cumsum(v) / SR; y = sum(2 / (np.pi * k) * np.sin(np.pi * k * r) * np.cos(2 * np.pi * k * x) for k in range(1, int(min(40, 13000 / f)) + 1)); return .55 * y * _env(t, .003, .02) * (.55 + .45 * np.exp(-t * 7))
    return g
def tri(f, d, R): t = _t(d); return .75 * sum((-1) ** ((k - 1) // 2) / k ** 2 * np.sin(2 * np.pi * f * k * t) for k in range(1, 16, 2)) * _env(t, .003, .015)
def bruit_c(f, d, R): t = _t(.12); y = np.repeat(np.sign(R.normal(size=len(t) // 5 + 1)), 5)[:len(t)]; return .35 * y * np.exp(-t * 32)
def bruit_h(f, d, R): t = _t(.04); return .28 * np.sign(R.normal(size=len(t))) * np.exp(-t * 90)
def nuage(f, d, R): # une nappe large et sombre : sept scies desaccordees
    d += .9; t = _t(d); y = 0
    for c in (-11, -7, -3, 0, 4, 8, 12): p = R.random() * 6.28; y = y + sum(np.sin(2 * np.pi * f * 2 ** (c / 1200) * k * t + p * k) / k ** 1.25 / (1 + (k * f / 1500) ** 2) for k in range(1, int(min(16, 6000 / f)) + 1))
    return .10 * y * _env(t, min(.6, d * .3), .9)
def pincee(f, d, R): t = _t(max(.5, min(d + .25, 1.4))); return .5 * _harm(f, t, lambda k: 1 / k / (1 + (k * f / 2600) ** 2)) * np.exp(-t * 5.5) * np.minimum(1, t * 600) + .16 * _harm(f, t, lambda k: 1 / k if k > 3 else 0) * np.exp(-t * 24)
def acide(f, d, R): t = _t(d + .03); k = np.arange(1, int(min(40, 9000 / f)) + 1); y = sum(np.sin(2 * np.pi * f * h * t) / h * (np.exp(-np.maximum(0, h * f - (260 + 1700 * np.exp(-t * 11))) / 260)) for h in k); return .6 * y * _env(t, .004, .03)
def grave_m(f, d, R): t = _t(d + .04); return .75 * (np.sin(2 * np.pi * f * t) + .28 * np.sin(4 * np.pi * f * t) + .08 * np.sin(6 * np.pi * f * t)) * _env(t, .006, .05)
def siffle(f, d, R): t = _t(d + .08); v = f * 2 ** ((-.6 * np.exp(-t * 28) + .22 * np.sin(2 * np.pi * 5.3 * t) * np.clip((t - .18) * 4, 0, 1)) / 12); return (.42 * np.sin(2 * np.pi * np.cumsum(v) / SR) + .035 * _bande(R.normal(size=len(t)), f * .8, f * 1.5)) * _env(t, .035, .08)
def souffle_b(f, d, R): # une flute de bambou : la note monte dans le souffle
    d += .15; t = _t(d); v = f * 2 ** ((-.9 * np.exp(-t * 11) + .35 * np.sin(2 * np.pi * 4.6 * t) * np.clip((t - .45) * 2, 0, 1)) / 12); p = 2 * np.pi * np.cumsum(v) / SR; e = np.minimum(1, t / .09) * np.minimum(1, (d - t) / .2) * (1 + .12 * np.sin(2 * np.pi * 4.6 * t + 1) * np.clip((t - .45) * 2, 0, 1)); b = R.normal(size=len(t)); q = np.maximum(np.fft.rfftfreq(len(t), 1 / SR), 1); b = np.fft.irfft(np.fft.rfft(b) * (np.exp(-.5 * (np.log2(q / (2 * f)) / .5) ** 2) + .3 * np.exp(-.5 * (np.log2(q / 4500) / .6) ** 2)), len(t)); b /= b.std()
    return .40 * e * (np.sin(p) + .34 * np.sin(2 * p) + .16 * np.sin(3 * p) + .05 * np.sin(4 * p) + b * (.05 + .30 * np.exp(-t * 16)))
def casserole(f, d, R): t = _t(1.1); return .5 * np.minimum(1, t * 800) * (np.sin(2 * np.pi * f * t) * np.exp(-3.8 * t) + .55 * np.sin(4 * np.pi * f * t + .4) * np.exp(-5.5 * t) + .28 * np.sin(6 * np.pi * f * t) * np.exp(-9 * t) + .12 * np.sin(2 * np.pi * f * 4.1 * t) * np.exp(-14 * t) + .06 * np.sin(2 * np.pi * f * 6.3 * t) * np.exp(-22 * t))   # le tambour d'acier des iles
def hommes(f, d, R): return choeur(f, d, R, ((430, 90, 1), (820, 110, .55), (2400, 200, .10), (3000, 250, .05)))
def bourdon(f, d, R): t = _t(d + .5); return .25 * _harm(f, t, lambda k: 1 / k ** .8 / (1 + (k * f / 2200) ** 2)) * _env(t, .3, .5) * (1 + .15 * np.sin(2 * np.pi * 2.1 * t))
SYNTH.update({'grosse': (grosse, 0, .08, 1.0), 'grosse8': (grosse8, 0, .05, 0.7), 'taiko': (taiko, 0, .45, 0.7), 'taiko_g': (taiko, -.45, .5, 0.7), 'charley_m': (charley_m, .25, .1, .5), 'charley_l': (charley_l, .25, .1, .45), 'claque_m': (claque_m, -.05, .2, 0.45), 'claire_m': (claire_m, .05, .15, 0.55), 'carre': (pouls(.5), -.15, .05, .42), 'carre2': (pouls(.25), .3, .05, .32), 'carre3': (pouls(.125), .0, .05, .38), 'tri': (tri, 0, .02, .8), 'bruit_c': (bruit_c, .05, .03, .8), 'bruit_h': (bruit_h, .15, .03, .5), 'nuage': (nuage, 0, .5, 0.5), 'pincee': (pincee, .25, .3, .55), 'acide': (acide, 0, .06, 0.6), 'grave_m': (grave_m, 0, .02, 0.5), 'siffle': (siffle, .05, .4, 0.38), 'bambou': (souffle_b, .1, .45, 0.36), 'casserole': (casserole, -.15, .25, 0.45), 'hommes': (hommes, 0, .55, 0.32), 'bourdon': (bourdon, 0, .4, .5)})
TESS.update({'carre': (48, 96), 'carre2': (48, 96), 'carre3': (48, 96), 'tri': (28, 72), 'pincee': (40, 96), 'grave_m': (26, 60), 'acide': (28, 72), 'siffle': (69, 96), 'bambou': (57, 88), 'casserole': (55, 91), 'hommes': (38, 65), 'nuage': (36, 84)})
# ---- les pedales : elles recoivent toute la piste, qui boucle
def _filtre(b, bas, haut): n = len(b); q = np.fft.rfftfreq(n, 1 / SR)[:, None]; return np.fft.irfft(np.fft.rfft(b, axis=0) / (1 + (q / haut) ** 4) ** .5 * (q ** 2 / (q ** 2 + bas ** 2 + 1e-9)), n, axis=0)
def ampli(gain=14, niveau=.30, haut=4200): # une lampe trop poussee, un haut-parleur de douze pouces
    def f(b, s): x = _filtre(b, 90, 7000).mean(1, keepdims=True); r = np.percentile(np.abs(x), 98) + 1e-6; y = np.tanh(x / r * gain * .25 + .12) - np.tanh(.12); y = _filtre(np.repeat(y, 2, 1), 85, haut); y = y + .5 * _filtre(y, 1500, 3200); return y / (np.percentile(np.abs(y), 98) + 1e-6) * niveau
    return f
def echo(temps=.75, retour=.35, dose=.3):
    def f(b, s):
        y = b.copy(); g = dose; z = b
        for k in range(1, 6): z = np.roll(z[:, ::-1], int(temps * s * SR), 0); y = y + _filtre(z, 150, 5000 / k ** .5) * g; g *= retour
        return y
    return f
def tremolo(parbattement=4, fond=.5): return lambda b, s: b * (1 - fond * (.5 + .5 * np.cos(2 * np.pi * round(parbattement * len(b) / SR / s) * np.arange(len(b)) / len(b))))[:, None]
def large(b, s): # deux copies qui derivent, une de chaque cote
    n = len(b); i = np.arange(n); y = b.copy(); m = b.mean(1); tours = max(1, round(.6 * n / SR))
    for c, p in ((0, 0), (1, 2)): j = i - (.012 + .003 * np.sin(2 * np.pi * tours * i / n + p)) * SR; k = np.floor(j).astype(int); r = j - k; y[:, c] += .6 * (m[k % n] * (1 - r) + m[(k + 1) % n] * r)
    return y
def ressort(b, s): return _filtre(b, 120, 5200)
# ---- l'ecriture propre aux cordes grattees, aux riffs
JUSTE['guimbarde'] = lambda p: 36.77 if int(re.search(r'harp(\d+)', p).group(1)) <= 20 else 200.0   # une seule lame : les autres prises changent de tuning
OCTAVE['cloches'] = 12   # une cloche tubulaire s'entend une octave sous ses partiels
ACC = {'guitare': (40, 45, 50, 55, 59, 64), 'ukulele': (67, 60, 64, 69)}
def _doigts(cordes, pcs, basse, bar=0): # une case jouable par corde, la basse d'abord
    L = [next(o + c for c in range(bar, bar + 6) if (o + c) % 12 in pcs) for o in cordes]
    if len(cordes) == 6:
        k = next((i for i in range(3) for c in range(bar, bar + 5) if (cordes[i] + c) % 12 == basse), None)
        if k is not None: L = [None] * k + [next(cordes[k] + c for c in range(bar, bar + 5) if (cordes[k] + c) % 12 == basse)] + L[k + 1:]
    return L
def gratte(ins, motif, pas=.5, v=.5, capo=0, bar=0, sec=0): # D coup vers le bas, d doux, U vers le haut, u doux, x etouffe, . laisse sonner
    M = [c for c in motif if c not in ' |']; cordes = ACC['ukulele' if ins == 'ukulele' else 'guitare']
    def f(S, A, n, dyn):
        for a, L, (pcs, b, r) in A:
            c = _doigts([x + capo for x in cordes], pcs, b, bar); q = [m for m in c if m is not None]; k = int(round(L / pas)); dep = int(round(a / pas))
            for i in range(k):
                x = M[(dep + i) % len(M)]
                if x == '.': continue
                j = i + 1
                while j < k and M[(dep + j) % len(M)] == '.': j += 1
                d = (j - i) * pas if x != 'x' else .06; H = q if x in 'Dx' else q[-4:] if x == 'd' else q[::-1][:4 if x == 'U' else 3]
                for z, m in enumerate(H): S.note(ins, m, S.o + a + i * pas + z * (.014 if x in 'Dd' else .009) / S.b, min(d, sec) if sec else d, v * dyn(a) * {'D': 1.1, 'd': .75, 'U': .85, 'u': .62, 'x': .55}[x] * (.92 + .05 * (z % 3)))
    return Partie(f)
def picke(ins, motif, pas=.5, v=.5, capo=0, bar=0): # « b 3 2 1 B 3 21 . » : b basse, B l'autre basse, 1 a 4 les cordes depuis l'aigu
    M = motif.split(); cordes = ACC['ukulele' if ins == 'ukulele' else 'guitare']
    def f(S, A, n, dyn):
        for a, L, (pcs, b, r) in A:
            c = _doigts([x + capo for x in cordes], pcs, b, bar); q = [m for m in c if m is not None]; k = int(round(L / pas)); dep = int(round(a / pas))
            for i in range(k):
                x = M[(dep + i) % len(M)]
                if x == '.' and i == 0: x = 'b'
                if x == '.': continue
                for y in x: m = q[0] if y == 'b' else q[1] if y == 'B' else q[-int(y)]; S.note(ins, m, S.o + a + i * pas, min(L - i * pas, 2.5), v * dyn(a) * (1.1 if y in 'bB' else .9))
    return Partie(f)
def riff(ins, motif, pas=.5, v=.7, lo=35, forme=(0, 7, 12), d=.92): # demi-tons depuis la basse ; « m » devant : etouffe de la paume
    M = motif.split()
    def f(S, A, n, dyn):
        for a, L, (pcs, b, r) in A:
            g = lo + (b - lo) % 12; k = int(round(L / pas)); dep = int(round(a / pas))
            for i in range(k):
                x = M[(dep + i) % len(M)]
                if x in '.-': continue
                e = x[0] == 'm'; h = int(x[1:] if e else x); j = i + 1
                while j < k and M[(dep + j) % len(M)] == '.': j += 1
                for z in forme if not e else forme[:2]: [S.note(q, g + h + z, S.o + a + i * pas, min(.16 / S.b, pas * .5) if e else (j - i) * pas * d, v * dyn(a) * (.75 if e else 1)) for q in ins.split('+')]
    return Partie(f)
def marche(ins, v=.6, lo=33): # la contrebasse qui se promene : fondamentale, tierce, quinte, puis un pas vers l'accord d'apres
    def f(S, A, n, dyn):
        for i, (a, L, (pcs, b, r)) in enumerate(A):
            g = lo + (b - lo) % 12; s = A[(i + 1) % len(A)][2][1]; k = int(round(L)); C = [g, g + (pcs[1] - b) % 12, g + (pcs[2 if len(pcs) > 2 else -1] - b) % 12, g + 12 if i % 3 else g + (pcs[-1] - b) % 12]; C = [m if m < lo + 16 else m - 12 for m in C][:k]
            if k > 1: w = min((lo + (s - lo) % 12 + z for z in (-12, 0, 12)), key=lambda w: abs(w - C[-2])); C[-1] = w + (1 if (i % 2) else -1)
            for j, m in enumerate(C): S.note(ins, m if m >= 28 else m + 12, S.o + a + j, .9, v * dyn(a) * (1 if j % 2 == 0 else .9))
    return Partie(f)
def tient(ins, m, v=.4, tous=8): return Partie(lambda S, A, n, dyn: [S.note(ins, m, S.o + t, min(tous, n * S.mes - t), v * dyn(t)) for t in np.arange(0, n * S.mes, tous)])   # un bourdon
def broder(ins, txt, v=.75, tr=0, lie=1.0, combien=2): # le jeu des violoneux et des flutistes : une petite note devant les temps forts, une repetee au milieu des longues
    base = chant(ins, txt, v, tr, lie)
    def f(S, A, n, dyn):
        k0 = len(S.N); base.f(S, A, n, dyn); G = sorted({x[1] % 12 for x in S.N[k0:]} | {p for a in A for p in a[2][0]}); W = S.N[k0:]
        for i, (q, m, t, d, w) in enumerate(W):
            if d >= .9 and i % combien == 0: h = next(m + z for z in range(1, 5) if (m + z) % 12 in G); S.N.append((q, h, t - .02, .10 / S.b * 1.0, w * .75)); S.N[k0 + i] = (q, m, t + .07 / S.b, d - .07 / S.b, w)
    return Partie(f)
