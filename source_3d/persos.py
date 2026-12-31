# Personnages : blender -b --factory-startup -P persos.py -- <dossier> [noms]. Face vers -Y. Tous partagent le meme squelette et les memes poses.
import os, sys; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode = True
from formes import *
R = math.radians
class Corps:
    """Mesures d'un personnage : tout le reste s'en deduit."""
    def __init__(s, hanche=.62, epaule=1.0, le=.15, lh=.085, rt=.24, bras=.44, gros=1.0, tete=None, menton=1.0):
        s.pose_sol = tete == 'dessinee' and hanche < .5; s.neuf = tete == 'dessinee'; tete = epaule + .06 + rt * (1.20 if hanche > .5 else 1.00) if s.neuf else tete; s.hanche, s.epaule, s.le, s.lh, s.rt, s.bras, s.gros, s.menton = hanche, epaule, le, lh, rt, bras, gros, menton; s.cou = epaule + .06; s.tete = tete or s.cou + rt * (1.05 if s.neuf else .98); d = V((.40, -.02, -.92)).normalized()
        s.j = {'hanches': (0, 0, hanche), 'torse': (0, 0, hanche + (epaule - hanche) * .3), 'poitrine': (0, 0, hanche + (epaule - hanche) * .62), 'tete': (0, .01, s.cou)}
        for c, k in (('G', 1), ('D', -1)):
            e = V((k * le, 0, epaule - .02)); dd = V((d.x * k, d.y, d.z)); s.j['bras_' + c] = tuple(e); s.j['avant_' + c] = tuple(e + dd * bras * .47); s.j['main_' + c] = tuple(e + dd * bras * .94); s.j['cuisse_' + c] = (k * lh, 0, hanche - .01); s.j['tibia_' + c] = (k * lh * 1.06, -.01, hanche * .54); s.j['pied_' + c] = (k * lh * 1.1, .01, hanche * .15)
        s.j['traine1'] = (0, .11, epaule); s.j['traine2'] = (0, .16, epaule - .26)
PARENT = {'hanches': 'racine', 'torse': 'hanches', 'poitrine': 'torse', 'tete': 'poitrine', 'traine1': 'poitrine', 'traine2': 'traine1'}
for c in 'GD': PARENT.update({'bras_' + c: 'poitrine', 'avant_' + c: 'bras_' + c, 'main_' + c: 'avant_' + c, 'cuisse_' + c: 'hanches', 'tibia_' + c: 'cuisse_' + c, 'pied_' + c: 'tibia_' + c})
ORDRE = ['hanches', 'torse', 'poitrine', 'tete', 'traine1', 'traine2'] + [b + '_' + c for c in 'GD' for b in ('bras', 'avant', 'main', 'cuisse', 'tibia', 'pied')]
def squelette(C):
    a = bpy.data.armatures.new('Os'); o = bpy.data.objects.new('Squelette', a); bpy.context.scene.collection.objects.link(o); bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT')
    r = a.edit_bones.new('racine'); r.head = (0, 0, 0); r.tail = (0, 0, .1)
    for b in ORDRE: e = a.edit_bones.new(b); e.head = C.j[b]; e.tail = V(C.j[b]) + V((0, 0, .08)); e.parent = a.edit_bones[PARENT[b]]   # tous droits : les poses se lisent dans les axes du corps
    bpy.ops.object.mode_set(mode='OBJECT'); return o
def lisse(a, b, x): x = max(0, min(1, (x - a) / (b - a))); return x * x * (3 - 2 * x)
def pli(haut, bas, C, r=.05): # deux os qui se partagent la peau autour de l'articulation « bas »
    p = V(C.j[bas]); d = (p - V(C.j[haut])).normalized()
    def f(co): w = lisse(-r, r, (co - p).dot(d)); return {haut: 1 - w, bas: w}
    return f
def tronc(C):
    zs = [C.j[b][2] for b in ('hanches', 'torse', 'poitrine')]; m1, m2 = (zs[0] + zs[1]) / 2 + .02, (zs[1] + zs[2]) / 2 + .02
    def f(co): a = lisse(m1 - .06, m1 + .06, co.z); b = lisse(m2 - .06, m2 + .06, co.z); return {'hanches': 1 - a, 'torse': a * (1 - b), 'poitrine': a * b}
    return f
def jupe(C): # la jupe suit les cuisses
    def f(co): w = lisse(C.hanche + .02, C.hanche - .16, co.z) * .55; g = lisse(-.05, .05, co.x); return {'hanches': 1 - w, 'cuisse_G': w * g, 'cuisse_D': w * (1 - g)}
    return f
def tete(p, C, peau, joues=.0):
    c = V((0, -.01, C.tete)); r = C.rt; vs = bmesh.ops.create_uvsphere(p.bm, u_segments=36, v_segments=24, radius=1)['verts']
    for v in vs:
        q = v.co.copy(); b = max(0, -q.z); f = 1 - .34 * b ** 1.7 * C.menton; q.x *= f; q.y *= (1 - .16 * b ** 2); q.y -= .10 * b * b * (1 if q.y < 0 else .2); q.z *= 1.0 + .05 * b
        if q.y < -.5: q.y = -.5 + (q.y + .5) * .80   # visage un peu plat, comme dessine
        v.co = c + V((q.x * r, q.y * r * .95, q.z * r))
    p.fin(vs, peau, os='tete', m='visage', nuance=0)
    for v in vs: a = lin(peau); v[p.col] = (*a, 1.0 if v.co.y < c.y - .02 else 0.0)
    for f in {f for v in vs for f in v.link_faces}:
        for l in f.loops: l[p.uv].uv = ((l.vert.co.x) / (r * 2.1) + .5, (l.vert.co.z - c.z) / (r * 2.1) + .5)
    p.tube([(0, .01, C.epaule - .02), (0, .005, C.cou + .03)], [.052 * C.gros, .05 * C.gros], peau, os='tete', n=12)
GROS = lambda x, z, x0, z0, a, b: math.exp(-((x - x0) / a) ** 2 - ((z - z0) / b) ** 2)
def tete_dessinee(p, C, peau, machoire=.5, menton=1.0, nez=1.0): # crane rond, pommettes, machoire, menton, nez et levres modeles. machoire : 0 fine, 1 large
    c = V((0, -.01, C.tete)); r = C.rt; nu, nv = 60, 46; vs, L = [], []
    for j in range(nv + 1):
        fi = math.pi * j / nv; ring = []
        for i in range(nu):
            a = 2 * math.pi * i / nu; a = a - .45 * math.sin(a); x, y, z = math.sin(a) * math.sin(fi), -math.cos(a) * math.sin(fi), math.cos(fi)   # a = 0 : devant, mailles plus serrees
            t = max(0, -z); av = lisse(.55, -.45, y)                                         # av : 1 cote visage, 0 cote nuque
            ro = math.hypot(x, y); joue = 1 + av * (.13 + .05 * machoire) * GROS(t, 0, .60, 0, .26, 1); poin = av * lisse(.66, .96, t) * .34 * (1 - machoire * .4); x *= joue - poin; y *= 1 + .06 * av * GROS(t, 0, .62, 0, .25, 1)
            z = z if z > 0 else z * (1 + av * .17 * lisse(.35, 1, t) * menton - .06 * (1 - av)); y -= .34 * av * lisse(.55, 1.0, t) * (1 - .3 * max(0, -y)); y = y if y > -.5 else -.5 + (y + .5) * .82
            if y < -.1: # reliefs doux : petit nez, joues, menton
                f = lisse(-.1, -.5, y); y += f * (.028 * (GROS(x, z, .40, -.24, .24, .16) + GROS(x, z, -.40, -.24, .24, .16)) - .022 * (GROS(x, z, .52, -.60, .22, .18) + GROS(x, z, -.52, -.60, .22, .18)) - nez * .075 * GROS(x, z, 0, -.575, .070, .055) + .022 * GROS(x, z, 0, -.885, .18, .05) - .035 * GROS(x, z, 0, -.99, .15, .08))
            v = p.bm.verts.new(c + V((x * r, y * r * .95, z * r))); ring.append(v); vs.append(v)
            if j in (0, nv): break
        L.append(ring)
    for j in range(nv):
        A, B = L[j], L[j + 1]
        for i in range(nu):
            k = (i + 1) % nu; p.bm.faces.new((A[0], B[i], B[k]) if j == 0 else ((A[i], B[0], A[k]) if j == nv - 1 else (A[i], B[i], B[k], A[k])))
    p.fin(vs, peau, os='tete', m='visage', nuance=0); a = lin(peau); f = lin(mix(a, lin('#e8806a'), .35))
    for v in vs: q = (v.co.z - c.z) / r; d = lisse(-.98, -1.08, q) * lisse(-.95, -.5, (v.co.y - c.y) / r) * .8; v[p.col] = (*mix(a, f, d), 1.0 if v.co.y < c.y - .02 else 0.0)
    for f in {f for v in vs for f in v.link_faces}:
        for l in f.loops: l[p.uv].uv = (l.vert.co.x / (r * 2.4) + .5, (l.vert.co.z - c.z) / (r * 2.4) + .5 + .1 / 2.4)
    p.tube([(0, .01, C.epaule - .02), (0, .012, C.cou), (0, .010, C.tete - r * .55)], [.054 * C.gros, .047 * C.gros, .047 * C.gros], mix(a, f if isinstance(f, tuple) else a, 0), os='tete', n=14)
def oreilles(p, C, peau, l=0, h=0, gr=1.0, dedans='#f0908a', bas=.10):
    r = C.rt
    for k in (-1, 1):
        a = V((k * r * (.93 if bas < .2 else .98), .02, C.tete - r * bas))
        if l == 0: p.boule(a, (.028, .045, .06), peau, os='tete', sub=2 if bas < .2 else 3); bas > .2 and p.boule(a + V((k * .017, -.016, -.002)), (.012, .026, .038), dedans if bas < .2 else '#e08a6c', os='tete', sub=2)
        else:
            b = a + V((k * l, .06, h)); m = a.lerp(b, .45) + V((0, 0, .02))
            p.tube([a - V((k * .05, 0, 0)), m, b], [(.022 * gr, .062 * gr), (.018 * gr, .052 * gr), (.004, .006)], peau, haut=(0, 1, 0), os='tete', n=10); p.tube([a + V((k * .01, -.018, 0)), m + V((0, -.016, 0)), a.lerp(b, .8) + V((0, -.006, 0))], [(.012, .034 * gr), (.012, .030 * gr), (.003, .005)], dedans, haut=(0, 1, 0), os='tete', n=8)
def oreille_feuille(p, C, peau, l, h, larg, dedans, bas=.10, nerv=0): # large feuille ouverte vers l'avant
    r = C.rt
    for k in (-1, 1):
        a = V((k * r * .90, .015, C.tete - r * bas)); q = lambda t, e=0, f=0: a + V((k * l * t, .10 * l * t * 2 * t + e, h * t * t * 1.0 + l * .10 * math.sin(math.pi * t) + f)); g = [(.55, .30), (.95, .36), (1.0, .32), (.74, .24), (.36, .14), (.02, .02)]; T = (-.10, .14, .36, .62, .84, 1.0)
        p.tube([q(t) for t in T], [(larg * u, larg * w) for u, w in g], peau, haut=(0, 1, 0), os='tete', n=14); p.tube([q(t * .90 + .03, -larg * .30, larg * .02) for t in T], [(larg * u * .66, larg * w * .42) for u, w in g], dedans, haut=(0, 1, 0), os='tete', n=12)
        for i in range(nerv): t = .16 + i * .13; p.tube([q(t, -larg * .50, -larg * .52), q(t + .05, -larg * .56, -larg * .10), q(t + .02, -larg * .50, larg * .34)], [.0045] * 3, peau, os='tete', n=6, sub=3)
def fourrure(p, c, r, ep, cou, os, d=(0, 0, 1), n=9): # manchon de laine
    d = V(d).normalized(); x = d.cross(V((0, 1, 0))).normalized(); y = d.cross(x); p.tube([c - d * ep, c - d * ep * .4, c + d * ep * .4, c + d * ep], [r * .82, r, r, r * .82], cou, os=os, n=16)
    for i in range(n): a = 2 * math.pi * i / n; p.boule(c + (x * math.cos(a) + y * math.sin(a)) * r * .80 + d * ep * (.30 if i % 2 else -.30), (r * .36, r * .36, ep * .80), cou, os=os, sub=2)
def cape(p, z1, z2, r1, r2, ang, cou, bas, bord, os, ech=(1.1, .9), n=26, m=9, y0=.0): # drap a deux faces, plis en bas, lisere
    O, I = [], []; vs = []
    P = lambda i, j, e=0: (lambda a, t: V((math.sin(a) * (r1 + (r2 - r1) * t ** 1.2 + .016 * t * math.cos(a * 7) + e) * ech[0], y0 + math.cos(a) * (r1 + (r2 - r1) * t ** 1.2 + .016 * t * math.cos(a * 7) + e) * ech[1], z1 + (z2 - z1) * t)))(-ang + 2 * ang * i / n, j / m)
    for G, e in ((O, 0), (I, -.012)):
        for j in range(m + 1): G.append([p.bm.verts.new(P(i, j, e)) for i in range(n + 1)]); vs += G[-1]
    for j in range(m):
        for i in range(n): p.bm.faces.new((O[j][i], O[j][i + 1], O[j + 1][i + 1], O[j + 1][i])); p.bm.faces.new((I[j][i], I[j + 1][i], I[j + 1][i + 1], I[j][i + 1]))
        for i in (0, n): f = (O[j][i], O[j + 1][i], I[j + 1][i], I[j][i]); p.bm.faces.new(f if i == 0 else f[::-1])
    for i in range(n): p.bm.faces.new((O[m][i], O[m][i + 1], I[m][i + 1], I[m][i])); p.bm.faces.new((O[0][i], I[0][i], I[0][i + 1], O[0][i + 1]))
    p.fin(vs, cou, bas=bas, os=os); p.tube([P(0, j) for j in range(0, m + 1)] + [P(i, m) for i in range(1, n)] + [P(n, j) for j in range(m, -1, -1)], [.011] * (2 * m + n + 1), bord, os=os, n=6, sub=1)
def jambes(p, C, pant, botte, bord, r=1.0, semelle='#4a2f2a', haut_b=.34):
    for c in 'GD':
        k = 1 if c == 'G' else -1; h, g, a = (V(C.j[b + '_' + c]) for b in ('cuisse', 'tibia', 'pied')); f = pli('cuisse_' + c, 'tibia_' + c, C)
        p.tube([h + V((0, 0, .03)), h.lerp(g, .5), g, g.lerp(a, .8)], [.078 * r, .072 * r, .058 * r, .052 * r], pant, os=f, n=14)
        def fb(co, c=c, a=a): w = lisse(a.z + .04, a.z - .01, co.z); return {'tibia_' + c: 1 - w, 'pied_' + c: w}
        t = g.lerp(a, haut_b); p.tube([t, t.lerp(a, .6), a - V((0, 0, .02))], [.076 * r, .064 * r, .062 * r], botte, os=fb, n=14); p.tour(t - V((0, 0, .025)), [(.07 * r, 0), (.088 * r, .015), (.088 * r, .045), (.07 * r, .06)], bord, os='tibia_' + c, n=16)
        z = a.z * .52; p.boule((a.x, -.045, z), (.066 * r, .118 * r, z * 1.02), botte, os='pied_' + c, sub=3); p.boule((a.x, -.045, z * .42), (.072 * r, .126 * r, z * .45), semelle, os='pied_' + c, sub=3)
def bras(p, C, manche, gant, bord, peau, r=1.0, court=False):
    for c in 'GD':
        k = 1 if c == 'G' else -1; e, m, w = (V(C.j[b + '_' + c]) for b in ('bras', 'avant', 'main')); f = pli('bras_' + c, 'avant_' + c, C); d = (w - m).normalized()
        if court: p.tube([e, m, w], [.044 * r, .04 * r, .036 * r], peau, os=f, n=12); p.tube([e + V((-k * .02, 0, .015)), e.lerp(m, .45), e.lerp(m, .8)], [.062 * r, .066 * r, .072 * r], manche, os='bras_' + c, n=14)
        else: p.tube([e + V((-k * .02, 0, .015)), m, m.lerp(w, .8)], [.062 * r, .056 * r, .058 * r], manche, os=f, n=14)
        p.tube([w - d * .075, w - d * .05, w - d * .012], [.05 * r, .062 * r, .054 * r], bord, os='avant_' + c, n=14)
        u = w + d * .05; p.boule(u, (.048 * r, .05 * r, .055 * r), gant, os='main_' + c, sub=3); p.tube([u + V((-k * .01, -.03, .02)), u + V((-k * .018, -.068, -.005))], [.02 * r, .017 * r], gant, os='main_' + c, n=8, sub=2)
        for q in range(3): p.tube([u + V((k * .012, -.022 + q * .026, -.03)), u + V((-k * .012, -.028 + q * .026, -.062)), u + V((-k * .035, -.026 + q * .026, -.045))], [.019 * r] * 3, gant, os='main_' + c, n=8, sub=2)
