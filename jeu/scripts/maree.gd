class_name Maree extends RoiGivre
# La Vieille Maree. Un : elle prend son souffle, on gele l'eau dans sa gueule. Deux : on gele ses pattes, on grimpe sur sa carapace, on arrache l'encre. Trois : on ne la frappe plus, on lui rend le chant de ses cloches.
const COULEUR := Color("#7fe0d0"); const FIGEE := 13.0
var epines: Array[Node3D] = []; var marche: AnimatableBody3D; var dessus := 0.0; var chant: Array = []; var rendu := 0; var tour := 1; var ecoute := 0.0; var montre := -1; var salve := 0.0; var pres := -1; var pres_t := 0.0; var ronds: Array = []; var piq := 0.0
func _ready() -> void:
	pv = 15000.0; pv0 = 15000.0; large = 2.7; mal_onde = 19.0; modele = Modele.creer("vieille_maree"); add_child(modele)
	for n in ["corps", "coquille", "tete", "patteG", "patteD", "piedG", "piedD"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 2.65; s.height = 2.2; col.shape = s; col.position.y = 1.1; b.add_child(col)
	var c2 := CollisionShape3D.new(); var s2 := CylinderShape3D.new(); s2.radius = 1.7; s2.height = 0.6; c2.shape = s2; c2.position.y = 2.45; b.add_child(c2); add_child(b)
	trace = _marque(BoxMesh.new()); (trace.mesh as BoxMesh).size = Vector3(4.6, 0.04, 12.0); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(0.60, 0.95, 1.0, 0.8)
	for i in 3: var e := Modele.creer("epine_encre"); P.coquille.add_child(e); var a := i * TAU / 3.0 + 0.6; e.position = P.coquille.to_local(modele.to_global(Vector3(cos(a) * 1.15, 2.55, sin(a) * 1.25))) if P.coquille.is_inside_tree() else Vector3(cos(a) * 1.15, 1.65, sin(a) * 1.25); e.scale = Vector3.ONE * 1.15; epines.append(e)
func _exit_tree() -> void:
	super(); if is_instance_valid(marche): marche.queue_free()
	for r in ronds: if is_instance_valid(r): r.queue_free()
	ronds.clear()
func apaiser() -> void:
	vivant = false; mode = "paix"; for e in epines: if is_instance_valid(e): e.queue_free()
	epines.clear()
func centre() -> Vector3: return global_position + Vector3.UP * 1.5
func reveil() -> void: aller("reveil"); Sons.jouer("golem", global_position, 1.0, 0.6); lacet = 0.0
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"] or e == "": return
	Sons.jouer("sceau", global_position); if ouvert > 0.0 or mode == "figee": return
	if phase == 3: _dire("Elle n'a plus besoin qu'on l'arrête. Écoute plutôt ce qu'elle fredonne."); return
	if e != "froid": _dire({"leger": "Elle pèse le poids de la mer. LÉGER ne la chatouille même pas.", "lourd": "Elle est déjà bien assez lourde.", "brulant": "Le feu fait pschitt sur ses écailles.", "collant": "L'eau emporte la glu.", "rebond": "Sa carapace en a vu d'autres."}.get(e, "Ça ne lui fait rien.")); return
	if phase == 1:
		if mode == "aspire": fendre()
		else: _dire("Le givre glisse sur ses écailles. Quand elle prend son souffle, en revanche, sa gueule est pleine d'eau...")
	elif mode != "glisse": _figer()
func fendre() -> void:
	if ouvert > 0.0 or not vivant: return
	aller("nu"); ouvert = NU; bouge = 1.0; Sons.jouer("gel", global_position); Sons.jouer("masque", global_position); jeu.choc(0.06, 0.3); Fx.eclair(jeu, centre() + devant() * 3.6, Color("#d8f7ff"), 2.0); Fx.gerbe(jeu, centre() + devant() * 4.0, Color("#e6fbff"), 40, 7.0, 0.16, 1.0); Fx.chiffre(jeu, global_position + Vector3.UP * 4.4, "La gueule pleine de glace !", Color("#c8f6ff"), 1.1)
	if not Etat.fait("vm_dit"): Etat.faire("vm_dit"); jeu.hud.toast("Elle ne peut plus souffler : c'est le moment !")
func _refermer() -> void: ouvert = 0.0; Sons.jouer("fonte", global_position); Fx.gerbe(jeu, centre() + devant() * 3.6, Color("#d8f7ff"), 24, 6.0, 0.14); aller("nova"); t = 0.3
func _figer() -> void: # ses pattes sont prises ; l'eau gelee fait une marche, du cote de Haru
	aller("figee"); onde_r = -1.0; anneau.visible = false; Sons.jouer("gel", global_position); jeu.choc(0.05, 0.3); Fx.onde(jeu, global_position + Vector3.UP * 0.1, 5.0, Color("#bfe8ff"), 0.6); Fx.chiffre(jeu, global_position + Vector3.UP * 4.4, "Ses pattes sont prises !", Color("#c8f6ff"), 1.0)
	var h: Vector3 = (jeu.heros.global_position - global_position) * Vector3(1, 0, 1); var u := h.normalized() if h.length() > 0.1 else devant(); if u.dot(devant()) > 0.80: u = devant().rotated(Vector3.UP, 0.75) # pas sous le menton
	if is_instance_valid(marche): marche.queue_free()
	marche = AnimatableBody3D.new(); marche.sync_to_physics = false; marche.collision_layer = 1; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.15; s.height = 1.15; c.shape = s; c.position.y = 0.575; marche.add_child(c); var g := Modele.creer("colonne_glace"); g.scale = Vector3(1.25, 1.15, 1.25); marche.add_child(g); jeu.add_child(marche); marche.global_position = Vector3(global_position.x, centre_salle.y, global_position.z) + u * 3.7
	if h.length() < 5.0 and jeu.heros.global_position.y < centre_salle.y + 1.0 and jeu.heros.global_position.distance_to(marche.global_position) < 1.6: jeu.heros.global_position = marche.global_position + u * 1.8 + Vector3.UP * 0.1
	if not Etat.fait("vm_dos"): Etat.faire("vm_dos"); jeu.hud.toast("La glace fait une marche : grimpe sur sa carapace, et arrache l'encre !")
func _degeler() -> void:
	if is_instance_valid(marche): Fx.gerbe(jeu, marche.global_position + Vector3.UP * 0.6, Color("#d8f7ff"), 26, 5.0, 0.14); Sons.jouer("fonte", marche.global_position); marche.queue_free()
	marche = null
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	if phase == 3:
		if jeu.nature != "": Sons.jouer("non", global_position); _dire("Nilwen : « Non, Haru ! C'est fini, l'encre est partie. Elle a juste mal. »"); jeu.nature = ""
		return
	if phase == 2:
		if _sur_dos() and mode == "figee" and piq <= 0.0: _arracher()
		else: Sons.jouer("clang", global_position); _dire("La carapace tient bon. L'encre est plantée dessus, tout en haut. FROID sur elle, et la glace fera une marche.")
		return
	var nu := ouvert > 0.0; var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.6
	else: _dire("Ses écailles l'abritent. Attends qu'elle prenne son souffle, et glace-lui l'eau dans la gueule !")
	if pv <= pv0 * 2.0 / 3.0: pv = pv0 * 2.0 / 3.0; phase = 2; ouvert = 0.0; dit = 0.0; suite = 0; Sons.jouer("golem", global_position, 1.0, 0.6); jeu.secouer(0.3); aller("nova"); jeu.hud.banniere("L'ENCRE LUI COLLE AU DOS"); _dire("Trois épines noires, sur sa carapace. C'est l'encre qui la fait bouger. Il faut monter la chercher !")
func _sur_dos() -> bool: var h: Vector3 = jeu.heros.global_position - global_position; return h.y > 1.9 and Vector2(h.x, h.z).length() < 3.0
func _arracher() -> void:
	piq = 0.55; var h: Vector3 = jeu.heros.global_position; epines.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_to(h) < b.global_position.distance_to(h)); var e: Node3D = epines.pop_front(); var p := e.global_position; e.queue_free()
	pv -= pv0 / 9.0; bouge = 1.0; jeu.choc(0.07, 0.35); Sons.jouer("masque", p); Sons.jouer("ronce", p, 0.7, 1.4); Fx.eclair(jeu, p, Color("#b98aff"), 2.0); Fx.gerbe(jeu, p, Color("#5a3aa8"), 34, 7.0, 0.14, 1.0); Fx.chiffre(jeu, p + Vector3.UP * 1.2, "Arrachée !" if not epines.is_empty() else "La dernière !", Color("#ffe08a"), 1.2)
	if epines.is_empty(): _chanter()
