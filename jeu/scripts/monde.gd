class_name Monde extends Node3D
# Le royaume : relief calcule a partir des regions, chemins, eaux, plantes et decor fixe.
# La vallee se fabrique tout de suite ; les autres regions se calculent en arriere-plan puis se posent morceau par morceau.
const EAU := -0.75
var maree := EAU   # le niveau de l'eau dans la salle des Marees
func eau(p: Vector3) -> float: return maree if p.x > -1220.6 and p.x < -1206.4 and p.z > -12.0 and p.z < 16.0 else EAU
var bruit := FastNoiseLite.new(); var murs := {}; var noeuds := {}; var cases := {}; var pretes := {}; var fils := {}; var file: Array[Callable] = []; var matiere: ShaderMaterial; var mat_eau: ShaderMaterial; var mats_eau := {}
static func seg(p: Vector2, a: Vector2, b: Vector2) -> float: var d := b - a; return p.distance_to(a + d * clampf((p - a).dot(d) / d.length_squared(), 0, 1))
# ------------------------------------------------------------------ relief
func _forme(s: PackedFloat32Array, x: float, z: float) -> Vector2: # une forme : [cercle ?, x1, z1, x2, z2, r, y1, y2]
	if s[0] < 0.5: return Vector2(Vector2(x - s[1], z - s[2]).length() - s[5], s[6])
	var a := Vector2(s[1], s[2]); var d := Vector2(s[3], s[4]) - a; var p := Vector2(x, z); var k := clampf((p - a).dot(d) / d.length_squared(), 0, 1); return Vector2(p.distance_to(a + d * k) - s[5], lerpf(s[6], s[7], k))
func _ranger() -> void: # chaque case de 16 m retient les formes qui comptent pour elle
	var F: Array[PackedFloat32Array] = []
	for id: String in Regions.L:
		for c: Array in Regions.L[id].cercles: F.append(PackedFloat32Array([0, c[0], c[1], c[0], c[1], c[2], c[3], c[3]]))
		for c: Array in Regions.L[id].couloirs: F.append(PackedFloat32Array([1, c[0], c[1], c[2], c[3], c[4], c[5], c[6]]))
	for id: String in Regions.L:
		var R: Dictionary = Regions.L[id]
		for i in range(floori(R.x0 / 16.0) - 1, floori(R.x1 / 16.0) + 2):
			for j in range(floori(R.z0 / 16.0) - 1, floori(R.z1 / 16.0) + 2):
				var k := Vector2i(i, j); if cases.has(k): continue
				var x := i * 16.0 + 8.0; var z := j * 16.0 + 8.0; var m := 1e9; var D := PackedFloat32Array(); var G: Array[PackedFloat32Array] = []
				for s in F: var d := _forme(s, x, z).x; D.append(d); m = minf(m, d)
				for q in F.size(): if D[q] <= m + 22.7: G.append(F[q])
				cases[k] = G
func large(x: float, z: float) -> float: # distance au bord de la mer ouverte : negatif au large
	var m := 1e3; for c: Array in Regions.L.cote.mer: m = minf(m, Vector2(x - c[0], z - c[1]).length() - c[2])
	return m
func zone(x: float, z: float) -> Vector2: # la ou l'on peut aller : la terre, et l'eau si quelque chose nous porte
	var q := terre(x, z); if x > 650.0: q.x = -5.0
	elif x > 460.0: q.x = minf(q.x, large(x, z))
	return q
func terre(x: float, z: float) -> Vector2: # (distance au bord : negatif dedans, hauteur du sol)
	var G: Array = cases.get(Vector2i(floori(x / 16.0), floori(z / 16.0)), []); var m := Vector2(1e3, 0)
	for s: PackedFloat32Array in G: var q := _forme(s, x, z); if q.x < m.x: m = q
	if x > -46.0 and x < 40.0:
		if z < -91.0: m.y = 4.0
		elif z > -90.0 and z < -60.0: m.y = 0.0
	if x > 650.0: # les rubans tendus entre deux iles portent aussi
		for q: Array in rubans.values(): var s := _forme(PackedFloat32Array([1, q[0].x, q[0].z, q[1].x, q[1].z, q[2], q[0].y, q[1].y]), x, z); if s.x < m.x: m = s
	return m
