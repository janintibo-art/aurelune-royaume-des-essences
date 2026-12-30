class_name Ciel extends Node
# Chapitre 8 : les Iles Decousues. Le ballon de Pepin, Ourlebrume et ses Plumins, les pages a ranger, le Moulin sans vent, la Reliure.
const NID := Vector3(42.0, 0, 13.6); const POSE := Vector3(684.6, 8, 50.6); const ARRIVEE := Vector3(687.4, 8, 48.0); const BOUT := Vector3(692.6, 8, 40.6); const VILLAGE := Vector3(726, 9, 32); const MOULIN := Vector3(724, 12, -9.0); const PARVIS := Vector3(772, 17, -54); const PORTE := Vector3(772, 17, -64.2)
const I := {"quai": Vector4(690, 46, 11, 8), "village": Vector4(726, 32, 14, 9), "p1": Vector4(749.5, 18.5, 6, 10), "moulin": Vector4(727, -5.5, 10, 12), "p2": Vector4(760.5, -3.3, 6, 12), "caillou": Vector4(776, -5, 3, 12), "p3": Vector4(765, -24.9, 7, 14), "reliure": Vector4(772, -56, 13, 17), "perdue": Vector4(704.5, 0, 4.5, 11)} # x, z, rayon, hauteur
const GENS := {"bobine": [Vector3(726.0, 9, 28.6), 0.0], "ravel": [Vector3(719.4, 9, 32.0), 1.5], "duvet": [Vector3(732.6, 9, 34.4), -2.0]}
const LETTRES := [Vector3(683.4, 8, 39.2), Vector3(753.4, 10, 16.4), Vector3(719.6, 12, -10.6), Vector3(770.6, 14, -26.6), Vector3(707.4, 11, 2.0)]
const BACS := {"b1": ["quai", "village"], "b2": ["village", "moulin"], "b3": ["p3", "reliure"]}   # une ile qui va et vient entre deux bornes
const MAISONS := [["bobine_rose", 719.4, 39.4, 2.02], ["bobine_bleue", 735.4, 36.6, 2.02], ["bobine_menthe", 722.2, 22.6, 2.02], ["nid_haut", 731.4, 41.6, 1.0], ["nid_haut", 715.6, 30.4, 1.0], ["nid_haut", 735.0, 24.6, 1.0]]
var reliure: Reliure; var jeu; var m: Monde; var C := {}; var R := {}; var dit := {}; var t := 0.0
static func ici(p: Vector3) -> bool: return p.x > 650.0 and p.x < 880.0 or Reliure.ici(p)
static func de(n: String) -> Vector3: var q: Vector4 = I[n]; return Vector3(q.x, q.w, q.y)
static func sens(a: String, b: String) -> Vector3: return ((de(b) - de(a)) * Vector3(1, 0, 1)).normalized()
static func rive(a: String, b: String, l := 0.0) -> Vector3: return de(a) + sens(a, b) * (I[a].z + l)   # au bord de a, cote b ; l metres au-dela
static func quai(a: String, b: String) -> Vector3: var d := sens(a, b); return rive(a, b, 2.5 / maxf(absf(d.x), absf(d.z)) + 0.15) + Vector3.DOWN * 0.12
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func _bute(x: float, z: float, r: float, h: float) -> void: m._cyl(m.au_sol(Vector3(x, 0, z)), r, h)
func _ile(id: String, p: Vector3, buts: Dictionary, tient := false) -> Chose: var c: Chose = jeu._chose("ile", id, p); c.buts = buts; c.tient = tient; C[id] = c; return c
func _borne(id: String, a: String, b: String, cote := 0.0, dans := 1.5) -> Chose: # plantee pres du bord, un peu de cote pour laisser le passage
	var d := sens(a, b); var c: Chose = jeu._chose("borne", id, m.au_sol(rive(a, b, -dans) + Vector3(-d.z, 0, d.x) * cote)); C[id] = c; return c
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# le ballon : un aux Terrasses, un au Debarcadere
	R.ballon = m.poser("ballon", NID.x, NID.z, 0.8); R.mur = m.boite(m.au_sol(NID) + Vector3.UP * 0.6, Vector3(1.7, 1.2, 1.7), 0.8); inter.append({"p": m.au_sol(NID), "r": 2.7, "txt": "Monter dans le ballon", "si": func() -> bool: return Etat.fait("v_appel"), "f": _monter})
	R.ballon2 = m.poser("ballon", POSE.x, POSE.z, 0.6); m.boite(m.au_sol(POSE) + Vector3.UP * 0.6, Vector3(1.7, 1.2, 1.7), 0.6); inter.append({"p": m.au_sol(POSE), "r": 2.7, "txt": "Redescendre à Aubeclaire", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(NID + Vector3(2.6, 0, 1.6), 2.4)})
	# le fil casse, au bout du Debarcadere
	R.bout = m.poser("borne_fil", BOUT.x, BOUT.z, 0.0, 1.25); _bute(BOUT.x, BOUT.z, 0.6, 1.6); inter.append({"p": m.au_sol(BOUT), "r": 2.4, "txt": "Lire l'Essence du fil cassé", "si": func() -> bool: return Etat.fait("v_vu") and not Etat.essences.has("lie"), "f": _lire})
	# les bacs
	for id: String in BACS:
		var a: String = BACS[id][0]; var b: String = BACS[id][1]; _borne("v_%sa" % id, a, b, 1.9); _borne("v_%sb" % id, b, a, 1.9)
		_ile("v_" + id, quai(b, a), {"v_%sa" % id: quai(a, b), "v_%sb" % id: quai(b, a)})
	# les pages qui se rangent pour de bon
	var d := sens("village", "p1"); var c := Vector3(-d.z, 0, d.x); var p := (quai("village", "p1") + quai("p1", "village")) / 2.0; _borne("v_bo1", "village", "p1", -1.8); _ile("v_p1", p + c * 8.0 + Vector3.UP * 0.8, {"v_bo1": p}, true)
	d = sens("p1", "p2"); c = Vector3(-d.z, 0, d.x); var p2 := quai("p1", "p2") + Vector3.UP * 0.55; var p3 := quai("p2", "p1") + Vector3.DOWN * 0.45; _borne("v_bo2", "p1", "p2", 1.8); _borne("v_bo3", "p2", "p1", 1.8)
	_ile("v_p2", p2 - c * 7.5, {"v_bo2": p2}, true); _ile("v_p3", p3 + c * 8.0 + Vector3.UP, {"v_bo3": p3}, true)
	p = (quai("moulin", "perdue") + quai("perdue", "moulin")) / 2.0; d = sens("moulin", "perdue"); _borne("v_bo4", "moulin", "perdue", 1.8); _ile("v_p4", p + Vector3(-d.z, 0, d.x) * 8.0, {"v_bo4": p}, true)
	for k: String in ["v_p1", "v_p2", "v_p3", "v_p4"]: C[k].pris.connect(_rangee.bind(k))
	# deux coussins jumeaux : l'un ici, l'autre sur le caillou, ou attend le crochet du ruban
	for q: Array in [["v_c1", Vector3(763.2, 12.67, -5.6), Rect2(763.1, -6.4, 0.2, 5.4)], ["v_c2", Vector3(774.6, 12.67, -6.6), Rect2(774.5, -6.7, 0.2, 3.1)]]: var x: Chose = _coussin(q[0], q[1]); x.bornes = q[2]
	R.crochet = m.poser("borne_fil", 774.6, -3.6, 0.0, 0.5); R.crochet.position.y -= 0.18
	_ruban("v_ruban", rive("p2", "p3", -0.4), rive("p3", "p2", -0.4)); _ruban("v_moulin", rive("moulin", "p3", -0.4), rive("p3", "moulin", -0.4))
	# Ourlebrume
	for q: Array in MAISONS: m.poser(q[0], q[1], q[2], atan2(VILLAGE.x - q[1], VILLAGE.z - q[2])); _bute(q[1], q[2], 1.75 if q[0] != "nid_haut" else 0.35, 3.0)
	for q: Array in [[727.4, 38.6, 0.2], [718.4, 34.6, 1.2], [729.6, 24.0, 2.7]]: m.poser("linge", q[0], q[1], q[2]); m.boite(m.au_sol(Vector3(q[0], 0, q[1])) + Vector3.UP * 1.1, Vector3(3.5, 2.2, 0.25), q[2])
	for q: Array in [[721.2, 32.8, 0.0], [731.0, 30.6, 2.0], [726.4, 26.4, 1.0], [688.2, 40.0, 0.4], [696.4, 47.4, 2.0], [724.4, 0.4, 1.4], [768.0, -47.0, 0.0], [776.4, -47.0, PI], [761.4, -29.4, 1.0]]: m.poser("aiguille_plantee", q[0], q[1], q[2]); _bute(q[0], q[1], 0.12, 3.0)
	# le Moulin et la Reliure
	R.moulin = m.poser("moulin_vent", MOULIN.x, MOULIN.z, 0.5); _bute(MOULIN.x, MOULIN.z, 2.15, 5.0); R.ailes = R.moulin.find_child("ailes", true, false)
	m.poser("reliure", PORTE.x, PORTE.z); for k in [-1, 1]: m.boite(Vector3(PORTE.x + k * 2.9, 21.4, PORTE.z + 0.2), Vector3(4.4, 8.8, 1.2), -k * 0.32)
	m.boite(Vector3(PORTE.x, 18.8, PORTE.z + 0.95), Vector3(2.4, 3.6, 1.8))
	jeu._coffre("coffre39", 703.2, -1.0, 1.4, 40); jeu._coffre("coffre40", 696.6, 52.4, -2.4, 25); jeu._coffre("coffre41", 768.4, -21.4, 2.4, 30)
	for q: Vector2 in [Vector2(682.6, 42.4), Vector2(699.0, 50.6), Vector2(716.6, 25.8), Vector2(737.0, 31.4), Vector2(752.4, 21.6), Vector2(731.6, -11.8), Vector2(734.0, -1.6), Vector2(757.0, -5.4), Vector2(769.4, -27.6), Vector2(781.4, -52.0), Vector2(763.0, -58.4)]: jeu.recolte(q, "boutons", "bouton", "Cueillir les boutons")
	for e: String in GENS:
		var x := Acteur.new(e); x.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(x); jeu.pnj[e] = x; x.position = m.au_sol(GENS[e][0]); x.rotation.y = GENS[e][1]
		inter.append({"qui": e, "r": 2.4, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return x.visible, "f": _parler.bind(e)})
	for i in LETTRES.size(): var p1 := m.au_sol(LETTRES[i]); var n := m.poser("lettre_vol", p1.x, p1.z, i * 1.3); R["lettre%d" % i] = n; inter.append({"p": p1, "r": 2.0, "txt": "Ramasser la lettre", "si": func() -> bool: return n.visible, "f": _lettre.bind(i)})
	R.vieux = m.poser("grand_ciseau", 728.0, 27.2, -0.3, 0.40)
	inter.append({"p": Vector3(PORTE.x, 17, PORTE.z + 2.6), "r": 2.6, "txt": "Entrer dans la Reliure", "si": func() -> bool: return Etat.fait("v_ouvert"), "f": func() -> void: await jeu.sylve._aller(Reliure.ENTREE, 0.0); jeu.hud.banniere("LA RELIURE")})
	reliure = Reliure.new(); reliure.jeu = jeu; jeu.add_child(reliure); reliure.monter()
	_nuees()
