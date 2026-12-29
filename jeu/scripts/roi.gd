class_name RoiGivre extends Node3D
# Le Roi-Givre, assis sur le feu des nains. Trois facons de fendre son armure : BRULANT sur lui, puis une source de vapeur, puis LOURD pour le faire tomber et BRULANT.
const NU := 7.0
var jeu; var pv := 1500.0; var pv0 := 1500.0; var phase := 1; var mode := "dort"; var t := 0.0; var large := 1.0; var vivant := true; var essence := ""; var ess_t := 0.0; var ouvert := 0.0; var P := {}; var P0 := {}; var modele: Node3D; var temps := 0.0; var lacet := 0.0; var suite := 0; var tape := false; var dit := 0.0; var v := Vector3.ZERO; var haut := 0.0; var pics: Array[Dictionary] = []; var onde_r := -1.0; var trace: MeshInstance3D; var anneau: MeshInstance3D; var centre_salle := Vector3.ZERO; var col: CollisionShape3D; var bouge := 0.0
func _ready() -> void:
	modele = Modele.creer("roi_givre"); add_child(modele); modele.scale = Vector3.ONE * 1.12
	for n in ["corps", "tete", "couronne", "brasG", "brasD", "plaque0", "plaque1", "plaque2", "plaque3", "plaque4", "plaque5"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 0.95; s.height = 3.4; col.shape = s; col.position.y = 1.7; b.add_child(col); add_child(b)
	trace = _marque(BoxMesh.new()); (trace.mesh as BoxMesh).size = Vector3(1.9, 0.04, 11.0); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(0.72, 0.95, 1.0, 0.8)
func _marque(m: Mesh) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; var ma := StandardMaterial3D.new(); ma.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.albedo_color = Color(1, 0.25, 0.35, 0.3); n.material_override = ma; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; n.top_level = true; add_child(n); return n
func mur(b: bool) -> void: if is_inside_tree(): col.set_deferred("disabled", not b)
func centre() -> Vector3: return global_position + Vector3.UP * 1.9
func devant() -> Vector3: return Vector3(sin(lacet), 0, cos(lacet))
func aller(m: String) -> void: mode = m; t = 0.0; tape = false; trace.visible = false
func reveil() -> void: aller("reveil"); Sons.jouer("ronce", global_position, 0.9, 0.7)
func _exit_tree() -> void:
	for q in pics:
		if is_instance_valid(q.n): q.n.queue_free()
		if is_instance_valid(q.c): q.c.queue_free()
func _dire(s: String) -> void: if dit <= 0.0: dit = 9.0; jeu.hud.toast(s)
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	essence = e; ess_t = 6.0; Sons.jouer("sceau", global_position); Modele.param(P.corps, "teinte", Color(Chose.COULEURS[e], 0.5))
	if ouvert > 0.0: return
	match e:
		"brulant":
			if haut > 0.8: _dire("Trop haut : le vent souffle le feu. Il faudrait le faire tomber.")
			elif phase == 1 or mode == "tombe": fendre()
			elif phase == 2: _dire("Son souffle éteint le mot ! Il faut plus chaud : attire-le au-dessus d'une source.")
			else: _dire("Son souffle éteint le mot.")
		"collant": _dire("La glu gèle avant de prendre.")
		"froid": _dire("FROID, sur un roi de givre ? Il a l'air presque flatté.")
		"lourd":
			if phase == 3 and haut > 0.8: aller("tombe"); Sons.jouer("golem", global_position)
			else: _dire("LOURD : il glisse moins vite.")
		"leger": _dire("Il flotte déjà.")
		"rebond": _dire("La glace sonne creux. Il faudrait la chauffer.")
func fendre() -> void: # l'armure eclate
	if ouvert > 0.0 or not vivant: return
	aller("nu"); ouvert = NU; bouge = 1.0; Sons.jouer("fonte", global_position); Sons.jouer("masque", global_position); jeu.choc(0.06, 0.3); Fx.eclair(jeu, centre(), Color("#d8f7ff"), 2.0); Fx.chiffre(jeu, global_position + Vector3.UP * 4.4, "L'armure fond !", Color("#ffd0a0"), 1.1)
	for i in 6: Fx.gerbe(jeu, P["plaque%d" % i].global_position, Color("#d8f7ff"), 9, 6.0, 0.14, 0.9)
	if not Etat.fait("roi_dit"): Etat.faire("roi_dit"); jeu.hud.toast("Son armure a fondu ! Frappe, avant qu'elle repousse !")
func _refermer() -> void:
	ouvert = 0.0; Sons.jouer("ronce", global_position, 0.7, 0.8); Fx.onde(jeu, global_position, 6.0, Color("#bfefff"), 0.5); aller("nova"); t = 0.55
func graine() -> void: pass
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	var nu := ouvert > 0.0; var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05) * (1.25 if essence != "" and Etat.rang("e2") > 0 else 1.0); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.2, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.6; Fx.eclair(jeu, centre(), Color("#ffd0e4"), 1.0)
	else: _dire(["", "La glace le protège ! BRÛLANT devrait la fendre.", "Une source de vapeur, juste sous lui, voilà qui le ferait fondre.", "Il plane. LOURD d'abord, BRÛLANT ensuite."][phase])
	if phase < 3 and pv <= pv0 * (3 - phase) / 3.0:
		phase += 1; pv = maxf(pv, pv0 * (4 - phase) / 3.0 - 60.0); ouvert = 0.0; dit = 0.0; _refermer(); jeu.hud.banniere("LE ROI-GIVRE SE REDRESSE" if phase == 2 else "LE ROI-GIVRE S'ENVOLE")
		_dire("Son armure est plus épaisse. Le feu d'un seul mot ne suffira plus..." if phase == 2 else "Hors de portée ! Et s'il se rappelait qu'il est LOURD ?"); return
	if pv <= 0.0: _fin()
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt)
	if not vivant or mode == "dort": return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0: essence = ""; Modele.param(P.corps, "teinte", Color(0, 0, 0, 0))
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: _refermer()
	elif phase == 2 and haut < 0.6: # une source ouverte sous lui
		for c: Chose in jeu.fourneau.sources(): if c.essence == "brulant" and Vector2(c.position.x - global_position.x, c.position.z - global_position.z).length() < 2.3: c.sceller(""); jeu.posees.erase(c); fendre(); break
	var but_h := 3.6 if phase == 3 and mode in ["suit", "lances", "tirs", "appel"] else 0.0; haut = move_toward(haut, but_h, dt * (14.0 if mode == "tombe" else 3.0)); global_position.y = centre_salle.y + haut
	if mode != "glisse" and mode != "nu" and mode != "tombe" and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-5 * dt))
	var lent := 0.55 if essence == "lourd" else 1.0
	match mode:
		"reveil": if t > 2.2: aller("suit")
		"suit":
			var loin := 3.4 if phase != 2 else 2.2; v = v.lerp(d.normalized() * (2.5 + 0.4 * phase) * lent * signf(l - loin) * float(absf(l - loin) > 0.4), 1 - exp(-4 * dt)); _avance(dt)
			if t > [0.0, 1.7, 1.5, 1.2][phase] and libre:
				suite += 1; var bg: int = jeu.vivants().filter(func(e: Node3D) -> bool: return e is Ennemi).size()
				if suite % 6 == 5 and bg == 0: aller("appel")
				elif phase == 3: aller("lances" if suite % 2 == 0 else "tirs")
				elif l < 3.6 and suite % 2 == 0: aller("nova")
				elif suite % 3 == 1: aller("lances")
				else: aller("vise")
		"vise": # une ligne rouge, puis il file droit devant
			var k := t / (0.95 / lent); if k < 0.6: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-9 * dt))
			trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, lacet), global_position + devant() * 5.6 + Vector3.UP * 0.07); trace.material_override.albedo_color.a = 0.15 + 0.45 * k
			if k >= 1.0: aller("glisse"); v = devant() * 17.0; Sons.jouer("souffle", global_position)
		"glisse":
			_avance(dt); if fmod(t, 0.08) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * 0.2, Color("#d8f7ff"), 5, 3.0, 0.12)
			if not tape and l < 1.75 and absf(h.y - global_position.y) < 2.6: tape = true; jeu.heros.recevoir(17.0, global_position, true)
			if t > 0.62: v = Vector3.ZERO; aller("suit")
		"lances": # des ronds rouges au sol, puis les pics tombent
			if not tape:
				tape = true; Sons.jouer("magie", global_position, 0.8)
				for i in 3 + phase: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.4)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 13.0: _pic(p, 1.0 + 0.16 * i)
			if t > 1.7: aller("suit")
		"tirs":
			if t > 0.6 + 0.45 * suite_tirs: suite_tirs += 1; var p := centre() + d.normalized() * 1.3; jeu.tirs.tirer(p, (h + Vector3.UP * 0.6 - p).normalized() * 11.0, 13.0, self, true); if suite_tirs >= 4: suite_tirs = 0; aller("suit")
		"nova": # il se ramasse, puis le froid court au ras du sol : on saute
			if t < 0.75: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(1.6, 0.3, 1.6)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 1.2; Sons.jouer("golem_poing", global_position); jeu.secouer(0.25)
			if t > 1.7: aller("suit")
		"appel":
			if not tape and t > 0.7: tape = true; Sons.jouer("ronce", global_position, 0.8, 0.7); for k: float in [-1.0, 1.0]: jeu.naitre("givrelin", centre_salle + Vector3(k * 7.0, 0, 5.0)); jeu.ennemis[-1].niv = 9
			if t > 1.6: aller("suit")
		"tombe":
			if not tape and haut <= 0.01: tape = true; Sons.jouer("boum", global_position); jeu.secouer(0.35); Fx.gerbe(jeu, global_position, Color("#d8f7ff"), 30, 7.0, 0.16); _dire("Il est au sol ! BRÛLANT, maintenant !")
			if t > 7.0: aller("suit")
		"nu": if ouvert <= 0.0: aller("suit")
