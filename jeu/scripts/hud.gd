class_name Hud extends Control
# Tout ce qui s'ecrit a l'ecran (ou sur le panneau du casque) : jauges, dialogues, menus
const QUI := {"oumra": ["Oumra", "#8e3f58"], "tarak": ["Tarak", "#b8562a"], "bolo": ["Bolo", "#3a6f8a"], "yulka": ["Yulka", "#c8702a"], "vieux": ["Vieux-Tonnerre", "#8a5a34"], "rature": ["La Rature", "#4a3a8a"], "plume": ["Plume", "#8a5fd0"], "gribouille": ["Gribouille", "#6a5fa8"], "ebauche": ["Ébauche", "#c8602a"], "pate": ["Pâté", "#4a3a9a"], "ciseau": ["Le Grand Ciseau", "#a8642a"], "bobine": ["Bobine", "#7a5ab8"], "ravel": ["Ravel", "#2f6fd0"], "duvet": ["Duvet", "#c98a1a"], "point": ["Le Point Final", "#3a2f63"], "haru": ["Haru", "#3f7fe0"], "papi": ["Le grand-père", "#8a6a4a"], "bouee": ["Capitaine Bouée", "#35507f"], "nacre": ["Nacre", "#2a918c"], "clapot": ["Clapot", "#c8842a"], "sel": ["Sel", "#6f82a4"], "maree": ["La Vieille Marée", "#2b7f86"], "lumi": ["Lumignon", "#e8963a"], "nilwen": ["Nilwen", "#2f9a74"], "dagna": ["Dagna", "#c8582e"], "pik": ["Pik", "#9a4fc0"], "orwen": ["Orwen", "#3d7f8f"], "tilia": ["Tilia", "#b8457a"], "elowen": ["Elowen", "#4a6ac0"], "fenn": ["Fenn", "#c98a2a"], "torvald": ["Torvald", "#5a6488"], "mirza": ["Mirza", "#b03a52"], "pepin": ["Pépin", "#2f8a7a"], "ambrine": ["Ambrine", "#8a4a9a"], "mamie": ["Mamie Ambrine", "#7a5a9a"], "babiole": ["Mère Babiole", "#7a3f8a"], "grumo": ["Grumo", "#4a5a98"], "poisse": ["Poisse", "#2f9a8c"], "ourlet": ["Ourlet", "#8a4fc0"], "zita": ["Zita", "#e08a1a"], "commissaire": ["Le Commissaire", "#a8243c"], "pomme": ["Pomme", "#c8486a"], "virgule": ["Maître Virgule", "#3a5298"], "tic": ["Tic", "#3a78c8"], "toc": ["Toc", "#c86a2a"], "brume": ["Brume", "#3f8a80"], "sorel": ["Sorel", "#5a55b0"], "pik_encre": ["Pik d'encre", "#6a6288"], "???": ["???", "#4a3270"]}
const NUIT := Color(0.06, 0.04, 0.13); const ENCRE := Color("#2b1f4a"); const PAPIER := Color("#fff8e6"); const OR := Color("#ffc94a")
var jeu; var vr := false; var ecran := ""; var choix := 0; var zones: Array = []; var lignes: Array = []; var apres: Callable; var ecrit := 0.0; var parle := ""; var toasts := ""; var toast_t := 0.0; var ban := ""; var ban_t := 0.0; var aid := ""; var aid_t := 0.0; var noir := 0.0; var noir_but := 0.0; var t := 0.0; var vie_vue := 60.0; var portraits := {}; var f: FontVariation; var fg: FontVariation; var sur_neuf := false; var voile := 0.0; var voile_c := NUIT; var ob_y := 0.0; var carnet: Carnet; var gains: Array = []
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	if jeu.vr != null: set_anchors_preset(PRESET_TOP_LEFT); size = Vector2(1600, 900) # dans le casque : un panneau de taille fixe
	f = FontVariation.new(); f.base_font = ThemeDB.fallback_font; f.variation_embolden = 0.35; fg = FontVariation.new(); fg.base_font = ThemeDB.fallback_font; fg.variation_embolden = 1.1
	for n: String in QUI: if n != "???" and ResourceLoader.exists("res://images/p_%s.png" % n): portraits[n] = load("res://images/p_%s.png" % n)
	Etat.message.connect(toast); carnet = Carnet.new(); carnet.h = self; carnet.jeu = jeu; Etat.gagne.connect(_gain)
func _gain(id: String, n: int) -> void: # un petit avis a gauche ; deux fois le meme objet s'additionnent
	for g: Dictionary in gains: if g.id == id and g.t > 0.6: g.n += n; g.t = 3.6; return
	gains.append({"id": id, "n": n, "t": 3.6}); if gains.size() > 5: gains.pop_front()
func toast(s: String) -> void: toasts = s; toast_t = 4.5
func banniere(s: String) -> void: ban = s; ban_t = 3.4
func aide(s: String) -> void: aid = s; aid_t = 14.0
func fondu(b: float) -> void: noir_but = b
func dire(L: Array, fin := Callable()) -> void: lignes = L.duplicate(); apres = fin; ecrit = 0.0; parle = lignes[0][0]; jeu.heros.bloque = true; Sons.jouer("mot", jeu.heros.global_position, 0.5)
func suite() -> void:
	if lignes.is_empty(): return
	if ecrit < lignes[0][1].length(): ecrit = 9999.0; return
	lignes.pop_front(); ecrit = 0.0; Sons.jouer("mot", jeu.heros.global_position, 0.5)
	if lignes.is_empty():
		parle = ""; jeu.heros.bloque = false; var a := apres; apres = Callable()
		if a.is_valid(): a.call()
	else: parle = lignes[0][0]
