class_name Flore extends RefCounted
# Ce qui pousse dans chaque region. Tout est tire au sort, toujours pareil.
const PLEINS := {"arbre_steppe": [0.40, 3.0], "pierre_dressee": [0.60, 2.4], "arbre1": [0.38, 3.0], "arbre2": [0.38, 3.0], "arbre3": [0.38, 3.0], "sapin": [0.38, 3.0], "roche": [0.8, 1.0], "geant1": [0.85, 5.0], "geant2": [1.0, 5.0], "geant3": [0.75, 5.0], "champi_geant": [0.34, 2.0], "stalagmite": [0.55, 2.0], "roche_lune": [0.95, 1.1], "dent_lune": [1.1, 4.0], "arbre_lune": [0.36, 3.0], "cristal_lune": [0.45, 1.3], "rocher_mer": [0.95, 1.2], "pin_mer": [0.34, 3.0]}   # tronc : rayon, hauteur
const VUE := {"arbre_steppe": [true, false, 0], "pierre_dressee": [true, true, 0], "buisson_sec": [false, false, 1], "corail": [false, true, 1], "rocher_mer": [true, true, 0], "pin_mer": [true, false, 0], "arbre_page": [true, false, 0], "oyat": [false, false, 1], "coquillage": [false, false, 1], "bois_flotte": [false, false, 1], "touffe_lune": [false, false, 1], "fleur_craie": [false, false, 1], "roche_lune": [true, true, 0], "dent_lune": [true, true, 0], "arbre_lune": [true, false, 0], "cristal_lune": [false, true, 0], "herbe": [false, false, 1], "fleurs": [false, false, 1], "fleurs2": [false, false, 1], "champignon": [false, false, 1], "buisson": [true, false, 1], "fougere": [false, false, 1], "roche": [true, true, 0], "falaise": [true, true, 0], "geant1": [true, false, 2], "geant2": [true, false, 2], "geant3": [true, false, 2], "champi_geant": [true, true, 1], "arbre1": [true, false, 0], "arbre2": [true, false, 0], "arbre3": [true, false, 0], "sapin": [true, false, 0]}   # ombre, contour meme sur Quest 2, distance
const NUS := {"steppe": [[262, -8, 18.5], [212, -37, 6], [231, -33, 11], [225, 17, 5], [216, -84, 5], [269, -45, 5], [268, -89, 17], [262, -54, 6]], "livre": [], "plumes": [], "temples": [], "blanc": [[920, 50, 7], [920, 34.6, 4.5], [920, 17.5, 4], [946, 10, 12], [946, -4, 4], [946, -15.5, 8], [980, -20, 5], [1006, -32, 10]], "ciel": [[686, 49, 6], [692.6, 40.6, 3], [726, 32, 8.5], [727, -3, 6], [724, -9, 4], [772, -54, 9], [763.2, -4, 3.5], [776, -5, 4], [765, -24.9, 3], [749.5, 18.5, 2.5], [704, -0.5, 2.5]], "val": [[1, 25, 3], [5.6, 29, 2], [-14, 10, 4.5], [-17, -1, 4.5], [-6, -7, 4.5], [2, 9, 2.5], [0, 60, 4], [-25, 5, 3], [-34.5, 9, 2.5], [38, 24, 11.6], [36, 10, 3]],
	"sylve": [[-136, -4, 6], [-145, -15, 5], [-126, -15, 4.5], [-149, 1, 4.5], [-127, 7, 4.5], [-141, 9, 4.5], [-146, -8, 3], [-138, -88, 13], [-138, -74, 6], [-92, -70, 4], [-91.5, 38, 6.5]], "racines": [], "mines": [], "fourneau": [], "bazar": [[128, -10, 20], [88, -12, 5], [166, -76, 7], [107, 14, 4], [64, -19.5, 5], [30, -23, 5]], "reserve": [], "felure": [], "abysse": [], "lune": [[320, 30, 6], [356, 10, 13], [396, 2, 9], [372, -36, 8], [372, -60, 11], [372, -90, 15], [406, -13, 5], [411, 9, 5], [328, -22, 8]], "cote": [[500, 42, 6], [528, 22, 13], [506, -4, 7], [592, 14, 7], [586, -62, 10], [524, -21, 3], [546, -34, 5], [568, 20, 3], [570, -8, 3], [606, -30, 3]]}   # places a laisser libres [x, z, r]