var suite_tirs := 0; var mal_onde := 12.0
func _avance(dt: float) -> void:
	global_position += v * dt; var q := (global_position - centre_salle) * Vector3(1, 0, 1); if q.length() > 11.6: q = q.normalized() * 11.6; global_position.x = centre_salle.x + q.x; global_position.z = centre_salle.z + q.z
func _pic(p: Vector3, d: float) -> void: var n := Modele.creer("pic_glace"); jeu.add_child(n); n.global_position = p + Vector3.UP * 9.0; n.visible = false; var c := Fx.cercle(jeu, p + Vector3.UP * 0.06, 1.25, Color(1, 0.3, 0.4, 0.9)); pics.append({"n": n, "c": c, "p": p, "t": d})
func _pics(dt: float) -> void:
	for q: Dictionary in pics.duplicate():
		q.t -= dt; q.n.visible = q.t < 0.4; q.n.global_position = q.p + Vector3.UP * maxf(0.0, q.t * 24.0)
		if q.t > 0.0: continue
		var h: Vector3 = jeu.heros.global_position; Sons.jouer("boum", q.p, 0.5); Fx.gerbe(jeu, q.p + Vector3.UP * 0.3, Color("#d8f7ff"), 14, 5.0, 0.13); if vivant and Vector2(h.x - q.p.x, h.z - q.p.z).length() < 1.25 and h.y < q.p.y + 2.2: jeu.heros.recevoir(14.0, q.p, true)
		q.n.queue_free(); if is_instance_valid(q.c): q.c.queue_free()
		pics.erase(q)