var rubans := {}   # nom : [depart, arrivee, demi-largeur]
func bord(x: float, z: float) -> Vector2: return terre(x, z) if x > 650.0 else zone(x, z) # ce qu'un pied ne depasse pas : la rive, ou le bord du vide
func fond(x: float, z: float) -> Vector2: # (0 a 1 : creuse par l'eau, distance hors du lit)
	var R: Dictionary = Regions.L[Regions.de(x)]
	for e: Array in R.eaux:
		if e[0] == "rond":
			var d := Vector2(x - e[1], z - e[2]).length(); if d < e[3] + 0.7: return Vector2(smoothstep(e[3] + 0.7, e[3] - 0.9, d) * 0.62, 0)
			continue
		var ex: bool = e[0] != "z"; var u := absf((x if ex else z) - e[1]); var v := z if ex else x; var h: float = (e[4] - e[3]) * 0.5; var l := absf(v - (e[3] + e[4]) * 0.5)
		if u < e[2] + 0.7: return Vector2(smoothstep(e[2] + 0.7, e[2], u) * smoothstep(h + 6.0, h, l), maxf(0.0, l - h))
	return Vector2.ZERO
func pres_eau(x: float, z: float, m: float) -> bool: # l'eau est a moins de m du bord
	if x > 650.0: return terre(x, z).x > 0.4 - m
	if x > 460.0: return terre(x, z).x > 0.4 - m and large(x, z) < m
	for e: Array in Regions.L[Regions.de(x)].eaux:
		if e[0] == "rond":
			if Vector2(x - e[1], z - e[2]).length() < e[3] + m: return true
		elif absf((x if e[0] != "z" else z) - e[1]) < e[2] + m and (x > e[3] - m and x < e[4] + m if e[0] == "z" and x < -830.0 else (e[0] == "z" or (z > e[3] - 7.0 and z < e[4] + 7.0))): return true
	return false
func hauteur(x: float, z: float) -> float:
	if x > 650.0: var i := terre(x, z); return _dessus(x, z, i) if i.x < 0.05 else -60.0
	if x > 460.0: return _rivage(x, z)
	var q := zone(x, z); var n := bruit.get_noise_2d(x, z); var d := q.x + n * 1.1; var y := q.y
	if x < -300.0: y += smoothstep(0.1, 1.5, q.x) * (9.0 + n * 2.0) if q.x > 0.1 else n * 0.05; var f := fond(x, z); return lerpf(y, -2.6 + f.y * 0.6, f.x) if f.x > 0.0 and q.x < 0.3 else y
	var st := smoothstep(190.0, 214.0, x) if x < 298.0 else 0.0 # la steppe : des buttes basses, et l'on voit loin
	if d > 0.0: y += smoothstep(0.0, 3.4 - 0.5 * st, d) * (4.6 - 1.4 * st + n * (2.2 - st)) + smoothstep(5.0, 24.0, d) * (6.0 - 3.0 * st + bruit.get_noise_2d(x * 0.5 + 90, z * 0.5) * (9.0 - 5.0 * st))
	else: y += bruit.get_noise_2d(x * 2.0, z * 2.0 + 50) * 0.16 * smoothstep(0.0, -3.0, d) * (1.0 - dallage(x, z))
	var c := fond(x, z); if c.x > 0.0: y = lerpf(y, -2.6 + c.y * 0.6, c.x)
	return y
func _rivage(x: float, z: float) -> float: # la plage descend dans l'eau ; a l'ouest et au sud, la falaise ; au large, plus rien
	var q := terre(x, z); var b := large(x, z); var n := bruit.get_noise_2d(x, z); var t := q.x + n * 0.7; var y := q.y + bruit.get_noise_2d(x * 2.0, z * 2.0 + 50) * 0.16 * smoothstep(0.0, -3.0, q.x) * (1.0 - dallage(x, z))
	var c := maxf(smoothstep(520.0, 500.0, x), smoothstep(30.0, 44.0, z)); var m := smoothstep(2.0, -3.5, b); y = lerpf(y, -2.6 + bruit.get_noise_2d(x * 0.6, z * 0.6) * 0.5, smoothstep(-0.2, 2.2 + q.y * 0.5, t) * maxf(m, 1.0 - c))
	var d := minf(t, b + n * 1.5); if d > 0.0 and c > 0.0: y += c * (smoothstep(0.0, 4.0, d) * (8.0 + n * 4.0) + smoothstep(5.0, 24.0, d) * (6.0 + n * 8.0))
	return y