def meche(p, C, a, b, cou, larg=.07, ep=.035, bas=None, courbe=(0, 0, 0), os='tete', pointe=.005): # une meche : de a vers b, en unites de tete
    r = C.rt; c = V((0, 0, C.tete)); A, B = c + V(a) * r, c + V(b) * r; M = A.lerp(B, .5) + V(courbe) * r; h = (A.lerp(B, .5) - c).normalized()
    p.tube([A, M, B], [(larg * .72, ep), (larg, ep), (pointe, pointe)], cou, haut=tuple(h), os=os, n=9, bas=bas)
def petale(p, C, a, b, cou, larg=.07, ep=.036, bas=None, courbe=(0, 0, 0), os='tete'): # grosse meche ronde qui finit en pointe
    r = C.rt; c = V((0, 0, C.tete)); A, B = c + V(a) * r, c + V(b) * r; K = A.lerp(B, .5) + V(courbe) * r; q = lambda t: A * (1 - t) ** 2 + K * 2 * t * (1 - t) + B * t * t; h = (K - c).normalized()
    p.tube([q(0), q(.30), q(.58), q(.82), B], [(larg * .62, ep * .8), (larg, ep * 1.15), (larg * .92, ep), (larg * .50, ep * .62), (.0025, .0025)], cou, haut=tuple(h), os=os, n=10, bas=bas, sub=3)
def calotte(p, C, cou, bas=None, r=1.09, avant=.42): # le crane sous les meches, ouvert sur le visage
    vs = bmesh.ops.create_icosphere(p.bm, subdivisions=4, radius=1)['verts']; c = V((0, .012, C.tete + C.rt * .03))
    for v in vs:
        q = v.co.copy(); f = lisse(-.05, -.5, q.y) * lisse(avant + .2, avant - .1, q.z); k = r - f * .32; v.co = c + V((q.x * k * C.rt, q.y * k * C.rt, q.z * k * C.rt * (1 if q.z > -.45 else .92)))
    p.fin(vs, cou, bas=bas, os='tete')
def ceinture(p, C, z, r, cou, boucle, ech): p.tour((0, 0, z - .025), [(r - .02, 0), (r, .008), (r, .042), (r - .02, .05)], cou, os='hanches', n=28, ech=ech); p.bloc((0, -r * ech[1] - .004, z), (.062, .022, .055), boucle, os='hanches', biseau=.012)
# --------------------------------------------------------------- les personnages
def crins(p, C, h, h2): # tignasse courte
    calotte(p, C, h, h2, avant=.52)
    for a, b, l, q in (((-.46, -.44, .82), (-.84, -.76, -.14), .070, (-.10, -.18, .12)), ((.46, -.44, .82), (.84, -.76, -.10), .070, (.10, -.18, .12)), ((-.26, -.52, .92), (-.46, -1.02, .02), .076, (-.06, -.26, .14)), ((.28, -.52, .92), (.50, -1.00, .06), .074, (.06, -.26, .14)), ((.02, -.56, .96), (.04, -1.13, -.02), .082, (0, -.30, .16))): petale(p, C, a, b, h, l, .034, h2, q)   # la frange
    for k in (-1, 1): petale(p, C, (k * .70, -.24, .66), (k * .94, -.52, -.62), h, .068, .030, h2, (k * .26, -.04, .06)); petale(p, C, (k * .74, .10, .68), (k * 1.34, .04, -.26), h, .098, .042, h2, (k * .24, 0, .20))
    for i in range(7): t = math.pi * (i + .5) / 7; x, y = math.cos(t), math.sin(t); petale(p, C, (x * .86, y * .86, -.05), (x * 1.18, y * 1.22, -.92 + .10 * (i % 2)), h, .080, .040, h2, (x * .22, y * .22, .10))
    for i in range(6): t = math.pi * (i + .5) / 6; x, y = math.cos(t), math.sin(t); petale(p, C, (x * .76, y * .76, .52), (x * 1.44, y * 1.40, -.20 + .16 * (i % 2)), h, .090, .046, h2, (x * .20, y * .20, .26))
    for a, b, l, q, e in (((-.10, -.10, .96), (-1.22, -.30, .34), .098, (-.22, -.10, .40), .046), ((.10, -.10, .96), (1.20, -.26, .40), .098, (.22, -.10, .40), .046), ((-.08, .20, .96), (-1.26, .46, .46), .100, (-.16, .06, .44), .048), ((.10, .20, .96), (1.24, .50, .42), .100, (.16, .06, .44), .048), ((-.04, .30, .94), (-.52, 1.30, .56), .100, (-.04, .18, .46), .048), ((.10, .30, .94), (.62, 1.26, .50), .100, (.06, .18, .44), .048),
        ((.14, -.46, .92), (-.66, .02, 1.20), .084, (.02, -.10, .24), .044), ((-.10, -.34, .94), (.66, .16, 1.14), .082, (.02, -.06, .28), .044), ((.04, -.20, 1.0), (-.10, .74, 1.12), .086, (.04, 0, .28), .044)): petale(p, C, a, b, h, l, e, h2, q)   # le dessus
def haru(ve='#2f6fd0', v2='#2454ad', o='#ffcb52', pant='#4b5a86', plastron=False, cape=False):
    C = Corps(tete='dessinee'); p = Piece(); T = tronc(C); peau = '#fbcba6'; h, h2 = '#5e3b5c', '#33203f'
    jambes(p, C, pant, '#a85d34', '#f3dcae'); tete_dessinee(p, C, peau, .55, 1.0, 1.0); oreilles(p, C, peau, bas=.40)
    p.tour((0, 0, .58), [(.125, 0), (.135, .05), (.118, .17), (.135, .30), (.142, .37), (.10, .43), (.05, .455)], '#f7f0df', os=T, n=28, ech=(1.08, .80))            # chemise
    for k in (-1, 1): # veste ouverte bleue, bord or
        p.tube([(k * .10, -.085, 1.0), (k * .088, -.122, .88), (k * .092, -.118, .74), (k * .115, -.125, .56)], [(.036, .014), (.052, .015), (.05, .015), (.062, .014)], ve, haut=(0, -1, 0), os=T, n=10); p.tube([(k * .058, -.108, .99), (k * .036, -.137, .88), (k * .042, -.135, .74), (k * .055, -.142, .55)], [.011] * 4, o, os=T, n=8)
    vs = p.tour((0, 0, .50), [(.185, 0), (.178, .02), (.15, .12), (.132, .22), (.146, .36), (.15, .44), (.11, .51), (.06, .53)], ve, bas=v2, os=lambda co: jupe(C)(co) if co.z < C.hanche + .02 else T(co), n=32, ech=(1.06, .84))
    for v in vs: # ouverture devant
        if v.co.y < 0: v.co.y *= .80 + .2 * lisse(.05, .13, abs(v.co.x))
    p.tour((0, 0, .492), [(.18, 0), (.192, .008), (.188, .026), (.175, .03)], o, os=jupe(C), n=32, ech=(1.06, .84)); ceinture(p, C, .69, .15, '#7a4427', '#ffd76a', (1.05, .88))
    p.bloc((.135, -.03, .63), (.07, .10, .10), '#8d5230', os='hanches', biseau=.025); p.bloc((.15, -.03, .665), (.06, .105, .04), '#b06a3d', os='hanches', biseau=.015)          # sacoche du relieur
    bras(p, C, ve, '#fbcba6', o, peau)
    e, e2 = '#ff5b3e', '#d8322f'                                                                                                                                   # echarpe
    p.tour((0, .0, 1.005), [(.09, 0), (.135, .012), (.148, .045), (.125, .085), (.085, .098)], e, bas=e2, os='poitrine', n=28, ech=(1.05, .95), bruit=.01, freq=12)
    f = lambda co: {'traine1': 1 - lisse(.82, .68, co.z), 'traine2': lisse(.82, .68, co.z)}
    p.tube([(.05, .10, 1.05), (.075, .165, .92), (.07, .185, .74), (.10, .20, .52)], [(.04, .02), (.055, .014), (.064, .012), (.075, .010)], e, bas=e2, haut=(0, 1, 0), os=f, n=10); p.tube([(-.01, .10, 1.05), (-.01, .16, .95), (-.03, .17, .80), (-.03, .18, .66)], [(.035, .02), (.045, .014), (.05, .012), (.06, .010)], e2, haut=(0, 1, 0), os=f, n=10)
    p.tube([(.045, .203, .57), (.155, .203, .55)], [.013, .013], '#fff0c8', os='traine2', n=8)
    if plastron: # pierre claire et runes, taillees dans la Sentinelle
        p.tour((0, -.012, .76), [(.10, 0), (.158, .02), (.170, .12), (.160, .20), (.11, .235)], '#d2c3a8', bas='#8d7f86', os='poitrine', n=24, ech=(1.06, .92)); p.boule((0, -.165, .90), (.034, .018, .034), '#5ff2ff', os='poitrine', m='lueur', sub=2)
        for k in (-1, 1): p.boule((k * .185, 0, 1.0), (.085, .085, .060), '#d2c3a8', bas='#8d7f86', os='bras_' + 'DxG'[k + 1], sub=3); p.tube([(k * .19, -.075, .985), (k * .20, -.05, 1.045), (k * .20, .02, 1.062)], [.010] * 3, '#5ff2ff', os='bras_' + 'DxG'[k + 1], m='lueur', n=6, sub=2)
    if cape: # cape courte de caravanier, tissee de bandes, nouee par un anneau
        for z, q, c in ((.80, .225, '#b8402e'), (.84, .212, '#ffcb52'), (.865, .204, '#2f9a8c'), (.905, .188, '#b8402e'), (.95, .165, '#8a2f2a')): p.tour((0, .012, z), [(q - .02, -.006), (q, 0), (q - .012, .045), (q - .035, .05)], c, bas='#7a2a2a', os='poitrine', n=30, ech=(1.08, .92))
        p.tour((0, .012, .80), [(.19, .0), (.215, .01), (.175, .13), (.125, .20)], '#c8523a', bas='#8a2f2a', os='poitrine', n=30, ech=(1.08, .92)); p.boule((0, -.155, .985), (.028, .016, .028), '#b9e34a', os='poitrine', m='lueur', sub=2)
    crins(p, C, h, h2); return C, p
def haru_d(): return haru('#7a4aa8', '#52307a', '#ffcb52', '#5a4a3a', False, True)
def haru_e(): return haru('#dcd8f4', '#9a93d0', '#ffd76a', '#35407f', False, True)
def haru_g(): return haru('#2f6fd0', '#1c3f86', '#ffd04a', '#5a6a94', False, False)
def haru_f(): return haru('#f4efe4', '#c4b8a2', '#e2583f', '#35507f', False, False)
def haru_b(): return haru('#2f8f6b', '#1d6450', '#ffe9a8', '#6b5236')
def haru_c(): return haru('#4a4f7e', '#2d3158', '#8ff0ff', '#3a3f5c', True)
def crins_longs(p, C, h, h2, style='long'):
    calotte(p, C, h, h2, avant=.52)
    for a, b, l, q in (((-.44, -.46, .82), (-.88, -.72, -.10), .070, (-.12, -.18, .12)), ((.50, -.44, .80), (.90, -.70, -.12), .068, (.12, -.18, .12)), ((-.10, -.56, .94), (-.56, -1.00, .10), .082, (.02, -.30, .20)), ((.16, -.56, .94), (.16, -1.12, .10), .072, (.06, -.28, .16)), ((.32, -.52, .90), (.58, -.96, .08), .070, (.08, -.24, .14))): petale(p, C, a, b, h, l, .030, h2, q)
    for k in (-1, 1): petale(p, C, (k * .78, -.22, .62), (k * .84, -.62, -1.75), h, .058, .030, h2, (k * .34, -.10, .10)); style != 'long' or petale(p, C, (k * .74, .16, .60), (k * 1.00, .36, -2.05), h, .100, .048, h2, (k * .46, .06, .20)); petale(p, C, (k * .30, -.10, .98), (k * 1.08, .10, .10), h, .090, .040, h2, (k * .20, 0, .30))
    if style == 'long':
        for i in range(7): x = (i - 3) / 3; petale(p, C, (x * .66, .60, .56), (x * .90, 1.00 - abs(x) * .12, -2.45 + abs(x) * .40 + .14 * (i % 2)), h, .110, .052, h2, (x * .14, .40, .12))
    for a, b, l in (((0, -.10, 1.0), (-.55, .85, .72), .095), ((.05, -.05, 1.0), (.58, .82, .70), .095), ((0, .10, 1.0), (.02, 1.16, .50), .100)): petale(p, C, a, b, h, l, .040, h2, (0, .06, .26))
def elfe(peau, h, h2, robe, robe2, haut, pant, botte, bord, H=.72, E=1.12, rt=.225, le=.135, bras_l=.47, coiffe='long', long=0, tablier=None, epaul=None, cap=None, gros=1.0, oreille=.20, mach=.25, couronne=None, ceint='#8a5a34'):
    C = Corps(hanche=H, epaule=E, le=le, lh=.078, rt=rt, bras=bras_l, gros=gros, tete='dessinee'); p = Piece(); T = tronc(C); z = lambda q: q * H / .72 if q < .72 else H + (q - .72) * (E - H) / .40; w = le / .135
    jambes(p, C, pant, botte, bord, .88 * w, haut_b=.10); tete_dessinee(p, C, peau, mach, 1.0, .8 if mach < .4 else 1.0); oreilles(p, C, peau, oreille, .10); J = lambda co: jupe(C)(co) if co.z < H + .03 else T(co)
    p.tour((0, 0, 0), [(.12 * w, z(.67)), (.125 * w, z(.72)), (.098 * w, z(.82)), (.118 * w, z(.97)), (.125 * w, z(1.03)), (.10 * w, z(1.10)), (.045, z(1.14))], haut, os=T, n=28, ech=(1.05, .80))
    b0 = .10 if long == 2 else (.34 if long else .54); ev = .30 if long == 2 else (.25 if long else .215); p.tour((0, 0, 0), [(ev * w, z(b0)), ((ev - .012) * w, z(b0 + .03)), (.165 * w, z(.67)), (.122 * w, z(.78)), (.108 * w, z(.84)), (.132 * w, z(.96)), (.134 * w, z(1.01)), (.11 * w, z(1.04))], robe, bas=robe2, os=J, n=36, ech=(1.05, .84)); p.tour((0, 0, 0), [((ev - .004) * w, z(b0) - .002), ((ev + .008) * w, z(b0) + .006), ((ev + .004) * w, z(b0) + .024), ((ev - .008) * w, z(b0) + .03)], bord, os=J, n=36, ech=(1.05, .84))
    ceinture(p, C, z(.82), .118 * w, ceint, '#ffe27a', (1.05, .88)); p.tour((0, 0, z(1.055)), [(.09 * w, 0), (.13 * w, .01), (.125 * w, .05), (.07 * w, .075)], bord, os='poitrine', n=28, ech=(1.05, .88)); bras(p, C, haut if not epaul else robe, peau, bord, peau, .84 * w)
    if tablier: p.tube([(0, -.108 * w, z(1.0)), (0, -.112 * w, z(.84)), (0, -.150 * w, z(.68)), (0, -.196 * w, z(.50))], [(.070, .010), (.076, .010), (.11, .010), (.13, .010)], tablier, bas='#e6d6bc', haut=(0, -1, 0), os=J, n=14); p.bloc((0, -.178 * w, z(.60)), (.12, .02, .07), '#ffd36b', os='hanches', biseau=.01)
    if epaul: [(p.boule((k * (le + .035), 0, E - .005), (.088, .092, .060), epaul, bas='#4b3036', os='bras_' + 'DxG'[k + 1], sub=3), p.tube([(k * (le + .035), -.088, E - .02), (k * (le + .05), -.04, E + .045), (k * (le + .05), .05, E + .045)], [.010] * 3, bord, os='bras_' + 'DxG'[k + 1], n=6)) for k in (-1, 1)]; p.tube([(-le * .8, -.10, E - .02), (0, -.135 * w, z(.95)), (le * .85, -.09, z(.82))], [(.022, .010)] * 3, '#8a5a34', haut=(0, -1, 0), os='poitrine', n=8)
    if cap: f = lambda co: {'traine1': 1 - lisse(E - .17, E - .32, co.z), 'traine2': lisse(E - .17, E - .32, co.z)}; p.tube([(0, .095, E + .01), (0, .16, E - .14), (0, .20, z(.74)), (0, .25, z(.40))], [(.10 * w, .016), (.16 * w, .012), (.20 * w, .010), (.23 * w, .008)], cap[0], bas=cap[1], haut=(0, 1, 0), os=f, n=14)
    if coiffe == 'court': crins(p, C, h, h2)
    else:
        crins_longs(p, C, h, h2, coiffe)
        if coiffe == 'chignon': r = C.rt; p.boule((0, r * .62, C.tete + r * 1.05), (r * .50, r * .46, r * .46), h, bas=h2, os='tete', sub=3); [p.tube([(math.cos(a) * r * .30, r * .62 + math.sin(a) * r * .1, C.tete + r * .75), (math.cos(a) * r * .55, r * .75, C.tete + r * 1.1), (0, r * .72, C.tete + r * 1.52)], [r * .10, r * .13, r * .04], h2 if i % 2 else h, os='tete', n=7) for i, a in enumerate(q * 1.05 for q in range(6))]; p.tube([(-r * .5, r * .55, C.tete + r * .78), (r * .1, r * .95, C.tete + r * .74), (r * .55, r * .5, C.tete + r * .82)], [r * .07] * 3, bord, os='tete', n=7)
    if couronne: r = C.rt; p.tube([(-r * .98, -r * .1, C.tete + r * .62), (-r * .6, -r * .93, C.tete + r * .56), (0, -r * 1.16, C.tete + r * .55), (r * .6, -r * .93, C.tete + r * .56), (r * .98, -r * .1, C.tete + r * .62)], [.012] * 5, couronne, os='tete', n=8); [p.tube([(x * r, y * r, C.tete + r * .58), (x * r * 1.18, y * r * 1.06, C.tete + r * (.92 + u))], [(.024, .009), (.003, .003)], q, os='tete', n=7, sub=3) for x, y, u, q in ((-.80, -.72, .05, couronne), (-.42, -1.0, .14, '#8fe6b0'), (.42, -1.0, .14, '#8fe6b0'), (.80, -.72, .05, couronne))]; p.boule((0, -r * 1.17, C.tete + r * .62), .024, '#7affc0', os='tete', m='lueur', sub=2)
    return C, p