var avis := ""
func avertir(s: String) -> void: avis = s; ouvrir("avis")
func ouvrir(e: String) -> void: ecran = e; choix = 0; zones = []; sur_neuf = false; if Carnet.est(e): carnet.feuillet = int(Etat.premier_feuillet()); carnet.finies = false; carnet.qpage = 0; choix = carnet.debut(); carnet.dit_t = 0.0
func fermer() -> void: ecran = ""
func options() -> Array:
	if Carnet.est(ecran): return carnet.cases()
	match ecran.get_slice(":", 0):
		"titre":
			var L := []
			if Etat.existe(): L.append(["Continuer", func() -> void: jeu.continuer()])
			L.append(["Nouvelle partie" if not sur_neuf else "Effacer l'ancienne partie ?", _neuve])
			if not vr: L.append(["Jouer en VR", func() -> void: jeu.jouer_vr()])
			else: L.append(_choix_manette())
			L.append(["Réglages", func() -> void: ouvrir("reglages")]); L.append(["Commandes", func() -> void: ouvrir("commandes")]); L.append(["Quitter", func() -> void: get_tree().quit()]); return L
		"pause":
			var L := [["Reprendre", func() -> void: jeu.fermer()], ["Carnet : sac, évolution, carte", func() -> void: ouvrir("carnet:sac")], ["Réglages", func() -> void: ouvrir("reglages")], ["Commandes", func() -> void: ouvrir("commandes")]]
			if vr: L.append(["Vue : " + ("par les yeux de Haru" if jeu.vr.peau else "au-dessus de Haru"), func() -> void: jeu.vr.changer_vue()])
			L.append(["Sauver et revenir au titre", func() -> void: jeu.quitter_titre()]); return L
		"reglages":
			var L := [["Combats : " + ["tranquilles", "normaux", "corsés"][Etat.dur()], func() -> void: Etat.reglages.combats = [0.5, 1.0, 0.0][Etat.dur()]; Etat.garder_reglages()], _bascule("Textes : ", "grand", "grands", "normaux"), ["Bruitages : %d" % roundi(Etat.reglages.son * 10), _regle.bind("son")], ["Musique : %d" % roundi(Etat.reglages.musique * 10), _regle.bind("musique")]]
			if not vr: L.append(["Souris : %d" % roundi(Etat.reglages.souris * 10), _regle.bind("souris")])
			else:
				L.append_array([_bascule("Tourner : ", "vr_tourne", "en continu", "par crans"), _bascule("Halo noir en bougeant : ", "vr_halo", "oui", "non"), _choix_manette()])
				if not Etat.reglages.vr_pad: L.append(_bascule("Vrais coups d'épée : ", "vr_geste", "oui", "non"))
			L.append(["Retour", func() -> void: ouvrir("pause" if jeu.joue else "titre")]); return L
		"commandes": return [["Coups et réactions", func() -> void: ouvrir("coups")], ["Retour", func() -> void: ouvrir("pause" if jeu.joue else "titre")]]
		"depart": return [["Tranquille", _partir.bind(0)], ["Normal", _partir.bind(1)], ["Corsé", _partir.bind(2)], ["Retour", func() -> void: ouvrir("titre")]]
		"avis": return [["Retour", func() -> void: ouvrir("titre")]]
		"coups": return [["Retour", func() -> void: ouvrir("commandes")]]
		"batir": return jeu.royaume.options(ecran.get_slice(":", 1)) if Royaume.L.has(ecran.get_slice(":", 1)) else [["Bâtir pour %d éclats" % jeu.BATIS[ecran.get_slice(":", 1)].prix, func() -> void: jeu.batir(ecran.get_slice(":", 1))], ["Plus tard", func() -> void: jeu.fermer()]]
		"batailles": return jeu.royaume.batailles()
		"fin", "fin2", "fin3", "fin4", "fin5", "fin7": return [["Continuer à explorer", func() -> void: jeu.fermer()]]
	return []
func _bascule(titre_: String, k: String, oui: String, non: String) -> Array: return [titre_ + (oui if Etat.reglages[k] else non), func() -> void: Etat.reglages[k] = not Etat.reglages[k]; Etat.garder_reglages()]
func _corps(s: String, n: int, place: float) -> int: # la taille d'une ligne : agrandie si on l'a demande, mais jamais plus large que la place
	if not Etat.reglages.grand: return n
	var g := roundi(n * 1.28); var l := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; return g if l <= place else maxi(n, int(g * place / l))
func _choix_manette() -> Array: return ["Manette : " + ("Xbox" if Etat.reglages.vr_pad else "celles du casque"), func() -> void: Etat.reglages.vr_pad = not Etat.reglages.vr_pad; Etat.garder_reglages()]
func _neuve() -> void:
	if Etat.existe() and not sur_neuf and not jeu.auto: sur_neuf = true
	elif jeu.auto: jeu.ouverture()
	else: ouvrir("depart"); choix = Etat.dur()
func _partir(k: int) -> void: Etat.reglages.combats = k * 0.5; Etat.garder_reglages(); jeu.ouverture()
func _regle(n: String) -> void: var v: float = Etat.reglages[n] + (0.1 if n != "souris" else 0.2); Etat.reglages[n] = v if v < (1.05 if n != "souris" else 2.05) else (0.0 if n != "souris" else 0.4); Sons.regler(); Etat.garder_reglages()
var penche := Vector2.ZERO; var redit := 0.0 # le stick dans les menus : une case par geste, puis lentement si on le garde penche
func stick(v: Vector2, dt: float) -> void:
	if ecran == "carnet:carte": penche = Vector2.ZERO; carnet.glisser(v, dt); return
	if penche != Vector2.ZERO and v.dot(penche) < 0.35: penche = Vector2.ZERO
	if penche == Vector2.ZERO:
		if maxf(absf(v.x), absf(v.y)) < 0.6: return
		penche = Vector2(signf(v.x), 0) if absf(v.x) > absf(v.y) else Vector2(0, signf(v.y)); redit = 0.45; nav2(penche); return
	redit -= dt
	if redit <= 0.0: redit = 0.20; nav2(penche)
func nav2(d: Vector2) -> void:
	if Carnet.est(ecran): carnet.vers(d)
	elif d.y != 0.0: nav(int(d.y))
func nav(n: int) -> void: var k := options().size(); if k > 0: choix = posmod(choix + n, k); Sons.jouer("nav", jeu.heros.global_position, 0.5)
func survol(p: Vector2) -> bool:
	for i in zones.size():
		if zones[i].has_point(p):
			if choix != i: choix = i; Sons.jouer("nav", jeu.heros.global_position, 0.4)
			return true
	return false
func valider() -> void: var o := options(); if choix < o.size(): Sons.jouer("valide", jeu.heros.global_position, 0.7); o[choix][1].call()
func _process(dt: float) -> void:
	var r := dt / maxf(Engine.time_scale, 0.01); t += r; ecrit += r * 55; toast_t -= r; for g: Dictionary in gains: g.t -= r
	while not gains.is_empty() and gains[0].t <= 0.0: gains.pop_front()
	ban_t -= r; aid_t -= r; vie_vue = lerpf(vie_vue, Etat.vie, 1 - exp(-6 * r)); voile = move_toward(voile, noir_but, r * 2.4)
	if not jeu.intro: noir = move_toward(noir, 0.0, r * 0.8)
	queue_redraw()
# ---------------- dessin
func cadre(r: Rect2, c: Color, bord := Color(0, 0, 0, 0), ray := 18, ep := 3) -> void: var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(ray); s.border_color = bord; s.set_border_width_all(ep if bord.a > 0 else 0); s.anti_aliasing_size = 1.2; draw_style_box(s, r)
func ecris(p: Vector2, s: String, g: int, c: Color, al := HORIZONTAL_ALIGNMENT_LEFT, l := -1.0, contour := 0, gras := false) -> void:
	var q := fg if gras else f
	if contour > 0: draw_string_outline(q, p, s, al, l, g, contour, Color(ENCRE, c.a))
	draw_string(q, p, s, al, l, g, c)
