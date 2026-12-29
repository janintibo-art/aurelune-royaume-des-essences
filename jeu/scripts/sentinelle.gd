class_name Sentinelle extends Node3D
# Gardien du Temple des Poids. Sa plaque protege le coeur : LEGER la fait s'envoler. LOURD coince ses poings dans le sol.
var jeu; var pv := 520.0; var pv0 := 520.0; var mode := "dort"; var t := 0.0; var P := {}; var P0 := {}; var modele: Node3D; var essence := ""; var ess_t := 0.0; var large := 1.0; var vivant := true; var lacet := 0.0; var bras := "D"; var cible := Vector3.ZERO; var cercle: MeshInstance3D; var suite := 0; var appels := 0; var phase := 0.0; var ouvert := 0.0; var tape := false; var corps_col: StaticBody3D; var pas := 0.0; var dit := 0.0
func _ready() -> void:
	modele = Modele.creer("golem"); add_child(modele); modele.scale = Vector3.ONE * 1.25
	for n in ["corps", "tete", "coeur", "plaque", "brasG", "brasD", "jambeG", "jambeD"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].position
	corps_col = StaticBody3D.new(); corps_col.collision_layer = 1; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.25; s.height = 4.0; c.shape = s; c.position.y = 2; corps_col.add_child(c); add_child(corps_col); _poses(1.0)
func centre() -> Vector3: return global_position + Vector3.UP * 1.6 + devant() * 0.6
func devant() -> Vector3: return Vector3(sin(lacet), 0, cos(lacet))
func _exit_tree() -> void: if is_instance_valid(cercle): cercle.queue_free()
func aller(m: String) -> void: mode = m; t = 0.0; tape = false; if cercle: cercle.queue_free(); cercle = null
func reveil() -> void: aller("reveil"); Sons.jouer("golem", global_position)
func sceller(e: String) -> void:
	if not vivant or mode == "dort": return
	essence = e; ess_t = 9.0; Sons.jouer("sceau", global_position)
	if e == "leger": ouvert = 9.0; Modele.param(P.plaque, "teinte", Color(Chose.COULEURS.leger, 0.7)); Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, "Le cœur est à nu !", Color("#ffb0d0"), 1.0); Fx.gerbe(jeu, centre(), Color("#8ff6ff"), 20, 5)
	elif e == "lourd": Modele.param(P.brasG, "teinte", Color(Chose.COULEURS.lourd, 0.6)); Modele.param(P.brasD, "teinte", Color(Chose.COULEURS.lourd, 0.6))
	else:
		ess_t = 0.01; if e == "collant": jeu.hud.toast("La glu glisse sur la pierre polie.")
func _poses(k: float) -> void: # chaque piece va vers sa place ; k : douceur
	var R := {"corps": Vector3.ZERO, "tete": Vector3.ZERO, "brasG": Vector3(0.1 * sin(phase), 0, 0.10), "brasD": Vector3(-0.1 * sin(phase), 0, -0.10), "jambeG": Vector3.ZERO, "jambeD": Vector3.ZERO}; var y := 0.05 * sin(phase * 1.4)
	match mode:
		"dort": R.corps.x = 0.35; R.tete.x = 0.55; R.brasG.x = -0.35; R.brasD.x = -0.35; y = -0.55
		"marche": R.jambeG.x = 0.5 * sin(phase * 3.4); R.jambeD.x = -0.5 * sin(phase * 3.4); R.brasG.x = -0.4 * sin(phase * 3.4); R.brasD.x = 0.4 * sin(phase * 3.4); y = 0.10 * absf(cos(phase * 3.4))
		"leve": R["bras" + bras].x = -2.75; R.corps.x = -0.22; R.tete.x = 0.2; R.corps.y = -0.25 if bras == "D" else 0.25
		"poing", "coince": R["bras" + bras].x = -0.95; R.corps.x = 0.42; R.tete.x = -0.2; y = -0.35
		"leve2": R.brasG.x = -2.9; R.brasD.x = -2.9; R.corps.x = -0.3; y = 0.15
		"onde": R.brasG.x = -0.8; R.brasD.x = -0.8; R.corps.x = 0.5; y = -0.5
		"sonne": R.corps.x = 0.30 + 0.05 * sin(phase * 9); R.tete.x = 0.5; R.tete.z = 0.2 * sin(phase * 5); y = -0.55
		"mort": R.corps.x = 0.6; R.tete.x = 0.7; R.brasG.x = -0.6; R.brasD.x = -0.6; y = -0.9
	for n: String in R: P[n].rotation = P[n].rotation.lerp(R[n], k); P[n].position.y = lerpf(P[n].position.y, P0[n].y + (y if not n.begins_with("jambe") else 0.0), k)
	var o := Transform3D(P.corps.basis, P.corps.position) # le coeur, la plaque et la tete suivent le buste
	for n: String in ["coeur", "plaque", "tete", "brasG", "brasD"]:
		var q: Vector3 = o * (P0[n] - P0.corps)
		if n == "plaque" and ouvert > 0.0: q += Vector3(0.3 * sin(phase * 1.3), 2.5 + 0.2 * sin(phase * 2), 1.0); P.plaque.rotation = P.plaque.rotation.lerp(Vector3(-0.9, phase * 0.8, 0), 0.1)
		elif n == "plaque": P.plaque.rotation = P.plaque.rotation.lerp(P.corps.rotation, k)
		P[n].position = P[n].position.lerp(q, k if n != "plaque" else minf(1.0, k * 0.7))
	P.coeur.scale = Vector3.ONE * (1.0 + 0.10 * sin(phase * 6.0)) * (1.25 if ouvert > 0.0 else 1.0)