static func libre(id: String, x: float, z: float) -> bool:
	for c: Array in NUS[id]: if Vector2(x - c[0], z - c[1]).length() < c[2]: return false
	return true
static func semer(m: Monde, id: String) -> Dictionary: return {"val": _val, "sylve": _sylve, "racines": _racines, "mines": _mines, "fourneau": _mines.bind("fourneau"), "bazar": _bazar, "steppe": _steppe, "reserve": _reserve, "lune": _lune, "felure": _felure, "cote": _cote, "ciel": _ciel.bind("ciel"), "blanc": _ciel.bind("blanc"), "abysse": _abysse, "livre": _livre.bind("livre", "paroi_page"), "plumes": _livre.bind("plumes", "paroi_encre"), "temples": _livre.bind("temples", "paroi_temple")}[id].call(m)
static func _arbres(m: Monde, r: RandomNumberGenerator, R: Dictionary, essais: int, d0: float, e1: float, e2: float, choix: Callable, L: Dictionary, id: String) -> void:
	var G := {} # cases de 6 m : on ne compare qu'aux voisins
	for i in essais:
		var x := r.randf_range(R.x0 + 3, R.x1 - 3); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var d := m.zone(x, z).x
		if d < d0 or d > 26.0 or m.pres_eau(x, z, 2.3) or not libre(id, x, z): continue
		var p := Vector2(x, z); var ec := e1 if d < 9.0 else e2; var ok := true; var k := Vector2i(floori(x / 6.0), floori(z / 6.0))
		for a in range(-1, 2):
			for b in range(-1, 2):
				for q: Vector2 in G.get(k + Vector2i(a, b), []): if q.distance_squared_to(p) < ec * ec: ok = false
		if not ok: continue
		if not G.has(k): G[k] = []
		G[k].append(p); var n: String = choix.call(r.randf(), d, x, z); if not L.has(n): L[n] = []
		L[n].append(m.plante(x, z, r.randf_range(0.8, 1.25), r.randf() * TAU, -0.3 if n == "falaise" else -0.05))
static func _herbe(m: Monde, r: RandomNumberGenerator, R: Dictionary, n: int, bord: float, L: Dictionary, z0: float) -> void:
	for i in n:
		var x := r.randf_range(R.x0 + 1, R.x1 - 1); var z := r.randf_range(z0, R.z1 - 8); var d := m.zone(x, z).x
		if d > bord or m.pres_eau(x, z, 0.2): continue
		if m.chemin(x, z) > 0.30 or m.dallage(x, z) > 0.05 or r.randf() < smoothstep(0.05, -0.25, m.bruit.get_noise_2d(x * 1.7, z * 1.7 - 77)) * 0.75: continue
		L.herbe.append(m.plante(x, z, r.randf_range(0.75, 1.35), r.randf() * TAU))
static func _val(m: Monde) -> Dictionary:
	var R: Dictionary = Regions.L.val; var r := RandomNumberGenerator.new(); r.seed = 11; var L := {"arbre1": [], "arbre2": [], "arbre3": [], "sapin": [], "buisson": [], "fleurs": [], "fleurs2": [], "champignon": [], "roche": [], "falaise": [], "herbe": []}
	_arbres(m, r, R, 5200, 2.6, 3.4, 4.4, func(t: float, d: float, _x: float, z: float) -> String:
		var n := "arbre1" if t < 0.40 else ("arbre2" if t < 0.66 else ("arbre3" if t < 0.80 else ("sapin" if t < 0.88 else "falaise")))
		if z < -14.0: n = "sapin" if t < 0.42 else ("arbre1" if t < 0.62 else ("arbre2" if t < 0.72 else "falaise"))
		return "roche" if n == "falaise" and d < 4.0 else n, L, "val")
	for i in 5000:
		var x := r.randf_range(R.x0 + 3, R.x1 - 3); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var d := m.zone(x, z).x
		if d > 7.0 or m.pres_eau(x, z, 1.8) or m.chemin(x, z) > 0.2 or not libre("val", x, z) or m.dallage(x, z) > 0.1: continue
		var t := r.randf()
		if d > -1.4 and t < 0.30: L.buisson.append(m.plante(x, z, r.randf_range(0.7, 1.3), r.randf() * TAU))
		elif t < 0.36 and d > -1.0: L.roche.append(m.plante(x, z, r.randf_range(0.35, 0.8), r.randf() * TAU))
		elif t < 0.46 and d > -3.0: L.champignon.append(m.plante(x, z, r.randf_range(0.7, 1.4), r.randf() * TAU))
		elif m.bruit.get_noise_2d(x * 1.4, z * 1.4 + 300) > 0.02: L["fleurs" if m.bruit.get_noise_2d(x, z - 200) > 0.0 else "fleurs2"].append(m.plante(x, z, r.randf_range(0.8, 1.3), r.randf() * TAU))
	_herbe(m, r, R, [30000, 60000, 210000][Etat.finesse], [1.5, 2.5, 7.0][Etat.finesse], L, -44.0); return L
