class_name Ronce extends Node3D
# La Reine-Ronce, enracinee au coeur de l'Arbre-Mere. Fermee, rien ne l'atteint : il faut lui renvoyer ses graines.
var jeu; var pv := 1050.0; var pv0 := 1050.0; var palier := 2; var mode := "dort"; var t := 0.0; var large := 1.7; var vivant := true; var essence := ""; var ess_t := 0.0; var P := {}; var P0 := {}; var modele: Node3D; var phase := 0.0; var ouvert := 0.0; var bouge := 0.0; var suite := 0; var tirees := 0; var tape := false; var dit := 0.0; var col: CollisionShape3D; var fouet: Node3D; var trace: MeshInstance3D; var angle := 0.0; var coups := 0
func _ready() -> void:
	modele = Modele.creer("ronce"); add_child(modele); modele.scale = Vector3.ONE * 1.15
	for n in ["socle", "coeur", "petale0", "petale1", "petale2", "petale3", "petale4", "petale5"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := StaticBody3D.new(); b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.7; s.height = 4.0; col.shape = s; col.position.y = 2.0; b.add_child(col); add_child(b)
	fouet = Modele.creer("liane"); add_child(fouet); fouet.visible = false; fouet.scale = Vector3(1.75, 1.4, 1.4)
	trace = MeshInstance3D.new(); var q := BoxMesh.new(); q.size = Vector3(11.5, 0.04, 2.0); trace.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1, 0.25, 0.35, 0.3); trace.material_override = m; trace.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trace.visible = false; add_child(trace)
func mur(b: bool) -> void: if is_inside_tree(): col.set_deferred("disabled", not b)
func centre() -> Vector3: return global_position + Vector3.UP * (2.9 if ouvert <= 0.0 else 1.7)
func aller(m: String) -> void: mode = m; t = 0.0; tape = false; tirees = 0; fouet.visible = false; trace.visible = false
func reveil() -> void: aller("reveil"); Sons.jouer("ronce", global_position)
func sceller(e: String) -> void:
	if not vivant or mode == "dort": return
	essence = e; ess_t = 7.0; Sons.jouer("sceau", global_position); Modele.param(P.socle, "teinte", Color(Chose.COULEURS[e], 0.5))
	if dit <= 0.0: dit = 8.0; jeu.hud.toast({"leger": "Ses racines la tiennent : elle ne s'envolera pas.", "lourd": "LOURD : ses lianes tombent plus lentement.", "rebond": "Elle est fermée. Le REBOND servira mieux sur une souche.", "brulant": "Ses feuilles fument, mais la sève éteint le feu.", "collant": "Ses racines la tiennent déjà : elle n'ira pas plus loin."}.get(e, ""))
func _vers_heros() -> float: var d: Vector3 = jeu.heros.global_position - global_position; return atan2(-d.z, d.x)
func _physics_process(dt: float) -> void:
	phase += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt)
	if not vivant or mode == "dort": return
	var lent := 0.6 if essence == "lourd" else 1.0; t += dt; var h: Vector3 = jeu.heros.global_position; var rage := pv < pv0 * 0.5
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0: essence = ""; Modele.param(P.socle, "teinte", Color(0, 0, 0, 0))
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: _refermer(h); return
	match mode:
		"reveil": if t > 2.0: aller("attend")
		"attend":
			if t > (1.3 if not rage else 0.8) and not jeu.heros.bloque and jeu.heros.mode != "ko":
				suite += 1; var bg: int = jeu.vivants().filter(func(e: Node3D) -> bool: return e is Ennemi).size()
				if suite % 5 == 4 and bg == 0: aller("appel")
				elif suite % 2 == 0: aller("trace"); angle = _vers_heros()
				else: aller("salve")
		"salve": # elle gonfle, puis crache
			if t > 0.8 + 0.42 * tirees: tirees += 1; bouge = 1.0; var p := global_position + Vector3.UP * 2.6 + (h - global_position).normalized() * 2.0; jeu.tirs.tirer(p, (h + Vector3.UP * 0.55 - p).normalized() * 11.0, 13.0, self); if tirees >= (3 if not rage else 5): aller("attend")
		"trace": # une ligne rouge : la liane va tomber la
			var q := t * lent / (1.05 if not rage else 0.8); if q < 0.55: angle = lerp_angle(angle, _vers_heros(), 1 - exp(-6 * dt))
			trace.visible = true; trace.rotation.y = angle; trace.position = Vector3(cos(angle), 0, -sin(angle)) * 7.2 + Vector3.UP * 0.07; trace.material_override.albedo_color.a = 0.15 + 0.5 * q; fouet.visible = true; fouet.rotation = Vector3(0, angle, 0); fouet.basis = Basis(Vector3.UP, angle) * Basis(Vector3.BACK, 1.25 * minf(1.0, q * 1.6)) * Basis.from_scale(Vector3(1.75, 1.4, 1.4))
			if q >= 1.0: var a := angle; aller("fouet"); angle = a; fouet.visible = true
		"fouet":
			var k := minf(1.0, t / 0.12); fouet.basis = Basis(Vector3.UP, angle) * Basis(Vector3.BACK, 1.25 * (1.0 - k)) * Basis.from_scale(Vector3(1.75, 1.4, 1.4))
			if not tape and k >= 1.0:
				tape = true; var u := Vector3(cos(angle), 0, -sin(angle)); Sons.jouer("golem_poing", global_position + u * 6); jeu.secouer(0.3); for i in 5: Fx.gerbe(jeu, global_position + u * (2.5 + i * 2.2), Color("#cbbba6"), 7, 4.0, 0.12)
				var r := (h - global_position) * Vector3(1, 0, 1); var av := r.dot(u); if av > 0.0 and av < 12.8 and absf(r.cross(u).y) < 1.05 and h.y < global_position.y + 1.0: jeu.heros.recevoir(17.0, h - u.cross(Vector3.UP) * signf(r.cross(u).y + 0.001), true)
			if t > (1.2 if not rage else 0.8): _suite(rage)
		"appel":
			if not tape and t > 0.7: tape = true; Sons.jouer("ronce", global_position, 0.8); for k: float in [-1.0, 1.0]: jeu.naitre("bogue", global_position + Vector3(k * 6.0, 0, 5.0)); jeu.ennemis[-1].niv = 5
			if t > 1.8: aller("attend")
