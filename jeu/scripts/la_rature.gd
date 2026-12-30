class_name LaRature extends RoiGivre
# La Rature. Un : elle court rayer ce qu'on dessine, et s'y oublie. Deux : elle se cache parmi ses brouillons, une lanterne montre la vraie. Trois : on ne la frappe plus, on la redessine.
const COULEUR := Color("#b08cff"); const FORCE := 28.0; const MANQUE := [["caisse", 0.6, "Un socle, pour qu'elle se tienne droite."], ["bolet", 2.7, "Un chapeau rond. Il l'aimait bien."], ["lanterne", 4.8, "Et une lumière, à la place du cœur."]]
var doubles: Array = []; var vraie := 0; var proie: Echo; var dernier := ""; var angle := 0.0; var tour := 0.0; var lumiere := 0.0; var places: Array = []; var points := 0; var levee := 0.0; var finie := false
func _ready() -> void:
	pv = 21500.0; pv0 = 21500.0; large = 1.3; mal_onde = 21.0; modele = Modele.creer("la_rature"); add_child(modele)
	for n in ["corps", "tete", "brasG", "brasD"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.0; s.height = 4.0; col.shape = s; col.position.y = 2.0; b.add_child(col); add_child(b)
	trace = _marque(BoxMesh.new()); (trace.mesh as BoxMesh).size = Vector3(2.2, 0.04, 13.0); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(0.80, 0.68, 1.0, 0.8)
func ranger() -> void:
	for d in doubles: if is_instance_valid(d): d.queue_free()
	for q in places: if is_instance_valid(q.n): q.n.queue_free()
	doubles.clear(); places.clear(); modele.visible = true
func centre() -> Vector3: return global_position + Vector3.UP * (2.4 + levee)
func reveil() -> void: aller("reveil"); Sons.jouer("effacer", global_position, 1.0, 0.6)
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"] or e == "": return
	Sons.jouer("sceau", global_position); if ouvert > 0.0: return
	_dire(["", "Le mot est rayé avant d'avoir touché. Mais elle ne résiste pas à un dessin : donne-lui-en un.", "Quatre silhouettes, une seule vraie. Il faudrait y voir plus clair.", "Elle ne se défend plus. Il lui manque des morceaux : dessine-les, là où l'or les attend."][phase])
func fendre() -> void:
	if ouvert > 0.0 or not vivant: return
	aller("nu"); ouvert = NU; bouge = 1.0; Sons.jouer("masque", global_position); jeu.choc(0.06, 0.3); Fx.eclair(jeu, centre(), COULEUR, 2.0); Fx.chiffre(jeu, global_position + Vector3.UP * 5.2, "Elle s'oublie !" if phase == 1 else "Trouvée !", Color("#ffe08a"), 1.2)
	if not Etat.fait("lr_dit"): Etat.faire("lr_dit"); jeu.hud.toast("Penchée sur le dessin, elle ne te voit plus : frappe !")
func _refermer() -> void:
	ouvert = 0.0; Sons.jouer("effacer", global_position); if phase == 2: _cacher()
	else: aller("nova"); t = 0.3
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	if phase == 3: if jeu.nature != "": _dire("Nilwen : « Arrête, Haru ! Elle pleure. Dessine, plutôt ! »")
	if phase == 3: return
	var nu := ouvert > 0.0; if phase == 2 and not nu: return
	var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "encre", global_position)
	if nu: bouge = 0.6; Fx.eclair(jeu, centre(), Color("#fff0c0"), 0.8)
	else: _dire("La lame passe entre les traits. Un croquis, posé loin de toi, l'attirerait sûrement...")
	if pv <= pv0 * (3 - phase) / 3.0:
		pv = pv0 * (3 - phase) / 3.0; phase += 1; ouvert = 0.0; dit = 0.0; suite = 0
		if phase == 2: jeu.hud.banniere("ELLE SE CACHE DANS SES BROUILLONS"); _cacher(); _dire("Quatre dames barrées, une seule vraie. Une lanterne, sur leur chemin, montrerait laquelle.")
		else: _redessiner()