static func _sylve(m: Monde) -> Dictionary:
	var R: Dictionary = Regions.L.sylve; var r := RandomNumberGenerator.new(); r.seed = 23; var L := {"geant1": [], "geant2": [], "geant3": [], "fougere": [], "champi_geant": [], "buisson": [], "fleurs2": [], "champignon": [], "roche": [], "falaise": [], "herbe": []}; var f := Etat.finesse
	_arbres(m, r, R, 5200, 1.7, [5.6, 5.2, 4.8][f], [7.5, 6.8, 6.2][f], func(t: float, d: float, x: float, z: float) -> String:
		var dore := Vector2(x + 136, z + 4).length() < 34.0 or Vector2(x + 138, z + 78).length() < 30.0 # les arbres d'or autour de Sylverine et du parvis
		if t > 0.93 and d > 6.0: return "falaise"
		return ("geant3" if t < 0.45 else ("geant1" if t < 0.75 else "geant2")) if dore else ("geant1" if t < 0.50 else ("geant2" if t < 0.88 else "geant3")), L, "sylve")
	for i in 7000:
		var x := r.randf_range(R.x0 + 3, R.x1 - 1); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var d := m.zone(x, z).x
		if d > 8.0 or m.pres_eau(x, z, 1.4) or m.chemin(x, z) > 0.15 or not libre("sylve", x, z) or m.dallage(x, z) > 0.1: continue
		var t := r.randf()
		if d > -2.2 and t < 0.34: L.fougere.append(m.plante(x, z, r.randf_range(0.9, 1.7), r.randf() * TAU))
		elif d > -1.2 and t < 0.40: L.buisson.append(m.plante(x, z, r.randf_range(0.7, 1.2), r.randf() * TAU))
		elif d > 0.4 and d < 6.0 and t < 0.44: L.champi_geant.append(m.plante(x, z, r.randf_range(0.7, 1.5), r.randf() * TAU))
		elif d > -1.0 and t < 0.48: L.roche.append(m.plante(x, z, r.randf_range(0.35, 0.8), r.randf() * TAU))
		elif t < 0.56: L.champignon.append(m.plante(x, z, r.randf_range(0.7, 1.5), r.randf() * TAU))
		elif m.bruit.get_noise_2d(x * 1.4, z * 1.4 + 300) > 0.10: L.fleurs2.append(m.plante(x, z, r.randf_range(0.8, 1.3), r.randf() * TAU))
	_herbe(m, r, R, [26000, 52000, 180000][f], [1.0, 2.0, 5.0][f], L, R.z0 + 8.0); return L
static func _bazar(m: Monde) -> Dictionary: # un pays d'ocre : pins, roches, quelques arbres d'or, herbe rase
	var R: Dictionary = Regions.L.bazar; var r := RandomNumberGenerator.new(); r.seed = 41; var L := {"sapin": [], "arbre3": [], "geant3": [], "buisson": [], "fleurs": [], "champignon": [], "roche": [], "falaise": [], "herbe": []}; var f := Etat.finesse
	_arbres(m, r, R, 4200, 2.4, [5.6, 5.0, 4.4][f], [7.0, 6.4, 5.8][f], func(t: float, d: float, _x: float, _z: float) -> String:
		if t > 0.62: return "falaise" if d > 4.0 else "roche"
		return "sapin" if t < 0.34 else ("arbre3" if t < 0.54 else "geant3"), L, "bazar")
	for i in 3600:
		var x := r.randf_range(R.x0 + 3, R.x1 - 3); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var d := m.zone(x, z).x
		if d > 6.0 or m.pres_eau(x, z, 1.2) or m.chemin(x, z) > 0.15 or not libre("bazar", x, z) or m.dallage(x, z) > 0.1: continue
		var t := r.randf()
		if d > -1.4 and t < 0.22: L.buisson.append(m.plante(x, z, r.randf_range(0.6, 1.1), r.randf() * TAU))
		elif t < 0.34 and d > -1.2: L.roche.append(m.plante(x, z, r.randf_range(0.35, 0.9), r.randf() * TAU))
		elif t < 0.38 and d > -3.0: L.champignon.append(m.plante(x, z, r.randf_range(0.7, 1.3), r.randf() * TAU))
		elif m.bruit.get_noise_2d(x * 1.4, z * 1.4 + 300) > 0.14: L.fleurs.append(m.plante(x, z, r.randf_range(0.8, 1.2), r.randf() * TAU))
	_herbe(m, r, R, [9000, 18000, 60000][f], [1.0, 2.0, 5.0][f], L, R.z0 + 8.0); return L
