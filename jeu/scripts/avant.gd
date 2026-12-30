class_name Avant extends Node
# Le monde parallele : l'Avant, tel qu'etait le royaume quand la lune etait entiere. On y passe pres d'une page de pierre, a la meme place.
# Ce qu'on y fait se voit encore en Aurelune, des annees plus tard.
const PAGES := {"p_four": {"c": Vector3(-750, 0, 0), "r": 12.0, "page": Vector3(-743.6, 0, 6.6), "a": -2.4, "nom": "GRANDE SALLE DU FOURNEAU"}, "p_val": {"c": Vector3(1, 0, 61), "r": 14.6, "page": Vector3(-6.2, 0, 66.2), "a": 2.4, "nom": "SEUIL"},
	"p_sylve": {"c": Vector3(-87.6, 1.5, -21.5), "r": 13.4, "page": Vector3(-95.4, 1.5, -16.6), "a": 2.0, "nom": "SOUS-BOIS DE SYLVE"}, "p_lac": {"c": Vector3(-622, 0, -6), "r": 12.0, "page": Vector3(-626.6, 0, -13.4), "a": 0.6, "nom": "LAC DE CRISTAL"},
	"p_lun": {"c": Vector3(-1102, 0, 1), "r": 10.2, "page": Vector3(-1109.0, 0, 5.6), "a": 1.9, "nom": "BIBLIOTHÈQUE"}, "n_lun": {"w": 2, "c": Vector3(-1113, 0, -12.8), "r": 16.5, "page": Vector3(-1106.4, 4.3, -14.0), "a": 0.5, "nom": "BIBLIOTHÈQUE"},
	"n_res": {"w": 2, "c": Vector3(-910, 0, -32), "r": 24.0, "page": Vector3(-914.6, 0, -16.4), "a": 0.5, "nom": "TROU D'ENCRE"}, "n_aube": {"w": 2, "c": Vector3(1, 0, 6), "r": 10.0, "page": Vector3(8.0, 0, 2.0), "a": -0.9, "nom": "AUBECLAIRE"},
	"n_sylv": {"w": 2, "c": Vector3(-134, 0, -1), "r": 10.0, "page": Vector3(-130.5, 0, -8.0), "a": 0.2, "nom": "SYLVERINE"}, "n_bras": {"w": 2, "c": Vector3(-570, 0, -14), "r": 11.0, "page": Vector3(-575.0, 0, -20.5), "a": 0.5, "nom": "BRASEVAL"}}
static func vers(id: String) -> int: return PAGES[id].get("w", 1) if id != "" else 1
static func ouverte(id: String) -> bool: return Etat.fait("mondes") if vers(id) == 1 else (Etat.fait("r_fin") if id != "n_res" else Etat.fait("encre") and not Etat.fait("r_trou"))
const TERRE := Vector3(4.8, 0, 65.4); const POUSSE := Vector3(-87.6, 1.5, -21.1); const CAISSE := Vector2(-620.0, -1.9); const MARCHES := [[-1.66, -0.54, 1.2], [-0.95, 1.47, 2.4], [1.17, 1.30, 3.5]]
var jeu; var m: Monde; var monde := 0; var ici := ""; var retour := Vector3.ZERO; var L: Array[Dictionary] = []; var R := {}; var C := {}; var caches: Array[Dictionary] = []; var paill := 0.0
# ------------------------------------------------------------------ ce qui change
func _chose_de(n: Node3D, w: int, formes := [], si := Callable(), g := 1.0) -> Node3D: # w : 0 en Aurelune, 1 dans l'Avant ; g : place prise au sol
	L.append({"n": n, "w": w, "f": formes, "si": si, "g": g}); return n
