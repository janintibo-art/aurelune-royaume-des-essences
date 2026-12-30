class_name Sylve extends Node3D
# Chapitre 2 : la foret de Sylve, le village de Sylverine et le donjon de l'Arbre-Mere.
const ELFES := {"orwen": [Vector3(-121.5, 0, -4.8), 1.75], "elowen": [Vector3(-141.2, 0, -10.6), 0.55], "tilia": [Vector3(-127.4, 0, 2.6), -2.2], "fenn": [Vector3(-133.4, 0, 6.6), 2.6]}
const COMBATS := [
	{"id": "d_hall", "c": Vector3(-420, 0, 25), "r": 7.6, "niv": 5, "vagues": [["bogue", "bogue"], ["bogue", "noctuelle", "bogue"]]},
	{"id": "d_tambour", "c": Vector3(-394, 0, 4), "r": 7.6, "niv": 6, "vagues": [["noctuelle", "bogue", "noctuelle"], ["souchard", "bogue"]]}]
const LUMIGNONS := [Vector3(-8.2, 4, 39.5), Vector3(24.8, 4, -32), Vector3(-1.5, 0, 70), Vector3(-70, 4, -10.8), Vector3(-83, 4, 52), Vector3(-95, 5.7, -67)]
const BOLETS := [Vector2(-96.5, 30), Vector2(-79, 41.5), Vector2(-92, 46), Vector2(-85, 27.5), Vector2(-106, -18), Vector2(-94, -21), Vector2(-122, 46)]
const RESINES := [Vector2(-63, 12.5), Vector2(-107, -6), Vector2(-92.5, -3.5), Vector2(-119.0, 41.0), Vector2(-85.5, -47), Vector2(-147, -50)]
var jeu; var m: Monde; var R := {}; var mode_pont := 1.0; var C := {}; var levier := 0.2; var crache_t := 1.0; var ronce: Ronce; var lums: Array[Node3D] = []; var tinte := 2.0; var dit_seve := 0.0
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# le passage : rocher, contrepoids et pont-levis
	C.rocher = jeu._chose("rocher", "rocher2", Vector3(-26.5, 1.55, 5.3)); C.rocher.rotation.y = PI / 2; R.pont = m.poser("pont", -46.3, 6.0); R.pont.position.y = 0.0; R.pont_col = m.boite(Vector3(-41.6, -0.10, 6.0), Vector3(9.6, 0.24, 3.0)); for k: float in [-1.0, 1.0]: m.boite(Vector3(-41.6, 0.5, 6.0 + k * 1.5), Vector3(9.4, 1.0, 0.12))
	m.poser("treuil", -35.6, 1.9, PI / 2 + 1.2); m._cyl(Vector3(-35.6, 0, 1.9), 0.25, 4); C.poids = jeu._chose("contrepoids", "contrepoids", Vector3(-35.0, 2.6, 3.3)); C.poids.libre_y = func() -> float: return lerpf(0.55, 2.7, mode_pont) + 0.05 * sin(jeu.t * 1.4) * mode_pont
	var corde := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.035; cy.bottom_radius = 0.035; cy.height = 1.0; corde.mesh = cy; corde.material_override = Modele.mat("toon", false); add_child(corde); R.corde = corde
	# les souches a REBOND
	for q: Array in [["s_prairie", -4.6, 38.6], ["s_clairiere", 21.0, -30.0], ["s_oree", -70, -5.6], ["s_etang", -84.6, 46.6], ["s_champ", -135.2, 44.6], ["s_falaise", -92, -61.6], ["d_hub", -428.6, 0], ["b1", -427.5, -38], ["b2", -420, -35.5], ["b3", -412.5, -38]]: C[q[0]] = jeu._chose("souche", q[0], Vector3(q[1], m.sol(q[1], q[2]) + 0.5, q[2]))
	_village(); _donjon()
	for e: String in ELFES:
		var a := Acteur.new(e); a.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(a); jeu.pnj[e] = a; var p: Vector3 = ELFES[e][0]; a.position = Vector3(p.x, m.sol(p.x, p.z), p.z); a.rotation.y = ELFES[e][1]; inter.append({"qui": e, "r": 2.3, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return Etat.fait("s_orwen") or e == "orwen", "f": _parler.bind(e)})
	for i in LUMIGNONS.size():
		var l := Modele.creer("lumignon"); l.scale = Vector3.ONE * 0.62; jeu.add_child(l); lums.append(l); var p: Vector3 = LUMIGNONS[i]; inter.append({"p": Vector3(p.x, m.sol(p.x, p.z), p.z), "r": 2.4, "txt": "Rassurer le Lumignon", "si": func() -> bool: return Etat.fait("lumignons") and not Etat.fait("lum_%d" % i), "f": _lumignon.bind(i)})
	for k in 2:
		for q: Vector2 in ([BOLETS, RESINES] as Array)[k]: jeu.recolte(q, "bolet" if k == 0 else "resine", "bolet" if k == 0 else "resine", "Cueillir le bolet-luciole" if k == 0 else "Prendre l'ambre de Sylve")
	R.kite = m.poser("cerf_volant", -139.8, 47.6, 0.7, 1.0, 0.9); R.kite.rotation = Vector3(-0.9, 0.7, 0.4); inter.append({"p": Vector3(-139.8, m.sol(-139.8, 47.6), 47.6), "r": 2.3, "txt": "Prendre le cerf-volant", "si": func() -> bool: return jeu.quetes.etat("cerf_volant") == 1 and Etat.a("cerf_volant") == 0, "f": func() -> void: Etat.ajouter("cerf_volant"); R.kite.visible = false; Sons.jouer("coffre", jeu.heros.global_position); jeu.garder()})
	_lucioles(Vector3(-88, 1.5, 36), Vector3(12, 2.0, 12), 70); _lucioles(Vector3(-136, 5, -4), Vector3(17, 2.5, 17), 80); _lucioles(Vector3(-138, 8, -78), Vector3(14, 3, 14), 80); _lucioles(Vector3(-99, 3.4, -13), Vector3(11, 2, 11), 40); _lucioles(Vector3(-420, 2.6, -2), Vector3(11, 2.5, 11), 50); _lucioles(Vector3(-447, 6.4, -2), Vector3(9, 2, 9), 40); _lucioles(Vector3(-420, 3, -41), Vector3(14, 3, 14), 50)