static func _steppe(m: Monde) -> Dictionary: # de l'or a perte de vue, quelques parasols tordus, des pierres que personne n'a dressees
	var R: Dictionary = Regions.L.steppe; var r := RandomNumberGenerator.new(); r.seed = 83; var L := {"arbre_steppe": [], "pierre_dressee": [], "buisson_sec": [], "fleurs": [], "roche": [], "falaise": [], "herbe": []}; var f := Etat.finesse
	_arbres(m, r, R, 1500, 2.0, [9.0, 8.0, 7.0][f], [13.0, 11.5, 10.0][f], func(t: float, d: float, _x: float, _z: float) -> String: return "arbre_steppe" if t < 0.52 else ("pierre_dressee" if t < 0.72 else ("falaise" if d > 6.0 and t > 0.9 else "roche")), L, "steppe")
	for i in 3400:
		var x := r.randf_range(R.x0 + 3, R.x1 - 3); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var d := m.zone(x, z).x
		if d > 12.0 or m.pres_eau(x, z, 1.2) or m.chemin(x, z) > 0.15 or not libre("steppe", x, z): continue
		var t := r.randf()
		if d > -2.0 and t < 0.13: L.buisson_sec.append(m.plante(x, z, r.randf_range(0.7, 1.3), r.randf() * TAU))
		elif t < 0.17 and d > -1.2: L.roche.append(m.plante(x, z, r.randf_range(0.3, 0.7), r.randf() * TAU))
		elif m.bruit.get_noise_2d(x * 1.4, z * 1.4 + 300) > 0.10: L.fleurs.append(m.plante(x, z, r.randf_range(0.8, 1.2), r.randf() * TAU))
	var n0: int = L.herbe.size(); _herbe(m, r, R, [15000, 32000, 120000][f], [3.0, 6.0, 12.0][f], L, R.z0 + 6.0); for i in range(n0, L.herbe.size()): var q: Transform3D = L.herbe[i]; L.herbe[i] = Transform3D(q.basis.scaled_local(Vector3(1.1, 1.25, 1.1)), q.origin)
	return L
static func _lune(m: Monde) -> Dictionary: # craie, cristaux, arbres de coton et herbe d'argent
	var R: Dictionary = Regions.L.lune; var r := RandomNumberGenerator.new(); r.seed = 61; var L := {"roche_lune": [], "dent_lune": [], "arbre_lune": [], "cristal_lune": [], "fleur_craie": [], "touffe_lune": []}; var f := Etat.finesse
	_arbres(m, r, R, 3600, 2.2, [6.4, 5.6, 5.0][f], [9.0, 8.2, 7.4][f], func(t: float, d: float, x: float, z: float) -> String:
		var doux := Vector2(x - 356, z - 10).length() < 27.0 or Vector2(x - 328, z + 22).length() < 22.0
		if t < (0.55 if doux else 0.16): return "arbre_lune"
		return "dent_lune" if t > 0.72 and d > 3.4 else ("cristal_lune" if t > 0.60 else "roche_lune"), L, "lune")
	for i in 4200:
		var x := r.randf_range(R.x0 + 3, R.x1 - 3); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var d := m.zone(x, z).x
		if d > 5.0 or m.pres_eau(x, z, 1.2) or m.chemin(x, z) > 0.12 or m.dallage(x, z) > 0.1: continue
		var t := r.randf(); var pre := m.bruit.get_noise_2d(x * 1.5, z * 1.5 + 90)
		if d > -1.0 and d < 0.6 and t < 0.10 and libre("lune", x, z): L.roche_lune.append(m.plante(x, z, r.randf_range(0.28, 0.6), r.randf() * TAU))
		elif t < 0.16 and pre > 0.05: L.fleur_craie.append(m.plante(x, z, r.randf_range(0.8, 1.4), r.randf() * TAU))
		elif pre > -0.05: L.touffe_lune.append(m.plante(x, z, r.randf_range(0.7, 1.3), r.randf() * TAU))
	return L