func ruban(y: float, s: String, g: int, a: float, sous := "") -> void:
	var l := fg.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, g).x + 220; var x := size.x / 2; var h := g * 1.5; var c := Color(ENCRE, 0.86 * a); draw_polygon(PackedVector2Array([Vector2(x - l / 2, y), Vector2(x + l / 2, y), Vector2(x + l / 2 - 34, y + h / 2), Vector2(x + l / 2, y + h), Vector2(x - l / 2, y + h), Vector2(x - l / 2 + 34, y + h / 2)]), PackedColorArray([c])); draw_line(Vector2(x - l / 2 + 26, y + 5), Vector2(x + l / 2 - 26, y + 5), Color(OR, a), 2); draw_line(Vector2(x - l / 2 + 26, y + h - 5), Vector2(x + l / 2 - 26, y + h - 5), Color(OR, a), 2); ecris(Vector2(0, y + h / 2 + g * 0.36), s, g, Color(PAPIER, a), HORIZONTAL_ALIGNMENT_CENTER, size.x, 0, true)
	if sous != "": ecris(Vector2(0, y + h + 40), sous, 26, Color(1, 1, 1, a), HORIZONTAL_ALIGNMENT_CENTER, size.x, 8)
func touche(p: Vector2, s: String) -> float: var l := maxf(38, f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 20); cadre(Rect2(p, Vector2(l, 38)), PAPIER, ENCRE, 9); ecris(p + Vector2(0, 27), s, 22, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, l); return l
func nom_touche(n: String) -> String:
	if vr and not Etat.reglages.vr_pad: return {"saut": "A", "coup": "Gâchette D", "lourd": "Gâchette G", "esquive": "B", "sceller": "Poignée D", "changer": "X", "croissant": "Poignée G", "lumignons": "Y", "agir": "A", "valide": "A", "bouger": "Stick G", "carnet": "Clic stick G", "carte": "Clic stick D", "monde": "Stick D haut", "potion": "Carnet", "retour": "B"}.get(n, n)
	if vr or jeu.manette: return {"saut": "A", "coup": "X", "lourd": "Y", "esquive": "B", "sceller": "RB", "changer": "LB", "croissant": "RT", "lumignons": "LT", "agir": "A", "valide": "A", "bouger": "Stick gauche", "carnet": "Select", "carte": "Croix droite", "monde": "Croix bas", "potion": "Croix gauche", "retour": "B"}.get(n, n)
	return {"saut": "Espace", "coup": "Clic", "lourd": "Clic droit", "esquive": "Maj", "sceller": "F", "changer": "R", "croissant": "C", "lumignons": "V", "agir": "E", "valide": "E", "bouger": "ZQSD", "carnet": "I", "carte": "M", "monde": "T", "potion": "X", "retour": "Échap"}.get(n, n)
func losange(p: Vector2, r: float, a := 1.0) -> void: var v := PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.66, -r * 0.12), p + Vector2(0, r), p + Vector2(-r * 0.66, -r * 0.12)]); draw_colored_polygon(v, Color("#ffe27a", a)); v.append(v[0]); draw_polyline(v, Color(ENCRE, a), maxf(2.0, r * 0.2), true)
func glyphe(p: Vector2, e: String, r: float, plein := true) -> void: # le signe de chaque Essence
	var c: Color = Chose.COULEURS[e]; draw_circle(p, r, Color(ENCRE, 0.9)); draw_arc(p, r - 2, 0, TAU, 40, c if plein else Color(c, 0.4), 4, true)
	if e == "rebond": # deux rebonds, de plus en plus hauts
		var z := PackedVector2Array()
		for i in 25: var u := i / 24.0; z.append(p + Vector2(lerpf(-0.55, 0.55, u) * r, r * 0.36 - absf(sin(u * PI * 2.0)) * r * lerpf(0.5, 0.85, u)))
		draw_polyline(z, Color(c, 1.0 if plein else 0.45), r * 0.15, true); return
	if e == "collant": # deux choses qui n'en font plus qu'une
		var k2 := Color(c, 1.0 if plein else 0.45); for q: float in [-1.0, 1.0]: draw_arc(p + Vector2(q * r * 0.34, 0), r * 0.27, 0, TAU, 24, k2, r * 0.16, true)
		draw_line(p + Vector2(-r * 0.12, 0), p + Vector2(r * 0.12, 0), k2, r * 0.22, true); return
	if e == "lie": # un fil noue entre deux bouts
		var k4 := Color(c, 1.0 if plein else 0.45); var z4 := PackedVector2Array(); for i in 25: var u := i / 24.0; z4.append(p + Vector2(lerpf(-0.50, 0.50, u) * r, sin(u * TAU) * r * 0.30))
		draw_polyline(z4, k4, r * 0.13, true); for q: float in [-1.0, 1.0]: draw_circle(p + Vector2(q * r * 0.52, 0), r * 0.15, k4)
		return
	if e == "encore": # un trait, et le meme trait
		var k5 := Color(c, 1.0 if plein else 0.45); for q: float in [-0.20, 0.20]: draw_arc(p + Vector2(q * r, -q * r * 0.7), r * 0.32, 0, TAU, 28, k5 if q < 0.0 else Color(k5, k5.a * 0.55), r * 0.13, true)
		return
	if e == "froid": # un flocon
		var k3 := Color(c, 1.0 if plein else 0.45)
		for i in 3: var u := Vector2.from_angle(PI / 2 + i * PI / 3); draw_line(p - u * r * 0.58, p + u * r * 0.58, k3, r * 0.13, true); for q: float in [-1.0, 1.0]: draw_line(p + u * q * r * 0.34, p + (u * q * 0.34 + (u * q).rotated(0.8) * 0.20) * r, k3, r * 0.10, true); draw_line(p + u * q * r * 0.34, p + (u * q * 0.34 + (u * q).rotated(-0.8) * 0.20) * r, k3, r * 0.10, true)
		return
	if e == "brulant": # une flamme
		var z := PackedVector2Array(); for q: Vector2 in [Vector2(0, 0.55), Vector2(-0.36, 0.30), Vector2(-0.38, -0.02), Vector2(-0.16, -0.22), Vector2(-0.04, -0.60), Vector2(0.22, -0.26), Vector2(0.38, 0.04), Vector2(0.34, 0.32), Vector2(0, 0.55)]: z.append(p + q * r)
		draw_polyline(z, Color(c, 1.0 if plein else 0.45), r * 0.14, true); return
	var s := 1.0 if e == "leger" else -1.0; var k := Color(c, 1.0 if plein else 0.45); draw_polyline(PackedVector2Array([p + Vector2(-r * 0.42, r * 0.02 * s), p + Vector2(0, -r * 0.45 * s), p + Vector2(r * 0.42, r * 0.02 * s)]), k, r * 0.16, true); draw_line(p + Vector2(0, -r * 0.40 * s), p + Vector2(0, r * 0.45 * s), k, r * 0.16, true)