func _chanter() -> void: # l'encre est partie. Il reste a lui rendre la maree
	phase = 3; pv = pv0 / 3.0; dit = 0.0; ouvert = 0.0; onde_r = -1.0; jeu.tirs.vider(); _degeler(); for e in jeu.vivants(): if e is Ennemi: e.partir()
	for q in pics: if is_instance_valid(q.n): q.n.queue_free(); if is_instance_valid(q.c): q.c.queue_free()
	pics.clear(); aller("chante"); salve = 5.0; jeu.heros.rebondir(9.0); jeu.heros.portee = devant() * 6.0; jeu.heros.portee_t = 0.7; jeu.hud.banniere("RENDS-LUI SES CLOCHES"); Sons.jouer("ronde", global_position)
	for i in 3: var q := _place(i); ronds.append(Fx.cercle(jeu, q + Vector3.UP * 0.07, 1.7, Abysse.TEINTES[i]))
	jeu.hud.dire([["maree", "L'encre... elle n'est plus là. Qui est là ? Il fait clair."], ["haru", "Madame Marée ! Vous pouvez vous relever !"], ["maree", "Je ne sais plus comment on fait. Monter, descendre... Il y avait un air. Trois notes. J'ai oublié l'ordre."], ["nilwen", "Elle fredonne, Haru. Écoute : les cloches s'allument quand elle y pense. Sonne-les dans le même ordre !"]], func() -> void: _melodie())