static func _cote(m: Monde) -> Dictionary: # pins tordus, oyats, coquillages ; des rochers jusque dans l'eau
	var R: Dictionary = Regions.L.cote; var r := RandomNumberGenerator.new(); r.seed = 73; var L := {"rocher_mer": [], "pin_mer": [], "oyat": [], "coquillage": [], "bois_flotte": []}; var f := Etat.finesse
	for i in 9000:
		var x := r.randf_range(R.x0 + 3, R.x1 - 3); var z := r.randf_range(R.z0 + 3, R.z1 - 3); var q := m.terre(x, z); var b := m.large(x, z); var t := r.randf(); var pre := m.bruit.get_noise_2d(x * 1.5, z * 1.5 + 90)
		if q.x > 0.6: # au large ou dans la falaise
			if b < -2.0 and q.x > 2.6 and q.x < 7.0 and t < 0.028: var e := r.randf_range(0.9, 1.7); L.rocher_mer.append_array([Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * e), Vector3(x, Monde.EAU - 0.35 * e, z))] if libre_mer(x, z) else [])
			elif b > 3.0 and b < 22.0 and (x < 500.0 or z > 40.0) and t < 0.16: L["pin_mer" if t < 0.10 else "rocher_mer"].append(m.plante(x, z, r.randf_range(0.8, 1.5), r.randf() * TAU, -0.2))
			continue
		if m.chemin(x, z) > 0.12 or m.dallage(x, z) > 0.1: continue
		if q.x > -2.4 and q.x < -0.9 and t < 0.05 and libre("cote", x, z) and b > -1.0: L.pin_mer.append(m.plante(x, z, r.randf_range(0.8, 1.15), r.randf() * TAU))
		elif q.x > -1.2 and t < 0.10: L.coquillage.append(m.plante(x, z, r.randf_range(0.8, 1.5), r.randf() * TAU))
		elif q.x > -1.6 and t < 0.125 and libre("cote", x, z): L.bois_flotte.append(m.plante(x, z, r.randf_range(0.8, 1.2), r.randf() * TAU))
		elif q.x < -0.8 and pre > -0.02: for k in [1, 2, 3][f]: var a := x + r.randf_range(-0.8, 0.8); var c := z + r.randf_range(-0.8, 0.8); L.oyat.append(m.plante(a, c, r.randf_range(0.7, 1.3), r.randf() * TAU))
	return L
static func _ciel(m: Monde, ou: String) -> Dictionary: # l'herbe tendre, des fleurs, quelques arbres a pages au bord
	var r := RandomNumberGenerator.new(); r.seed = 88; var L := {"arbre_page": [], "herbe": [], "fleurs": [], "fleurs2": [], "buisson": []}; var f := Etat.finesse
	for c: Array in Regions.L[ou].cercles:
		for i in int(c[2] * c[2] * 2.6):
			var a := r.randf() * TAU; var d: float = sqrt(r.randf()) * (c[2] - 0.5); var x: float = c[0] + cos(a) * d; var z: float = c[1] + sin(a) * d; var b: float = c[2] - d; var t := r.randf()
			if m.chemin(x, z) > 0.2 or m.dallage(x, z) > 0.1: continue
			if b < 3.2 and b > 1.0 and t < 0.05 and c[2] > 5.0 and _loin(L.arbre_page, x, z, 3.4) and libre(ou, x, z) and (ou == "blanc" or _passage(x, z)): L.arbre_page.append(m.plante(x, z, r.randf_range(0.75, 1.1), r.randf() * TAU))
			elif t < 0.09: L["fleurs" if t < 0.07 else "fleurs2"].append(m.plante(x, z, r.randf_range(0.8, 1.2), r.randf() * TAU))
			elif t < 0.10 and libre(ou, x, z): L.buisson.append(m.plante(x, z, r.randf_range(0.6, 0.9), r.randf() * TAU))
			elif t < [0.35, 0.6, 1.0][f]: L.herbe.append(m.plante(x, z, r.randf_range(0.8, 1.3), r.randf() * TAU))
	return L
