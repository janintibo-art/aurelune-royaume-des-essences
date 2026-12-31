class_name Carnet extends RefCounted
# Le carnet de Haru : sac, equipement, evolution, carte. Et les etablis : forge, cuisine, boutique.
const ONGLETS := [["sac", "Sac"], ["equip", "Équipement"], ["arbre", "Évolution"], ["lumi", "Lumignons"], ["quetes", "Quêtes"], ["carte", "Carte"]]; const N := 6
const L := 1360.0; const H := 740.0
var h: Hud; var jeu; var dessins: Texture2D = load("res://images/objets.svg"); var plan: Texture2D = load("res://images/carte.png"); var plan8: Texture2D = load("res://images/carte_cote.png") if ResourceLoader.exists("res://images/carte_cote.png") else plan; var plan10: Texture2D = load("res://images/carte_ciel.png") if ResourceLoader.exists("res://images/carte_ciel.png") else plan; var plan12: Texture2D = load("res://images/carte_blanc.png") if ResourceLoader.exists("res://images/carte_blanc.png") else plan; var plan11: Texture2D = load("res://images/carte_livre.png") if ResourceLoader.exists("res://images/carte_livre.png") else plan; var plan9: Texture2D = load("res://images/carte_abysse.png") if ResourceLoader.exists("res://images/carte_abysse.png") else plan; var plan3: Texture2D = load("res://images/carte_mines.png") if ResourceLoader.exists("res://images/carte_mines.png") else null; var plan4: Texture2D = load("res://images/carte_fourneau.png") if ResourceLoader.exists("res://images/carte_fourneau.png") else null; var plan2: Texture2D = load("res://images/carte_racines.png") if ResourceLoader.exists("res://images/carte_racines.png") else plan; var plan5: Texture2D = load("res://images/carte_reserve.png") if ResourceLoader.exists("res://images/carte_reserve.png") else plan; var plan6: Texture2D = _plan("carte_lune"); var plan7: Texture2D = _plan("carte_felure"); var plan13: Texture2D = _plan("carte_plumes"); var plan14: Texture2D = _plan("carte_temples"); var dit := ""; var dit_t := 0.0; var sur := false; var centre := Vector2(-59, -29); var suit := true
static func _plan(n: String) -> Texture2D: return load("res://images/%s.png" % n) if ResourceLoader.exists("res://images/%s.png" % n) else null
static func est(e: String) -> bool: return e.begins_with("carnet:") or e.begins_with("etabli:")
func o() -> Vector2: return Vector2(h.size.x / 2 - L / 2, h.size.y / 2 - H / 2 + 22)
func recettes() -> Array: return Butin.RECETTES[page()].filter(func(r: Dictionary) -> bool: return not r.has("si") or Etat.fait(r.si))
func page() -> String: return h.ecran.get_slice(":", 1)
func dire(s: String, bon := true) -> void: dit = s; dit_t = 3.0; Sons.jouer("resolu" if bon else "non", jeu.heros.global_position, 0.6)
func rang_page() -> int:
	for i in N: if ONGLETS[i][0] == page(): return i
	return 0
func debut() -> int: # premiere case utile, apres les onglets
	suit = page() != "carte"; main = false
	if page() == "carte": # la carte s'ouvre sur Haru, la pierre la plus proche choisie
		var h2: Vector3 = jeu.heros.global_position; centre = _borner(Vector2(h2.x, h2.z)); var L := cases(); var b := mini(N, L.size() - 1); var bd := 1e9
		for i in range(N, L.size()): var d: float = Butin.PIERRES[L[i][4]].p.distance_to(h2); if d < bd: bd = d; b = i
		return b if L.size() > N else rang_page()
	var c := cases(); if h.ecran.begins_with("etabli:"): return 0
	for i in c.size(): if c[i][3] == "pierre" and Etat.fait("pierre_" + c[i][4]) and Vector2(jeu.heros.global_position.x - Butin.PIERRES[c[i][4]].p.x, jeu.heros.global_position.z - Butin.PIERRES[c[i][4]].p.z).length() < 6.0: return i
	return N if c.size() > N else rang_page()
var main := false; var curseur := Vector2.ZERO; var elan := Vector2.ZERO; var bute := 0.0 # le viseur que le stick promene sur la carte
func glisser(v: Vector2, dt: float) -> void: # la carte glisse en douceur ; une pierre de lune proche se choisit toute seule
	var pousse := v.length() > 0.15
	if not main:
		if not pousse: return
		main = true; elan = Vector2.ZERO; bute = 0.0; var s: Array = cases()[clampi(h.choix, 0, cases().size() - 1)]; curseur = Vector2(Butin.PIERRES[s[4]].p.x, Butin.PIERRES[s[4]].p.z) if suit and s[3] == "pierre" else centre
	var pres := _pierre(9.0) >= 0; var f := clampf((v.length() - 0.15) / 0.85, 0.0, 1.0)
	elan = elan.lerp(v.normalized() * pow(f, 1.4) * (34.0 if pres else 52.0), 1 - exp(-9.0 * dt)) if pousse else elan.lerp(Vector2.ZERO, 1 - exp(-14.0 * dt))
	var R := _feuille_r(curseur.x).grow(-4.0); var q := curseur + elan * dt; curseur = q.clamp(R.position, R.end); suit = false
	if absf(v.x) > 0.6 and signf(q.x - curseur.x) == signf(v.x) and q.x != curseur.x: bute += dt # au bord, on insiste : la feuille d'a cote
	else: bute = 0.0
	if bute > 0.45:
		bute = -0.35; var n := _voisine(signf(v.x))
		if n != "": curseur = Vector2(Butin.PIERRES[n].p.x, Butin.PIERRES[n].p.z); centre = _borner(curseur); elan = Vector2.ZERO; Sons.jouer("mot", jeu.heros.global_position, 0.5)
	var i := _pierre(13.0); var k := i if i >= 0 else rang_page()
	if k != h.choix:
		h.choix = k; if i >= 0: Sons.jouer("nav", jeu.heros.global_position, 0.5)
func _pierre(l: float) -> int: # la pierre sous le viseur
	var c := cases(); var m := -1
	for i in range(N, c.size()): var w: Vector3 = Butin.PIERRES[c[i][4]].p; var d := curseur.distance_to(Vector2(w.x, w.z)); if d < l: l = d; m = i
	return m
func _voisine(s: float) -> String: # la premiere pierre connue d'une autre feuille, de ce cote
	var m := ""; var b := 1e9
	for id: String in Butin.PIERRES: var x: float = Butin.PIERRES[id].p.x; if feuille(x) != feuille(centre.x) and (x - centre.x) * s > 0.0 and absf(x - centre.x) < b and Etat.fait("vu_%d" % Butin.region(Butin.PIERRES[id].p)): b = absf(x - centre.x); m = id
	return m
func vers(d: Vector2) -> void: # la case la plus proche dans cette direction
	var c := cases(); var de: Vector2 = c[clampi(h.choix, 0, c.size() - 1)][2].get_center() if not main else lieu(Vector3(curseur.x, 0, curseur.y)); var b := 1e9; var m := -1
	for i in c.size():
		var q: Vector2 = c[i][2].get_center() - de; var av := q.dot(d); var co := absf(q.dot(d.orthogonal()))
		if av > 8.0 and av + co * 2.2 < b: b = av + co * 2.2; m = i
	if m >= 0: h.choix = m; suit = true; main = false; Sons.jouer("nav", jeu.heros.global_position, 0.5)
func tourner(n: int) -> void:
	if h.ecran.begins_with("carnet:"): aller(ONGLETS[posmod(rang_page() + n, N)][0])