func _place(i: int) -> Vector3: var b: Node3D = jeu.cote.abysse.cloches[i]; var u: Vector3 = (centre_salle - b.global_position) * Vector3(1, 0, 1); return Vector3(b.global_position.x, centre_salle.y, b.global_position.z) + u.normalized() * 2.0
func _melodie() -> void:
	chant = [0, 1, 2]; chant.shuffle(); if tour == 2: var d: int = chant[0]; chant.append(d); chant.append(chant[1])
	_reprendre()
func _reprendre(s := 0.9) -> void: # deja dans la lumiere de la premiere cloche : elle doit pouvoir resonner sans que l'on ressorte
	rendu = 0; montre = 0; ecoute = s; if pres == chant[0]: pres = -1
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; piq = maxf(0.0, piq - dt); bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt); if not vivant or mode == "dort": return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"
	if phase == 3: _fredonner(dt, h, libre); return
	if _sur_dos() and mode != "figee" and ouvert <= 0.0: # elle s'ebroue
		dessus += dt; if dessus > 0.5: dessus = 0.0; var u := d.normalized() if l > 0.2 else devant(); jeu.heros.rebondir(9.0); jeu.heros.portee = u * 7.0; jeu.heros.portee_t = 0.7; Sons.jouer("golem_pas", global_position); _dire("Elle s'ébroue ! Il faudrait d'abord lui geler les pattes." if phase == 2 else "Elle s'ébroue !")
	else: dessus = 0.0
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: _refermer()
		return
	global_position.y = centre_salle.y; if mode in ["suit", "nova", "aspire"] and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp((-2.6 if mode != "aspire" else -1.4) * dt))
	match mode:
		"reveil": if t > 2.4: aller("suit")
		"suit":
			v = v.lerp(devant() * 2.1 * signf(l - 6.4) * float(absf(l - 6.4) > 0.6), 1 - exp(-3 * dt)); _avance(dt); if fmod(t, 0.8) < dt and v.length() > 0.6: Sons.jouer("golem_pas", global_position, 0.5)
			if t > (1.7 if phase == 1 else 1.4) and libre: suite += 1; aller((["nova", "aspire", "vise", "aspire"] if phase == 1 else ["nova", "vise", "lances", "aspire"])[suite % 4])
		"vise":
			var k := t / 1.15; if k < 0.6: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-6 * dt))
			trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, lacet), Vector3(global_position.x, centre_salle.y + 0.07, global_position.z) + devant() * 6.0); trace.material_override.albedo_color.a = 0.15 + 0.45 * k
			if k >= 1.0: aller("glisse"); v = devant() * 15.0; Sons.jouer("golem", global_position, 0.8)
		"glisse":
			_avance(dt); if fmod(t, 0.08) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#d8f7ff"), 8, 4.0, 0.16)
			if not tape and l < 3.5 and h.y < global_position.y + 1.9: tape = true; jeu.heros.recevoir(24.0, global_position, true)
			if t > 0.7: v = Vector3.ZERO; aller("suit")
		"nova": # elle se dresse, retombe, et la vague court au ras du sol
			if t < 0.95: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(3.2, 0.3, 3.2)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 2.8; Sons.jouer("golem_poing", global_position); Sons.jouer("plouf", global_position); jeu.secouer(0.3); Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#d8f7ff"), 40, 8.0, 0.18)
			if t > 1.9: aller("suit")
		"lances":
			if not tape: tape = true; Sons.jouer("magie", global_position, 0.8); for i in 6: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.8)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 14.0: _pic(p, 1.0 + 0.15 * i)
			if t > 1.9: aller("suit")
		"aspire": # elle prend son souffle : c'est la qu'on la gele. Sinon, elle crache
			var g := global_position + devant() * 4.4 + Vector3.UP * 1.5
			if t < 2.5:
				if fmod(t, 0.07) < dt: var o := devant().rotated(Vector3.UP, randf_range(-0.7, 0.7)) * randf_range(2.0, 5.0) + Vector3.UP * randf_range(-1.0, 1.2); Fx.gerbe(jeu, g + o, Color("#bfe8ff"), 2, 1.0, 0.12, 0.4, 0.0)
				if t < dt * 1.5: Sons.jouer("souffle", global_position, 1.0, 0.6); jeu.astuce("vm_souffle", "Elle prend son souffle : FROID, maintenant, dans la gueule !")
				if phase == 1: P.tete.scale = Vector3.ONE * (1.0 + 0.10 * minf(1.0, t))
			elif t < 4.0:
				if suite_tirs < 4 and t > 2.5 + suite_tirs * 0.36: suite_tirs += 1; Sons.jouer("crache", g); for k: float in [-0.36, -0.12, 0.12, 0.36] if suite_tirs % 2 == 0 else [-0.24, 0.0, 0.24]: jeu.tirs.tirer(g, ((h + Vector3.UP * 0.6 - g) * Vector3(1, 0.6, 1)).normalized().rotated(Vector3.UP, k) * 10.5, 15.0, self, true)
			else: suite_tirs = 0; P.tete.scale = Vector3.ONE; aller("suit")
		"figee": if t > FIGEE: _degeler(); aller("nova")
	if mode != "aspire" and suite_tirs > 0: suite_tirs = 0
	if mode != "aspire": P.tete.scale = Vector3.ONE