func _rond(p: Vector3, r: float, h: float) -> CollisionShape3D: var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = h; c.shape = s; c.position = p + Vector3.UP * h / 2; m.murs[Regions.de(p.x)].add_child(c); return c
func _qui(nom: String, cle: String, p: Vector3, a: float) -> Acteur: var x := Acteur.new(nom); x.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(x); jeu.pnj[cle] = x; x.position = Vector3(p.x, m.sol(p.x, p.z), p.z); x.rotation.y = a; return x
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter; var plante := func() -> bool: return Etat.fait("a_graine")
	for id: String in PAGES:
		var q: Dictionary = PAGES[id]; var n := m.poser("page_pierre" if vers(id) == 1 else "page_noire", q.page.x, q.page.z, q.a); n.scale = Vector3.ONE * 0.86; R[id] = n
		if vers(id) == 2: R["mur_" + id] = _rond(n.position, 0.85, 2.0); continue
		m._cyl(n.position, 0.85, 2.0)
		inter.append({"p": n.position, "r": 2.2, "txt": "Regarder la page de pierre", "si": func() -> bool: return not Etat.fait("mondes"), "f": func() -> void: jeu.hud.dire([["haru", "Une page de pierre, dressée là. Elle est toute blanche."], ["nilwen", "Personne ne sait qui les a posées. Elles étaient là avant nous."]])})
	# --- la grande salle du Fourneau, chaude et vivante
	var a := _qui("ambrine", "ambrine", Vector3(-743.6, 0, -5.4), atan2(-6.4, 9.4)); _chose_de(a, 1)
	inter.append({"qui": "ambrine", "m": 1, "r": 3.0, "txt": "Parler à la jeune forgeronne", "si": func() -> bool: return true, "f": _ambrine})
	for q: Array in [[-758.6, 5.6], [-739.6, -2.4], [-758.0, -5.4]]: _chose_de(m.poser("brasero", q[0], q[1]), 1, [_rond(Vector3(q[0], 0, q[1]), 0.55, 1.1)])
	_chose_de(m.poser("enclume", -745.6, -7.6, 0.5), 1, [_rond(Vector3(-745.6, 0, -7.6), 0.6, 0.9)]); for q: Array in [[-754.4, -10.6, 0.3], [-745.6, -10.9, -0.3]]: _chose_de(m.poser("banniere", q[0], q[1], q[2]), 1, [_rond(Vector3(q[0], 0, q[1]), 0.12, 3.6)], Callable(), 0.4)
	if Etat.finesse == 2: _chose_de(jeu.mines._lampe(Vector3(-750, 4.4, -2), 22.0, 2.0, "fourneau"), 1)
	# --- le Seuil : les ruines sont entieres, et une graine attend
	for n: Node3D in m.casses: if n.position.distance_to(PAGES.p_val.c) < PAGES.p_val.r + 3.0: _chose_de(n, 0); _chose_de(m.poser("pilier", n.position.x, n.position.z, n.rotation.y), 1)
	m.poser("terre", TERRE.x, TERRE.z, 0.4); _chose_de(m.poser("jeune_pousse", TERRE.x, TERRE.z, 0.0, 1.5, 0.12), 1, [], plante)
	var F := [_rond(Vector3(TERRE.x, m.sol(TERRE.x, TERRE.z) - 0.2, TERRE.z), 0.85, 7.0)]; for q: Array in MARCHES: F.append(_rond(Vector3(TERRE.x + q[0], m.sol(TERRE.x, TERRE.z) + q[2] - 0.26, TERRE.z + q[1]), 1.05, 0.26))
	_chose_de(m.poser("arbre_marches", TERRE.x, TERRE.z), 0, F, plante, 2.8)
	_chose_de(_qui("elowen", "elowen_avant", Vector3(1.8, 0, 62.4), 0.7), 1)
	inter.append({"qui": "elowen_avant", "m": 1, "r": 2.3, "txt": "Parler à la jardinière", "si": func() -> bool: return true, "f": _elowen})
	inter.append({"p": TERRE, "m": 1, "r": 2.2, "txt": "Planter la graine", "si": func() -> bool: return Etat.fait("a_elowen") and not Etat.fait("a_graine"), "f": _planter})
	inter.append({"p": TERRE, "r": 2.2, "txt": "Regarder la terre meuble", "si": func() -> bool: return not Etat.fait("a_graine"), "f": func() -> void: jeu.hud.dire([["haru", "Un carré de terre, bien retourné. Rien n'y a jamais poussé."], ["nilwen", "Quelqu'un attendait une graine, on dirait. Il y a très longtemps."]])})
	# --- le sous-bois : l'arbre d'or n'est encore qu'une pousse
	_chose_de(m.poser("geant3", POUSSE.x, POUSSE.z, 0.6, 2.1, -0.2), 0, [_rond(Vector3(POUSSE.x, m.sol(POUSSE.x, POUSSE.z), POUSSE.z), 2.35, 12.0)], Callable(), 2.9)
	_chose_de(m.poser("jeune_pousse", POUSSE.x, POUSSE.z, 0.0, 1.0), 1); _chose_de(m.poser("tuteur", POUSSE.x, POUSSE.z, -0.7), 1, [_rond(Vector3(POUSSE.x, 1.5, POUSSE.z), 0.9, 0.6)], Callable(), 1.2)
	inter.append({"p": POUSSE + Vector3(-1.4, 0, 0.9), "m": 1, "r": 2.2, "txt": "Lire la pancarte", "si": func() -> bool: return true, "f": _pancarte})
	inter.append({"p": POUSSE + Vector3(-1.6, 0, 1.2), "r": 2.9, "txt": "Regarder le grand arbre d'or", "si": func() -> bool: return true, "f": func() -> void: jeu.hud.dire([["haru", "Il bouche tout le passage. Il y a un creux, derrière, on dirait."], ["nilwen", "Tu ne vas pas couper cet arbre-là. Celui-là, jamais."]] if not Etat.fait("a_nilwen") else [["nilwen", "Bonjour, toi. Tu as grossi."]])})
	# --- le lac : de l'eau tiede, et une caisse que le vent pousse
	_chose_de(jeu.mines.R.lac, 0); var e := MeshInstance3D.new(); var y := CylinderMesh.new(); y.top_radius = 13.4; y.bottom_radius = 13.4; y.height = 0.02; y.radial_segments = 48; y.cap_bottom = false; e.mesh = y; e.position = Vector3(-620, 0.16, -14.5); e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ma := StandardMaterial3D.new(); ma.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ma.albedo_color = Color(0.25, 0.78, 0.86, 0.62); ma.roughness = 0.08; ma.metallic_specular = 0.7; ma.emission_enabled = true; ma.emission = Color("#1c8a9a"); ma.emission_energy_multiplier = 0.35; e.material_override = ma; jeu.add_child(e); _chose_de(e, 1)
	C.caisse = jeu._chose("vieille", "vieille", Vector3(-626.0, m.sol(-626.0, -9.4) + 0.67, -9.4)); C.caisse.bornes = Rect2(-626.0, -9.4, 6.0, 7.5)
	inter.append({"p": Vector3(-627.6, 0, -11.0), "m": 1, "r": 2.0, "txt": "Lire l'étiquette de la caisse", "si": func() -> bool: return not Etat.fait("a_caisse"), "f": func() -> void: jeu.hud.dire([["haru", "« Propriété de Torvald, 7 ans. PAS TOUCHER. »"], ["nilwen", "Il avait déjà le même caractère."]])})
	# --- Mamie Ambrine, une fois liberee
	inter.append({"qui": "mamie", "r": 2.3, "txt": "Parler à Mamie Ambrine", "si": func() -> bool: return Etat.fait("mamie_libre"), "f": _mamie})
	var o: MeshInstance3D = jeu.rideau.duplicate(); var mo: ShaderMaterial = jeu.rideau.material_override.duplicate(); mo.set_shader_parameter("couleur", Color(1.0, 0.80, 0.42, 1.0)); mo.set_shader_parameter("vif", Color(1.0, 0.96, 0.74, 1.0)); o.material_override = mo; o.visible = false; jeu.add_child(o); o.set_instance_shader_parameter("force", 0.55); R.rideau = o
