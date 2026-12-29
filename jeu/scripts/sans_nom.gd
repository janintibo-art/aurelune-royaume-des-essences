class_name SansNom extends RoiGivre
# Le Sans-Nom. Un : il emprunte un mot, il faut lui poser le contraire. Deux : il n'a plus de corps, Haru lui apporte un mot pris dans un miroir. Trois : un garcon de seize ans. On ne le frappe pas, on lui rend son nom.
const CONTRAIRES := {"leger": "lourd", "lourd": "leger", "rebond": "collant", "collant": "rebond"}; const NOMS := ["SOREN", "SOREL", "MARCEL"]; const COULEUR := Color("#b9a8ff")
var porte := "lourd"; var nommer := 0; var garcon: Acteur; var tag: Label3D; var pages: Array[Dictionary] = []; var rejoint := 0; var salve := 0.0; var coup := Vector3.ZERO; var reste := 0.0; var phase_t := 0.0
func _ready() -> void:
	pv = 6600.0; pv0 = 6600.0; modele = Modele.creer("sans_nom"); add_child(modele)
	for n in ["corps", "tete", "brasG", "brasD", "coeur"]: P[n] = modele.find_child(n, true, false); P0[n] = P[n].transform
	var b := AnimatableBody3D.new(); b.sync_to_physics = false; b.collision_layer = 1; col = CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 0.9; s.height = 3.4; col.shape = s; col.position.y = 1.7; b.add_child(col); add_child(b)
	trace = _marque(BoxMesh.new()); (trace.mesh as BoxMesh).size = Vector3(1.9, 0.04, 11.0); var y := TorusMesh.new(); y.inner_radius = 0.90; y.outer_radius = 1.0; y.rings = 40; y.ring_segments = 5; anneau = _marque(y); anneau.material_override.albedo_color = Color(0.78, 0.70, 1.0, 0.8)
	tag = Label3D.new(); tag.font_size = 110; tag.pixel_size = 0.007; tag.outline_size = 26; tag.outline_modulate = Color("#1a1030"); tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; tag.no_depth_test = true; tag.position.y = 4.7; tag.visible = false; add_child(tag)
func _exit_tree() -> void: super(); _effacer_pages()
func reveil() -> void: aller("reveil"); Sons.jouer("monde", global_position); phase_t = 0.0; _emprunter("lourd")
func _emprunter(e: String) -> void: # le mot qu'il porte, ecrit au-dessus de lui
	porte = e; tag.visible = e != ""; if e == "": return
	tag.text = Chose.NOMS[e]; tag.modulate = Chose.COULEURS[e]; Modele.param(modele, "teinte", Color(Chose.COULEURS[e], 0.28)); Sons.jouer("mot", global_position)
func sceller(e: String) -> void:
	if not vivant or mode in ["dort", "reveil"] or e == "": return
	Sons.jouer("sceau", global_position); if ouvert > 0.0: return
	match phase:
		1:
			if CONTRAIRES.get(porte, "") == e: fendre()
			elif porte == e: _dire("Il porte déjà ce mot-là. Quel serait son contraire ?")
			elif CONTRAIRES.has(e): _emprunter(e); _dire("Il avale ton mot et le porte à la place ! Pose-lui le contraire.")
			elif e == "froid": _dire("FROID n'a pas de contraire ici : l'encre gèle et repart. Regarde le mot qu'il porte.")
			else: _dire("BRÛLANT n'a pas de contraire, il s'éteint sur lui. Regarde le mot qu'il porte.")
		2: _dire("Le mot lui passe au travers. Il faut que quelqu'un le lui apporte : prends-le sur toi, dans un miroir.")
		3: _dire("Il a déjà porté trop de mots. Il lui en manque un seul.")
func fendre() -> void:
	if ouvert > 0.0 or not vivant: return
	aller("nu"); ouvert = NU; bouge = 1.0; tag.visible = false; Modele.param(modele, "teinte", Color(0, 0, 0, 0)); Sons.jouer("masque", global_position); jeu.choc(0.06, 0.3); Fx.eclair(jeu, centre(), COULEUR, 2.0); Fx.onde(jeu, global_position, 4.0, COULEUR, 0.5); Fx.chiffre(jeu, global_position + Vector3.UP * 4.6, "Les deux mots s'annulent !" if phase == 1 else "Il a un corps !", Color("#ffe08a"), 1.1)
	if not Etat.fait("sn_dit"): Etat.faire("sn_dit"); jeu.hud.toast("Il vacille : frappe, avant qu'il en trouve un autre !")