func _coussin(id: String, p: Vector3) -> Chose: var c := Chose.new(); c.jeu = jeu; c.genre = "caisse"; c.id = id; c.forme = "caisse_cousue"; c.cousu = true; c.position = p; c.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(c); jeu.choses.append(c); C[id] = c; return c
func _ruban(id: String, a: Vector3, b: Vector3) -> void: # un pont qui se deroule, metre par metre
	var n := Node3D.new(); m.noeuds.ciel.add_child(n); var l := a.distance_to(b); var k := ceili(l); var v := (b - a) / k; var ba := Basis.looking_at(v.normalized()).scaled(Vector3(1, 1, l / k)); var L := []
	for i in k: var q := Modele.creer("ruban_pont"); n.add_child(q); q.transform = Transform3D(ba, a + v * (i + 0.5) + Vector3.DOWN * 0.5 * sin(PI * (i + 0.5) / k)); L.append(q)
	var s := m.boite((a + b) / 2.0 + Vector3.DOWN * 0.1, Vector3(2.2, 0.2, l)); s.basis = Basis.looking_at(v.normalized()); R[id] = {"n": n, "L": L, "s": s, "a": a, "b": b}
	for i in k: L[i].position = a + v * (i + 0.5)
func derouler(id: String) -> void: # le ruban part de la premiere rive et court jusqu'a l'autre
	var q: Dictionary = R[id]; _tendre(id, true); for i in q.L.size(): var n: Node3D = q.L[i]; n.visible = false; var w := n.create_tween(); w.tween_interval(0.12 * i); w.tween_callback(func() -> void: n.visible = true; Sons.jouer("nav", n.global_position, 0.5, 1.0 + 0.03 * i); Fx.gerbe(jeu, n.global_position, Chose.COULEURS.lie, 5, 2.0, 0.08, 0.5))
