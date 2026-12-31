class_name Temples extends Node
# Les petits temples des Premiers Relieurs : six salles cachees dans la vallee, la foret et les mines. Une salle, une idee, un coffre.
# « u » et « v » : le passage et l'alcove de l'entree ; « c » : le centre de la salle ; « mots » : les Essences qu'il faut deja savoir lire.
const L := [
	{"nom": "Temple du Juste Poids", "ou": "val", "u": Vector2(13.4, 31.4), "v": Vector2(20.5, 28.5), "c": Vector2(-1700, 22), "mots": ["leger", "lourd"], "stele": "« LÉGER ne compte pour rien. LOURD compte pour trois. Une caisse vaut un. Et toi, lecteur, combien vaux-tu ? »", "but": "Mets sur le plateau autant de poids que de lampes dorées"},
	{"nom": "Temple du Grand Souffle", "ou": "val", "u": Vector2(1.6, -27.4), "v": Vector2(-6.0, -29.5), "c": Vector2(-1742, 22), "mots": ["leger", "lourd"], "stele": "« Le vent emporte ce qui est LÉGER. Il ne peut rien contre ce qui est LOURD. Tout est de choisir quand. »", "but": "Pose une caisse LOURDE sur la dalle, de l'autre côté du fossé"},
	{"nom": "Temple des Pas de Géant", "ou": "sylve", "u": Vector2(-101.5, -2.2), "v": Vector2(-104.6, 5.0), "c": Vector2(-1784, 22), "mots": ["rebond"], "stele": "« Un géant ne court pas. Il fait un pas, puis l'autre, et il regarde toujours deux pierres plus loin. »", "but": "Traverse le bassin de souche en souche"},
	{"nom": "Temple des Neuf Lanternes", "ou": "sylve", "u": Vector2(-76.4, 38.0), "v": Vector2(-68.6, 40.4), "c": Vector2(-1700, -30), "mots": [], "stele": "« Souffle sur l'une, ses voisines répondent. Ce qui brillait s'éteint, ce qui dormait s'éveille. Neuf flammes ouvrent la porte. »", "but": "Allume les neuf lanternes ensemble"},
	{"nom": "Temple du Petit Feu", "ou": "mines", "u": Vector2(-571.0, -31.2), "v": Vector2(-572.0, -39.4), "c": Vector2(-1742, -30), "mots": ["lourd", "brulant"], "stele": "« Il est tout petit, et il va tout droit. La glace l'arrête, l'eau l'avale, le vent le souffle. Prépare-lui la route. »", "but": "Prépare la route du petit feu, puis appelle-le"},
	{"nom": "Temple des Trois Mots", "ou": "mines", "u": Vector2(-548.2, 39.2), "v": Vector2(-550.6, 46.4), "c": Vector2(-1784, -30), "mots": ["lourd", "rebond", "brulant"], "stele": "« BRÛLANT délivre. LOURD retient. REBOND élève. Un seul mot ne suffit pas : fais-en une phrase. »", "but": "Il faut une caisse pour la dalle, et une autre pour sauter"}]
const DIT := [
	[["haru", "Un plateau, et sept lampes. Quatre sont cerclées d'or."], ["nilwen", "Grand-mère en parlait. Les Premiers Relieurs cachaient une leçon par temple, pour que personne n'oublie comment on lit."], ["haru", "Alors, c'est un exercice ?"], ["nilwen", "Avec un coffre au bout. C'est le meilleur genre d'exercice."]],
	[["nilwen", "Oh, ces têtes ! Elles gonflent les joues depuis trois cents ans."], ["haru", "Les caisses ne passent pas le muret, et nous, on ne passe pas le fossé."], ["nilwen", "Le vent, lui, passe partout."]],
	[["haru", "Le coffre est tout là-haut, de l'autre côté de l'eau."], ["nilwen", "Des souches, des pierres. Tu te souviens que deux mots tiennent en même temps ?"], ["haru", "Et la troisième efface la première. Il faudra bien choisir."]],
	[["haru", "J'en touche une, et les autres bougent."], ["nilwen", "Seulement ses voisines. Devant, derrière, à gauche, à droite."], ["haru", "Pas de mot à lire, cette fois. Juste à réfléchir."], ["nilwen", "Aïe."]],
	[["haru", "Il est minuscule ! Il a des pieds !"], ["nilwen", "Il veut rejoindre l'autel, là-bas. Et il ne fait attention à RIEN."], ["haru", "Alors on fait attention pour lui. Regardons d'abord son chemin, sur le sol."]],
	[["haru", "Une corniche à l'ouest, une porte en hauteur, une dalle. Et une seule caisse."], ["nilwen", "Il y en a une autre, là-haut, prise dans la glace."], ["haru", "Trois mots, dans le bon ordre. Comme une phrase."]]]
