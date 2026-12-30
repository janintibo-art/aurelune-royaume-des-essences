# Va chercher les instruments du studio (CC0) : VCSL sur GitHub, FreePats. python bibliotheque.py [compter]   Rien de tout ca n'entre dans le depot.
import json, os, sys, subprocess, urllib.request, urllib.parse, hashlib
from concurrent.futures import ThreadPoolExecutor
BIB = os.environ.get('BIBLIOTHEQUE', 'D:/aurelune_outils/bibliotheque'); GH = 'https://github.com/freepats/'; FP = 'https://freepats.zenvoid.org/'
BANQUES = {'guitare': FP + 'Guitar/SpanishClassicalGuitar/SpanishClassicalGuitar-SFZ-20190618.7z', 'electrique': GH + 'electric-guitar-FSBS-clean/releases/download/2026-08-07/EGuitarFSBS-clean-bridge-small-SFZ+WAV-20260807.7z', 'basse_doigts': GH + 'electric-bass-YR/releases/download/2019-09-30/FingerBassYR-SFZ+WAV-20190930.7z', 'basse_mediator': GH + 'electric-bass-YR/releases/download/2019-09-30/PickedBassYR-SFZ+WAV-20190930.7z', 'ukulele': GH + 'ukulele1/releases/download/2026-08-11/Ukulele-SFZ+WAV-20260811.7z', 'accordeon': GH + 'button-accordion-HN/releases/download/2024-03-29/ButtonAccordionHN-SFZ+WAV-20240329.7z', 'cornemuse': GH + 'bagpipe/releases/download/2026-08-06/Bagpipe-small-SFZ+WAV-20260806.7z', 'hang': GH + 'hang-D-minor/releases/download/2022-03-30/Hang-D-minor-SFZ+WAV-20220330.7z', 'orgue_e': FP + 'Organ/RockOrganEmulation/RockOrganEmulation-SFZ-20190715.tar.xz', 'guimbarde': FP + 'Ethnic/JawHarp/JawHarp-SFZ-20200606.tar.bz2'}
VCSL = '''Baroque Alto Recorder/SusVib|Baroque Bass Recorder/SusVib|Baroque Soprano Recorder/Sustain|Baroque Tenor Recorder/SusVib|Ocarina, Typical/Sustains/SusVib|Pipe Organ/Loud|Pipe Organ/Quiet/|Super64/Sustains/Vib|Didgeridoo/|Psaltery, Bowed and Plucked/Pluck|Tenor Saxophone/Vib|Tenor Saxophone/Stac|Strumstick/|Dan Tranh/Normal|Dan Tranh/Vibrato|Dan Tranh/Tremolo|Harpsichord, French/Sustains|FM Piano|Wine Glasses/Sustains/Slow|Kalimba, Tanz|Agogo Bells/A|Balafon/Trad|Cajon|Claps|Finger Cym|Hi-Hat|Shaker, Small|Cabasa|Slapstick|Suspended Cymbal 1|Tambourine 1|Tubular Bells 1|Vibraphone/Soft|Vibraslap|Woodblock|Bass Drum 2|Bongos|Darbuka|Frame Drum|Snare Drum, Modern 1|Snare Drum, Modern 3|Rope Tension/Low|Tom 1/Stick|Tom 2/Stick|LICENSE'''.split('|')
def lire(u): return urllib.request.urlopen(urllib.request.Request(u, headers={'User-Agent': 'curl/8'}), timeout=120).read()
a = json.loads(lire('https://api.github.com/repos/sgossner/VCSL/git/trees/master?recursive=1')); L = [t for t in a['tree'] if t['type'] == 'blob' and any(v in t['path'] for v in VCSL) and t['path'].endswith(('.wav', 'LICENSE', '.txt', '.md'))]
print(len(L), 'fichiers VCSL,', round(sum(t['size'] for t in L) / 1e6), 'Mo')
if 'compter' in sys.argv: sys.exit()
def un(t): # chaque fichier est controle par l'empreinte que donne GitHub
    p = f"{BIB}/vcsl/{t['path']}"; h = lambda b: hashlib.sha1(b'blob %d\0' % len(b) + b).hexdigest()
    if os.path.exists(p) and h(open(p, 'rb').read()) == t['sha']: return 0
    for _ in range(4):
        try: b = lire(f"https://raw.githubusercontent.com/sgossner/VCSL/{a['sha']}/" + urllib.parse.quote(t['path']))
        except Exception as e: err = e; continue
        if h(b) == t['sha']: os.makedirs(os.path.dirname(p), exist_ok=True); open(p, 'wb').write(b); return 0
    print('MANQUE', t['path']); return 1
def banque(k): # l'archive dans son propre dossier vide, depliee sans rien executer
    d = f'{BIB}/freepats/{k}'; z = f'{BIB}/freepats/archives/{k}.' + BANQUES[k].split('.', 3)[-1].replace('/', '_')[-7:]
    if os.path.isdir(d) and os.listdir(d): return 0
    os.makedirs(d, exist_ok=True); os.makedirs(os.path.dirname(z), exist_ok=True); open(z, 'wb').write(lire(BANQUES[k])); r = subprocess.run(['C:/Program Files/7-Zip/7z.exe', 'x', '-y', '-o' + d, z] if z.endswith('7z') else ['C:/Windows/System32/tar.exe', '-xf', z, '-C', d], capture_output=True, text=True); print(k, 'ok' if r.returncode == 0 else r.stderr[:200]); return r.returncode
with ThreadPoolExecutor(12) as p: m = sum(p.map(un, L)) + sum(p.map(banque, BANQUES))
print('manques', m)