func _dessus(x: float, z: float, i: Vector2) -> float: return i.y + (bruit.get_noise_2d(x * 1.4, z * 1.4 + 50) * 0.30 * smoothstep(0.0, -3.0, i.x) * (1.0 - dallage(x, z)) if i.x > -1e3 else 0.0)
var ponts := {}   # nom : [Rect2, hauteur] : ce qui porte au-dessus de l'eau
func sur_pont(x: float, z: float) -> bool:
	for q: Array in ponts.values(): if q[0].has_point(Vector2(x, z)): return true
	return false
func sol(x: float, z: float) -> float:
	for q: Array in ponts.values(): if q[0].has_point(Vector2(x, z)): return maxf(q[1], hauteur(x, z))
	return hauteur(x, z)
func chemin(x: float, z: float) -> float:
	var R: Dictionary = Regions.L[Regions.de(x)]; var m := 99.0; var p := Vector2(x, z)
	for C: Array in R.chemins: for i in C.size() - 1: m = minf(m, seg(p, C[i], C[i + 1]))
	for q: Array in R.places: m = minf(m, p.distance_to(Vector2(q[0], q[1])) - float(q[2]))
	return clampf(1.0 - (m - 1.3) / 1.6, 0.0, 1.0)
func dallage(x: float, z: float) -> float:
	var m := smoothstep(-40.5, -42.0, z) if x > -14.0 and x < 40.0 else 0.0; var p := Vector2(x, z)
	for q: Array in Regions.L[Regions.de(x)].dalles: m = maxf(m, smoothstep(q[2] + 0.5, q[2] - 0.5, p.distance_to(Vector2(q[0], q[1]))))
	return m * smoothstep(1.5, 0.0, bord(x, z).x)
# ------------------------------------------------------------------ fabrication
func _init() -> void: bruit.seed = 7; bruit.frequency = 0.07; bruit.fractal_octaves = 3; _ranger()
func _ready() -> void:
	matiere = ShaderMaterial.new(); matiere.shader = load("res://shaders/sol.gdshader"); matiere.set_shader_parameter("bruits", load("res://images/bruits.png")); mat_eau = ShaderMaterial.new(); mat_eau.shader = load("res://shaders/eau.gdshader"); mat_eau.set_shader_parameter("bruits", load("res://images/bruits.png"))
	for q: Array in [["bazar", "#8a4308", "#d98518", "#ffe08a", 0.95], ["reserve", "#0b0616", "#241240", "#7a5ad0", 0.97], ["lune", "#0b0616", "#2a1450", "#9a7af0", 0.97], ["cote", "#0f5f86", "#2aa3b4", "#e9fbff", 0.90], ["abysse", "#0c4a78", "#2192b8", "#dff8ff", 0.86], ["livre", "#1a0f3a", "#3a2478", "#b08cff", 0.96], ["plumes", "#0b0626", "#241a5a", "#8a7ae8", 0.98], ["temples", "#0f6a7a", "#2fb0b0", "#eafff4", 0.86]]: # la glu, et l'encre des fosses
		var e: ShaderMaterial = mat_eau.duplicate(); e.set_shader_parameter("plein", q[4]); mats_eau[q[0]] = e
		for i in 3: var l := Color(q[i + 1]).srgb_to_linear(); e.set_shader_parameter(["sombre", "clair", "ecume"][i], Vector3(l.r, l.g, l.b))
	for id: String in Regions.L: var n := Node3D.new(); n.name = id; add_child(n); noeuds[id] = n; var s := StaticBody3D.new(); s.collision_layer = 1; n.add_child(s); murs[id] = s
	_poser_region("val", _calculer("val")); while not file.is_empty(): file.pop_front().call()
	pretes["val"] = true; _decor()
	for id: String in Regions.L: if id != "val": var t := Thread.new(); t.start(_calculer.bind(id), Thread.PRIORITY_LOW); fils[id] = t