def orwen(): return elfe('#f0c3a0', '#c9dccf', '#7f9f95', '#3f6f62', '#28493f', '#efe6d2', '#5a5148', '#6b4438', '#ffcb52', H=.76, E=1.17, le=.155, rt=.226, bras_l=.49, coiffe='court', epaul='#9a6a4e', cap=('#2b5a6b', '#1d3f52'), gros=1.15, mach=.55)
def tilia(): return elfe('#f8caa8', '#d8683a', '#9a3f2c', '#7a5ab8', '#4f3a8a', '#fff3e0', '#f0e2d0', '#8a5a34', '#ffd36b', H=.68, E=1.06, le=.140, coiffe='chignon', long=1, tablier='#fff3dc')
def elowen(): return elfe('#f3d0bc', '#f4f1ff', '#b9b4dc', '#8fb8d8', '#5a78b0', '#fdf8ee', '#dfe6f0', '#8a7ab0', '#e9f7ff', H=.76, E=1.16, le=.138, coiffe='long', long=2, cap=('#a9d6e0', '#6a9ac0'), couronne='#ffe27a')
def fenn(): return elfe('#fbd0ae', '#e9c35a', '#b07a30', '#6fb84a', '#3f8a44', '#fff3dc', '#a8764a', '#6b4438', '#ffe9a8', H=.42, E=.76, le=.115, rt=.215, bras_l=.36, coiffe='court', gros=.85, oreille=.17, mach=.35)
def nilwen():
    C = Corps(hanche=.72, epaule=1.12, le=.135, lh=.078, rt=.225, bras=.47, tete='dessinee'); p = Piece(); T = tronc(C); peau = '#fbd2b4'; h, h2 = '#ffe08a', '#e2a24a'
    jambes(p, C, '#f6efe0', '#4f8d6a', '#ffe9a8', .88, haut_b=.02); tete_dessinee(p, C, peau, .25, 1.0, .8); oreilles(p, C, peau, .20, .10)
    p.tour((0, 0, .67), [(.12, 0), (.125, .05), (.098, .15), (.118, .30), (.125, .36), (.10, .43), (.045, .47)], '#fdf6e6', os=T, n=28, ech=(1.05, .80))
    p.tour((0, 0, .54), [(.215, 0), (.205, .03), (.165, .13), (.122, .24), (.108, .30), (.132, .42), (.134, .47), (.11, .50)], '#37a37a', bas='#1f7560', os=lambda co: jupe(C)(co) if co.z < C.hanche + .03 else T(co), n=36, ech=(1.05, .84))
    for i in range(12): a = i / 12 * 6.283; p.tube([(math.cos(a) * .205, math.sin(a) * .165, .585), (math.cos(a) * .232, math.sin(a) * .188, .49)], [(.052, .013), (.004, .004)], ['#37a37a', '#8fd45f'][i % 2], haut=(math.cos(a), math.sin(a), 0), os=jupe(C), n=8, sub=3)
    ceinture(p, C, .82, .118, '#8a5a34', '#ffe27a', (1.05, .88)); p.boule((0, -.118, 1.04), .026, '#6ff0e0', os='poitrine', m='lueur', sub=2); p.tour((0, 0, 1.055), [(.09, 0), (.13, .01), (.125, .05), (.07, .075)], '#8fd45f', os='poitrine', n=28, ech=(1.05, .88))
    bras(p, C, '#fdf6e6', peau, '#ffe27a', peau, .84); f = lambda co: {'traine1': 1 - lisse(.95, .80, co.z), 'traine2': lisse(.95, .80, co.z)}
    vs = p.tube([(0, .095, 1.13), (0, .16, .98), (0, .20, .74), (0, .25, .48)], [(.10, .016), (.15, .012), (.19, .010), (.21, .008)], '#2b8a6b', bas='#176050', haut=(0, 1, 0), os=f, n=14)
    p.tube([(-.10, .16, .84), (.10, .19, 1.22)], [.05, .058], '#8a5a34', os='poitrine', n=12); [p.tube([(.10 + x, .19 + y, 1.2), (.125 + x, .20 + y, 1.34)], [(.006, .006), (.022, .008)], q, os='poitrine', n=6, sub=1) for x, y, q in ((-.02, 0, '#ff7a6b'), (.02, .01, '#fff3d0'), (0, -.02, '#7fe3d0'))]
    crins_longs(p, C, h, h2)
    p.tube([(-.20, -.10, C.tete + .165), (0, -.215, C.tete + .115), (.20, -.10, C.tete + .165)], [.010] * 3, '#8fd45f', os='tete', n=8)
    for k in (-1, 1): [p.tube([(k * .19, -.12, C.tete + .165), (k * (.24 + q * .035), -.10 + q * .05, C.tete + .24 - q * .03)], [(.022, .008), (.003, .003)], '#8fd45f', os='tete', n=8, sub=3) for q in (0, 1)]
    p.boule((0, -.222, C.tete + .115), .020, '#6ff0e0', os='tete', m='lueur', sub=2); return C, p
def dagna(): # tresses nouees, bandeau et lunettes de forge, besicles fines, chemise a col, tablier de cuir cousu
    C = Corps(hanche=.40, epaule=.80, le=.180, lh=.105, rt=.245, bras=.42, gros=1.3, tete='dessinee'); p = Piece(); T = tronc(C); peau = '#f8c39a'; h, h2, h3 = '#f0702c', '#b8421e', '#ff9248'; cuir, cuir2, noir, laiton = '#8f4a2c', '#6b3320', '#4a3a45', '#ffc94a'; r = C.rt; z0 = C.tete
    jambes(p, C, '#8fa6d8', noir, '#5f4c58', 1.25, semelle='#2f2430', haut_b=.50); tete_dessinee(p, C, peau, 1.6, .55, 1.7); oreille_feuille(p, C, peau, .165, .045, .052, '#e98f7c', bas=.24)
    p.tour((0, 0, .34), [(.18, 0), (.20, .05), (.185, .18), (.19, .30), (.185, .38), (.14, .45), (.07, .485)], '#fbf4e4', bas='#e3dccf', os=T, n=32, ech=(1.06, .88))                 # chemise
    for k in (-1, 1): p.tube([(k * .010, -.118, .795), (k * .062, -.112, .795), (k * .098, -.030, .845), (k * .085, .055, .865)], [(.010, .010), (.034, .012), (.032, .012), (.024, .012)], '#ffffff', bas='#e6dfd6', haut=(0, -.5, 1), os='poitrine', n=10)       # col
    p.tube([(0, -.150, .77), (0, -.163, .70)], [.006, .006], '#d8cfc4', os='poitrine', n=6); [p.boule((.004, -.158 - q * .007, .755 - q * .035), .0085, '#e9c98a', os='poitrine', sub=2) for q in range(2)]
    p.tour((0, 0, .26), [(.243, 0), (.238, .02), (.214, .14), (.200, .26), (.206, .34), (.196, .38)], cuir, bas=cuir2, os=lambda co: jupe(C)(co) if co.z < C.hanche + .02 else T(co), n=36, ech=(1.05, .90)); p.tour((0, 0, .262), [(.243, 0), (.249, .006), (.247, .018), (.236, .022)], cuir2, os=jupe(C), n=36, ech=(1.05, .90))
    ceinture(p, C, .47, .216, noir, laiton, (1.05, .92))
    f = lambda co: jupe(C)(co) if co.z < C.hanche - .02 else T(co)
    p.tube([(0, -.176, .665), (0, -.200, .56), (0, -.214, .44), (0, -.232, .325)], [(.112, .013), (.122, .015), (.126, .015), (.124, .013)], '#d07a34', bas='#bd6828', haut=(0, -1, 0), os=f, n=16)     # bavette de cuir clair
    for k in (-1, 1): p.tube([(k * .100, -.193, .655), (k * .108, -.216, .56), (k * .112, -.231, .44), (k * .108, -.246, .335)], [.0032] * 4, '#ffcf8f', os=f, n=5, sub=3)      # coutures
    p.tube([(-.108, -.246, .335), (0, -.250, .327), (.108, -.246, .335)], [.0032] * 3, '#ffcf8f', os=f, n=5, sub=3)
    p.bloc((0, -.240, .405), (.115, .022, .085), '#b05c24', os='hanches', biseau=.012); p.bloc((0, -.250, .440), (.125, .022, .030), '#9c4e1e', os='hanches', biseau=.009); p.bloc((0, -.262, .428), (.050, .016, .024), laiton, os='hanches', biseau=.007)
    for k in (-1, 1): # bretelles et boutons de laiton
        p.tube([(k * .088, -.186, .655), (k * .108, -.158, .74), (k * .112, -.050, .868), (k * .100, .080, .845), (k * .075, .165, .66)], [(.023, .009)] * 5, cuir, haut=(0, -.6, .8), os='poitrine', n=10); p.cyl((k * .090, -.203, .650), .019, .017, .014, laiton, rot=(math.pi / 2, 0, 0), os='poitrine', n=16, b=.004)
        p.boule((k * .200, 0, .775), (.080, .086, .074), '#fbf4e4', bas='#e3dccf', os='bras_' + 'DxG'[k + 1], sub=3)
    bras(p, C, '#fbf4e4', noir, '#ffffff', peau, 1.30, court=True)
    for c in 'GD': m, w = V(C.j['avant_' + c]), V(C.j['main_' + c]); d = (w - m).normalized(); p.tube([w - d * .100, w - d * .060, w - d * .014], [.068, .086, .080], '#f3f1f6', bas='#cfcde0', os='avant_' + c, n=16)       # revers de laine
    calotte(p, C, h, h2, r=1.10, avant=.50)
    for a, b, l, q in (((.10, -.50, .92), (-.98, -.58, -.44), .104, (-.34, -.46, .34)), ((.04, -.56, .92), (-.70, -.90, .04), .088, (-.20, -.40, .24)), ((-.06, -.50, .92), (.98, -.56, -.42), .104, (.34, -.46, .34)), ((-.02, -.56, .92), (.66, -.93, .08), .088, (.20, -.40, .24)), ((-.03, -.60, .90), (.10, -1.10, .28), .060, (.02, -.32, .14))): petale(p, C, a, b, h, l, .034, h2, q)
    for k in (-1, 1): # raie et longues meches tirees vers les tresses
        for y, zz, e in ((-.10, -.62, 0), (.34, -.70, 1), (.72, -.72, 0)): petale(p, C, (k * .06, y * .6 - .05, .97 - y * .16), (k * (.98 - y * .22), y + .02, zz), [h, h3][e], .098, .040, h2, (k * .56, y * .3, .34))
        p.tube([(k * .235, -.04, z0 - .055), (k * .300, -.055, z0 - .085), (k * .335, -.03, z0 - .125)], [.020, .017, .003], h, os='tete', n=8)                       # epi pres de l'oreille
        for q in range(9): # tresse : deux brins qui se croisent
            t = q / 8; g = 1 if q % 2 else -1; e = 1 - .30 * t; x = k * (.222 + .035 * math.sin(t * 2.4)) + g * .019 * e; y = -.060 - .105 * lisse(0, .7, t) - .010 * (q % 2); z = z0 - .145 - .290 * t
            p.boule((x, y, z), (.050 * e, .046 * e, .041 * e), [h, h3][q % 2], bas=h2, rot=(0, g * .70, 0), os=(lambda co, t=t: {'tete': 1 - t * .75, 'poitrine': t * .75}), sub=3)
        x = k * (.222 + .035 * math.sin(2.4)); p.cyl((x, -.168, z0 - .462), .036, .038, .030, laiton, os='poitrine', n=18, b=.008); p.tube([(x, -.168, z0 - .470), (x + k * .002, -.171, z0 - .492), (x + k * .004, -.172, z0 - .520), (x, -.168, z0 - .565)], [.032, .043, .040, .004], h, bas=h2, os='poitrine', n=16, sub=5)
    ha = (.10, 0, 0); p.tour((0, .002, z0 + .092), [(.262, 0), (.277, .008), (.277, .052), (.262, .060)], noir, os='tete', n=40, rot=ha, ech=(1, .98))                        # bandeau
    p.tube([(-.215, -.182, z0 + .120), (-.12, -.262, z0 + .122), (0, -.286, z0 + .126), (.12, -.262, z0 + .122), (.215, -.182, z0 + .120)], [(.030, .010), (.050, .013), (.044, .014), (.050, .013), (.030, .010)], '#a9481f', bas='#8a3616', haut=(0, -1, .1), os='tete', n=12)      # cuir du masque
    for k in (-1, 1): # grosses lunettes rondes, cerclees de laiton
        a = (math.pi / 2 - .12, 0, k * .36); q = V((k * .098, -.286, z0 + .130)); d = Euler(a).to_matrix() @ V((0, 0, 1)); p.tour(q - d * .012, [(.058, 0), (.074, .004), (.077, .020), (.070, .034), (.058, .036), (.055, .026)], laiton, bas='#d98f2a', os='tete', n=28, rot=a); p.tour(q + d * .010, [(.056, 0), (.054, .008), (.036, .015), (.012, .018)], '#6fe6e8', os='tete', n=24, rot=a, m='lueur')
        u = Euler(a).to_matrix(); p.tube([q + u @ V((-.026, .018, .036)), q + u @ V((-.004, .034, .034))], [.0075, .0055], '#ffffff', os='tete', m='lueur', n=6, sub=2)
        n = 24; cx, cz, R = k * .092, z0 - .108, .050; L = []                                      # besicles : fil fin, pose bas sur le nez
        for i in range(n + 1): b = 2 * math.pi * i / n; x = cx + R * math.cos(b); L.append((x, -.236 + 1.5 * x * x, cz + R * .94 * math.sin(b)))
        p.tube(L, [.0030] * (n + 1), '#9a6038', os='tete', n=5, sub=1, m='lueur')
    p.tube([(-.043, -.234, z0 - .102), (0, -.246, z0 - .094), (.043, -.234, z0 - .102)], [.0030] * 3, '#9a6038', os='tete', n=5, m='lueur')
    return C, p
