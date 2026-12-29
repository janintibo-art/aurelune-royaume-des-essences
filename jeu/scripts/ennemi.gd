class_name Ennemi extends CharacterBody3D
# Les creatures de l'Encre. Elles previennent toujours avant de frapper. Celles des camps se promenent et rentrent chez elles.
const G := { # vie, vitesse, portee, temps d'elan, force, elan du coup, carrure, experience, ce qu'elle laisse
	"encrier": {"nom": "Encrier", "pv": 26.0, "vit": 2.7, "portee": 2.6, "elan": 0.7, "force": 7.0, "bond": 8.0, "large": 0.15, "xp": 9, "butin": "encre", "haut": 1.35},
	"givrelin": {"nom": "Givrelin", "pv": 52.0, "vit": 2.5, "portee": 2.6, "elan": 0.75, "force": 10.0, "bond": 8.0, "large": 0.2, "xp": 19, "butin": "minerai", "haut": 1.45, "comme": "encrier", "armure": true},
	"grelon": {"nom": "Grêlon", "pv": 60.0, "vit": 2.6, "portee": 5.4, "elan": 0.8, "force": 13.0, "bond": 10.0, "large": 0.2, "xp": 22, "butin": "minerai", "haut": 1.35, "comme": "bogue"},
	"colosse": {"nom": "Colosse givré", "pv": 175.0, "vit": 1.7, "portee": 2.6, "elan": 1.05, "force": 24.0, "bond": 1.5, "large": 0.45, "xp": 62, "butin": "minerai", "haut": 2.75, "comme": "souchard", "armure": true},
	"gobelin": {"nom": "Gobelin possédé", "pv": 62.0, "vit": 3.6, "portee": 1.75, "elan": 0.62, "force": 11.0, "bond": 5.5, "large": 0.0, "xp": 22, "butin": "masque", "haut": 1.75},
	"bogue": {"nom": "Bogue", "pv": 38.0, "vit": 2.4, "portee": 5.2, "elan": 0.85, "force": 10.0, "bond": 9.5, "large": 0.2, "xp": 13, "butin": "encre", "haut": 1.35},
	"noctuelle": {"nom": "Noctuelle", "pv": 30.0, "vit": 2.8, "portee": 7.5, "elan": 0.8, "force": 9.0, "bond": 0.0, "large": 0.2, "xp": 15, "butin": "encre", "haut": 2.55},
	"souchard": {"nom": "Souchard", "pv": 135.0, "vit": 1.7, "portee": 2.5, "elan": 1.05, "force": 19.0, "bond": 1.5, "large": 0.45, "xp": 42, "butin": "resine", "haut": 2.75}}