func aller(p: String) -> void: h.ouvrir("carnet:" + p); h.choix = debut(); Sons.jouer("mot", jeu.heros.global_position, 0.5)
func cases() -> Array: # [nom, action, place, genre, id]
	var c := []; var p := o()
	if h.ecran.begins_with("etabli:"):
		var ou := page(); var R := recettes()
		for i in R.size(): c.append([_nom_recette(R[i]), _fabriquer.bind(R[i]), Rect2(p + Vector2(46, 96 + i * 80), Vector2(640, 70)), "recette", i])
		c.append(["Partir", jeu.fermer, Rect2(p + Vector2(46, H - 78), Vector2(240, 50)), "bouton", ""]); return c
	for i in N: c.append([ONGLETS[i][1], aller.bind(ONGLETS[i][0]), Rect2(p + Vector2(44 + i * 214, -30), Vector2(205, 58)), "onglet", ONGLETS[i][0]])
	match page():
		"sac":
			var n := 0
			for id: String in Butin.ORDRE:
				if Etat.a(id) < 1 or Butin.OBJETS[id].genre in Butin.PRISES: continue
				c.append([Butin.OBJETS[id].nom, utiliser.bind(id), Rect2(p + Vector2(50 + (n % 6) * 122, 96 + (n / 6) * 122), Vector2(112, 112)), "objet", id]); n += 1
		"equip":
			for g in 3:
				var n := 0; var nb: int = Butin.ORDRE.filter(func(id: String) -> bool: return Etat.a(id) > 0 and Butin.OBJETS[id].genre == Butin.PRISES[g]).size(); var pa := minf(66.0 if g == 2 else 100.0, 606.0 / maxi(nb, 1))
				for id: String in Butin.ORDRE:
					if Etat.a(id) < 1 or Butin.OBJETS[id].genre != Butin.PRISES[g]: continue
					c.append([Butin.OBJETS[id].nom, _porter.bind(id), Rect2(p + Vector2(180 + n * pa, 100 + g * 152), Vector2.ONE * (pa - 5.0)), "objet", id]); n += 1
		"arbre":
			for id: String in Butin.ARBRE:
				var q: Dictionary = Butin.ARBRE[id]; if int(q.l) / 5 == feuillet: c.append([q.nom, _ecrire.bind(id), Rect2(p + Vector2(80 + q.b * 196, 126 + (int(q.l) % 5) * 112), Vector2(88, 88)), "page", id])
			c.append(["Second feuillet : maîtrises" if feuillet == 0 else "Premier feuillet", _feuilleter, Rect2(p + Vector2(910, H - 142), Vector2(400, 50)), "bouton", ""])
			c.append(["Tout redistribuer" if not sur else "Vraiment tout effacer ?", _oublier, Rect2(p + Vector2(910, H - 82), Vector2(400, 50)), "bouton", ""])
		"lumi":
			if Etat.fait("lumignons"):
				for i in 3: c.append([Lumi.L[Etat.equipe[i]].nom, _placer.bind(i), Rect2(p + Vector2(46 + i * 148, 84), Vector2(138, 138)), "place", Etat.equipe[i]])
				var ks: Array = Lumi.L.keys(); for i in ks.size(): c.append([Lumi.L[ks[i]].nom if Etat.lums.has(ks[i]) else "?", _choisir.bind(ks[i]), Rect2(p + Vector2(46 + (i / 3) * 80, 292 + (i % 3) * 102), Vector2(74, 74)), "lumi", ks[i]])
		"quetes":
			var tout := liste(); var pages := maxi(1, ceili(tout.size() / float(PAR_PAGE))); qpage = clampi(qpage, 0, pages - 1); var li := tout.slice(qpage * PAR_PAGE, (qpage + 1) * PAR_PAGE); var pas := 57.0 if tout.size() <= 9 else 44.0
			for id: String in li: c.append([Quetes.L[id].titre, _suivre.bind(id), Rect2(p + Vector2(46, 92 + (c.size() - N) * pas), Vector2(700, pas - 6)), "quete", id])
			c.append([("Quêtes terminées (%d)" % _nombre(2)) if not finies else ("Quêtes en cours (%d)" % _nombre(1)), _finies, Rect2(p + Vector2(46, H - 76), Vector2(400, 50)), "bouton", ""])
			if pages > 1: c.append(["Page %d sur %d" % [qpage + 1, pages], _qtourner, Rect2(p + Vector2(466, H - 76), Vector2(280, 50)), "bouton", ""])
		"carte":
			for id: String in Butin.PIERRES: var q: Vector3 = Butin.PIERRES[id].p; if Etat.fait("vu_%d" % Butin.region(q)): c.append([Butin.PIERRES[id].nom, _partir.bind(id), Rect2(lieu(q) - Vector2(27, 27), Vector2(54, 54)), "pierre", id])
	return c
const PAR_PAGE := 12; var finies := false; var qpage := 0
func _nombre(e: int) -> int: return Quetes.L.keys().filter(func(id: String) -> bool: return jeu.quetes.etat(id) == e).size()
func _finies() -> void: finies = not finies; qpage = 0; h.choix = cases().size() - 1; Sons.jouer("mot", jeu.heros.global_position, 0.5); if cases()[h.choix][0].begins_with("Page"): h.choix -= 1
func _qtourner() -> void: var n := maxi(1, ceili(liste().size() / float(PAR_PAGE))); qpage = (qpage + 1) % n; h.choix = cases().size() - 1; Sons.jouer("mot", jeu.heros.global_position, 0.5)
func liste() -> Array: # celles en cours, ou les finies : toutes, page par page
	var L := []
	for id: String in Quetes.L: if jeu.quetes.etat(id) == (2 if finies else 1): L.append(id)
	return L
func _suivre(id: String) -> void:
	if jeu.quetes.etat(id) == 2: dire("Cette quête est terminée.", false); return
	jeu.quetes.suivre(id); dire("Tu suis cette quête : la boussole t'y mène." if jeu.quetes.suivie == id else "Tu reprends l'histoire principale."); jeu.garder()
# la carte : nord en haut. ECH points par metre. Le donjon a la sienne.
const ECH := 5.0; const MONDE := Rect2(-176, -142, 472, 226); const DONJON := Rect2(-468, -66, 96, 108); const MINES := Rect2(-660, -50, 164, 106); const FOURNEAU := Rect2(-802, -66, 96, 108); const RESERVE := Rect2(-960, -104, 98, 160); const LUNE := Rect2(300, -110, 140, 170); const FELURE := Rect2(-1132, -104, 124, 160); const COTE := Rect2(480, -110, 160, 174); const ABYSSE := Rect2(-1310, -104, 120, 160); const BLANC := Rect2(890, -60, 145, 136); const CIEL := Rect2(660, -88, 140, 162); const LIVRE := Rect2(-1470, -104, 120, 160); const PLUMES := Rect2(-1640, -104, 120, 160); const TEMPLES := Rect2(-1808, -62, 132, 110)
static func feuille(x: float) -> int: return 11 if x > 880.0 else 9 if x > 650.0 else 7 if x > 460.0 else 5 if x > 298.0 else 0 if x > -300.0 else (1 if x > -484.0 else (2 if x > -684.0 else (3 if x > -830.0 else (4 if x > -985.0 else (6 if x > -1150.0 else (8 if x > -1330.0 else (10 if x > -1490.0 else 12 if x > -1650.0 else 13)))))))
func plan_r() -> Rect2: return Rect2(o() + Vector2(40, 48), Vector2(1280, 500))
func lieu(p: Vector3) -> Vector2: return plan_r().get_center() + (Vector2(p.x, p.z) - centre) * ECH
func dedans(m: Vector2, b := 14.0) -> bool: return plan_r().grow(-b).has_point(m)
func _feuille_r(x: float) -> Rect2: return [MONDE, DONJON, MINES, FOURNEAU, RESERVE, LUNE, FELURE, COTE, ABYSSE, CIEL, LIVRE, BLANC, PLUMES, TEMPLES][feuille(x)]
func _borner(c: Vector2) -> Vector2: # on ne sort pas de la feuille
	var R := _feuille_r(c.x); var d := plan_r().size / ECH / 2; var a := R.position + d; var b := R.end - d
	return Vector2(clampf(c.x, a.x, b.x) if a.x < b.x else R.get_center().x, clampf(c.y, a.y, b.y) if a.y < b.y else R.get_center().y)
# ---------------- actions
func utiliser(id: String) -> void:
	if Butin.OBJETS[id].genre != "soin": dire(Butin.OBJETS[id].effet, false); return
	if jeu.consommer(id): dire("%s : ça va mieux !" % Butin.OBJETS[id].nom)
	else: dire("Tu n'en as pas besoin pour l'instant.", false)
func _porter(id: String) -> void: var avant: String = Etat.equip.charme; Etat.equiper(id); jeu.heros.habiller(); dire("%s : retiré." % Butin.OBJETS[id].nom if id == avant else "%s : équipé." % Butin.OBJETS[id].nom); jeu.garder()
var feuillet := 0
func _feuilleter() -> void: feuillet = 1 - feuillet; Sons.jouer("nav", jeu.heros.global_position, 0.6)
func _ecrire(id: String) -> void:
	var q: Dictionary = Butin.ARBRE[id]; sur = false
	if Etat.apprendre(id): dire("%s, rang %d : c'est écrit !" % [q.nom, Etat.rang(id)]); Sons.jouer("apprendre", jeu.heros.global_position, 0.7); jeu.garder()
	elif Etat.rang(id) >= int(q.max): dire("Cette page est déjà complète.", false)
	elif not Etat.ouvert(id): dire(_avant(id), false)
	else: dire("Il te faut %d page%s blanche%s." % [Etat.prix_page(id), "s" if Etat.prix_page(id) > 1 else "", "s" if Etat.prix_page(id) > 1 else ""], false)