func _tendre(id: String, o: bool) -> void:
	var q: Dictionary = R[id]; q.n.visible = o; q.s.set_deferred("disabled", not o); for n: Node3D in q.L: n.visible = true
	if o: m.rubans[id] = [q.a, q.b, 1.0]
	else: m.rubans.erase(id)
var nuees: Array = []
func _nuees() -> void: # des pages qui derivent, et la mer de nuages
	var g := RandomNumberGenerator.new(); g.seed = 8; var ou: Node3D = m.noeuds.ciel
	for i in [10, 18, 26][Etat.finesse]:
		var n := Modele.creer("page_vol"); ou.add_child(n); var c := Vector3(g.randf_range(680, 790), g.randf_range(10, 30), g.randf_range(-75, 65)); n.scale = Vector3.ONE * g.randf_range(0.7, 1.8); nuees.append([n, c, g.randf() * TAU, g.randf_range(3.0, 9.0), g.randf_range(0.05, 0.14)])
		for w in Modele.maillages(n): w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.visibility_range_end = 90.0
	var me := PlaneMesh.new(); me.size = Vector2(1100, 1100); var s := MeshInstance3D.new(); s.mesh = me; s.position = Vector3(730, -9, -7); s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/nuages.gdshader"); ma.set_shader_parameter("bruits", load("res://images/bruits.png")); s.material_override = ma; ou.add_child(s)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = Modele.maillage("nuage", false); mm.instance_count = [26, 40, 60][Etat.finesse]
	for i in mm.instance_count: var a := g.randf() * TAU; var r := g.randf_range(20, 190); var e := g.randf_range(1.6, 4.6) * (0.7 + r / 150.0); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, g.randf() * TAU).scaled(Vector3(e, e * 0.8, e)), Vector3(730 + cos(a) * r, -8.6 + g.randf_range(-1, 2.0), -7 + sin(a) * r)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ou.add_child(mi)