func _village() -> void:
	for q: Array in [["halle", -145.5, -15.5, 0.72, 4.0], ["maison_elfe", -126.5, -15.0, -0.75, 2.2], ["maison_elfe2", -149.5, 1.0, 1.45, 2.6], ["maison_elfe", -126.0, 9.0, -2.3, 2.2], ["maison_elfe2", -142.0, 10.0, 2.7, 2.6]]: m.poser(q[0], q[1], q[2], q[3], 1.0, -0.05); m._cyl(Vector3(q[1], m.sol(q[1], q[2]), q[2]), q[4], 4.0)
	m.poser("comptoir", -128.6, 1.4, -0.75); m.boite(Vector3(-128.6, m.sol(-128.6, 1.4) + 0.6, 1.4), Vector3(2.7, 1.4, 1.1), -0.75)
	for q: Array in [[-116.5, -5.0, 0.3], [-116.0, -12.0, 2.6], [-131.0, -11.5, 0.0], [-141.5, 2.0, 1.5], [-133.5, 11.5, 3.0], [-133.5, -20.5, 0.4], [-141.0, -20.0, 2.7], [-66, -2.5, 0.0], [-93.5, -6.0, 1.0], [-134.5, -34, 0], [-143.5, -66, 1.2], [-133.0, -66, 2.2], [-81, 25, 1]]: m.poser("lampion", q[0], q[1], q[2]); m._cyl(Vector3(q[0], m.sol(q[0], q[1]), q[1]), 0.12, 2.2)
	for q: Array in [[-117.0, -8.6, 1.45, 1.15], [-51.5, 6.0, PI / 2, 1.25], [-137.0, -67.5, 0.0, 1.35]]:
		m.poser("arche_racine", q[0], q[1], q[2], q[3]); for k: float in [-1.0, 1.0]: m._cyl(Vector3(q[0] + cos(q[2]) * k * 2.75 * q[3], m.sol(q[0], q[1]), q[1] - sin(q[2]) * k * 2.75 * q[3]), 0.55, 3.0)
	for q: Array in [[-60.5, 8.6, 1.3], [-93.0, -9.0, 0.9], [-83.5, 24, 0.2]]: m.poser("panneau", q[0], q[1], q[2])
	for q: Array in [["Sylverine : tout droit\nÉtang aux Lucioles : au sud", -60.5, 8.6], ["Sylverine : à l'ouest\nFalaise des nains : au nord", -93.0, -9.0], ["Champ des Échos : à l'ouest de l'étang", -83.5, 24.0]]: jeu.inter.append({"p": Vector3(q[1], m.sol(q[1], q[2]), q[2]), "r": 1.8, "txt": "Lire le panneau", "si": func() -> bool: return true, "f": func() -> void: jeu.hud.dire([["", q[0]]])})
	# la porte de racines, vers l'allee des Geants
	R.porte1 = m.poser("porte_racine", -137.4, -23.6, 0.0, 1.75); R.porte1_col = m.boite(Vector3(-137.4, 6.0, -23.6), Vector3(8.4, 9, 1.4))
	# l'Arbre-Mere, l'entree des mines
	R.mere = m.poser("arbre_mere", -138, -88.0); m._cyl(Vector3(-138, 5, -88.0), 6.1, 14); var P := Vector3(-138, 0, -81.0); P.y = m.sol(P.x, P.z); R.seuil = P
	jeu.inter.append({"p": P, "r": 3.6, "txt": "Entrer dans l'Arbre-Mère", "si": func() -> bool: return Etat.fait("s_elowen"), "f": _entrer}); m.poser("tunnel_nain", -92, -72.2, 0.0); m.boite(Vector3(-92, 7.5, -72.6), Vector3(5.6, 5, 1.6))
	jeu.inter.append({"p": Vector3(-92, 5.7, -70.6), "r": 2.4, "txt": "Examiner le tunnel", "si": func() -> bool: return Etat.fait("s_oree") and not Etat.fait("m_glace1"), "f": func() -> void: jeu.hud.dire([["nilwen", "L'entrée des mines naines. L'éboulement est gelé dur comme fer."], ["haru", "Il faudrait quelque chose de brûlant." if not Etat.essences.has("brulant") else "BRÛLANT devrait suffire. Reculons un peu."]])})