def nain(peau, h, h2, h3, haut, gilet, gilet2, pant, botte, bord, coiffe='court', barbe=None, casque=False, lunettes=False, tablier=None, long=False, H=.40, E=.80, le=.180, rt=.245, bras_l=.42, gros=1.3, mach=1.6, nez=1.7, cape_=None):
    C = Corps(hanche=H, epaule=E, le=le, lh=.105 * gros / 1.3, rt=rt, bras=bras_l, gros=gros, tete='dessinee'); p = Piece(); T = tronc(C); z0 = C.tete; r = C.rt; w = le / .180; z = lambda q: q * H / .40 if q < .40 else H + (q - .40) * (E - H) / .40
    J = lambda co: jupe(C)(co) if co.z < H + .02 else T(co)
    jambes(p, C, pant, botte, bord, 1.25 * w, semelle='#2f2430', haut_b=.42); tete_dessinee(p, C, peau, mach, .6, nez); oreille_feuille(p, C, peau, .165, .045, .052, '#e98f7c', bas=.24)
    p.tour((0, 0, 0), [(.18 * w, z(.34)), (.20 * w, z(.39)), (.185 * w, z(.52)), (.19 * w, z(.64)), (.185 * w, z(.72)), (.14 * w, z(.79)), (.07 * w, z(.825))], haut, os=T, n=32, ech=(1.06, .88))
    b0 = .14 if long else .26; ev = .27 if long else .240; p.tour((0, 0, 0), [(ev * w, z(b0)), ((ev - .006) * w, z(b0 + .02)), (.214 * w, z(.40)), (.200 * w, z(.52)), (.206 * w, z(.60)), (.198 * w, z(.68)), (.170 * w, z(.75))], gilet, bas=gilet2, os=J, n=36, ech=(1.05, .90)); p.tour((0, 0, 0), [(ev * w, z(b0)), ((ev + .008) * w, z(b0) + .006), ((ev + .006) * w, z(b0) + .024), ((ev - .006) * w, z(b0) + .03)], bord, os=J, n=36, ech=(1.05, .90))
    for k in (-1, 1): p.tube([(k * .020 * w, -.186 * w, z(.70)), (k * .024 * w, -.194 * w, z(.56)), (k * .026 * w, -.206 * w, z(.42))], [(.010, .006)] * 3, bord, os=J, n=8)
    ceinture(p, C, z(.47), .216 * w, '#5a3a30', '#ffc94a', (1.05, .92))
    for k in (-1, 1): p.boule((k * (le + .020), 0, E - .025), (.080 * w, .086 * w, .074), haut, os='bras_' + 'DxG'[k + 1], sub=3)
    bras(p, C, haut, botte, bord, peau, 1.30 * w, court=True)
    if tablier: p.tube([(0, -.186 * w, z(.665)), (0, -.208 * w, z(.56)), (0, -.222 * w, z(.44)), (0, -.262 * w, z(.24))], [(.105 * w, .012), (.118 * w, .014), (.128 * w, .014), (.140 * w, .012)], tablier, bas='#d9c7a8', haut=(0, -1, 0), os=J, n=16); p.bloc((0, -.252 * w, z(.34)), (.12, .02, .07), bord, os='hanches', biseau=.01)
    if cape_: f = lambda co: {'traine1': 1 - lisse(E - .12, E - .25, co.z), 'traine2': lisse(E - .12, E - .25, co.z)}; p.tube([(0, .14 * w, E + .01), (0, .20 * w, E - .12), (0, .25 * w, z(.45)), (0, .29 * w, z(.18))], [(.13 * w, .018), (.19 * w, .013), (.22 * w, .011), (.25 * w, .009)], cape_[0], bas=cape_[1], haut=(0, 1, 0), os=f, n=14)
    if coiffe == 'casque': # cheveux ras sous le casque
        calotte(p, C, h, h2, r=1.05, avant=.50)
        for k in (-1, 1): petale(p, C, (k * .86, -.20, .30), (k * .98, -.40, -.66), h, .070, .034, h2, (k * .20, -.04, 0)); petale(p, C, (k * .90, .20, .30), (k * 1.10, .30, -.62), h2, .090, .040, h2, (k * .22, 0, .10))
        for i in range(6): t = math.pi * (i + .5) / 6; x, y = math.cos(t), math.sin(t); petale(p, C, (x * .92, y * .92, .15), (x * 1.16, y * 1.18, -.92 + .12 * (i % 2)), h, .092, .042, h2, (x * .20, y * .20, .10))
    elif coiffe == 'court': crins(p, C, h, h2)
    else:
        calotte(p, C, h, h2, r=1.10, avant=.50)
        for a, b, l, q in (((.10, -.50, .92), (-.98, -.58, -.44), .104, (-.34, -.46, .34)), ((.04, -.56, .92), (-.70, -.90, .04), .088, (-.20, -.40, .24)), ((-.06, -.50, .92), (.98, -.56, -.42), .104, (.34, -.46, .34)), ((-.02, -.56, .92), (.66, -.93, .08), .088, (.20, -.40, .24)), ((-.03, -.60, .90), (.10, -1.10, .28), .060, (.02, -.32, .14))): petale(p, C, a, b, h, l, .034, h2, q)
        for k in (-1, 1):
            for y, zz, e in ((-.10, -.62, 0), (.34, -.70, 1), (.72, -.72, 0)): petale(p, C, (k * .06, y * .6 - .05, .97 - y * .16), (k * (.98 - y * .22), y + .02, zz), [h, h3][e], .098, .040, h2, (k * .56, y * .3, .34))
        if coiffe == 'macarons': # deux chignons tresses sur les cotes
            for k in (-1, 1):
                p.boule((k * r * 1.10, r * .22, z0 + r * .02), (r * .26, r * .42, r * .42), h, bas=h2, os='tete', sub=3)
                for q in range(8): a = q * .785; p.boule((k * r * 1.24, r * .22 + math.cos(a) * r * .28, z0 + r * .02 + math.sin(a) * r * .28), (r * .13, r * .14, r * .14), [h, h3][q % 2], bas=h2, os='tete', sub=2)
        if coiffe == 'natte': # une grosse tresse dans le dos
            for q in range(9): t = q / 8; g = 1 if q % 2 else -1; e = 1 - .35 * t; p.boule((g * .026 * e, r * .98 + .045 * math.sin(t * 3), z0 - .06 - .40 * t), (.066 * e, .056 * e, .050 * e), [h, h3][q % 2], bas=h2, rot=(0, g * .7, 0), os=(lambda co, t=t: {'tete': 1 - t * .8, 'poitrine': t * .8}), sub=3)
            p.cyl((0, r * .98, z0 - .505), .036, .038, .030, '#ffc94a', os='poitrine', n=18, b=.008); p.tube([(0, r * .98, z0 - .51), (0, r * .98, z0 - .55), (0, r * .96, z0 - .60)], [.034, .042, .004], h, bas=h2, os='poitrine', n=14, sub=4)
    if barbe: # moustache, puis de grosses meches qui descendent sur la poitrine
        O = lambda co: {'tete': 1 - .55 * lisse(z0 - r * .7, z0 - r * 1.7, co.z), 'poitrine': .55 * lisse(z0 - r * .7, z0 - r * 1.7, co.z)}
        for x, b, l, zz in ((-.86, h2, .062, -1.05), (.86, h2, .062, -1.05), (-.62, h, .080, -1.55), (.62, h, .080, -1.55), (-.34, h3, .086, -1.95), (.34, h3, .086, -1.95), (0, h, .096, -2.20)): petale(p, C, (x * 1.0, -.46 - .36 * (1 - abs(x)), -.48 - .40 * (1 - abs(x))), (x * .62, -1.00, zz), b, l, .040, h2, (x * .16, -.26, .06), os=O)
        for k in (-1, 1): petale(p, C, (k * .03, -.98, -.66), (k * .62, -.90, -.92), h3, .036, .030, h2, (k * .10, -.10, .06)); petale(p, C, (k * .94, -.18, .20), (k * .82, -.62, -.72), h, .060, .034, h2, (k * .18, -.10, 0))
        p.cyl((0, -r * 1.10, z0 - r * 1.62), .030, .034, .034, '#ffc94a', os='poitrine', n=16, b=.008)
    if casque: # casque de mineur et sa lampe
        p.tour((0, .004, z0 + r * .30), [(r * 1.40, 0), (r * 1.42, .012), (r * 1.24, .030), (r * 1.20, .070), (r * 1.06, .140), (r * .72, .200), (r * .02, .226)], '#e0a23c', bas='#a86a24', os='tete', n=36, rot=(.08, 0, 0), ech=(1, 1.02)); p.tour((0, -r * 1.10, z0 + r * .74), [(.050, 0), (.056, .012), (.052, .050), (.040, .056)], '#6b5a55', os='tete', n=20, rot=(math.pi / 2 - .10, 0, 0)); p.tour((0, -r * 1.30, z0 + r * .76), [(.040, 0), (.036, .012), (.004, .020)], '#fff0a8', os='tete', n=20, rot=(math.pi / 2 - .10, 0, 0), m='lueur')
    if lunettes: # lunettes d'inventeur sur le front
        p.tour((0, .002, z0 + r * .40), [(r * 1.09, 0), (r * 1.15, .008), (r * 1.15, .040), (r * 1.09, .048)], '#5a3a30', os='tete', n=36, rot=(.10, 0, 0))
        for k in (-1, 1): a = (math.pi / 2 - .12, 0, k * .36); q = V((k * .088, -r * 1.10, z0 + r * .54)); d = Euler(a).to_matrix() @ V((0, 0, 1)); p.tour(q - d * .010, [(.050, 0), (.064, .004), (.066, .018), (.060, .030), (.048, .026)], '#ffc94a', bas='#d98f2a', os='tete', n=24, rot=a); p.tour(q + d * .008, [(.048, 0), (.044, .008), (.010, .015)], ['#ff9a5a', '#6fe6e8'][k > 0], os='tete', n=20, rot=a, m='lueur')
    return C, p
def torvald(): return nain('#e8b48c', '#8a8494', '#565064', '#aca6b4', '#b9563a', '#4f5570', '#333850', '#5b5148', '#43343a', '#e0a23c', coiffe='casque', barbe='longue', casque=True, le=.198, H=.41, E=.83, gros=1.42, mach=2.0, nez=2.0)
def mirza(): return nain('#f3bd94', '#6a3a2c', '#3f2220', '#8a5038', '#f7e6c8', '#c23f56', '#8a2a44', '#7a5a6a', '#6b4438', '#ffd36b', coiffe='macarons', tablier='#fff3dc', long=True, le=.186, mach=1.3, nez=1.4)
def pepin(): return nain('#fbcfa8', '#f2a63a', '#b8691e', '#ffc460', '#dfe9f2', '#4a9a8a', '#2c6a66', '#8a6a4a', '#5f4a4a', '#ffe08a', lunettes=True, H=.34, E=.66, le=.150, rt=.232, bras_l=.34, gros=1.1, mach=1.0, nez=1.3)
def ambrine(): return nain('#f8c39a', '#ff7d3a', '#c44420', '#ffa35a', '#fff3e0', '#7a3f8a', '#4f2a68', '#e0a878', '#6b3320', '#ffd76a', coiffe='natte', lunettes=False, mach=1.3, nez=1.4, cape_=('#e8663a', '#a83a2a'))
def mamie(): return nain('#f0b890', '#e6e0ee', '#aaa2bc', '#ffffff', '#fff3e0', '#7a3f8a', '#4f2a68', '#a87a6a', '#6b3320', '#ffd76a', coiffe='natte', tablier='#c98a5a', mach=1.5, nez=1.6)
def gob(peau, p2, habit, hab2, marchand): # tete ronde, grandes oreilles ouvertes, costumes cousus
    C = Corps(hanche=.33, epaule=.62, le=.135, lh=.088, rt=.25, bras=.44, gros=1.0, tete='dessinee'); p = Piece(); T = tronc(C); r = C.rt; z0 = C.tete; laine, laiton, cuir = '#f1e4c8', '#ffc53d', '#6b4030'
    f = lambda co: jupe(C)(co) if co.z < C.hanche + .02 else T(co); botte = peau if not marchand else '#8a4aa8'
    jambes(p, C, '#f0702a' if marchand else '#6e2a3c', botte, laine, 1.08, semelle='#4b3040' if marchand else p2, haut_b=.42)
    for c in 'GD': g, a = V(C.j['tibia_' + c]), V(C.j['pied_' + c]); fourrure(p, g.lerp(a, .34), .092, .034, laine, 'tibia_' + c, (g - a))
    if not marchand:
        for c in 'GD': a = V(C.j['pied_' + c]); [p.boule((a.x + q * .036, -.150 + abs(q) * .016, .026), (.026, .034, .026), peau, bas=p2, os='pied_' + c, sub=2) for q in (-1, 0, 1)]          # orteils
    tete_dessinee(p, C, peau, 1.8, .50, 0); oreille_feuille(p, C, peau, .36, .13, .092, p2, bas=.12, nerv=3); p.boule((0, -.238, z0 - .47 * r), (.060, .050, .044), peau, bas=p2, os='tete', sub=3); p.boule((-.018, -.281, z0 - .41 * r), (.013, .005, .008), '#e9ffc0', os='tete', m='lueur', sub=2)
    p.tour((0, 0, .235), [(.196, 0), (.192, .02), (.168, .10), (.152, .16), (.156, .25), (.140, .33), (.105, .385), (.055, .415)], habit, bas=hab2, os=f, n=32, ech=(1.06, .90)); p.tour((0, 0, .232), [(.196, 0), (.205, .008), (.203, .020), (.190, .026)], hab2, os=jupe(C), n=32, ech=(1.06, .90))
    p.tour((0, 0, .345), [(.146, 0), (.170, .008), (.170, .050), (.146, .058)], '#5a3a38' if marchand else '#3a3648', os='hanches', n=30, ech=(1.05, .92)); p.bloc((0, -.166, .374), (.092, .022, .078), laiton, os='hanches', biseau=.014); p.bloc((0, -.178, .374), (.052, .010, .040), '#d98f2a', os='hanches', biseau=.006)
    for k in (-1, 1): # coutures : petits points
        for q in range(5): z = .435 + q * .034; p.tube([(k * .062, -.146 + (z - .43) * .10, z), (k * .061, -.145 + (z - .43) * .10, z + .017)], [.0036] * 2, '#ffd97a', os=T, n=5, sub=1)
        for q in range(7): x = k * (.020 + q * .024); p.tube([(x, -.183 + 4.0 * x * x * .72, .262), (x + k * .013, -.183 + 4.0 * (abs(x) + .013) ** 2 * .72, .262)], [.0036] * 2, '#ffd97a', os=jupe(C), n=5, sub=1)
    bras(p, C, habit, peau, laine, peau, .98)
    for c in 'GD': m, w = V(C.j['avant_' + c]), V(C.j['main_' + c]); d = (w - m).normalized(); fourrure(p, w - d * .045, .068, .028, laine, 'avant_' + c, d, 8)
    if marchand: # Pik : grand beret, plaque et rubis, plume, col lace, sac a dos
        a = (-.06, 0, 0); p.tour((0, -.005, z0 + .085), [(.238, 0), (.266, .010), (.268, .050), (.240, .058)], '#6f35a0', os='tete', n=36, rot=a); p.tour((0, .015, z0 + .125), [(.235, 0), (.285, .022), (.300, .060), (.272, .108), (.190, .145), (.080, .162), (.010, .165)], '#9a4fd0', bas='#7436a8', os='tete', n=36, rot=(-.10, 0, 0))
        p.tube([(-.145, -.232, z0 + .128), (-.08, -.278, z0 + .150), (0, -.296, z0 + .160), (.08, -.278, z0 + .150), (.145, -.232, z0 + .128)], [(.006, .010), (.030, .014), (.040, .015), (.030, .014), (.006, .010)], laiton, bas='#e29a2a', haut=(0, -1, 0), os='tete', n=12)
        p.cyl((0, -.300, z0 + .178), .040, .038, .020, laiton, rot=(math.pi / 2, 0, 0), os='tete', n=22, b=.006); p.boule((0, -.322, z0 + .178), (.026, .014, .026), '#ff4f86', os='tete', m='lueur', sub=3)
        for k in (-1, 1): p.tour((k * .215, -.188, z0 + .125), [(.036, 0), (.020, .016), (.001, .026)], laiton, os='tete', n=4, carre=1, rot=(math.pi / 2, 0, k * .85))
        q = [V((0, -.262, z0 + .19)), V((-.012, -.235, z0 + .29)), V((.020, -.205, z0 + .40)), V((.090, -.175, z0 + .47))]; p.tube(q, [(.018, .008), (.052, .010), (.050, .009), (.003, .003)], '#fff6e4', bas='#ecd9c0', haut=(0, 1, 0), os='tete', n=12, sub=6); p.tube([w + V((0, -.011, 0)) for w in q[:3]] + [q[3]], [.0055, .0045, .0035, .002], '#d9bfa0', os='tete', n=6)
        for i in range(6): t = .18 + i * .12; w = q[1].lerp(q[2], (t - .2) / .5) + V((0, -.012, 0)); p.tube([w, w + V((.034 - .002 * i, 0, .026))], [.0035, .0015], '#dcc4a6', os='tete', n=5, sub=1); p.tube([w, w + V((-.034 + .002 * i, 0, .022))], [.0035, .0015], '#dcc4a6', os='tete', n=5, sub=1)
        for k in (-1, 1): p.tube([(k * .012, -.112, .575), (k * .050, -.100, .610), (k * .078, -.020, .642), (k * .060, .05, .652)], [(.012, .012), (.030, .013), (.028, .013), (.020, .012)], '#ffd25a', bas=hab2, haut=(0, -.5, 1), os='poitrine', n=10); p.tube([(k * .020, -.146, .545), (-k * .020, -.150, .515)], [.005, .005], '#fff1d0', os='poitrine', n=6, sub=2)
        for k in (-1, 1): p.tube([(k * .098, .115, .600), (k * .112, .010, .640), (k * .104, -.105, .565), (k * .112, -.122, .470), (k * .140, -.02, .420), (k * .120, .115, .430)], [(.030, .012)] * 6, cuir, haut=(k * .5, -.7, .5), os='poitrine', n=10)
        p.bloc((0, .235, .515), (.300, .170, .270), '#8a5236', bas='#6b3c2a', os='poitrine', biseau=.06); p.tube([(0, .155, .655), (0, .240, .665), (0, .325, .620), (0, .338, .545)], [(.155, .018), (.158, .020), (.152, .018), (.146, .014)], '#6e402c', haut=(0, 0, 1), os='poitrine', n=14); p.bloc((0, .352, .550), (.050, .018, .060), laiton, os='poitrine', biseau=.010)
        for k in (-1, 1): p.bloc((k * .165, .235, .470), (.060, .120, .130), '#7a4630', os='poitrine', biseau=.025); p.bloc((k * .190, .200, .490), (.020, .030, .034), laiton, os='poitrine', biseau=.006)
        p.tube([(-.16, .235, .695), (.16, .235, .695)], [.045, .045], '#c98d4e', bas='#a86f38', os='poitrine', n=14)
    else: # guerrier : cape bordeaux a lisere dore, broche, epauliere ronde, crete
        g = lambda co: {'poitrine': lisse(.42, .60, co.z), 'traine1': lisse(.60, .42, co.z) * lisse(.24, .44, co.z), 'traine2': lisse(.44, .24, co.z)}; ro, ro2, dore = '#94364c', '#6a2238', '#ffbf3a'
        cape(p, .640, .165, .150, .300, 1.95, ro, ro2, dore, g); p.tour((0, 0, .575), [(.155, 0), (.170, .012), (.150, .050), (.115, .080), (.085, .092)], ro, bas=ro2, os='poitrine', n=30, ech=(1.10, .95), rot=(.08, 0, 0))
        p.tube([(-.175, .02, .575), (-.120, -.125, .545), (-.02, -.172, .555), (.070, -.160, .590), (.145, -.06, .620)], [(.030, .014), (.036, .016), (.030, .016), (.024, .014), (.018, .012)], ro, bas=ro2, haut=(0, -1, 0), os='poitrine', n=12); p.tube([(-.182, .02, .546), (-.126, -.132, .512), (-.022, -.182, .526), (.070, -.168, .566)], [.0085] * 4, dore, os='poitrine', n=6)
        p.cyl((.062, -.172, .590), .030, .027, .018, dore, rot=(math.pi / 2 - .2, 0, .2), os='poitrine', n=20, b=.006); p.boule((.062, -.190, .592), (.015, .008, .015), '#ffe9a0', os='poitrine', sub=2)
        p.boule((.168, -.005, .625), (.098, .100, .074), '#7f8cb8', bas='#5a6690', os='bras_G', sub=4); p.tour((.168, -.005, .588), [(.092, 0), (.108, .008), (.106, .024), (.092, .030)], '#8f9cc8', bas='#5a6690', os='bras_G', n=28); [p.boule((.168 + math.cos(b) * .098, -.005 + math.sin(b) * .098, .618), .009, '#d5dcf2', os='bras_G', sub=2) for b in (-2.4, -1.6, -.8, 0)]
        for i in range(8): # crete : lames couchees vers l'arriere, larges de profil
            u = i / 7; b = -.62 + u * 1.75; n = V((0, math.sin(b), math.cos(b))); d = V((0, math.cos(b), -math.sin(b))); o = V((0, 0, z0)); h = r * (.42 + .34 * math.sin(math.pi * min(1, u * 1.1 + .12))); x = .010 * (1 if i % 2 else -1)
            p.tube([o + n * r * .86, o + n * (r + h * .42) + d * r * .10 + V((x, 0, 0)), o + n * (r + h * .80) + d * r * .28 + V((x, 0, 0)), o + n * (r + h * 1.02) + d * r * .58], [(.050, .046), (.056, .046), (.036, .028), (.003, .003)], ['#50307a', '#623c92'][i % 2], bas='#2c1846', haut=(1, 0, 0), os='tete', n=10, sub=5)
        petale(p, C, (0, -.40, .88), (0, -.95, .46), '#50307a', .058, .034, '#2c1846', (0, -.12, .14))
    for k in (-1, 1): p.tube([(k * .066, -.182, z0 - .92 * r), (k * .070, -.200, z0 - .80 * r), (k * .064, -.204, z0 - .64 * r)], [.016, .017, .003], '#fffbe8', bas='#e8dcc0', os='tete', n=9)
    return C, p