func _avance(dt: float) -> void:
	global_position += v * dt; var q := (global_position - centre_salle) * Vector3(1, 0, 1); if q.length() > 9.6: q = q.normalized() * 9.6; global_position.x = centre_salle.x + q.x; global_position.z = centre_salle.z + q.z
# ------------------------------------------------------------------ troisieme temps : trois notes
func _fredonner(dt: float, h: Vector3, libre: bool) -> void:
	var c := centre_salle + Vector3(0, 0, -2.0); global_position = global_position.move_toward(Vector3(c.x, centre_salle.y, c.z), dt * 2.0); lacet = lerp_angle(lacet, 0.0, 1 - exp(-2 * dt))
	if not jeu.hud.lignes.is_empty() or chant.is_empty(): return
	var A: Abysse = jeu.cote.abysse; ecoute -= dt
	if montre >= 0: # elle fredonne
		if ecoute <= 0.0: if montre < chant.size(): A.tinter(A.cloches[chant[montre]], chant[montre]); montre += 1; ecoute = 1.0
		if montre >= chant.size() and ecoute <= 0.1: montre = -1; ecoute = 14.0; jeu.astuce("vm_chant", "À toi : entre dans la lumière des cloches, dans le même ordre.")
		return
	if ecoute <= 0.0: _reprendre(); return # pas de reponse : elle recommence
	salve -= dt; if salve <= 0.0 and libre: salve = 6.5; onde_r = 2.8; Sons.jouer("golem_pas", global_position); Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#d8f7ff"), 26, 6.0, 0.15) # la mer lui echappe encore
	var ou := -1; for i in 3: if Vector2(h.x - _place(i).x, h.z - _place(i).z).length() < 1.7: ou = i
	if ou != pres: pres = ou; pres_t = 0.0
	if ou < 0 or not libre or pres_t < 0.0: return
	pres_t += dt; ronds[ou].set_instance_shader_parameter("plein", clampf(pres_t / 0.55, 0, 1)); if pres_t < 0.55: return
	pres_t = -1.0; ronds[ou].set_instance_shader_parameter("plein", 0.0); A.tinter(A.cloches[ou], ou); ecoute = 14.0
	if chant[rendu] != ou: Sons.jouer("non", h); dit = 0.0; _dire("Elle secoue la tête, doucement. Ce n'était pas celle-là. Écoute encore."); _reprendre(1.6); return
	rendu += 1; Fx.chiffre(jeu, h + Vector3.UP * 2.0, "%d / %d" % [rendu, chant.size()], Color("#ffe08a"), 1.0); if rendu < chant.size() and chant[rendu] == ou: pres = -1
	if rendu < chant.size(): return
	if tour == 1: tour = 2; pv = pv0 / 6.0; chant = []; jeu.hud.dire([["maree", "Oui... oui, c'était ça. Et après, il y avait la suite."]], func() -> void: _melodie())
	else: _fin()