func _draw() -> void:
	var W := size.x; var H := size.y
	if noir > 0.0: draw_rect(Rect2(0, 0, W, H), Color(0.06, 0.04, 0.13, noir))
	if jeu.joue and not jeu.intro and not ecran in ["fin", "fin2", "fin3", "fin4", "fin5"]: _jauges(W, H)
	if jeu.roue.ouverte: jeu.roue.dessiner(self, W, H)
	if not lignes.is_empty(): _dialogue(W, H)
	if jeu.cine: _film(W, H)
	if ban_t > 0.0 and ecran == "": ruban(H * (0.20 if not vr else 0.36), ban, 44, clampf(minf(ban_t * 2, (3.4 - ban_t) * 4), 0, 1))
	if toast_t > 0.0 and ecran != "titre" and not jeu.roue.ouverte: var a := clampf(toast_t * 2, 0, 1); var ct := _corps(toasts, 25, W - 120); var l := f.get_string_size(toasts, HORIZONTAL_ALIGNMENT_LEFT, -1, ct).x + 60; cadre(Rect2(W / 2 - l / 2, H * (0.145 if not vr else 0.25) if lignes.is_empty() else 40, l, 27 + ct), Color(ENCRE, 0.85 * a), Color(OR, a), 26, 2); ecris(Vector2(0, (H * (0.145 if not vr else 0.25) if lignes.is_empty() else 40) + 10 + ct), toasts, ct, Color(PAPIER, a), HORIZONTAL_ALIGNMENT_CENTER, W)
	if gains.size() > 0 and ecran == "":
		for i in gains.size(): var g: Dictionary = gains[i]; var a := clampf(g.t * 2.0, 0, 1); var p := Vector2(34 if not vr else 110, H * 0.36 + i * 58); var s := "+%d  %s" % [g.n, Butin.nom(g.id, g.n)]; cadre(Rect2(p, Vector2(f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 23).x + 92, 50)), Color(ENCRE, 0.80 * a), Color(OR, 0.7 * a), 25, 2); carnet.icone(p + Vector2(34, 25), g.id, 42, a); ecris(p + Vector2(66, 33), s, 23, Color(PAPIER, a))
	if Carnet.est(ecran): carnet.dessiner(get_process_delta_time() / maxf(Engine.time_scale, 0.01))
	elif ecran != "": _menu(W, H)
	if voile > 0.0: draw_rect(Rect2(0, 0, W, H), Color(voile_c, voile))
func barre(r: Rect2, v: float, vue: float, c: Color, c2: Color) -> void:
	cadre(r.grow(4), Color(ENCRE, 0.88), Color(0, 0, 0, 0), 14); if vue > 0.01: cadre(Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * vue), r.size.y)), Color("#fff2d8"), Color(0, 0, 0, 0), 10)
	if v > 0.001: cadre(Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * v), r.size.y)), c, Color(0, 0, 0, 0), 10); cadre(Rect2(r.position + Vector2(5, 3), Vector2(maxf(4, r.size.x * v - 10), r.size.y * 0.32)), c2, Color(0, 0, 0, 0), 5)
