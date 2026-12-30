# Blender sans fenetre : musiques_ogg.py -- <dossier des wav> <jeu/sons> : les musiques en Vorbis, verifiees apres coup (duree, niveau, couture)
import aud, sys, os, glob
de, vers = sys.argv[-2:]
for p in sorted(glob.glob(de + '/m_*.wav')):
    n = os.path.basename(p)[:-4]; o = f'{vers}/{n}.ogg'; s = aud.Sound.file(p); s.write(o, aud.RATE_44100, aud.CHANNELS_STEREO, aud.FORMAT_FLOAT32, aud.CONTAINER_OGG, aud.CODEC_VORBIS, 160000, 4096)
    a, b = s.data(), aud.Sound.file(o).data(); k = min(len(a), len(b)); saut = abs(b[0] - b[-1]).max(); e = ((a[:k] - b[:k]) ** 2).mean() ** .5 / (a ** 2).mean() ** .5
    print('OGG', n, 'ok' if abs(len(a) - len(b)) < 64 and saut < .06 and e < .35 else 'A VOIR', len(b) - len(a), f'saut {saut:.3f} ecart {e:.2f} {os.path.getsize(o) // 1024} Ko', flush=True)