func _donjon() -> void:
	jeu.inter.append({"p": Vector3(-420, 0, 32.6), "r": 2.2, "txt": "Ressortir au parvis", "si": func() -> bool: return true, "f": _sortir}); m.poser("arche_racine", -420, 33.4, 0, 1.0)
	m.poser("arche_racine", -420, 11.4, 0, 1.05); m.poser("arche_racine", -407.6, 2.2, PI / 2 + 0.18, 1.05); m.poser("arche_racine", -394.4, -7.5, 0.1, 1.05)
	m.poser("tambour", -389.6, 4.0); m._cyl(Vector3(-389.6, 0, 4.0), 1.7, 1.6); jeu.inter.append({"p": Vector3(-389.6, 0, 4.0), "r": 3.2, "txt": "Lire l'Essence du tambour", "si": func() -> bool: return Etat.fait("d_tambour") and not Etat.essences.has("rebond"), "f": func() -> void: jeu._apprendre("rebond", [["haru", "Le mot danse sous la peau du champignon... REBOND !"], ["nilwen", "Pose-le sur une souche et saute dessus. Et sur une bogue... oh, j'ai hâte de voir ça."], ["haru", "Et si une graine tape dessus ?"], ["nilwen", "Elle repartira d'où elle vient, je suppose. Ou vers ce qui l'appelle."]])})
	# la porte aux deux seves
	R.porte2 = m.poser("porte_racine", -420, -16.5, 0.0, 1.5); R.porte2_col = m.boite(Vector3(-420, 4, -16.5), Vector3(7, 9, 1.3))
	# salle des graines
	R.crache = m.poser("crache", -455.4, -2.6, PI / 2, 1.0); m._cyl(Vector3(-455.4, 4, -2.6), 0.7, 1.6); C.caisse = jeu._chose("caisse", "caisse2", Vector3(-449.0, 4.67, 3.4)); C.caisse.bornes = Rect2(-453.0, -7.6, 11.6, 12.4)
	R.cloche = m.poser("cloche", -447.0, -10.4); m._cyl(Vector3(-447.0, 4, -11.0), 0.2, 2.4); jeu.tirs.cloche("d_cloche", R.cloche, _sonner)
	R.seveG = _seve("d_seveG", -440.8, -7.2, "d_cloche"); R.seveD = _seve("d_seveD", -396.0, -41.4, "")
	# salle du levier : axe nord-sud, pierre au sud, Haru au nord
	R.levier = AnimatableBody3D.new(); R.levier.sync_to_physics = true; R.levier.collision_layer = 1; var b := Modele.creer("bascule"); var li: Node3D = b.find_child("levier", true, false); var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = Vector3(7.0, 0.22, 1.5); c.shape = s; c.position.y = 0.03; R.levier.add_child(c); m.poser("bascule", -396, -30.0, PI / 2).find_child("levier", true, false).visible = false
	li.owner = null; b.remove_child(li) if li.get_parent() == b else li.get_parent().remove_child(li); li.position = Vector3.ZERO; R.levier.add_child(li); b.queue_free(); R.levier.position = Vector3(-396, 0.75, -30.0); jeu.add_child(R.levier); m.boite(Vector3(-396, 0.3, -30.0), Vector3(1.9, 0.5, 0.7))
	C.masse = jeu._chose("masse", "masse", Vector3(-396, 1.17, -27.5)); C.masse.libre_y = func() -> float: return 0.75 - sin(levier) * 2.5 + 0.86
	C.masse.pose_fort.connect(_catapulte)