static func _loin(T: Array, x: float, z: float, d: float) -> bool: return T.all(func(q: Transform3D) -> bool: return Vector2(q.origin.x - x, q.origin.z - z).length() > d)
static func _passage(x: float, z: float) -> bool: # pas d'arbre devant une borne, un quai ou un ruban
	for q: Array in [["quai", "village"], ["village", "moulin"], ["p3", "reliure"], ["village", "p1"], ["p1", "p2"], ["moulin", "perdue"], ["p2", "p3"], ["moulin", "p3"]]:
		for k in 2: var p := Ciel.rive(q[k], q[1 - k], -1.5); if Vector2(p.x - x, p.z - z).length() < 3.6: return false
	return true
static func libre_mer(x: float, z: float) -> bool: # les chenaux ou l'on gele et ou l'on derive
	for c: Array in [[513, -12, 526, -22, 3.5], [528, -22, 542, -34, 5.0], [551, -36, 578, -58, 6.0], [541, 22, 566, 20, 4.0], [570, 20, 586, 15, 4.5], [568, 16, 570, -5, 4.0], [588, 6, 604, -27, 5.0], [604, -32, 592, -52, 5.0], [536, 8, 566, -8, 3.5]]: if Monde.seg(Vector2(x, z), Vector2(c[0], c[1]), Vector2(c[2], c[3])) < c[4]: return false
	return true
static func _reserve(m: Monde) -> Dictionary: # des rayonnages jusqu'au plafond, et ce que les gobelins ont ramasse
	var R: Dictionary = Regions.L.reserve; var r := RandomNumberGenerator.new(); r.seed = 17; var L := {"rayonnage": [], "rayonnage2": []}
	for q: Array in _bords(R):
		if m.zone(q[0], q[1]).x < 0.55: continue
		var e := r.randf_range(0.95, 1.08); L["rayonnage2" if r.randf() < 0.4 else "rayonnage"].append(Transform3D(Basis(Vector3.UP, q[2] + r.randf_range(-0.04, 0.04)).scaled(Vector3(e, r.randf_range(0.95, 1.2), e)), Vector3(q[0], q[3], q[1])))
	return L
static func _felure(m: Monde) -> Dictionary: # des livres blancs du sol au plafond
	var r := RandomNumberGenerator.new(); r.seed = 29; var L := {"rayon_lune": [], "rayon_lune2": []}
	for q: Array in _bords(Regions.L.felure):
		if m.zone(q[0], q[1]).x < 0.55: continue
		L["rayon_lune2" if r.randf() < 0.4 else "rayon_lune"].append(Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3(0.97, r.randf_range(0.92, 1.12), 0.97)), Vector3(q[0] + sin(q[2]) * 0.6, q[3], q[1] + cos(q[2]) * 0.6)))
	return L
static func _abysse(m: Monde) -> Dictionary: # murs de nacre et de vagues, coraux au pied
	var r := RandomNumberGenerator.new(); r.seed = 41; var L := {"paroi_nacre": [], "paroi_nacre2": [], "corail": []}
	for q: Array in _bords(Regions.L.abysse):
		if m.zone(q[0], q[1]).x < 0.55: continue
		L["paroi_nacre2" if r.randf() < 0.5 else "paroi_nacre"].append(Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3(0.97, r.randf_range(0.95, 1.12), 0.97)), Vector3(q[0] + sin(q[2]) * 0.95, q[3], q[1] + cos(q[2]) * 0.95)))
		var p := Vector2(q[0], q[1]) + Vector2(sin(q[2]), cos(q[2])) * r.randf_range(1.2, 1.7); if r.randf() < 0.30 and m.zone(p.x, p.y).x < -0.3 and m.fond(p.x, p.y).x < 0.05: L.corail.append(m.plante(p.x, p.y, r.randf_range(0.6, 1.2), r.randf() * TAU))
	return L
