class_name Commissaire extends RoiGivre
# Le Commissaire-Priseur vend les noms qu'il a voles. Une fois : son maillet se colle a un lot. Deux fois : une caisse REBOND lui renvoie ses caisses. Adjuge : trois copies, une seule porte un vrai nom.
class Double extends Node3D: # une copie : on la touche, elle s'envole en papiers
	var jeu; var maitre; var vivant := true; var mode := "suit"; var essence := ""; var ess_t := 0.0; var pv := 1.0; var pv0 := 1.0; var large := 1.0
	func centre() -> Vector3: return global_position + Vector3.UP * 1.9
	func sceller(_e: String) -> void: envoler("Ce n'était qu'une copie. Cherche celle qui porte un nom lisible.")
	func recevoir(_f: float, _d: Vector3, _g: bool) -> void: if jeu.nature != "": envoler("Une copie ! Les coups n'y font rien : cherche le vrai nom.")
	func graine() -> void: envoler("")
	func envoler(s: String) -> void:
		if not vivant: return
		vivant = false; visible = false; Sons.jouer("pouf", global_position); for i in 3: Fx.gerbe(jeu, global_position + Vector3.UP * (0.8 + i), Color("#fff3dc") if i % 2 == 0 else Color("#5a3aa8"), 16, 5.0, 0.14)
		if s != "": maitre._dire(s)