func _seve(id: String, x: float, z: float, si: String) -> Node3D:
	var n := m.poser("seve", x, z); m._cyl(n.position, 0.5, 0.9); jeu.inter.append({"p": n.position, "r": 2.3, "txt": "Éveiller la sève", "si": func() -> bool: return not Etat.fait(id), "f": func() -> void:
		if si != "" and not Etat.fait(si): Sons.jouer("non", n.position); jeu.hud.toast("La sève dort. Elle attend que la clochette chante."); return
		Etat.faire(id); Sons.jouer("apprendre", n.position); Fx.onde(jeu, n.position + Vector3.UP * 0.8, 3.5, Color("#7affc0"), 0.8); Fx.gerbe(jeu, n.position + Vector3.UP * 1.4, Color("#7affc0"), 40, 6, 0.09, 1.0); jeu.garder()
		if Etat.fait("d_seveG") and Etat.fait("d_seveD"): jeu.hud.toast("Les deux sèves coulent : la grande porte de racines s'ouvre !"); Sons.jouer("resolu", jeu.heros.global_position)
		else: jeu.hud.toast("Une sève éveillée. Il en reste une.")}); return n
func _lucioles(c: Vector3, r: Vector3, n: int) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(0.16, 0.16); mm.mesh = q; mm.instance_count = n if Etat.finesse > 0 else n / 2; var g := RandomNumberGenerator.new(); g.seed = n + int(c.x)
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(g.randf_range(-r.x, r.x), g.randf_range(-r.y, r.y), g.randf_range(-r.z, r.z))))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var ma := ShaderMaterial.new(); ma.shader = load("res://shaders/luciole.gdshader"); mi.material_override = ma; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = c; mi.visibility_range_end = 60.0; m.noeuds[Regions.de(c.x)].add_child(mi)
# ------------------------------------------------------------------ etat
func remettre() -> void:
	mode_pont = 0.0 if Etat.fait("pont") else 1.0; R.kite.visible = not Etat.fait("objet_cerf_volant"); R.cloche.rotation.y = 0.0; levier = 0.2
	for e: String in ELFES: jeu.pnj[e].jouer("repos")
	naitre(); _portes(1.0)
func naitre() -> void: # la Reine reprend sa place
	if is_instance_valid(ronce): jeu.ennemis.erase(ronce); ronce.queue_free()
	ronce = Ronce.new(); ronce.jeu = jeu; ronce.process_mode = PROCESS_MODE_PAUSABLE; ronce.position = Vector3(-420, 0, -48.5); jeu.add_child(ronce); ronce.vivant = not Etat.fait("sceau2"); ronce.visible = ronce.vivant; ronce.mur(ronce.vivant)
func _portes(k: float) -> void:
	for q: Array in [["porte1", Etat.fait("s_elowen"), 8.6], ["porte2", Etat.fait("d_seveG") and Etat.fait("d_seveD"), 7.6]]:
		var n: Node3D = R[q[0]]; if not n.has_meta("y"): n.set_meta("y", n.position.y)
		var y: float = n.get_meta("y") - (q[2] if q[1] else 0.0); if q[1] and k < 1.0 and n.position.y > y + 0.2 and n.position.y > n.get_meta("y") - 0.05: Sons.jouer("porte", n.global_position); jeu.secouer(0.1)
		n.position.y = lerpf(n.position.y, y, k); R[q[0] + "_col"].disabled = q[1]
	for s in ["G", "D"]: var g: Node3D = R.porte2.find_child("seve" + s, true, false); g.visible = Etat.fait("d_seve" + s); var x: Node3D = R["seve" + s].find_child("goutte", true, false); x.scale = x.scale.lerp(Vector3.ONE * (1.0 + 0.06 * sin(jeu.t * 3.0) if Etat.fait("d_seve" + s) else (0.55 if s == "D" or Etat.fait("d_cloche") else 0.22)), minf(1.0, k * 1.5))