static func _livre(m: Monde, ou: String, pan: String) -> Dictionary: # des cahiers cousus, du sol au plafond
	var r := RandomNumberGenerator.new(); r.seed = 53; var L := {pan: [], pan + "2": []}
	for q: Array in _bords(Regions.L[ou]):
		if m.zone(q[0], q[1]).x < 0.55: continue
		L[pan + "2" if r.randf() < 0.3 else pan].append(Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3(0.97, r.randf_range(0.95, 1.12), 0.97)), Vector3(q[0] + sin(q[2]) * 0.8, q[3], q[1] + cos(q[2]) * 0.8)))
	return L
static func _bords(R: Dictionary) -> Array: # le tour des salles et des couloirs : place, sens, hauteur
	var B: Array = []
	for c: Array in R.cercles: var n := ceili(TAU * c[2] / 2.3); for i in n: var a := TAU * i / n; B.append([c[0] + cos(a) * (c[2] + 0.75), c[1] + sin(a) * (c[2] + 0.75), atan2(-cos(a), -sin(a)), c[3]])
	for c: Array in R.couloirs:
		var a := Vector2(c[0], c[1]); var d := Vector2(c[2], c[3]) - a; var n := ceili(d.length() / 2.3); var o := d.normalized().orthogonal()
		for i in n + 1: for k: float in [-1.0, 1.0]: var p: Vector2 = a + d * (float(i) / n) + o * k * (c[4] + 0.75); B.append([p.x, p.y, atan2(-o.x * k, -o.y * k), c[5]])
	return B
static func _racines(m: Monde) -> Dictionary: # pans d'ecorce le long des murs, fougeres et champignons-lanternes au pied
	var R: Dictionary = Regions.L.racines; var r := RandomNumberGenerator.new(); r.seed = 5; var L := {"paroi": [], "fougere": [], "champi_geant": [], "champignon": []}; var B := _bords(R)
	for q: Array in B:
		if m.zone(q[0], q[1]).x < 0.55: continue
		var e := r.randf_range(0.95, 1.2); L.paroi.append(Transform3D(Basis(Vector3.UP, q[2] + r.randf_range(-0.12, 0.12)).scaled(Vector3(e, r.randf_range(0.95, 1.35), e)), Vector3(q[0], q[3], q[1])))
		var p := Vector2(q[0], q[1]) + Vector2(sin(q[2]), cos(q[2])) * r.randf_range(1.1, 1.7); var t := r.randf()
		if t < 0.30: L.fougere.append(m.plante(p.x, p.y, r.randf_range(0.8, 1.4), r.randf() * TAU))
		elif t < 0.52: L.champignon.append(m.plante(p.x, p.y, r.randf_range(0.9, 1.7), r.randf() * TAU))
		elif t < 0.60: L.champi_geant.append(m.plante(p.x, p.y, r.randf_range(0.35, 0.6), r.randf() * TAU))
	return L
static func _mines(m: Monde, id := "mines") -> Dictionary: # pans de roche taillee, stalagmites et cristaux de glace au pied
	var R: Dictionary = Regions.L[id]; var r := RandomNumberGenerator.new(); r.seed = 9 if id == "mines" else 14; var L := {"paroi_mine": [], "paroi_mine2": [], "stalactites": [], "stalagmite": [], "cristaux_glace": []}
	for q: Array in _bords(R):
		if m.zone(q[0], q[1]).x < 0.55: continue
		var e := r.randf_range(0.95, 1.2); L["paroi_mine2" if r.randf() < 0.18 else "paroi_mine"].append(Transform3D(Basis(Vector3.UP, q[2] + r.randf_range(-0.12, 0.12)).scaled(Vector3(e, r.randf_range(0.95, 1.3), e)), Vector3(q[0], q[3], q[1])))
		if r.randf() < 0.28: L.stalactites.append(Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3.ONE * r.randf_range(0.7, 1.5)), Vector3(q[0] + sin(q[2]) * 0.75, q[3] + r.randf_range(4.6, 7.4), q[1] + cos(q[2]) * 0.75)))
		var p := Vector2(q[0], q[1]) + Vector2(sin(q[2]), cos(q[2])) * r.randf_range(1.2, 1.6); var t := r.randf(); if m.zone(p.x, p.y).x > -0.3: continue
		if t < 0.16: L.stalagmite.append(m.plante(p.x, p.y, r.randf_range(0.4, 0.8), r.randf() * TAU))
		elif t < 0.40: L.cristaux_glace.append(m.plante(p.x, p.y, r.randf_range(0.5, 1.1), r.randf() * TAU))
	return L