const COULEUR := Color("#ff9ad0"); var touches := 0; var doubles: Array = []; var lancees := 0; var tag: Label3D; var angle := 0.0; var pik_dit := false; var coup := Vector3.ZERO; var phase_t := 0.0; var ronde := 0.0
func _ready() -> void:
	pv = 1900.0; pv0 = 1900.0; modele = Modele.creer("commissaire"); add_child(modele)
	for n in ["corps", "tete", "brasG", "brasD", "porteG", "porteD", "coeur"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.0; s.height = 3.4; col.shape = s; col.position.y = 1.7; b.add_child(col); add_child(b)
	var d := CylinderMesh.new(); d.top_radius = 1.9; d.bottom_radius = 1.9; d.height = 0.04; d.radial_segments = 36; trace = _marque(d); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(1.0, 0.72, 0.85, 0.8); tag = _nom(self, "ZITA"); tag.visible = false
func _nom(n: Node3D, s: String) -> Label3D: var l := Label3D.new(); l.text = s; l.font_size = 120; l.no_depth_test = true; l.pixel_size = 0.008; l.modulate = Color("#fff3dc"); l.outline_size = 26; l.outline_modulate = Color("#2a1a4a"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.position.y = 4.9; n.add_child(l); return l
func _exit_tree() -> void: super(); _ranger()
func _ranger() -> void:
	for q in doubles: if is_instance_valid(q): jeu.ennemis.erase(q); q.queue_free()
	doubles.clear(); if is_instance_valid(tag): tag.visible = false
func reveil() -> void: aller("reveil"); Sons.jouer("maillet", global_position); phase_t = 0.0
func lots() -> Array: return jeu.bazar.reserve.lots
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	essence = e; ess_t = 5.0; Sons.jouer("sceau", global_position); Modele.param(P.corps, "teinte", Color(Chose.COULEURS[e], 0.5)); if ouvert > 0.0: return
	if phase == 3 and e == "collant" and not doubles.is_empty(): _clouer(); return
	if e == "collant": _dire("La glu glisse sur son vernis. Mais son maillet, lui, touche le sol..." if phase == 1 else "La glu glisse sur son vernis." if phase == 2 else "Attends qu'il se dédouble, et trouve le vrai !")
	elif e == "rebond" and phase == 2: _dire("REBOND, oui, mais pas sur lui : sur une caisse.")
	else: _dire("Son vernis avale le mot. Il faut ruser.")
func graine() -> void: # sa propre caisse lui revient
	if phase != 2 or ouvert > 0.0 or not vivant: return
	touches += 1; bouge = 1.0; Sons.jouer("clang", global_position); Fx.eclair(jeu, centre(), COULEUR, 1.4); Fx.chiffre(jeu, global_position + Vector3.UP * 4.6, "%d / 3" % touches, Color("#ffd0a0"), 1.1); if touches >= 3: touches = 0; fendre()
func fendre() -> void:
	if ouvert > 0.0 or not vivant: return
	aller("nu"); ouvert = NU; bouge = 1.0; Sons.jouer("masque", global_position); jeu.choc(0.06, 0.3); Fx.eclair(jeu, centre(), Color("#ffd0e4"), 2.0); Fx.chiffre(jeu, global_position + Vector3.UP * 4.6, "Son coffre s'ouvre !", Color("#ffd0a0"), 1.1); if not Etat.fait("com_dit"): Etat.faire("com_dit"); jeu.hud.toast("Le coffre à noms est ouvert. Frappe !")
func _refermer() -> void:
	ouvert = 0.0; _ranger()
	for c: Chose in lots(): if c.essence != "": c.sceller(""); jeu.posees.erase(c)
	Sons.jouer("maillet", global_position, 0.8); aller("nova"); t = 0.55
func _clouer() -> void:
	for q in doubles: if is_instance_valid(q): q.envoler("")
	fendre(); if pik_dit: return
	pik_dit = true; jeu.heros.bloque = true; jeu.heros.e.dir = Vector2.ZERO; jeu.hud.dire([["commissaire", "Un nom d'enfant, peu servi ! Qui dit mieux ?"], ["pik", "Moi !"], ["haru", "Pik ?"], ["pik", "Ma boutique, mon grelot, mes deux chaussettes. Tout. Je mise tout."], ["commissaire", "Pour un seul nom ? C'est... c'est beaucoup trop cher. Personne ne..."], ["pik", "Je lui dois trois ans. Frappe, Haru !"]], func() -> void: jeu.heros.bloque = false)
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	var nu := ouvert > 0.0; var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05) * (1.25 if essence != "" and Etat.rang("e2") > 0 else 1.0); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.2, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.6; Fx.eclair(jeu, centre(), Color("#ffd0e4"), 1.0)
	else: _dire(["", "Son coffre est fermé. Colle un lot au sol, et place-toi derrière : son maillet y restera pris.", "Une caisse avec REBOND lui renverrait ses lots.", "Trois commissaires, un seul vrai. Lis les noms, puis COLLANT !"][phase])
	if phase < 3 and pv <= pv0 * (3 - phase) / 3.0:
		phase += 1; pv = maxf(pv, pv0 * (4 - phase) / 3.0 - 60.0); dit = 0.0; suite = 0; phase_t = 0.0; _refermer(); jeu.hud.banniere("DEUX FOIS !" if phase == 2 else "ADJUGÉ !"); _dire("Il jette ses lots ! Une caisse avec REBOND les lui renverrait." if phase == 2 else "La salle perd ses couleurs. Un seul des trois porte un vrai nom."); return
	if pv <= 0.0: _fin()
func _dedoubler() -> void:
	_ranger(); angle = randf() * TAU; tag.visible = true; var faux := ["Z?T?", "—"]; faux.shuffle()
	for i in 2:
		var q := Double.new(); q.jeu = jeu; q.maitre = self; q.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(q); var n := Modele.creer("commissaire"); q.add_child(n); Modele.param(n, "teinte", Color(0.45, 0.42, 0.60, 0.35)); _nom(q, faux[i]); doubles.append(q); jeu.ennemis.append(q); q.global_position = global_position
	Sons.jouer("monde", global_position); Fx.onde(jeu, global_position, 6.0, Color("#8a80b0"), 0.6)
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt); if not vivant or mode == "dort": return
	if not jeu.hud.lignes.is_empty(): return # l'enchere : tout le monde ecoute
	t += dt; phase_t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0: essence = ""; Modele.param(P.corps, "teinte", Color(0, 0, 0, 0))
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: _refermer()
		return
	global_position.y = centre_salle.y; if not mode in ["frappe", "pris"] and l > 0.3 and not (mode == "vise" and t > 0.7): lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-5 * dt))
	match mode:
		"reveil": if t > 2.2: aller("suit")
		"suit":
			var loin: float = [0.0, 4.2, 7.5, 6.0][phase]; v = v.lerp(d.normalized() * 2.7 * signf(l - loin) * float(absf(l - loin) > 0.5), 1 - exp(-4 * dt)); _avance(dt)
			if t > [0.0, 1.5, 1.2, 1.1][phase] and libre:
				suite += 1; var bg: int = jeu.vivants().filter(func(e: Node3D) -> bool: return e is Ennemi).size()
				if phase == 3 and (doubles.is_empty() or not doubles.any(func(q: Variant) -> bool: return is_instance_valid(q) and q.vivant) and suite % 3 == 0): aller("double")
				elif phase == 2 and suite % 3 != 0: lancees = 0; aller("jette")
				elif suite % 7 == 6 and bg == 0: aller("appel")
				elif phase == 1 and suite % 4 == 3: aller("lances")
				else: aller("vise")
		"vise": # un rond rouge suit Haru, puis s'arrete : le maillet y tombe
			if t < 0.7:
				coup = h; coup.y = centre_salle.y
				if l > 5.0: global_position += d.normalized() * minf(7.0 * dt, l - 5.0)
			trace.visible = true; trace.global_transform = Transform3D(Basis(), coup + Vector3.UP * 0.12); trace.material_override.albedo_color = Color(1, 0.25, 0.35, 0.18 + 0.4 * minf(1.0, t / 1.25)); if t > 1.25: aller("frappe")
		"frappe":
			if not tape and t > 0.10:
				tape = true; Sons.jouer("maillet", coup); Sons.jouer("golem_poing", coup, 0.7); jeu.secouer(0.3); Fx.onde(jeu, coup + Vector3.UP * 0.1, 3.0, Color("#ffb0c8"), 0.4); Fx.gerbe(jeu, coup, Color("#efe6cf"), 24, 6.0, 0.13); if Vector2(h.x - coup.x, h.z - coup.z).length() < 1.9 and h.y < coup.y + 1.6: jeu.heros.recevoir(18.0, coup, true)
				for c: Chose in lots(): if c.essence == "collant" and Vector2(c.position.x - coup.x, c.position.z - coup.z).length() < 2.6: Sons.jouer("colle", coup); Fx.gerbe(jeu, coup + Vector3.UP * 0.4, Chose.COULEURS.collant, 30, 5.0, 0.12); jeu.hud.toast("Son maillet est resté collé au lot !"); fendre(); return
			if t > 0.9: aller("suit")
		"jette": # trois caisses, l'une apres l'autre
			if t > 0.7 + 0.8 * lancees: lancees += 1; var p := centre() + d.normalized() * 1.4; p.y = centre_salle.y + 1.15; jeu.tirs.tirer(p, (h + Vector3.UP * 0.7 - p).normalized() * 9.5, 13.0, self); jeu.tirs.L[-1].lot = true; var n: Node3D = Modele.creer("caisse_haute", false); n.scale = Vector3.ONE * 0.5; n.position.y = -0.35; jeu.tirs.L[-1].n.add_child(n); Sons.jouer("pousse", p)
			if lancees >= 3 and t > 3.0: lancees = 0; aller("suit")
		"lances": # des lots tombent du plafond
			if not tape:
				tape = true; Sons.jouer("magie", global_position, 0.8); for i in 5: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.6)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 12.6: _pic(p, 1.0 + 0.16 * i)
			if t > 1.8: aller("suit")
		"nova":
			if t < 0.75: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(1.6, 0.3, 1.6)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 1.2; Sons.jouer("maillet", global_position); jeu.secouer(0.25)
			if t > 1.7: aller("suit")
		"appel":
			if not tape and t > 0.7: tape = true; Sons.jouer("gobelin", global_position, 0.8); for k: float in [-1.0, 1.0]: jeu.naitre("gluau" if k < 0 else "gobelin", centre_salle + Vector3(k * 7.0, 0, 5.0)); jeu.ennemis[-1].niv = 12
			if t > 1.6: aller("suit")
		"double":
			if not tape and t > 0.6: tape = true; _dedoubler()
			if t > 1.0: aller("suit"); ronde = 0.0
	if not doubles.is_empty() and ouvert <= 0.0: # ils tournent autour de la salle
		ronde += dt; angle += dt * 0.5; var L: Array = [self] + doubles
		for i in 3:
			if not is_instance_valid(L[i]) or not L[i].vivant or (i == 0 and mode in ["vise", "frappe", "nova"]): continue
			var a := angle + i * TAU / 3; var q := centre_salle + Vector3(cos(a), 0, sin(a)) * 7.6; L[i].global_position = L[i].global_position.move_toward(q, dt * 6.0)
			if i > 0: L[i].rotation.y = atan2(h.x - L[i].global_position.x, h.z - L[i].global_position.z)
		if ronde > 24.0: _ranger(); suite = 2