var jeu; var genre := "encrier"; var sorte := "encrier"; var q0: Dictionary; var niv := 1; var pv := 26.0; var pv0 := 26.0; var mode := "naitre"; var t := 0.0; var corps: Node3D; var a: Acteur; var masque: Node3D; var essence := ""; var ess_t := 0.0; var elan := Vector3.ZERO; var large := 0.0; var pause := 1.0; var cote := 1.0; var touche := false; var vivant := true; var cercle: MeshInstance3D; var phase := randf() * 9.0; var leve := 0.0; var rang := 0; var M := {}
var camp: Dictionary = {}; var fache := false; var flane := Vector3.ZERO; var flane_t := 0.0; var plaque: Label3D; var jauge: MeshInstance3D; var heurte := []; var armure := false; var brule := 0.0; static var dit_givre := false
func _ready() -> void:
	q0 = G[genre]; sorte = q0.get("comme", genre); collision_layer = 4; collision_mask = 1; large = q0.large; var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.34 + large * 0.6; s.height = maxf(1.0, s.radius * 2.0 + 0.1); c.shape = s; c.position.y = s.height / 2 + 0.02; add_child(c); cote = 1.0 if randf() < 0.5 else -1.0; pause = randf_range(0.6, 1.8); floor_snap_length = 0.4
	if sorte == "gobelin": a = Acteur.new("gobelin"); corps = a; a.tenir("gourdin", "main_D", Vector3(-0.01, -0.05, 0)); masque = a.tenir("masque", "tete", Vector3(0, 0.245, 0.012)); masque.scale = Vector3.ONE * 1.10; a.param("encre", 1.0)
	else:
		corps = Node3D.new(); var m := Modele.creer(genre); corps.add_child(m)
		for n in ["aileG", "aileD", "corps", "brasG", "brasD", "piedG", "piedD", "armure"]: var x := m.find_child(n, true, false); if x: M[n] = x
	pv = q0.pv * (1.0 + 0.28 * rang) * (1.0 + 0.17 * (niv - 1)); pv0 = pv; add_child(corps); corps.scale = Vector3.ONE * 0.01; create_tween().tween_property(corps, "scale", Vector3.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if sorte == "noctuelle": leve = 1.35
	armure = q0.has("armure")
	if camp.is_empty(): fache = true; Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#5a3aa8"), 16, 3.5); Sons.jouer("encre", global_position, 0.6)
	else: aller("flane"); flane = global_position; _plaque()
func _plaque() -> void: # nom, niveau et vie : rouge si elle est bien plus forte que Haru
	plaque = Label3D.new(); plaque.text = "Niv. %d  %s" % [niv, q0.nom]; plaque.font_size = 40; plaque.pixel_size = 0.0055; plaque.outline_size = 14; plaque.outline_modulate = Color(0.12, 0.07, 0.24); plaque.billboard = BaseMaterial3D.BILLBOARD_ENABLED; plaque.position.y = q0.haut + 0.32; add_child(plaque)
	jauge = MeshInstance3D.new(); var b := QuadMesh.new(); b.size = Vector2(1.0, 0.09); jauge.mesh = b; var m := ShaderMaterial.new(); m.shader = load("res://shaders/jauge.gdshader"); jauge.material_override = m; jauge.position.y = q0.haut + 0.10; jauge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(jauge)
func centre() -> Vector3: return global_position + Vector3.UP * ((0.55 if sorte != "souchard" else 1.1) + leve)
func param(p: String, v: Variant) -> void: Modele.param(corps, p, v)
func aller(m: String) -> void: mode = m; t = 0.0; if cercle: cercle.queue_free(); cercle = null
func _teinte() -> Color: return Color(Chose.COULEURS[essence], 0.5) if essence != "" else Color(0, 0, 0, 0)
func sceller(e: String) -> void:
	if not vivant: return
	fache = true; essence = e; ess_t = {"leger": 4.2, "lourd": 7.0, "rebond": 7.0, "brulant": 6.0}.get(e, 0.0) * (1.4 if Etat.rang("e2") > 0 else 1.0); param("teinte", _teinte()); Sons.jouer("sceau", global_position)
	if e == "brulant":
		brule = 0.5; Fx.gerbe(jeu, centre(), Chose.COULEURS.brulant, 14, 3.5, 0.08); if armure: armure = false; M.armure.visible = false; Fx.gerbe(jeu, centre(), Color("#d8f7ff"), 26, 5.0, 0.11); Sons.jouer("fonte", global_position); _jeton(); aller("sonne")
	if e == "leger":
		_jeton(); aller("vole"); if a: a.jouer("chute", 1.4)
	elif sorte == "noctuelle" and e == "lourd": _jeton(); aller("sonne")
func _jeton() -> void: if mode in ["elan", "coup"]: jeu.jetons = maxi(0, jeu.jetons - 1)
func tourner(p: Vector3, k: float) -> void: var d := p - global_position; corps.rotation.y = lerp_angle(corps.rotation.y, atan2(d.x, d.z), k)
func devant() -> Vector3: return Vector3(sin(corps.rotation.y), 0, cos(corps.rotation.y))
func _physics_process(dt: float) -> void:
	if not vivant: return
	var lent := 0.42 if essence == "lourd" else 1.0; t += dt * lent; phase += dt * lent; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var v := Vector3.ZERO
	if ess_t > 0.0:
		ess_t -= dt
		if ess_t <= 0.0:
			essence = ""; param("teinte", Color(0, 0, 0, 0))
			if mode == "vole": aller("tombe")
	if essence == "brulant": # il brule a petit feu
		brule -= dt
		if brule <= 0.0:
			brule = 0.6; var f := Etat.force() * (0.2 if Etat.equip.charme != "loupiote" else 0.34); pv -= f; Fx.chiffre(jeu, centre() + Vector3.UP * 0.5, str(maxi(1, roundi(f))), Color("#ff9a3a"), 0.8); Fx.gerbe(jeu, centre(), Color("#ffb84a"), 5, 2.5, 0.07, 0.5, 3.0)
			if pv <= 0.0: _fin(); return
	var gob := a != null; var vol := sorte == "noctuelle"; var haut := 1.15 + 0.1 * sin(phase * 2) if mode == "vole" else (1.35 + 0.12 * sin(phase * 2.6) if vol and mode != "sonne" else 0.0)
	leve = lerpf(leve, haut, 1 - exp(-(5.0 if haut > 0.0 else 12.0) * dt)); corps.position.y = leve; var vit: float = q0.vit * lent; var portee: float = q0.portee
	if global_position.y < -14.0: global_position.y = jeu.monde.sol(global_position.x, global_position.z) + 0.3; velocity = Vector3.ZERO # passee sous le sol : on la remonte
	if not camp.is_empty(): _chez_soi(h, l)
	match mode:
		"naitre": if t > 0.5: aller("approche")
		"flane": # elle vit sa vie autour de son camp
			flane_t -= dt; var f := (flane - global_position) * Vector3(1, 0, 1)
			if flane_t <= 0.0: flane_t = randf_range(2.5, 6.0); var an := randf() * TAU; var ra: float = camp.r * sqrt(randf()); flane = camp.c + Vector3(cos(an) * ra, 0, sin(an) * ra)
			if f.length() > 0.6: v = f.normalized() * vit * 0.42; tourner(flane, 1 - exp(-4 * dt))
			if gob: a.jouer("marche" if v != Vector3.ZERO else "repos", 0.8)
			if fache: aller("approche"); Sons.jouer("alerte", global_position, 0.5); if plaque: Fx.chiffre(jeu, global_position + Vector3.UP * (q0.haut + 0.5), "!", Color("#ff5a5a"), 1.5)
		"rentre":
			var f: Vector3 = (camp.c - global_position) * Vector3(1, 0, 1); v = f.normalized() * vit * 1.5; tourner(camp.c, 1 - exp(-6 * dt)); pv = minf(pv0, pv + pv0 * 0.25 * dt); if gob: a.jouer("course")
			if f.length() < camp.r * 0.6 or t > 9.0: aller("flane"); fache = false
		"approche":
			tourner(h, 1 - exp(-8 * dt)); pause -= dt * lent; var libre: bool = jeu.jetons < 2 and jeu.heros.mode != "ko" and not jeu.heros.bloque and absf(h.y - global_position.y) < (2.4 if not vol else 5.0)
			if vol: # elle garde ses distances
				v = (d.normalized() * vit if l > 7.5 else (-d.normalized() * vit if l < 4.2 else Vector3.ZERO)) + d.normalized().cross(Vector3.UP) * cote * vit * 0.5
			elif l > portee + 0.2 and (libre or l > 4.6): v = d.normalized() * vit
			elif not libre or pause > 0.0: v = d.normalized().cross(Vector3.UP) * cote * vit * 0.45 - d.normalized() * (0.8 if l < 2.4 else 0.0)
			if l < portee + 0.3 and libre and pause <= 0.0: aller("elan"); jeu.jetons += 1; if gob: a.jouer("elan", 1.0, 0.1, true)
			if gob and mode == "approche": a.jouer("course" if v.length() > 2.0 else ("marche" if v.length() > 0.4 else "garde"), 1.0 * lent)
		"elan": # on le voit venir : il rougit et un cercle se remplit
			tourner(h, 1 - exp(-5 * dt) if sorte != "bogue" or t < q0.elan * 0.8 else 0.0); var q: float = t / q0.elan
			if cercle == null and not vol: cercle = Fx.cercle(jeu, global_position, 1.0, Color("#ff4a5a"))
			if cercle: var ra := 1.15 if sorte != "souchard" else 2.3; cercle.global_position = global_position + devant() * {"gobelin": 1.2, "souchard": 1.7, "bogue": 0.0}.get(sorte, 1.7) + Vector3.UP * 0.08; cercle.scale = Vector3(ra, 1, ra); cercle.set_instance_shader_parameter("plein", q)
			param("teinte", Color(1, 0.3, 0.3, 0.6 * q))
			if q >= 1.0: aller("coup"); touche = false; elan = devant() * q0.bond; param("teinte", _teinte()); Sons.jouer("gobelin" if gob else ("golem_poing" if sorte == "souchard" else "encre"), global_position); if gob: a.jouer("coup3", 1.15, 0.05, true)
		"coup": _coup(d, l, h); v = elan if t < {"bogue": 0.85, "noctuelle": 0.0}.get(sorte, 0.26) else Vector3.ZERO
		"sonne": # sur le dos : c'est le moment
			if t > (1.6 if sorte != "noctuelle" else 4.0): aller("approche"); pause = 0.8
		"touche":
			v = elan * exp(-7 * t)
			if t > 0.42: aller("approche"); pause = maxf(pause, 0.35)
		"ricoche": # REBOND : elle rebondit partout, et sur ses voisines
			v = elan * exp(-1.3 * t); corps.position.y = leve + absf(sin(t * 9.0)) * 0.5 * exp(-2 * t)
			for o in jeu.vivants(): if o != self and o is Ennemi and not heurte.has(o) and o.global_position.distance_to(global_position) < 1.0 + large + o.large: heurte.append(o); o.recevoir(Etat.force() * 0.8, global_position, true); elan = elan.bounce((global_position - o.global_position).normalized() * Vector3(1, 0, 1)) * 0.9; Sons.jouer("rebond", global_position, 0.7)
			if t > 1.25: aller("sonne" if sorte != "gobelin" else "approche")
		"tombe":
			if t > 0.45: aller("approche"); Fx.gerbe(jeu, global_position, Color("#efe6cf"), 10, 2.5); Sons.jouer("boum", global_position, 0.5)
	if not gob: _animer(v, dt)
	for o in jeu.ennemis: # ils ne se marchent pas dessus
		if o != self and o.vivant and mode != "ricoche": var r: Vector3 = (global_position - o.global_position) * Vector3(1, 0, 1); if r.length() < 1.0 + o.large + large and r.length() > 0.01: v += r.normalized() * 2.0
	velocity = Vector3(v.x, velocity.y - 24 * dt, v.z); move_and_slide()
	if mode == "ricoche" and is_on_wall(): elan = elan.bounce(get_wall_normal()) * Vector3(1, 0, 1); Sons.jouer("rebond", global_position, 0.6)
	if not jeu.arene.is_empty() and camp.is_empty():
		var q := Vector2(global_position.x - jeu.arene[0].x, global_position.z - jeu.arene[0].z); if q.length() > jeu.arene[1] - 0.8: q = q.normalized() * (jeu.arene[1] - 0.8); global_position.x = jeu.arene[0].x + q.x; global_position.z = jeu.arene[0].z + q.y
	else: var b: Vector2 = jeu.monde.zone(global_position.x, global_position.z); if b.x > -0.3: var g: Vector3 = ((camp.c if not camp.is_empty() else h) - global_position) * Vector3(1, 0, 1); global_position += g.normalized() * minf(0.3, b.x + 0.3)
func _chez_soi(h: Vector3, l: float) -> void: # quand s'enerver, quand renoncer
	var loin: float = Vector2(global_position.x - camp.c.x, global_position.z - camp.c.z).length(); var ko: bool = jeu.heros.mode == "ko" or not jeu.joue
	if mode == "flane" and not ko and l < (7.5 if sorte != "noctuelle" else 9.5) and absf(h.y - global_position.y) < 2.6 and not jeu.heros.bloque and not jeu.abri(h): fache = true
	elif fache and not mode in ["flane", "rentre", "vole", "ricoche"] and (loin > camp.r + 13.0 or l > 17.0 or ko or jeu.abri(h)): _jeton(); aller("rentre"); fache = false; param("teinte", _teinte())
	if plaque: plaque.visible = l < 15.0; jauge.visible = l < 15.0 and pv < pv0; plaque.modulate = Color("#fff3dc") if niv < Etat.niveau + 3 else (Color("#ffb347") if niv < Etat.niveau + 5 else Color("#ff5a5a")); jauge.set_instance_shader_parameter("plein", pv / pv0)
func _coup(d: Vector3, l: float, h: Vector3) -> void:
	var f: float = q0.force * (1.0 + 0.12 * rang) * (1.0 + 0.10 * (niv - 1)) * (1.4 if essence == "lourd" else 1.0)
	match sorte:
		"noctuelle":
			if not touche: touche = true; var p := centre() + devant() * 0.4; jeu.tirs.tirer(p, (h + Vector3.UP * 0.75 - p).normalized() * 9.5, f, self, true)
			if t > 0.5: _souffler(1.4, 3.0)
		"bogue":
			if not touche and l < 0.95 and absf(h.y - global_position.y) < 1.1: touche = jeu.heros.recevoir(f, global_position)
			if t > 0.85 or (is_on_wall() and t > 0.15): _jeton(); jeu.jetons += 0; aller("sonne"); pause = randf_range(0.6, 1.6); Fx.gerbe(jeu, global_position, Color("#cbbba6"), 8, 2.5)
		"souchard":
			if not touche and t > 0.10: touche = true; var p := global_position + devant() * 1.7; Fx.onde(jeu, p, 2.4, Color("#ffe0b0"), 0.35); Fx.gerbe(jeu, p, Color("#cbbba6"), 20, 5.0, 0.13); jeu.secouer(0.2); if Vector2(h.x - p.x, h.z - p.z).length() < 2.2 and h.y < global_position.y + 0.8: jeu.heros.recevoir(f, p, true)
			if t > 1.0: _souffler(1.0, 2.2)
		_:
			var gob := a != null
			if not touche and t > (0.12 if gob else 0.02) and t < 0.32 and l < (1.75 if gob else 1.05) and absf(h.y - global_position.y) < 1.5 and (d.normalized().dot(devant()) > 0.35 or l < 0.6): touche = true; jeu.heros.recevoir(f, global_position)
			if t > 0.6: _souffler(1.2, 2.6)
func _souffler(m: float, n: float) -> void: _jeton(); aller("approche"); pause = randf_range(m, n); cote = -cote
func _animer(v: Vector3, dt: float) -> void:
	var c: Node3D = corps.get_child(0)
	match sorte:
		"encrier": # il s'ecrase et s'etire
			var y := 1.0 + 0.09 * sin(phase * 7.0)
			if mode == "elan": y = 1.0 - 0.35 * minf(1, t * 2)
			elif mode == "coup" and t < 0.3: y = 1.3
			c.scale = Vector3(1.0 / sqrt(y), y, 1.0 / sqrt(y)); c.position.y = 0.55 * sin(PI * minf(1, t / 0.32)) if mode == "coup" else 0.0
		"bogue":
			var pivot := 0.42; if mode in ["coup", "ricoche"]: c.rotation.x += dt * 16.0
			elif mode == "sonne": c.rotation.x = lerp_angle(c.rotation.x, PI, 1 - exp(-12 * dt)); c.rotation.z = 0.15 * sin(phase * 14)
			else: c.rotation.x = lerp_angle(c.rotation.x, 0.0, 1 - exp(-10 * dt)); c.rotation.z = (0.12 * sin(phase * 45) if mode == "elan" else 0.10 * sin(phase * 9) * minf(1, v.length()))
			c.position = Vector3(0, pivot, 0) - c.basis * Vector3(0, pivot, 0) + Vector3.UP * absf(sin(phase * 9)) * 0.10 * minf(1, v.length()) * float(mode in ["approche", "flane"])
		"noctuelle":
			var b := sin(phase * (17.0 if mode != "sonne" else 5.0)) * (0.75 if mode != "sonne" else 0.25); M.aileG.rotation.z = b + 0.1; M.aileD.rotation.z = -b - 0.1; c.rotation.x = -0.35 if mode == "elan" else (1.2 if mode == "sonne" else 0.12); c.position.y = 0.55 if mode != "sonne" else 0.25
		"souchard":
			var m := minf(1.0, v.length()); var s := sin(phase * 5.5) * m; M.piedG.rotation.x = 0.6 * s; M.piedD.rotation.x = -0.6 * s; var bx := {"elan": -2.6, "coup": -0.7}.get(mode, 0.0) as float; var k := 1 - exp((-18.0 if mode == "coup" else -7.0) * dt)
			M.brasG.rotation.x = lerpf(M.brasG.rotation.x, bx - 0.35 * s, k); M.brasD.rotation.x = lerpf(M.brasD.rotation.x, bx + 0.35 * s, k); c.rotation.x = lerpf(c.rotation.x, {"elan": -0.18, "coup": 0.35, "sonne": 0.25}.get(mode, 0.0) as float, k); c.rotation.z = 0.05 * s; c.position.y = absf(s) * 0.05
func recevoir(f: float, de: Vector3, gros: bool) -> void:
	if not vivant or mode == "naitre": return
	var dur := sorte == "bogue" and mode in ["elan", "coup"] or armure; fache = true; if armure and not dit_givre: dit_givre = true; jeu.hud.toast("Sa carapace de glace arrête la lame. BRÛLANT la ferait fondre.")
	if mode in ["flane", "rentre"]: aller("approche")
	var x := f * randf_range(0.9, 1.1) * (1.5 if mode in ["vole", "sonne"] else 1.0) * (0.25 if armure else (0.45 if dur else 1.0)) * (1.25 if essence != "" and Etat.rang("e2") > 0 else 1.0) * (1.35 if Etat.equip.arme == "braise" and q0.get("butin") == "minerai" else 1.0); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 0.5, str(maxi(1, roundi(x))), Color("#fff4c8") if not gros else Color("#ffc34a"), 1.0 if not gros else 1.35); Fx.eclair(jeu, centre(), Color("#fff6d8"), 0.7 if not gros else 1.1); Fx.gerbe(jeu, centre(), Color("#7a55d8"), 9, 4.0, 0.07); Sons.jouer("touche" if not dur else "clang", global_position)
	if a: a.eclairer(Color(1, 1, 1, 1))
	else: param("teinte", Color(1, 1, 1, 1)); create_tween().tween_callback(func() -> void: param("teinte", _teinte())).set_delay(0.12)
	if pv <= 0.0: _fin(); return
	var fort := sorte == "souchard" and not gros or dur
	if essence == "rebond" and mode != "ricoche": _jeton(); aller("ricoche"); heurte = [self]; elan = ((global_position - de) * Vector3(1, 0, 1)).normalized() * (15.0 if sorte != "souchard" else 9.0); return
	if mode != "vole" and mode != "ricoche" and not fort and (gros or mode != "coup") and essence != "lourd" or (gros and sorte != "souchard"):
		_jeton(); if mode != "vole" and (mode != "sonne" or gros): aller("touche"); elan = ((global_position - de) * Vector3(1, 0, 1)).normalized() * (9.0 if gros else 3.5) * (0.4 if sorte == "souchard" else 1.0); if a: a.jouer("touche", 1.1, 0.03, true)
