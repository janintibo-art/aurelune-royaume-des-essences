class_name PointFinal extends Node3D
# Le Point Final. Un : il ponctue, puis sa plume se plante, et c'est le moment. Deux : ses parentheses se referment, les habitants s'en melent. Trois : on ne le frappe plus, on change son point en trois points.
class Rond extends Node3D: # un des trois points : il attend une Essence, une seule
	var jeu; var veut := "leger"; var vivant := true; var mode := "attend"; var large := 0.7; var patron: PointFinal; var corps: Node3D; var signe: Label3D; var t := 0.0; var bon := false
	func _ready() -> void:
		corps = Modele.creer("noyau"); corps.scale = Vector3.ONE * 4.2; corps.position.y = 1.0; add_child(corps); Modele.param(corps, "teinte", Color(0.05, 0.03, 0.10, 0.92)); signe = Label3D.new(); signe.text = Chose.NOMS[veut]; signe.font_size = 72; signe.pixel_size = 0.0075; signe.modulate = Chose.COULEURS[veut]; signe.outline_size = 22; signe.outline_modulate = Color(0.1, 0.05, 0.2); signe.billboard = BaseMaterial3D.BILLBOARD_ENABLED; signe.no_depth_test = true; signe.position.y = 2.5; add_child(signe)
	func _process(dt: float) -> void: t += dt; corps.position.y = 1.0 + 0.12 * sin(t * 2.0 + position.x); corps.rotation.y += dt
	func centre() -> Vector3: return global_position + Vector3.UP
	func recevoir(_f: float, _de: Vector3, _g: bool) -> void: Sons.jouer("clang", global_position, 0.6); patron.dire("L'épée glisse dessus. Chaque point réclame une Essence : la sienne est écrite au-dessus.")
	func sceller(e: String) -> void:
		if not vivant or e == "": return
		if e != veut: Sons.jouer("non", global_position); patron.dire("Celui-là réclame %s." % Chose.NOMS[veut]); return
		vivant = false; bon = true; signe.visible = false; Modele.param(corps, "teinte", Color(Chose.COULEURS[e], 0.95)); Sons.jouer("sceau", global_position); Fx.gerbe(jeu, centre(), Chose.COULEURS[e], 30, 6.0, 0.12, 1.0); patron.un_point()
var jeu; var vivant := true; var mode := "attend"; var large := 1.0; var pv := 9000.0; var pv0 := 9000.0; var phase := 1; var c0 := Vector3.ZERO; var modele: Node3D; var P := {}; var t := 0.0; var temps := 0.0; var lacet := 0.0; var suite := -1; var ouvert := 0.0; var bouge := 0.0; var dit := 0.0; var tape := false; var ondes: Array = []; var ombre: MeshInstance3D; var vise := Vector3.ZERO; var ronds: Array = []; var gros: Node3D; var chute := 0.0; var aide_t := 9.0; var aide_i := 0; var salve := 0
const CHUTE := 42.0
func _ready() -> void:
	modele = Modele.creer("point_final"); add_child(modele); for n: String in ["corps", "chapeau", "brasG", "brasD", "jambeG", "jambeD"]: P[n] = modele.find_child(n, true, false); P[n].set_meta("y", P[n].position.y)
	ombre = Fx.cercle(self, global_position, 2.4, Color("#2b1f4a")); ombre.top_level = true; ombre.visible = false
func _exit_tree() -> void:
	for o: Dictionary in ondes: if is_instance_valid(o.n): o.n.queue_free()
	for r in ronds: if is_instance_valid(r): jeu.ennemis.erase(r); r.queue_free()
	if is_instance_valid(gros): gros.queue_free()