# ------------------------------------------------------------------ passer d'un monde a l'autre
func page_ici(p: Vector3) -> String:
	for id: String in PAGES: if ouverte(id) and Vector2(p.x - PAGES[id].c.x, p.z - PAGES[id].c.z).length() < PAGES[id].r - 0.4: return id
	return ""
func cercle() -> Array: return [PAGES[ici].c, PAGES[ici].r] if monde != 0 else []
func gene(w: int, p: Vector3) -> bool: # dans l'autre monde, quelque chose occupe-t-il deja cette place ?
	for q in L:
		if q.w != w or q.f.is_empty() or (q.si.is_valid() and not q.si.call()): continue
		var n: Vector3 = q.n.global_position; if Vector2(n.x - p.x, n.z - p.z).length() < q.g + 0.35 and p.y < n.y + 8.0: return true
	return w == 0 and page_ici(p) == "p_four" and not Etat.fait("mamie_libre") and Vector2(p.x - Fourneau.MAMIE.x, p.z - Fourneau.MAMIE.z).length() < 1.7
func changer() -> void:
	var h: Heros = jeu.heros; if not Etat.fait("mondes") or jeu.voyage or jeu.noye or h.bloque or h.mode == "ko" or not jeu.hud.lignes.is_empty(): return
	var p := h.global_position; var id := page_ici(p)
	if jeu.en_combat(): _non("Pas en plein combat : la page tremble trop."); return
	if monde == 0 and id == "": _non("Ici, la page reste muette. Approche-toi d'une page de pierre."); return
	if not h.is_on_floor(): return
	var w := vers(id) if monde == 0 else 0
	if gene(w, p): _non("Quelque chose occupe déjà cette place, dans l'autre monde. Fais un pas de côté."); return
	jeu.voyage = true; h.bloque = true; h.velocity = Vector3.ZERO; h.e.dir = Vector2.ZERO; h.corps.jouer("joie" if monde == 0 else "repos"); Sons.jouer("monde", p); Fx.onde(jeu, p + Vector3.UP * 0.2, 5.0, Color("#ffe08a"), 0.7); Fx.gerbe(jeu, p + Vector3.UP, Color("#fff0b8"), 50, 5.0, 0.10, 0.9, 1.0)
	jeu.hud.voile_c = Color(1.0, 0.93, 0.74) if w != 2 and monde != 2 else Color(0.16, 0.12, 0.26); jeu.hud.fondu(1.0); await get_tree().create_timer(0.55, false).timeout
	if not jeu.joue: jeu.hud.fondu(0.0); jeu.voyage = false; return
	mettre(w, id if monde == 0 else ici); await get_tree().create_timer(0.15, false).timeout; jeu.hud.fondu(0.0); h.bloque = false; jeu.voyage = false; Sons.musique(jeu._air()); jeu.hud.banniere(["AURELUNE", "L'AVANT", "L'ENCRE"][monde])
	if monde == 0: jeu.garder()
	await get_tree().create_timer(0.6, false).timeout; jeu.hud.voile_c = Hud.NUIT
