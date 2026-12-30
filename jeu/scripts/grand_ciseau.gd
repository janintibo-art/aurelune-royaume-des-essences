class_name GrandCiseau extends RoiGivre
# Le Grand Ciseau. Un : il plonge, ses pointes restent dans le papier, COLLANT les y garde. Deux : ses lames se separent, un fil les reunit. Trois : on ne le frappe plus, on recoud la page qu'il a dechiree.
class Lame extends Node3D: # une moitie de ciseau
	var jeu; var maitre; var vivant := true; var mode := "ronde"; var essence := ""; var pv := 1.0; var pv0 := 1.0; var large := 0.9; var fil_t := 0.0; var cloue := 0.0; var t := 0.0; var v := Vector3.ZERO; var corps: Node3D; var tape := false
	func centre() -> Vector3: return global_position + Vector3.UP * 2.0
	func graine() -> void: pass
	func recevoir(_f: float, _d: Vector3, _g: bool) -> void: Sons.jouer("clang", global_position, 0.7); if jeu.nature != "": maitre._dire("Une lame seule ne craint rien. Mais deux lames au bout du même fil...")
	func sceller(e: String) -> void:
		if e == "": return
		Sons.jouer("sceau", global_position); Fx.gerbe(jeu, centre(), Chose.COULEURS[e], 16, 4.0)
		if e == "lie": fil_t = 10.0; Modele.param(corps, "teinte", Color(Chose.COULEURS.lie, 0.55)); maitre._fil_pose()
		elif e == "lourd": cloue = 4.5; mode = "ronde"; t = 0.0; maitre._dire("Clouée au sol ! L'autre, maintenant : passe le fil.")
		else: maitre._dire("Le mot glisse sur l'acier. Il faudrait les remettre ensemble.")