func mecanismes(dt: float) -> void:
	var h: Vector3 = jeu.heros.global_position
	if h.x < -15.0:
		if C.poids.essence == "lourd" and not Etat.fait("pont"): Etat.faire("pont"); Sons.jouer("porte", R.pont.position); get_tree().create_timer(1.3, false).timeout.connect(func() -> void: Sons.jouer("boum", R.pont.position); Sons.jouer("resolu", jeu.heros.global_position); jeu.secouer(0.25); Fx.gerbe(jeu, Vector3(-37.2, 0.1, 6), Color("#efe6cf"), 24, 5, 0.12); jeu.garder())
	mode_pont = move_toward(mode_pont, 0.0 if Etat.fait("pont") else 1.0, dt * 0.75); R.pont.rotation.z = 1.32 * mode_pont * (2.0 - mode_pont) if mode_pont < 1.0 else 1.32; R.pont_col.disabled = mode_pont > 0.05; if m.ponts.has("sylve") != (mode_pont <= 0.05): m.ponts.erase("sylve"); if mode_pont <= 0.05: m.ponts["sylve"] = [Rect2(-46.4, 4.5, 9.7, 3.0), 0.02]
	var a := C.poids.position + Vector3.UP * 0.6 as Vector3; var bout := Vector3(-35.0, 4.35, 3.3); R.corde.position = (a + bout) / 2; R.corde.scale = Vector3(1, maxf(0.05, bout.y - a.y), 1)
	if h.x < -46.0: _portes(1 - exp(-2.5 * dt))
	for i in lums.size():
		var p: Vector3 = LUMIGNONS[i]; var l := lums[i]; l.visible = not Etat.fait("lum_%d" % i) and jeu.avant.monde == 0; if l.visible: l.global_position = Vector3(p.x, m.sol(p.x, p.z) + 0.25 + 0.12 * sin(jeu.t * 2.0 + i), p.z); l.rotation.y = lerp_angle(l.rotation.y, atan2(h.x - p.x, h.z - p.z), 1 - exp(-3 * dt))
	tinte -= dt
	if tinte <= 0.0: tinte = 2.6; for i in lums.size(): if lums[i].visible and Vector2(h.x - LUMIGNONS[i].x, h.z - LUMIGNONS[i].z).length() < 20.0: Sons.jouer("tinte", lums[i].global_position, 0.5)
	if h.x > -300.0 or h.x < -484.0: return
	# les graines, et le levier
	crache_t -= dt; if crache_t <= 0.0 and h.x < -433.0 and not jeu.heros.bloque: crache_t = 2.1; jeu.tirs.tirer(R.crache.position + Vector3(0.75, 1.05, 0), Vector3(8.0, 0, 0), 7.0); R.crache.scale = Vector3(1.25, 0.8, 1.25); R.crache.create_tween().tween_property(R.crache, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK)
	var haut: bool = C.masse.position.y > 2.4; levier = move_toward(levier, -0.2 if haut else 0.2, dt * (0.6 if haut else 9.0)); R.levier.rotation = Vector3(0, PI / 2, 0); R.levier.basis = Basis(Vector3.RIGHT, levier) * Basis(Vector3.UP, PI / 2)
func _catapulte() -> void:
	var h: Vector3 = jeu.heros.global_position; if absf(h.x + 396.0) < 1.3 and h.z < -30.8 and h.z > -34.4 and h.y < 1.8: jeu.heros.rebondir(22.5); jeu.heros.portee = Vector3(0, 0, -4.4); jeu.heros.portee_t = 1.0; Fx.gerbe(jeu, h, Color("#efe6cf"), 24, 6, 0.12); jeu.secouer(0.2)
func _sonner() -> void:
	Sons.jouer("cloche", R.cloche.global_position); var f: Node3D = R.cloche.find_child("fleur", true, false); var w := f.create_tween(); for i in 5: w.tween_property(f, "rotation:z", 0.5 * (1 if i % 2 == 0 else -1) / (i + 1.0), 0.16)
	w.tween_property(f, "rotation:z", 0.0, 0.2); if Etat.fait("d_cloche"): return
	Etat.faire("d_cloche"); Sons.jouer("resolu", jeu.heros.global_position); jeu.hud.toast("La clochette chante, et la sève ouvre un œil !"); Fx.onde(jeu, R.seveG.position + Vector3.UP, 3.0, Color("#7affc0"), 0.8); jeu.garder()