# ------------------------------------------------------------------ l'etat du monde
func remettre() -> void: dit = {}; reliure.remettre(); placer(); for e: String in GENS: jeu.pnj[e].jouer("repos")
func placer() -> void:
	R.vieux.visible = Etat.fait("v_ciseau")
	var o := Etat.fait("v_appel") or Etat.fait("y_fete"); R.ballon.visible = o; R.mur.set_deferred("disabled", not o); for id: String in ["v_ruban", "v_moulin"]: _tendre(id, Etat.fait(id))
	if Etat.fait("v_ruban"): C.v_c2.position.z = -3.6; C.v_c1.position.z = -2.6
func _rangee(id: String) -> void: Etat.faire(id); jeu._xp(150); jeu.secouer(0.1); Sons.jouer("resolu", C[id].position); jeu.hud.toast("L'île s'est rangée. Le fil garde un peu de jeu." if id != "v_p4" else "Une île perdue de moins."); jeu.garder()
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func mecanismes(dt: float) -> void:
	t += dt; reliure.mecanismes(dt); var p: Vector3 = jeu.heros.global_position; if p.x < 650.0 or p.x > 880.0: return
	var li: bool = jeu.quetes.etat("courrier") == 1; for i in LETTRES.size(): var n: Node3D = R["lettre%d" % i]; n.visible = li and not Etat.fait("lcl_%d" % i); n.rotation.y += dt * 0.6
	if Etat.fait("v_moulin"): R.ailes.rotate_object_local(Vector3.BACK, dt * 0.8)
	for q: Array in nuees: var a: float = q[2] + t * q[4]; q[0].position = q[1] + Vector3(cos(a) * q[3], sin(a * 2.3) * 1.2, sin(a) * q[3]); q[0].rotation = Vector3(sin(a * 5.0) * 0.6, -a, cos(a * 4.0) * 0.5)
	if not Etat.fait("v_ruban") and C.v_c2.position.z > -3.75: Etat.faire("v_ruban"); jeu._xp(250); Sons.jouer("resolu", p); derouler("v_ruban"); jeu.hud.toast("Le coussin a décroché le ruban !"); jeu.garder()
	if Etat.essences.has("lie") and jeu.visee is Chose and jeu.visee.genre == "ile" and jeu.visee.tient == false: _indice("bac", "Une île et une borne : le fil les rapproche. Une autre borne, et l'île repart.")
