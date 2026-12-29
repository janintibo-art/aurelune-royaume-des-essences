# Boite a outils commune : formes simples colorees sommet par sommet, poids d'os, squelette et poses
import bpy, bmesh, sys, math, random
from mathutils import Vector, Matrix, Euler, noise
V = Vector
ARGS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['.']
SORTIE = ARGS[0]; SEULS = ARGS[1:]
def lin(h):
    if isinstance(h, tuple): return h
    h = h.lstrip('#'); return tuple(x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)))
def mix(a, b, t): t = max(0, min(1, t)); return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))
class Piece:
    def __init__(s, nom='corps', pivot=(0, 0, 0)):
        s.nom, s.pivot, s.bm = nom, V(pivot), bmesh.new(); s.col = s.bm.verts.layers.float_color.new('Col'); s.df = s.bm.verts.layers.deform.verify(); s.uv = s.bm.loops.layers.uv.new('UVMap'); s.mats = ['toon']; s.os = []; s.defaut = None
    def mi(s, m):
        if m not in s.mats: s.mats.append(m)
        return s.mats.index(m)
    def fin(s, vs, col, bas=None, bruit=0, freq=2.0, mat=None, os=None, m='toon', nuance=.05, z01=None):
        if mat is not None: bmesh.ops.transform(s.bm, matrix=mat, verts=vs)
        s.bm.normal_update()
        if bruit:
            for v, d in [(v, v.normal * noise.noise(v.co * freq + V((7, 3, 1))) * bruit) for v in vs]: v.co += d
        c1, c2 = lin(col), lin(bas) if bas else None; zs = [v.co.z for v in vs]; z0, z1 = z01 or (min(zs), max(zs)); os = os or s.defaut
        for v in vs:
            c = mix(c2, c1, (v.co.z - z0) / max(z1 - z0, 1e-5)) if c2 else c1
            k = 1 + nuance * noise.noise(v.co * 3.1); v[s.col] = (c[0] * k, c[1] * k, c[2] * k, 1)
            if os:
                w = os(v.co) if callable(os) else {os: 1.0}
                for b, p in w.items():
                    if p > .001:
                        if b not in s.os: s.os.append(b)
                        v[s.df][s.os.index(b)] = p
        i = s.mi(m)
        if i:
            for f in {f for v in vs for f in v.link_faces}: f.material_index = i
        return vs
    def boule(s, p, r, col, rot=(0, 0, 0), sub=3, **k):
        if not isinstance(r, tuple): r = (r, r, r)
        return s.fin(bmesh.ops.create_icosphere(s.bm, subdivisions=sub, radius=1)['verts'], col, mat=Matrix.LocRotScale(V(p), Euler(rot), V(r)), **k)
    def tube(s, pts, rs, col, n=10, haut=(0, 0, 1), sub=4, **k):
        P = [V(p) for p in pts]; R = [r if isinstance(r, tuple) else (r, r) for r in rs]; A, B = [], []
        for i in range(len(P) - 1):
            p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, len(P) - 1)]
            for j in range(sub):
                t = j / sub; A.append(.5 * (2 * p1 + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3)); B.append(tuple(R[i][q] + (R[i + 1][q] - R[i][q]) * t for q in (0, 1)))
        A.append(P[-1]); B.append(R[-1])
        for bout in (0, -1):
            d = (A[0] - A[1]).normalized() if bout == 0 else (A[-1] - A[-2]).normalized(); r = B[bout]; m = min(r); base = A[bout].copy()
            for f, g in ((.5, .85), (.85, .5)):
                x = base + d * m * f; y = (r[0] * g, r[1] * g)
                if bout == 0: A.insert(0, x); B.insert(0, y)
                else: A.append(x); B.append(y)
        rings, vs = [], []; h = V(haut); av = None
        for i, p in enumerate(A):
            t = (A[min(i + 1, len(A) - 1)] - A[max(i - 1, 0)]).normalized(); x = t.cross(h)
            if av is not None and (x.length < .45 or tuple(haut) == (0, 0, 1)): x = av - t * av.dot(t)   # le repere suit le tuyau sans se retourner
            if x.length < .05: x = t.cross(V((1, 0, 0)))
            x.normalize(); x = -x if av is not None and x.dot(av) < 0 else x; av = x.copy(); y = x.cross(t); ring = [s.bm.verts.new(p + x * math.cos(a) * B[i][0] + y * math.sin(a) * B[i][1]) for a in (2 * math.pi * q / n for q in range(n))]; rings.append(ring); vs += ring
        for a, b in zip(rings, rings[1:]):
            for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
        s.bm.faces.new(rings[0][::-1]); s.bm.faces.new(rings[-1]); return s.fin(vs, col, **k)
    def tour(s, p, prof, col, rot=(0, 0, 0), n=20, ech=(1, 1), carre=0, **k): # profil tourne ; ech ecrase en x, y ; carre : nombre de pans vifs
        rings, vs = [], []
        for r, z in prof:
            ring = [s.bm.verts.new((math.cos(a) * r * ech[0], math.sin(a) * r * ech[1], z)) for a in (2 * math.pi * (q + (.5 if carre else 0)) / n for q in range(n))]; rings.append(ring); vs += ring
        for a, b in zip(rings, rings[1:]):
            for q in range(n): s.bm.faces.new((a[q], a[(q + 1) % n], b[(q + 1) % n], b[q]))
        for rg, z, inv in ((rings[0], prof[0][1], True), (rings[-1], prof[-1][1], False)):
            c = s.bm.verts.new((0, 0, z)); vs.append(c)
            for q in range(n): f = (rg[q], rg[(q + 1) % n], c); s.bm.faces.new(f[::-1] if inv else f)
        return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), **k)
    def cyl(s, p, r1, r2, h, col, rot=(0, 0, 0), n=20, b=.03, **k): return s.tour(p, [(max(r1 - b, .001), 0), (r1, b), ((r1 + r2) / 2, h / 2), (r2, h - b), (max(r2 - b, .001), h)], col, rot, n, **k)
    def bloc(s, p, t, col, rot=(0, 0, 0), biseau=.05, cuts=3, **k):
        n0 = len(s.bm.verts); vs = bmesh.ops.create_cube(s.bm, size=2)['verts']; es = list({e for v in vs for e in v.link_edges}); bmesh.ops.subdivide_edges(s.bm, edges=es, cuts=cuts, use_grid_fill=True) if cuts else None; s.bm.verts.ensure_lookup_table(); vs = list(s.bm.verts)[n0:]
        T = V(t) / 2; b = min(biseau, min(T) * .98)
        for v in vs:
            q = V([(math.copysign(1, v.co[i]) * (T[i] - b * .3) if abs(v.co[i]) > .99 else math.copysign(min(abs(v.co[i]) * T[i] * 1.0 + 0, T[i]), v.co[i])) for i in range(3)])
            q = V([v.co[i] * T[i] if abs(v.co[i]) > .99 else math.copysign(T[i] - b, v.co[i]) if abs(v.co[i]) > .4 else v.co[i] * T[i] for i in range(3)]); n = V([max(-(T[i] - b), min(T[i] - b, q[i])) for i in range(3)]); d = q - n; v.co = n + d.normalized() * b if d.length > 1e-6 else q
        return s.fin(vs, col, mat=Matrix.LocRotScale(V(p), Euler(rot), V((1, 1, 1))), **k)
    def cartes(s, c, r, n, t, col, bas=None, gr=1, centre=None, zmin=-.55, **k): # feuillage : petits panneaux autour d'une boule, normales de la boule
        g = random.Random(gr); c = V(c); r = V(r if isinstance(r, tuple) else (r, r, r)); L = []; ce = V(centre) if centre else c; nor = []
        for i in range(n):
            z = 1 - 2 * (i + .5) / n; a = i * 2.39996 + g.random() * .5
            if z < zmin: continue
            d = V((math.cos(a) * math.sqrt(1 - z * z), math.sin(a) * math.sqrt(1 - z * z), z)); p = c + V([d[q] * r[q] for q in range(3)]) * g.uniform(.86, 1.06)
            nn = (d + V((g.uniform(-.5, .5), g.uniform(-.5, .5), g.uniform(-.3, .5)))).normalized(); x = nn.cross(V((0, 0, 1))); x = x.normalized() if x.length > .01 else V((1, 0, 0)); y = nn.cross(x).normalized(); an = g.random() * 6.28; x, y = x * math.cos(an) + y * math.sin(an), y * math.cos(an) - x * math.sin(an); e = t * g.uniform(.75, 1.25)
            q = [s.bm.verts.new(p + x * u * e + y * w * e) for u, w in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; f = s.bm.faces.new(q); L += q
            for l, uv in zip(f.loops, ((0, 0), (1, 0), (1, 1), (0, 1))): l[s.uv].uv = uv
            for v in q: s.normales[v] = ((v.co - ce).normalized() + d * .6).normalized()
        return s.fin(L, col, bas, m='feuille', nuance=.12, **k)
    normales = {}
OS = [('hanches', None, 'h'), ('torse', 'hanches', 'v'), ('poitrine', 'torse', 'v'), ('tete', 'poitrine', 'v')]
def maille(p, squelette=None):
    keep = dict(p.normales); bmesh.ops.recalc_face_normals(p.bm, faces=[f for f in p.bm.faces if p.mats[f.material_index] != 'feuille']); p.bm.verts.index_update(); nor = {v.index: n for v, n in keep.items() if v.is_valid and v in p.bm.verts} if keep else {}
    bmesh.ops.translate(p.bm, vec=-p.pivot, verts=p.bm.verts)
    for f in p.bm.faces: f.smooth = True
    me = bpy.data.meshes.new(p.nom); p.bm.to_mesh(me); p.bm.free(); p.normales = {}
    for m in p.mats: me.materials.append(bpy.data.materials.get(m) or bpy.data.materials.new(m))
    me.color_attributes.active_color = me.color_attributes['Col']; me.color_attributes.render_color_index = me.color_attributes.find('Col')
    if nor: base = [v.normal.copy() for v in me.vertices]; me.normals_split_custom_set_from_vertices([nor.get(i, base[i]) for i in range(len(base))])
    o = bpy.data.objects.new(p.nom, me); o.location = p.pivot; bpy.context.scene.collection.objects.link(o)
    if squelette:
        for b in p.os: o.vertex_groups.new(name=b)
        o.parent = squelette; md = o.modifiers.new('Armature', 'ARMATURE'); md.object = squelette
    return o
def vider(): bpy.ops.wm.read_factory_settings(use_empty=True); bpy.context.scene.render.fps = 30
def sortir(nom, anims=False):
    bpy.ops.export_scene.gltf(filepath=f'{SORTIE}/{nom}.glb', export_format='GLB', export_vertex_color='ACTIVE', export_all_vertex_colors=False, export_animations=anims, export_yup=True, export_skins=anims, export_animation_mode='ACTIONS', export_force_sampling=True, export_def_bones=False, export_optimize_animation_size=True)
    print('MODELE', nom, sum(len(o.data.vertices) for o in bpy.context.scene.objects if o.type == 'MESH'), flush=True)
def ecrire(nom, pieces): vider(); [maille(p) for p in pieces()]; sortir(nom)