def gobelin(): return gob('#8fcf4e', '#5f9e38', '#8f3348', '#6e2438', False)
def pik(): return gob('#9ad650', '#66a63a', '#ffbe2e', '#f0862a', True)
def gobv(peau, p2, habit, hab2, pant, bord, E=.62, le=.135, rt=.25, gros=1.0, bras_l=.44, oreille=.34, mach=1.6, nez=1.0, long=False, coiffe='', extra=None): # les gens du Bazar, plus legers que Pik
    H = E * .53; C = Corps(hanche=H, epaule=E, le=le, lh=.088 * le / .135, rt=rt, bras=bras_l, gros=gros, tete='dessinee'); p = Piece(); T = tronc(C); r = C.rt; z0 = C.tete; w = le / .135; z = lambda q: q * E / .62
    J = lambda co: jupe(C)(co) if co.z < H + .02 else T(co); jambes(p, C, pant, '#6b4030', bord, 1.0 * w, semelle='#3a2838', haut_b=.42); tete_dessinee(p, C, peau, mach, .50, 0); oreille > 0 and oreille_feuille(p, C, peau, oreille, .12, .085, p2, bas=.12, nerv=1)
    p.boule((0, -r * .95, z0 - .47 * r), (r * .24 * nez, r * .20 * nez, r * .18 * nez), peau if oreille > 0 else '#ff9ab0', bas=p2 if oreille > 0 else '#e87a98', os='tete', sub=2); b0 = .10 if long else .235
    p.tour((0, 0, 0), [((.215 if long else .196) * w, z(b0)), (.190 * w, z(b0 + .03)), (.156 * w, z(.40)), (.158 * w, z(.48)), (.142 * w, z(.565)), (.105 * w, z(.62)), (.055 * w, z(.65))], habit, bas=hab2, os=J, n=24, ech=(1.06, .90)); p.tour((0, 0, 0), [((.212 if long else .193) * w, z(b0) - .003), ((.224 if long else .205) * w, z(b0) + .008), ((.216 if long else .196) * w, z(b0) + .026)], bord, os=J, n=24, ech=(1.06, .90))
    p.tour((0, 0, z(.345)), [(.150 * w, 0), (.176 * w, .008), (.176 * w, .045), (.150 * w, .053)], '#5a3a38', os='hanches', n=22, ech=(1.05, .92)); p.bloc((0, -.168 * w, z(.374)), (.08, .022, .07), '#ffc53d', os='hanches', biseau=.014); bras(p, C, habit, peau, bord, peau, .98 * w)
    for k in (-1, 1) if oreille > 0 else (): p.tube([(k * .066, -r * .73, z0 - .92 * r), (k * .066, -r * .81, z0 - .64 * r)], [.015, .003], '#fffbe8', os='tete', n=6)
    if extra: extra(p, C, T, J, z, w)
    if coiffe == 'fichu': # foulard noue, grand-mere
        calotte(p, C, bord, hab2, r=1.12, avant=.42); p.tour((0, 0, z0 + r * .30), [(r * 1.06, 0), (r * 1.13, .012), (r * 1.08, .040)], '#ffc53d', os='tete', n=28, rot=(-.10, 0, 0)); [petale(p, C, (k * .10, .95, .10), (k * .55, 1.35, -.35), bord, .070, .030, hab2, (k * .10, .15, .05)) for k in (-1, 1)]
        for k in (-1, 1): p.tube([(k * .100 + math.cos(q * .5236) * .060, -r * 1.10 + .012 * abs(math.cos(q * .5236)), z0 - .02 + math.sin(q * .5236) * .060) for q in range(13)], [.008] * 13, '#ffc53d', os='tete', n=6, sub=2)
        p.tube([(-.05, -r * 1.09, z0 - .02), (.05, -r * 1.09, z0 - .02)], [.006, .006], '#ffc53d', os='tete', n=5, sub=1)
    elif coiffe == 'chignon': # Poisse : un paquet de cheveux et un pinceau plante dedans
        calotte(p, C, '#ff8a4a', '#c4502c', r=1.09, avant=.50); p.boule((0, r * .30, z0 + r * 1.18), (r * .46, r * .44, r * .40), '#ff8a4a', bas='#c4502c', os='tete', sub=3); p.tube([(-r * .55, r * .3, z0 + r * 1.30), (r * .75, r * .2, z0 + r * 1.55)], [.012, .012], '#a8683c', os='tete', n=6, sub=1); p.boule((r * .85, r * .19, z0 + r * 1.58), (.05, .03, .03), '#ffb02e', os='tete', sub=2, m='lueur')
        [petale(p, C, a, b, '#ff8a4a', .075, .032, '#c4502c', q) for a, b, q in (((0, -.50, .92), (-.80, -.70, .02), (-.24, -.42, .26)), ((.05, -.50, .92), (.70, -.82, .20), (.22, -.40, .22)))]
        [p.boule((x, y, zz), s, c, os=o, sub=2) for x, y, zz, s, c, o in ((.10 * w, -.15 * w, z(.52), (.05, .03, .04), '#ffb02e', 'poitrine'), (-.12 * w, -.17 * w, z(.30), (.04, .03, .06), '#ffb02e', 'hanches'))]; p.tube([(-.13 * w, -.14 * w, z(.55)), (-.05, -.18 * w, z(.58))], [(.03, .01), (.004, .004)], '#fff6e4', os='poitrine', n=6)
    elif coiffe == 'tailleur': # Ourlet : petit chapeau, gros lorgnons, ruban a mesurer
        p.tour((r * .25, .02, z0 + r * .82), [(r * .75, 0), (r * .78, .012), (r * .50, .020), (r * .46, .16), (r * .40, .18)], hab2, bas='#3a2050', os='tete', n=22, rot=(0, .22, 0)); p.tour((r * .27, .02, z0 + r * .92), [(r * .49, 0), (r * .51, .01), (r * .50, .035)], '#ffc53d', os='tete', n=22, rot=(0, .22, 0))
        for k in (-1, 1): p.tube([(k * .102 + math.cos(q * .5236) * .078, -r * 1.12 + .02 * abs(math.cos(q * .5236)), z0 - .02 + math.sin(q * .5236) * .078) for q in range(13)], [.012] * 13, '#ffc53d', os='tete', n=6, sub=2)
        p.tube([(-.020, -r * 1.10, z0 - .02), (.020, -r * 1.10, z0 - .02)], [.008, .008], '#ffc53d', os='tete', n=5, sub=1); p.tube([(-.10 * w, -.13 * w, z(.36)), (-.10 * w, -.13 * w, z(.55)), (0, .10 * w, z(.66)), (.10 * w, -.13 * w, z(.55)), (.10 * w, -.15 * w, z(.32))], [(.022, .006)] * 5, '#ffe27a', haut=(0, -1, 0), os=T, n=6)
    elif coiffe == 'couettes': # Zita : deux couettes et une casquette trop grande, celle de Pik
        for k in (-1, 1): petale(p, C, (k * .70, .20, .30), (k * 1.25, .35, -.75), '#5a3aa0', .10, .06, '#38206a', (k * .34, .05, .10)); p.boule((k * r * .82, r * .20, z0 + r * .28), .030, '#ffc53d', os='tete', sub=2)
        p.tour((0, .01, z0 + r * .42), [(r * 1.00, 0), (r * 1.10, .012), (r * 1.18, .06), (r * .98, .12), (r * .55, .165), (r * .02, .175)], '#9a4fd0', bas='#7436a8', os='tete', n=28, rot=(-.12, 0, 0)); p.tube([(-r * .55, -r * .95, z0 + r * .52), (0, -r * 1.35, z0 + r * .50), (r * .55, -r * .95, z0 + r * .52)], [(.02, .008), (.07, .010), (.02, .008)], '#6f35a0', os='tete', n=8)
    elif coiffe == 'cimier': # Grumo : crane rase, oreille percee, la marque du masque
        p.tube([(0, -r * .98, z0 + r * .55), (0, -r * .62, z0 + r * .98), (0, 0, z0 + r * 1.14)], [(.028, .012)] * 3, '#3b2378', haut=(0, -.6, .8), os='tete', n=7); [petale(p, C, (0, y, 1.0), (0, y + .30, 1.45), '#3a2a44', .06, .03, '#1d1430', (0, 0, .05)) for y in (.0, .25, .5)]
        for k in (-1, 1): p.boule((k * (le + .03), 0, E - .01), (.13, .14, .09), '#7f8cb8', bas='#4a5480', os='bras_' + 'DxG'[k + 1], sub=3); p.tour((k * (le + .03), 0, E - .05), [(.125, 0), (.140, .012), (.125, .03)], '#ffc53d', os='bras_' + 'DxG'[k + 1], n=20)
        p.tube([(0, -.168 * w, z(.58)), (0, -.172 * w, z(.46))], [(.075, .01), (.035, .01)], '#fff6e4', haut=(0, -1, 0), os='poitrine', n=8)
    return C, p
def babiole(): return gobv('#a8c878', '#7a9a50', '#7a3f8a', '#4f2a68', '#5a4a54', '#d8433a', E=.54, le=.145, rt=.235, bras_l=.38, oreille=.38, mach=1.4, nez=1.5, long=True, coiffe='fichu')
def grumo(): return gobv('#7ab048', '#4f8232', '#3a4a78', '#28305a', '#4a3a4a', '#ffc53d', E=1.02, le=.255, rt=.265, bras_l=.72, gros=1.6, oreille=.30, mach=2.2, nez=1.2, coiffe='cimier')
def poisse(): return gobv('#9ad868', '#68a644', '#35a89a', '#1f6a68', '#8a4a30', '#fff0d2', E=.66, le=.130, rt=.24, bras_l=.46, oreille=.34, mach=1.0, nez=.8, coiffe='chignon')
def ourlet(): return gobv('#b0d468', '#7fa644', '#8a4fc0', '#5a2f8a', '#d8433a', '#ffe27a', E=.72, le=.118, rt=.235, bras_l=.54, oreille=.34, mach=1.6, nez=1.6, coiffe='tailleur')
def zita(): return gobv('#a4e070', '#72b04a', '#ffbe2e', '#f0862a', '#35a89a', '#fff0d2', E=.42, le=.108, rt=.225, bras_l=.30, gros=.85, oreille=.32, mach=.8, nez=.7, coiffe='couettes')
def orc(peau, p2, habit, hab2, pant, bord, E, le, rt, bras_l, gros, coiffe, cheveux, ch2, long=False, mach=2.0, nez=1.0, croc=1.0, col=True): # les nomades de la Steppe d'Or : fourrure, os, perles
    IV, IV2, FO, FO2 = '#fff6dc', '#d8bc90', '#e8d2a4', '#a8824e'
    def extra(p, C, T, J, z, w):
        r = C.rt; z0 = C.tete
        for k in (-1, 1): p.tube([(k * .080 * r / .25, -r * .84, z0 - .90 * r), (k * .084 * r / .25, -r * .98, z0 - .78 * r), (k * .088 * r / .25, -r * .98, z0 - (.78 - .28 * croc) * r)], [.022 * r / .25 * (.55 + .45 * croc), .023 * r / .25 * (.55 + .45 * croc), .003], IV, bas=IV2, os='tete', n=9, sub=3)
        if col: [p.boule((math.sin(a) * .128 * w * 1.06, -math.cos(a) * .120 * w, z(.585) + .012 * (i % 2)), (.056 * w, .052 * w, .044 * w), (FO, '#f4e4c0')[i % 2], bas=FO2, os='poitrine', sub=2, bruit=.03, freq=9) for i, a in enumerate(q * .4488 for q in range(14))]
        for i, x in enumerate((-.062, -.031, 0, .031, .062)): p.tube([(x * w, -.158 * w, z(.535) - .015 * (2 - abs(i - 2))), (x * w, -.176 * w, z(.505) - .022 * (2 - abs(i - 2)))], [.011 * w, .002], IV if i % 2 == 0 else '#e2583f', bas=IV2, os='poitrine', n=6, sub=1)
        if coiffe == 'aieule': # Oumra : raie au milieu, deux longues tresses blanches, un diademe de corne
            calotte(p, C, cheveux, ch2, r=1.09, avant=.50); [petale(p, C, (k * .06, -.66, .84), (k * .84, -.62, .02), cheveux, .080, .034, ch2, (k * .22, -.30, .20)) for k in (-1, 1)]
            for k in (-1, 1): # une tresse : des boules qui se croisent
                for i in range(9): y = -.10 - .012 * i; p.boule((k * (r * .86 + .012 * (i % 2) + .010 * i), y - r * .22, z0 - r * .30 - i * .062), (.044 - .0018 * i, .040 - .0016 * i, .042), cheveux, bas=ch2, os='tete' if i < 3 else 'poitrine', sub=2)
                p.tour((k * (r * .86 + .09), -.10 - r * .22 - .10, z0 - r * .30 - .60), [(.026, 0), (.032, .010), (.030, .034), (.024, .042)], bord, os='poitrine', n=12)
            p.tour((0, 0, z0 + r * .52), [(r * .99, 0), (r * 1.05, .010), (r * 1.03, .040), (r * .97, .048)], bord, os='tete', n=28, rot=(-.10, 0, 0)); p.boule((0, -r * 1.03, z0 + r * .66), (.030, .016, .034), '#c04fff', os='tete', m='lueur', sub=2)
            for k in (-1, 1): p.tube([(k * r * .80, -r * .20, z0 + r * .72), (k * r * 1.18, -r * .22, z0 + r * .98), (k * r * 1.10, -r * .36, z0 + r * 1.42)], [.034, .026, .003], IV, bas=IV2, os='tete', n=9, sub=4)
        elif coiffe == 'champion': # Tarak : crane rase sur les cotes, longue queue de cheval, une peinture de guerre
            for i in range(6): a = -.55 + i * .30; petale(p, C, (0, a, .92 - .25 * a * a), (0, a + .42, 1.22 - .12 * i), cheveux, .085, .046, ch2, (0, .02, .06))
            p.tour((0, r * .40, z0 + r * 1.02), [(.052, 0), (.062, .012), (.058, .050), (.046, .058)], bord, os='tete', n=14, rot=(-.5, 0, 0)); p.tube([(0, r * .52, z0 + r * 1.16), (0, r * 1.05, z0 + r * 1.36), (.02, r * 1.52, z0 + r * .90), (.03, r * 1.50, z0 + r * .15), (.01, r * 1.36, z0 - r * .45)], [.044, .074, .076, .056, .006], cheveux, bas=ch2, os='tete', n=11, sub=5)
            for x in (-.13, 0, .13): p.tube([(x * r, -r * (.90 - .5 * x * x), z0 + r * .52), (x * r * .8, -r * (1.0 - .5 * x * x), z0 + r * .24)], [(.013, .005), (.004, .004)], '#e2583f', haut=(0, -1, .3), os='tete', n=6, sub=2)
            for k in (-1, 1): p.boule((k * (le + .035), 0, E - .005), (.135, .145, .095), FO, bas=FO2, os='bras_' + 'DxG'[k + 1], sub=3, bruit=.05, freq=6)
            p.tube([(-.13 * w, -.13 * w, z(.57)), (0, -.172 * w, z(.47)), (.13 * w, -.12 * w, z(.36))], [(.030, .010)] * 3, '#6b4030', haut=(0, -1, 0), os=T, n=6, sub=4)
        elif coiffe == 'cuistot': # Bolo : bandeau a pois, grande barbe tressee, tablier et louche
            calotte(p, C, bord, ch2, r=1.07, avant=.52); p.tour((0, 0, z0 + r * .40), [(r * 1.03, 0), (r * 1.09, .012), (r * 1.06, .050), (r * 1.0, .058)], '#fff6e4', os='tete', n=28, rot=(-.10, 0, 0)); [petale(p, C, (k * .16, .92, .30), (k * .62, 1.38, .02), '#fff6e4', .055, .022, '#d8c8a8', (k * .10, .15, .05)) for k in (-1, 1)]
            [petale(p, C, (x, -.76, -.64), (x * 1.35, -1.02, -1.62 + abs(x) * .85), cheveux, .080, .042, ch2, (0, -.20, 0)) for x in (-.62, -.34, 0, .34, .62)]; p.tour((0, -r * .99, z0 - r * 1.52), [(.028, 0), (.036, .008), (.032, .030)], bord, os='tete', n=12)
            p.tube([(0, -.152 * w, z(.545)), (0, -.172 * w, z(.44)), (0, -.206 * w, z(.25))], [(.100, .010), (.118, .012), (.140, .012)], '#fff6e4', bas='#e0ccaa', haut=(0, -1, 0), os=J, n=14); p.bloc((0, -.198 * w, z(.315)), (.13, .022, .065), bord, os='hanches', biseau=.012)
            p.tube([(.05, -.215 * w, z(.300)), (.06, -.220 * w, z(.40))], [.010, .010], '#8a6238', os='hanches', n=6, sub=1); p.boule((.062, -.222 * w, z(.415)), (.030, .018, .034), '#c9d0e6', os='hanches', sub=2)
        elif coiffe == 'gamine': # Yulka : deux macarons, une frange, deux baguettes dans la ceinture (elles manquent)
            calotte(p, C, cheveux, ch2, r=1.09, avant=.52); [petale(p, C, (x, -.62, .82), (x * 1.5 + .06, -1.02, .24 + abs(x) * .16), cheveux, .064, .030, ch2, (0, -.24, .14)) for x in (-.52, -.18, .18, .52)]
            for k in (-1, 1): p.boule((k * r * .80, r * .06, z0 + r * .92), (r * .36, r * .34, r * .34), cheveux, bas=ch2, os='tete', sub=3); p.tour((k * r * .66, r * .04, z0 + r * .72), [(r * .25, 0), (r * .29, .010), (r * .27, .030)], bord, os='tete', n=14, rot=(0, k * .7, 0)); petale(p, C, (k * .82, .30, .95), (k * 1.38, .42, .62), bord, .035, .014, hab2, (k * .10, .05, .10))
            p.boule((0, -.176 * w, z(.46)), (.040, .014, .040), '#ffd76a', os='poitrine', sub=2)
    return gobv(peau, p2, habit, hab2, pant, bord, E=E, le=le, rt=rt, bras_l=bras_l, gros=gros, oreille=.24, mach=mach, nez=nez, long=long, extra=extra)