func _onde(dt: float) -> void:
	if onde_r < 0.0: if mode != "nova": anneau.visible = false
	if onde_r < 0.0: return
	var a := onde_r; onde_r += 8.5 * dt; anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(onde_r, 2.2, onde_r)), global_position * Vector3(1, 0, 1) + Vector3.UP * (centre_salle.y + 0.18)); anneau.material_override.albedo_color.a = 0.85 * (1.0 - onde_r / 10.0)
	var h: Vector3 = jeu.heros.global_position; var l := Vector2(h.x - global_position.x, h.z - global_position.z).length(); if l > a - 0.35 and l < onde_r + 0.35 and h.y < centre_salle.y + 0.55: jeu.heros.recevoir(mal_onde, global_position, true)
	if onde_r > 10.0: onde_r = -1.0; anneau.visible = false
func _poses(dt: float) -> void:
	var k := 1 - exp(-7.0 * dt); modele.rotation.y = lacet; modele.position.y = 0.12 * sin(temps * 1.7) if vivant else 0.0; var nu := ouvert > 0.0 or not vivant
	for i in 6: # les plaques tournent lentement autour de lui, et disparaissent quand elles fondent
		var n: Node3D = P["plaque%d" % i]; n.transform = Transform3D(Basis(Vector3.UP, temps * (0.5 + 0.2 * phase))) * (P0["plaque%d" % i] as Transform3D); n.scale = Vector3.ONE * 0.02 if nu else Vector3.ONE * minf(1.0, n.get_meta("e", 1.0)); n.set_meta("e", 0.05 if nu else minf(1.0, n.get_meta("e", 1.0) + dt * 1.6))
	var R := {"tete": Vector3(0.05 * sin(temps * 1.3), 0, 0), "brasG": Vector3(-0.25, 0, 0.15 + 0.08 * sin(temps * 1.6)), "brasD": Vector3(-0.25, 0, -0.15 - 0.08 * sin(temps * 1.6)), "corps": Vector3(clampf(v.length() * 0.02, 0, 0.3), 0, 0)}
	match mode:
		"dort": R.tete.x = 0.5; R.brasG.x = -0.7; R.brasD.x = -0.7
		"vise": R.corps.x = -0.25; R.brasG.x = 0.7; R.brasD.x = 0.7
		"glisse": R.corps.x = 0.55; R.brasG.x = -1.5; R.brasD.x = -1.5
		"lances", "appel": R.brasG.x = -2.7; R.brasD.x = -2.7; R.tete.x = -0.3
		"tirs": R.brasD.x = -1.6 - 0.4 * sin(temps * 14.0)
		"nova": R.corps.x = 0.4 if t < 0.75 else -0.2; R.brasG = Vector3(-0.4, 0, 1.2 if t > 0.75 else 0.0); R.brasD = Vector3(-0.4, 0, -1.2 if t > 0.75 else 0.0)
		"nu", "tombe": R.corps.x = 0.35 + 0.05 * sin(temps * 9.0); R.tete = Vector3(0.45, 0, 0.2 * sin(temps * 5.0)); R.brasG.x = 0.2; R.brasD.x = 0.2
	for n: String in R: P[n].basis = Basis(P[n].basis.get_rotation_quaternion().slerp(Quaternion.from_euler(R[n]), k))
	P.couronne.transform = P.tete.transform * (P0.tete as Transform3D).affine_inverse() * (P0.couronne as Transform3D); modele.scale = Vector3.ONE * 1.12 * (1.0 + 0.05 * bouge * sin(temps * 40.0))
func _fin() -> void:
	aller("mort"); vivant = false; _exit_tree(); pics.clear(); ouvert = 0.0; onde_r = -1.0; mur(false); Sons.jouer("ronce", global_position, 1.0, 0.6); jeu.vaincu(self)
	for i in 7: get_tree().create_timer(0.22 * i, false).timeout.connect(func() -> void: Fx.eclair(jeu, global_position + Vector3(randf_range(-1.2, 1.2), randf_range(0.8, 3.4), randf_range(-1.0, 1.0)), Color("#d8f7ff"), 1.5); Fx.gerbe(jeu, global_position + Vector3.UP * 2, Color("#5a3aa8") if i % 2 == 0 else Color("#d8f7ff"), 14, 7.0, 0.14); Sons.jouer("boum", global_position, 0.7))
	var w := create_tween(); w.tween_interval(1.8); w.tween_property(self, "scale", Vector3(1.3, 0.02, 1.3), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); w.tween_callback(func() -> void: visible = false; Fx.gerbe(jeu, global_position + Vector3.UP * 0.5, Color("#ffd36b"), 60, 8.0, 0.14, 1.4, -2.0))