const LECON := ["On se compte aussi dans la balance", "Le bon mot, au bon moment", "Regarde deux pas plus loin", "Tout geste touche ses voisins", "Qui part devant a besoin de ceux qui préparent", "Les mots se répondent"]
const PESEES := [4, 7, 3]; const PLATEAU := Vector3(0, 0, 0.5)
const VENT_A := Rect2(-9.0, 2.6, 17.4, 1.8); const VENT_B := Rect2(4.1, -9.4, 1.8, 18.4); const DALLE2 := Vector3(5, 0, -7.4)
const PAS := [["te_s1", Vector2(4.0, 7.8)], ["te_s2", Vector2(-6.4, 3.6)], ["te_s3", Vector2(-5.0, -2.6)], ["te_s4", Vector2(2.7, -7.2)]]; const ILOTS := [Vector2(-2.2, 6.2), Vector2(1.2, -2.6)]
const DEPART4 := [0, 2, 4, 7] # les souffles qui melangent les neuf lanternes ; les memes les rallument
const CHEMIN := [Vector2(-7, 6.2), Vector2(-7, 0), Vector2(0, 0), Vector2(0, 4), Vector2(7, 4), Vector2(7, -6), Vector2(0, -6), Vector2(0, -7.6)]; const FOSSE := Vector2(7, -1); const DALLE5 := Vector3(-4.5, 0, -3.6); const VENT5 := 3.5
const DALLE6 := Vector3(4.6, 0, -3.0)
var jeu; var m: Monde; var C := {}; var R := {}; var t := 0.0; var dit := {}; var pesee := 0; var tient := 0.0; var pese_vu := -1; var allumees: Array = []; var feu := -1.0; var feu_n: Node3D; var pont := 0.0; var pont2 := 0.0; var grilles: Array = []; var lampes: Array = []; var perles: Array = []; var neuf: Array = []; var souffle := 0.0; var tictac := 0.0
static func ici(p: Vector3) -> bool: return p.x < -1650.0
static func salle(p: Vector3) -> int: # la salle ou l'on est, -1 dehors
	if not ici(p): return -1
	var b := 0; var v := Vector2(p.x, p.z)
	for i in L.size(): if v.distance_to(L[i].c) < v.distance_to(L[b].c): b = i
	return b
static func en(i: int, x: float, z: float, y := 0.0) -> Vector3: return Vector3(L[i].c.x + x, y, L[i].c.y + z) # un point de la salle i
static func porte(i: int) -> Vector3: var q: Vector2 = L[i].v; return Vector3(q.x, 0, q.y)
static func sens(i: int) -> Vector2: return (L[i].v - L[i].u).normalized()
static func fini(i: int) -> bool: return Etat.fait("ten_%d" % i)
static func nombre() -> int: return range(L.size()).filter(func(i: int) -> bool: return fini(i)).size()
func _neuve(i: int, g: String, id: String, p: Vector3, avant := Callable()) -> Chose:
	var c := Chose.new(); c.jeu = jeu; c.genre = g; c.id = id; c.position = en(i, p.x, p.z, p.y); c.process_mode = PROCESS_MODE_PAUSABLE
	if avant.is_valid(): avant.call(c)
	jeu.add_child(c); jeu.choses.append(c); C[id] = c; return c