func _physics_process(dt: float) -> void:
	phase += dt; dit -= dt; _poses(1 - exp((-16.0 if mode in ["poing", "onde"] else -5.0) * dt)); modele.rotation.y = lacet
	if not vivant or mode == "dort": return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var rage := pv < pv0 * 0.5
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: Modele.param(P.plaque, "teinte", Color(0, 0, 0, 0)); Sons.jouer("clang", global_position)
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0: essence = ""; Modele.param(P.brasG, "teinte", Color(0, 0, 0, 0)); Modele.param(P.brasD, "teinte", Color(0, 0, 0, 0))
	if l < 1.75: var r := d.normalized() if l > 0.05 else devant(); jeu.heros.global_position += r * (1.75 - l) * minf(1, dt * 10)
	match mode:
		"reveil": if t > 1.8: aller("marche")
		"marche":
			_vers(d, 1.9 * dt); pas += dt
			if l > 3.2: global_position += devant() * (1.7 if not rage else 2.4) * dt
			if pas > 0.92: pas = 0.0; Sons.jouer("golem_pas", global_position, 0.7); jeu.secouer(0.05)
			if t > (1.5 if not rage else 0.9) and l < 5.6 and not jeu.heros.bloque:
				suite += 1
				if rage and suite % 4 == 0 and appels < 2: appels += 1; aller("leve2")
				elif suite % 3 == 0: aller("leve2")
				else: aller("leve"); bras = "D" if bras == "G" else "G"
			elif t > 5.0: aller("leve2")
		"leve":
			var q := t / (0.95 if not rage else 0.75); _vers(d, 1.6 * dt if q < 0.7 else 0.0)
			if cercle == null: cercle = Fx.cercle(jeu, global_position, 2.0, Color("#ff4a5a"))
			if q < 0.75: cible = global_position + d.limit_length(4.6)
			cercle.global_position = cible + Vector3.UP * 0.08; cercle.set_instance_shader_parameter("plein", q)
			if q >= 1.0: var c := cible; aller("poing"); cible = c
		"poing":
			if not tape and t > 0.10: tape = true; _choc(cible, 2.1, 18.0)
			if t > 0.5: aller("coince")
		"coince": if t > (3.4 if essence == "lourd" else 1.1): aller("marche")
		"leve2":
			var q := t / 1.15
			if cercle == null: cercle = Fx.cercle(jeu, global_position, 5.2, Color("#ff4a5a"))
			cercle.set_instance_shader_parameter("plein", q)
			if q >= 1.0: aller("onde")
		"onde":
			if not tape and t > 0.10:
				tape = true; _choc(global_position, 5.3, 20.0)
				if rage: jeu.appeler_encriers(global_position)
			if t > (3.2 if essence == "lourd" else 1.4): aller("marche")
		"sonne": if t > 2.6: aller("marche")
	if jeu.arene.size() > 0: var a: Vector3 = (global_position - jeu.arene[0]) * Vector3(1, 0, 1); if a.length() > jeu.arene[1] - 3.0: a = a.normalized() * (jeu.arene[1] - 3.0); global_position = Vector3(jeu.arene[0].x + a.x, global_position.y, jeu.arene[0].z + a.z)
func _vers(d: Vector3, v: float) -> void: lacet = rotate_toward(lacet, atan2(d.x, d.z), v)
func _choc(p: Vector3, r: float, f: float) -> void:
	p.y = global_position.y; Sons.jouer("golem_poing", p); Fx.onde(jeu, p, r * 1.25, Color("#ffe0b0"), 0.4); Fx.gerbe(jeu, p, Color("#cbbba6"), 30, 7.0, 0.16, 0.7); jeu.secouer(0.4); var h: Vector3 = jeu.heros.global_position
	if Vector2(h.x - p.x, h.z - p.z).length() < r and h.y < global_position.y + 0.9: jeu.heros.recevoir(f, p, true)
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	var nu := ouvert > 0.0; var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.12) * (1.25 if nu and mode in ["coince", "sonne"] else 1.0) * (1.25 if essence != "" and Etat.rang("e2") > 0 else 1.0); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, str(maxi(1, roundi(x))), Color("#ffb0d0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Fx.eclair(jeu, centre() + devant() * 0.6, Color("#ffd0e4") if nu else Color("#dfe8ff"), 1.0); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: Modele.param(P.corps, "teinte", Color(1, 1, 1, 0.8)); create_tween().tween_callback(func() -> void: Modele.param(P.corps, "teinte", Color(0, 0, 0, 0))).set_delay(0.1)
	elif dit <= 0.0: dit = 9.0; jeu.hud.toast("Sa plaque le protège ! Elle est lourde... et si elle devenait LÉGÈRE ?")
	if pv <= 0.0: _fin()
	elif nu and gros and mode in ["marche", "leve", "leve2"] and randf() < 0.45: aller("sonne")
func _fin() -> void:
	aller("mort"); vivant = false; ouvert = 0.0; Sons.jouer("golem", global_position, 1.0, 0.7); jeu.vaincu(self)
	for i in 6: get_tree().create_timer(0.25 * i, false).timeout.connect(func() -> void: Fx.eclair(jeu, centre() + Vector3(randf_range(-1.2, 1.2), randf_range(-0.8, 1.2), randf_range(-0.6, 0.8)), Color("#ffd0e4"), 1.4); Sons.jouer("boum", global_position, 0.7))