func centre() -> Vector3: return global_position + Vector3.UP * 1.4
func devant() -> Vector3: return Vector3(sin(lacet), 0, cos(lacet))
func aller(m: String) -> void: mode = m; t = 0.0; tape = false; salve = 0
func dire(s: String) -> void: if dit <= 0.0: dit = 5.0; jeu.hud.toast(s)
func sceller(e: String) -> void:
	if e == "": return
	Sons.jouer("sceau", global_position); dire({"leger": "« LÉGER ? Merci. On me dit toujours que je suis pesant. »", "lourd": "« LOURD. Oui. C'est exactement l'effet que je fais. »", "rebond": "« REBOND ? Un point ne rebondit pas, jeune homme. »", "brulant": "« BRÛLANT. C'est la première fois qu'on me trouve chaleureux. »", "collant": "« COLLANT. Allons, je partais. »", "froid": "« FROID. On me l'a déjà dit. »"}.get(e, "Il prend note."))
func graine() -> void: if mode != "plante" and phase < 3: Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, "Retour à l'envoyeur !", Color("#ffe08a"), 1.0); pv = maxf(_plancher(), pv - 160.0); _planter(2.2)
func recevoir(f: float, _de: Vector3, grand: bool) -> void:
	if not vivant or mode in ["attend", "paix"]: return
	if phase == 3: Sons.jouer("non", global_position); dire("Nilwen : « Laisse-le, Haru ! Les points ! Il faut changer les trois points ! »"); return
	var nu := mode == "plante"; var x := f * randf_range(0.9, 1.1) * (1.3 if nu else 0.2); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.5, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9b0d0"), 1.3 if grand and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.7
	else: dire("Il pare tout avec son carnet. Attends que sa plume se plante dans le sol !")
	if pv > _plancher(): return
	pv = _plancher(); if phase == 1: _deux()
	else: _trois()
func _plancher() -> float: return pv0 * (0.5 if phase == 1 else 0.0)
func _deux() -> void:
	phase = 2; dit = 0.0; jeu.tirs.vider(); aller("parenthese"); jeu.hud.banniere("ENTRE PARENTHÈSES"); dire("« Je vais abréger. » Ses parenthèses se referment : saute par-dessus !")