func basculer(w: int, id: String) -> void: # malgre lui : la page l'avale, ou le rend
	var h: Heros = jeu.heros; jeu.voyage = true; h.bloque = true; h.velocity = Vector3.ZERO; h.e.dir = Vector2.ZERO; Sons.jouer("monde", h.global_position); Fx.onde(jeu, h.global_position + Vector3.UP * 0.2, 5.0, Color("#b48cff"), 0.7); jeu.hud.voile_c = Color(0.16, 0.12, 0.26); jeu.hud.fondu(1.0); await get_tree().create_timer(0.7, false).timeout
	if not jeu.joue: jeu.hud.fondu(0.0); jeu.voyage = false; return
	mettre(w, id); jeu.nilwen.rejoindre(h.global_position + Vector3(1.2, 0, 1.0), false); await get_tree().create_timer(0.2, false).timeout; jeu.hud.fondu(0.0); h.bloque = false; jeu.voyage = false; Sons.musique(jeu._air()); if w == 0: jeu.garder()
	await get_tree().create_timer(0.6, false).timeout; jeu.hud.voile_c = Hud.NUIT
func _non(s: String) -> void: Sons.jouer("non", jeu.heros.global_position); jeu.hud.toast(s)
func mettre(w: int, id: String) -> void:
	for c: Chose in jeu.posees.duplicate(): if is_instance_valid(c): c.sceller("")
	jeu.posees.clear(); jeu.camps.vider(); jeu.tirs.vider(); if w != 0: retour = jeu.heros.sur if jeu.heros.sur.distance_to(jeu.heros.global_position) < 3.0 else jeu.heros.global_position
	monde = w; ici = id if w != 0 else ""; jeu._lune(); jeu.ambiance.profil(profil(jeu.heros.global_position.x), true); montrer()
func profil(x: float) -> String:
	if monde == 0 and x < -985.0 and jeu.combat.get("id", "") == "sorel" and jeu.lune.felure.chef.phase > 1: return "encre_dedans" if jeu.lune.felure.chef.phase == 2 else "avant_mines"
	if monde == 0 and x > 460.0 and x < 650.0: return jeu.cote.meteo()
	return Regions.de(x) if monde == 0 else ("encre" if x > -300.0 else "encre_dedans") if monde == 2 else ("avant" if x > -300.0 else "avant_mines")
func montrer() -> void: # chaque chose a sa place, selon le monde
	for q in L: var v: bool = q.w == monde and (not q.si.is_valid() or q.si.call()); if is_instance_valid(q.n): q.n.visible = v; for f: CollisionShape3D in q.f: f.set_deferred("disabled", not v)
	for q in caches: _montrer_cache(q)
	caches.clear(); if monde != 0: _cacher()
	for id: String in PAGES:
		R[id].find_child("page", true, false).visible = ouverte(id)
		if vers(id) == 2: R[id].visible = ouverte(id); R["mur_" + id].set_deferred("disabled", not ouverte(id))
	var c: Chose = C.caisse; Modele.param(c.corps, "teinte", Color(0.62, 0.86, 1.0, 0.5) if monde == 0 else Color(0, 0, 0, 0)); R.rideau.visible = monde != 0; (R.rideau.material_override as ShaderMaterial).set_shader_parameter("couleur", Color(1.0, 0.80, 0.42, 1.0) if monde != 2 else Color(0.36, 0.28, 0.58, 1.0)); (R.rideau.material_override as ShaderMaterial).set_shader_parameter("vif", Color(1.0, 0.96, 0.74, 1.0) if monde != 2 else Color(0.80, 0.74, 1.0, 1.0)); if monde != 0: var q: Dictionary = PAGES[ici]; R.rideau.position = Vector3(q.c.x, m.sol(q.c.x, q.c.z) + 1.2, q.c.z); R.rideau.scale = Vector3(q.r, 3.4, q.r)
	placer(); jeu.encre.montrer(); if jeu.lune and is_instance_valid(jeu.lune.felure): jeu.lune.felure.placer()
func placer() -> void: # Mamie Ambrine : dans sa glace, ou pres du feu de Braseval
	var l := Etat.fait("mamie_libre"); var a: Acteur = jeu.pnj.mamie; a.visible = l or monde == 0; jeu.fourneau.R.prison.visible = not l and monde == 0; jeu.fourneau.R.mur_mamie.set_deferred("disabled", l or monde != 0)
	var p := Vector3(-569.0, 0, -19.4) if l else Fourneau.MAMIE; a.position = Vector3(p.x, m.sol(p.x, p.z), p.z); if l and not jeu.hud.lignes.size() > 0: a.rotation.y = atan2(Mines.FOYER.x - p.x, Mines.FOYER.z - p.z)