func _oublier() -> void:
	if Etat.depense() == 0: dire("Rien à redistribuer.", false); return
	if not sur: sur = true; dit = "Appuie encore pour reprendre toutes tes pages."; dit_t = 4.0; return
	sur = false; Etat.oublier(); dire("Toutes tes pages sont de nouveau blanches."); jeu.garder()
func _placer(i: int) -> void: jeu.lumi.place = i; dire("Choisis maintenant qui prendra la place de %s." % Lumi.L[Etat.equipe[i]].nom)
func _choisir(id: String) -> void:
	if not Etat.lums.has(id): dire("Tu ne l'as pas encore trouvé." if _connu(id) else "Tu n'es encore jamais passé par là.", false); return
	var la: bool = id in Etat.equipe; dire(jeu.lumi.choisir(id), not la)
func _connu(id: String) -> bool: return not Nid.L.has(id) or Etat.fait("vu_%d" % Butin.region(Vector3(Nid.L[id].p.x, 0, Nid.L[id].p.y)))
func _partir(id: String) -> void:
	if not Etat.fait("pierre_" + id): dire("Cette pierre dort encore. Approche-t'en une fois.", false); return
	var non: String = jeu.pas_voyage()
	if non != "": dire(non, false); return
	jeu.voyager(id)
func _nom_recette(r: Dictionary) -> String: return "Affûter : " + Butin.OBJETS[Etat.equip.arme].nom if r.has("id") else (("Éclats de lune x%d" % int(r.n) if int(r.get("n", 1)) > 1 else "Éclat de lune") if r.donne == "eclats" else Butin.OBJETS[r.donne].nom)
func _prix(r: Dictionary) -> Dictionary: return Etat.prix_affut(Etat.equip.arme) if r.has("id") else r.prix
func _fini(r: Dictionary) -> bool: return Etat.prix_affut(Etat.equip.arme).is_empty() if r.has("id") else (r.get("unique", false) and Etat.a(r.donne) > 0)
func _fabriquer(r: Dictionary) -> void:
	if _fini(r): dire("Déjà au plus tranchant." if r.has("id") else "Tu l'as déjà.", false); return
	var p := _prix(r); if not Etat.peut(p): dire("Il te manque des matières." if not p.has("eclats") or p.size() > 1 else "Il te manque des éclats de lune.", false); return
	Etat.payer(p)
	if r.has("id"): Etat.affut[Etat.equip.arme] = int(Etat.affut.get(Etat.equip.arme, 0)) + 1; dire("%s +%d !" % [Butin.OBJETS[Etat.equip.arme].nom, Etat.affut[Etat.equip.arme]])
	else:
		Etat.ajouter(r.donne, int(r.get("n", 1)))
		if r.donne != "eclats" and Butin.OBJETS[r.donne].genre in Butin.PRISES:
			if Etat.equip[Butin.OBJETS[r.donne].genre] != r.donne: Etat.equiper(r.donne)
			jeu.heros.habiller(); dire("%s : à toi, et déjà sur toi !" % Butin.OBJETS[r.donne].nom)
		else: dire("%s : c'est fait." % _nom_recette(r))
	Sons.jouer("clang" if page() == "forge" else "coffre", jeu.heros.global_position, 0.6); Etat.change.emit(); jeu.garder()
# ---------------- dessin
func icone(p: Vector2, id: String, t: float, a := 1.0) -> void:
	if id == "eclats": h.losange(p, t * 0.36, a); return
	var i := Butin.ORDRE.find(id); h.draw_texture_rect_region(dessins, Rect2(p - Vector2(t, t) / 2, Vector2(t, t)), Rect2((i % 6) * 128, (i / 6) * 128, 128, 128), Color(1, 1, 1, a))
func texte(p: Vector2, s: String, l: float, g: int, c: Color) -> float: h.draw_multiline_string(h.f, p + Vector2(0, g), s, HORIZONTAL_ALIGNMENT_LEFT, l, g, -1, c); return h.f.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, l, g).y
func dessiner(dt: float) -> void:
	dit_t -= dt; if dit_t <= 0.0: sur = false
	var P := Hud.PAPIER; var E := Hud.ENCRE; var p := o(); var c := cases(); var et := h.ecran.begins_with("etabli:"); h.choix = clampi(h.choix, 0, c.size() - 1); var s: Array = c[h.choix]; h.zones = []
	h.draw_rect(Rect2(Vector2.ZERO, h.size), Color(E, 0.55)); h.cadre(Rect2(p + Vector2(0, 10), Vector2(L, H)), Color(E, 0.5), Color(0, 0, 0, 0), 36); h.cadre(Rect2(p, Vector2(L, H)), P, Hud.OR, 36, 5)
	for i in c.size(): h.zones.append(c[i][2] if c[i][3] != "pierre" or dedans(c[i][2].get_center()) else Rect2())
	if et: h.ruban(p.y - 34, Butin.LIEUX[page()][0], 38, 1.0)
	else:
		for i in N: var z: Rect2 = c[i][2]; var ici: bool = c[i][4] == page(); h.cadre(z, Color("#ff5b3e") if ici else E, P if i == h.choix else Hud.OR, 26, 4 if i == h.choix else 2); h.ecris(z.position + Vector2(0, 39), c[i][0], 26, Color.WHITE if ici else P, HORIZONTAL_ALIGNMENT_CENTER, z.size.x, 0, ici)
		if Etat.a_ecrire(): var q: Vector2 = c[2][2].end - Vector2(24, 52); h.draw_circle(q, 18, Hud.OR); h.ecris(q + Vector2(-20, 8), str(Etat.points()), 22, E, HORIZONTAL_ALIGNMENT_CENTER, 40, 0, true)
	if not page() in ["carte", "quetes", "lumi"]: h.losange(p + Vector2(L - 118, 54 if not et else 44), 17); h.ecris(p + Vector2(L - 94, 63 if not et else 53), str(Etat.eclats), 27, E, HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true)
	match page() if not et else "etabli":
		"sac": _sac(p, c, s)
		"equip": _equip(p, c, s)
		"arbre": _arbre(p, c, s)
		"lumi": _lumi(p, c, s)
		"quetes": _quetes(p, c, s)
		"carte": _carte(p, c, s)
		"etabli": _etabli(p, c, s)
	if dit_t > 0.0: var l: float = h.f.get_string_size(dit, HORIZONTAL_ALIGNMENT_LEFT, -1, 25).x + 70; var q := Rect2(h.size.x / 2 - l / 2, p.y + H - 30, l, 52); h.cadre(q, E, Hud.OR, 26, 3); h.ecris(q.position + Vector2(0, 35), dit, 25, P, HORIZONTAL_ALIGNMENT_CENTER, l)
	elif not et: # aide des touches
		var y := p.y + H + 12; var x := h.size.x / 2 - 260; x += h.touche(Vector2(x, y), h.nom_touche("changer")) + 6; x += h.touche(Vector2(x, y), h.nom_touche("sceller")) + 10; h.ecris(Vector2(x, y + 27), "changer de page", 21, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, -1, 6); x += 210; x += h.touche(Vector2(x, y), h.nom_touche("retour")) + 10; h.ecris(Vector2(x, y + 27), "fermer", 21, Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT, -1, 6)
func _case(z: Rect2, id: String, choisi: bool, porte: bool) -> void:
	h.cadre(z, Color("#ffe9b8") if not choisi else Color("#fff"), Color("#ff5b3e") if choisi else (Color("#4fc98a") if porte else Color("#d9c08a")), 20, 5 if choisi or porte else 2); icone(z.get_center() - Vector2(0, 4), id, z.size.x * 0.72)
	if Etat.a(id) > 1 or Butin.OBJETS[id].genre in ["soin", "matiere"]: h.ecris(z.position + Vector2(0, z.size.y - 10), "x%d" % Etat.a(id), 23, Hud.PAPIER, HORIZONTAL_ALIGNMENT_RIGHT, z.size.x - 12, 8, true)
	if int(Etat.affut.get(id, 0)) > 0: h.ecris(z.position + Vector2(12, 28), "+%d" % Etat.affut[id], 23, Hud.PAPIER, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, true)
	if porte: h.draw_circle(z.position + Vector2(z.size.x - 18, 18), 13, Color("#4fc98a")); h.draw_polyline(PackedVector2Array([z.position + Vector2(z.size.x - 24, 18), z.position + Vector2(z.size.x - 19, 23), z.position + Vector2(z.size.x - 11, 12)]), Color.WHITE, 4, true)