def oumra(): return orc('#9aae62', '#66783c', '#8e3f58', '#5c2646', '#5a4a54', '#ffc53d', .98, .215, .262, .70, 1.35, 'aieule', '#f6f0e4', '#bcb0c4', long=True, mach=1.7, nez=1.2, croc=.55)
def tarak(): return orc('#6fae52', '#46803a', '#c8612e', '#8a3a24', '#4a3d5e', '#ffe08a', 1.10, .270, .262, .78, 1.65, 'champion', '#4a2a5e', '#2a1640', mach=2.3, nez=1.0, croc=1.15, col=False)
def bolo(): return orc('#84b85a', '#588a3c', '#4a7f9a', '#2f566e', '#6a4a3a', '#e2583f', .92, .290, .270, .64, 1.6, 'cuistot', '#c8642a', '#8a3c1c', mach=2.4, nez=1.6, col=False)
def yulka(): return orc('#a2cc6a', '#72a046', '#e8893a', '#b85a28', '#5a4a80', '#fff0d2', .50, .118, .232, .35, .95, 'gamine', '#7a3a2a', '#4a1e1c', mach=1.0, nez=.8, croc=.4)
def lunin(habit, hab2, pant, bord, E, coiffe, le=.125, rt=.235, long=False, plis=(0, 0), mach=.9, bras_l=.42, gros=.95): # petit peuple de la lune : longues oreilles, museau rose, fourrure de craie
    PE, P2 = '#f1ecff', '#c3b8ea'
    def extra(p, C, T, J, z, w):
        r = C.rt; z0 = C.tete
        for k, pli in zip((-1, 1), plis): # oreilles dressees, ou qui retombent
            Q = [(k * .40, .10, .72), (k * .58, .12, 1.35), (k * .74, .14, 2.05), (k * (.86 + .50 * pli), .10 - .15 * pli, 2.62 - .75 * pli), (k * (.92 + .62 * pli), .06 - .25 * pli, 3.05 - 1.85 * pli)]; A = [(x * r, y * r, z0 + h * r) for x, y, h in Q]
            p.tube(A, [(.040, .030), (.062, .032), (.070, .030), (.056, .026), (.010, .008)], PE, bas=P2, haut=(0, 1, 0), os='tete', n=12, sub=4); p.tube([(x, y - .026, h) for x, y, h in A[1:4]] + [(A[4][0], A[4][1] - .012, A[4][2] + .03)], [(.034, .010), (.044, .012), (.034, .010), (.004, .004)], '#ffb4c8', haut=(0, 1, 0), os='tete', n=9, sub=3)
        for k in (-1, 1): petale(p, C, (k * .10, -.62, .86), (k * .52, -.98, .30), PE, .070, .030, P2, (k * .06, -.22, .16))     # houppe
        petale(p, C, (0, -.50, .95), (-.10, -1.10, .42), PE, .075, .032, P2, (0, -.24, .20)); p.boule((0, .175 * w, z(.36)), (.075, .070, .070), '#ffffff', bas=P2, os='hanches', sub=2, bruit=.012, freq=9)
        if coiffe == 'toque': # Pomme
            p.tour((0, r * .06, z0 + r * .74), [(r * .60, 0), (r * .64, .02), (r * .60, .07), (r * .86, .13), (r * .84, .21), (r * .45, .27), (.01, .28)], '#fffaf0', bas='#e4d8f0', os='tete', n=20); p.tour((0, r * .06, z0 + r * .74), [(r * .62, .002), (r * .66, .012), (r * .64, .05)], '#e8637a', os='tete', n=20)
            p.tube([(0, -.150 * w, z(.545)), (0, -.166 * w, z(.44)), (0, -.196 * w, z(.27))], [(.085, .010), (.100, .012), (.125, .012)], '#fffaf0', bas='#e4d8f0', haut=(0, -1, 0), os=J, n=14); p.bloc((0, -.190 * w, z(.335)), (.10, .02, .055), '#ffd76a', os='hanches', biseau=.01)
        elif coiffe == 'barbe': # Maitre Virgule
            for k in (-1, 1): p.tube([(k * .100 + math.cos(q * .5236) * .066, -r * 1.10 + .014 * abs(math.cos(q * .5236)), z0 - .02 + math.sin(q * .5236) * .066) for q in range(13)], [.009] * 13, '#ffd76a', os='tete', n=6, sub=2)
            p.tube([(-.034, -r * 1.09, z0 - .02), (.034, -r * 1.09, z0 - .02)], [.007, .007], '#ffd76a', os='tete', n=5, sub=1); [petale(p, C, (x, -.80, -.72), (x * 1.5, -.98, -1.75 + abs(x) * .8), '#ffffff', .060, .034, '#cfc8ea', (0, -.18, 0)) for x in (-.46, -.22, 0, .22, .46)]
            p.tour((0, r * .02, z0 + r * .66), [(r * .74, 0), (r * .80, .012), (r * .72, .06), (r * .30, .10), (.01, .105)], habit, bas=hab2, os='tete', n=22); p.boule((0, 0, z0 + r * 1.14), .032, '#ffd76a', os='tete', sub=2)
        elif coiffe == 'bonnet': # Tic et Toc
            p.tour((0, r * .02, z0 + r * .52), [(r * .92, 0), (r * 1.00, .012), (r * .98, .05), (r * .70, .13), (r * .30, .19), (.01, .21)], habit, bas=hab2, os='tete', n=22); p.tour((0, r * .02, z0 + r * .52), [(r * .96, -.004), (r * 1.05, .010), (r * 1.02, .042), (r * .94, .048)], bord, os='tete', n=22); p.boule((0, 0, z0 + r * 1.44), .045, bord, os='tete', sub=2)
            p.bloc((-.12 * w, .14 * w, z(.47)), (.16, .11, .19), '#c9a06a', bas='#8a6238', os='poitrine', biseau=.02); p.tube([(.10 * w, -.13 * w, z(.56)), (-.02, -.165 * w, z(.47)), (-.13 * w, -.12 * w, z(.40))], [(.016, .006)] * 3, '#8a6238', haut=(0, -1, 0), os=T, n=6)
        elif coiffe == 'paille': # Brume
            p.tour((0, r * .05, z0 + r * .62), [(r * 1.50, -.02), (r * 1.55, 0), (r * .92, .035), (r * .84, .10), (r * .55, .15), (.01, .155)], '#ffe6a8', bas='#d8a860', os='tete', n=26, rot=(-.10, 0, 0)); p.tour((0, r * .05, z0 + r * .64), [(r * .94, .03), (r * .97, .04), (r * .90, .075)], bord, os='tete', n=24, rot=(-.10, 0, 0))
            for i in range(5): a = i * 1.257; p.boule((r * .72 + math.cos(a) * .035, -r * .68, z0 + r * .92 + math.sin(a) * .035), (.026, .014, .026), '#ffffff', os='tete', sub=1)
            p.boule((r * .72, -r * .74, z0 + r * .92), .020, '#ffd76a', os='tete', m='lueur', sub=1)
    return gobv(PE, P2, habit, hab2, pant, bord, E=E, le=le, rt=rt, bras_l=bras_l, gros=gros, oreille=0, mach=mach, nez=.42, long=long, extra=extra)
def pomme(): return lunin('#e8637a', '#a83a5e', '#7a5ab0', '#fff3dc', .62, 'toque', le=.135, plis=(.25, 1.0))
def virgule(): return lunin('#4a63b8', '#2f3f80', '#4a4470', '#ffd76a', .58, 'barbe', long=True, plis=(1.0, 1.0), mach=1.2)
def tic(): return lunin('#4f8fe0', '#2f5fa8', '#3a3f70', '#fff3dc', .46, 'bonnet', le=.110, rt=.225, bras_l=.32, plis=(0, .9), gros=.85)
def toc(): return lunin('#e8894a', '#b0552c', '#5a3f60', '#fff3dc', .46, 'bonnet', le=.110, rt=.225, bras_l=.32, plis=(.9, 0), gros=.85)
def brume(): return lunin('#6fb8a8', '#3f7f80', '#5a5296', '#e9d0ff', .68, 'paille', long=True, le=.115, bras_l=.46, plis=(.7, .7))
def loutrin(habit, hab2, pant, bord, E, coiffe, PE='#a4714c', P2='#6b4636', le=.140, rt=.245, long=False, mach=1.7, bras_l=.40, gros=1.05): # petit peuple de la cote : loutres trapues, museau creme, grosse queue plate
    CR = '#fbe9cf'
    def extra(p, C, T, J, z, w):
        r = C.rt; z0 = C.tete
        for k in (-1, 1): # petites oreilles rondes, joues en museau, moustaches
            p.boule((k * r * .80, r * .10, z0 + r * .62), (r * .22, r * .13, r * .22), PE, bas=P2, os='tete', sub=3); p.boule((k * r * .82, r * .04, z0 + r * .62), (r * .13, r * .11, r * .13), '#f0a890', os='tete', sub=2)
            p.boule((k * r * .20, -r * .97, z0 - r * .36), (r * .26, r * .17, r * .19), CR, bas='#e3c6a2', os='tete', sub=3); [p.tube([(k * r * .34, -r * 1.08, z0 - r * (.33 + .08 * j)), (k * r * .70, -r * 1.14, z0 - r * (.27 + .15 * j)), (k * r * .98, -r * 1.02, z0 - r * (.25 + .22 * j))], [.0045, .004, .0015], '#fffaf0', os='tete', n=4, sub=2) for j in range(3)]
        p.boule((0, -r * 1.15, z0 - r * .20), (r * .115, r * .075, r * .080), '#4a2c30', os='tete', sub=2); p.boule((-r * .03, -r * 1.21, z0 - r * .17), (r * .03, r * .015, r * .02), '#ffffff', os='tete', sub=1)
        p.tube([(0, .10 * w, z(.36)), (0, .26 * w, z(.27)), (0, .42 * w, z(.20)), (0, .60 * w, z(.26)), (0, .70 * w, z(.36))], [(.070, .060), (.085, .050), (.088, .038), (.066, .026), (.018, .012)], PE, bas=P2, haut=(0, .3, 1), os='hanches', n=12, sub=4)
        for k in (-1, 0, 1): petale(p, C, (k * .16, -.50, .92), (k * .34, -.98, .52), PE, .070, .030, P2, (k * .03, -.22, .12))
        if coiffe == 'capitaine': # Bouee : casquette, barbe d'ecume, pipe a bulles
            p.tour((0, r * .02, z0 + r * .62), [(r * .84, 0), (r * .88, .02), (r * .84, .07), (r * 1.06, .12), (r * 1.02, .17), (r * .40, .19), (.01, .195)], '#fff8ea', bas='#d8ccb8', os='tete', n=24); p.tour((0, r * .02, z0 + r * .62), [(r * .87, .004), (r * .92, .02), (r * .87, .075)], hab2, os='tete', n=24); p.tube([(-r * .55, -r * .72, z0 + r * .66), (0, -r * 1.20, z0 + r * .58), (r * .55, -r * .72, z0 + r * .66)], [(.03, .010), (.075, .012), (.03, .010)], '#2f2a40', haut=(0, 0, 1), os='tete', n=8, sub=4)
            p.boule((0, -r * .98, z0 + r * .90), (.040, .016, .040), '#ffd76a', os='tete', sub=2); [petale(p, C, (x, -.72, -.62), (x * 1.55, -.96, -1.50 + abs(x) * .75), '#fbf7f0', .066, .036, '#cfc6bc', (0, -.18, 0)) for x in (-.52, -.27, 0, .27, .52)]
            p.tube([(r * .20, -r * 1.10, z0 - r * .52), (r * .50, -r * 1.42, z0 - r * .60)], [.011, .013], '#5f3a2c', os='tete', n=6, sub=1); p.tour((r * .52, -r * 1.45, z0 - r * .64), [(.018, 0), (.032, .02), (.030, .055), (.020, .05)], '#8a4a30', os='tete', n=10)
        elif coiffe == 'plongeuse': # Nacre : lunettes de plongee, perle, filet
            p.tube([(math.cos(a) * r * 1.02, math.sin(a) * r * .98, z0 + r * .60 - .02 * math.sin(a)) for a in (i * math.pi / 10 for i in range(21))], [(.014, .008)] * 21, '#2f3f58', os='tete', n=6, sub=1)
            for k in (-1, 1): p.tour((k * r * .36, -r * .78, z0 + r * .66), [(r * .30, -.02), (r * .33, .03), (r * .26, .045)], '#ffbe4a', bas='#c97a2a', os='tete', n=16, rot=(math.pi / 2 - .5, 0, 0)); p.tour((k * r * .36, -r * .78, z0 + r * .66), [(r * .26, .01), (r * .25, .035), (.004, .042)], '#a9f0f4', os='tete', n=14, rot=(math.pi / 2 - .5, 0, 0), m='lueur')
            [petale(p, C, (x, -.40, .98), (x * 1.8 + .10, -.62, 1.42), PE, .060, .030, P2, (0, -.05, .10)) for x in (-.22, .05, .30)]; p.boule((r * .92, -r * .02, z0 + r * .40), .026, '#fff6ff', os='tete', m='lueur', sub=2)
            p.boule((-.15 * w, .13 * w, z(.36)), (.095, .075, .11), '#d9c79a', bas='#8f7a4c', os='hanches', sub=2, bruit=.012, freq=9); p.boule((-.17 * w, .10 * w, z(.46)), .036, '#ffd2c2', os='hanches', sub=2)
        elif coiffe == 'cire': # Clapot : grand suroit jaune
            p.tour((0, r * .06, z0 + r * .50), [(r * 1.44, -.045), (r * 1.48, -.02), (r * 1.02, .03), (r * .98, .10), (r * .70, .17), (.01, .19)], habit, bas=hab2, os='tete', n=26, rot=(-.16, 0, 0)); p.tour((0, r * .06, z0 + r * .50), [(r * 1.03, .035), (r * 1.06, .05), (r * 1.00, .075)], bord, os='tete', n=24, rot=(-.16, 0, 0))
        elif coiffe == 'gardien': # Sel : bonnet tricote et longue echarpe
            p.tour((0, r * .02, z0 + r * .44), [(r * .97, 0), (r * 1.03, .015), (r * 1.00, .06), (r * .82, .14), (r * .48, .21), (.01, .23)], habit, bas=hab2, os='tete', n=24); p.tour((0, r * .02, z0 + r * .44), [(r * 1.00, -.006), (r * 1.09, .012), (r * 1.06, .050), (r * .98, .056)], bord, os='tete', n=24); p.boule((0, 0, z0 + r * 1.44), .046, bord, os='tete', sub=2)
        if coiffe in ('gardien', 'cire'): p.tube([(math.cos(a) * .135 * w, math.sin(a) * .115 * w, C.cou - .02) for a in (i * math.pi / 8 for i in range(17))], [(.030, .040)] * 17, bord, bas=hab2, os='poitrine', n=8, sub=1); p.tube([(.07, -.12 * w, C.cou - .03), (.10, -.17 * w, z(.46)), (.09, -.19 * w, z(.34))], [(.038, .014), (.042, .014), (.040, .012)], bord, bas=hab2, haut=(0, -1, 0), os=T, n=8, sub=3)
    return gobv(PE, P2, habit, hab2, pant, bord, E=E, le=le, rt=rt, bras_l=bras_l, gros=gros, oreille=0, mach=mach, nez=.35, long=long, extra=extra)
