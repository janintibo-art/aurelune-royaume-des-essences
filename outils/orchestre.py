# Le petit orchestre d'Aurelune : de vrais instruments (VSCO 2 Community Edition, licence CC0) lus dans ORCHESTRE, places sur une scene et dans une salle calculee.
# La salle boucle avec le morceau : la fin resonne dans le debut, sans couture. Les partitions sont dans musiques.py.
import os, re, sys, json, itertools, numpy as np
sys.dont_write_bytecode = True
ORCHESTRE = os.environ.get('ORCHESTRE', 'D:/aurelune_outils/orchestre'); SR = 44100
NOMS = {'c': 0, 'd': 2, 'e': 4, 'f': 5, 'g': 7, 'a': 9, 'b': 11}
def lire(p): # un wav, 16, 24 ou 32 bits, en deux voies
    d = open(p, 'rb').read(); i = 12; f = None
    while i + 8 <= len(d):
        k = d[i:i + 4]; n = int.from_bytes(d[i + 4:i + 8], 'little')
        if k == b'fmt ': f = np.frombuffer(d[i + 8:i + 24], '<u2,<u2,<u4,<u4,<u2,<u2')[0]
        if k == b'data': x = d[i + 8:i + 8 + n]; break
        i += 8 + n + n % 2
    fmt, ch, sr, _, _, b = (int(v) for v in f); x = x[:len(x) // (ch * b // 8) * (ch * b // 8)]
    if b == 24: a = np.frombuffer(x, np.uint8).reshape(-1, 3).astype(np.int32); y = ((a[:, 0] | a[:, 1] << 8 | a[:, 2] << 16) ^ 0x800000) - 0x800000; y = y / 8388608.0
    elif b == 16: y = np.frombuffer(x, '<i2') / 32768.0
    else: y = np.frombuffer(x, '<f4') if fmt != 1 else np.frombuffer(x, '<i4') / 2147483648.0
    y = np.asarray(y, np.float32).reshape(-1, ch); y = y[:, :2] if ch > 1 else np.repeat(y, 2, 1)
    if sr != SR: t = np.arange(int(len(y) * SR / sr)) * sr / SR; y = np.stack([np.interp(t, np.arange(len(y)), y[:, c]) for c in (0, 1)], 1).astype(np.float32)
    return y
def chemin(dos): return dos if ':' in dos else f'{ORCHESTRE}/{dos}'   # les autres bibliotheques ont leur chemin entier (studio.py)
def enveloppe(y, n=441): m = np.abs(y).max(1); k = len(m) // n; return m[:k * n].reshape(k, n).max(1)
# nom : (dossier, tenu, place -1..1, eloignement 0..1, volume, relache en secondes)
I = {
 'violons': ('Strings/Violin Section/susVib', 1, -.45, .45, 1.4, .28), 'violons_sp': ('Strings/Violin Section/Spic', 0, -.45, .40, .9, .2), 'violons_pz': ('Strings/Violin Section/Pizz', 0, -.45, .40, .9, .3), 'violons_tr': ('Strings/Violin Section/Trem', 1, -.45, .5, .8, .25),
 'altos': ('Strings/Viola Section/susvib', 1, .22, .45, .9, .28), 'altos_sp': ('Strings/Viola Section/spic', 0, .22, .4, .85, .2), 'altos_pz': ('Strings/Viola Section/pizz', 0, .22, .4, .9, .3), 'altos_tr': ('Strings/Viola Section/trem', 1, .22, .5, .8, .25),
 'celli': ('Strings/Cello Section/susvib', 1, .42, .42, 1.2, .3), 'celli_sp': ('Strings/Cello Section/spic', 0, .42, .38, .95, .2), 'celli_pz': ('Strings/Cello Section/pizzT', 0, .42, .38, 1.0, .35), 'celli_tr': ('Strings/Cello Section/trem', 1, .42, .5, .85, .25),
 'basses': ('Strings/Solo Contrabass/SusVib', 1, .55, .40, 1.0, .3), 'basses_pz': ('Strings/Solo Contrabass/Pizz', 0, .5, .32, 1.1, .4), 'basses_sp': ('Strings/Solo Contrabass/Spic', 0, .5, .35, 1.0, .2), 'violon': ('Strings/Solo Violin/Arco Vib', 1, -.18, .30, 1.2, .2),
 'cors': ('Brass/F Horn/sus', 1, -.30, .62, 1.0, .25), 'cors_st': ('Brass/F Horn/stac', 0, -.30, .6, .9, .2), 'trompette': ('Brass/Trumpet/susvib', 1, .28, .58, .72, .18), 'trompette_st': ('Brass/Trumpet/stac', 0, .28, .55, .8, .2), 'trombones': ('Brass/Tenor Trombone/sus', 1, .36, .6, .9, .22), 'trombones_st': ('Brass/Tenor Trombone/stac', 0, .36, .55, .9, .2), 'tuba': ('Brass/Tuba/sus', 1, .48, .55, .9, .22),
 'flute': ('Woodwinds/Flute/susvib', 1, -.12, .42, .85, .14), 'flute_st': ('Woodwinds/Flute/stac', 0, -.12, .4, .8, .15), 'hautbois': ('Woodwinds/Oboe/Vib', 1, .10, .42, .76, .13), 'hautbois_st': ('Woodwinds/Oboe/Stacc', 0, .10, .4, .75, .15), 'clarinette': ('Woodwinds/Clarinet/susLong', 1, -.05, .44, .95, .14), 'clarinette_st': ('Woodwinds/Clarinet/stac', 0, -.05, .42, .85, .15), 'basson': ('Woodwinds/Bassoon/vib', 1, .16, .44, .9, .14), 'basson_st': ('Woodwinds/Bassoon/stac', 0, .16, .42, .9, .15), 'piccolo': ('Woodwinds/Piccolo/Sus', 1, -.15, .45, .6, .12),
 'harpe': ('Strings/Harp', 0, -.62, .40, 1.15, 1.2), 'piano': ('Keys/Upright Nr1', 0, -.10, .30, .95, .5), 'glock': ('Percussion/Glock', 0, -.40, .5, .55, 1.5), 'marimba': ('Percussion/Marimba', 0, .50, .4, .9, .6), 'xylo': ('Percussion/Xylo', 0, .45, .42, .6, .4)}
P = { # percussions : (debut du nom de fichier, place, eloignement, volume)
 'caisse': ('BDrumNewhit', .10, .6, 1.35), 'cc': ('Snare2-HitSN', .15, .5, .75), 'cc_doux': ('Snare2-taps', .15, .5, .5), 'cc_roule': ('Snare2-rollSN', .15, .55, .5), 'tom': ('Snare2-HitNS', .2, .5, .7), 'tamb': ('Tamb1-Hit', -.3, .5, .45), 'secoue': ('Tamb1-Shake', -.3, .5, .35), 'triangle': ('Triangle3-Hit_', -.5, .55, .30), 'triangle_d': ('Triangle3-HitFM', -.5, .55, .26), 'grelots': ('Sleighbells_Hit', -.45, .5, .35), 'enclume': ('Anvil_Hit1', .5, .6, .42), 'frein': ('BrakeDrum1', .45, .5, .4), 'bois': ('Claves1', .35, .5, .3), 'log_h': ('LogDrumHi', .3, .4, .6), 'log_b': ('LogDrumLo', -.3, .4, .7), 'conga': ('Conga-HitN', -.35, .4, .85), 'quinto': ('Quinto-HitN', -.2, .4, .75), 'tumba': ('Tumba-HitN', -.4, .4, 1.0), 'conga_t': ('Conga-Tap1', -.35, .4, .4), 'cloche_v': ('Cowbell1', .3, .5, .25), 'cresc': ('susCymb1-cresc-Median', .25, .6, .45), 'cresc_l': ('susCymb1-cresc-Long', .25, .6, .45), 'cresc_c': ('susCymb1-cresc-Short', .25, .6, .45), 'cymbale': ('cymbal-crash1', .2, .6, .5), 'cymb_s': ('susCymb1-hit_', .25, .6, .32), 'charley': ('susCymb1-hitstick', .3, .5, .20), 'gong': ('gongHit', -.1, .7, .5), 'carillon': ('BellTree_Stroke', -.55, .6, .35), 'guiro': ('Guiro-Hit', .4, .45, .35), 'cliquet': ('Ratchet1-Slow', .4, .5, .25)}
_cache = {}; _res = {}; OCTAVE = {}; JUSTE = {}   # l'octave imposee, quand la mesure se trompe
def hauteur(y, m0): # verifie la note jouee : l'octave ecrite dans le nom n'est pas la meme pour tous les instruments. Rend la note vraie, en fraction de demi-ton
    e = enveloppe(y); a = int(np.argmax(e)) * 441; x = y[a:a + 32768].mean(1); x = x * np.hanning(len(x)); n = 1 << 18; s = np.abs(np.fft.rfft(x, n)); s = s / s.max(); best = (-1, m0)
    for k in (-12, 0, 12, 24):
        for c in np.arange(-.6, .61, .1):
            f = 440 * 2 ** ((m0 + k + c - 69) / 12); q = 0
            for h in range(1, 9):
                i = int(f * h * n / SR); w = max(2, int(i * .002))
                if i + w < len(s): q += s[i - w:i + w + 1].max() ** .5 / h ** .35
            for h in (1, 3, 5): i = min(len(s) - 5, int(f * h / 2 * n / SR)); q -= .55 * s[max(0, i - 3):i + 4].max() ** .5 if h == 1 else .35 * s[max(0, i - 3):i + 4].max() ** .5
            if q > best[0]: best = (q, m0 + k + c)
    return best[1]
def lire_sfz(p): # les banques au format SFZ : [note, nuance, fichier]
    t = re.sub(r'//[^\n]*', '', open(p, encoding='utf-8', errors='replace').read()); L = []; E = {}; base = ''
    def note(x): g = re.match(r'^([a-gA-G])([#b]?)(-?\d+)$', x); return 12 * (int(g.group(3)) + 1) + NOMS[g.group(1).lower()] + (g.group(2) == '#') - (g.group(2) == 'b') if g else int(float(x))
    for tete, corps in re.findall(r'<(\w+)>([^<]*)', t):
        o = {k: v.strip() for k, v in re.findall(r'(\w+)=(.*?)(?=\s+\w+=|\s*\n|\s*$)', corps)}; base = o.get('default_path', base)
        rang = {'control': 0, 'global': 1, 'master': 2, 'group': 3, 'region': 4}.get(tete, 9); E = {k: v for k, v in E.items() if k < rang}; E[rang] = o; r = {}
        if tete != 'region': continue
        for k in sorted(E): r.update(E[k])
        if 'sample' not in r or r.get('trigger', 'attack') != 'attack': continue
        m = r.get('pitch_keycenter') or r.get('key') or r.get('lokey'); f = os.path.dirname(p) + '/' + (base + r['sample']).replace(chr(92), '/')
        if m and os.path.exists(f): L.append([note(m), int(r.get('hivel', 127)), f])
    vus = set(); return [x for x in L if not (x[2] in vus or vus.add(x[2]))]
def charger(nom): # toutes les notes d'un instrument : [(note vraie, nuance, prise, son, montee)]
    if nom in _cache: return _cache[nom]
    dos, tenu, *_ = I[nom]; L = []
    if dos.endswith('.sfz'): L = lire_sfz(chemin(dos))
    for f in sorted(os.listdir(chemin(dos))) if not L else []:
        g = re.search(r'(?:^|_)([A-Ga-g])([#b]?)(-?\d)(?=[_.])', f)
        if not g or not f.endswith('.wav'): continue
        v = re.search(r'_vl?(\d)', f); v = int(v.group(1)) if v else {'pp': 1, 'mf': 2, 'medium': 2, 'f': 3, 'ff': 4}.get((re.search(r'_(pp|mf|ff|f|medium)[_.]', f) or [0, 'mf'])[1], 1)
        L.append([12 * (int(g.group(3)) + 1) + NOMS[g.group(1).lower()] + (g.group(2) == '#') - (g.group(2) == 'b'), v, f'{chemin(dos)}/{f}'])
    memo = f'{ORCHESTRE}/.hauteurs_{nom}.json'
    if nom in JUSTE: H = {os.path.basename(p): JUSTE[nom](p) for _, _, p in L}
    elif os.path.exists(memo): H = json.load(open(memo))
    else:
        V = [hauteur(lire(p), m) for m, _, p in L]; dec = np.round(np.array(V) - np.array([m for m, _, _ in L])); o = OCTAVE.get(nom, 12 * int(np.round(np.median(dec) / 12))); H = {}
        for (m, _, p), v in zip(L, V): d = v - m - o; H[os.path.basename(p)] = float(m + o + (d if abs(d) < .65 else 0)) # l'octave se decide a la majorite
        json.dump(H, open(memo, 'w'))
    memo = f'{ORCHESTRE}/.niveaux_{nom}.json'
    if os.path.exists(memo): N = json.load(open(memo))
    else: # aucune note ne doit sauter aux oreilles : force ressentie de chaque prise, ramenee vers celle du pupitre
        N = {}
        for _, v, p in L: y, _a = son([0, v, p, None], tenu); y = y[:int(.9 * SR)].mean(1); f = np.fft.rfftfreq(len(y), 1 / SR); s = np.abs(np.fft.rfft(y)) ** 2 * (f / 700) ** 2 / (1 + (f / 700) ** 2); N[os.path.basename(p)] = 10 * np.log10(s.sum() / len(y) ** 2 + 1e-12)
        x = np.array([H[k] for k in N]); z = np.array(list(N.values())); pente = np.polyfit(x, z, 1) if len(x) > 6 else [0, np.median(z)]; vise = np.polyval([pente[0] * .5, 0], x - x.mean()) + np.median(z); N = {k: float(np.clip(a - b, -6, 6)) for k, a, b in zip(N, vise, z)}; json.dump(N, open(memo, 'w'))
    S = [[H[os.path.basename(p)], v, p, None, 10 ** (N[os.path.basename(p)] / 20)] for _, v, p in L]; nv = sorted({s[1] for s in S}); S = [[a, nv.index(v), p, x, g] for a, v, p, x, g in S]; _cache[nom] = (S, len(nv)); return _cache[nom]
def son(s, tenu): # le silence du debut enleve, volume egalise
    if s[3] is None:
        y = lire(s[2]); e = enveloppe(y); m = e.max(); a = max(0, int(np.argmax(e > m * .02)) - 1); y = y[a * 441:]; e = e[a:]
        ref = np.sort(e)[int(len(e) * .7)] if tenu else m * .5; at = int(np.argmax(e > .5 * (np.median(e[:200]) if tenu else m))) * 441 / SR; s[3] = (y / max(ref, 1e-4) * .22 * (s[4] if len(s) > 4 else 1), min(at, .12) if tenu else min(at, .02))
    return s[3]
def allonger(y, n): # une note plus longue que la prise : on recolle le milieu, en fondu
    f = int(.35 * SR); a = min(len(y) // 4, int(1.0 * SR)); b = max(a + 2 * f, int(len(y) * .72)); b = min(b, len(y)); mil = y[a:b]; r = y[:b].copy(); k = np.linspace(0, 1, f)[:, None].astype(np.float32)
    while len(r) < n and len(mil) > f: r[-f:] = r[-f:] * np.cos(k * np.pi / 2) + mil[:f] * np.sin(k * np.pi / 2); r = np.concatenate([r, mil[f:]])
    return r
class Scene:
    def __init__(s, nom, bpm, mesure, graine=1): s.nom, s.b, s.mes, s.R, s.o, s.N, s.tour, s.fautes, s.balance, s.effets, s.fort = nom, 60 / bpm, mesure, np.random.default_rng(graine), 0.0, [], {}, [], 0.0, {}, 0
    def note(s, ins, m, t, d, v): s.N.append((ins, m, t, d, min(1.0, max(.05, v))))   # t et d en temps, depuis le debut
    def rendre(s, gain_salle=1.0, t60=2.3, fort=1.0):
        n = max(1, int(round(s.o * s.b * SR / 8192))) * 8192; s.b = n / SR / s.o; sec = np.zeros((n, 2), np.float32); env = np.zeros((n, 2), np.float32)
        bacs = {}; piste = {} if os.environ.get('NIVEAUX') else None
        def poser(y, t, pan, loin, g):
            if piste is not None: b = piste.setdefault(ins, np.zeros(n, np.float32)); i = int(t * SR) % n; c = min(len(y), n - i); b[i:i + c] += y[:c].mean(1) * g
            if ins in s.effets: poser_dans(y, t, g); return
            i = int(t * SR) % n; m = y.mean(1, keepdims=True); y = m + (y - m) * .7; a = (pan + 1) * np.pi / 4; y = y * np.array([np.cos(a), np.sin(a)], np.float32) * 1.414 * g; k = 0
            while k < len(y): c = min(len(y) - k, n - i); sec[i:i + c] += y[k:k + c] * (1 - .55 * loin); env[i:i + c] += y[k:k + c] * (.25 + .75 * loin); k += c; i = 0
        def poser_dans(y, t, g):
            b = bacs.setdefault(ins, np.zeros((n, 2), np.float32)); i = int(t * SR) % n; k = 0
            while k < len(y): c = min(len(y) - k, n - i); b[i:i + c] += y[k:k + c] * g; k += c; i = 0
        for ins, m, t, d, v in s.N:
            u = t % 1; t = t - u + (u * (1 + 2 * s.balance) if u < .5 else 1 - (1 - u) * (1 - 2 * s.balance))   # le balancement : la deuxieme croche en retard
            tt = t * s.b + s.R.normal() * .006; v = min(1, v * (1 + .07 * s.R.normal()))
            if ins in P: poser(s.coup(ins, v), tt, P[ins][1], P[ins][2], P[ins][3] * v ** 1.3); continue
            if ins == 'timbales' or ins == 'timb_r': poser(s.timbale(m, v, ins == 'timb_r', d * s.b), tt, .05, .6, .9 * v ** 1.3); continue
            if ins in SYNTH: f, pan, loin, g = SYNTH[ins]; y = f(440 * 2 ** ((m - 69) / 12), d * s.b, s.R).astype(np.float32); poser(np.stack([y, y], 1), tt, pan, loin, g * v ** 1.3); continue
            _, tenu, pan, loin, g, rel = I[ins]; S, nv = charger(ins); q = min(nv - 1, int(v * nv)); D = min(abs(x[0] - m) + 2.5 * abs(x[1] - q) for x in S); C = [x for x in S if abs(x[0] - m) + 2.5 * abs(x[1] - q) < D + .4]
            if min(abs(x[0] - m) for x in S) > 8: s.fautes.append(f'{ins} trop loin de sa tessiture : {m}')
            z = s.tour.get(ins, 0); s.tour[ins] = z + 1; x = C[z % len(C)]; y, at = son(x, tenu); r = 2 ** ((m - x[0]) / 12); cle = (x[2], round(r, 4))
            if cle not in _res:
                if len(_res) > 900: _res.clear()
                if abs(r - 1) > .0015: tp = np.arange(int((len(y) - 1) / r)) * r; ii = tp.astype(int); fr = (tp - ii)[:, None].astype(np.float32); y = y[ii] * (1 - fr) + y[ii + 1] * fr
                _res[cle] = y
            y = _res[cle]; L = int((d * s.b + (.05 if tenu else 0) + at) * SR); R_ = int(rel * SR); need = L + R_
            if tenu and len(y) < need: y = allonger(y, need)
            y = y[:need].copy(); R_ = min(R_, len(y)); fin = np.cos(np.linspace(0, np.pi / 2, R_)) ** 1.6 if tenu or len(y) == need else np.linspace(1, 0, R_); y[-R_:] *= fin[:, None].astype(np.float32); poser(y, tt - at * .8, pan, loin, g * v ** 1.45)
        for q, b in bacs.items():
            _p = P[q] if q in P else SYNTH[q] if q in SYNTH else I[q]; pan, loin = _p[1:3] if q in P or q in SYNTH else _p[2:4]
            for fx in s.effets[q]: b = fx(b, s.b)
            if piste is not None: piste[q] = b.mean(1).astype(np.float32)
            a = (pan + 1) * np.pi / 4; b = b * np.array([np.cos(a), np.sin(a)]) * 1.414; sec += (b * (1 - .55 * loin)).astype(np.float32); env += (b * (.25 + .75 * loin)).astype(np.float32)
        if piste is not None: # la force ressentie de chaque pupitre quand il joue, pour voir qui couvre qui
            f = np.fft.rfftfreq(n, 1 / SR); w = ((f / 700) ** 2 / (1 + (f / 700) ** 2) / (1 + (f / 9000) ** 4)) ** .5; s.niveaux = {}
            for q, b in piste.items(): e = np.fft.irfft(np.fft.rfft(b) * w, n)[:n // 8820 * 8820].reshape(-1, 8820); e = 10 * np.log10((e ** 2).mean(1) + 1e-12); s.niveaux[q] = float(np.percentile(e[e > e.max() - 30], 75))
        # la salle
        k = int(min(t60 * 1.3, n / SR) * SR); t = np.arange(k) / SR; R2 = np.random.default_rng(7); h = R2.normal(size=(k, 2)); F = np.fft.rfftfreq(k, 1 / SR); ir = np.zeros((k, 2))
        for fc, l, tq in ((160, 1.0, 1.15), (500, .9, 1.05), (1400, .9, 1.0), (3600, .8, .68), (8500, .8, .36)): w = np.exp(-.5 * (np.log2(np.maximum(F, 1) / fc) / l) ** 2)[:, None]; ir += np.fft.irfft(np.fft.rfft(h, axis=0) * w, k, axis=0) * np.exp(-6.9 * t / (t60 * tq))[:, None] * (.8 if fc < 300 else 1)
        ir *= np.minimum(1, t / .035)[:, None] ** .7; ir /= np.sqrt((ir ** 2).sum(0)); pre = int(.022 * SR); ir = np.concatenate([np.zeros((pre, 2)), ir])[:min(k, n)]
        for q, (dl, a) in enumerate(((.011, .22), (.017, .19), (.023, .16), (.031, .13), (.041, .10))): ir[int(dl * SR), q % 2] += a
        z = np.zeros((n, 2)); z[:len(ir)] = ir; hum = np.fft.irfft(np.fft.rfft(env, axis=0) * np.fft.rfft(z, axis=0), n, axis=0); y = sec + hum * .62 * gain_salle
        f = np.fft.rfftfreq(n, 1 / SR); Y = np.fft.rfft(y, axis=0); Y *= (1 / np.sqrt(1 + (32 / np.maximum(f, .1)) ** 4) * (1 + .55 / (1 + (4500 / np.maximum(f, 1)) ** 2)))[:, None]; y = np.fft.irfft(Y, n, axis=0)
        w = np.fft.irfft(Y * ((f / 700) ** 2 / (1 + (f / 700) ** 2))[:, None] ** .5, n, axis=0); w = np.sqrt((w[:n // 2048 * 2048] ** 2).reshape(-1, 2048, 2).mean((1, 2))); s.brut = 20 * np.log10(w.max() + 1e-9)   # force ressentie de la note la plus forte, pour regler les pupitres entre eux
        # un ingenieur du son prudent : les crescendos restent, les cretes sont rabotees
        c = 2048; m = np.sqrt(np.add.reduceat((y ** 2).mean(1), np.arange(0, n, c)) / c); m = np.array([np.roll(m, q) for q in range(-6, 7)]).mean(0); moy = np.sqrt((m ** 2).mean()); g = (np.maximum(m, moy * .25) / moy) ** -.35; y *= np.interp(np.arange(n), np.arange(len(g)) * c + c / 2, g, period=n)[:, None]
        y *= .115 * (s.fort or fort) / np.sqrt((y ** 2).mean()); y = np.where(np.abs(y) > .55, np.sign(y) * (.55 + .4 * np.tanh((np.abs(y) - .55) / .4)), y); return y.astype(np.float32)
    def coup(s, ins, v):
        if ins not in _cache:
            dos, _, deb = P[ins][0].rpartition('/'); dos = chemin(dos or 'Percussion'); L = [f for f in sorted(os.listdir(dos)) if f.startswith(deb)]; N = {'pp': 0, 'p': 1, 'mp': 2, 'mf': 3, 'f': 4, 'ff': 5, 'fff': 6}; K = {}
            for f in L: g = re.search(r'_vl?(\d)', f) or re.search(r'_(pp|p|mp|mf|fff|ff|f)\d?[_.]', f); K.setdefault((int(g.group(1)) if g.group(1).isdigit() else N[g.group(1)]) if g else 0, []).append(f'{dos}/{f}')
            _cache[ins] = [K[k] for k in sorted(K)]
        K = _cache[ins]; C = K[min(len(K) - 1, int(v * len(K)))]; z = s.tour.get(ins, 0); s.tour[ins] = z + 1; p = C[z % len(C)]
        if p not in _res: y = lire(p); e = enveloppe(y); a = 0 if 'cresc' in ins else max(0, int(np.argmax(e > e.max() * .04)) - 1) * 441; y = y[a:a + 7 * SR]; _res[p] = (y / np.abs(y).max() * .8).astype(np.float32)
        return _res[p]
    def timbale(s, m, v, roule, d):
        cle = 'timbales_r' if roule else 'timbales'
        if cle not in _cache:
            dos = f'{ORCHESTRE}/Percussion/Timpani' + ('/Rolls' if roule else ''); L = []
            for f in sorted(os.listdir(dos)):
                if f.endswith('.wav'):
                    y = lire(f'{dos}/{f}'); e = enveloppe(y); a = int(np.argmax(e)) * 441 + 4000; x = y[a:a + 44100].mean(1); sp = np.abs(np.fft.rfft(x * np.hanning(len(x)), 1 << 18)); i0, i1 = int(60 * (1 << 18) / SR), int(260 * (1 << 18) / SR); fr = (i0 + int(np.argmax(sp[i0:i1]))) * SR / (1 << 18); g = re.search(r'_v(\d)', f)
                    a = max(0, int(np.argmax(e > e.max() * .04)) - 1) * 441; L.append((69 + 12 * np.log2(fr / 440), int(g.group(1)) if g else 1, y[a:] / np.abs(y).max() * .8))
            _cache[cle] = L
        L = _cache[cle]; vs = sorted({x[1] for x in L}); q = vs[min(len(vs) - 1, int(v * len(vs)))]; C = [x for x in L if x[1] == q]; x = min(C, key=lambda x: abs(x[0] - m) + s.R.random() * .3); r = 2 ** ((m - x[0]) / 12); y = x[2]; tp = np.arange(int((len(y) - 1) / r)) * r; ii = tp.astype(int); fr = (tp - ii)[:, None]; y = y[ii] * (1 - fr) + y[ii + 1] * fr
        if roule: n = int(d * SR); y = y[:n + SR // 2]; k = min(len(y), SR // 2); y[-k:] *= np.linspace(1, 0, k)[:, None]; y *= np.linspace(.45, 1, len(y))[:, None]
        return y.astype(np.float32)
# les sons que l'orchestre n'a pas : un choeur, un celesta, une kalimba de lune
def _t(d): return np.arange(int(d * SR)) / SR
def choeur(f, d, R, vo=((700, 90, 1), (1150, 110, .5), (2700, 170, .16), (3500, 250, .08))): # six voix, bouche ouverte
    d += .5; t = _t(d); s = np.zeros(len(t)); H = np.arange(1, int(min(30, 6500 / f)) + 1); A = np.array([sum(a / (1 + ((k * f - c) / l) ** 2) for c, l, a in vo) + .05 / k for k in H]) / H ** .35
    for _ in range(6):
        w = np.cumsum(R.normal(size=len(t) // 2205 + 2)); w = np.interp(t, np.arange(len(w)) * .05, w - w.mean()); ph = 2 * np.pi * np.cumsum(f * (1 + R.normal() * .0045 + .0045 * np.sin(2 * np.pi * (4.7 + R.random()) * t + R.random() * 6) * np.minimum(1, t * 1.5) + .0006 * w)) / SR
        z = np.exp(1j * ph); u = np.ones_like(z); r = R.random(len(H)) * 6.28
        for k, a in zip(H, A): u = u * z; s += a * (u.real * np.cos(r[k - 1]) - u.imag * np.sin(r[k - 1]))
    e = np.minimum(1, t / min(.35, d * .3)) * np.minimum(1, (d - t) / .5); return s * e * .22 / np.sqrt((A ** 2).sum() * 3)
def celesta(f, d, R): t = _t(max(1.8, d)); return .5 * np.minimum(1, t * 900) * (np.sin(2 * np.pi * f * t) * np.exp(-2.6 * t) + .28 * np.sin(2 * np.pi * f * 4.0 * t) * np.exp(-8 * t) + .10 * np.sin(2 * np.pi * f * 6.7 * t) * np.exp(-18 * t))
def kalimba(f, d, R): t = _t(1.8); return .5 * np.minimum(1, t * 500) * (np.sin(2 * np.pi * f * t) * np.exp(-3.4 * t) + .30 * np.sin(4 * np.pi * f * t) * np.exp(-6 * t) + .20 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-18 * t))
def _souffle(fc, l): # une vague de bruit : vent, mer, soufflet
    def g(f, d, R): n = int(d * SR); q = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1); y = np.fft.irfft(np.fft.rfft(R.normal(size=n)) * np.exp(-.5 * (np.log2(q / fc) / l) ** 2), n); return y / y.std() * np.sin(np.pi * np.arange(n) / n) ** 2 * .16
    return g
SYNTH = {'choeur': (choeur, 0, .75, .42), 'celesta': (celesta, -.35, .5, .42), 'kalimba': (kalimba, .3, .4, .55), 'vent': (_souffle(700, .8), -.3, .6, .5), 'mer': (_souffle(480, 1.0), .3, .6, .7)}
# ------------------------------------------------------------------ l'ecriture
Q = {'': (0, 4, 7), 'm': (0, 3, 7), '7': (0, 4, 7, 10), 'maj7': (0, 4, 7, 11), 'm7': (0, 3, 7, 10), 'sus4': (0, 5, 7), 'sus2': (0, 2, 7), '7sus4': (0, 5, 7, 10), 'dim': (0, 3, 6), 'dim7': (0, 3, 6, 9), 'm7b5': (0, 3, 6, 10), 'aug': (0, 4, 8), 'add9': (0, 4, 7, 14), 'madd9': (0, 3, 7, 14), '6': (0, 4, 7, 9), 'm6': (0, 3, 7, 9), '9': (0, 4, 7, 10, 14), 'maj9': (0, 4, 7, 11, 14), 'm9': (0, 3, 7, 10, 14), '5': (0, 7), 'mmaj7': (0, 3, 7, 11), '7b9': (0, 4, 7, 10, 13)}
def _pc(x): return (NOMS[x[0].lower()] + x.count('#') - x[1:].count('b')) % 12
def accords(txt, mes): # « D | Bm7 G/B | » : une case par mesure, partagee entre ses accords ; « % » repete
    L = []; pr = None
    for i, c in enumerate([c for c in txt.split('|') if c.strip()]):
        A = c.split()
        for k, a in enumerate(A):
            if a != '%': h, _, b = a.partition('/'); g = re.match(r'([A-G][#b]?)(.*)', h); r = _pc(g.group(1)); pr = ([(r + x) % 12 for x in Q[g.group(2)]], _pc(b) if b else r, r)
            L.append((i * mes + k * mes / len(A), mes / len(A), pr))
    return L
def melodie(txt): # « a5/1 b/.5 - » : la duree reste jusqu'a la suivante ; sans octave, la note la plus proche ; « - » silence, « ~ » prolonge
    L = []; t = 0; d = 1; m = None; barres = []
    for x in txt.split():
        if x == '|': barres.append(t); continue
        n, _, q = x.partition('/'); d = float(eval(q)) if q else d; stac = n.endswith('.'); n = n.rstrip('.')
        if n == '~': a = L[-1]; L[-1] = (a[0], a[1], a[2] + d, a[3])
        elif n != '-':
            g = re.match(r"([a-g])([#b]*)(\d?)([',]*)$", n); p = _pc(g.group(1) + g.group(2))
            if g.group(3): m = 12 * (int(g.group(3)) + 1) + NOMS[g.group(1)] + g.group(2).count('#') - g.group(2).count('b')
            else: m = m + (p - m + 6) % 12 - 6
            m += 12 * (g.group(4).count("'") - g.group(4).count(',')); L.append((m, t, d, stac))
        t += d
    return L, t, barres
def voicing(pcs, basse, lo, hi, n, av): # n notes dans la tessiture, au plus pres des precedentes
    C = [m for m in range(lo, hi + 1) if m % 12 in pcs]; best = None; vrai = pcs[1] if len(pcs) > 1 else pcs[0]
    for c in itertools.combinations(C, n):
        s = {m % 12 for m in c}; q = 6 * (len(pcs[:4]) - len(s & set(pcs[:4]))) / n + (5 if vrai not in s else 0) + sum(4 for a, b in zip(c, c[1:]) if b - a < 3) + sum(1.5 for a, b in zip(c, c[1:]) if b - a > 9)
        q += sum(abs(a - b) for a, b in zip(c, av)) * .8 if av else abs(sum(c) / n - (lo + hi) / 2) * .8
        if best is None or q < best[0]: best = (q, c)
    return best[1]
GRAVE = {'celli': 36, 'celli_sp': 36, 'celli_pz': 36, 'tuba': 29, 'trombones': 34, 'trombones_st': 34, 'basson': 41, 'basson_st': 34, 'altos': 48, 'harpe': 28, 'piano': 24, 'cors': 33}
class Partie: # ce qu'un pupitre joue pendant une section
    def __init__(s, f): s.f = f
TESS = {'violons': (55, 93), 'violon': (55, 100), 'altos': (48, 84), 'celli': (36, 77), 'basses': (28, 59), 'flute': (60, 97), 'clarinette': (50, 91), 'hautbois': (58, 90), 'basson': (34, 73), 'cors': (36, 77), 'trompette': (53, 85), 'trombones': (34, 70), 'tuba': (28, 62), 'piccolo': (74, 105), 'glock': (77, 108), 'marimba': (41, 96), 'xylo': (65, 108), 'harpe': (28, 101), 'piano': (24, 103), 'celesta': (60, 108), 'choeur': (43, 80), 'violons_pz': (55, 93), 'altos_pz': (48, 86), 'celli_pz': (36, 77), 'violons_sp': (55, 93), 'altos_sp': (48, 86), 'celli_sp': (36, 77), 'clarinette_st': (50, 90), 'basson_st': (34, 73), 'hautbois_st': (58, 90), 'flute_st': (65, 97), 'trompette_st': (53, 86), 'trombones_st': (34, 70), 'cors_st': (33, 77)}
def chant(ins, txt, v=.75, tr=0, lie=1.0, sous=0, retard=0): # une ligne ecrite ; sous=n : une deuxieme voix dessous, dans l'accord
    def f(S, A, n, dyn):
        L, t, bar = melodie(txt); att = n * S.mes
        if abs(t - att) > .01 and att % t > .01: S.fautes.append(f'{ins} : {t} temps pour {att}')
        for i, b in enumerate(bar):
            if abs(b % S.mes) > .01: S.fautes.append(f'{ins} : barre {i + 1} au temps {b}'); break
        h = [x[0] + tr for x in L]; bas, haut = min(h), max(h)
        dec = {}
        for j in ins.split('+'): # une ligne hors de portee d'un instrument passe entiere a l'octave
            g, d_ = TESS.get(j, (0, 200)); d_ += 3; dec[j] = min((0, -12, 12, -24, 24), key=lambda k: (max(0, g - bas - k) + max(0, haut + k - d_), abs(k)))
            if bas + dec[j] < g or haut + dec[j] > d_: S.fautes.append(f'{ins} de {bas} a {haut} ({txt[:22]})')
        for (p0, a0, d0, _), (p1, a1, _, _) in zip(L, L[1:]):
            if abs(p1 - p0) > 12 or (abs(p1 - p0) == 6 and p1 % 12 not in max((x for x in A if x[0] <= a1 + .01), key=lambda x: x[0])[2][0]): S.fautes.append(f'{ins} saut {p0}>{p1} mesure {a1 / S.mes:.1f} ({txt[:22]})')
        for p, a, d, _ in L:
            pcs, b, r = max((x for x in A if x[0] <= a + .01), key=lambda x: x[0])[2]; q = (p + tr) % 12
            if d >= 1 and (d >= 1.5 or a % 2 < .01) and q not in pcs and q != b and (any((q - x) % 12 == 1 for x in pcs) or d >= 3): S.fautes.append(f'{ins} frotte : {p + tr} sur {pcs} mesure {a / S.mes:.2f} ({txt[:22]})')
        for r in range(max(1, int(round(att / t)))):
            for m, a, d, st in L:
                a += r * t; p = m + tr
                if sous: c = max((x for x in A if x[0] <= a + .01), key=lambda x: x[0])[2]; p = next((q for q in range(m + tr - sous, m + tr - sous - 8, -1) if q % 12 in c[0]), m + tr - 12)
                fort = 1 + .10 * (a % S.mes < .01) + .05 * min(2, d)
                for j in dec: S.note(j, p + dec[j], S.o + a + retard, d * (.45 if st else lie), v * dyn(a) * fort)
    return Partie(f)
def nappe(ins, lo, hi, v=.45, n=None, souffle=1.0): # des accords tenus, voix menees au plus pres
    J = ins.split()
    def f(S, A, nm, dyn):
        av = S.tour.get('v' + ins); k = n or len(J)
        for a, d, (pcs, b, r) in A:
            c = voicing(pcs, b, lo, hi, k, av); av = c
            for i, m in enumerate(c): S.note(J[min(i * len(J) // k, len(J) - 1)], m, S.o + a, d * souffle, v * dyn(a))
        S.tour['v' + ins] = av
    return Partie(f)
def arpege(ins, lo, hi, motif, pas=.5, v=.5, d=1.0, acc=(1, .8)): # « 0 1 2 3 . 2 » : degres de l'accord empiles depuis lo
    M = motif.split()
    def f(S, A, n, dyn):
        for a, L, (pcs, b, r) in A:
            C = [m for m in range(lo, hi + 1) if m % 12 in pcs]; dep = int(round((a % S.mes) / pas))
            for i in range(int(round(L / pas))):
                x = M[(i + (dep if len(M) * pas == S.mes else 0)) % len(M)]
                if x != '.': S.note(ins, C[int(x) % len(C)] if int(x) < len(C) else C[int(x) - len(C)] + 12 if C[int(x) - len(C)] + 12 <= hi + 5 else C[-1], S.o + a + i * pas, pas * d, v * dyn(a + i * pas) * acc[i % len(acc)])
    return Partie(f)
def plaque(ins, lo, hi, rythme, pas=.5, v=.5, n=3, d=.6): # des accords frappes : X fort, x normal, o doux
    J = ins.split()
    def f(S, A, nm, dyn):
        av = None
        for a, L, (pcs, b, r) in A:
            c = voicing(pcs, b, lo, hi, n, av); av = c
            for i in range(int(round(L / pas))):
                x = rythme[int(round((a % S.mes) / pas) + i) % len(rythme)]
                if x != '.':
                    for k, m in enumerate(c): S.note(J[k * len(J) // n], m, S.o + a + i * pas, d, v * dyn(a) * {'X': 1.25, 'x': 1, 'o': .65}[x])
    return Partie(f)
def basse(ins, motif, pas=1.0, v=.6, lo=28, d=.95): # « 0 . 5 . » : r fondamentale ou basse de l'accord, 5 quinte, 8 octave, 3 tierce
    M = motif.split()
    def f(S, A, n, dyn):
        for a, L, (pcs, b, r) in A:
            g = lo + (b - lo) % 12; dep = int(round((a % S.mes) / pas)); k = int(round(L / pas)); i = 0
            while i < k:
                x = M[(dep + i) % len(M)] if i else (M[dep % len(M)] if M[dep % len(M)] != '.' or dep else '0'); j = i + 1
                while j < k and M[(dep + j) % len(M)] == '.': j += 1
                if x not in '.-': m = g + {'0': 0, '5': (pcs[2] if len(pcs) > 2 else pcs[-1]) - b, '8': 12, '3': pcs[1] - b}[x] % (12 if x != '8' else 13); [S.note(q, m if m >= GRAVE.get(q, 0) else m + 12, S.o + a + i * pas, (j - i) * pas * d, v * dyn(a + i * pas)) for q in ins.split('+')]
                i = j
    return Partie(f)
def frappe(ins, motif, pas=.5, v=.6, quand=None): # percussions ; quand : les mesures ou elles jouent (liste, ou « f » la derniere)
    M = [c for c in motif if c not in ' |']
    def f(S, A, n, dyn):
        k = int(round(len(M) * pas / S.mes)) or 1
        for m in range(0, n, k):
            if quand is not None and m not in ([n - 1] if quand == 'f' else quand): continue
            for i, c in enumerate(M):
                if c != '.' and m * S.mes + i * pas < n * S.mes: S.note(ins, 60, S.o + m * S.mes + i * pas, 1, v * dyn(m * S.mes + i * pas) * {'X': 1.3, 'x': 1, 'o': .6}[c])
    return Partie(f)
def timbale(motif, pas=1.0, v=.6): # « 0 . . 5 » sur la basse de l'accord ; « r » un roulement jusqu'au prochain signe
    M = motif.split()
    def f(S, A, n, dyn):
        for a, L, (pcs, b, r) in A:
            g = 38 + (b - 38) % 12
            for i in range(int(round(L / pas))):
                x = M[(int(round(a / pas)) + i) % len(M)]
                if x == 'r': S.note('timb_r', g, S.o + a + i * pas, L - i * pas, v * dyn(a))
                elif x != '.': S.note('timbales', g + (0 if x == '0' else -5 if g > 43 else 7), S.o + a + i * pas, 1, v * dyn(a + i * pas))
    return Partie(f)
def effet(ins, t, v=.6, m=60, d=1): return Partie(lambda S, A, n, dyn: S.note(ins, m, S.o + (t if t >= 0 else n * S.mes + t), d, v))   # t negatif : depuis la fin
def section(S, acc, *parts, dyn=(.8, .8)):
    A = accords(acc, S.mes); n = int(round((A[-1][0] + A[-1][1]) / S.mes)); T = n * S.mes; f = lambda t: float(np.interp(t, np.linspace(0, T, len(dyn)), dyn))
    for p in parts: p.f(S, A, n, f)
    S.o += T
def ecrire(p, y): import wave; w = wave.open(p, 'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(y + np.random.default_rng(3).random(y.shape) / 32768 - .5 / 32768, -1, 1) * 32767).astype('<i2').tobytes()); w.close()