const COULEUR := Color("#ffd76a"); const FORCE := 26.0; const PLONGEE := 1.35
var lames: Array = []; var disque: MeshInstance3D; var vise := Vector3.ZERO; var tour := 0.0; var angle := 0.0; var points := 0; var agrafes: Array = []; var levee := 0.0; var bascule := 0.0; var ecarte := 0.1; var noeud := 0.0
func _ready() -> void:
	pv = 19000.0; pv0 = 19000.0; large = 1.5; mal_onde = 20.0; modele = Modele.creer("grand_ciseau"); add_child(modele)
	for n in ["corps", "lameG", "lameD"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 1.05; s.height = 4.0; col.shape = s; col.position.y = 2.0; b.add_child(col); add_child(b)
	trace = _marque(BoxMesh.new()); (trace.mesh as BoxMesh).size = Vector3(2.4, 0.04, 13.0); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(0.86, 0.72, 1.0, 0.8)
	var d := CylinderMesh.new(); d.top_radius = 2.3; d.bottom_radius = 2.3; d.height = 0.04; d.radial_segments = 40; disque = _marque(d)
func ranger() -> void: # tout ce qu'il laisse derriere lui
	for l in lames: if is_instance_valid(l): jeu.ennemis.erase(l); l.queue_free()
	for a in agrafes: if is_instance_valid(a): a.queue_free()
	lames.clear(); agrafes.clear(); jeu.fil.extra = []; for n: String in P: P[n].visible = true
func centre() -> Vector3: return global_position + Vector3.UP * (2.2 + levee)
func aller(q: String) -> void: super(q); disque.visible = false
func reveil() -> void: aller("reveil"); Sons.jouer("clang", global_position, 1.0, 0.6)
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"] or e == "": return
	Sons.jouer("sceau", global_position); if ouvert > 0.0: return
	if phase == 3: _dire("Il ne se défend plus : il coupe. C'est la page qu'il faut soigner. LIÉ d'un œillet à celui d'en face."); return
	if phase == 2: _dire("Ses yeux ne risquent rien, là-haut. Ce sont les lames qu'il faut réunir."); return
	if e == "collant":
		if mode == "plante": fendre()
		else: _dire("La glu glisse sur l'acier. Mais quand il plonge, ses pointes restent un instant dans le papier...")
	elif e == "lie": _dire("Un fil, et rien au bout. Il l'a coupé avant qu'il ne touche terre.")
	else: _dire({"leger": "Il saute déjà bien assez haut.", "lourd": "Il s'enfonce un peu plus, et ressort aussitôt. Il faudrait que ça colle.", "brulant": "L'acier rougit, puis bleuit. Il trouve ça joli.", "froid": "Du givre sur une lame : elle n'en coupe que mieux.", "rebond": "Il fait « ting », et c'est tout."}.get(e, "Rien."))
func fendre() -> void:
	if ouvert > 0.0 or not vivant: return
	aller("nu"); ouvert = NU; bouge = 1.0; Sons.jouer("colle", global_position); Sons.jouer("masque", global_position); jeu.choc(0.06, 0.3); Fx.eclair(jeu, centre(), COULEUR, 2.0); Fx.chiffre(jeu, global_position + Vector3.UP * 5.2, "Coincé !" if phase == 1 else "Réunies !", Color("#ffe08a"), 1.2)
	if not Etat.fait("gc_dit"): Etat.faire("gc_dit"); jeu.hud.toast("Ses lames sont prises : c'est le moment, frappe !")
func _refermer() -> void:
	ouvert = 0.0; Sons.jouer("clang", global_position); Fx.gerbe(jeu, global_position + Vector3.UP, Color("#fff3dc"), 24, 6.0, 0.14)
	if phase == 2: _separer()
	else: aller("nova"); t = 0.3
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	if phase == 3: Sons.jouer("clang", global_position, 0.6); if jeu.nature != "": _dire("Nilwen : « Laisse-le, Haru ! La page, vite, avant qu'elle parte en deux ! »")
	if phase == 3: return
	var nu := ouvert > 0.0; if phase == 2 and not nu: Sons.jouer("clang", global_position, 0.6); return
	var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.6, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.6; Fx.eclair(jeu, centre(), Color("#fff0c0"), 0.8)
	else: _dire("L'épée ripe sur l'acier. Quand il plonge, ses pointes se plantent : COLLANT, à ce moment-là !")
	if pv <= pv0 * (3 - phase) / 3.0:
		pv = pv0 * (3 - phase) / 3.0; phase += 1; ouvert = 0.0; dit = 0.0; suite = 0
		if phase == 2: jeu.hud.banniere("SES LAMES SE SÉPARENT"); _separer(); _dire("Deux lames, chacune de son côté. Il n'y a rien pour les tenir ensemble... sauf un fil.")
		else: _dechirer()
# ------------------------------------------------------------------ deuxieme temps : deux lames
func _separer() -> void:
	ranger(); aller("separe"); tour = -1.4; angle = randf() * TAU; noeud = 0.0; mur(false); P.lameG.visible = false; P.lameD.visible = false; Sons.jouer("ronce", global_position, 0.8, 1.5); Fx.onde(jeu, global_position + Vector3.UP * 0.2, 6.0, COULEUR, 0.6)
	for i in 2:
		var l := Lame.new(); l.jeu = jeu; l.maitre = self; l.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(l); l.corps = Modele.creer("grand_ciseau"); l.add_child(l.corps); l.global_position = global_position + Vector3(2.0 * i - 1.0, 0, 0); lames.append(l); jeu.ennemis.append(l)
		for n: String in ["corps", "lameD" if i == 0 else "lameG"]: l.corps.find_child(n, true, false).visible = false
func _fil_pose() -> void:
	if lames.size() == 2 and lames.all(func(l: Lame) -> bool: return l.fil_t > 0.0):
		noeud = 0.01; Sons.jouer("resolu", global_position)
		for l: Lame in lames: l.mode = "tire"; l.t = 0.0
	else: jeu.astuce("gc_fil", "Une lame tient le fil. Vite, l'autre bout sur la deuxième !")
func _lames(dt: float, h: Vector3, libre: bool) -> void:
	angle += dt * 0.55; tour += dt; trace.visible = false; var L: Array = lames; if L.size() < 2: return
	if noeud > 0.0: # le fil se tend, et les ramene au milieu
		noeud += dt; for i in 2: var o: Vector3 = L[1 - i].global_position; L[i].global_position = L[i].global_position.move_toward((L[i].global_position + o) / 2.0, dt * (4.0 + 14.0 * noeud)); L[i].corps.rotation.y += dt * 9.0
		if L[0].global_position.distance_to(L[1].global_position) < 0.8: var q: Vector3 = (L[0].global_position + L[1].global_position) / 2.0; global_position = Vector3(q.x, centre_salle.y, q.z); ranger(); noeud = 0.0; Sons.jouer("clang", q); jeu.secouer(0.3); fendre()
		return
	for i in 2:
		var l: Lame = L[i]; l.t += dt; l.fil_t = maxf(0.0, l.fil_t - dt); l.cloue = maxf(0.0, l.cloue - dt); if l.fil_t <= 0.0: Modele.param(l.corps, "teinte", Color(0, 0, 0, 0))
		var d := (h - l.global_position) * Vector3(1, 0, 1); var ca := l.corps.rotation; var p := l.global_position
		if l.cloue > 0.0: l.corps.rotation = Vector3(lerp_angle(ca.x, 0.25, 0.1), ca.y, 0.05 * sin(temps * 30.0)); continue
		match l.mode:
			"ronde":
				var a := angle + i * PI; p = p.move_toward(centre_salle + Vector3(cos(a) * 8.6, 0.25 * sin(temps * 2.0 + i) + 0.3, sin(a) * 8.6), dt * 6.5); l.corps.rotation = Vector3(lerp_angle(ca.x, 0.0, 0.1), lerp_angle(ca.y, atan2(d.x, d.z), 0.1), 0.12 * sin(temps * 3.0))
				if tour > 2.1 and libre and i == suite % 2 and p.distance_to(h) > 3.0: tour = 0.0; suite += 1; l.mode = "vise"; l.t = 0.0
			"vise":
				if l.t < 0.62: l.corps.rotation.y = atan2(d.x, d.z)
				l.corps.rotation.x = lerp_angle(ca.x, -0.5, 0.12); var u := Vector3(sin(l.corps.rotation.y), 0, cos(l.corps.rotation.y)); trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, l.corps.rotation.y), Vector3(p.x, centre_salle.y + 0.07, p.z) + u * 6.5); trace.material_override.albedo_color.a = 0.15 + 0.45 * minf(1.0, l.t); if l.t > 1.0: l.mode = "file"; l.t = 0.0; l.tape = false; l.v = u * 19.0; Sons.jouer("souffle", p)
			"file":
				l.corps.rotation.x = lerp_angle(ca.x, 1.45, 0.3); p += l.v * dt; p.y = centre_salle.y + 0.2; if not l.tape and d.length() < 1.9 and h.y < centre_salle.y + 2.4: l.tape = true; jeu.heros.recevoir(FORCE, p, true)
				var q := (p - centre_salle) * Vector3(1, 0, 1); if q.length() > 13.2: q = q.normalized() * 13.2; p = Vector3(centre_salle.x + q.x, p.y, centre_salle.z + q.z)
				if l.t > 0.72: l.mode = "ronde"; l.t = 0.0
		l.global_position = p
	if suite % 5 == 4 and tour > 1.2 and not tape and libre: tape = true; _pluie(h, 4)
	elif suite % 5 != 4: tape = false