func _exit_tree() -> void: for id: String in fils: fils[id].wait_to_finish()
func _process(_dt: float) -> void:
	for id: String in fils:
		if not fils[id].is_alive(): var d: Dictionary = fils[id].wait_to_finish(); fils.erase(id); _poser_region(id, d); file.append(func() -> void: pretes[id] = true); break
	if not file.is_empty(): file.pop_front().call()
func attendre(id: String) -> void: # tout de suite, quitte a figer un instant
	if pretes.has(id): return
	if fils.has(id): var d: Dictionary = fils[id].wait_to_finish(); fils.erase(id); _poser_region(id, d)
	while not file.is_empty(): file.pop_front().call()
	pretes[id] = true
func voir(p: Vector3) -> void: # on ne dessine que les regions proches
	for id: String in Regions.L:
		if p.x > 650.0 or id in ["ciel", "blanc"]: noeuds[id].visible = id == Regions.de(p.x) and p.x > 650.0; continue # d'en haut on ne voit que le ciel, et d'en bas pas les iles
		if id == "lune" and p.x < 298.0 or id == "steppe" and p.x > 298.0: noeuds[id].visible = false; continue # la lune n'est pas sur la meme feuille
		var R: Dictionary = Regions.L[id]; var d := maxf(maxf(R.x0 - p.x, p.x - R.x1), maxf(R.z0 - p.z, p.z - R.z1)); noeuds[id].visible = d < (5.0 if R.has("dedans") else (34.0 if id in ["bazar", "steppe"] or (id == "val" and p.x > 58.0) else 70.0))
func _calculer(id: String) -> Dictionary: # sans toucher a la scene : peut tourner a cote du jeu
	if Regions.L[id].has("vide"): return _iles(id)
	var R: Dictionary = Regions.L[id]; var X0: int = R.x0; var Z0: int = R.z0; var l: int = R.x1 - X0 + 1; var p: int = R.z1 - Z0 + 1; var H := PackedFloat32Array(); H.resize((l + 2) * (p + 2)); var W := l + 2; var bois: float = {"ecorce": 1.0, "roche": 0.3, "planches": 0.6, "ocre": 0.06, "craie": 0.02, "livres": 0.42, "sable": 0.12, "nacre": 0.17, "cahiers": 0.34, "encrier": 0.42, "blonde": 0.04}.get(R.mur, 0.0)
	for j in p + 2: for i in W: H[j * W + i] = hauteur(X0 + i - 1, Z0 + j - 1)
	var S := PackedFloat32Array(); S.resize(l * p); var T := 26; var tuiles := []
	for j in p: for i in l: S[j * l + i] = H[(j + 1) * W + i + 1]
	for a in range(0, l - 1, T):
		for b in range(0, p - 1, T):
			var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var w := mini(T, l - 1 - a); var h := mini(T, p - 1 - b)
			for j in h + 1:
				for i in w + 1: var g := (b + j + 1) * W + a + i + 1; var x := X0 + a + i; var z := Z0 + b + j; V.append(Vector3(x, H[g], z)); N.append(Vector3(H[g - 1] - H[g + 1], 2.0, H[g - W] - H[g + W]).normalized()); C.append(Color(chemin(x, z), dallage(x, z), bois))
			for j in h:
				for i in w: var k := j * (w + 1) + i; I.append_array([k, k + 1, k + w + 1, k + 1, k + w + 2, k + w + 1])
			var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; tuiles.append(A)
	var P := Flore.semer(self, id); var lots := {}; for n: String in P: lots[n] = _paquets(P[n])
	return {"H": S, "l": l, "p": p, "tuiles": tuiles, "plantes": P, "lots": lots, "eaux": _eaux(id)}