func bouche(p: Vector3) -> bool: return (C.rocher.essence != "leger" and Vector2(p.x + 26.5, p.z - 5.3).length() < 2.4) or (not R.porte1_col.disabled and absf(p.z + 23.6) < 1.4 and absf(p.x + 137) < 6.0) or (not R.porte2_col.disabled and absf(p.z + 16.5) < 1.3 and p.x < -300.0)
func air() -> String:
	var p: Vector3 = jeu.heros.global_position; if Mines.ici(p): return jeu.mines.air()
	if p.x < -300.0: return "racines"
	return "sylverine" if Vector2(p.x + 136, p.z + 4).length() < 21.0 else "sylve"
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position
	if Mines.ici(p): return jeu.mines.refuge()
	if p.x < -300.0: return Vector3(-420, 0.3, 29) if p.z > -22.0 else Vector3(-420, 0.3, -20)
	var L := [Vector3(-60, 0, 5)]; if Etat.fait("s_orwen"): L.append(Vector3(-131, 0, -5))
	if Etat.fait("pierre_arbre"): L.append(Vector3(-138, 0, -68))
	var b: Vector3 = L[0]; for q: Vector3 in L: if q.distance_to(p) < b.distance_to(p): b = q
	return Vector3(b.x, m.sol(b.x, b.z) + 0.3, b.z)
# ------------------------------------------------------------------ histoire
func _aller(p: Vector3, cap: float) -> void: # change de lieu dans un fondu
	jeu.voyage = true; jeu.heros.bloque = true; jeu.heros.velocity = Vector3.ZERO; jeu.hud.fondu(1.0); await get_tree().create_timer(0.6).timeout; jeu.camps.vider(); jeu.tirs.vider(); jeu._aller_region(p.x); p.y = m.sol(p.x, p.z) + 0.15; var h: Heros = jeu.heros; h.global_position = p; h.sur = p; jeu.pivot = p; h.corps.rotation.y = cap + PI; jeu.lacet = cap; jeu.tangage = -0.25; if jeu.nilwen.visible: jeu.nilwen.rejoindre(p + Vector3(1.0, 0, 0.7), false)
	if jeu.vr: jeu.vr.cap = cap; jeu.vr.recentrer()
	await get_tree().create_timer(0.25).timeout; jeu.hud.fondu(0.0); h.bloque = false; jeu.voyage = false; Sons.musique(jeu._air()); jeu.garder()
func _entrer() -> void: await _aller(Vector3(-420, 0, 29.6), 0.0); jeu.hud.banniere("CŒUR DE L'ARBRE-MÈRE")
func _sortir() -> void: await _aller(Vector3(-138, 0, -73.5), PI)
func _lumignon(i: int) -> void:
	Etat.faire("lum_%d" % i); var n: int = jeu.quetes._compte("lum_"); Sons.jouer("ronde", lums[i].global_position); Fx.gerbe(jeu, lums[i].global_position, Color("#ffe08a"), 30, 5, 0.08, 1.0, 2.0); jeu.hud.toast("Un Lumignon perdu te suit ! (%d sur 6)" % n); jeu._xp(15); jeu.garder()