# ------------------------------------------------------------------ deuxieme temps : parmi ses brouillons
func _cacher() -> void:
	for c: Echo in jeu.croquis.L.duplicate(): if c.quoi == "lanterne": jeu.croquis.retirer(c)
	ranger(); aller("cache"); tour = -1.0; lumiere = 0.0; mur(false); modele.visible = false; vraie = randi() % 4; Fx.gerbe(jeu, centre(), COULEUR, 40, 6.0, 0.12); global_position = centre_salle
	for i in 4: var d := Modele.creer("la_rature"); d.scale = Vector3.ONE * 0.9; jeu.add_child(d); d.global_position = centre_salle; doubles.append(d)
func _brouillons(dt: float, h: Vector3, libre: bool) -> void:
	angle += dt * 0.5; tour += dt; var vu := false
	for i in 4:
		var d: Node3D = doubles[i]; var a := angle + i * PI / 2; var p := centre_salle + Vector3(cos(a) * 8.0, 0.3 + 0.2 * sin(temps * 2.0 + i), sin(a) * 8.0); d.global_position = d.global_position.move_toward(p, dt * 9.0); d.rotation.y = atan2(h.x - p.x, h.z - p.z); d.rotation.z = 0.05 * sin(temps * 9.0 + i)
		var cl: bool = jeu.croquis.eclaire(d.global_position + Vector3.UP * 0.8); if i == vraie: vu = cl
		else: d.scale = d.scale.move_toward(Vector3.ONE * (0.12 if cl else 0.9), dt * 2.4)
		if i == vraie: Modele.param(d, "teinte", Color(1.0, 0.85, 0.4, 0.6) if cl else Color(0, 0, 0, 0))
	lumiere = lumiere + dt if vu else maxf(0.0, lumiere - dt)
	if lumiere > 0.35: var p: Vector3 = doubles[vraie].global_position; ranger(); global_position = Vector3(p.x, centre_salle.y, p.z); mur(true); Sons.jouer("resolu", p); fendre(); return
	if tour > 1.9 and libre: # l'une apres l'autre, elles lancent leur encre
		tour = 0.0; suite += 1; if suite % 4 == 0: _pluie(h, 5); return
		var d: Node3D = doubles[suite % 4]; if d.scale.x < 0.6: return
		var p := d.global_position + Vector3.UP * 2.2; for k: float in [-0.25, 0.0, 0.25]: jeu.tirs.tirer(p, (h + Vector3.UP * 0.7 - p).normalized().rotated(Vector3.UP, k) * 9.5, FORCE * 0.7, self, true)
# ------------------------------------------------------------------ troisieme temps : la redessiner
func _redessiner() -> void:
	ranger(); points = 0; aller("pleure"); suite = 0; mur(true); global_position = centre_salle; pv = pv0 / 3.0; jeu.croquis.vider(); for q: Array in MANQUE: if not Etat.croquis.has(q[0]): jeu.croquis.retenir(q[0])
	for q: Array in MANQUE:
		var p := centre_salle + Vector3(sin(q[1]) * 7.0, 0, cos(q[1]) * 7.0); var n := Node3D.new(); jeu.add_child(n); n.global_position = p; var g := Modele.creer(Echo.L[q[0]].modele, false); g.position.y = Echo.L[q[0]].haut if q[0] == "caisse" else 0.0; n.add_child(g); for w in Modele.maillages(g): w.transparency = 0.60; w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Modele.param(g, "teinte", Color(1.0, 0.82, 0.35, 0.85)); places.append({"n": n, "g": g, "p": p, "quoi": q[0], "ok": false, "c": Fx.cercle(jeu, p + Vector3.UP * 0.06, 1.3, Color("#ffd76a")), "dit": q[2]})
	jeu.secouer(0.4); Sons.jouer("effacer", centre_salle, 1.0, 0.7); jeu.hud.banniere("ELLE N'EST PAS FINIE")
	jeu.hud.dire([["rature", "Vas-y. Raye. Tout le monde raye."], ["nilwen", "Haru... elle attend le dernier trait."], ["haru", "Non. Il lui manque trois choses. Je vois encore les traits d'or, au sol. Je vais la finir."]])