func _fiche(r: Rect2, id: String, action := "") -> void:
	h.cadre(r, Color("#fdeecb"), Color("#d9c08a"), 26, 2); var q: Dictionary = Butin.OBJETS[id]; icone(r.position + Vector2(r.size.x / 2, 100), id, 150); h.ecris(r.position + Vector2(0, 212), q.nom, 32, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 0, true); h.ecris(r.position + Vector2(0, 244), Butin.GENRES[q.genre], 21, Color("#b8703c"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	var y := 262.0; y += texte(r.position + Vector2(34, y), q.desc, r.size.x - 68, 23, Color(Hud.ENCRE, 0.75)) + 12; y += texte(r.position + Vector2(34, y), q.effet, r.size.x - 68, 25, Color("#2f8a5a")) + 8
	if q.genre == "arme": h.ecris(r.position + Vector2(34, y + 26), "+%d en force" % Etat.force_arme(id), 25, Color("#c8582e"))
	if q.genre == "tenue" and q.vie > 0: h.ecris(r.position + Vector2(34, y + 26), "+%d points de vie" % q.vie, 25, Color("#c8582e"))
	if action != "": var l := h.touche(r.position + Vector2(34, r.size.y - 58), h.nom_touche("valide")); h.ecris(r.position + Vector2(34 + l + 14, r.size.y - 31), action, 25, Hud.ENCRE)
func _sac(p: Vector2, c: Array, s: Array) -> void:
	for i in range(N, c.size()): _case(c[i][2], c[i][4], i == h.choix, false)
	if c.size() == N: texte(p + Vector2(60, 130), "Ton sac est vide. Cueille les fleurs de lune, casse les roches étoilées, ouvre les coffres : tout se range ici.", 640, 27, Hud.ENCRE)
	if s[3] == "objet": _fiche(Rect2(p + Vector2(800, 80), Vector2(510, 620)), s[4], "Utiliser" if Butin.OBJETS[s[4]].genre == "soin" else "")
func _equip(p: Vector2, c: Array, s: Array) -> void:
	for g in 3: h.ecris(p + Vector2(46, 164 + g * 152), ["Arme", "Tenue", "Charme"][g], 28, Hud.ENCRE, HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true)
	if c.filter(func(q: Array) -> bool: return q[3] == "objet" and Butin.OBJETS[q[4]].genre == "charme").is_empty(): texte(p + Vector2(206, 430), "Pas encore de charme. Les coffres et Pik en cachent.", 480, 24, Color(Hud.ENCRE, 0.65))
	for i in range(N, c.size()): _case(c[i][2], c[i][4], i == h.choix, Etat.equip[Butin.OBJETS[c[i][4]].genre] == c[i][4])
	var V := [["Vie", "%d" % Etat.vie_max()], ["Force", "%d" % roundi(Etat.force_vue())], ["Magie", "%d" % Etat.magie_max()], ["Garde", "%d %%" % roundi(Etat.garde() * 100)]]
	for i in 4: var z := Rect2(p + Vector2(46 + i * 182, 566), Vector2(170, 100)); h.cadre(z, Color("#fdeecb"), Color("#d9c08a"), 20, 2); h.ecris(z.position + Vector2(0, 36), V[i][0], 23, Color("#b8703c"), HORIZONTAL_ALIGNMENT_CENTER, 170); h.ecris(z.position + Vector2(0, 78), V[i][1], 34, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, 170, 0, true)
	if s[3] == "objet": var porte: bool = Etat.equip[Butin.OBJETS[s[4]].genre] == s[4]; _fiche(Rect2(p + Vector2(800, 80), Vector2(510, 620)), s[4], "Déjà sur toi" if porte and s[4] != Etat.equip.charme else ("Retirer" if porte else "Équiper"))
func _arbre(p: Vector2, c: Array, s: Array) -> void:
	for b in 4: var x := p.x + 124 + b * 196; var co := Color(Butin.BRANCHES[b][1]); h.ecris(Vector2(x - 98, p.y + 100), Butin.BRANCHES[b][0], 27, co.darkened(0.25), HORIZONTAL_ALIGNMENT_CENTER, 196, 0, true)
	for i in range(N, c.size()):
		if c[i][3] != "page": continue
		var id: String = c[i][4]; var q: Dictionary = Butin.ARBRE[id]; var m: Vector2 = c[i][2].get_center(); var co := Color(Butin.BRANCHES[q.b][1])
		if int(q.l) % 5 > 0: h.draw_line(m - Vector2(0, 68), m - Vector2(0, 42), co if Etat.ouvert(id) else Color("#cbb891"), 7)
	for i in range(N, c.size()):
		if c[i][3] != "page": continue
		var id: String = c[i][4]; var q: Dictionary = Butin.ARBRE[id]; var m: Vector2 = c[i][2].get_center(); var co := Color(Butin.BRANCHES[q.b][1]); var n := Etat.rang(id); var ouv := Etat.ouvert(id)
		if i == h.choix: h.draw_circle(m, 50 + 2 * sin(h.t * 6), Color("#ff5b3e"))
		h.draw_circle(m, 44, Hud.ENCRE); h.draw_circle(m, 39, co if n > 0 else (Color("#fff1cf") if ouv else Color("#d6c6a2"))); _signe(m, id, Color.WHITE if n > 0 else (co.darkened(0.15) if ouv else Color("#a99a7c")))
		for k in int(q.max): var w := m + Vector2((k - (int(q.max) - 1) / 2.0) * 18, 44); h.draw_circle(w, 8, Hud.ENCRE); h.draw_circle(w, 5.5, Hud.OR if k < n else Color("#6a5a80"))
	var r := Rect2(p + Vector2(890, 80), Vector2(430, 500)); h.cadre(r, Color("#fdeecb"), Color("#d9c08a"), 26, 2); h.ecris(r.position + Vector2(0, 50), "%d page%s à écrire" % [Etat.points(), "s" if Etat.points() > 1 else ""], 29, Color("#c8582e") if Etat.points() > 0 else Color(Hud.ENCRE, 0.6), HORIZONTAL_ALIGNMENT_CENTER, 430, 0, true); h.draw_line(r.position + Vector2(40, 74), r.position + Vector2(390, 74), Hud.OR, 3)
	if s[3] == "page":
		var id: String = s[4]; var q: Dictionary = Butin.ARBRE[id]; var n := Etat.rang(id); h.ecris(r.position + Vector2(0, 124), q.nom, 32, Color(Butin.BRANCHES[q.b][1]).darkened(0.3), HORIZONTAL_ALIGNMENT_CENTER, 430, 0, true); h.ecris(r.position + Vector2(0, 158), "Rang %d sur %d%s" % [n, q.max, ", %d pages par rang" % q.prix if q.has("prix") else ""], 22, Color("#b8703c"), HORIZONTAL_ALIGNMENT_CENTER, 430); texte(r.position + Vector2(34, 180), q.desc, 362, 26, Hud.ENCRE)
		var a := "Écrire cette page" if Etat.peut_ecrire(id) else ""
		if a != "": var l := h.touche(r.position + Vector2(34, 432), h.nom_touche("valide")); h.ecris(r.position + Vector2(48 + l, 459), a, 25, Hud.ENCRE)
		else: h.ecris(r.position + Vector2(0, 459), "Page complète" if n >= int(q.max) else (_avant(id) if not Etat.ouvert(id) else "Il te manque %d page%s" % [Etat.prix_page(id) - Etat.points(), "s" if Etat.prix_page(id) - Etat.points() > 1 else ""]), 22, Color(Hud.ENCRE, 0.6), HORIZONTAL_ALIGNMENT_CENTER, 430)
	else: texte(r.position + Vector2(34, 100), "Chaque niveau te donne une page blanche. Écris-la où tu veux. Tu peux tout redistribuer quand tu veux, gratuitement." if feuillet == 0 else "Les maîtrises coûtent plusieurs pages. Chaque branche s'ouvre quand tu as fini la même sur le premier feuillet. Choisis selon ta façon de jouer : tu peux tout redistribuer, gratuitement.", 362, 25, Hud.ENCRE)
	for i in [c.size() - 2, c.size() - 1]: _bouton(c[i], h.choix == i)
func _avant(id: String) -> String: return "Finis d'abord cette branche, feuillet 1" if int(Butin.ARBRE[id].l) == 5 else "Écris d'abord la page du dessus"
func _bouton(b: Array, choisi: bool) -> void: h.cadre(b[2], Color("#ff5b3e") if choisi else Hud.ENCRE, Hud.PAPIER if choisi else Hud.OR, 25, 2); h.ecris(b[2].position + Vector2(0, 34), b[0], 24, Color.WHITE, HORIZONTAL_ALIGNMENT_CENTER, b[2].size.x)
func _signe(m: Vector2, id: String, c: Color) -> void: # un petit dessin par page
	var li := func(a: Array, e := 6.0) -> void:
		var v := PackedVector2Array()
		for q: Vector2 in a: v.append(m + q)
		h.draw_polyline(v, c, e, true)
	match id:
		"l6": li.call([Vector2(-20, 20), Vector2(20, -20)], 7.0); li.call([Vector2(6, -20), Vector2(20, -20), Vector2(20, -6)], 5.0)
		"l7": li.call([Vector2(-18, 14), Vector2(-4, 0)], 8.0); h.draw_arc(m - Vector2(4, -2), 20, -1.3, 0.6, 20, c, 7, true)
		"l8": h.draw_arc(m, 18, 0, TAU, 30, c, 5, true); li.call([Vector2(0, -11), Vector2(0, 0), Vector2(9, 5)], 5.0)
		"l9": li.call([Vector2(0, -22), Vector2(0, 14)], 8.0); li.call([Vector2(-12, 4), Vector2(0, 18), Vector2(12, 4)], 7.0)
		"l10": li.call([Vector2(-18, 14), Vector2(0, -4), Vector2(18, 14)], 7.0); li.call([Vector2(-18, -2), Vector2(0, -20), Vector2(18, -2)], 7.0)
		"e6": h.draw_circle(m + Vector2(-6, 8), 11, c); h.draw_circle(m + Vector2(9, -2), 8, c); h.draw_circle(m + Vector2(-4, -15), 5, c)
		"e7": li.call([Vector2(-13, -20), Vector2(13, -20), Vector2(-13, 20), Vector2(13, 20), Vector2(-13, -20)], 5.0)
		"e8": li.call([Vector2(-18, 18), Vector2(-8, -4), Vector2(16, -20), Vector2(4, 6), Vector2(-14, 14)], 5.0)
		"e9": h.draw_arc(m - Vector2(8, 0), 20, -1.4, 1.4, 24, c, 12, true)
		"e10": for k in 6: li.call([Vector2(8, 0).rotated(k * TAU / 6), Vector2(22, 0).rotated(k * TAU / 6)], 7.0 if k % 2 == 0 else 4.0)
		"c6": for k in [-1, 1]: h.draw_circle(m + Vector2(k * 11, -8), 13, c); if k == 1: h.draw_colored_polygon(PackedVector2Array([m + Vector2(-23, -2), m + Vector2(23, -2), m + Vector2(0, 25)]), c)
		"c7": h.draw_arc(m, 18, -0.9, 4.2, 30, c, 5, true); li.call([Vector2(-9, 0), Vector2(9, 0)], 6.0); li.call([Vector2(0, -9), Vector2(0, 9)], 6.0)
		"c8": h.draw_colored_polygon(PackedVector2Array([m + Vector2(-17, -18), m + Vector2(17, -18), m + Vector2(15, 6), m + Vector2(0, 21), m + Vector2(-15, 6)]), c)
		"c9": for k in 3: var u := m + Vector2(0, -13).rotated(k * TAU / 3); h.draw_circle(u, 7, c); h.draw_line(u, m + Vector2(0, -13).rotated((k + 1) * TAU / 3), c, 4)
		"c10": h.draw_arc(m, 18, 0.3, 2.7, 20, c, 6, true); h.draw_arc(m, 18, 3.4, 5.9, 20, c, 6, true); h.draw_circle(m, 6, c)
		"n6": for k in 3: li.call([Vector2(-12 + k * 12, 18), Vector2(-12 + k * 12, -14)], 4.0); li.call([Vector2(-17 + k * 12, -8), Vector2(-12 + k * 12, -17), Vector2(-7 + k * 12, -8)], 4.0)
		"n7": li.call([Vector2(-18, 18), Vector2(2, -2)], 5.0); h.draw_circle(m + Vector2(8, -8), 11, c); h.draw_circle(m + Vector2(16, 6), 5, c)
		"n8": h.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -21), m + Vector2(13, 0), m + Vector2(0, 21), m + Vector2(-13, 0)]), c)
		"n9": h.draw_arc(m - Vector2(8, 0), 13, 0, TAU, 26, c, 5, true); h.draw_arc(m + Vector2(8, 0), 13, 0, TAU, 26, c, 5, true)
		"n10": for k in 5: h.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -22).rotated(k * TAU / 5), m + Vector2(7, -4).rotated(k * TAU / 5), m + Vector2(-7, -4).rotated(k * TAU / 5)]), c); h.draw_circle(m, 8, c)
		"l1": li.call([Vector2(-16, 16), Vector2(16, -18)], 9.0); li.call([Vector2(-18, 4), Vector2(-4, 18)])
		"l2": for k in 4: h.draw_arc(m, 8.0 + k * 6, -2.2 + k * 0.5, 0.4 + k * 0.5, 16, c, 4, true)
		"l3": li.call([Vector2(-18, 10), Vector2(-4, -12), Vector2(4, 8), Vector2(18, -14)]); li.call([Vector2(8, -16), Vector2(18, -14), Vector2(16, -4)], 5.0)
		"l4": h.draw_rect(Rect2(m + Vector2(-18, -18), Vector2(36, 18)), c); li.call([Vector2(0, 0), Vector2(0, 20)], 8.0)
		"l5", "e1": h.draw_circle(m + Vector2(0, 6), 14, c); h.draw_colored_polygon(PackedVector2Array([m + Vector2(-12, 0), m + Vector2(12, 0), m + Vector2(0, -22)]), c)
		"e2": for k in 3: h.draw_arc(m, 6.0 + k * 8, 0, TAU, 28, c, 4, true)
		"e3": h.draw_arc(m - Vector2(8, 0), 17, -1.3, 1.3, 20, c, 7, true); h.draw_arc(m - Vector2(20, 0), 17, -1.1, 1.1, 20, c, 5, true)
		"e4": for k in 3: li.call([Vector2(-18, -10 + k * 11), Vector2(-4, -15 + k * 11), Vector2(8, -6 + k * 11), Vector2(20, -11 + k * 11)], 5.0)
		"e5": for k in 3: h.draw_circle(m + Vector2(0, -13).rotated(k * TAU / 3), 9, c)
		"c1": h.draw_circle(m + Vector2(-8, -6), 10, c); h.draw_circle(m + Vector2(8, -6), 10, c); h.draw_colored_polygon(PackedVector2Array([m + Vector2(-17, -1), m + Vector2(17, -1), m + Vector2(0, 20)]), c)
		"c2", "c3":
			h.draw_arc(m, 18, -1.2, 4.0, 30, c, 6, true); h.draw_circle(m, 7, c)
			if id == "c3": li.call([Vector2(8, -26), Vector2(8, -14), Vector2(20, -14)], 5.0)
		"c4": for k in 8: li.call([Vector2(9, 0).rotated(k * TAU / 8), Vector2(20, 0).rotated(k * TAU / 8)], 5.0)
		"c5": h.draw_circle(m + Vector2(0, 7), 12, c); h.draw_colored_polygon(PackedVector2Array([m + Vector2(-11, 3), m + Vector2(10, 2), m + Vector2(4, -22)]), c); li.call([Vector2(-20, 20), Vector2(20, 20)], 5.0)
		"n1", "n3":
			for k in (1 if id == "n1" else 2): var d := Vector2(0, 0) if id == "n1" else Vector2(-7 + k * 14, 7 - k * 14) * 0.8; li.call([Vector2(-16, 16) + d, Vector2(14, -14) + d], 5.0); li.call([Vector2(3, -16) + d, Vector2(16, -16) + d, Vector2(16, -3) + d], 5.0)
		"n2": li.call([Vector2(-18, 18), Vector2(2, -2)], 5.0); h.draw_circle(m + Vector2(9, -5), 10, c); h.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -9), m + Vector2(18, -9), m + Vector2(9, -25)]), c)
		"n4": h.draw_arc(m + Vector2(0, 12), 24, -2.5, -0.64, 20, c, 5, true); h.draw_arc(m - Vector2(0, 12), 24, 0.64, 2.5, 20, c, 5, true); h.draw_circle(m, 8, c)
		"n5": li.call([Vector2(-16, 0), Vector2(16, 0)], 11.0); li.call([Vector2(0, -16), Vector2(0, 16)], 11.0)