func _iles(id: String) -> Dictionary: # le dessus, decoupe au bord juste ; dessous, un cone de pages empilees
	var R: Dictionary = Regions.L[id]; var tuiles := []; var F := PackedVector3Array(); var bois := 0.008
	for c: Array in R.cercles:
		var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var n := int(c[2] * 5.0) + 8; var k := int(c[2]) + 1
		for a in k + 1: # des anneaux, du centre au bord
			for b in n + 1:
				var an := TAU * b / n; var ra: float = c[2] * a / k; var x: float = c[0] + cos(an) * ra; var z: float = c[1] + sin(an) * ra; var y := _dessus(x, z, Vector2(ra - c[2], c[3])); V.append(Vector3(x, y, z)); C.append(Color(chemin(x, z), dallage(x, z), bois))
				var g := Vector2(_dessus(x + 0.5, z, Vector2(ra - c[2], c[3])) - _dessus(x - 0.5, z, Vector2(ra - c[2], c[3])), _dessus(x, z + 0.5, Vector2(ra - c[2], c[3])) - _dessus(x, z - 0.5, Vector2(ra - c[2], c[3]))); N.append(Vector3(-g.x, 1.0, -g.y).normalized())
		var e := k; var P := [[1.015, 0.10], [1.03, 0.45], [0.98, 1.1], [0.84, 0.30 * c[2]], [0.62, 0.62 * c[2]], [0.36, 0.92 * c[2]], [0.12, 1.12 * c[2]], [0.0, 1.18 * c[2]]] # [rayon, profondeur]
		for q: Array in P:
			for b in n + 1:
				var an := TAU * b / n; var f: float = q[0] + (0.10 * bruit.get_noise_2d(cos(an) * 14.0 + c[0] * 3.0, sin(an) * 14.0 + q[1] * 5.0) if q[1] > 0.6 else 0.0); var x: float = c[0] + cos(an) * c[2] * maxf(f, 0.0); var z: float = c[1] + sin(an) * c[2] * maxf(f, 0.0)
				V.append(Vector3(x, c[3] - q[1], z)); N.append(Vector3(cos(an), -0.35 if q[1] > 0.6 else 0.0, sin(an)).normalized()); C.append(Color(0, 0, bois))
		for a in e + P.size():
			for b in n: var i := a * (n + 1) + b; I.append_array([i, i + n + 1, i + 1, i + 1, i + n + 1, i + n + 2])
		for i in I: F.append(V[i])
		var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; tuiles.append(A)
	var L := Flore.semer(self, id); var lots := {}; for q: String in L: lots[q] = _paquets(L[q])
	return {"faces": F, "tuiles": tuiles, "plantes": L, "lots": lots, "eaux": []}
func _paquets(L: Array) -> Dictionary: # une plante, par paquets de 30 m
	var G := {}
	for t: Transform3D in L:
		var k := Vector2i(floori(t.origin.x / 30.0), floori(t.origin.z / 30.0)); if not G.has(k): G[k] = PackedFloat32Array()
		var b := t.basis; G[k].append_array([b.x.x, b.y.x, b.z.x, t.origin.x - k.x * 30 - 15, b.x.y, b.y.y, b.z.y, t.origin.y, b.x.z, b.y.z, b.z.z, t.origin.z - k.y * 30 - 15])
	return G
func _poser_region(id: String, D: Dictionary) -> void:
	var n: Node3D = noeuds[id]; var R: Dictionary = Regions.L[id]
	file.append(func() -> void:
		if D.has("faces"): var f := StaticBody3D.new(); f.collision_layer = 1; var v := ConcavePolygonShape3D.new(); v.backface_collision = true; v.set_faces(D.faces); var c := CollisionShape3D.new(); c.shape = v; f.add_child(c); n.add_child(f); return
		var co := StaticBody3D.new(); co.collision_layer = 1; var s := HeightMapShape3D.new(); s.map_width = D.l; s.map_depth = D.p; s.map_data = D.H; var cs := CollisionShape3D.new(); cs.shape = s; co.add_child(cs); co.position = Vector3((R.x0 + R.x1) / 2.0, 0, (R.z0 + R.z1) / 2.0); n.add_child(co))
	for A: Array in D.tuiles: file.append(func() -> void: var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var mi := MeshInstance3D.new(); mi.mesh = me; mi.material_override = matiere; n.add_child(mi))
	for A: Array in D.eaux: var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var mi := MeshInstance3D.new(); mi.mesh = me; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.material_override = mats_eau.get(id, mat_eau); n.add_child(mi)
	for q: String in D.lots: _semer(n, q, D.lots[q])
	file.append(func() -> void: for q: String in Flore.PLEINS: for t: Transform3D in D.plantes.get(q, []): if zone(t.origin.x, t.origin.z).x < 5.0: var e := t.basis.get_scale().x; _cyl(t.origin, Flore.PLEINS[q][0] * e, Flore.PLEINS[q][1]))