func _jauges(W: float, H: float) -> void:
	var o := Vector2(34, 30) if not vr else Vector2(110, 50)
	draw_circle(o + Vector2(58, 58), 60, ENCRE); draw_circle(o + Vector2(58, 58), 55, Color("#7fc4ff")); if portraits.has("haru"): draw_texture_rect(portraits.haru, Rect2(o + Vector2(3, 3), Vector2(110, 110)), false)
	draw_arc(o + Vector2(58, 58), 57, 0, TAU, 48, OR, 5, true); var k := 1.0; if Etat.niveau < Etat.PAR_NIVEAU.size(): var a0: float = Etat.PAR_NIVEAU[Etat.niveau - 1]; k = (Etat.xp - a0) / (Etat.PAR_NIVEAU[Etat.niveau] - a0)
	draw_arc(o + Vector2(58, 58), 64, PI / 2, PI / 2 + TAU * k, 48, Color("#8ff6ff"), 5, true); draw_circle(o + Vector2(104, 104), 21, ENCRE); draw_arc(o + Vector2(104, 104), 20, 0, TAU, 30, OR, 3, true); ecris(o + Vector2(84, 113), str(Etat.niveau), 25, PAPIER, HORIZONTAL_ALIGNMENT_CENTER, 40, 0, true)
	var lv := 230.0 + Etat.vie_max() * 0.9; barre(Rect2(o + Vector2(134, 26), Vector2(lv, 25)), Etat.vie / Etat.vie_max(), clampf(vie_vue / Etat.vie_max(), 0, 1), Color("#5fd66b") if Etat.vie > Etat.vie_max() * 0.3 else Color("#ff5a55"), Color(1, 1, 1, 0.35)); barre(Rect2(o + Vector2(134, 64), Vector2(170 + Etat.magie_max() * 2, 15)), Etat.magie / Etat.magie_max(), 0, Color("#4aa8ff"), Color(1, 1, 1, 0.35)); ecris(o + Vector2(134 + lv + 14, 47), "%d / %d" % [ceili(Etat.vie), Etat.vie_max()], 20, PAPIER, HORIZONTAL_ALIGNMENT_LEFT, -1, 7)
	var e := o + Vector2(148, 104); draw_colored_polygon(PackedVector2Array([e + Vector2(0, -15), e + Vector2(10, -2), e + Vector2(0, 15), e + Vector2(-10, -2)]), Color("#fff3a8")); draw_polyline(PackedVector2Array([e + Vector2(0, -15), e + Vector2(10, -2), e + Vector2(0, 15), e + Vector2(-10, -2), e + Vector2(0, -15)]), ENCRE, 3, true); ecris(e + Vector2(20, 9), str(Etat.eclats), 25, PAPIER, HORIZONTAL_ALIGNMENT_LEFT, -1, 8)
	if Etat.a_ecrire() and Etat.fait("carnet_dit"): var w := e + Vector2(96, 0); cadre(Rect2(w + Vector2(-10, -19), Vector2(150, 38)), Color(ENCRE, 0.85), OR, 19, 2); ecris(w + Vector2(-10, 8), "%d page%s" % [Etat.points(), "s" if Etat.points() > 1 else ""], 21, OR, HORIZONTAL_ALIGNMENT_CENTER, 150, 0, true)
	if Etat.festin > 0.0: ecris(e + Vector2(-10, 44), "Force +20 %% : %d s" % ceili(Etat.festin), 20, OR, HORIZONTAL_ALIGNMENT_LEFT, -1, 7)
	if ecran != "" or not lignes.is_empty(): return
	# objectif et boussole
	var ob: String = jeu.objectif(); var d := (34.0 if not vr else 110.0)
	if ob != "": var co := _corps(ob, 23, W * 0.62); var l := f.get_string_size(ob, HORIZONTAL_ALIGNMENT_LEFT, -1, co).x + 86; ob_y = 60.0 if W - l - d < o.x + 134 + lv + 110 else 0.0; var r := Rect2(W - l - d, (34 if not vr else 50) + ob_y, l, 50); cadre(r, Color(ENCRE, 0.78), Color(OR, 0.8), 25, 2); ecris(r.position + Vector2(64, 25 + co * 0.35), ob, co, PAPIER); var bu: Vector3 = jeu.but() - jeu.heros.global_position; var la: float = jeu.lacet if jeu.vr == null else jeu.vr.regard(); var an := atan2(bu.x, -bu.z) + la; var q := r.position + Vector2(32, 25); draw_circle(q, 18, PAPIER); var u := Vector2(sin(an), -cos(an)); var v := Vector2(-u.y, u.x); draw_colored_polygon(PackedVector2Array([q + u * 14, q - u * 9 + v * 9, q - u * 4, q - u * 9 - v * 9]), Color("#ff5b3e"))
	if jeu.heros.mot != "": # le mot que Haru porte sur lui, et le temps qu'il reste
		var c := Vector2(W / 2, H - 96.0 if not vr else H - 170.0); glyphe(c, jeu.heros.mot, 34); draw_arc(c, 45, -PI / 2, -PI / 2 + TAU * clampf(jeu.heros.mot_t / jeu.heros.duree_mot(), 0, 1), 40, Color("#ffffff"), 6, true); ecris(c + Vector2(-100, 72), "%s sur toi" % Chose.NOMS[jeu.heros.mot], 21, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 200, 8, true)
	if jeu.royaume.guerre.actif: jeu.royaume.guerre.dessiner(self, W, H); return
	# essences et pouvoirs, en bas a droite
	var b := Vector2(W - 110, H - 110) if not vr else Vector2(W - 190, H - 170)
	if not Etat.essences.is_empty():
		var cu: String = Etat.courante(); glyphe(b, cu, 46); ecris(b + Vector2(-100, 78), Chose.NOMS[cu] if cu != "encore" or Etat.croquis.is_empty() else str(Echo.L[Etat.croquis[Etat.trait_ % Etat.croquis.size()]].nom), 22, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, 200, 8, true); touche(b + Vector2(-19 if not vr else -58, -92), nom_touche("sceller"))
		if Etat.essences.size() > 1: var au: String = Etat.essences[(Etat.choisi + 1) % Etat.essences.size()]; glyphe(b + Vector2(-92, 16), au, 26, false); touche(b + Vector2(-111, -50), nom_touche("changer"))
		if cu == "encore":
			for i in jeu.croquis.encre(): var pg := b + Vector2((i - (jeu.croquis.encre() - 1) / 2.0) * 20, 94); draw_circle(pg, 7, ENCRE); draw_circle(pg, 5, Color(1, 1, 1, 0.25) if i < jeu.croquis.depense() else Chose.COULEURS.encore)
		else:
			for i in Etat.sceaux(): var pt := b + Vector2((i - (Etat.sceaux() - 1) / 2.0) * 20, 94); draw_circle(pt, 7, ENCRE); draw_circle(pt, 5, (Color("#ff7a3a") if i == 0 and jeu.sursis.visible and fmod(t, 0.5) < 0.25 else OR) if i < jeu.posees.size() else Color(1, 1, 1, 0.25))
	if Etat.fait("epee"):
		var q := b + Vector2((-200 if not vr else -240) if not Etat.essences.is_empty() else 0, 10); var ok := Etat.magie >= Etat.cout_croissant(); draw_circle(q, 32, Color(ENCRE, 0.9)); draw_arc(q, 30, 0, TAU, 36, Color("#7fe6ff") if ok else Color(1, 1, 1, 0.25), 3, true); draw_arc(q + Vector2(-9, 0), 18, -1.2, 1.2, 20, Color("#7fe6ff") if ok else Color(1, 1, 1, 0.3), 7, true); touche(q + Vector2(-19 if not vr else -60, -76), nom_touche("croissant")); var un: float = jeu.heros.unisson / 100.0
		if un > 0.0: draw_arc(q, 38, -PI / 2, -PI / 2 + TAU * un, 44, Color("#ffd23a") if un < 1.0 else Color("#ffd23a").lerp(Color.WHITE, 0.5 + 0.5 * sin(t * 8.0)), 6, true)
		if un >= 1.0: ecris(q + Vector2(-80, 66), "UNISSON", 22, OR, HORIZONTAL_ALIGNMENT_CENTER, 160, 8, true)
		if Etat.fait("lumignons"): q.x -= 92 if not vr else 125; var p: float = 1.0 - jeu.heros.ronde / Etat.delai_ronde(); draw_circle(q, 32, Color(ENCRE, 0.9)); draw_arc(q, 30, -PI / 2, -PI / 2 + TAU * p, 36, Color("#ffe08a"), 4, true); touche(q + Vector2(-19, -76), nom_touche("lumignons")); for i in Etat.equipe.size(): var u := q + Vector2(0, -11).rotated(i * TAU / 3) + Vector2(0, 2); draw_circle(u, 10, Color(Lumi.FAMILLES[Lumi.L[Etat.equipe[i]].fam][1], 1.0 if p >= 1.0 else 0.35)); draw_circle(u + Vector2(-3, -3), 3, Color(1, 1, 1, 0.8 if p >= 1.0 else 0.2))
	if Etat.fait("mondes") and jeu.arene.is_empty() and (jeu.avant.monde != 0 or jeu.avant.page_ici(jeu.heros.global_position) != ""): _monde(W)
	if not jeu.proche.is_empty(): var s: String = jeu.proche.txt; var ci := _corps(s, 26, W * 0.6); var l := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, ci).x; var y := H - 210.0; cadre(Rect2(W / 2 - l / 2 - 60, y, l + 120, 58), Color(ENCRE, 0.86), OR, 29, 2); var k2 := touche(Vector2(W / 2 - l / 2 - 44, y + 10), nom_touche("agir")); ecris(Vector2(W / 2 - l / 2 - 44 + k2 + 14, y + 29 + ci * 0.35), s, ci, PAPIER)
	if not jeu.objets.tenu.is_empty() and jeu.proche.is_empty(): var g := aid; aid = "porter" if not jeu.objets.tenu.has("e") and not Etat.essences.is_empty() else "jeter"; _aide(W, H); aid = g
	elif aid_t > 0.0 and jeu.proche.is_empty(): _aide(W, H)
	if jeu.combat.get("id", "") == "ronce" and is_instance_valid(jeu.sylve.ronce): _chef(W, H, jeu.sylve.ronce.pv / jeu.sylve.ronce.pv0, "LA REINE-RONCE", Color("#ff5f8f"))
	if jeu.combat.get("id", "") == "grand_ciseau" and is_instance_valid(jeu.ciel.reliure.chef): _chef(W, H, jeu.ciel.reliure.chef.pv / jeu.ciel.reliure.chef.pv0, "LE GRAND CISEAU", Color("#ffd76a"))
	if jeu.combat.get("id", "") == "la_rature" and is_instance_valid(jeu.blanc.plumes.chef): _chef(W, H, jeu.blanc.plumes.chef.pv / jeu.blanc.plumes.chef.pv0, "LA RATURE", Color("#b08cff"))
	if jeu.combat.get("id", "") == "maree" and is_instance_valid(jeu.cote.abysse.chef): _chef(W, H, jeu.cote.abysse.chef.pv / jeu.cote.abysse.chef.pv0, "LA VIEILLE MARÉE", Color("#7fe0d0"))
	if jeu.combat.get("id", "") == "point" and is_instance_valid(jeu.royaume.siege.chef): var pf: PointFinal = jeu.royaume.siege.chef; _chef(W, H, pf.pv / pf.pv0 if pf.phase < 3 else 1.0 - pf.chute / PointFinal.CHUTE, "LE POINT FINAL" if pf.phase < 3 else "TROIS POINTS : %d SUR 3" % (3 - pf.reste()), Color("#8f7fe8"))
	if jeu.combat.get("id", "") == "sorel" and is_instance_valid(jeu.lune.felure.chef): _chef(W, H, jeu.lune.felure.chef.pv / jeu.lune.felure.chef.pv0, "LE SANS-NOM", Color("#b9a8ff"))
	if jeu.combat.get("id", "") == "commissaire" and is_instance_valid(jeu.bazar.reserve.chef): _chef(W, H, jeu.bazar.reserve.chef.pv / jeu.bazar.reserve.chef.pv0, "LE COMMISSAIRE-PRISEUR", Color("#ff9ad0"))
	if jeu.combat.get("id", "") == "vieux" and is_instance_valid(jeu.steppe.chef): _chef(W, H, jeu.steppe.chef.pv / jeu.steppe.chef.pv0, "VIEUX-TONNERRE", Color("#ffb84a"))
	if jeu.combat.get("id", "") == "roi" and is_instance_valid(jeu.fourneau.roi): _chef(W, H, jeu.fourneau.roi.pv / jeu.fourneau.roi.pv0, "LE ROI-GIVRE", Color("#6fc8ff"))
	if jeu.combat.get("id", "") == "gardien" and is_instance_valid(jeu.gardien): _chef(W, H, jeu.gardien.pv / jeu.gardien.pv0, "LA SENTINELLE", Color("#ff5f8f"))
	if jeu.combat.has("lanterne"): _chef(W, H, jeu.combat.lum / jeu.combat.lum0, "LA LANTERNE", Color("#ffb84a"))
	if jeu.combat.has("duel"): for x in jeu.vivants(): if x is Ennemi and x.genre == "brute": _chef(W, H, x.pv / x.pv0, "LE CAPITAINE MASQUÉ", Color("#ff5f8f"))
	if jeu.atelier.actif: jeu.atelier.dessiner(self, W, H)
	if jeu.combat.has("piliers"): ecris(Vector2(0, H - 60), "Piliers d'encre : %d" % jeu.vivants().filter(func(x: Node3D) -> bool: return x is Ennemi and x.genre == "pilier").size(), 26, PAPIER, HORIZONTAL_ALIGNMENT_CENTER, W, 9, true)