var tetes: Texture2D = load("res://images/lumignons.png") if ResourceLoader.exists("res://images/lumignons.png") else null
func visage(p: Vector2, id: String, f: int, t: float, c := Color.WHITE) -> void: # la planche : neuf par ligne, trois allures l'une sous l'autre
	var i: int = Lumi.L.keys().find(id); if tetes: h.draw_texture_rect_region(tetes, Rect2(p - Vector2(t, t) / 2, Vector2(t, t)), Rect2((i % 9) * 128, (i / 9 + f * 3) * 128, 128, 128), c)
func _lumi(p: Vector2, c: Array, s: Array) -> void:
	if c.size() == N: texte(p + Vector2(60, 130), "Pas encore de Lumignon. On raconte qu'une naine d'Aubeclaire en garde trois dans son grenier.", 640, 27, Hud.ENCRE); return
	var k := Lumi.cle(Etat.equipe); var x := p.x + 500
	h.ecris(Vector2(x, p.y + 110), "Grand geste", 21, Color("#b8703c")); texte(Vector2(x, p.y + 114), Lumi.GESTES[k], 280, 28, Color("#c8582e")); var y := p.y + 152.0; if h.f.get_string_size(Lumi.GESTES[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x > 280.0: y += 30.0
	for f: String in "brev": var n := Lumi.nombre(f); if n > 0: h.draw_circle(Vector2(x + 8, y + 14), 7, Color(Lumi.FAMILLES[f][1])); y += texte(Vector2(x + 24, y), Lumi.EFFETS[f][n - 1], 262, 19, Color(Hud.ENCRE, 0.85)) + 3
	for i in Lumi.REGIONS.size(): h.ecris(p + Vector2(40 + i * 80, 280), Lumi.REGIONS[i][1], 18, Color("#b8703c"), HORIZONTAL_ALIGNMENT_CENTER, 86)
	for i in range(N, c.size()):
		var z: Rect2 = c[i][2]; var id: String = c[i][4]; var q: Dictionary = Lumi.L[id]; var a := Etat.lums.has(id); var ch := i == h.choix; var co := Color(Lumi.FAMILLES[q.fam][1]); var g: bool = c[i][3] == "place"; var la: bool = id in Etat.equipe
		h.cadre(z, (Color.WHITE if ch else co.lightened(0.72)) if a else Color("#e6d6ae"), Color("#ff5b3e") if ch else (co if g or a else Color("#d0bd8c")), 30 if g else 18, 5 if ch or (g and i - N == jeu.lumi.place) else (4 if la else 2)); visage(z.get_center(), id, Lumi.forme(id), z.size.x * 0.94, Color.WHITE if a else Color(0.25, 0.18, 0.38, 0.45))
		if a: h.ecris(z.position + Vector2(-20, z.size.y + (28 if g else 21)), q.nom if g else "niv. %d" % Lumi.niv(id), 23 if g else 16, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, z.size.x + 40, 0, g)
		if la and not g: h.draw_circle(z.position + Vector2(z.size.x - 8, 8), 9, Color("#4fc98a"))
	h.ecris(p + Vector2(46, 640), "%d sur 24 trouvés" % Lumi.trouves(), 26, Color("#c8582e"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); texte(p + Vector2(46, 648), "Ils gagnent de l'expérience avec toi, et deux fois plus vite dans ton équipe.", 700, 21, Color(Hud.ENCRE, 0.7))
	var r := Rect2(p + Vector2(800, 80), Vector2(510, 620)); h.cadre(r, Color("#fdeecb"), Color("#d9c08a"), 26, 2)
	if not s[3] in ["place", "lumi"]: texte(r.position + Vector2(34, 60), "Trois Lumignons t'accompagnent. En combat, ils agissent tout seuls. Quand tu appelles leur ronde (%s), ils font leur grand geste : il dépend des familles que tu as réunies." % h.nom_touche("lumignons"), 442, 26, Hud.ENCRE); return
	var id: String = s[4]; var q: Dictionary = Lumi.L[id]; var co := Color(Lumi.FAMILLES[q.fam][1]); var a := Etat.lums.has(id); h.draw_circle(r.position + Vector2(255, 132), 108, co); h.draw_circle(r.position + Vector2(255, 132), 101, co.lightened(0.68)); visage(r.position + Vector2(255, 130), id, Lumi.forme(id), 196, Color.WHITE if a else Color(0.25, 0.18, 0.38, 0.55))
	h.ecris(r.position + Vector2(0, 280), q.nom if a else "???", 34, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 0, true); h.ecris(r.position + Vector2(0, 310), "%s : %s" % [Lumi.FAMILLES[q.fam][0], Lumi.FAMILLES[q.fam][2]], 22, co.darkened(0.25), HORIZONTAL_ALIGNMENT_CENTER, r.size.x)
	if not a: texte(r.position + Vector2(34, 336), str(q.ou) if _connu(id) else "Ses traces mènent dans une région où tu n'es encore jamais allé.", 442, 26, Color(Hud.ENCRE, 0.85)); return
	var n := Lumi.niv(id); var xp := int(Etat.lums[id]); var x0: int = Etat.PAR_NIVEAU[n - 1]; var x1: int = Etat.PAR_NIVEAU[mini(n, Etat.PAR_NIVEAU.size() - 1)]; h.ecris(r.position + Vector2(34, 350), "Niveau %d" % n, 22, Hud.ENCRE, HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); h.barre(Rect2(r.position + Vector2(160, 334), Vector2(310, 16)), clampf(float(xp - x0) / maxi(1, x1 - x0), 0, 1) if x1 > x0 else 1.0, 0, co, Color(1, 1, 1, 0.35))
	var y2 := 366.0; y2 += texte(r.position + Vector2(34, y2), q.desc, 442, 22, Color(Hud.ENCRE, 0.75)) + 8; y2 += texte(r.position + Vector2(34, y2), q.don, 442, 24, Color("#2f8a5a")) + 8; var fo := Lumi.forme(id); if fo < 2: h.ecris(r.position + Vector2(34, 536), "Change d'allure au niveau %d" % Lumi.PALIERS[fo], 21, Color("#b8703c"))
	if id in Etat.equipe: h.ecris(r.position + Vector2(0, 589), "Dans ton équipe" if s[3] == "lumi" else "Choisis-le pour le remplacer", 24, Color("#2f8a5a"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 0, true)
	else: var l := h.touche(r.position + Vector2(34, 562), h.nom_touche("valide")); h.ecris(r.position + Vector2(48 + l, 589), "À la place de " + Lumi.L[Etat.equipe[jeu.lumi.place]].nom, 25, Hud.ENCRE)
func _quetes(p: Vector2, c: Array, s: Array) -> void:
	if liste().is_empty(): texte(p + Vector2(60, 110), "Aucune quête terminée pour l'instant." if finies else "Pas encore de quête. Les habitants qui ont besoin d'aide ont un « ! » au-dessus de la tête.", 660, 27, Hud.ENCRE)
	for i in range(N, c.size()):
		if c[i][3] == "bouton": _bouton(c[i], i == h.choix); continue
		var z: Rect2 = c[i][2]; var id: String = c[i][4]; var q: Dictionary = Quetes.L[id]; var fini: bool = jeu.quetes.etat(id) == 2; var ch := i == h.choix; h.cadre(z, Color("#fff") if ch else Color("#ffe9b8"), Color("#ff5b3e") if ch else (Color("#ff8a3a") if jeu.quetes.suivie == id else Color("#d9c08a")), 20, 5 if ch else (4 if jeu.quetes.suivie == id else 2))
		var bas := -9.0 if z.size.y < 40.0 else 0.0; var m := z.position + Vector2(38, 25 + bas); h.draw_circle(m, 20, Hud.ENCRE); h.draw_circle(m, 16, Color("#4fc98a") if fini else (Color("#8ff6ff") if jeu.quetes.prete(id) else Color("#ffd23a"))); h.ecris(m + Vector2(-20, 10), "✓" if fini else ("?" if jeu.quetes.prete(id) else "!"), 27, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, 40, 0, true)
		h.ecris(z.position + Vector2(74, 35 + bas), q.titre, 27 if bas == 0.0 else 23, Color(Hud.ENCRE, 0.5 if fini else 1.0)); h.ecris(z.position + Vector2(0, 35 + bas), "Terminée" if fini else "%d / %d" % [jeu.quetes.nombre(id), q.n], 23, Color("#2f8a5a") if fini or jeu.quetes.prete(id) else Color("#b8703c"), HORIZONTAL_ALIGNMENT_RIGHT, z.size.x - 24, 0, true)
	var r := Rect2(p + Vector2(780, 80), Vector2(530, 620)); h.cadre(r, Color("#fdeecb"), Color("#d9c08a"), 26, 2)
	if s[3] != "quete": h.ecris(r.position + Vector2(0, 56), "L'histoire", 32, Color("#c8582e"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 0, true); texte(r.position + Vector2(34, 84), jeu.histoire_principale(), r.size.x - 68, 27, Hud.ENCRE); return
	var id: String = s[4]; var q: Dictionary = Quetes.L[id]; var et: int = jeu.quetes.etat(id)
	if h.portraits.has(q.de): h.draw_circle(r.position + Vector2(265, 118), 92, Color(Hud.QUI[q.de][1])); h.draw_circle(r.position + Vector2(265, 118), 85, Color(Hud.QUI[q.de][1]).lightened(0.55)); h.draw_texture_rect(h.portraits[q.de], Rect2(r.position + Vector2(178, 31), Vector2(174, 174)), false)
	h.ecris(r.position + Vector2(0, 252), q.titre, 30, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, r.size.x, 0, true); h.ecris(r.position + Vector2(0, 282), "Demandée par " + Hud.QUI[q.de][0], 21, Color("#b8703c"), HORIZONTAL_ALIGNMENT_CENTER, r.size.x); var y := 300.0; y += texte(r.position + Vector2(34, y), q.texte, r.size.x - 68, 23, Color(Hud.ENCRE, 0.8)) + 12
	texte(r.position + Vector2(34, y), "Terminée. Merci !" if et == 2 else ("Reviens voir %s." % Hud.QUI[q.a][0] if jeu.quetes.prete(id) and q.type != "livrer" else q.but), r.size.x - 68, 24, Color("#2f8a5a") if et == 2 else Color("#c8582e")); var x := r.position.x + 40; h.ecris(Vector2(x, r.position.y + 528), "+%d exp." % q.xp, 24, Color("#2f7fb0"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); x += 150
	for b: Array in q.prix: icone(Vector2(x + 24, r.position.y + 519), b[0], 48); h.ecris(Vector2(x + 52, r.position.y + 528), "x%d" % b[1], 24, Hud.ENCRE); x += 120
	if et == 1: var l := h.touche(r.position + Vector2(34, 562), h.nom_touche("valide")); h.ecris(r.position + Vector2(48 + l, 589), "Ne plus suivre" if jeu.quetes.suivie == id else "Suivre avec la boussole", 25, Hud.ENCRE)
func _carte(p: Vector2, c: Array, s: Array) -> void:
	var r := plan_r(); var dj: bool = jeu.heros.global_position.x < -300.0; var pos := Vector2(jeu.heros.global_position.x, jeu.heros.global_position.z); var but := pos
	if s[3] == "pierre": but = Vector2(Butin.PIERRES[s[4]].p.x, Butin.PIERRES[s[4]].p.z)
	if main: centre = centre.lerp(_borner(curseur), 1 - exp(-8.0 * h.get_process_delta_time()))
	elif suit: centre = centre.lerp(but, 1 - exp(-7.0 * h.get_process_delta_time())) if feuille(centre.x) == feuille(but.x) else but
	var sou := h.get_local_mouse_position(); var las: Variant = jeu.vr._ecran_vise() if jeu.vr else null # la souris, ou le rayon de la manette, au bord de la carte la fait glisser
	if las is Vector2: sou = las
	if ((jeu.vr == null and not jeu.manette and not jeu.auto) or las is Vector2) and r.has_point(sou): var q := sou - r.get_center(); if absf(q.x) > r.size.x * 0.42 or absf(q.y) > r.size.y * 0.38: suit = false; main = false; centre += q.normalized() * 75.0 * h.get_process_delta_time()
	centre = _borner(centre); h.draw_rect(r, Color("#d8c49a")); var R: Rect2 = [MONDE, DONJON, MINES, FOURNEAU, RESERVE, LUNE, FELURE, COTE, ABYSSE, CIEL, LIVRE, BLANC, PLUMES, TEMPLES][feuille(centre.x)]; var a := lieu(Vector3(R.position.x, 0, R.position.y)); var im: Texture2D = [plan, plan2, plan3, plan4, plan5, plan6, plan7, plan8, plan9, plan10, plan11, plan12, plan13, plan14][feuille(centre.x)]; var vu := Rect2(a, R.size * ECH).intersection(r); var kx := im.get_width() / R.size.x / ECH; h.draw_texture_rect_region(im, vu, Rect2((vu.position - a) * kx, vu.size * kx))
	for i in Butin.REGIONS.size(): # ce qu'on n'a pas vu reste sous l'encre
		var g: Array = Butin.REGIONS[i]; var z := Rect2(lieu(Vector3(g[1], 0, g[2])), Vector2(g[3] - g[1], g[4] - g[2]) * ECH).intersection(r); if z.size.x < 8.0 or z.size.y < 8.0: continue
		if not Etat.fait("vu_%d" % i): h.cadre(z.grow(1), Color("#cdb890"), Color(0, 0, 0, 0), 0); h.ecris(Vector2(z.position.x, z.get_center().y + 20), "?", 60, Color("#a8936a"), HORIZONTAL_ALIGNMENT_CENTER, z.size.x, 0, true)
	for i in Butin.REGIONS.size():
		var g: Array = Butin.REGIONS[i]; var m := lieu(Vector3((g[1] + g[3]) / 2 if i > 5 else 6.0, 0, g[2])) + Vector2(0, 26); if Etat.fait("vu_%d" % i) and dedans(m, 10.0): h.ecris(m - Vector2(200, 0), g[0], 18, Hud.PAPIER, HORIZONTAL_ALIGNMENT_CENTER, 400, 8, true)
	for n: String in jeu.BATIS:
		var m := lieu(jeu.BATIS[n].pos); if not Etat.fait("vu_2") or not dedans(m): continue
		var fait: bool = Etat.fait("bati_" + n); h.draw_colored_polygon(PackedVector2Array([m + Vector2(-13, 0), m + Vector2(0, -14), m + Vector2(13, 0)]), Color("#ff6b4a") if fait else Color("#9a8a72")); h.draw_rect(Rect2(m + Vector2(-9, 0), Vector2(18, 11)), Hud.PAPIER if fait else Color("#c9bba0"))
	for n: String in Royaume.L: # les Terrasses : gris a batir, vert bati, un point d'or quand la reserve est pleine
		var m := lieu(Royaume.lieu(n)); if not Etat.fait("r_appel") or not dedans(m): continue
		var fait: bool = Etat.niv(n) > 0; h.draw_colored_polygon(PackedVector2Array([m + Vector2(-13, 0), m + Vector2(0, -14), m + Vector2(13, 0)]), Color("#3fae7a") if fait else Color("#9a8a72")); h.draw_rect(Rect2(m + Vector2(-9, 0), Vector2(18, 11)), Hud.PAPIER if fait else Color("#c9bba0")); if fait and jeu.royaume.plafond(n) > 0 and jeu.royaume.reserve(n) >= jeu.royaume.plafond(n): h.draw_circle(m + Vector2(13, -13), 6, Hud.OR)
	for q: String in jeu.pnj:
		var w: Vector3 = jeu.pnj[q].global_position; var m := lieu(w); if not jeu.pnj[q].visible or not dedans(m) or not Etat.fait("vu_%d" % Butin.region(w)): continue
		h.draw_circle(m, 9, Hud.ENCRE); h.draw_circle(m, 6.5, Color(Hud.QUI[q][1]).lightened(0.2)); var sg: String = jeu.quetes.marques[q].text if jeu.quetes.marques.has(q) else ""; if sg != "": h.ecris(m + Vector2(-20, -10), sg, 27, Color("#ffd23a") if sg == "!" else Color("#8ff6ff"), HORIZONTAL_ALIGNMENT_CENTER, 40, 8, true)
	for i in Temples.L.size(): # les petits temples : un porche, dore une fois la lecon apprise
		var m := lieu(Temples.porte(i)); if not Etat.fait("tev_%d" % i) or not dedans(m): continue
		var co := Color("#ffcb52") if Temples.fini(i) else Color("#7fd6d2"); h.draw_rect(Rect2(m + Vector2(-13, -4), Vector2(26, 16)), Hud.ENCRE); h.draw_circle(m + Vector2(0, -5), 13, Hud.ENCRE); h.draw_circle(m + Vector2(0, -5), 9.5, co); h.draw_rect(Rect2(m + Vector2(-10, -4), Vector2(20, 13)), co); h.draw_rect(Rect2(m + Vector2(-4, -3), Vector2(8, 12)), Hud.ENCRE)
	if Etat.a("loupe") > 0: for id: String in Butin.COFFRES: # la loupe montre les coffres encore fermes
		var q: Array = Butin.COFFRES[id]; var m := lieu(Vector3(q[0], 0, q[1])); if Etat.fait(id) or not dedans(m) or not Etat.fait("vu_%d" % Butin.region(Vector3(q[0], 0, q[1]))): continue
		h.draw_rect(Rect2(m + Vector2(-11, -9), Vector2(22, 18)), Hud.ENCRE); h.draw_rect(Rect2(m + Vector2(-8, -6), Vector2(16, 12)), Color("#e8983a")); h.draw_rect(Rect2(m + Vector2(-8, -1), Vector2(16, 2)), Hud.ENCRE); h.draw_rect(Rect2(m + Vector2(-2, -2), Vector2(4, 5)), Color("#ffe9a8"))
	for f: Dictionary in jeu.failles: if f.n.visible: var m := lieu(f.n.global_position); if dedans(m): h.draw_colored_polygon(PackedVector2Array([m + Vector2(-7, 0), m + Vector2(2, -15), m + Vector2(7, 0), m + Vector2(-2, 15)]), Color("#ff4f9b"))
	for i in range(N, c.size()): var m: Vector2 = c[i][2].get_center(); if dedans(m): var ev := Etat.fait("pierre_" + c[i][4]); h.draw_circle(m, 24 if i == h.choix else 18, Color("#ff5b3e") if i == h.choix else Hud.ENCRE); h.draw_circle(m, 15, Color("#8ff6ff") if ev else Color("#8d8398")); h.draw_circle(m + Vector2(5, -3), 11, Color("#2b6f9a") if ev else Color("#6a6076"))
	if Etat.fait("mondes"): # les pages de pierre : une arche doree
		for q: String in Avant.PAGES:
			var w: Vector3 = Avant.PAGES[q].page; var m := lieu(w); if not Avant.ouverte(q) or not dedans(m) or not Etat.fait("vu_%d" % Butin.region(w)): continue
			h.draw_rect(Rect2(m + Vector2(-8, -12), Vector2(16, 24)), Hud.ENCRE); h.draw_circle(m + Vector2(0, -12), 8, Hud.ENCRE); h.draw_rect(Rect2(m + Vector2(-4, -10), Vector2(8, 19)), Color("#ffd98a") if Avant.vers(q) == 1 else Color("#b48cff"))
	var ob: String = jeu.objectif(); var cap: Vector3 = jeu.but()
	if ob != "": # hors du cadre, le drapeau se colle au bord
		var g := r.grow(-34); var m := lieu(cap); var bord := not g.has_point(m); m = m.clamp(g.position, g.end) - Vector2(0, 6 + 4 * absf(sin(h.t * 3))); if not bord or feuille(cap.x) == feuille(centre.x): h.draw_line(m, m - Vector2(0, 30), Hud.ENCRE, 4); h.draw_colored_polygon(PackedVector2Array([m - Vector2(0, 32), m + Vector2(20, -24), m - Vector2(0, 15)]), Color("#ff5b3e"))
	var v: Vector3 = jeu.heros.devant(); var mh := lieu(jeu.heros.global_position); var d := Vector2(v.x, v.z).normalized(); var n := d.orthogonal()
	if dedans(mh): h.draw_colored_polygon(PackedVector2Array([mh + d * 20, mh - d * 13 + n * 14, mh - d * 6, mh - d * 13 - n * 14]), Color.WHITE); h.draw_colored_polygon(PackedVector2Array([mh + d * 15, mh - d * 9 + n * 9, mh - d * 4, mh - d * 9 - n * 9]), Color("#2f6fd0"))
	if main:
		var u := lieu(Vector3(curseur.x, 0, curseur.y)); var ra := 30.0 if s[3] == "pierre" else 20.0
		for z: Array in [[7.0, Hud.PAPIER], [3.5, Color("#ff5b3e")]]:
			h.draw_arc(u, ra, 0, TAU, 36, z[1], z[0], true)
			for g: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: h.draw_line(u + g * (ra - 6), u + g * (ra + 9), z[1], z[0], true)
	for g: float in [-1.0, 1.0]: # une autre feuille de ce cote
		if _voisine(g) != "": var u := Vector2(r.get_center().x + g * (r.size.x / 2 - 22), r.get_center().y); h.draw_circle(u, 21, Color(Hud.ENCRE, 0.75)); h.draw_colored_polygon(PackedVector2Array([u + Vector2(g * 11, 0), u + Vector2(-g * 6, -11), u + Vector2(-g * 6, 11)]), Hud.OR)
	h.cadre(r.grow(3), Color(0, 0, 0, 0), Hud.ENCRE, 10, 5); var y := p.y + 580; var bo := Vector2(r.end.x - 34, r.position.y + 62); h.draw_circle(bo + Vector2(0, -8), 30, Color(Hud.PAPIER, 0.9)); h.draw_colored_polygon(PackedVector2Array([bo + Vector2(0, -34), bo + Vector2(9, -14), bo + Vector2(-9, -14)]), Color("#ff5b3e")); h.ecris(bo + Vector2(-20, 10), "N", 24, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, 40, 0, true)
	if s[3] == "pierre":
		var ev := Etat.fait("pierre_" + s[4]); h.ecris(Vector2(p.x + 60, y + 14), s[0], 34, Hud.ENCRE, HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); var non: String = jeu.pas_voyage()
		if ev and non == "": var l := h.touche(Vector2(p.x + 60, y + 32), h.nom_touche("valide")); h.ecris(Vector2(p.x + 74 + l, y + 59), "Voyager jusqu'à cette pierre de lune", 26, Hud.ENCRE)
		else: h.ecris(Vector2(p.x + 60, y + 58), non if ev else "Cette pierre dort. Approche-t'en une fois pour l'éveiller.", 25, Color("#c8582e"))
	else: h.ecris(Vector2(p.x + 60, y + 30), "Choisis une pierre de lune éveillée pour voyager." if not main else "Amène le viseur sur une pierre de lune pour voyager.", 26, Color(Hud.ENCRE, 0.75))
	if ob != "": h.ecris(Vector2(p.x + 60, y + 106), "Objectif : " + ob, 23, Color("#c8582e"))
	var X := p.x + 830.0
	for q: Array in [["#8ff6ff", "Pierre éveillée", 0, 0], ["#8d8398", "Pierre endormie", 0, 1], ["#ff5b3e", "Objectif", 1, 0], ["#ff4f9b", "Faille d'encre", 1, 1]]: var w := Vector2(X + q[2] * 250, y + 10 + q[3] * 40); h.draw_circle(w, 11, Hud.ENCRE); h.draw_circle(w, 8, Color(q[0])); h.ecris(w + Vector2(20, 8), q[1], 22, Hud.ENCRE)
func _etabli(p: Vector2, c: Array, s: Array) -> void:
	var R := recettes()
	for i in R.size():
		var z: Rect2 = c[i][2]; var fini := _fini(R[i]); var ok := Etat.peut(_prix(R[i])) and not fini; var ch := i == h.choix; h.cadre(z, Color("#ffffff") if ch else Color("#ffe9b8"), Color("#ff5b3e") if ch else Color("#d9c08a"), 20, 5 if ch else 2); var id: String = Etat.equip.arme if R[i].has("id") else R[i].donne; icone(z.position + Vector2(46, 35), id, 58, 1.0 if ok else 0.45)
		h.ecris(z.position + Vector2(92, 45), c[i][0] + (" x%d" % R[i].n if int(R[i].get("n", 1)) > 1 and R[i].donne != "eclats" else ""), 26, Hud.ENCRE if ok else Color(Hud.ENCRE, 0.5)); if fini: h.ecris(z.position + Vector2(0, 45), "Au maximum" if R[i].has("id") else "Déjà à toi", 21, Color("#2f8a5a"), HORIZONTAL_ALIGNMENT_RIGHT, z.size.x - 24)
	_bouton(c[-1], h.choix == c.size() - 1); if s[3] != "recette": return
	var r: Dictionary = R[s[4]]; var id: String = Etat.equip.arme if r.has("id") else r.donne; var z := Rect2(p + Vector2(730, 80), Vector2(580, 620)); var prix := _prix(r)
	if id == "eclats": h.cadre(z, Color("#fdeecb"), Color("#d9c08a"), 26, 2); h.losange(z.position + Vector2(290, 120), 60); h.ecris(z.position + Vector2(0, 230), "Pik rachète tes trouvailles", 28, Hud.ENCRE, HORIZONTAL_ALIGNMENT_CENTER, 580, 0, true)
	else: _fiche(z, id, "" if _fini(r) else ("Affûter : +2 en force" if r.has("id") else Butin.LIEUX[page()][1]))
	if id == "eclats": var l := h.touche(z.position + Vector2(34, 562), h.nom_touche("valide")); h.ecris(z.position + Vector2(48 + l, 589), "Vendre", 25, Hud.ENCRE)
	if not _fini(r): var x := z.position.x + 40; for k: String in prix: icone(Vector2(x + 26, z.position.y + 505), k, 54); h.ecris(Vector2(x + 60, z.position.y + 514), "%d / %d" % [Etat.a(k), prix[k]], 26, Color("#2f8a5a") if Etat.a(k) >= int(prix[k]) else Color("#d8332f"), HORIZONTAL_ALIGNMENT_LEFT, -1, 0, true); x += 172