func _lettre(i: int) -> void:
	Etat.faire("lcl_%d" % i); var n: int = jeu.quetes._compte("lcl_"); Fx.gerbe(jeu, R["lettre%d" % i].global_position + Vector3.UP * 0.4, Color("#fff8e6"), 18, 4.0, 0.08, 0.9); Sons.jouer("eclat", jeu.heros.global_position); jeu._xp(70); jeu.hud.toast("Une lettre ! (%d sur 5)%s" % [n, " Rends-les à Ravel." if n == 5 else ""]); jeu.garder()
func lettre_suivante() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return NID
	var b := GENS.ravel[0] as Vector3; var d := 1e9
	for i in LETTRES.size(): if not Etat.fait("lcl_%d" % i) and p.distance_to(LETTRES[i]) < d: d = p.distance_to(LETTRES[i]); b = LETTRES[i]
	return b
func air() -> String: return "livre" if Reliure.ici(jeu.heros.global_position) else "ciel"
func refuge() -> Vector3: # le bord d'ile deja atteint le plus proche
	if Reliure.ici(jeu.heros.global_position): return reliure.refuge()
	var p: Vector3 = jeu.heros.sur; var b := ARRIVEE
	for q: Vector3 in [VILLAGE, de("p1"), Vector3(728, 12, 0), de("p2") + Vector3(-2, 0, 0), de("p3"), Vector3(771, 17, -47)]: if Vector2(q.x - p.x, q.z - p.z).length() < Vector2(b.x - p.x, b.z - p.z).length(): b = q
	return m.au_sol(b) + Vector3.UP * 0.3
# ------------------------------------------------------------------ l'histoire
func _monter() -> void:
	if jeu.vr == null and not jeu.auto: # on voit le sol s'eloigner ; au casque, un simple fondu
		var h: Heros = jeu.heros; h.bloque = true; h.velocity = Vector3.ZERO; h.process_mode = PROCESS_MODE_DISABLED; h.global_position = R.ballon.global_position + Vector3.UP * 0.2; Sons.jouer("flamme", h.global_position); var w := create_tween().set_parallel(); w.tween_property(R.ballon, "position:y", 7.0, 3.2).as_relative().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); w.tween_property(h, "position:y", 7.0, 3.2).as_relative().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD); await get_tree().create_timer(2.7, false).timeout; h.process_mode = PROCESS_MODE_INHERIT
	await jeu.sylve._aller(ARRIVEE, -0.9); R.ballon.position.y = m.sol(NID.x, NID.z)
func _lire() -> void: jeu._apprendre("lie", [["haru", "Le fil a cassé net. Il reste un mot, tordu dans la fibre... LIÉ."], ["nilwen", "Il servait à tenir toutes les îles ensemble ?"], ["haru", "Oui. Chez Papi, on n'a jamais collé une page. On passe un fil. Et on laisse un peu de jeu, sinon ça craque."], ["nilwen", "Alors un mot, et deux bouts. Essaie : l'île qui flotte là-bas, et la bobine au bord."]])
func _appel() -> bool: return _dire("v_appel", [["pepin", "HARU ! IL PLEUT DES PAGES !"], ["nilwen", "...Il a raison. Regarde. Il y en a une dans la soupe."], ["haru", "« Et ils vécurent »... Il manque la suite. Elle est déchirée."], ["dagna", "Ça tombe de là-haut. Il y a des îles, là-haut. Je les prenais pour des nuages carrés."],
	["pepin", "Moi j'ai une machine qui monte ! Elle n'a jamais explosé !"], ["haru", "Tu l'as déjà essayée ?"], ["pepin", "Non. C'est pour ça."]], func() -> void: placer(); jeu.hud.banniere("CHAPITRE 8 : LES ÎLES DÉCOUSUES"))