func _completer() -> void:
	for q: Dictionary in places:
		if q.ok: continue
		q.g.scale = Vector3.ONE * (1.0 + 0.04 * sin(temps * 4.0))
		for c: Echo in jeu.croquis.L.duplicate():
			if Vector2(c.global_position.x - q.p.x, c.global_position.z - q.p.z).length() > 1.5: continue
			if c.quoi != q.quoi: _dire("Ce n'est pas ce trait-là. Regarde la forme dorée."); continue
			q.ok = true; points += 1; pv = pv0 / 3.0 * (1.0 - points / 3.0); jeu.croquis.retirer(c); q.g.scale = Vector3.ONE; for w in Modele.maillages(q.g): w.transparency = 0.0
			Modele.param(q.g, "teinte", Color(1.0, 0.85, 0.4, 0.35)); if is_instance_valid(q.c): q.c.queue_free()
			Sons.jouer("resolu", q.p); Fx.gerbe(jeu, q.p + Vector3.UP, Chose.COULEURS.encore, 40, 6.0, 0.12, 1.0); Fx.onde(jeu, q.p, 4.0, Color("#ffd76a"), 0.7); Fx.chiffre(jeu, q.p + Vector3.UP * 2.2, "%d / 3" % points, Color("#ffe08a"), 1.2); dit = 0.0; _dire(q.dit); break
	if points >= 3: _fin()
func _pluie(h: Vector3, n: int) -> void: Sons.jouer("magie", h, 0.8); for i in n: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.8)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 14.0: _pic(p, 1.0 + 0.15 * i)
func _pic(p: Vector3, d: float) -> void:
	super(p, d); var n: Node3D = pics[-1].n; for c in n.get_children(): c.queue_free()
	var k := Modele.creer("crayon_bleu", false); k.rotation.x = PI; k.position.y = 1.9; k.scale = Vector3.ONE * 0.6; n.add_child(k)
func _exit_tree() -> void: super(); for q in places: if q.c != null and is_instance_valid(q.c): q.c.queue_free()
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt); if not vivant or mode == "dort": return
	if not jeu.hud.lignes.is_empty(): return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"
	if ouvert > 0.0:
		ouvert -= dt; if ouvert <= 0.0: _refermer()
		return
	if phase == 2: _brouillons(dt, h, libre); return
	if phase == 3: _completer(); if not vivant: return
	global_position.y = centre_salle.y; if mode in ["suit", "nova", "pleure"] and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-4.5 * dt))
	match mode:
		"reveil": if t > 2.0: aller("suit")
		"suit":
			v = v.lerp(devant() * 3.0 * signf(l - 5.0) * float(absf(l - 5.0) > 0.6), 1 - exp(-4 * dt)); _avance(dt)
			if t > 0.6: for c: Echo in jeu.croquis.L: if c.global_position.distance_to(centre_salle) < 16.0: proie = c; aller("raye"); Fx.chiffre(jeu, centre() + Vector3.UP * 2.0, "!", Color("#ff5a5a"), 1.5); return
			if t > 1.5 and libre: suite += 1; aller(["vise", "lances", "tirs", "nova"][suite % 4])
		"raye": # un dessin ! elle y court, le barre, et ne voit plus rien d'autre
			if not is_instance_valid(proie) or proie.part: aller("suit"); return
			var q := (proie.global_position - global_position) * Vector3(1, 0, 1); lacet = lerp_angle(lacet, atan2(q.x, q.z), 1 - exp(-9 * dt)); v = q.normalized() * 8.5 if q.length() > 2.3 else Vector3.ZERO; _avance(dt)
			if q.length() > 2.4: if t < 6.0: return
			if not tape: tape = true; t = 0.0
			elif t > 0.55:
				var k := proie.quoi; var p := proie.global_position; jeu.croquis.retirer(proie); proie = null; Sons.jouer("clang", p, 0.8, 0.6); Fx.gerbe(jeu, p, Color("#e8455a"), 26, 5.0, 0.12); if h.distance_to(p) < 2.6: jeu.heros.recevoir(FORCE, p, true)
				if k == dernier: aller("suit"); dit = 0.0; _dire("« Déjà rayé. » Elle n'a même pas regardé. Dessine-lui autre chose.")
				else: dernier = k; fendre()
		"vise":
			var k := t / 1.0; if k < 0.62: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-8 * dt))
			trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, lacet), global_position + devant() * 6.5 + Vector3.UP * 0.07); trace.material_override.albedo_color.a = 0.15 + 0.45 * k; if k >= 1.0: aller("glisse"); v = devant() * 16.0; Sons.jouer("souffle", global_position)
		"glisse":
			_avance(dt); if fmod(t, 0.10) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * 0.4, Color("#3a2f6a"), 6, 3.0, 0.14)
			if not tape and l < 2.0 and h.y < global_position.y + 2.4: tape = true; jeu.heros.recevoir(FORCE, global_position, true)
			if t > 0.7: v = Vector3.ZERO; aller("suit")
		"lances", "pleure":
			if not tape: tape = true; _pluie(h, 6 if phase == 1 else 4)
			if t > (1.8 if phase == 1 else 3.2):
				if phase == 1: aller("suit")
				else: suite += 1; aller("pleure" if suite % 3 != 2 else "nova")
		"tirs": # trois traits, l'un apres l'autre
			if t > 0.5 + 0.40 * suite_tirs: suite_tirs += 1; var p := centre() + d.normalized() * 1.2; jeu.tirs.tirer(p, (h + Vector3.UP * 0.6 - p).normalized() * 12.0, FORCE * 0.7, self, true); if suite_tirs >= 4: suite_tirs = 0; aller("suit")
		"nova":
			if t < 0.85: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(1.8, 0.3, 1.8)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 1.6; Sons.jouer("encre", global_position, 1.0, 0.8); jeu.secouer(0.25)
			if t > 1.8: aller("suit" if phase == 1 else "pleure")