func _chef(W: float, H: float, v: float, nom: String, c: Color) -> void: barre(Rect2(W * 0.5 - 330, H - 74, 660, 22), clampf(v, 0, 1), 0, c, Color(1, 1, 1, 0.3)); ecris(Vector2(0, H - 90), nom, 26, PAPIER, HORIZONTAL_ALIGNMENT_CENTER, W, 9, true)
func _monde(W: float) -> void: # la page est a portee : on peut passer
	var s: String = ("Passer dans l'Avant" if jeu.avant.vers(jeu.avant.page_ici(jeu.heros.global_position)) == 1 else "Passer dans l'Encre") if jeu.avant.monde == 0 else "Revenir en Aurelune"; var n := nom_touche("monde"); var k := maxf(38, f.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 20); var l := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + k + 96; var r := Rect2(W - l - (34.0 if not vr else 110.0), (94 if not vr else 110) + ob_y, l, 50); var c := r.position + Vector2(28, 25); cadre(r, Color(ENCRE, 0.78), Color("#ffe9a8", 0.6 + 0.3 * sin(t * 3.0)), 25, 2)
	draw_circle(c, 15, Color("#fff3cf")); if jeu.avant.monde == 0: draw_polyline(PackedVector2Array([c + Vector2(3, -15), c + Vector2(-3, -5), c + Vector2(4, 3), c + Vector2(-2, 15)]), ENCRE, 3, true)
	touche(r.position + Vector2(52, 6), n); ecris(r.position + Vector2(64 + k, 33), s, 22, PAPIER)
func _film(W: float, H: float) -> void: # bandes noires et sous-titres
	var b := H * 0.105; if not vr: draw_rect(Rect2(0, 0, W, b), Color(0.03, 0.02, 0.07)); draw_rect(Rect2(0, H - b, W, b), Color(0.03, 0.02, 0.07))
	var c: Cinema = jeu.cine; var a := clampf(minf(c.t * 1.6, (float(c.plans[c.k][0]) - c.t) * 2.5), 0, 1); draw_string_outline(f, Vector2(0, H - b * 0.40 if not vr else H * 0.90), c.texte, HORIZONTAL_ALIGNMENT_CENTER, W, 30 if not vr else 40, 8, Color(0.03, 0.02, 0.07, a)); draw_string(f, Vector2(0, H - b * 0.40 if not vr else H * 0.90), c.texte, HORIZONTAL_ALIGNMENT_CENTER, W, 30 if not vr else 40, Color(PAPIER, a))
	if c.demande > 0.0: ecris(Vector2(0, b * 0.65 if not vr else H * 0.94), "Appuie encore pour passer", 22, Color(1, 1, 1, 0.75), HORIZONTAL_ALIGNMENT_CENTER, W - 40.0, 6)