func histoire(p: Vector3) -> bool: # vrai si quelque chose commence
	if jeu.avant.monde != 0: return false
	if not ici(p): return Etat.fait("y_fete") and not Etat.fait("v_appel") and Royaume.ici(p) and not jeu.lune.fete and _appel()
	if Reliure.ici(p): return reliure.histoire(p)
	if not Etat.fait("v_vu"): return _dire("v_vu", [["haru", "On est... au-dessus de tout."], ["nilwen", "Ne regarde pas en bas. Moi, je regarde en bas pour deux."], ["haru", "Ce sont des pages. Des îles entières, sur des pages. Et entre elles, il n'y a plus rien."], ["nilwen", "Il y avait quelque chose. Là, au bord : un bout de fil."]], func() -> void: jeu.hud.banniere("LES ÎLES DÉCOUSUES"))
	if not Etat.fait("v_port") and Vector2(p.x - VILLAGE.x, p.z - VILLAGE.z).length() < 11.0: return _dire("v_port", [["duvet", "MAMIE ! Y A DES GENS ! Des gens SANS PLUMES !"], ["bobine", "Eh bien, tricote-leur quelque chose, mon poussin."], ["ravel", "Vous avez une adresse ?"], ["haru", "Euh... Aubeclaire. En bas."], ["ravel", "En bas ! Personne n'a jamais répondu, en bas !"],
		["nilwen", "Le fil entre les îles a cassé ?"], ["bobine", "Cassé, non. Coupé. Je vous raconterai. Venez plus près, que je vous voie. Vous êtes très grand, jeune homme."], ["duvet", "Mamie, ça, c'est l'aiguille du réverbère."]], func() -> void: jeu.hud.banniere("OURLEBRUME"))
	if not Etat.fait("v_moulin0") and Vector2(p.x - MOULIN.x, p.z - MOULIN.z).length() < 12.0: return _dire("v_moulin0", [["haru", "Un moulin. Il ne tourne pas."], ["nilwen", "Il n'y a pas un souffle, ici. C'est bizarre, pour un ciel."]])
	if not Etat.fait("v_porte0") and Vector2(p.x - PARVIS.x, p.z - PARVIS.z).length() < 9.0:
		if Etat.fait("v_parvis_c"): return _porte()
		jeu._lancer_combat({"id": "v_parvis_c", "c": PARVIS + Vector3(0, 0, 1.0), "r": 9.4, "niv": 25, "vagues": [["jumeau", "jumeau"], ["jumeau", "ciseau", "jumeau"]]}); return true
	if Etat.fait("v_moulin") and not Etat.fait("v_ouvert") and Vector2(p.x - PARVIS.x, p.z - PARVIS.z).length() < 9.0: return _dire("v_ouvert", [["nilwen", "Haru. La couverture respire."], ["haru", "Le vent la soulève. Un doigt, deux doigts... Ça suffit pour passer."], ["nilwen", "« Ça suffit pour passer. » On écrira ça sur ta tombe."], ["haru", "Quelqu'un coupe, à l'intérieur. Clic. Clic. Tu l'entends ?"]], func() -> void: Sons.jouer("porte", PORTE); Fx.gerbe(jeu, PORTE + Vector3.UP * 2.0, Color("#fff3dc"), 40, 7.0, 0.14, 1.2))
	if Etat.fait("v_porte0") and not Etat.fait("v_moulin") and Vector2(p.x - VENT.x, p.z - VENT.z).length() < 5.0:
		if Etat.fait("v_vent_c"): _souffle_rendu(); return true
		return _dire("v_vent0", [["nilwen", "Haru, là-haut, derrière les ailes. Quelque chose de joufflu."], ["haru", "Elles ont... avalé le vent ?"], ["nilwen", "Elles ont surtout avalé leur politesse. Attention au bord !"]], _voleuses) if not Etat.fait("v_vent0") else _voleuses()
	return false