def bouee(): return loutrin('#35507f', '#22335a', '#4a4450', '#ffd76a', .70, 'capitaine', PE='#8d6a58', P2='#5a4240', le=.165, rt=.255, long=True, mach=2.0, gros=1.25)
def nacre(): return loutrin('#2fa39a', '#1d6a70', '#22506a', '#ffbe4a', .66, 'plongeuse', PE='#a9744c', le=.128, bras_l=.44)
def clapot(): return loutrin('#ffc83a', '#e08a24', '#4f7fa8', '#e8574a', .44, 'cire', PE='#bd8558', P2='#80543c', le=.112, rt=.232, bras_l=.30, gros=.9)
def sel(): return loutrin('#c9d6e4', '#8296b4', '#4a5878', '#e2583f', .72, 'gardien', PE='#77646a', P2='#4c4250', le=.122, rt=.232, long=True, bras_l=.46, mach=1.4)
def plumin(habit, hab2, pant, bord, E, coiffe, PE='#8fa8e8', P2='#4f62a8', VE='#fff3dc', BEC='#ffb52e', le=.125, rt=.250, long=False, bras_l=.40, gros=1.0): # petit peuple du ciel : oiseaux couturiers, bec rond, ailes en manches
    def extra(p, C, T, J, z, w):
        r = C.rt; z0 = C.tete
        p.tube([(0, -r * .92, z0 - r * .22), (0, -r * 1.24, z0 - r * .26), (0, -r * 1.44, z0 - r * .40)], [(r * .23, r * .15), (r * .16, r * .11), (.006, .006)], BEC, bas='#d87f1c', haut=(0, 0, 1), os='tete', n=12, sub=4)
        for k in (-1, 1):
            p.boule((k * r * .66, -r * .70, z0 - r * .30), (r * .25, r * .16, r * .19), VE, os='tete', sub=3); p.boule((k * r * .72, -r * .82, z0 - r * .28), (r * .13, r * .06, r * .09), '#ff9ab0', os='tete', sub=2)
            for j in range(3): petale(p, C, (k * .82, .12 + .16 * j, .10 - .10 * j), (k * (1.30 + .05 * j), .42 + .16 * j, .30 - .34 * j), PE, .070, .026, P2, (k * .08, .05, 0))     # joues en plumes
            o = 'bras_' + 'DxG'[k + 1]
            for j in range(4): x = k * (le + .02); p.tube([(x, .05, E - .04 - j * .035), (x + k * .035, .10 + .015 * j, E - .12 - j * .045), (x + k * .02, .13 + .02 * j, E - .22 - j * .050)], [(.050, .022), (.062, .020), (.010, .006)], (PE, P2, VE, bord)[j], haut=(k, 0, 0), os=o, n=9, sub=3)
        for k in (-2, -1, 0, 1, 2): p.tube([(k * .020, .11 * w, z(.34)), (k * .060, .30 * w, z(.32)), (k * .105, .50 * w, z(.44 - .02 * abs(k)))], [(.045, .016), (.055, .014), (.020, .008)], (PE, P2)[k % 2], bas=P2, haut=(0, .3, 1), os='hanches', n=9, sub=3)   # la queue en eventail
        if coiffe == 'pelote': # Bobine : une pelote a epingles pour chapeau, des loupes, un chale
            p.boule((0, r * .05, z0 + r * .92), (r * .72, r * .68, r * .46), '#e8587a', bas='#a8304f', os='tete', sub=3); p.tour((0, r * .05, z0 + r * .66), [(r * .74, 0), (r * .82, .015), (r * .74, .045)], '#ffd98a', os='tete', n=24)
            for i in range(7): a = i * .9; q = V((math.cos(a) * .55, math.sin(a) * .5, .9)).normalized(); b = V((0, r * .05, z0 + r * .92)) + V((q.x * r * .62, q.y * r * .60, q.z * r * .42)); e = b + q * .085; p.tube([tuple(b), tuple(e)], [.005, .005], '#dfe6f0', os='tete', n=5, sub=1); p.boule(tuple(e), .017, ('#ffe27a', '#8fe0ff', '#b8f08a')[i % 3], os='tete', sub=1, m='lueur')
            for k in (-1, 1): p.tube([(k * .104 + math.cos(q * .5236) * .086, -r * 1.06 + .03 * abs(math.cos(q * .5236)), z0 + .005 + math.sin(q * .5236) * .086) for q in range(13)], [.012] * 13, '#c98a3a', os='tete', n=6, sub=2)
            p.tube([(math.cos(a) * .150 * w, math.sin(a) * .130 * w, C.cou - .02) for a in (i * math.pi / 8 for i in range(17))], [(.036, .050)] * 17, bord, bas=hab2, os='poitrine', n=8, sub=1); [p.tube([(k * .05, -.13 * w, C.cou - .04), (k * .10, -.19 * w, z(.40)), (k * .13, -.17 * w, z(.26))], [(.060, .014), (.060, .012), (.006, .006)], bord, bas=hab2, haut=(0, -1, 0), os=T, n=8, sub=3) for k in (-1, 1)]
        elif coiffe == 'facteur': # Ravel : casquette, sacoche qui deborde
            [petale(p, C, (x, .10 - .2 * j, .95), (x * 1.4, .95 - .2 * j, 1.55 - .15 * j), PE, .062, .026, P2, (0, .05, .12)) for j, x in enumerate((0, -.25, .25))]
            p.tour((0, -r * .02, z0 + r * .60), [(r * .88, 0), (r * .92, .02), (r * .86, .08), (r * .60, .125), (.01, .13)], habit, bas=hab2, os='tete', n=24, rot=(.10, 0, 0)); p.tube([(-r * .58, -r * .70, z0 + r * .68), (0, -r * 1.26, z0 + r * .62), (r * .58, -r * .70, z0 + r * .68)], [(.03, .010), (.080, .012), (.03, .010)], hab2, haut=(0, 0, 1), os='tete', n=8, sub=4); p.bloc((0, -r * .90, z0 + r * .86), (.075, .020, .050), '#fff8ea', os='tete', biseau=.008); p.boule((0, -r * .96, z0 + r * .85), .012, '#e8455a', os='tete', sub=1)
            p.bloc((.19 * w, -.02, z(.30)), (.13, .20, .17), '#a86a3c', bas='#6e4026', os='hanches', biseau=.025); p.tube([(.17 * w, -.06, z(.38)), (.02, -.165 * w, z(.52)), (-.12 * w, -.08 * w, z(.66))], [(.018, .006)] * 3, '#6e4026', haut=(0, -1, 0), os=T, n=6)
            for i, (a, b) in enumerate(((-.05, .2), (.02, -.15), (.07, .3))): p.bloc((.19 * w, a, z(.44) + .01 * i), (.012, .10, .10), '#fffaf0', bas='#e8d8c0', os='hanches', biseau=.004, rot=(b, .12 * (i - 1), 0)); p.boule((.198 * w, a, z(.44) + .01 * i), (.004, .014, .014), '#e8455a', os='hanches', sub=1)
        elif coiffe == 'poussin': # Duvet : une houppe en bataille, une echarpe, un fil noue a la taille
            [petale(p, C, (x, y, .92), (x * 2.2, y * 1.6 - .1, 1.45 - abs(x) * .5), PE, .060, .030, P2, (0, 0, .10)) for x, y in ((0, -.2), (-.25, 0), (.25, 0), (.10, .25), (-.12, .22))]
            p.tube([(math.cos(a) * .140 * w, math.sin(a) * .120 * w, C.cou - .015) for a in (i * math.pi / 8 for i in range(17))], [(.032, .042)] * 17, bord, os='poitrine', n=8, sub=1); p.tube([(-.06, .11 * w, C.cou - .02), (-.10, .20 * w, z(.52)), (-.08, .24 * w, z(.36))], [(.036, .012), (.040, .012), (.036, .010)], bord, haut=(0, 1, 0), os=T, n=8, sub=3)
            p.tube([(math.cos(a) * .162 * w, math.sin(a) * .150 * w, z(.30)) for a in (i * math.pi / 8 for i in range(17))], [.014] * 17, '#c9a2ff', os='hanches', n=6, sub=1); p.tube([(.10 * w, .13 * w, z(.30)), (.20 * w, .20 * w, z(.16)), (.24 * w, .30 * w, .02)], [.012] * 3, '#c9a2ff', os='hanches', n=5, sub=3)
    return gobv(PE, P2, habit, hab2, pant, bord, E=E, le=le, rt=rt, bras_l=bras_l, gros=gros, oreille=0, mach=.5, nez=.05, long=long, extra=extra)
def bobine(): return plumin('#7a5ab8', '#4a3580', '#5a4a70', '#ffd98a', .60, 'pelote', PE='#b79ad8', P2='#6f528f', VE='#fff3e4', le=.140, rt=.262, long=True, gros=1.2)
def ravel(): return plumin('#2f6fd0', '#1c3f86', '#3a4468', '#ffd04a', .76, 'facteur', PE='#6fb0f0', P2='#2f5fb0', le=.118, bras_l=.48, gros=.92)
def duvet(): return plumin('#5cc4a0', '#2f8a78', '#8a6a4a', '#ff7a5a', .42, 'poussin', PE='#ffe27a', P2='#f0a83a', VE='#fffbe4', le=.112, rt=.240, bras_l=.28, gros=.95)
def gribouille(): # le maire de Raturville : du papier, des lavis, jamais deux fois le meme chapeau
    return elfe('#fbf3e2', '#8a7fb8', '#5a5088', '#f4e8d0', '#c8b0d8', '#ffffff', '#8f86b8', '#5a5278', '#ff7a5a', H=.64, E=1.00, le=.142, rt=.236, bras_l=.45, coiffe='court', oreille=.05, mach=.5, gros=1.1, cap=('#ff9a6a', '#c85a4a'), ceint='#5ab48a')
def ebauche(): # chevaliere : une moitie d'armure coloriee, l'autre au crayon
    C, p = elfe('#fbe6d2', '#ff8a4a', '#c0502c', '#8fb0f0', '#4f6ac0', '#f4f0ff', '#b8b0d0', '#6a6a98', '#ffd76a', H=.76, E=1.16, le=.145, bras_l=.48, coiffe='chignon', epaul='#dfe6f6', oreille=.05, mach=.3, ceint='#6a5a9a')
    p.tour((0, 0, .90), [(.150, 0), (.156, .06), (.150, .16), (.120, .21)], '#e6ecfa', bas='#9aa4d0', os='poitrine', n=24, ech=(1.05, .92)); [p.tube([(x, -.150, .93), (x + .02, -.152, 1.07)], [.006, .004], '#5a5278', os='poitrine', n=5, sub=1) for x in (.02, .05, .08, .11)]; return C, p
def pate(): # une tache d'encre tres polie
    def extra(p, C, T, J, z, w):
        r = C.rt; z0 = C.tete; E1, E2 = '#4a3a9a', '#2a1c66'
        p.tour((0, 0, z0), [(r * 1.02, -r * .10), (r * 1.13, r * .10), (r * 1.10, r * .55), (r * .80, r * .98), (r * .30, r * 1.24), (.01, r * 1.62)], E1, bas=E2, os='tete', n=26, rot=(-.42, 0, 0))   # la goutte
        for i in range(7): a = .5 + i * .45; p.boule((math.cos(a) * r * 1.02, math.sin(a) * r * .95 + .02, z0 - r * (.10 + .22 * (i % 2))), (r * .20, r * .18, r * (.30 + .14 * (i % 3))), E1, bas=E2, os='tete', sub=2)
        p.tube([(-r * .55, -r * .72, z0 + r * .95), (-r * .30, -r * .60, z0 + r * 1.22)], [(.030, .012), (.012, .006)], '#c8c0ff', os='tete', n=7, sub=2)
        p.tube([(math.cos(a) * .150 * w, math.sin(a) * .130 * w, C.cou - .01) for a in (i * math.pi / 8 for i in range(17))], [(.026, .036)] * 17, '#fff3dc', os='poitrine', n=8, sub=1); [p.boule((k * .055, -.150 * w, C.cou - .015), (.055, .026, .038), '#fff3dc', bas='#d8c8b0', os='poitrine', sub=2) for k in (-1, 1)]
    return gobv('#6a5ac8', '#3a2a88', '#4a3a9a', '#2a1c66', '#33246e', '#8f80e8', E=.46, le=.128, rt=.262, bras_l=.30, gros=1.2, oreille=0, mach=.6, nez=.02, extra=extra)
def sorel(): # seize ans, bibliothecaire de la lune
    return elfe('#f6dcd2', '#eeecff', '#a49ddc', '#35407f', '#1f2654', '#f7f4ff', '#565a90', '#4a3f6a', '#ffd76a', H=.68, E=1.06, le=.132, rt=.232, bras_l=.45, coiffe='court', cap=('#5a63b8', '#2f3674'), oreille=.12, mach=.40, ceint='#ffd76a')
def papi(): # le grand-pere : une page arrachee, cinquante ans de colle
    C, p = elfe('#f3c6a4', '#efeaf2', '#aaa2b8', '#7a5a48', '#523a30', '#f3ead6', '#5a5470', '#6b4438', '#d9a066', H=.66, E=1.05, le=.150, rt=.228, bras_l=.45, coiffe='court', oreille=.05, mach=.8, gros=1.1, tablier='#c98a5a', ceint='#6b4438'); r = C.rt; z = C.tete
    for x, l, zz in ((-.60, .070, -1.12), (.60, .070, -1.12), (-.30, .078, -1.34), (.30, .078, -1.34), (0, .084, -1.46)): petale(p, C, (x, -.52 - .34 * (1 - abs(x)), -.52 - .36 * (1 - abs(x))), (x * .70, -.94, zz), '#f7f3fa', l, .036, '#aaa2b8', (x * .14, -.20, .04))
    for k in (-1, 1): petale(p, C, (k * .03, -.99, -.62), (k * .52, -.92, -.82), '#ffffff', .032, .026, '#aaa2b8', (k * .10, -.08, .05)); p.tube([(k * .088 + math.cos(a) * .058, -r * 1.06 + .02 * abs(math.cos(a)), z - .058 + math.sin(a) * .054) for a in (i * math.pi / 8 for i in range(17))], [.0065] * 17, '#d9a83a', os='tete', n=6)
    p.tube([(-.03, -r * 1.10, z - .05), (.03, -r * 1.10, z - .05)], [.006] * 2, '#d9a83a', os='tete', n=6); return C, p
# --------------------------------------------------------------- les poses. bras : (avant, ecart, tourne) ; avant-bras : pli ; jambes : (avant, ecart) ; genou : pli
def poser(o, C, d):
    pb = o.pose.bones
    def met(b, M): R0 = o.data.bones[b].matrix_local.to_3x3(); q = (R0.inverted() @ M @ R0).to_quaternion(); q0 = pb[b].rotation_quaternion; pb[b].rotation_quaternion = q if q.dot(q0) >= 0 else -q
    X, Y, Z = (lambda a: Matrix.Rotation(R(a), 3, 'X')), (lambda a: Matrix.Rotation(R(a), 3, 'Y')), (lambda a: Matrix.Rotation(R(a), 3, 'Z'))
    for b in ('hanches', 'torse', 'poitrine', 'tete'): pe, to, inc = d.get(b, (0, 0, 0)); met(b, Z(to) @ X(pe) @ Y(inc))   # pe > 0 : penche en avant
    for b in ('traine1', 'traine2'): met(b, X(-d.get(b, 8)) @ Y(d.get(b + 'x', 0)))   # se souleve vers l'arriere
    for c, k in (('G', 1), ('D', -1)):
        a, e, t = d.get('bras_' + c, (0, 0, 0)); met('bras_' + c, Z(t) @ X(-a) @ Y(-k * e)); v = d.get('avant_' + c, 10); v = v if isinstance(v, tuple) else (v, 0); met('avant_' + c, X(-v[0]) @ Z(v[1])); mx = d.get('main_' + c, (0, 0, 0)); met('main_' + c, X(-mx[0]) @ Y(mx[1]) @ Z(mx[2]))
        a, e = d.get('cuisse_' + c, (0, 0)); met('cuisse_' + c, X(-a) @ Y(-k * e)); met('tibia_' + c, X(d.get('tibia_' + c, 0))); met('pied_' + c, X(d.get('pied_' + c, 0)))
    l = d.get('pos', (0, 0, 0)); e = C.hanche / .62; pb['hanches'].location = o.data.bones['hanches'].matrix_local.to_3x3().inverted() @ (V(l) * e); r = d.get('racine', 0); pb['racine'].rotation_mode = 'QUATERNION'; R0 = o.data.bones['racine'].matrix_local.to_3x3(); pb['racine'].rotation_quaternion = (R0.inverted() @ X(r) @ R0).to_quaternion(); pb['racine'].location = R0.inverted() @ ((V((0, 0, .34)) - X(r) @ V((0, 0, .42)) + V((0, 0, .08 * (r % 360 == 0)))) * e if r > 0 else V((0, 0, .13 if r else 0)))