func _zone(i: int, r: Rect2) -> Rect2: return Rect2(r.position + L[i].c, r.size)
func _pose(i: int, nom: String, x: float, z: float, a := 0.0, e := 1.0) -> Node3D: return m.poser(nom, L[i].c.x + x, L[i].c.y + z, a, e)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	for i in L.size():
		var q: Dictionary = L[i]; var d := sens(i); var a := atan2(-d.x, -d.y); var e: Vector2 = q.v + d * 1.7
		m.poser("petit_temple", e.x, e.y, a, 0.9, -0.06); m.boite(Vector3(e.x + d.x * 0.5, m.sol(q.v.x, q.v.y) + 1.7, e.y + d.y * 0.5), Vector3(4.0, 3.6, 1.9), a)
		inter.append({"p": m.au_sol(Vector3(q.v.x + d.x * 0.3, 0, q.v.y + d.y * 0.3)), "r": 2.5, "txt": "Entrer dans le petit temple", "si": func() -> bool: return Etat.fait("aubeclaire") and jeu.avant.monde == 0, "f": _entrer.bind(i)})
		_pose(i, "petit_temple", 0, 17.4, PI); m.boite(en(i, 0, 17.9, 1.7), Vector3(4.4, 3.6, 1.9)); inter.append({"p": en(i, 0, 15.9), "r": 1.9, "txt": "Ressortir", "si": func() -> bool: return true, "f": _sortir.bind(i)})
		_pose(i, "stele_temple", -2.3, 12.6, 0.5); m._cyl(en(i, -2.3, 12.6), 0.4, 1.2); inter.append({"p": en(i, -2.3, 12.6), "r": 1.8, "txt": "Lire la leçon", "si": func() -> bool: return true, "f": func() -> void: jeu.hud.dire([["", q.stele]])})
		var h := m.sol(q.c.x, q.c.y - 15.0); jeu._coffre("coffre%d" % (47 + i), q.c.x, q.c.y - 16.4, 0.0, 30)
		var s := _pose(i, "stele_temple", 2.5, -14.2, -0.7); s.position.y = h; m._cyl(en(i, 2.5, -14.2, h), 0.4, 1.2); inter.append({"p": en(i, 2.5, -14.2, h), "r": 1.7, "txt": "Refermer le livre et ressortir", "si": func() -> bool: return true, "f": _sortir.bind(i)})
		if i != 2: # la porte du fond
			var g := _pose(i, "grille_temple", 0, -10.7); g.position.y = 3.6 if i == 5 else -0.05; g.set_meta("y", g.position.y); grilles.append({"n": g, "c": m.boite(en(i, 0, -10.7, 5.0), Vector3(6.6, 11.0, 0.5))})
		else: grilles.append({})
		if i != 3 and i != 2:
			var o: Vector2 = {1: Vector2(-4.4, 9.6), 4: Vector2(7.7, 7.8)}.get(i, Vector2(4.6, 9.2)); var n := _pose(i, "cloche", o.x, o.y, -0.5); m._cyl(en(i, o.x, o.y), 0.25, 2.4); inter.append({"p": en(i, o.x, o.y), "r": 1.9, "txt": "Tirer la cloche : tout remettre en place", "si": func() -> bool: return not fini(i), "f": func() -> void: Sons.jouer("cloche", n.position); _ranger(i)})
		if Etat.finesse > 0: _lampe(en(i, 0, -1, 7.5), 20.0, 1.0); _lampe(en(i, 0, -14.5, h + 3.4), 8.0, 1.0)
	_poids(); _vent(); _geant(); _lanternes(); _feu(); _mots()