func _cacher() -> void: # les choses d'aujourd'hui n'existent pas encore
	for c: Chose in jeu.choses: if c.genre != "vieille" and c.genre != "fantome" and c.visible and _dedans(c.position): caches.append({"c": c, "actif": c.actif}); c.visible = false; c.actif = false; c.boite.set_deferred("disabled", true)
	for id: String in Butin.COFFRES: var n: Node3D = jeu.batis[id]; if _dedans(n.position): caches.append({"n": n}); n.visible = false; n.get_meta("mur").set_deferred("disabled", true)
func _montrer_cache(q: Dictionary) -> void:
	if q.has("c"): q.c.visible = true; q.c.actif = q.actif; q.c.boite.set_deferred("disabled", false)
	else: q.n.visible = true; q.n.get_meta("mur").set_deferred("disabled", false)
func _dedans(p: Vector3) -> bool: return Vector2(p.x - PAGES[ici].c.x, p.z - PAGES[ici].c.z).length() < PAGES[ici].r + 1.0
func remettre() -> void: # nouvelle partie ou partie chargee : toujours en Aurelune
	for q in caches: if q.has("n"): _montrer_cache(q)
	caches.clear(); monde = 0; ici = ""; jeu._lune(); jeu.hud.voile_c = Hud.NUIT; if Etat.fait("a_caisse"): C.caisse.position = Vector3(CAISSE.x, m.sol(CAISSE.x, CAISSE.y) + 0.67, CAISSE.y)
	for k in ["ambrine", "elowen_avant", "mamie"]: jeu.pnj[k].jouer("repos")
	montrer()
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position
	if Etat.fait("mondes"): for id: String in PAGES: if ouverte(id) and R[id].position.distance_to(p) < 40.0: var f: Node3D = R[id].find_child("page", true, false); f.rotation.y = 0.35 * sin(jeu.t * 0.9); f.position.y = 1.25 + 0.05 * sin(jeu.t * 1.7) if f.position.y > 0.5 else 0.05 * sin(jeu.t * 1.7)
	var d: Acteur = jeu.pnj.dagna; if d.position.x < -300.0 and p.x > -300.0: d.position = Vector3(-11.5, 0, -1.5); d.rotation.y = 1.2 # elle rentre a sa forge
	if monde == 0: return
	paill -= dt; if paill <= 0.0: paill = 0.22 if Etat.finesse == 2 else 0.45; var a := randf() * TAU; Fx.gerbe(jeu, p + Vector3(cos(a) * randf_range(2, 7), randf_range(0.4, 2.6), sin(a) * randf_range(2, 7)), Color("#ffe9a8") if monde == 1 else Color("#8a80b0"), 3, 0.5, 0.06, 2.2, 0.35 if monde == 1 else -0.2)
	if ici == "p_lac" and not Etat.fait("a_caisse") and Vector2(C.caisse.position.x - CAISSE.x, C.caisse.position.z - CAISSE.y).length() < 0.25:
		Etat.faire("a_caisse"); C.caisse.sceller(""); jeu.posees.erase(C.caisse); C.caisse.position = Vector3(CAISSE.x, C.caisse.position.y, CAISSE.y); Sons.jouer("resolu", p); jeu.hud.dire([["haru", "Parfait. Elle ne bougera plus d'ici... pendant une cinquantaine d'années."], ["nilwen", "C'est la chose la plus étrange que tu aies dite. Et tu en as dit."]])
# ------------------------------------------------------------------ histoire
func _regarder() -> void: # devant la glace d'Ambrine, une fois le Fourneau rallume : la page s'ouvre
	var s: Sylve = jeu.sylve
	if Etat.fait("mondes"): jeu.hud.dire([["haru", "Dans l'Avant, elle n'est pas gelée. Elle doit être là, à cette même place."]] if not Etat.fait("a_ambrine") else [["haru", "Elle a une lueur, dans la poche de son tablier. Je ne l'avais jamais vue."]]); return
	s._dire("a_page", [["haru", "Le Fourneau ronfle, et cette glace ne fond pas. Même BRÛLANT glisse dessus."], ["haru", "Attends. Je vois mieux le mot, maintenant... Ce n'est pas GELÉ. C'est ARRÊTÉ."], ["nilwen", "Ce n'est pas de la glace. C'est du temps."], ["haru", "La page du Roi-Givre. Elle chauffe. L'encre s'écarte, comme... une porte ?"], ["???", "Ne tourne pas cette page. C'était mieux, avant. C'est tout ce qu'il me reste."], ["haru", "Avant..."]], func() -> void:
		Etat.faire("mondes"); montrer(); Sons.jouer("apprendre", jeu.heros.global_position); Fx.onde(jeu, jeu.heros.global_position + Vector3.UP * 0.3, 6.0, Color("#ffe08a"), 1.0); Fx.gerbe(jeu, jeu.heros.global_position + Vector3.UP, Color("#fff0b8"), 60, 7, 0.10, 1.2); jeu.hud.banniere("COMPÉTENCE : CHANGER DE MONDE"); jeu.hud.aide("monde"); jeu.garder())