# ------------------------------------------------------------------ troisieme temps : recoudre
func _dechirer() -> void:
	ranger(); points = 0; levee = 0.0; aller("suit"); suite = 0; mur(true); pv = pv0 / 3.0; jeu.fil.vider_choses(); var K: Reliure = jeu.ciel.reliure; K.R.fente.visible = true; K.R.fente.scale = Vector3(0.05, 1, 1); create_tween().tween_property(K.R.fente, "scale", Vector3.ONE, 0.7).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	jeu.secouer(0.5); Sons.jouer("ronce", centre_salle, 1.0, 0.7); jeu.hud.banniere("LA PAGE SE DÉCHIRE"); for o in K.oeils: o._presence(true); o.sceller_doux()
	jeu.hud.dire([["ciseau", "C'est de travers. C'est de travers. C'EST DE TRAVERS !"], ["nilwen", "Haru, la page ! Elle part en deux !"], ["haru", "On ne recoupe pas. On recoud. Les œillets, de chaque côté : un fil de l'un à l'autre, bien en face."]])
func _coudre() -> void:
	var K: Reliure = jeu.ciel.reliure; var F: Fil = jeu.fil; if F.C.size() < 2: return
	var a := K.oeils.find(F.C[0]); var b := K.oeils.find(F.C[1]); if a < 0 or b < 0: return
	if a % 3 != b % 3: F._rendre(F.C[0]); Sons.jouer("non", K.oeils[b].position); dit = 0.0; _dire("De biais, ça ferait un pli. Juste en face !"); return
	F.vider_choses(); for i: int in [a, b]: K.oeils[i]._presence(false)
	points += 1; pv = pv0 / 3.0 * (1.0 - points / 3.0); var q := (K.oeils[a].position + K.oeils[b].position) / 2.0; var n := Modele.creer("agrafe"); jeu.add_child(n); n.global_position = q + Vector3.UP * 0.05; n.scale = Vector3(1, 1, 0.05); agrafes.append(n); n.create_tween().tween_property(n, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Sons.jouer("resolu", q); Fx.gerbe(jeu, q + Vector3.UP * 0.3, Chose.COULEURS.lie, 40, 6.0, 0.12, 1.0); Fx.onde(jeu, q, 4.0, Chose.COULEURS.lie, 0.7); Fx.chiffre(jeu, q + Vector3.UP * 1.6, "%d / 3" % points, Color("#ffe08a"), 1.2); if points >= 3: _fin()
func _couper(p: Vector3) -> void: # un fil qui attend, tout pres de ses pointes
	var F: Fil = jeu.fil; if phase != 3 or F.C.size() != 1 or F.C[0].position.distance_to(p) > 3.2: return
	F.vider_choses(); Sons.jouer("clang", p, 1.0, 1.4); dit = 0.0; _dire("Clic. Il a coupé le fil qui attendait. Attire-le ailleurs d'abord.")
func _pluie(h: Vector3, n: int) -> void: Sons.jouer("magie", h, 0.8); for i in n: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.8)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 14.0: _pic(p, 1.0 + 0.15 * i)
func _pic(p: Vector3, d: float) -> void:
	super(p, d); var n: Node3D = pics[-1].n; for c in n.get_children(): c.queue_free()
	var k := Modele.creer("epingle", false); k.scale = Vector3.ONE * 1.5; n.add_child(k)
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt); if not vivant or mode == "dort": return
	if not jeu.hud.lignes.is_empty(): return
	t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"
	jeu.fil.extra = lames.filter(func(x: Lame) -> bool: return x.fil_t > 0.0).map(func(x: Lame) -> Vector3: return x.centre()) if phase == 2 else []
	if ouvert > 0.0:
		ouvert -= dt; if col.disabled and l > 1.7: mur(true)
		if ouvert <= 0.0: _refermer()
		return
	if phase == 2: global_position = global_position.move_toward(centre_salle, dt * 5.0); lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-3 * dt)); _lames(dt, h, libre); return
	if phase == 3: _coudre(); if not vivant: return
	global_position.y = centre_salle.y; if mode in ["suit", "nova"] and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-4.5 * dt))
	match mode:
		"reveil": if t > 2.0: aller("suit")
		"suit":
			v = v.lerp(devant() * 3.0 * signf(l - 5.0) * float(absf(l - 5.0) > 0.6), 1 - exp(-4 * dt)); _avance(dt); if fmod(t, 0.55) < dt and v.length() > 0.8: Sons.jouer("golem_pas", global_position, 0.35, 1.6)
			if t > (1.35 if phase == 1 else 1.7) and libre: suite += 1; aller((["plonge", "vise", "plonge", "lances", "nova"] if phase == 1 else ["plonge", "vise", "nova"])[suite % (5 if phase == 1 else 3)])
		"vise": # il s'ouvre, puis il file en claquant
			var k := t / 1.0; if k < 0.62: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-8 * dt))
			trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, lacet), global_position + devant() * 6.5 + Vector3.UP * 0.07); trace.material_override.albedo_color.a = 0.15 + 0.45 * k; if k >= 1.0: aller("glisse"); v = devant() * 17.0; Sons.jouer("souffle", global_position)
		"glisse":
			_avance(dt); if fmod(t, 0.16) < dt: Sons.jouer("clang", global_position, 0.4, 1.5); Fx.gerbe(jeu, global_position + Vector3.UP * 0.6, Color("#fff3dc"), 6, 4.0, 0.14)
			if not tape and l < 2.2 and h.y < global_position.y + 2.4: tape = true; jeu.heros.recevoir(FORCE, global_position, true)
			if t > 0.7: v = Vector3.ZERO; aller("suit")
		"plonge": # un rond suit Haru, s'arrete, et il y tombe pointes en bas
			if tape: return
			if t < 0.95: vise = Vector3(h.x, centre_salle.y, h.z); if not col.disabled: mur(false)
			var g := vise - global_position; g.y = 0.0; global_position += g.limit_length(minf(g.length(), 15.0 * dt)); disque.visible = true; disque.global_transform = Transform3D(Basis(), vise + Vector3.UP * 0.12); disque.material_override.albedo_color.a = 0.15 + 0.4 * minf(1.0, t / PLONGEE)
			if t >= PLONGEE:
				global_position = vise; Sons.jouer("golem_poing", vise); Sons.jouer("clang", vise, 0.9, 0.7); jeu.secouer(0.3); Fx.gerbe(jeu, vise + Vector3.UP * 0.2, Color("#fff3dc"), 34, 7.0, 0.16); Fx.onde(jeu, vise + Vector3.UP * 0.1, 3.0, COULEUR, 0.4); if Vector2(h.x - vise.x, h.z - vise.z).length() < 2.3 and h.y < vise.y + 2.0: jeu.heros.recevoir(FORCE + 3.0, vise, true)
				aller("plante"); _couper(vise); if phase == 1: jeu.astuce("gc_plante", "Ses pointes sont dans le papier : COLLANT, maintenant !")
		"plante":
			if col.disabled and l > 1.7: mur(true)
			if t > 2.5: mur(true); aller("nova"); t = 0.3
		"lances":
			if not tape: tape = true; _pluie(h, 6)
			if t > 1.8: aller("suit")
		"nova": # un claquement, et le papier ondule au ras du sol
			if t < 0.85: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(1.8, 0.3, 1.8)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 1.6; Sons.jouer("clang", global_position, 1.0, 0.8); jeu.secouer(0.25)
			if t > 1.8: aller("suit")