const VENT := Vector3(728.6, 12, -3.0)
func _voleuses() -> bool: jeu._lancer_combat({"id": "v_vent_c", "c": VENT, "r": 6.4, "niv": 26, "vagues": [["bourrasque", "ciseau"], ["bourrasque", "bourrasque", "ciseau"]]}); return true
func apres(id: String) -> void:
	if id == "v_parvis_c": _porte()
	elif id == "v_vent_c": _souffle_rendu()
	elif id == "v_r_fond": jeu.hud.toast("Clic. Clic. Ça vient du fond.")
func _porte() -> bool: return _dire("v_porte0", [["haru", "C'est un livre. Un livre grand comme une maison."], ["nilwen", "Il est fermé. Et cette couverture pèse plus lourd que la forge de Dagna."], ["haru", "On ne force pas un livre. Une page, ça se tourne avec... un peu de vent."], ["nilwen", "Il n'y en a plus. Même le moulin est arrêté."], ["haru", "Alors quelqu'un l'a pris."]])
func _souffle_rendu() -> void:
	if Etat.fait("v_moulin"): return
	Etat.faire("v_moulin"); jeu._xp(500); Sons.jouer("souffle", MOULIN); Sons.jouer("resolu", MOULIN); Fx.gerbe(jeu, MOULIN + Vector3.UP * 5.0, Color("#ffffff"), 50, 9.0, 0.14, 1.4, 0.0); derouler("v_moulin"); placer(); jeu.garder()
	jeu.hud.dire([["nilwen", "Il tourne ! Oh, ça sent la pluie et le pain."], ["haru", "Et regarde : le ruban du moulin se déroule tout seul. Il va droit vers le nord."], ["nilwen", "Alors, ce livre. On va voir s'il s'ouvre ?"]])
func _parler(e: String) -> void:
	if e == "bobine" and not Etat.fait("v_bobine"):
		_dire("v_bobine", [["bobine", "Avant, le ciel tenait. Une île, un fil, une île. Je recousais les nuages le mardi."], ["haru", "Qui a coupé le fil ?"], ["bobine", "Mon meilleur outil. Le Grand Ciseau. Je l'ai affûté quarante ans."], ["nilwen", "Il s'est retourné contre vous ?"],
			["bobine", "Non. Il a voulu m'aider. Il a vu que le livre s'arrêtait, alors il s'est dit : ce qui dépasse, on le coupe. C'est tout ce qu'il sait faire. Il a coupé, bien droit. C'était très soigné."], ["haru", "Et maintenant ?"], ["bobine", "Il est à la Reliure, tout au nord, là où le fil part. Il coupe encore. Il attend que je lui dise que c'est bien."],
			["nilwen", "On va lui parler."], ["bobine", "Rangez les îles en chemin, voulez-vous ? Vous avez de bons yeux, à deux."]]); return
	if e == "bobine" and Etat.fait("v_ciseau") and not Etat.fait("v_fin"): _clic(); return
	if jeu.quetes.parler(e): return
	var f := Etat.fait("v_fin"); var L: Array = {"bobine": [["bobine", "Je recouds. Un point devant, un point derrière. Le secret, c'est de ne pas trop serrer."]] if not f else [["bobine", "Il coupe les fils qui dépassent, maintenant. Seulement ceux-là. Je lui dis que c'est bien. Il fait clic."]],
		"ravel": [["ravel", "Rue du Nuage, trois. Le nuage a déménagé. Ça arrive tout le temps."]] if not Etat.fait("q_ravel") else [["ravel", "J'ai répondu à ma mère. Quatre pages. Il y a surtout la météo, mais c'est un début."]],
		"duvet": [["duvet", "Tu ne t'approches pas du bord, hein ? Tu me le dirais, si tu t'approchais du bord ?"]] if not Etat.fait("q_duvet") else [["duvet", "Hier, j'ai volé ! De la chaise à la table !"]]}[e]
	jeu.hud.dire(L, func() -> void: if e == "bobine": jeu.hud.ouvrir("etabli:bobine"))