func histoire(p: Vector3) -> bool:
	var s: Sylve = jeu.sylve
	if monde == 2: return jeu.encre.histoire(p)
	if monde == 1:
		if ici == "p_four" and not Etat.fait("a_vu"): return s._dire("a_vu", [["nilwen", "Haru... Il fait chaud. Tout sonne, tout brille."], ["haru", "C'est la même salle. Mais il y a longtemps. Regarde, le cristal n'est plus là !"], ["nilwen", "L'Avant. Les anciens racontaient ça, le soir. Le royaume, quand la lune était entière."], ["haru", "Il y a quelqu'un, près de l'enclume."]])
		if ici == "p_val" and not Etat.fait("a_val"): return s._dire("a_val", [["nilwen", "Les colonnes du Seuil... Je ne les ai jamais vues debout."], ["haru", "Et la lune ! Elle n'a pas une égratignure."], ["nilwen", "Elle est... si ronde. Laisse-moi la regarder un peu."]])
		if ici == "p_sylve" and not Etat.fait("a_bois"): return s._dire("a_bois", [["haru", "Le grand arbre d'or a disparu !"], ["nilwen", "Non. Il est là, regarde. Tout petit."]])
		if ici == "p_lac" and not Etat.fait("a_lac"): return s._dire("a_lac", [["haru", "Le lac n'est pas gelé ! L'eau est tiède, et on a pied."], ["nilwen", "Il y a une caisse, là. La même qu'en Aurelune, mais libre."]])
		return true
	if Etat.fait("a_ambrine") and not Etat.fait("mamie_libre") and Fourneau.ici(p) and Vector2(p.x + 750, p.z).length() < 13.0: _reveil(); return true
	if Etat.fait("mamie_libre") and not Etat.fait("m_fin") and Mines.ici(p) and not Fourneau.ici(p) and p.distance_to(Mines.FOYER) < 16.0: _fin(); return true
	if Etat.fait("mondes") and Etat.fait("a_graine") and not Etat.fait("a_arbre") and page_ici(p) == "p_val": return s._dire("a_arbre", [["haru", "Il a poussé ! Regarde ces champignons, on dirait un escalier."], ["nilwen", "Cinquante printemps en un clin d'œil. Elle avait la main verte, cette jardinière."]])
	return false
func _ambrine() -> void:
	if jeu.lune.ambrine(): return
	if jeu.quetes.parler("ambrine"): return
	if Etat.fait("a_ambrine"): jeu.hud.dire([["ambrine", "Encore toi, le garçon qui sort de nulle part ! La braise est dans ma poche. Elle y est depuis ce matin."], ["ambrine", "Elle fait un trou, d'ailleurs. Je t'en veux un peu."]] if not Etat.fait("mamie_libre") else [["ambrine", "Alors, elle me ressemble, la vieille ? Elle a toujours toutes ses dents ? Ne réponds pas. Si. Réponds."]]); return
	jeu.pnj.ambrine.jouer("parle"); jeu.sylve._dire("a_ambrine", [["ambrine", "Hé ! On ne passe pas derrière l'enclume quand... Tiens. Des oreilles pointues, et un garçon sans barbe."], ["haru", "Vous êtes Ambrine ?"], ["ambrine", "Ambrine tout court. Première de la forge, à dix-neuf ans, et la plus modeste aussi. On se connaît ?"], ["nilwen", "Pas encore."],
		["haru", "Une nuit, beaucoup plus tard, tout va geler ici. D'un coup. Et vous, vous resterez souffler sur le feu."], ["ambrine", "...Évidemment que je resterai. Quelle question."], ["haru", "On a rallumé le Fourneau. Mais ce froid-là, il faut le faire fondre de l'intérieur."],
		["ambrine", "De l'intérieur. Hm. Une braise de forge, dans une boîte de laiton, bien tassée... ça tient cent ans, si on la nourrit."], ["ambrine", "Entendu. J'en garderai une dans ma poche. Toujours. Même le dimanche."], ["haru", "Vous me croyez ?"], ["ambrine", "Tu as les yeux de quelqu'un qui n'a pas dormi pour venir me le dire. Ça me suffit."], ["ambrine", "Dis-moi juste une chose. J'aurai quelqu'un ? Une famille ?"], ["haru", "Une petite-fille. Elle râle tout le temps, et elle forge comme personne."], ["ambrine", "Ha ! Alors ça vaut bien un trou dans une poche."]], func() -> void:
		jeu.pnj.ambrine.jouer("joie"); jeu.hud.aide("monde"); jeu.garder())