func _refermer() -> void:
	ouvert = 0.0; Sons.jouer("ronce", global_position, 0.6, 1.2); aller("nova"); t = 0.55
	if phase == 1: var L: Array = CONTRAIRES.keys().filter(func(e: String) -> bool: return e != porte); _emprunter(L.pick_random())
func recevoir(f: float, _de: Vector3, gros: bool) -> void:
	if not vivant or mode in ["dort", "reveil"]: return
	if phase == 3:
		if jeu.nature != "": Sons.jouer("non", global_position); _dire("Nilwen : « Arrête ! Regarde-le. Ce n'est qu'un garçon. »"); jeu.nature = ""
		return
	var nu := ouvert > 0.0
	if phase == 2 and not nu:
		if jeu.heros.mot != "" and jeu.nature != "": jeu.heros.porter_mot(""); fendre()
		else: Fx.gerbe(jeu, centre(), Color("#8a80b0"), 10, 3.0, 0.1); Sons.jouer("effacer", global_position, 0.6); _dire("La lame passe au travers : il n'a plus de corps. Porte-lui un mot. Il y a des miroirs, le long des murs.")
		return
	var x := f * randf_range(0.9, 1.1) * (1.35 if nu else 0.05); pv -= x; Fx.chiffre(jeu, centre() + Vector3.UP * 1.2, str(maxi(1, roundi(x))), Color("#ffd0a0") if nu else Color("#b9c4d8"), 1.3 if gros and nu else 0.95); Sons.jouer("touche" if nu else "clang", global_position)
	if nu: bouge = 0.6; Fx.eclair(jeu, centre(), Color("#ffd0e4"), 1.0)
	else: _dire("Son mot le protège. Pose-lui le contraire : LÉGER contre LOURD, REBOND contre COLLANT.")
	if pv <= pv0 * (3 - phase) / 3.0: _tourner()
func _tourner() -> void: # il tourne la page
	phase += 1; pv = pv0 * (4 - phase) / 3.0; dit = 0.0; suite = 0; phase_t = 0.0; ouvert = 0.0; onde_r = -1.0; porte = ""; tag.visible = false; jeu.tirs.vider(); jeu.heros.porter_mot("")
	for e in jeu.vivants(): if e is Ennemi: e.partir()
	for q in pics: if is_instance_valid(q.n): q.n.queue_free(); if is_instance_valid(q.c): q.c.queue_free()
	pics.clear(); Sons.jouer("monde", global_position); jeu.secouer(0.3); Fx.onde(jeu, centre_salle + Vector3.UP * 0.3, 15.0, Color("#8a80b0") if phase == 2 else Color("#ffe0a0"), 1.0); aller("suit"); global_position = centre_salle + Vector3(0, 0, -6.0)
	if phase == 2:
		jeu.hud.banniere("IL TOURNE LA PAGE"); _dire("La salle a perdu ses couleurs, et lui son corps. Cherche un miroir.")
		Modele.param(modele, "teinte", Color(0.55, 0.50, 0.75, 0.55)); return
	jeu.hud.banniere("IL SE SOUVIENT"); modele.visible = false; mur(false); garcon = Acteur.new("sorel"); add_child(garcon); garcon.jouer("garde"); salve = 1.6; _dire("Le livre s'est ouvert sur un jour d'autrefois. Ne le frappe pas : rejoins-le !")