func _planter(s: float) -> void: aller("plante"); ouvert = s; bouge = 1.0; Sons.jouer("clang", global_position)
func onde(r0: float, v: float) -> void: var n := Fx.cercle(jeu, c0 + Vector3.UP * 0.10, 1.0, Color("#ff4f7b")); var p: Vector3 = global_position if v > 0.0 else c0; n.global_position = Vector3(p.x, jeu.monde.sol(p.x, p.z) + 0.12, p.z); ondes.append({"n": n, "r": r0, "v": v, "p": p, "f": false})
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); if not vivant or mode in ["attend", "paix"]: return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko" and jeu.hud.lignes.is_empty(); _ondes(dt, h)
	if mode in ["suit", "note"] and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-4 * dt))
	if phase == 3: _descendre(dt, libre); return
	if phase == 2 and libre: _aide(dt)
	match mode:
		"suit": # il trottine autour, a bonne distance
			var u := d.normalized(); var va := u * signf(l - 5.0) * float(absf(l - 5.0) > 0.7) * 2.2 + Vector3(u.z, 0, -u.x) * 1.1; _pas(va * dt); if t > (1.5 if phase == 1 else 1.1) and libre: suite += 1; aller((["note", "saut", "note", "saut"] if phase == 1 else ["parenthese", "saut", "note", "saut"])[suite % 4])
		"note": # il ecrit des points, et ils roulent
			var n := 3 if phase == 1 else 4
			if salve < n and t > 0.6 + salve * 0.42:
				salve += 1; var g := global_position + devant() * 1.5 + Vector3.UP * 0.8; Sons.jouer("crache", g); for k: float in ([0.0] if salve % 2 == 1 else [-0.20, 0.20]): jeu.tirs.tirer(g, ((h + Vector3.UP * 0.7 - g) * Vector3(1, 0.7, 1)).normalized().rotated(Vector3.UP, k) * 9.5, 15.0, self, true)
			if t > 0.9 + n * 0.42: jeu.astuce("pf_renvoi", "Un coup d'épée renvoie ses points."); aller("suit")
		"saut": # il bondit, vise l'ombre de Haru, et sa plume se plante
			if t < 0.5: vise = global_position
			elif t < 1.75:
				if t < 1.35: vise = vise.lerp(h, 1 - exp(-5 * dt))
				var e := (vise - c0) * Vector3(1, 0, 1); if e.length() > jeu.arene[1] - 1.6: vise = c0 + e.normalized() * (jeu.arene[1] - 1.6)
				var y: float = jeu.monde.sol(vise.x, vise.z); ombre.visible = true; ombre.global_transform = Transform3D(Basis.from_scale(Vector3(2.4, 1, 2.4)), Vector3(vise.x, y + 0.09, vise.z)); ombre.set_instance_shader_parameter("plein", clampf((t - 0.5) / 1.25, 0, 1)); global_position = global_position.lerp(Vector3(vise.x, y + 7.0 * sin(clampf((t - 0.5) / 1.25, 0, 1) * PI * 0.62 + 0.02), vise.z), 1 - exp(-9 * dt))
			else:
				var y2: float = jeu.monde.sol(vise.x, vise.z); global_position = global_position.move_toward(Vector3(vise.x, y2, vise.z), 34.0 * dt)
				if global_position.y < y2 + 0.05:
					ombre.visible = false; Sons.jouer("golem_poing", global_position); jeu.secouer(0.35); Fx.gerbe(jeu, global_position + Vector3.UP * 0.2, Color("#2b1f4a"), 40, 8.0, 0.16)
					if Vector2(h.x - vise.x, h.z - vise.z).length() < 2.4: jeu.heros.recevoir(26.0, global_position, true)
					onde(1.6, 8.5); _planter(3.4 if phase == 1 else 2.9); jeu.astuce("pf_plume", "Sa plume est plantée : frappe !")
		"plante":
			ouvert -= dt; if ouvert <= 0.0: Sons.jouer("pouf", global_position); aller("suit")
		"parenthese": # deux arcs se referment sur la place
			if not tape and t > 0.7: tape = true; Sons.jouer("magie", global_position); onde(jeu.arene[1] - 0.4, -4.2)
			if t > 1.5 and salve == 0 and phase == 2 and pv < pv0 * 0.25: salve = 1; onde(jeu.arene[1] - 0.4, -4.2)
			if t > 2.6: aller("suit")
func _pas(v: Vector3) -> void:
	var p := global_position + v; var e := (p - c0) * Vector3(1, 0, 1); if e.length() > jeu.arene[1] - 1.8: p = c0 + e.normalized() * (jeu.arene[1] - 1.8)
	p.y = jeu.monde.sol(p.x, p.z); global_position = p
func _ondes(dt: float, h: Vector3) -> void:
	for o: Dictionary in ondes:
		o.r += o.v * dt; o.n.scale = Vector3(maxf(0.05, o.r), 1, maxf(0.05, o.r)); var x: float = Vector2(h.x - o.p.x, h.z - o.p.z).length()
		if not o.f and absf(x - o.r) < 0.45 and h.y < jeu.monde.sol(h.x, h.z) + 0.45: if jeu.heros.recevoir(17.0, o.p) or jeu.heros.invincible > 0.0: o.f = true
		if o.r > 12.0 or o.r < 0.3: o.n.queue_free(); o.n = null
	ondes = ondes.filter(func(o: Dictionary) -> bool: return o.n != null)