func _clic() -> void: # il attendait qu'on lui dise
	_dire("v_retour", [["bobine", "Qui est là ? J'ai entendu un clic."], ["ciseau", "..."], ["bobine", "Je connais ce clic. Il a besoin d'une goutte d'huile. Approche, grand nigaud. Tu as coupé le ciel."], ["ciseau", "Ça dépassait."], ["bobine", "Bien sûr que ça dépassait. C'est ce qu'il y a de mieux, dans un ourlet. C'est par là qu'on attrape le fil."],
		["ciseau", "J'ai mal coupé ?"], ["bobine", "Tu as coupé très droit. C'était très, très bien coupé. C'est moi qui ne t'ai pas dit d'arrêter."], ["bobine", "Je n'y voyais plus, tu sais. Je n'ai pas osé le dire. J'ai laissé la boîte fermée, et tu as cru que c'était ta faute."], ["ciseau", "Alors c'est bien ?"], ["bobine", "C'est bien. Reste. Tu couperas les fils, et moi je tiendrai le bout."], ["ciseau", "Clic."],
		["duvet", "MAMIE ! LE GRAND MONSTRE POINTU FAIT UN CÂLIN !"], ["haru", "Madame Bobine... le fil bleu, dans la Reliure. Le nœud, au bout. Je l'ai déjà vu."], ["bobine", "Un nœud double, avec une boucle de trop ? C'est celui du jeune homme qui a relié ce livre. Il ne savait pas finir. Il laissait toujours des pages blanches à la fin."], ["nilwen", "Pour qui ?"], ["bobine", "Il a dit : « Pour celui qui viendra après. »"], ["haru", "...C'est le nœud de Papi."]], func() -> void:
			Etat.faire("v_fin"); jeu._xp(1200); Etat.ajouter("page"); Etat.ajouter("bouton", 4); Etat.ajouter("coeur", 1); jeu.hud.banniere("CHAPITRE 8 TERMINÉ"); Sons.jouer("niveau", jeu.heros.global_position); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP * 2.0, Chose.COULEURS.lie, 50, 7.0, 0.12, 1.4); jeu.garder())
func objectif() -> String:
	var p: Vector3 = jeu.heros.global_position; if Reliure.ici(p): return reliure.objectif()
	if Etat.fait("v_ciseau") and not Etat.fait("v_fin"): return "Parle à Bobine, à Ourlebrume"
	if Etat.fait("v_fin"): return "Le ciel tient. Il reste des îles, des quêtes, et des pages blanches"
	if not Etat.fait("v_appel"): return "Pépin crie quelque chose, aux Terrasses"
	if not ici(p): return "Monte dans le ballon de Pépin, aux Terrasses"
	if not Etat.essences.has("lie"): return "Lis le fil cassé, au bord du Débarcadère"
	if p.x < 708.0 and p.z > 30.0: return "LIÉ sur l'île, LIÉ sur la borne : passe à Ourlebrume"
	if not Etat.fait("v_port"): return "Entre dans le village"
	if not Etat.fait("v_bobine"): return "Parle à Bobine, au milieu d'Ourlebrume"
	if not Etat.fait("v_p1"): return "Range l'île, à l'est du village"
	if not Etat.fait("v_p2") or not Etat.fait("v_p3"): return "Range les deux îles vers la page suivante"
	if not Etat.fait("v_ruban"): return "Deux coussins jumeaux : pousse l'un, l'autre suit"
	if not Etat.fait("v_porte0"): return "Rejoins la Reliure, au nord"
	if not Etat.fait("v_moulin"): return "Rends son vent au moulin, au nord du village"
	return "Entre dans la Reliure"
func but() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if Reliure.ici(p): return reliure.but()
	if ici(p) and Etat.fait("v_ciseau"): return GENS.bobine[0]
	if not Etat.fait("v_appel"): return Royaume.C0
	if not ici(p): return NID
	if not Etat.essences.has("lie"): return BOUT
	if p.x < 708.0 and p.z > 30.0: return rive("quai", "village", -1.0)
	if not Etat.fait("v_port"): return VILLAGE
	if not Etat.fait("v_bobine"): return GENS.bobine[0]
	if not Etat.fait("v_p1"): return rive("village", "p1", -1.0)
	if not Etat.fait("v_p2"): return rive("p1", "p2", -1.0)
	if not Etat.fait("v_p3"): return C.v_p2.position
	if not Etat.fait("v_ruban"): return C.v_c1.position
	if Etat.fait("v_porte0") and not Etat.fait("v_moulin"): return VENT
	return rive("p3", "reliure", -1.0) if p.z > -36.0 else PORTE