func _semer(ou: Node3D, nom: String, G: Dictionary) -> void:
	var f := Etat.finesse; var q: Array = Flore.VUE.get(nom, [true, true, 0]); var loin: float = [0.0, [34.0, 45.0, 75.0][f], [80.0, 95.0, 150.0][f]][q[2]]; var me := Modele.maillage(nom, q[1] or f > 0)
	for k: Vector2i in G: file.append(func() -> void:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = me; mm.instance_count = G[k].size() / 12; mm.buffer = G[k]; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.position = Vector3(k.x * 30 + 15, 0, k.y * 30 + 15); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if q[0] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if loin > 0.0: mi.visibility_range_end = loin + 20.0; mi.visibility_range_end_margin = 8.0
		ou.add_child(mi))
func _mer(R: Dictionary) -> Array: # une nappe fine pres des cotes, puis de grands pans jusqu'a la brume
	var V := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var X := []; var Z := []; var x: float = R.x0; var z: float = R.z0
	while x < R.x1: X.append(x); x += 1.6
	while z < R.z1: Z.append(z); z += 1.6
	X.append_array([R.x1, R.x1 + 90.0, R.x1 + 260.0]); Z.append(R.z1); Z.push_front(R.z0 - 90.0); Z.push_front(R.z0 - 260.0)
	for b: float in Z: for a: float in X: V.append(Vector3(a, EAU, b)); C.append(Color(clampf(1.0 - (hauteur(a, b) - EAU) / -1.3, 0, 1) if a <= R.x1 and b >= R.z0 else 0.0, 0, 0))
	var n := X.size()
	for j in Z.size() - 1:
		for i in n - 1:
			var k := j * n + i; if C[k].r >= 1.0 and C[k + 1].r >= 1.0 and C[k + n].r >= 1.0 and C[k + n + 1].r >= 1.0: continue # sous la terre
			I.append_array([k, k + 1, k + n, k + 1, k + n + 1, k + n])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; return A
func _eaux(id: String) -> Array:
	var L := []; if Regions.L[id].has("mer"): L.append(_mer(Regions.L[id]))
	for e: Array in Regions.L[id].eaux: if e[0] != "maree": L.append(_nappe(e))
	return L