func _aide(W: float, H: float) -> void:
	var L: Array = {"bouger": [["bouger", "avancer"], ["saut", "sauter"], ["agir", "parler, ouvrir"]], "combat": [["coup", "frapper"], ["lourd", "coup lourd"], ["esquive", "esquiver"]], "sceller": [["sceller", "poser l'Essence sur la cible marquée, ou la reprendre"]], "lumignons": [["lumignons", "le grand geste des Lumignons"]], "carnet": [["carnet", "ouvrir le carnet"]], "carte": [["carte", "carte et voyage"]], "monde": [["monde", "changer de monde"]], "potion": [["potion", "boire une Rosée de lune"]], "envol": [["coup", "puis"], ["lourd", "l'ennemi s'envole"]], "tour": [["coup", "deux fois, puis"], ["lourd", "tourbillon"]], "plonge": [["saut", "puis en l'air"], ["lourd", "plongeon"]], "porter": [["coup", "lancer"], ["sceller", "charger d'une Essence"], ["esquive", "poser"]], "jeter": [["coup", "lancer"], ["esquive", "poser"]], "contre": [["coup", "quand le cercle devient doré : contre"]]}.get(aid, []); var l := 40.0
	for q in L: l += maxf(38, f.get_string_size(nom_touche(q[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 20) + f.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 40
	var x := W / 2 - l / 2 + 20; var y := H - (205.0 if not vr else (170.0 if jeu.combat.has("piliers") or jeu.combat.has("lanterne") or jeu.combat.has("duel") else 52.0)); cadre(Rect2(W / 2 - l / 2, y - 9, l, 56), Color(ENCRE, 0.80), Color(0, 0, 0, 0), 28)
	for q in L: x += touche(Vector2(x, y), nom_touche(q[0])) + 10; ecris(Vector2(x, y + 28), q[1], 24, PAPIER); x += f.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 30
func _dialogue(W: float, H: float) -> void:
	var q: Array = lignes[0]; var s: String = q[1].left(int(ecrit)); var l := minf(1120, W - 300); var gr: bool = Etat.reglages.grand; var r := Rect2(W / 2 - l / 2, H - (250 if not gr else 316), l, 176 if not gr else 242)
	if q[0] == "": draw_multiline_string(f, Vector2(W / 2 - 480, H * 0.46), s, HORIZONTAL_ALIGNMENT_CENTER, 960, 36 if not gr else 44, -1, PAPIER); ecris(Vector2(0, H * 0.72), nom_touche("valide") + "  :  suite", 22, Color(1, 1, 1, 0.5), HORIZONTAL_ALIGNMENT_CENTER, W); return
	var c := Color(QUI[q[0]][1]); cadre(Rect2(r.position + Vector2(0, 7), r.size), Color(ENCRE, 0.45), Color(0, 0, 0, 0), 34); cadre(r, PAPIER, c, 34, 5); var x := r.position.x + 48
	if q[0] == "lumi": var ce := r.position + Vector2(62, 62); draw_circle(ce, 112, c); draw_circle(ce, 104, c.lightened(0.62)); carnet.visage(ce - Vector2(0, 3 * absf(sin(t * 9)) * float(ecrit < q[1].length())), jeu.lumi.parle, Lumi.forme(jeu.lumi.parle), 196); draw_arc(ce, 107, 0, TAU, 60, c, 8, true); x += 145
	elif portraits.has(q[0]): var ce := r.position + Vector2(62, 62); draw_circle(ce, 112, c); draw_circle(ce, 104, c.lightened(0.55)); draw_texture_rect(portraits[q[0]], Rect2(ce - Vector2(106, 106 + 3 * absf(sin(t * 9)) * float(ecrit < q[1].length())), Vector2(212, 212)), false); draw_arc(ce, 107, 0, TAU, 60, c, 8, true); x += 145
	var qui: String = QUI[q[0]][0] if q[0] != "lumi" else Lumi.L[jeu.lumi.parle].nom; var ln := fg.get_string_size(qui, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x + 52; cadre(Rect2(x, r.position.y - 27, ln, 50), c, PAPIER, 25, 3); ecris(Vector2(x, r.position.y + 8), qui, 28, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, ln, 0, true); draw_multiline_string(f, Vector2(x + 6, r.position.y + (66 if not gr else 72)), s, HORIZONTAL_ALIGNMENT_LEFT, r.end.x - x - 50, 29 if not gr else 37, -1, ENCRE)
	if ecrit >= q[1].length(): var p := r.end + Vector2(-46, -34 + 4 * sin(t * 6)); draw_colored_polygon(PackedVector2Array([p + Vector2(-13, -9), p + Vector2(13, -9), p + Vector2(0, 9)]), c)
func _menu(W: float, H: float) -> void:
	var e := ecran.get_slice(":", 0); var o := options(); zones = []; var pas := 66.0 if o.size() <= 10 else 60.0; var y := H * 0.36; var x := W / 2 - 230; var l := 460.0
	if e == "titre":
		x = W * 0.09; y = H * 0.50; draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W * 0.55, 0), Vector2(W * 0.30, H), Vector2(0, H)]), PackedColorArray([Color(ENCRE, 0.72), Color(ENCRE, 0.0), Color(ENCRE, 0.0), Color(ENCRE, 0.82)]))
		ecris(Vector2(W * 0.085, H * 0.29), "AURELUNE", 124, PAPIER, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, true); var ll := fg.get_string_size("AURELUNE", HORIZONTAL_ALIGNMENT_LEFT, -1, 124).x; draw_line(Vector2(W * 0.09, H * 0.32), Vector2(W * 0.09 + ll, H * 0.32), OR, 4); ecris(Vector2(W * 0.09, H * 0.375), "Le Royaume des Essences", 40, OR, HORIZONTAL_ALIGNMENT_LEFT, -1, 12); ecris(Vector2(W * 0.09, H - 30), "Version " + str(ProjectSettings.get_setting("application/config/version")), 20, Color(1, 1, 1, 0.7), HORIZONTAL_ALIGNMENT_LEFT, -1, 5)
	else:
		draw_rect(Rect2(0, 0, W, H), Color(ENCRE, 0.45)); var ti: String = {"depart": "NOUVELLE PARTIE", "avis": "ATTENTION", "pause": "PAUSE", "reglages": "RÉGLAGES", "commandes": "COMMANDES", "coups": "COUPS ET RÉACTIONS", "batir": "AUBECLAIRE", "batailles": "BATAILLES", "fin": "FIN DU CHAPITRE 1", "fin2": "FIN DU CHAPITRE 2", "fin3": "FIN DU CHAPITRE 3", "fin4": "FIN DU CHAPITRE 4", "fin5": "FIN DE L'HISTOIRE", "fin7": "À SUIVRE..."}[e]; var hp := 150.0 + o.size() * pas
		if e == "commandes": hp = 830
		elif e == "coups": hp = 760
		elif e == "avis": hp = 430
		elif e == "depart": hp = 240.0 + o.size() * pas
		elif e == "batailles": hp = 230.0 + o.size() * 66
		elif e == "batir": hp = 400.0 if not Royaume.L.has(ecran.get_slice(":", 1)) else 350.0 + o.size() * 66
		elif e in ["fin", "fin2", "fin3", "fin4", "fin5", "fin7"]: hp = 430 if not e in ["fin3", "fin4", "fin5", "fin7"] else 540
		var pl := 620.0 if e != "commandes" else 1000.0; if e == "batir" and Royaume.L.has(ecran.get_slice(":", 1)): pl = 760.0
		if e == "coups": pl = 1500.0
		if e == "batailles": pl = 760.0; x = W / 2 - 270; l = 540.0
		var r := Rect2(W / 2 - pl / 2, H / 2 - hp / 2, pl, hp); cadre(r, Color(PAPIER, 0.97), OR, 36, 5); ruban(r.position.y - 34, ti, 42, 1.0); y = r.end.y - 30 - o.size() * pas
		if e == "commandes":
			var K := ["bouger", "saut", "coup", "lourd", "esquive", "sceller", "changer", "croissant", "lumignons", "agir", "carnet", "carte", "monde", "potion"]; var D := ["Se déplacer", "Sauter", "Frapper : trois coups qui s'enchaînent", "Coup lourd : lent, repousse", "Esquiver : au dernier moment, elle est parfaite", "Poser l'Essence sur la cible marquée", "Changer d'Essence ; garder appuyé : la roue", "Croissant d'aube (magie)", "Ronde des Lumignons (soin)", "Parler, ouvrir, lire une Essence", "Carnet : sac, équipement, évolution", "Carte et voyage", "Changer de monde, près d'une page de pierre", "Boire une Rosée de lune"]
			for i in K.size(): touche(Vector2(r.position.x + 60, r.position.y + 40 + i * (45 if not vr else 42)), nom_touche(K[i])); ecris(Vector2(r.position.x + 270, r.position.y + 68 + i * (45 if not vr else 42)), D[i], 25, ENCRE)
			if vr and not Etat.reglages.vr_pad: ecris(Vector2(r.position.x + 60, r.position.y + 646), "Tu peux aussi donner de vrais coups d'épée avec la main droite.", 22, Color("#c8582e"))
		elif e == "depart": ecris(Vector2(r.position.x, r.position.y + 84), "Comment veux-tu te battre ?", 30, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, pl, 0, true); ecris(Vector2(r.position.x, r.position.y + 128), ["Des combats doux, pour profiter de l'histoire.", "L'aventure telle qu'elle a été écrite.", "Pour les joueurs aguerris : ça pique !", ""][mini(choix, 3)], 23, Color("#c8582e"), HORIZONTAL_ALIGNMENT_CENTER, pl); ecris(Vector2(r.position.x, r.position.y + 162), "Tu pourras changer d'avis dans les Réglages.", 20, Color(ENCRE, 0.7), HORIZONTAL_ALIGNMENT_CENTER, pl)
		elif e == "reglages": var k: String = o[mini(choix, o.size() - 1)][0].get_slice(" :", 0); var s: String = {"Combats": ["Les coups font moins mal, et portent plus fort.", "L'aventure telle qu'elle a été écrite.", "Les coups font plus mal, et les monstres résistent."][Etat.dur()], "Textes": "La taille des dialogues, des messages et de l'objectif."}.get(k, ""); ecris(Vector2(r.position.x, r.position.y + 74), s, 22, Color("#c8582e"), HORIZONTAL_ALIGNMENT_CENTER, pl)
		elif e == "coups":
			var A: String = nom_touche("coup"); var B: String = nom_touche("lourd"); var K := [["Envol", A + ", " + B, "soulève un ennemi léger"], ["Tourbillon", A + ", " + A + ", " + B, "frappe tout autour de Haru"], ["Plongeon", nom_touche("saut") + ", " + B, "retombe en onde de choc"], ["Estoc", nom_touche("esquive") + ", " + A, "transperce en sortie d'esquive"], ["Contre", "cercle doré : " + A, "arrête le coup et sonne l'ennemi"], ["Unisson", "jauge pleine : " + nom_touche("croissant"), "attaque à deux avec Nilwen"]]
			for i in K.size(): var p := r.position + Vector2(46, 76 + i * 92); ecris(p, K[i][0], 29, Color("#c8582e"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); ecris(p + Vector2(170, 0), K[i][1], 23, ENCRE); ecris(p + Vector2(0, 34), K[i][2], 23, Color(ENCRE, 0.8))
			draw_line(r.position + Vector2(690, 56), r.position + Vector2(690, 610), Color(ENCRE, 0.2), 2); ecris(r.position + Vector2(720, 76), "Deux Essences sur un même ennemi", 25, Color("#c8582e"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); ecris(r.position + Vector2(1330, 76), "%d sur %d" % [Ennemi.REACTIONS.keys().filter(func(q: String) -> bool: return Etat.fait("re_" + q)).size(), Ennemi.REACTIONS.size()], 23, ENCRE); var i := 0
			for k: String in Ennemi.REACTIONS: var su := Etat.fait("re_" + k); var p := r.position + Vector2(744, 106 + i * 37); i += 1; glyphe(p, k.get_slice("+", 0), 17, su); glyphe(p + Vector2(44, 0), k.get_slice("+", 1), 17, su); ecris(p + Vector2(88, 9), Ennemi.REACTIONS[k] if su else "à découvrir", 26, ENCRE if su else Color(ENCRE, 0.45)); if su: ecris(p + Vector2(336, 8), Ennemi.EFFETS[k], 21, Color(ENCRE, 0.8))
		elif e == "batailles": jeu.royaume.dessiner_batailles(self, r)
		elif e == "batir" and Royaume.L.has(ecran.get_slice(":", 1)): jeu.royaume.dessiner(self, ecran.get_slice(":", 1), r)
		elif e == "batir": var n := ecran.get_slice(":", 1); ecris(Vector2(r.position.x, r.position.y + 100), jeu.BATIS[n].nom, 40, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, pl, 0, true); ecris(Vector2(r.position.x, r.position.y + 150), "Pour toujours : " + jeu.BATIS[n].effet, 28, Color("#2f8a5a"), HORIZONTAL_ALIGNMENT_CENTER, pl); ecris(Vector2(r.position.x, r.position.y + 198), "Tu as %d éclats de lune" % Etat.eclats, 26, Color("#c8582e") if Etat.eclats < jeu.BATIS[n].prix else ENCRE, HORIZONTAL_ALIGNMENT_CENTER, pl)
		elif e == "avis": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), avis, HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "fin": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), "La fêlure de la lune s'est refermée d'un doigt.\n\nMais quelqu'un, là-haut, cherche son nom.\n\nUn pont mène à la forêt de Sylve, à l'ouest d'Aubeclaire.", HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "fin2": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), "L'Arbre-Mère a rouvert les yeux.\n\nDeux pages recousues, et une voix qui hésite.\n\nMerci d'avoir joué ! Suite : les mines des nains.", HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "fin3": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), "Le Grand Fourneau ronfle, et Braseval dégèle.\n\nL'Avant t'est ouvert : trois pages de pierre t'attendent.\n\nMerci d'avoir joué ! Suite : le grand bazar des gobelins.", HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "fin4": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), "Le Bazar a retrouvé ses noms, et Pik a commencé à payer.\n\nTrois pages noires sont sorties de terre : six noms t'attendent dans l'Encre.\n\nMerci d'avoir joué ! Suite : la lune fêlée.", HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "fin5": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), "La lune est refermée, et Sorel a son nom.\n\nLa porte reste ouverte dans les deux sens : failles, quêtes, noms perdus, tout Aurelune t'attend encore.\n\nMerci d'avoir joué !", HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "fin7": draw_multiline_string(f, Vector2(r.position.x + 50, r.position.y + 90), "Aubeclaire a une couronne, et sept jours pour se la passer.\n\nUne histoire continue tant que quelqu'un a envie de la raconter.\n\nMerci d'avoir joué...", HORIZONTAL_ALIGNMENT_CENTER, pl - 100, 28, -1, ENCRE)
		elif e == "pause" and vr: ecris(Vector2(r.position.x, r.end.y - 8), "%d images par seconde" % Engine.get_frames_per_second(), 18, ENCRE, HORIZONTAL_ALIGNMENT_CENTER, pl)
	for i in o.size(): var z := Rect2(x, y + i * pas, l, pas - 10); zones.append(z); var s := i == choix; cadre(z, Color("#ff5b3e") if s else Color(ENCRE, 0.82 if e == "titre" else 0.9), PAPIER if s else Color(OR, 0.55), 28, 3 if s else 2); ecris(z.position + Vector2(0, 38), o[i][0], 27, Color.WHITE if s else PAPIER, HORIZONTAL_ALIGNMENT_CENTER, l, 0, s)