func _pic(p: Vector3, d: float) -> void:
	super(p, d); var n: Node3D = pics[-1].n
	for c in n.get_children(): c.queue_free()
	var k := Modele.creer("caisse_haute", false); k.scale = Vector3.ONE * 0.8; n.add_child(k)
func _poses(dt: float) -> void:
	var k := 1 - exp(-(22.0 if mode == "frappe" else 8.0) * dt); modele.rotation.y = lacet; modele.position.y = 0.06 * sin(temps * 2.1) if vivant else 0.0; var nu := ouvert > 0.0 or not vivant
	var E := {"tete": Vector3(0.05 * sin(temps * 1.3), 0, 0.08 * sin(temps * 0.9)), "brasG": Vector3(-0.2 + 0.1 * sin(temps * 1.6), 0, 0.12), "brasD": Vector3(-0.15, 0, -0.10), "corps": Vector3(clampf(v.length() * 0.02, 0, 0.2), 0, 0), "porteG": Vector3(0, 1.9 if nu else 0.0, 0), "porteD": Vector3(0, -1.9 if nu else 0.0, 0)}
	match mode:
		"dort": E.tete.x = 0.3; E.brasD.x = 0.2
		"reveil": E.brasG = Vector3(-2.6, 0, 0.4); E.tete.x = -0.2
		"vise": E.brasD.x = -2.5; E.tete.x = -0.15
		"frappe": E.brasD.x = 0.75; E.corps.x = 0.35
		"jette": E.brasG.x = -1.5 - 0.8 * sin(t * 7.8); E.tete.z = 0.2
		"lances", "appel", "double": E.brasG.x = -2.7; E.brasD.x = -2.4; E.tete.x = -0.3
		"nova": E.brasD.x = -2.4 if t < 0.75 else 0.6
		"nu": E.brasD.x = 0.7; E.corps.x = 0.25 + 0.04 * sin(temps * 9.0); E.tete = Vector3(0.35, 0, 0.25 * sin(temps * 5.0)); E.brasG.x = -0.9
	for n: String in E: P[n].basis = Basis(P[n].basis.get_rotation_quaternion().slerp(Quaternion.from_euler(E[n]), k))
	P.coeur.scale = Vector3.ONE * ((1.15 + 0.15 * sin(temps * 8.0)) if nu else 0.6); modele.scale = Vector3.ONE * (1.0 + 0.05 * bouge * sin(temps * 40.0))
func _fin() -> void: _ranger(); super()