func _aide(dt: float) -> void: # les habitants s'en melent, chacun a sa facon
	aide_t -= dt; if aide_t > 0.0: return
	aide_t = 9.0; var q: String = ["tilia", "pepin", "brume", "orwen", "clapot", "grumo"][aide_i % 6]; aide_i += 1; var p: Vector3 = jeu.heros.global_position
	match q:
		"tilia": Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * 0.3); Fx.onde(jeu, p, 2.4, Color("#8fe6a0"), 0.6); jeu.hud.toast("Tilia : « La soupe ! Attrape ! »")
		"brume": Etat.magie = Etat.magie_max(); Fx.onde(jeu, p, 2.4, Color("#b9c8ff"), 0.6); jeu.hud.toast("Brume : « ...Les étoiles disent que tu es fatigué. Tiens. »")
		"pepin": if mode in ["suit", "note"]: Fx.gerbe(jeu, centre(), Color("#ffb84a"), 40, 7.0, 0.15); Sons.jouer("boum", global_position); _planter(3.0)
		"orwen": if mode in ["suit", "note"]: for k in 5: jeu.fleche(c0 + Vector3(sin(k * 0.5 - 1.0), 0.45, -cos(k * 0.5 - 1.0)) * 9.0, self, 90.0)
		"clapot": jeu.tirs.vider(); if mode in ["suit", "note"]: Sons.jouer("plouf", global_position); Fx.gerbe(jeu, centre(), Color("#bfe8ff"), 50, 7.0, 0.16); _planter(2.4)
		"grumo": Etat.eclats += 2; heros_fort(); jeu.hud.toast("Grumo : « Votre monnaie, monsieur Haru ! Et bon courage ! »")
	if q in ["pepin", "orwen", "clapot"]: jeu.hud.toast({"pepin": "Pépin : « ÇA EXPLOSE ! Exprès ! Pour une fois ! »", "orwen": "Orwen : « Archers. Sur le gros rond. »", "clapot": "Clapot : « PRENDS ÇA ! C'est de l'eau ! De l'EAU ! »"}[q])
func heros_fort() -> void: jeu.heros.gagner_unisson(50.0)
func _trois() -> void: # il pose le dernier point, au-dessus de la place
	phase = 3; pv = 0.0; dit = 0.0; jeu.tirs.vider(); ombre.visible = false; for o: Dictionary in ondes: o.n.queue_free()
	ondes.clear(); aller("final"); chute = 0.0; global_position = Vector3(c0.x, jeu.monde.sol(c0.x, c0.z), c0.z); Sons.jouer("golem", global_position, 1.0, 0.5); jeu.secouer(0.3); jeu.hud.banniere("LE DERNIER POINT")
	gros = Modele.creer("noyau"); jeu.add_child(gros); Modele.param(gros, "teinte", Color(0.04, 0.02, 0.08, 0.96)); gros.global_position = c0 + Vector3.UP * 16.0; gros.scale = Vector3.ONE * 4.0; var L: Array = Etat.essences.duplicate(); L.shuffle()
	for i in 3: var r := Rond.new(); r.jeu = jeu; r.patron = self; r.veut = L[i % L.size()]; r.process_mode = PROCESS_MODE_PAUSABLE; var a := i * TAU / 3.0 + 0.5; var p := c0 + Vector3(sin(a), 0, cos(a)) * 4.8; p.y = jeu.monde.sol(p.x, p.z); r.position = p; jeu.add_child(r); jeu.ennemis.append(r); ronds.append(r); Fx.gerbe(jeu, p + Vector3.UP, Color("#2b1f4a"), 24, 5.0, 0.12)
	jeu.hud.dire([["point", "Vous vous battez bien. C'est noté. Mais toute phrase s'arrête, jeune homme. Je pose le dernier point, et je rentre."], ["nilwen", "Haru, au-dessus de nous ! S'il touche le sol, l'histoire est finie !"], ["haru", "Un point, ça veut dire que c'est fini. Et... trois points ?"], ["nilwen", "Trois points, ça veut dire... qu'il y a une suite ! Regarde : il en est tombé trois autour de lui !"]])