func _suite(rage: bool) -> void: # en colere, elle frappe deux fois de suite
	coups += 1; if rage and coups % 2 == 1: aller("trace"); angle = _vers_heros()
	else: aller("attend")
func _refermer(h: Vector3) -> void:
	ouvert = 0.0; aller("attend"); Sons.jouer("ronce", global_position, 0.7); Fx.onde(jeu, global_position, 6.0, Color("#ff9fc0"), 0.5); var d := (h - global_position) * Vector3(1, 0, 1)
	if d.length() < 5.0: jeu.heros.recevoir(9.0, global_position, true)
func graine() -> void: # une graine lui revient en plein bulbe
	if not vivant or mode == "reveil": return
	if ouvert > 0.0: ouvert = minf(8.0, ouvert + 0.8); return
	aller("ouverte"); ouvert = 7.0; bouge = 1.0; Sons.jouer("masque", global_position); Fx.eclair(jeu, centre(), Color("#ffd0e4"), 1.8); Fx.gerbe(jeu, centre(), Color("#ff9fc0"), 40, 7.0, 0.12, 0.9); Fx.chiffre(jeu, global_position + Vector3.UP * 4.6, "Le cœur est à nu !", Color("#ffb0d0"), 1.1); jeu.choc(0.06, 0.3)
	if not Etat.fait("ronce_dit"): Etat.faire("ronce_dit"); jeu.hud.toast("Ses pétales s'ouvrent ! Frappe le cœur, vite !")
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	var nu := ouvert > 0.0; var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05) * (1.25 if essence != "" and Etat.rang("e2") > 0 else 1.0); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 0.9, str(maxi(1, roundi(x))), Color("#ffb0d0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.7; Fx.eclair(jeu, centre(), Color("#ffd0e4"), 1.0); Modele.param(P.coeur, "teinte", Color(1, 1, 1, 0.9)); create_tween().tween_callback(func() -> void: Modele.param(P.coeur, "teinte", Color(0, 0, 0, 0))).set_delay(0.1)
	elif dit <= 0.0: dit = 9.0; jeu.hud.toast("Ses pétales la protègent ! Et si ses propres graines lui revenaient ?")
	if pv <= pv0 * palier / 3.0 and palier > 0: # a chaque tiers, elle se referme d'un coup : il faut recommencer
		palier -= 1; pv = maxf(pv, pv0 * (palier + 1) / 3.0 - 40.0); if ouvert > 0.0: _refermer(jeu.heros.global_position)
		return
	if pv <= 0.0: _fin()
func _poses(dt: float) -> void:
	var k := 1 - exp(-7.0 * dt); var gon := 1.0 + 0.03 * sin(phase * 1.8) + 0.12 * bouge * sin(phase * 22.0)
	if mode == "salve": gon += 0.10 * clampf(t / 0.7, 0, 1)
	for i in 6:
		var n: Node3D = P["petale%d" % i]; var a := i / 6.0 * TAU; var ax := Vector3(-sin(a), 0, -cos(a)); var ou := 0.0 # l'axe est tangent au cercle
		if mode == "dort" or not vivant: ou = 0.12 if vivant else 1.9
		elif ouvert > 0.0: ou = 1.45 + 0.05 * sin(phase * 3 + i)
		elif mode == "salve": ou = 0.22
		else: ou = 0.05 + 0.04 * sin(phase * 2.0 + i)
		var b: Basis = Basis(ax, -ou) * P0["petale%d" % i].basis; n.basis = Basis(n.basis.orthonormalized().get_rotation_quaternion().slerp(b.orthonormalized().get_rotation_quaternion(), k)).scaled(Vector3.ONE * lerpf(1.0, gon, 0.6))
	P.coeur.scale = P.coeur.scale.lerp(Vector3.ONE * ((1.0 + 0.10 * sin(phase * 7.0)) if vivant else 0.05), k); modele.scale = Vector3(1.15, 1.15 * (1.0 + 0.015 * sin(phase * 1.8)), 1.15); modele.rotation.z = 0.02 * sin(phase * 1.1)
func _fin() -> void:
	aller("mort"); vivant = false; ouvert = 0.0; mur(false); Sons.jouer("ronce", global_position, 1.0, 0.7); jeu.vaincu(self)
	for i in 7: get_tree().create_timer(0.22 * i, false).timeout.connect(func() -> void: Fx.eclair(jeu, global_position + Vector3(randf_range(-1.6, 1.6), randf_range(0.8, 3.4), randf_range(-1.0, 1.4)), Color("#ffd0e4"), 1.5); Fx.gerbe(jeu, global_position + Vector3.UP * 2, Color("#5a3aa8"), 14, 7.0, 0.14); Sons.jouer("boum", global_position, 0.7))
	var w := create_tween(); w.tween_interval(1.8); w.tween_property(modele, "scale", Vector3(1.3, 0.02, 1.3), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); w.tween_callback(func() -> void: visible = false; Fx.gerbe(jeu, global_position + Vector3.UP * 0.5, Color("#8fe6b0"), 60, 8.0, 0.14, 1.4, -2.0))