func centre() -> Vector3: return global_position + Vector3.UP * (1.9 if phase < 3 else 0.9)
func _physics_process(dt: float) -> void:
	temps += dt; dit -= dt; bouge = move_toward(bouge, 0.0, dt * 2.5); _poses(dt); _pics(dt); _onde(dt); if not vivant or mode == "dort": return
	t += dt; phase_t += dt; var h: Vector3 = jeu.heros.global_position; var d := (h - global_position) * Vector3(1, 0, 1); var l := d.length(); var libre: bool = not jeu.heros.bloque and jeu.heros.mode != "ko"
	if phase == 3: _souvenir(dt, h, d, l, libre); return
	if ouvert > 0.0:
		ouvert -= dt
		if ouvert <= 0.0: _refermer()
		return
	var but_h := 1.5 if porte == "leger" and mode in ["suit", "tirs"] else 0.0; haut = move_toward(haut, but_h, dt * 3.0); global_position.y = centre_salle.y + haut
	if mode != "glisse" and l > 0.3: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-5 * dt))
	match mode:
		"reveil": if t > 2.2: aller("suit")
		"suit":
			var loin := 4.0 if phase == 1 else 5.0; v = v.lerp(d.normalized() * (2.9 if porte != "lourd" else 2.0) * signf(l - loin) * float(absf(l - loin) > 0.5), 1 - exp(-4 * dt)); _avance(dt)
			if t > (1.5 if phase == 1 else 1.25) and libre:
				suite += 1; reste = 2.0 if porte == "rebond" else 1.0; var bg: int = jeu.vivants().filter(func(e: Node3D) -> bool: return e is Ennemi).size()
				if suite % 7 == 6 and bg == 0: aller("appel")
				elif phase == 2: aller(["vise", "tirs", "nova", "vise", "lances"][suite % 5])
				else: aller({"lourd": "nova" if suite % 2 == 0 else "lances", "leger": "tirs", "rebond": "vise", "collant": "lances" if suite % 3 != 0 else "vise"}[porte])
		"vise": # une ligne, puis sa plume traverse tout droit
			var k := t / 0.9; if k < 0.6: lacet = lerp_angle(lacet, atan2(d.x, d.z), 1 - exp(-9 * dt))
			trace.visible = true; trace.global_transform = Transform3D(Basis(Vector3.UP, lacet), global_position * Vector3(1, 0, 1) + devant() * 5.6 + Vector3.UP * (centre_salle.y + 0.07)); trace.material_override.albedo_color.a = 0.15 + 0.45 * k
			if k >= 1.0: aller("glisse"); v = devant() * 17.0; Sons.jouer("souffle", global_position)
		"glisse":
			_avance(dt); if fmod(t, 0.08) < dt: Fx.gerbe(jeu, global_position + Vector3.UP * 0.3, Color("#5a3aa8"), 5, 3.0, 0.12)
			if not tape and l < 1.75 and absf(h.y - global_position.y) < 2.6: tape = true; jeu.heros.recevoir(21.0, global_position, true)
			if t > 0.62: v = Vector3.ZERO; reste -= 1.0; aller("vise" if reste > 0.0 else "suit")
		"lances": # des plumes tombent
			if not tape:
				tape = true; Sons.jouer("magie", global_position, 0.8); for i in 6: var p := h + (Vector3.ZERO if i == 0 else Vector3(cos(i * 2.1 + temps), 0, sin(i * 2.1 + temps)) * randf_range(1.8, 4.8)); p.y = centre_salle.y; if Vector2(p.x - centre_salle.x, p.z - centre_salle.z).length() < 13.2: _pic(p, 0.95 + 0.14 * i)
			if t > 1.8: aller("suit")
		"tirs":
			if t > 0.5 + 0.4 * suite_tirs: suite_tirs += 1; var p := centre() + d.normalized() * 1.3; for k: float in [-0.22, 0.0, 0.22]: jeu.tirs.tirer(p, (h + Vector3.UP * 0.6 - p).normalized().rotated(Vector3.UP, k) * 10.0, 13.0, self, true)
			if suite_tirs >= 4: suite_tirs = 0; aller("suit")
		"nova":
			if t < 0.75: anneau.visible = true; anneau.global_transform = Transform3D(Basis.from_scale(Vector3(1.6, 0.3, 1.6)), global_position + Vector3.UP * 0.1)
			elif not tape: tape = true; onde_r = 1.2; Sons.jouer("golem_poing", global_position); jeu.secouer(0.25)
			if t > 1.7: aller("suit")
		"appel":
			if not tape and t > 0.7: tape = true; Sons.jouer("encre", global_position); for k: float in [-1.0, 1.0]: jeu.naitre("rature" if k < 0 else "astre", centre_salle + Vector3(k * 7.0, 0, 5.0)); jeu.ennemis[-1].niv = 16
			if t > 1.6: aller("suit")