func _avance(dt: float) -> void:
	global_position += v * dt; var q := (global_position - centre_salle) * Vector3(1, 0, 1); if q.length() > 12.6: q = q.normalized() * 12.6; global_position.x = centre_salle.x + q.x; global_position.z = centre_salle.z + q.z
func _poses(dt: float) -> void: # tout tourne autour de la vis, a 2,1 m
	var inc := 0.0; var o := 0.10 + 0.05 * sin(temps * 2.0); var y := 0.0; var vite := 9.0; var pas := clampf(v.length() * 0.4, 0.0, 1.0)
	match mode:
		"dort": o = 0.04
		"reveil": o = 0.55 * absf(sin(t * 5.0)); y = 0.2
		"suit": o = 0.14 + 0.16 * absf(sin(temps * 5.6)) * pas; y = 0.30 * absf(sin(temps * 5.6)) * pas; inc = 0.12 * pas
		"vise": o = 0.62; inc = -0.30
		"glisse": o = 0.45 * absf(sin(t * 18.0)); inc = 1.30; y = -0.5; vite = 22.0
		"plonge": inc = PI; o = 0.30; y = 0.25 + 5.0 * smoothstep(0.0, 0.7, t) if t < PLONGEE - 0.16 else 0.2; vite = 9.0 if t < PLONGEE - 0.16 else 40.0
		"plante": inc = PI; o = 0.30 + (0.10 * sin(temps * 26.0) if t > 1.4 else 0.0); y = 0.10; vite = 40.0
		"nu": inc = PI; o = 0.34 + 0.05 * sin(temps * 30.0); y = 0.10; vite = 20.0
		"nova": o = 0.75 if t < 0.8 else 0.0; y = 0.5 if t < 0.8 else 0.0; vite = 14.0
		"separe": y = 3.6 + 0.3 * sin(temps * 1.6)
		"paix": o = 0.16; inc = 0.20
	var k := 1 - exp(-vite * dt); levee = lerpf(levee, y, k); bascule = lerpf(bascule, inc, k); ecarte = lerpf(ecarte, o, 1 - exp(-20.0 * dt)); var b := Basis(Vector3.UP, lacet) * Basis(Vector3.RIGHT, bascule); if bouge > 0.0: b = b * Basis(Vector3.BACK, 0.06 * bouge * sin(temps * 40.0))
	modele.transform = Transform3D(b, Vector3.UP * (2.1 + levee) - b * Vector3(0, 2.1, 0)); P.lameG.basis = Basis(Vector3.BACK, ecarte); P.lameD.basis = Basis(Vector3.BACK, -ecarte)
func _fin() -> void:
	vivant = false; pv = 0.0; aller("paix"); v = Vector3.ZERO; onde_r = -1.0; anneau.visible = false; trace.visible = false; jeu.tirs.vider(); jeu.fil.extra = []; mur(true); Sons.jouer("niveau", global_position); Fx.onde(jeu, centre_salle, 12.0, Chose.COULEURS.lie, 1.6); Fx.gerbe(jeu, centre(), Color("#fff3dc"), 70, 8.0, 0.13, 1.6, -1.5); jeu.vaincu(self)