func _reveil() -> void: # la braise de sa poche fait fondre le temps
	Etat.faire("mamie_libre"); var g: Node3D = jeu.fourneau.R.prison; var a: Acteur = jeu.pnj.mamie; var h: Heros = jeu.heros; h.bloque = true; h.e.dir = Vector2.ZERO; h.velocity = Vector3.ZERO; h.tourner_vers(Fourneau.MAMIE); var M: Vector3 = Fourneau.MAMIE
	Sons.jouer("fonte", M); for k in 4: Fx.gerbe(jeu, M + Vector3.UP * (0.5 + k * 0.5), Color("#ffd36b"), 18, 3.5, 0.10, 1.0); await get_tree().create_timer(0.4, false).timeout; if not Etat.fait("mamie_libre"): return
	jeu.secouer(0.2); Sons.jouer("fonte", M); Fx.onde(jeu, M + Vector3.UP * 0.3, 6.0, Chose.COULEURS.brulant, 1.0); for k in 3: Fx.gerbe(jeu, M + Vector3.UP * (0.6 + k * 0.7), Color("#d8f7ff"), 26, 5.0, 0.13, 1.1, -4.0)
	g.visible = false; jeu.fourneau.R.mur_mamie.set_deferred("disabled", true); a.jouer("joie"); await get_tree().create_timer(1.3, false).timeout; if not Etat.fait("mamie_libre"): return
	jeu._xp(260); jeu.hud.dire([["mamie", "...et qu'est-ce que vous faites tous plantes là ? Il baisse, ce feu !"], ["haru", "Madame Ambrine ! Vous êtes..."], ["mamie", "Vieille. Oui, on me l'a dit. Attends voir. Toi. Le garçon sans barbe."], ["mamie", "Cinquante ans. Cinquante ans que je porte cette braise, à cause de toi. J'ai troué onze tabliers."], ["haru", "Et... ça a marché."], ["mamie", "Évidemment que ça a marché, c'est moi qui l'ai tassée. Et maintenant, tu vas me dire où est ma petite-fille."], ["nilwen", "On va la chercher. Tout de suite."]], func() -> void: _braseval())
func _braseval() -> void: # tout le monde se retrouve autour du feu
	await jeu.sylve._aller(Vector3(-564.8, 0, -15.2), 0.75); _fin()
func _fin() -> void:
	Etat.faire("m_fin"); Etat.faire("m_torvald"); placer(); var d: Acteur = jeu.pnj.dagna; var a: Acteur = jeu.pnj.mamie; d.position = Vector3(-567.3, m.sol(-567.3, -20.4), -20.4); d.rotation.y = -1.0; a.rotation.y = 1.9; d.jouer("repos"); jeu.heros.tourner_vers(d.position)
	jeu.hud.dire([["dagna", "On m'a dit de venir. On ne m'a pas dit pourquoi. Haru, si c'est encore Pik qui..."], ["mamie", "Tu te tiens toujours aussi mal, ma fille."], ["dagna", "..."], ["dagna", "Mamie ?"], ["mamie", "Vingt ans, et pas une lettre. Et cette lame, à la ceinture du petit, c'est toi qui l'as affûtée ? Hm. Pas mal."], ["dagna", "Je n'ai pas su te sortir de là. J'ai essayé toute la nuit. Et après, je n'ai plus su rester."], ["mamie", "Je sais. Je t'entendais cogner. C'est ça qui m'a tenu chaud, idiote. Viens là."], ["torvald", "...C'est la fumée. Elle pique, cette fumée."], ["nilwen", "Haru, la lune. Elle se referme encore."], ["???", "Vous m'avez pris même l'Avant."], ["haru", "Non. On l'a visité. Tu peux venir, toi aussi."], ["???", "..."]], func() -> void: jeu._lune(); jeu.garder(); Sons.jouer("niveau", jeu.heros.global_position); jeu.hud.ouvrir("fin3"))
func _mamie() -> void:
	if jeu.lune.mamie(): return
	if jeu.quetes.parler("mamie"): return
	jeu.hud.dire([["mamie", "Les pages de pierre ? Il y en a une au Seuil, là où tu es tombé. Une dans le sous-bois de Sylve. Et une au bord du lac."], ["mamie", "Ce qu'on fait dans l'Avant, ça reste. Sers-t'en pour planter des choses. Pas pour les regretter."]] if nombre() < 3 else [["mamie", "Tu as mis le bazar dans trois époques et tout tient encore debout. Tu ferais un bon forgeron."]])
func _elowen() -> void:
	if not Etat.fait("a_elowen"): jeu.sylve._dire("a_elowen", [["elowen", "Oh. Bonjour. Vous n'auriez pas vu passer un nuage de pluie ? J'en attends un depuis mardi."], ["nilwen", "Elow... Madame la jardinière. Que plantez-vous ?"], ["elowen", "Une graine de lune. On dit qu'elle pousse en escalier. J'ai retourné la terre, et puis j'ai eu peur de mal faire."], ["elowen", "Tenez. Vous avez l'air de quelqu'un qui répare. Plantez-la pour moi, voulez-vous ?"]], func() -> void: jeu.hud.toast("Tu as reçu la graine de lune.")); return
	jeu.hud.dire([["elowen", "La terre est là, juste à côté. Un petit trou, et beaucoup de patience."]] if not Etat.fait("a_graine") else [["elowen", "Je ne la verrai peut-être pas grande. Tant pis. On ne plante pas des arbres pour soi."], ["nilwen", "...Vous la verrez. Je vous le promets."]])