func _nappe(e: Array) -> Array:
	var V := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var rond: bool = e[0] == "rond"; var n := 60 if not rond else 18; var m := 11 if not rond else 18
	for j in m + 1:
		for i in n + 1:
			var u := float(i) / n; var v := float(j) / m; var x: float; var z: float
			if rond: x = e[1] + (u * 2 - 1) * (e[3] + 1.2); z = e[2] + (v * 2 - 1) * (e[3] + 1.2)
			elif e[0] == "z": x = lerpf(e[3] - 2.0, e[4] + 2.0, u); z = e[1] + (1 - v * 2) * (e[2] + 0.8)
			else: z = lerpf(e[3] - 2.0, e[4] + 2.0, u); x = e[1] + (v * 2 - 1) * (e[2] + 0.8)
			V.append(Vector3(x, EAU, z)); C.append(Color(clampf(1.0 - (hauteur(x, z) - EAU) / -1.3, 0, 1), 0, 0))
	for j in m:
		for i in n: var k := j * (n + 1) + i; I.append_array([k, k + n + 1, k + 1, k + 1, k + n + 1, k + n + 2] if not rond else [k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; return A
func plante(x: float, z: float, e: float, a: float, y := 0.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * e), Vector3(x, hauteur(x, z) + y, z))
# ------------------------------------------------------------------ poser des choses
func au_sol(p: Vector3) -> Vector3: return Vector3(p.x, sol(p.x, p.z), p.z)
func _cyl(p: Vector3, r: float, h: float) -> CollisionShape3D: var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = h; c.shape = s; c.position = p + Vector3.UP * h / 2; murs[Regions.de(p.x)].add_child(c); return c
func boite(p: Vector3, t: Vector3, a := 0.0) -> CollisionShape3D: var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = t; c.shape = s; c.position = p; c.rotation.y = a; murs[Regions.de(p.x)].add_child(c); return c
var casses: Array = []   # les piliers brises du Seuil
func poser(nom: String, x: float, z: float, a := 0.0, e := 1.0, y := 0.0) -> Node3D: var m := Modele.creer(nom); m.position = Vector3(x, hauteur(x, z) + y, z); m.rotation.y = a; m.scale = Vector3.ONE * e; noeuds[Regions.de(x)].add_child(m); casses.append_array([m] if nom == "pilier_casse" else []); return m
func pan(x: float, z: float, a := 0.0, y := 0.0) -> void: var m := poser("mur", x, z, a); m.position.y = y - 0.1; boite(Vector3(x, y + 4.0, z), Vector3(4.0, 8.4, 1.0), a)
func _decor() -> void:
	poser("portail", 0, 60); for k in [-1, 1]: boite(Vector3(k * 2.35, 1.2, 60), Vector3(0.9, 2.6, 1.0))
	for q: Array in [[-6.5, 63, "pilier"], [6.5, 63, "pilier_casse"], [-7, 55.5, "pilier_casse"], [7.2, 56, "pilier"], [-5.5, 47, "pilier_casse"], [10, 31, "pilier_casse"]]: poser(q[2], q[0], q[1], q[0]); _cyl(Vector3(q[0], hauteur(q[0], q[1]), q[1]), 0.65, 3.8 if q[2] == "pilier" else 1.6)
	for q in [[-8, 58], [8.6, 60.5], [-3.5, 68], [19.5, -20], [3.5, -31], [24, -104], [0, -104], [2, -118], [22, -118]]: poser("cristal", q[0], q[1], q[0], 1.0, -0.05); _cyl(Vector3(q[0], hauteur(q[0], q[1]), q[1]), 0.45, 1.2)
	for q in [[5.4, 45, 0], [-1.8, 19.5, PI], [4.2, 12, 0.4], [-13, 16, 0.6], [-20.5, 7.6, 0], [-0.5, -9, 2.6], [5.5, -9.5, 0.0], [8.2, -36.5, 0], [15.8, -36.5, PI]]: poser("lanterne", q[0], q[1], q[2]); _cyl(Vector3(q[0], hauteur(q[0], q[1]), q[1]), 0.12, 2.2)
	for q in [[-9.5, 18.4, 0.5], [-11.5, 17.4, 0.5], [7.5, 13.5, -0.9], [8.8, 11.6, -1.0], [9.8, 9.5, -1.2], [-21.0, 10.2, 1.9]]: poser("cloture", q[0], q[1], q[2]); boite(Vector3(q[0], 0.5, q[1]), Vector3(2.2, 1.0, 0.2), q[2])
	for q in [[-8.4, 14.2, 0.2], [2.0, 14.5, -0.3], [7.6, -39.6, 0], [16.4, -39.6, 0]]: poser("banniere", q[0], q[1], q[2]); _cyl(Vector3(q[0], 0, q[1]), 0.12, 3.6)
	# le Temple des Poids : murs percés d'une porte
	for x in [4, 8]: pan(x, -41.2); pan(24 - x, -41.2)
	for x in [0, 4, 8]: pan(x, -60.4); pan(24 - x, -60.4)
	for q in [[4.0, -46.5], [20, -46.5], [4.0, -56.5], [20, -56.5], [6, -73], [18, -73], [6, -100], [18, -100], [0.5, -110], [23.5, -110], [6, -121], [18, -121]]: poser("pilier", q[0], q[1]); _cyl(Vector3(q[0], hauteur(q[0], q[1]), q[1]), 0.62, 3.9)
	boite(Vector3(12, 2, -90.6), Vector3(32, 3.96, 1.2)); poser("portail", 12, -122.5)