func partir() -> void: # le camp se vide sans bruit
	if not vivant: return
	vivant = false; _jeton(); if cercle: cercle.queue_free(); cercle = null
	jeu.ennemis.erase(self); var w := create_tween(); w.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.3); w.tween_callback(queue_free)
func _fin() -> void:
	vivant = false; _jeton(); if cercle: cercle.queue_free(); cercle = null
	if plaque: plaque.queue_free(); jauge.queue_free()
	collision_layer = 0; param("teinte", Color(0, 0, 0, 0)); jeu.vaincu(self); corps.position.y = 0.0
	if a: # le masque casse, le gobelin revient a lui et file
		Fx.gerbe(jeu, centre() + Vector3.UP * 0.5, Color("#2b1d45"), 22, 5.0, 0.10); masque.queue_free(); a.param("encre", 0.0); a.teinte = Color(0, 0, 0, 0); a.mine(1); a.jouer("ko", 1.0, 0.05, true); Sons.jouer("masque", global_position); var w := create_tween(); w.tween_interval(1.5); w.tween_callback(func() -> void: a.mine(2); a.jouer("joie", 1.0, 0.25); Fx.chiffre(jeu, centre() + Vector3.UP * 0.8, ["Merci !", "Où suis-je ?", "Libre !"].pick_random(), Color("#d8ffb0"), 0.8)); w.tween_interval(1.1); w.tween_callback(func() -> void: Fx.gerbe(jeu, centre(), Color("#efe6cf"), 18, 3.0, 0.12, 0.5, -1.0); Sons.jouer("pouf", global_position)); w.tween_callback(queue_free)
	else: corps.position.y = leve; Fx.gerbe(jeu, centre(), Color("#5a3aa8"), 26, 5.0, 0.11); if not sorte in ["encrier"]: Fx.gerbe(jeu, centre(), Color("#a8e07a"), 14, 4.0, 0.08, 0.8, -2.0)
	if a == null: Sons.jouer("ko", global_position); var w := create_tween(); w.tween_property(corps, "scale", Vector3(1.5, 0.05, 1.5), 0.16); w.tween_property(corps, "scale", Vector3.ONE * 0.01, 0.14); w.tween_callback(queue_free)