func _planter() -> void:
	Etat.faire("a_graine"); montrer(); Sons.jouer("ronde", TERRE); Fx.gerbe(jeu, TERRE + Vector3.UP * 0.5, Color("#b9f06a"), 30, 4.0, 0.08, 1.0); jeu._xp(40); jeu.hud.dire([["haru", "Voilà. Pousse bien, toi."], ["elowen", "Merci. Revenez la voir, un de ces jours."], ["haru", "On peut même y aller tout de suite."]], func() -> void: jeu.hud.aide("monde"))
func _pancarte() -> void:
	if Etat.fait("a_nilwen"): jeu.hud.dire([["", "« Planté le jour où Nilwen est née.\nQu'il pousse droit. Elle, on verra. »"]]); return
	jeu.sylve._dire("a_nilwen", [["", "« Planté le jour où Nilwen est née.\nQu'il pousse droit. Elle, on verra. »"], ["nilwen", "C'est... l'écriture de mon père."], ["haru", "Le grand arbre d'or, c'est le tien ? Mais alors, tu as quel âge ?"], ["nilwen", "On ne demande pas ça à une elfe."], ["nilwen", "Il disait toujours qu'il m'avait laissé quelque chose, derrière mon arbre. Je n'ai jamais pu passer."], ["haru", "Eh bien, là, on peut."]])
func nombre() -> int: return int(Etat.fait("coffre16")) + int(Etat.fait("coffre17")) + int(Etat.fait("coffre18"))
func objectif() -> String:
	if monde == 2: return jeu.encre.objectif()
	if monde == 1:
		if ici == "p_lun": return "Pousse la caisse sous la corniche du fond, avec LÉGER" if not Etat.fait("f_caisse") else "Reviens en Aurelune, et monte sur la caisse"
		if ici == "p_four": return "Parle à la jeune forgeronne" if not Etat.fait("a_ambrine") else "Reviens en Aurelune, près du cristal d'Ambrine" if not Etat.fait("mamie_libre") else "Reviens en Aurelune quand tu veux"
		if ici == "p_val": return "Parle à la jardinière" if not Etat.fait("a_elowen") else ("Plante la graine de lune dans la terre meuble" if not Etat.fait("a_graine") else "Reviens en Aurelune, et va voir la graine")
		if ici == "p_lac": return "Pousse la caisse au pied de la corniche, avec LÉGER" if not Etat.fait("a_caisse") else "Reviens en Aurelune, et monte sur la caisse"
		if Etat.fait("coffre17"): return "Repasse devant la jeune pousse, puis reviens en Aurelune"
		return "Reviens en Aurelune, ici même" if jeu.heros.global_position.x > -84.0 else "Passe derrière la jeune pousse"
	return "Retourne près d'Ambrine, dans la grande salle" if not Etat.fait("mondes") else "Change de monde, dans la grande salle" if not Etat.fait("a_ambrine") else "Reviens près du cristal d'Ambrine"
func apres() -> String: return "Cherche près des pages de pierre (%d sur 3)" % nombre() if nombre() < 3 and not Etat.fait("b_ardoise") else jeu.bazar.objectif()
func but() -> Vector3:
	if monde == 2: return jeu.encre.but()
	if monde == 1:
		if ici == "p_lun": return jeu.lune.felure.C.caisse.position if not Etat.fait("f_caisse") else Vector3(Felure.CAISSE.x, 0, Felure.CAISSE.y)
		if ici == "p_four": return jeu.pnj.ambrine.global_position if not Etat.fait("a_ambrine") else Fourneau.MAMIE
		if ici == "p_val": return jeu.pnj.elowen_avant.global_position if not Etat.fait("a_elowen") else TERRE
		if ici == "p_sylve" and Etat.fait("coffre17"): return PAGES.p_sylve.page
		return Vector3(-80, 1.5, -28) if ici == "p_sylve" else (C.caisse.position if not Etat.fait("a_caisse") else Vector3(CAISSE.x, 0, CAISSE.y))
	if not Etat.fait("mamie_libre"): return Fourneau.MAMIE
	if nombre() >= 3 or Etat.fait("b_ardoise"): return jeu.bazar.but()
	var p: Vector3 = jeu.heros.global_position; var b := p; var d := 1e9
	for q: Array in [["coffre16", "p_val"], ["coffre17", "p_sylve"], ["coffre18", "p_lac"]]: if not Etat.fait(q[0]) and p.distance_to(PAGES[q[1]].page) < d: d = p.distance_to(PAGES[q[1]].page); b = PAGES[q[1]].page
	return b