func _pic(p: Vector3, d: float) -> void: super(p, d); Modele.param(pics[-1].n, "teinte", Color(0.22, 0.12, 0.42, 0.92))
# ------------------------------------------------------------------ troisieme temps : le garcon
func _souvenir(dt: float, h: Vector3, d: Vector3, l: float, libre: bool) -> void:
	global_position.y = centre_salle.y; if l > 0.3: garcon.rotation.y = lerp_angle(garcon.rotation.y, atan2(d.x, d.z), 1 - exp(-6 * dt))
	if not jeu.hud.lignes.is_empty(): return
	salve -= dt
	if salve <= 0.0 and libre: # des pages arrachees volent vers Haru
		salve = [2.0, 1.7, 1.45, 2.6][mini(rejoint, 3)]; var n: int = [7, 9, 11, 7][mini(rejoint, 3)]; var a0 := atan2(d.x, d.z); Sons.jouer("croissant", global_position, 0.5)
		var trou := int(phase_t * 3.0) % n
		for i in n:
			if i == trou: continue # il y a toujours un passage
			var a := a0 + (i - (n - 1) / 2.0) * 0.30; jeu.tirs.tirer(global_position + Vector3(sin(a), 0.8, cos(a)) * 1.2, Vector3(sin(a), 0, cos(a)) * 6.4, 12.0, null, true)
	if nommer > 0: _choisir(dt, h, libre); return
	if l > 1.75 or not libre: return
	rejoint += 1; pv = pv0 / 3.0 * (1.0 - rejoint / 4.0); jeu.tirs.vider(); Sons.jouer("apprendre", global_position, 0.7); Fx.onde(jeu, global_position, 3.0, Color("#ffe0a0"), 0.6); var L: Array = [[["sorel", "Laisse-moi ! Tu vas partir aussi. Ils partent tous."]], [["sorel", "Il avait dit : « je reviens demain ». J'ai mis un marque-page à demain."], ["haru", "Il a cherché la page. Toute sa vie. Il n'a pas su la retrouver."]], [["sorel", "...Toute sa vie ?"], ["haru", "Il répare des livres. Il en a réparé des milliers. Je crois qu'il cherchait celui-là."]]][rejoint - 1]
	var plus := rejoint; jeu.hud.dire(L, func() -> void: if vivant and rejoint == plus: _fuir(plus))
func _fuir(n: int) -> void:
	Fx.gerbe(jeu, global_position + Vector3.UP, Color("#fff3dc"), 26, 5.0, 0.13); Sons.jouer("pouf", global_position); salve = 1.4
	if n < 3: var h: Vector3 = jeu.heros.global_position - centre_salle; var a := atan2(-h.x, -h.z) + randf_range(-0.5, 0.5); global_position = centre_salle + Vector3(sin(a), 0, cos(a)) * 9.5; return
	global_position = centre_salle + Vector3(0, 0, -9.0); nommer = 1; _pages(); jeu.hud.banniere("RENDS-LUI SON NOM"); jeu.hud.toast("Trois pages, trois noms. Marche dans la bonne lumière." + (" Il disait : comme « soleil », et comme « ciel »." if Etat.fait("f_garcon") else " Sur la vitrine de l'atelier, il y a...")) 
func _pages() -> void:
	_effacer_pages(); var L := NOMS.duplicate(); L.shuffle()
	for i in 3:
		var p := centre_salle + Vector3((i - 1) * 6.0, 0, 1.5 + 1.5 * float(i == 1)); var n := Modele.creer("page_noire"); jeu.add_child(n); n.global_position = p; n.scale = Vector3.ONE * 0.8; var c := Fx.cercle(jeu, p + Vector3.UP * 0.07, 1.6, Color("#ffe08a")); var e := Label3D.new(); e.text = L[i]; e.font_size = 120; e.pixel_size = 0.007; e.modulate = Color("#fff3dc"); e.outline_size = 26; e.outline_modulate = Color("#2a1a4a"); e.billboard = BaseMaterial3D.BILLBOARD_ENABLED; e.position.y = 3.6; n.add_child(e); pages.append({"n": n, "c": c, "nom": L[i], "p": p, "t": 0.0})