func _avance(dt: float) -> void:
	global_position += v * dt; var q := (global_position - centre_salle) * Vector3(1, 0, 1); if q.length() > 13.0: q = q.normalized() * 13.0; global_position.x = centre_salle.x + q.x; global_position.z = centre_salle.z + q.z
func _poses(dt: float) -> void:
	var k := 1 - exp(-8.0 * dt); var y := 0.25 + 0.12 * sin(temps * 1.7); var bg := Vector3(-0.2, 0, 0.12 + 0.08 * sin(temps * 1.5)); var bd := Vector3(-0.2, 0, -0.12 - 0.08 * sin(temps * 1.5)); var te := Vector3(0.05 * sin(temps * 1.2), 0, 0); var co := Vector3(clampf(v.length() * 0.03, 0, 0.3), 0, 0)
	match mode:
		"dort": te.x = 0.5; y = 0.0
		"vise": bd.x = 0.9; co.x = -0.2
		"glisse": bd.x = -1.7; co.x = 0.5
		"raye": bd.x = -2.3 if not tape else (-2.6 if t < 0.35 else -0.5); te.x = 0.4
		"lances": bg.x = -2.7; bd.x = -2.7; te.x = -0.3
		"tirs": bd.x = -1.6 - 0.4 * sin(temps * 14.0)
		"nova": co.x = 0.35 if t < 0.85 else -0.15; bg.z = 1.2 if t > 0.85 else 0.0; bd.z = -1.2 if t > 0.85 else 0.0
		"nu": co.x = 0.45; te.x = 0.55; bd.x = -0.9 + 0.5 * sin(temps * 13.0); y = 0.0
		"pleure": te.x = 0.55; bg = Vector3(-1.9, 0, -0.45); bd = Vector3(-1.9, 0, 0.45); y = 0.0
		"paix": te.x = -0.1; bg.z = 0.5; bd.z = -0.5
	levee = lerpf(levee, y, k); modele.position.y = levee; modele.rotation = Vector3(0, lacet, 0.05 * bouge * sin(temps * 40.0)); if finie: return
	for q: Array in [["corps", co], ["tete", te], ["brasG", bg], ["brasD", bd]]: P[q[0]].basis = Basis(P[q[0]].basis.get_rotation_quaternion().slerp(Quaternion.from_euler(q[1]), k))
func _fin() -> void:
	vivant = false; pv = 0.0; aller("paix"); v = Vector3.ZERO; onde_r = -1.0; anneau.visible = false; trace.visible = false; jeu.tirs.vider(); mur(true); var vieux := modele; finie = true; modele = Modele.creer("la_rature_finie"); add_child(modele); modele.scale = Vector3.ONE * 0.02; create_tween().tween_property(modele, "scale", Vector3.ONE, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); vieux.queue_free()
	Sons.jouer("niveau", global_position); Fx.onde(jeu, centre_salle, 12.0, Chose.COULEURS.encore, 1.6); Fx.gerbe(jeu, centre(), Color("#fff3dc"), 70, 8.0, 0.13, 1.6, -1.5); jeu.vaincu(self)