func _dire(id: String, L: Array, fin := Callable()) -> bool: Etat.faire(id); jeu.hud.dire(L, func() -> void: if fin.is_valid(): fin.call(); jeu.garder()); return true
func histoire(p: Vector3) -> bool: # vrai si quelque chose commence
	if not Etat.fait("aubeclaire"): return false
	if jeu.mines.histoire(p): return true
	if Mines.ici(p): return false
	if not Etat.fait("s_rive") and p.x < -31.0: return _dire("s_rive", [["nilwen", "Le pont de Sylve est levé. Orwen... Mon frère a coupé la route."], ["haru", "Ton frère ? Tu as un frère ?"], ["nilwen", "J'ai un frère fâché. Regarde plutôt le contrepoids, au bout de cette corde. " + ("S'il pesait davantage..." if Etat.essences.has("lourd") else "Il faudrait qu'il pèse davantage. Reviens quand tu sauras comment.")]])
	if p.x > -46.0: return false
	if not Etat.fait("s_oree") and p.x < -60.0: return _dire("s_oree", [["nilwen", "La forêt de Sylve. J'ai grandi dans ces branches."], ["haru", "Elle est magnifique. Et... silencieuse."], ["nilwen", "Trop. Méfie-toi des bogues : elles roulent droit devant. Écarte-toi, puis frappe quand elles sont sur le dos."]], func() -> void: jeu.hud.banniere("CHAPITRE 2 : LA FORÊT QUI S'ENDORT"))
	if not Etat.fait("s_orwen") and p.distance_to(jeu.pnj.orwen.global_position) < 7.0: return _dire("s_orwen", [["orwen", "Halte ! Personne n'entre à Syl... Nilwen ?"], ["nilwen", "Bonjour, Orwen."], ["orwen", "Six hivers. Six hivers sans une lettre, et tu reviens avec un humain."], ["haru", "Euh. Haru. Enchanté."], ["nilwen", "Il lit les Essences. Laisse-nous voir Elowen, tu me crieras dessus après."], ["orwen", "...J'ai une liste. Entrez. Elle est près de la grande halle."]], func() -> void: jeu.hud.banniere("SYLVERINE"))
	if p.x > -300.0:
		if Etat.fait("sceau2") and not Etat.fait("s_fin") and p.z < -60.0: return _fin()
		return false
	if not Etat.fait("d_vu"): return _dire("d_vu", [["haru", "On est... à l'intérieur d'un arbre ?"], ["nilwen", "Dans son cœur. Quand j'étais petite, la sève chantait ici. Écoute. Plus rien."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6: jeu._lancer_combat(c); return true
	if not Etat.fait("d_hub") and p.distance_to(Vector3(-420, 0, 0)) < 9.0: return _dire("d_hub", [["nilwen", "Cette porte de racines a deux yeux éteints. Il faut réveiller les deux sources de sève."], ["haru", "Un passage à l'est, un autre là-haut, à l'ouest. Beaucoup trop haut pour sauter."]])
	if not Etat.fait("d_graines") and p.x < -437.0: return _dire("d_graines", [["haru", "Cette plante crache des graines sans s'arrêter ! Et la clochette, là-bas..."], ["nilwen", "Si une graine la touchait, elle sonnerait. Mais la plante tire toujours tout droit. Il faudrait que quelque chose les renvoie."]])
	if not Etat.fait("d_levier") and p.z < -20.0 and p.x > -407.0: return _dire("d_levier", [["haru", "Une grosse pierre sur un levier. Et une corniche, tout là-haut."], ["nilwen", "Si elle retombait pendant que tu es de l'autre côté..."], ["haru", "Je n'aime pas du tout cette idée. On essaie ?"]])
	if ronce.vivant and Etat.essences.has("rebond") and p.z < -31.5 and p.x < -404.0: jeu.combat = {"id": "ronce"}; jeu.camps.vider(); jeu._clore(Vector3(-420, 0, -41), 14.2); jeu.ennemis.append(ronce); ronce.reveil(); Sons.musique("gardien_ronce"); jeu.hud.banniere("LA REINE-RONCE"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func sceau() -> void:
	Etat.faire("sceau2"); Etat.ajouter("coeur"); Etat.ajouter("page"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	jeu._xp(320); jeu.semer_eclats(ronce.centre(), 20); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique("racines"); await get_tree().create_timer(3.0, false).timeout
	jeu.hud.dire([["nilwen", "Écoute... La sève. Elle chante !"], ["haru", "La Ronce s'est défaite en encre. Et dans l'encre, il y a... une autre page."], ["???", "Tu recouds... ce que j'ai déchiré... Pourquoi ?"], ["haru", "Encore cette voix. Qui es-tu ?"], ["???", "Je ne sais plus. C'est tout le problème."], ["nilwen", "Cette fois, je l'ai entendue aussi."]], func() -> void: jeu.garder(); _sortir())
func _fin() -> bool:
	Etat.faire("s_fin"); jeu.pnj.elowen.position = Vector3(-140.4, m.sol(-140.4, -76.5), -76.5); jeu.pnj.orwen.position = Vector3(-135.6, m.sol(-135.6, -76.5), -76.5); jeu.pnj.elowen.rotation.y = 0.5; jeu.pnj.orwen.rotation.y = -0.5; Fx.gerbe(jeu, Vector3(-138, 14, -80), Color("#8fe6b0"), 80, 9, 0.16, 2.4, -1.0)
	jeu.hud.dire([["elowen", "Regarde les branches, Relieur. L'Arbre-Mère ouvre les yeux."], ["orwen", "Nilwen. Ma liste. J'en ai fait une boule et je l'ai jetée."], ["nilwen", "...Elle était longue ?"], ["orwen", "Un seul mot, en fait. Reste."], ["nilwen", "Je ne peux pas. Mais je reviendrai. Avec des lettres, cette fois."], ["elowen", "Au nord-est, sous la falaise, les nains ont creusé des mines. Un froid étrange en sort. C'est là que l'Encre coule, maintenant."]], func() -> void: jeu.garder(); jeu._lune(); Sons.jouer("niveau", jeu.heros.global_position); jeu.hud.ouvrir("fin2")); return true
func _parler(e: String) -> void:
	if e == "elowen" and Etat.fait("a_arbre") and not Etat.fait("a_souvenir"): _dire("a_souvenir", [["elowen", "Au Seuil, il y a un arbre en escalier. C'est un garçon qui l'a planté pour moi, quand j'étais jeune."], ["elowen", "Il avait tes yeux, et de la colle sur les doigts. J'ai mis cinquante ans à comprendre pourquoi tu me disais quelque chose."], ["haru", "Il a bien poussé."], ["elowen", "Je n'en ai jamais douté. Enfin. Si. Mais pas longtemps."]], func() -> void: Etat.ajouter("coeur")); return
	if e == "elowen" and not Etat.fait("s_elowen"):
		_dire("s_elowen", [["elowen", "Approche, enfant de l'autre rive. Je sens ton odeur de colle et de papier."], ["elowen", "Je suis Elowen. J'ai planté la moitié de ces arbres. L'Arbre-Mère, elle, m'a vue naître."], ["elowen", "Elle s'endort. Quelque chose a pris racine dans son cœur et boit sa sève. Quand elle dormira tout à fait, Sylve oubliera comment pousser."], ["haru", "Alors on va la réveiller."], ["elowen", "Tu dis cela comme on dit bonjour. J'aime bien. La porte de racines s'ouvrira devant toi, au nord."]], func() -> void: jeu.hud.toast("La porte de racines s'ouvre, au nord du village.")); return
	if Etat.fait("s_orwen") and (jeu.quetes.parler(e) or jeu.royaume.parler(e)): return
	var f := Etat.fait("s_fin"); var L: Array = {
		"orwen": [["orwen", "Circulez. Enfin... bonne route. Ma sœur dit que je dois être poli."]] if not f else [["orwen", "Elle m'a écrit. Trois lignes et une tache de confiture. Je l'ai relue neuf fois."]],
		"elowen": [["elowen", "L'Arbre-Mère est au bout de l'allée des Géants, au nord. Marche doucement, elle a le sommeil triste."]] if not f else [["elowen", "Elle bourgeonne. À son âge ! Tu vois, Relieur, il n'est jamais trop tard."]],
		"tilia": [["tilia", "Sirop, rosée, graines qui chatouillent... Regarde, c'est gratuit. Enfin, regarder."]],
		"fenn": [["fenn", "Un jour je serai Relieur. Ou un oiseau. J'hésite."]] if jeu.quetes.etat("cerf_volant") != 1 else [["fenn", "Alors ? Tu l'as ? Il est au champ des Échos, tout en haut !"]]}[e]
	jeu.hud.dire(L, func() -> void: if e == "tilia": jeu.hud.ouvrir("etabli:tilia"))
func objectif() -> String:
	if not Etat.fait("pont"): return "Va en forêt de Sylve : baisse le pont-levis, à l'ouest d'Aubeclaire"
	if not Etat.fait("s_orwen"): return "Traverse la forêt jusqu'à Sylverine"
	if not Etat.fait("s_elowen"): return "Parle à Elowen, près de la grande halle"
	if Etat.fait("sceau2"): return "Retrouve Elowen devant l'Arbre-Mère" if not Etat.fait("s_fin") else (jeu.mines.objectif() if Etat.fait("sceau") else "Retourne au Temple des Poids, au nord d'Aubeclaire")
	if jeu.heros.global_position.x > -300.0: return "Entre dans l'Arbre-Mère, au nord du village"
	if not Etat.essences.has("rebond"): return "Explore le cœur de l'arbre, à l'est"
	if not (Etat.fait("d_seveG") and Etat.fait("d_seveD")): return "Réveille les deux sources de sève"
	return "Passe la porte de racines, et affronte ce qui dort là"
func but() -> Vector3:
	var x: float = jeu.heros.global_position.x
	if not Etat.fait("pont"): return Vector3(-35, 0, 4)
	if not Etat.fait("s_orwen"): return jeu.pnj.orwen.global_position
	if not Etat.fait("s_elowen"): return jeu.pnj.elowen.global_position
	if Etat.fait("sceau2"): return R.seuil if not Etat.fait("s_fin") else (jeu.mines.but() if Etat.fait("sceau") else Vector3(12, 0, -42))
	if x > -300.0: return R.seuil
	if not Etat.essences.has("rebond"): return Vector3(-390, 0, 4)
	return Vector3(-420, 0, -30) if Etat.fait("d_seveG") and Etat.fait("d_seveD") else (R.seveD.position if Etat.fait("d_seveG") or jeu.heros.global_position.z < -12.0 else R.seveG.position)
func apres(_id: String) -> void: pass