func _effacer_pages() -> void:
	for q in pages:
		if is_instance_valid(q.n): q.n.queue_free()
		if is_instance_valid(q.c): q.c.queue_free()
	pages.clear()
func _choisir(dt: float, h: Vector3, libre: bool) -> void:
	for q: Dictionary in pages.duplicate():
		var dans: bool = libre and Vector2(h.x - q.p.x, h.z - q.p.z).length() < 1.6; q.t = maxf(0.0, q.t + (dt if dans else -dt)); q.c.set_instance_shader_parameter("plein", clampf(q.t / 1.1, 0, 1))
		if q.t < 1.1: continue
		if q.nom == "SOREL": _effacer_pages(); _fin(); return
		q.t = 0.0; jeu.heros.recevoir(8.0, q.p, true); Sons.jouer("non", q.p); _dire("« %s ? Non... Ça y ressemble. Mais ce n'est pas moi. »" % (q.nom as String).capitalize()); _pages(); return
func _poses(dt: float) -> void:
	if phase == 3: if garcon and vivant: garcon.jouer("garde" if nommer == 0 else "repos"); return
	var k := 1 - exp(-(20.0 if mode == "glisse" else 8.0) * dt); modele.rotation.y = lacet; modele.position.y = 0.10 * sin(temps * 1.9) if vivant else 0.0; var nu := ouvert > 0.0
	var E := {"tete": Vector3(0.06 * sin(temps * 1.3), 0, 0.10 * sin(temps * 0.8)), "brasG": Vector3(-0.2 + 0.1 * sin(temps * 1.6), 0, 0.12), "brasD": Vector3(-0.15, 0, -0.10), "corps": Vector3(clampf(v.length() * 0.02, 0, 0.25), 0, 0)}
	match mode:
		"dort": E.tete.x = 0.55; E.brasG.x = -0.5
		"reveil": E.brasG = Vector3(-2.4, 0, 0.5); E.tete.x = -0.25
		"vise": E.brasD.x = 0.9; E.corps.x = -0.2
		"glisse": E.brasD.x = -1.5; E.corps.x = 0.5
		"lances", "appel": E.brasG.x = -2.7; E.brasD.x = -2.4; E.tete.x = -0.3
		"tirs": E.brasD.x = -1.5 - 0.5 * sin(temps * 15.0)
		"nova": E.brasD.x = -2.4 if t < 0.75 else 0.6; E.corps.x = -0.15 if t < 0.75 else 0.35
		"nu": E.corps.x = 0.35 + 0.05 * sin(temps * 9.0); E.tete = Vector3(0.45, 0, 0.25 * sin(temps * 5.0)); E.brasD.x = 0.5; E.brasG.x = -0.8
	for n: String in E: P[n].basis = Basis(P[n].basis.get_rotation_quaternion().slerp(Quaternion.from_euler(E[n]), k))
	P.coeur.scale = Vector3.ONE * ((1.3 + 0.18 * sin(temps * 8.0)) if nu else 0.8 + 0.05 * sin(temps * 2.0)); modele.scale = Vector3.ONE * (1.0 + 0.05 * bouge * sin(temps * 40.0))
func _fin() -> void: # il ne meurt pas : il se rappelle
	aller("mort"); vivant = false; pv = 0.0; jeu.tirs.vider(); mur(false); garcon.jouer("joie"); garcon.mine(2); Sons.jouer("niveau", global_position); Fx.onde(jeu, global_position, 8.0, Color("#ffe08a"), 1.2); Fx.gerbe(jeu, global_position + Vector3.UP, Color("#fff0b8"), 60, 7.0, 0.11, 1.4, -1.0); Fx.chiffre(jeu, global_position + Vector3.UP * 2.6, "SOREL", Color("#ffe08a"), 1.8); jeu.vaincu(self)