func _descendre(dt: float, libre: bool) -> void:
	if not is_instance_valid(gros): return
	if libre: chute += dt
	var k := chute / CHUTE; gros.global_position = gros.global_position.lerp(c0 + Vector3.UP * lerpf(16.0, 4.6, k), 1 - exp(-3 * dt)); gros.scale = Vector3.ONE * lerpf(4.0, 17.0, k); gros.rotation.y += dt * 0.4
	if libre and t > 4.5: t = 0.0; onde(1.4, 5.5); Sons.jouer("golem_pas", global_position)
	if k < 1.0: return
	chute = CHUTE * 0.35; jeu.heros.invincible = 0.0; jeu.heros.recevoir(45.0, c0, true); jeu.secouer(0.5); Sons.jouer("boum", c0); Fx.gerbe(jeu, c0 + Vector3.UP, Color("#2b1f4a"), 70, 10.0, 0.2); dire("Les habitants le repoussent vers le haut ! Vite, les trois points !")
func reste() -> int: return ronds.filter(func(r: Rond) -> bool: return not r.bon).size()
func un_point() -> void:
	Fx.chiffre(jeu, jeu.heros.global_position + Vector3.UP * 2.0, [".", "..", "..."][2 - reste()], Color("#ffe08a"), 1.6); chute = maxf(0.0, chute - 6.0); if reste() > 0: return
	vivant = false; mode = "paix"; for o: Dictionary in ondes: o.n.queue_free()
	ondes.clear(); Sons.jouer("niveau", global_position); Fx.onde(jeu, c0 + Vector3.UP * 0.2, 12.0, Color("#ffe08a"), 1.4); var g := gros; var w := g.create_tween(); w.tween_property(g, "scale", Vector3.ONE * 0.1, 1.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); w.tween_callback(func() -> void: Fx.gerbe(jeu, g.global_position, Color("#fff6d8"), 90, 9.0, 0.16, 1.8, -1.5); g.queue_free()); jeu.royaume.siege.gagne()
func _poses(dt: float) -> void:
	var k := 1 - exp(-10.0 * dt); modele.rotation.y = lerp_angle(modele.rotation.y, lacet, k); var marche := sin(temps * 11.0) if mode == "suit" else 0.0; var E := {"jambeG": Vector3(marche * 0.6, 0, 0), "jambeD": Vector3(-marche * 0.6, 0, 0), "brasG": Vector3(0.06 * sin(temps * 2.0), 0, 0), "brasD": Vector3(0.05 * sin(temps * 2.0 + 1.0), 0, 0), "chapeau": Vector3(0, 0, 0.03 * sin(temps * 2.4)), "corps": Vector3(0, 0, 0.04 * marche)}; var y := 0.05 * absf(sin(temps * 5.5)) if mode == "suit" else 0.02 * sin(temps * 2.0)
	match mode:
		"note": E.brasD.x = -0.5 + 0.35 * sin(temps * 14.0); E.corps.x = 0.10
		"saut": E.brasD.x = -1.4 if t < 1.75 else 0.2; E.jambeG.x = -0.5; E.jambeD.x = -0.5; y = -0.18 if t < 0.5 else 0.0
		"plante": E.brasD.x = 0.35; E.corps = Vector3(0.22, 0, 0.06 * sin(temps * 12.0)); E.brasG.x = 0.7; E.chapeau.x = 0.25
		"parenthese": E.brasG.z = 1.1; E.brasD.z = -1.1
		"final": E.brasD.x = -2.4; E.brasG.x = -0.8; E.corps.x = -0.10
	for n: String in E: P[n].quaternion = P[n].quaternion.slerp(Quaternion.from_euler(E[n]), k)
	P.chapeau.position.y = lerpf(P.chapeau.position.y, P.chapeau.get_meta("y") + bouge * 0.35, 1 - exp(-16 * dt)); modele.position.y = lerpf(modele.position.y, y, k); modele.scale = Vector3(1.0 + 0.06 * bouge * sin(temps * 40.0), 1.0 - 0.05 * bouge, 1.0)