def P(base=None, **k): d = dict(base or {}); d.update(k); return d
REPOS = dict(bras_G=(4, -10, 0), bras_D=(12, -4, 0), avant_G=22, avant_D=38, cuisse_G=(6, 4), cuisse_D=(-6, 4), tibia_G=8, tibia_D=8, main_D=(-20, 0, 0))
def course(f, q, pen): # f : phase 0..1
    s = math.sin(f * 2 * math.pi); c = math.cos(f * 2 * math.pi); g = lambda s, c: (max(0, -c) * 78 * q + 14)
    return dict(hanches=(pen, s * 9 * q, 0), torse=(pen * .5, -s * 10 * q, 0), poitrine=(0, -s * 8 * q, 0), tete=(-pen * 1.2, s * 6 * q, 0), bras_G=(-s * 58 * q, 8, 0), bras_D=(s * 58 * q, 8, 0), avant_G=70 * q + 15, avant_D=62 * q + 15, cuisse_G=(s * 52 * q + 8, 2), cuisse_D=(-s * 52 * q + 8, 2), tibia_G=g(s, c), tibia_D=g(-s, -c), pied_G=-s * 18 * q, pied_D=s * 18 * q, pos=(0, 0, .035 * q * math.cos(f * 4 * math.pi) - .02), traine1=42 * q + 6 * s, traine2=20 * q + 14 * math.sin(f * 4 * math.pi), traine1x=8 * s, traine2x=14 * c)
GARDE = dict(hanches=(6, -22, 0), torse=(6, -10, 0), tete=(-8, 30, 0), bras_G=(38, 10, 0), avant_G=68, bras_D=(20, 16, 0), avant_D=62, cuisse_G=(30, 6), cuisse_D=(-20, 10), tibia_G=34, tibia_D=30, pied_D=-10, pos=(0, 0, -.06))
FENTE = dict(cuisse_G=(48, 6), tibia_G=46, cuisse_D=(-38, 8), tibia_D=22, pos=(0, -.06, -.11), traine1=46, traine2=26)
ACT = {
 'repos': (True, [(0, REPOS), (22, P(REPOS, torse=(3, 0, 0), poitrine=(-3, 0, 0), bras_G=(2, -7, 0), bras_D=(10, -1, 0), pos=(0, 0, -.012), traine1=12, traine2=4)), (44, REPOS)]),
 'marche': (True, [(i * 3, course(i / 8, .55, 3)) for i in range(9)]), 'course': (True, [(i * 2, course(i / 8, 1, 14)) for i in range(9)]),
 'garde': (True, [(0, GARDE), (14, P(GARDE, pos=(0, 0, -.08), bras_D=(24, 18, 0), traine1=14)), (28, GARDE)]),
 'saut': (False, [(0, P(GARDE, pos=(0, 0, -.14), cuisse_G=(50, 4), cuisse_D=(40, 4), tibia_G=80, tibia_D=80, bras_G=(-40, 20, 0), bras_D=(-40, 20, 0))), (4, dict(hanches=(4, 0, 0), bras_G=(130, 30, 0), bras_D=(60, 50, 0), avant_G=20, cuisse_G=(60, 4), tibia_G=70, cuisse_D=(-20, 4), tibia_D=20, tete=(-14, 0, 0), traine1=4, traine2=0)), (12, dict(hanches=(8, 0, 0), bras_G=(70, 60, 0), bras_D=(40, 62, 0), avant_G=30, cuisse_G=(48, 6), tibia_G=60, cuisse_D=(-10, 6), tibia_D=40, traine1=50, traine2=30))]),
 'chute': (True, [(0, dict(hanches=(10, 0, 0), bras_G=(40, 95, 0), bras_D=(30, 90, 0), avant_G=30, avant_D=30, cuisse_G=(40, 8), tibia_G=56, cuisse_D=(6, 8), tibia_D=44, traine1=110, traine2=20)), (6, dict(hanches=(10, 0, 0), bras_G=(40, 108, 0), bras_D=(30, 104, 0), avant_G=30, avant_D=30, cuisse_G=(36, 8), tibia_G=50, cuisse_D=(10, 8), tibia_D=50, traine1=122, traine2=-10)), (12, dict(hanches=(10, 0, 0), bras_G=(40, 95, 0), bras_D=(30, 90, 0), avant_G=30, avant_D=30, cuisse_G=(40, 8), tibia_G=56, cuisse_D=(6, 8), tibia_D=44, traine1=110, traine2=20))]),
 'coup1': (False, [(0, P(FENTE, hanches=(6, -30, 0), torse=(4, -26, 0), poitrine=(0, -20, 0), tete=(0, 60, 0), bras_D=(78, 20, -70), avant_D=50, bras_G=(30, 20, 0), avant_G=60)), (3, P(FENTE, hanches=(10, -8, 0), torse=(6, 0, 0), poitrine=(0, 6, 0), tete=(-6, 5, 0), bras_D=(84, 6, 0), avant_D=8, bras_G=(0, 40, 0), avant_G=50)), (6, P(FENTE, hanches=(12, 26, 0), torse=(6, 24, 0), poitrine=(0, 18, 0), tete=(-6, -55, 0), bras_D=(80, 0, 62), avant_D=16, bras_G=(-50, 30, 0), avant_G=50)), (13, P(FENTE, hanches=(10, 24, 0), torse=(5, 20, 0), poitrine=(0, 14, 0), tete=(-6, -46, 0), bras_D=(66, 0, 66), avant_D=30, bras_G=(-40, 26, 0), avant_G=50))]),
 'coup2': (False, [(0, P(FENTE, hanches=(10, 28, 0), torse=(5, 26, 0), poitrine=(0, 18, 0), tete=(-6, -58, 0), bras_D=(76, 0, 75), avant_D=60, bras_G=(-40, 26, 0))), (3, P(FENTE, hanches=(10, 4, 0), torse=(4, 0, 0), tete=(-6, 0, 0), bras_D=(92, 8, 0), avant_D=8, bras_G=(20, 40, 0))), (6, P(FENTE, hanches=(8, -26, 0), torse=(0, -26, 0), poitrine=(0, -18, 0), tete=(-4, 58, 0), bras_D=(104, 24, -62), avant_D=8, bras_G=(40, 40, 0), avant_G=40)), (13, P(FENTE, hanches=(8, -24, 0), torse=(0, -20, 0), poitrine=(0, -14, 0), tete=(-4, 50, 0), bras_D=(80, 24, -58), avant_D=26, bras_G=(36, 34, 0), avant_G=50))]),
 'coup3': (False, [(0, P(GARDE, torse=(-14, 0, 0), poitrine=(-10, 0, 0), bras_D=(165, 10, 0), avant_D=70, bras_G=(150, 6, 0), avant_G=76, pos=(0, .03, .02), tete=(6, 10, 0))), (4, P(FENTE, hanches=(16, 0, 0), torse=(16, 0, 0), poitrine=(8, 0, 0), bras_D=(92, 0, 10), avant_D=6, bras_G=(84, 0, -22), avant_G=26, tete=(-24, 0, 0))), (7, P(FENTE, hanches=(26, 0, 0), torse=(24, 0, 0), poitrine=(12, 0, 0), bras_D=(48, 0, 14), avant_D=6, bras_G=(44, 0, -24), avant_G=26, tete=(-40, 0, 0), pos=(0, -.10, -.17))), (17, P(FENTE, hanches=(22, 0, 0), torse=(18, 0, 0), poitrine=(8, 0, 0), bras_D=(46, 0, 14), avant_D=10, bras_G=(40, 0, -20), avant_G=30, tete=(-34, 0, 0), pos=(0, -.09, -.16)))]),
 'lourd': (False, [(0, P(GARDE, hanches=(0, -50, 0), torse=(-6, -34, 0), poitrine=(0, -26, 0), tete=(0, 88, 0), bras_D=(60, 60, -80), avant_D=20, bras_G=(60, 0, -40), avant_G=80, pos=(0, .04, -.10))), (9, P(GARDE, hanches=(0, -58, 0), torse=(-8, -38, 0), poitrine=(0, -30, 0), tete=(0, 92, 0), bras_D=(66, 66, -86), avant_D=16, bras_G=(64, 0, -44), avant_G=80, pos=(0, .05, -.12))), (12, P(FENTE, hanches=(14, 20, 0), torse=(10, 10, 0), bras_D=(88, 10, 0), avant_D=4, bras_G=(20, 70, 0), tete=(-10, -20, 0))), (15, P(FENTE, hanches=(16, 74, 0), torse=(10, 36, 0), poitrine=(0, 26, 0), tete=(-8, -90, 0), bras_D=(80, 20, 70), avant_D=8, bras_G=(-60, 50, 0), avant_G=30, pos=(0, -.10, -.15))), (25, P(FENTE, hanches=(14, 66, 0), torse=(8, 30, 0), poitrine=(0, 20, 0), tete=(-8, -80, 0), bras_D=(66, 16, 66), avant_D=24, bras_G=(-50, 44, 0), avant_G=40, pos=(0, -.09, -.13)))]),
 'roule': (False, [(i * 3, dict(racine=i * 60 if i < 6 else 360, hanches=(30, 0, 0), torse=(34, 0, 0), poitrine=(20, 0, 0), tete=(36, 0, 0), bras_G=(70, 0, -20), bras_D=(70, 0, 20), avant_G=80, avant_D=80, cuisse_G=(100, 6), cuisse_D=(92, 6), tibia_G=110, tibia_D=110, pos=(0, 0, -.22), traine1=30)) for i in range(7)] + [(23, GARDE)]),
 'lancer': (False, [(0, P(GARDE, bras_G=(50, 40, 20), avant_G=100, torse=(0, -24, 0), tete=(0, 40, 0))), (5, P(FENTE, torse=(4, 26, 0), hanches=(4, 14, 0), tete=(-4, -36, 0), bras_G=(96, 0, -30), avant_G=4, bras_D=(-20, 40, 0), avant_D=40, main_G=(-50, 0, 0))), (16, P(FENTE, torse=(4, 24, 0), hanches=(4, 14, 0), tete=(-4, -34, 0), bras_G=(92, 0, -28), avant_G=8, bras_D=(-16, 36, 0), avant_D=40, main_G=(-50, 0, 0)))]),
 'touche': (False, [(0, REPOS), (3, dict(hanches=(-14, 0, 0), torse=(-16, 10, 0), poitrine=(-10, 8, 0), tete=(26, 0, 0), bras_G=(50, 40, 0), bras_D=(40, 50, 0), avant_G=60, avant_D=50, cuisse_G=(34, 6), cuisse_D=(-10, 8), tibia_G=30, tibia_D=40, pos=(0, .05, -.05), traine1=-20)), (12, GARDE)]),
 'ko': (False, [(0, REPOS), (5, dict(hanches=(-20, 0, 0), torse=(-20, 0, 0), tete=(-10, 0, 0), bras_G=(60, 60, 0), bras_D=(60, 60, 0), cuisse_G=(40, 8), tibia_G=70, tibia_D=60, pos=(0, .06, -.16))), (13, dict(racine=-86, hanches=(0, 0, 0), tete=(-8, 20, 0), bras_G=(20, 70, 0), bras_D=(10, 80, 0), avant_G=20, cuisse_G=(20, 12), tibia_G=40, cuisse_D=(4, 14), pos=(0, .0, -.30))), (40, dict(racine=-86, hanches=(0, 0, 0), tete=(-8, 20, 0), bras_G=(20, 72, 0), bras_D=(10, 82, 0), avant_G=20, cuisse_G=(20, 12), tibia_G=40, cuisse_D=(4, 14), pos=(0, .0, -.30)))]),
 'parle': (True, [(0, REPOS), (10, P(REPOS, torse=(3, 6, 0), tete=(6, 0, 4), bras_G=(38, 14, 0), avant_G=78, main_G=(-30, 0, 0))), (20, P(REPOS, torse=(0, -4, 0), tete=(-4, 0, -4), bras_G=(30, 22, 0), avant_G=66, main_G=(-40, 0, 0))), (32, P(REPOS, torse=(2, 4, 0), tete=(4, 0, 3), bras_G=(40, 12, 0), avant_G=84)), (44, REPOS)]),
 'joie': (True, [(0, P(REPOS, pos=(0, 0, -.08), cuisse_G=(30, 6), cuisse_D=(30, 6), tibia_G=56, tibia_D=56, bras_G=(20, 20, 0), bras_D=(20, 20, 0))), (6, dict(bras_G=(170, 24, 0), bras_D=(170, 24, 0), avant_G=10, avant_D=10, tete=(-12, 0, 0), pos=(0, 0, .16), cuisse_G=(20, 10), tibia_G=50, traine1=70)), (12, P(REPOS, pos=(0, 0, -.08), cuisse_G=(30, 6), cuisse_D=(30, 6), tibia_G=56, tibia_D=56, bras_G=(20, 20, 0), bras_D=(20, 20, 0)))]),
 'arc': (False, [(0, GARDE), (7, dict(hanches=(0, -50, 0), torse=(0, -14, 0), tete=(0, 62, 0), bras_G=(90, 10, 62), avant_G=4, bras_D=(86, 40, 20), avant_D=(120, 0), cuisse_G=(18, 8), cuisse_D=(-16, 10), tibia_D=10, pos=(0, 0, -.03))), (15, dict(hanches=(0, -52, 0), torse=(0, -16, 0), tete=(0, 64, 0), bras_G=(90, 10, 64), avant_G=2, bras_D=(88, 56, -20), avant_D=(132, 0), cuisse_G=(18, 8), cuisse_D=(-16, 10), tibia_D=10, pos=(0, 0, -.03))), (17, dict(hanches=(0, -52, 0), torse=(-4, -18, 0), tete=(0, 64, 0), bras_G=(94, 10, 64), avant_G=2, bras_D=(80, 80, -60), avant_D=(70, 0), cuisse_G=(18, 8), cuisse_D=(-16, 10), tibia_D=10, pos=(0, 0, -.03))), (26, GARDE)]),
 'elan': (False, [(0, P(GARDE, torse=(-16, -20, 0), bras_D=(150, 40, -20), avant_D=60, bras_G=(60, 30, 0), pos=(0, .04, -.04))), (14, P(GARDE, torse=(-22, -26, 0), poitrine=(-8, 0, 0), bras_D=(172, 40, -24), avant_D=76, bras_G=(70, 34, 0), pos=(0, .06, -.06), tete=(10, 30, 0)))]),
}
def animer(o, C):
    o.animation_data_create()
    for n, (boucle, clefs) in ACT.items():
        a = bpy.data.actions.new(n); a.use_fake_user = True; o.animation_data.action = a
        for b in o.pose.bones: b.rotation_mode = 'QUATERNION'; b.rotation_quaternion = (1, 0, 0, 0)
        for f, d in clefs:
            poser(o, C, d)
            if C.pose_sol and not d.get('racine'): # les semelles ne passent pas sous le sol
                bpy.context.view_layer.update(); bas = 0
                for c in 'GD': q = o.pose.bones['pied_' + c]; z = C.j['pied_' + c][2]; M = q.matrix @ q.bone.matrix_local.inverted(); bas = min(bas, *((M @ V((C.j['pied_' + c][0], y, 0))).z for y in (.09, -.045, -.18)))
                o.pose.bones['hanches'].location += o.data.bones['hanches'].matrix_local.to_3x3().inverted() @ V((0, 0, -bas))
            for b in o.pose.bones: b.keyframe_insert('rotation_quaternion', frame=f)
            for b in ('hanches', 'racine'): o.pose.bones[b].keyframe_insert('location', frame=f)
    o.animation_data.action = bpy.data.actions['repos']
for f in (haru, haru_b, haru_c, haru_d, haru_e, haru_f, haru_g, papi, nilwen, dagna, gobelin, pik, orwen, tilia, elowen, fenn, torvald, mirza, pepin, ambrine, mamie, babiole, grumo, poisse, ourlet, zita, oumra, tarak, bolo, yulka, pomme, virgule, tic, toc, brume, sorel, bouee, nacre, clapot, sel, bobine, ravel, duvet, gribouille, ebauche, pate):
    if SEULS and f.__name__ not in SEULS: continue
    vider(); C, p = f(); p.normales = {}; o = squelette(C); maille(p, o); animer(o, C); sortir(f.__name__, True)