func _poses(dt: float) -> void:
	var k := 1 - exp(-6.0 * dt); modele.rotation.y = lacet; var q := temps * 1.6; var va := clampf(v.length() * 0.5, 0.0, 1.0) if mode in ["suit", "glisse"] else 0.0
	var E := {"tete": Vector3(0.05 * sin(q), 0.10 * sin(temps * 0.7), 0), "patteG": Vector3(0, 0.35 * sin(temps * 4.0) * va, 0.06 * sin(q)), "patteD": Vector3(0, 0.35 * sin(temps * 4.0) * va, -0.06 * sin(q)), "piedG": Vector3(0, -0.3 * sin(temps * 4.0) * va, 0), "piedD": Vector3(0, -0.3 * sin(temps * 4.0) * va, 0), "coquille": Vector3.ZERO}; var y := 0.04 * sin(q); var inc := 0.0
	match mode:
		"dort", "paix": E.tete.x = 0.28 + 0.03 * sin(q * 0.5)
		"vise": y = -0.25 * minf(1.0, t); E.tete.x = -0.15; E.patteG.y = 0.6; E.patteD.y = -0.6
		"glisse": E.tete.x = -0.1; E.patteG.y = -0.8; E.patteD.y = 0.8
		"nova": inc = -0.34 * smoothstep(0.0, 0.75, t) if t < 0.88 else 0.0; E.patteG.z = 0.7 if t < 0.88 else -0.1; E.patteD.z = -0.7 if t < 0.88 else 0.1
		"lances": E.tete.x = -0.5
		"aspire": E.tete.x = -0.30 if t < 2.5 else 0.12 + 0.1 * sin(temps * 20.0)
		"nu": E.tete = Vector3(0.40, 0, 0.12 * sin(temps * 5.0)); y = -0.2
		"figee": E.tete = Vector3(-0.1, 0.35 * sin(temps * 3.0), 0); y = -0.12
		"chante": E.tete = Vector3(-0.22 + 0.05 * sin(q), 0.18 * sin(temps * 0.9), 0.10 * sin(temps * 1.1)); y = -0.1
	for n: String in E: P[n].basis = Basis(P[n].basis.get_rotation_quaternion().slerp(Quaternion.from_euler(E[n]), k)).scaled(P[n].scale if n == "tete" else Vector3.ONE)
	modele.position.y = lerpf(modele.position.y, y + absf(inc) * 1.6, k * 1.4); modele.rotation.x = lerp_angle(modele.rotation.x, inc, minf(1.0, (0.1 if inc != 0.0 else 0.35) * dt * 60.0)); modele.scale = Vector3.ONE * (1.0 + 0.03 * bouge * sin(temps * 40.0))
func _fin() -> void:
	vivant = false; pv = 0.0; mode = "paix"; onde_r = -1.0; anneau.visible = false; jeu.tirs.vider(); for r in ronds: if is_instance_valid(r): r.queue_free()
	ronds.clear(); Sons.jouer("niveau", global_position); Fx.onde(jeu, global_position, 12.0, COULEUR, 1.6); Fx.gerbe(jeu, global_position + Vector3.UP * 2.0, Color("#d8fff4"), 70, 8.0, 0.13, 1.6, -1.5); jeu.vaincu(self)