func _lampe(p: Vector3, r: float, f: float) -> void: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#ffe6b4"); l.shadow_enabled = false; l.position = p; m.noeuds.temples.add_child(l)
func _boule(p: Vector3, r: float, c: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = r; s.height = r * 2.0; s.radial_segments = 14; s.rings = 7; var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.albedo_color = c; s.material = a; n.mesh = s; n.position = p; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.noeuds.temples.add_child(n); return n
# ------------------------------------------------------------------ 1. le Juste Poids
func _poids() -> void:
	R.plateau = _pose(0, "plateau_temple", PLATEAU.x, PLATEAU.z); R.plateau.position.y = -0.06
	for k in 2: _neuve(0, "caisse", "te_p%d" % k, Vector3(-6.2 if k == 0 else 6.2, 0.67, 2.0), func(c: Chose) -> void: c.bornes = _zone(0, Rect2(-7.4, -4.6, 14.8, 11.6)))
	for k in 7:
		var a := (k - 3) * 0.36; var p := en(0, sin(a) * 8.3, 0.3 - cos(a) * 8.3); var n := _pose(0, "lanterne_temple", p.x - L[0].c.x, p.z - L[0].c.y); m._cyl(p, 0.42, 1.0); lampes.append(n.find_child("flamme", true, false)); perles.append(_boule(p + Vector3.UP * 1.55, 0.13, Color("#ffcb52")))
	var l := Label3D.new(); l.font_size = 120; l.pixel_size = 0.008; l.outline_size = 30; l.modulate = Color("#9ff4ff"); l.outline_modulate = Color("#2b1f4a"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position = en(0, 0, PLATEAU.z, 2.9); m.noeuds.temples.add_child(l); R.nombre = l
func _sur(c: Chose, p: Vector3, r := 1.1) -> bool: return c.actif and Vector2(c.position.x - p.x, c.position.z - p.z).length() < r
func _pesee_dt(dt: float, h: Vector3) -> void:
	var o := en(0, PLATEAU.x, PLATEAU.z); var n := 0
	for k in 2: if _sur(C["te_p%d" % k], o, 2.9): n += C["te_p%d" % k].poids()
	if Vector2(h.x - o.x, h.z - o.z).length() < 3.0 and h.y < 2.6: n += 1 # debout dessus, ou sur une caisse qui y est
	R.plateau.position.y = lerpf(R.plateau.position.y, -0.06 - 0.010 * n, 1 - exp(-6 * dt))
	if n != pese_vu: pese_vu = n; tient = 0.0; Sons.jouer("dalle", o, 0.5); R.nombre.text = str(n); for k in 7: lampes[k].visible = k < n
	var but: int = PESEES[mini(pesee, 2)]; for k in 7: perles[k].visible = not fini(0) and k < but
	if fini(0): return
	if n == but: tient += dt
	if tient > 1.4: tient = 0.0; pesee += 1; Sons.jouer("resolu", o); Fx.onde(jeu, o + Vector3.UP * 0.2, 4.0, Color("#ffcb52"), 0.6); if pesee > 2: _resolu(0)
	if pesee > 0 and pesee < 3: _indice("pesee%d" % pesee, "Juste ! Les cercles d'or ont changé : %d, maintenant." % PESEES[pesee])
# ------------------------------------------------------------------ 2. le Grand Souffle
func _vent() -> void:
	R.te_da = _pose(1, "dalle", DALLE2.x, DALLE2.z); R.pont = _pose(1, "passerelle_temple", 0.8, -4.5, 0.0, 1.3); R.pont.position.y = 0.02; R.pont_c = m.boite(en(1, 0.8, -1.5, -0.08), Vector3(1.9, 0.2, 6.2)); _pose(1, "souffleur", -10.0, 3.5, PI / 2); m.boite(en(1, -10.0, 3.5, 1.2), Vector3(1.7, 2.4, 2.2)); _pose(1, "souffleur", 5.0, 9.9, PI); m.boite(en(1, 5.0, 9.9, 1.2), Vector3(2.2, 2.4, 1.7))
	for k in 3: _pose(1, "muret_temple", -1.0, 3.0 + 3.0 * k, PI / 2); m.boite(en(1, -1.0, 3.0 + 3.0 * k, 0.22), Vector3(0.5, 0.45, 3.0))
	_neuve(1, "caisse", "te_v", Vector3(-5.4, 0.67, 6.6), func(c: Chose) -> void: c.plane = true; c.bornes = _zone(1, Rect2(-7.4, 2.0, 5.0, 6.0)); c.zones = [_zone(1, Rect2(0.2, 2.0, 8.3, 5.4)), _zone(1, Rect2(4.1, -9.4, 1.8, 4.6))])
func _vent_dt(dt: float, h: Vector3) -> void:
	var c: Chose = C.te_v; var p := Vector2(c.position.x, c.position.z) - L[1].c
	if c.essence == "leger" and c.actif:
		if VENT_A.has_point(p) and p.x < VENT_A.end.x - 0.1: c.position.x += 2.0 * dt
		elif VENT_B.has_point(p) and p.y > VENT_B.position.y + 0.1: c.position.z -= 2.0 * dt
	var q := Vector2(h.x, h.z) - L[1].c; if VENT_A.has_point(q): jeu.heros.rafale += Vector3(1.3, 0, 0)
	elif VENT_B.has_point(q): jeu.heros.rafale += Vector3(0, 0, -1.0)
	souffle -= dt; if souffle <= 0.0: souffle = 0.13; Fx.gerbe(jeu, en(1, randf_range(-8.6, 6.0), 3.5 + randf_range(-0.7, 0.7), randf_range(0.4, 1.7)), Color("#f2fbff"), 2, 0.5, 0.06, 0.7, 0.0); _trait(en(1, randf_range(-8.6, 4.0), 3.5 + randf_range(-0.8, 0.8), randf_range(0.4, 1.8)), Vector3(4.0, 0, 0)); _trait(en(1, 5.0 + randf_range(-0.8, 0.8), randf_range(-5.0, 8.6), randf_range(0.4, 1.8)), Vector3(0, 0, -4.0))
	var o := en(1, DALLE2.x, DALLE2.z); var la := _sur(c, o); R.te_da.position.y = move_toward(R.te_da.position.y, -0.22 if la and c.essence == "lourd" else -0.1, dt * 0.3); pont2 = move_toward(pont2, 1.0 if fini(1) else 0.0, dt * 0.8); R.pont.rotation.x = lerpf(-1.25, 0.0, pont2); R.pont_c.disabled = pont2 < 0.9
	if fini(1): return
	if la and c.essence == "lourd" and c.position.y < 0.8: _resolu(1)
	elif c.essence == "" and p.y < -5.0: _indice("nord", "Elle s'est posée trop légère, ou trop loin. La cloche la ramène.")
var traits: Array = []
func _trait(p: Vector3, v: Vector3) -> void: # un filet de vent : une fine ligne qui file, puis s'efface
	var n: MeshInstance3D = null
	for q: Dictionary in traits: if q.t <= 0.0: n = q.n; q.t = 0.55; q.v = v; break
	if n == null:
		if traits.size() >= 26: return
		n = MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.03, 0.03, 1.5); var a := StandardMaterial3D.new(); a.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; a.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; a.albedo_color = Color(0.95, 1.0, 1.0, 0.45); b.material = a; n.mesh = b; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.noeuds.temples.add_child(n); traits.append({"n": n, "t": 0.55, "v": v})
	n.position = p; n.rotation.y = PI / 2 if absf(v.x) > 0.1 else 0.0; n.visible = true
func _traits_dt(dt: float) -> void: for q: Dictionary in traits: if q.t > 0.0: q.t -= dt; q.n.position += q.v * dt * 1.6; q.n.scale.z = sin(PI * clampf(q.t / 0.55, 0.0, 1.0)) + 0.02; q.n.visible = q.t > 0.0
# ------------------------------------------------------------------ 3. les Pas de Geant
func _geant() -> void:
	for q: Vector2 in ILOTS: var n := _pose(2, "ilot_temple", q.x, q.y); n.position.y = 0.2; m._cyl(en(2, q.x, q.y, -2.4), 1.66, 2.6)
	for q: Array in PAS: var n := _pose(2, "ilot_temple", q[1].x, q[1].y, 0.0, 0.55); n.position.y = -0.68; m._cyl(en(2, q[1].x, q[1].y, -2.4), 0.8, 1.7); _neuve(2, "souche", q[0], Vector3(q[1].x, -0.18, q[1].y))
	for k: float in [-1.0, 1.0]: m.poser("pilier", L[2].c.x + k * 10.9, L[2].c.y + 2.0, k); m.boite(en(2, k * 10.9, 2.0, 3.0), Vector3(2.6, 6.0, 1.4)) # on ne fait pas le tour par le bord
# ------------------------------------------------------------------ 4. les Neuf Lanternes
func _lanternes() -> void:
	for k in 9:
		var p := en(3, (k % 3 - 1) * 3.4, (k / 3 - 1) * 3.4 - 0.4); var n := _pose(3, "lanterne_temple", p.x - L[3].c.x, p.z - L[3].c.y, 0.0, 1.15); m._cyl(p, 0.45, 1.1); neuf.append(n.find_child("flamme", true, false)); jeu.inter.append({"p": p, "r": 1.35, "txt": "Souffler sur la lanterne", "si": func() -> bool: return not fini(3), "f": souffler.bind(k)})
	for k in 9: # les fils de laiton qui relient les voisines
		var a := en(3, (k % 3 - 1) * 3.4, (k / 3 - 1) * 3.4 - 0.4)
		for v: Array in [[Vector2(1.7, 0), k % 3 < 2], [Vector2(0, 1.7), k < 6]]: if v[1]: var b := MeshInstance3D.new(); var s := BoxMesh.new(); s.size = Vector3(2.3 if v[0].x > 0 else 0.12, 0.03, 0.12 if v[0].x > 0 else 2.3); var ma := StandardMaterial3D.new(); ma.albedo_color = Color("#ffcb52"); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.material = ma; b.mesh = s; b.position = a + Vector3(v[0].x, m.sol(a.x + v[0].x, a.z + v[0].y) + 0.03, v[0].y); m.noeuds.temples.add_child(b)
static func voisines(k: int) -> Array:
	var V := [k]; if k % 3 > 0: V.append(k - 1)
	if k % 3 < 2: V.append(k + 1)
	if k > 2: V.append(k - 3)
	if k < 6: V.append(k + 3)
	return V
func _basculer(k: int) -> void: for v: int in voisines(k): allumees[v] = not allumees[v]
func souffler(k: int) -> void:
	_basculer(k); var o := en(3, (k % 3 - 1) * 3.4, (k / 3 - 1) * 3.4 - 0.4, 0.8); Sons.jouer("souffle", o, 0.5)
	for v: int in voisines(k):
		var p := en(3, (v % 3 - 1) * 3.4, (v / 3 - 1) * 3.4 - 0.4, 1.0)
		if allumees[v]: Sons.jouer("flamme", p, 0.35)
		Fx.gerbe(jeu, p, Color("#ffd36b") if allumees[v] else Color("#b8b0c8"), 10, 2.2, 0.08, 0.6, 0.0)
	_flammes(); if not allumees.has(false): _resolu(3)
func _flammes() -> void: for k in 9: neuf[k].visible = allumees[k] or fini(3)
# ------------------------------------------------------------------ 5. le Petit Feu
func _feu() -> void:
	R.foyer = _pose(4, "brasero", -7.0, 7.7); m._cyl(en(4, -7.0, 7.7), 0.55, 1.1); R.autel = _pose(4, "brasero", 0, -9.0, 0.0, 1.2); m._cyl(en(4, 0, -9.0), 0.6, 1.2)
	jeu.inter.append({"p": en(4, -7.0, 7.7), "r": 2.4, "txt": "Appeler le petit feu", "si": func() -> bool: return feu < 0.0 and not fini(4), "f": func() -> void: feu = 0.0; tictac = 0.0; Sons.jouer("flamme", en(4, -7, 7)); Fx.gerbe(jeu, en(4, -7, 6.4, 0.6), Color("#ffb03a"), 16, 3.0)})
	feu_n = Modele.creer("petit_feu"); feu_n.visible = false; m.noeuds.temples.add_child(feu_n)
	for k in CHEMIN.size() - 1: # son chemin, trace au sol
		var a: Vector2 = CHEMIN[k]; var b: Vector2 = CHEMIN[k + 1]; var n := maxi(1, int(a.distance_to(b) / 0.8))
		for j in n: var p := a.lerp(b, (j + 0.5) / n); if p.distance_to(FOSSE) > 2.3: var s := _boule(en(4, p.x, p.y, m.sol(L[4].c.x + p.x, L[4].c.y + p.y) + 0.02), 0.13, Color("#ff9a4a")); s.scale.y = 0.18
	_neuve(4, "gel", "te_gel", Vector3(-3.4, 0.55, 0), func(c: Chose) -> void: c.rotation.y = PI / 2); C.te_gel.pris.connect(func() -> void: Etat.faire("te_gel"); Sons.jouer("fonte", C.te_gel.position); Fx.gerbe(jeu, C.te_gel.position, Color("#d8f7ff"), 24, 4.5, 0.12, 0.9, -3.0); jeu.garder())
	R.te_de = _pose(4, "dalle", DALLE5.x, DALLE5.z); R.pass = _pose(4, "passerelle_temple", 7.0, -3.3); R.pass.position.y = 0.02; R.pass_c = m.boite(en(4, 7.0, -1.0, -0.08), Vector3(1.5, 0.2, 4.7))
	_pose(4, "souffleur", VENT5, 10.0, PI); m.boite(en(4, VENT5, 10.0, 1.2), Vector3(2.2, 2.4, 1.7))
	for q: Array in [["te_f1", Vector3(3.0, 0.67, -2.8)], ["te_f2", Vector3(-3.4, 0.67, 4.4)]]: _neuve(4, "caisse", q[0], q[1], func(c: Chose) -> void: c.bornes = _zone(4, Rect2(-7.4, -7.0, 13.6, 14.6)))
func _abrite() -> bool: # une caisse coupe le vent avant la route
	for k: String in ["te_f1", "te_f2"]: var c: Chose = C[k]; var p := Vector2(c.position.x, c.position.z) - L[4].c; if c.actif and absf(p.x - VENT5) < 0.85 and p.y > 4.8 and p.y < 9.0: return true
	return false
static func sur_chemin(d: float) -> Array: # [ou est le feu, vers ou il va, arrive ?]
	for k in CHEMIN.size() - 1:
		var a: Vector2 = CHEMIN[k]; var b: Vector2 = CHEMIN[k + 1]; var l := a.distance_to(b); if d < l: return [a + (b - a) / l * d, (b - a) / l, false]
		d -= l
	return [CHEMIN[-1], Vector2(0, -1), true]
func _eteindre(pourquoi: String) -> void: var p := feu_n.position; feu = -1.0; feu_n.visible = false; Sons.jouer("fonte", p); Fx.gerbe(jeu, p + Vector3.UP * 0.4, Color("#d8d0e0"), 18, 2.0, 0.16, 0.9, 1.0); jeu.hud.toast(pourquoi)
func _feu_dt(dt: float) -> void:
	var o := en(4, DALLE5.x, DALLE5.z); var tenue: bool = ["te_f1", "te_f2"].any(func(k: String) -> bool: return _sur(C[k], o) and C[k].essence == "lourd"); R.te_de.position.y = move_toward(R.te_de.position.y, -0.22 if tenue else -0.1, dt * 0.3)
	var av := pont; pont = move_toward(pont, 1.0 if tenue or fini(4) else 0.0, dt * 0.9); R.pass.rotation.x = lerpf(-1.25, 0.0, pont); R.pass_c.disabled = pont < 0.9; if av < 1.0 and pont >= 1.0: Sons.jouer("dalle", R.pass.position)
	R.autel.find_child("flamme", true, false).visible = fini(4); souffle -= dt; var ab := _abrite()
	if souffle <= 0.0: souffle = 0.12; _trait(en(4, VENT5 + randf_range(-0.6, 0.6), randf_range(7.4, 8.8) if ab else randf_range(3.2, 8.6), randf_range(0.3, 1.5)), Vector3(0, 0, -3.4))
	if feu < 0.0 or fini(4): return
	feu += dt * 1.5; var q := sur_chemin(feu); var p: Vector2 = q[0]; feu_n.visible = true; feu_n.position = en(4, p.x, p.y, 0.02 + 0.10 * absf(sin(t * 9.0)) + (0.0 if p.distance_to(FOSSE) < 2.8 else m.sol(L[4].c.x + p.x, L[4].c.y + p.y))); feu_n.rotation.y = lerp_angle(feu_n.rotation.y, atan2(q[1].x, q[1].y), 1 - exp(-10 * dt)); feu_n.scale = Vector3.ONE * (1.0 + 0.06 * sin(t * 13.0)); tictac -= dt
	if tictac <= 0.0: tictac = 0.35; Sons.jouer("pas", feu_n.position, 0.5); Fx.gerbe(jeu, feu_n.position + Vector3.UP * 0.7, Color("#ffd36b"), 3, 1.0, 0.05, 0.5, 1.5)
	if q[2]: feu = -1.0; feu_n.visible = false; Sons.jouer("flamme", R.autel.position); Fx.onde(jeu, R.autel.position + Vector3.UP * 0.5, 5.0, Color("#ffb03a"), 0.9); _resolu(4); return
	if C.te_gel.actif and p.distance_to(Vector2(-3.4, 0)) < 1.4: _eteindre("La glace l'a arrêté net. Il faudrait ouvrir la route avant."); return
	if absf(p.x - VENT5) < 0.5 and p.y > 3.4 and p.y < 4.6 and not ab: _eteindre("Pfuit ! Le vent l'a soufflé. Il lui faudrait un abri."); return
	if p.distance_to(FOSSE) < 1.5 and pont < 0.95: _eteindre("Plouf. Il n'a pas regardé, et la passerelle était levée."); return
	for k: String in ["te_f1", "te_f2"]: var c: Chose = C[k]; if c.actif and Vector2(c.position.x - feu_n.position.x, c.position.z - feu_n.position.z).length() < 0.95: jeu.posees.erase(c); c.sceller_doux(); c._consumer(); _indice("miam", "Il a brûlé la caisse en passant. Elle va revenir.")
# ------------------------------------------------------------------ 6. les Trois Mots
func _mots() -> void:
	R.te_ds = _pose(5, "dalle", DALLE6.x, DALLE6.z); var sol := _zone(5, Rect2(-7.4, -7.0, 14.8, 14.0)); var pied := _zone(5, Rect2(-2.5, -9.2, 5.0, 3.0))
	_neuve(5, "caisse", "te_m1", Vector3(1.6, 0.67, 4.6), func(c: Chose) -> void: c.bornes = sol; c.zones = [pied])
	_neuve(5, "caisse", "te_m2", Vector3(-11.0, 4.67, 0.8), func(c: Chose) -> void: c.bornes = sol; c.zones = [pied, _zone(5, Rect2(-12.0, -1.2, 6.0, 3.4))])
	_neuve(5, "gel", "te_gel2", Vector3(-11.0, 4.5, 0.8)); C.te_gel2.pris.connect(func() -> void: Etat.faire("te_gel2"); Sons.jouer("fonte", C.te_gel2.position); Fx.gerbe(jeu, C.te_gel2.position, Color("#d8f7ff"), 30, 4.5, 0.12, 0.9, -3.0); jeu.garder())
func _mots_dt(dt: float) -> void:
	var a: Chose = C.te_m1; var b: Chose = C.te_m2; b.hors = C.te_gel2.actif; var o := en(5, DALLE6.x, DALLE6.z)
	if C.te_gel2.actif: b.pousse = Vector3.ZERO
	elif b.position.y < 3.0 and b.position.x < L[5].c.x - 6.7: b.position.x = move_toward(b.position.x, L[5].c.x - 6.7, 3.0 * dt) # elle roule un peu, pour qu'on puisse passer derriere
	if b.position.y < 3.0 and absf(a.position.x - b.position.x) < 1.3 and absf(a.position.z - b.position.z) < 1.3 and absf(a.position.y - b.position.y) < 1.0: jeu.posees.erase(a); a.revenir(); _indice("ecart", "La caisse du dessous a fait un bond de côté.")
	var tenue: bool = [a, b].any(func(c: Chose) -> bool: return _sur(c, o) and c.essence == "lourd" and c.position.y < 0.8); R.te_ds.position.y = move_toward(R.te_ds.position.y, -0.22 if tenue else -0.1, dt * 0.3); R.tenue = tenue
# ------------------------------------------------------------------ commun
func _entrer(i: int) -> void:
	for e: String in L[i].mots: if not Etat.essences.has(e): jeu.hud.toast("La porte dort. Il te manque un mot : %s." % Chose.NOMS[e]); Sons.jouer("non", porte(i)); return
	if not fini(i): _ranger(i)
	await jeu.sylve._aller(en(i, 0, 14.4), 0.0); jeu.hud.banniere(L[i].nom.to_upper())
func _sortir(i: int) -> void: var d := sens(i); await jeu.sylve._aller(porte(i) - Vector3(d.x, 0, d.y) * 1.4, atan2(d.x, d.y))
func _ranger(i: int) -> void:
	match i:
		0: pesee = 0; tient = 0.0; for k in 2: C["te_p%d" % k].revenir()
		1: C.te_v.revenir()
		2: for q: Array in PAS: jeu.posees.erase(C[q[0]]); C[q[0]].sceller_doux()
		3:
			allumees = [true, true, true, true, true, true, true, true, true]; for k: int in DEPART4: _basculer(k)
			_flammes()
		4:
			feu = -1.0; feu_n.visible = false; for k: String in ["te_f1", "te_f2"]: C[k].revenir()
		5: for k: String in ["te_m1", "te_m2"]: C[k].revenir()
func remettre() -> void: dit = {}; pese_vu = -1; for i in L.size(): _ranger(i)
func _portes_dt(k: float) -> void:
	for i in L.size():
		if grilles[i].is_empty(): continue
		var o: bool = fini(i) or i == 5 and R.get("tenue", false); var n: Node3D = grilles[i].n; var y: float = n.get_meta("y"); n.position.y = lerpf(n.position.y, y - (5.4 if o else 0.0), k); grilles[i].c.disabled = o and n.position.y < y - 1.6 or fini(i)
func _resolu(i: int) -> void:
	if fini(i): return
	Etat.faire("ten_%d" % i); var h: Vector3 = jeu.heros.global_position; Sons.jouer("resolu", h); Sons.jouer("porte", en(i, 0, -10.7)); jeu.secouer(0.12); jeu._xp(160); jeu.hud.toast("Leçon apprise : « %s ». (%d temples sur %d)" % [LECON[i], nombre(), L.size()]); jeu.garder()
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func _dire(id: String, D: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, D, fin)
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position; t += dt
	if not ici(p):
		if jeu.avant.monde == 0 and Etat.fait("aubeclaire"): for i in L.size(): if not Etat.fait("tev_%d" % i) and Vector2(p.x, p.z).distance_to(L[i].v) < 9.0: Etat.faire("tev_%d" % i); Sons.jouer("tinte", porte(i)); jeu.hud.toast("Un petit air de cloche vient d'une fente, tout près. Un passage caché ?")
		return
	_portes_dt(1 - exp(-2.4 * dt)); _traits_dt(dt); var s := salle(p)
	match s:
		0: _pesee_dt(dt, p)
		1: _vent_dt(dt, p)
		4: _feu_dt(dt)
		5: _mots_dt(dt)
	if s in [2, 5] and not fini(s) and p.y > 3.4 and p.z < L[s].c.y - 11.3 and jeu.heros.is_on_floor(): _resolu(s)
func histoire(p: Vector3) -> bool:
	if not ici(p): return false
	var i := salle(p); Sons.musique(air()); if not Etat.fait("tee_%d" % i): return _dire("tee_%d" % i, DIT[i])
	if nombre() == L.size() and Etat.fait("coffre%d" % (47 + i)) and not Etat.fait("te_loupe"):
		return _dire("te_loupe", [["haru", "Au fond du dernier coffre, il y a une loupe. Et un mot."], ["", "« Tu as lu nos six leçons. Voici de quoi lire le reste. Les Premiers Relieurs. »"], ["nilwen", "Fais voir la carte à travers... Haru ! Les coffres ! On voit tous les coffres !"]], func() -> void: Etat.ajouter("loupe"); Sons.jouer("niveau", jeu.heros.global_position); jeu.hud.banniere("LOUPE DES PREMIERS RELIEURS"))
	return false
func air() -> String: return "petits_temples"
func refuge() -> Vector3: return en(maxi(0, salle(jeu.heros.global_position)), 0, 14.4, 0.3)
func objectif() -> String: var i := salle(jeu.heros.global_position); return L[i].but if not fini(i) else ("Ouvre le coffre du fond" if not Etat.fait("coffre%d" % (47 + i)) else "Ressors du temple")
func but() -> Vector3: var i := salle(jeu.heros.global_position); return en(i, 0, 16.0) if Etat.fait("coffre%d" % (47 + i)) else en(i, 0, -15.0)
