class_name Reliure extends Node
# L'interieur de la Reliure, donjon du chapitre 8. Trois bobines pour recoudre la couverture du fond : les Balances, les Jumeaux, les Marges. Derriere, le Grand Ciseau.
const ENTREE := Vector3(-1410, 0, 35.4); const SALLE := Vector3(-1410, 0, -76); const GRILLE := Vector3(-1410, 0, -14.4); const TAGS := ["v_f1", "v_f2", "v_f3"]; const MODELES := ["fil_rouge", "fil_or", "fil_bleu"]; const NOMS := ["rouge", "d'or", "bleu"]; const TEINTES := [Color("#ff6a6a"), Color("#ffd25a"), Color("#6abcff")]
const COMBATS := [
	{"id": "v_r_hall", "c": Vector3(-1410, 0, 0), "r": 11.6, "niv": 27, "vagues": [["jumeau", "ciseau", "jumeau"], ["ciseau", "jumeau", "jumeau", "ciseau"]]},
	{"id": "v_r_fond", "c": Vector3(-1410, 0, -37), "r": 8.4, "niv": 28, "vagues": [["ciseau", "brute", "ciseau"], ["jumeau", "ciseau", "jumeau", "brute"]]}]
const FILS := [Vector3(-1362.6, 8, -4.8), Vector3(-1443.0, 0, -4.6), Vector3(-1444, 0, -38)]
const NACELLE := Vector3(-1362.2, -0.05, 1.0); const PAN := Vector3(-1443.4, 0, 4.4); const PAN2 := Vector3(-1456.0, 0, 0.5); const MILIEU := Vector3(-1444, 0, -38)
var jeu; var m: Monde; var C := {}; var R := {}; var dit := {}; var chef: GrandCiseau; var t := 0.0; var oeils: Array[Chose] = []
static func ici(p: Vector3) -> bool: return p.x < -1330.0 and p.x > -1490.0
func ou(p: Vector3) -> String:
	if p.x > -1396.0: return "balances"
	if p.x < -1424.0: return "jumeaux" if p.z > -14.0 else "marges"
	return "entree" if p.z > 14.0 else ("hall" if p.z > -14.0 else ("couloir" if p.z > -56.0 else "fond"))
func nombre() -> int: return TAGS.reduce(func(n: int, x: String) -> int: return n + int(Etat.fait(x)), 0)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
static func place(i: int) -> Vector3: return MILIEU + Vector3(10.5 - 3.5 * i, 0, 0) # 0 au bord, 2 contre le milieu
func _neuve(g: String, id: String, p: Vector3, avant: Callable) -> Chose: var c := Chose.new(); c.jeu = jeu; c.genre = g; c.id = id; c.position = p; c.process_mode = PROCESS_MODE_PAUSABLE; avant.call(c); jeu.add_child(c); jeu.choses.append(c); C[id] = c; return c
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	inter.append({"p": Vector3(-1410, 0, 38.6), "r": 2.4, "txt": "Ressortir sur le parvis", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Ciel.PORTE + Vector3(0, 0, 4.6), PI)}); m.poser("reliure", -1410, 41.2, PI).scale = Vector3.ONE * 0.62
	# la salle des Balances : une nacelle vide, deux contrepoids. Au bout du premier, il faut deja penser au second
	_neuve("plateau", "v_nac", NACELLE, func(c: Chose) -> void: c.forme = "plateau_bouton"; c.etage = Vector2(-0.05, 8.25))
	for q: Array in [["v_plo1", Vector3(-1371.0, 5.0, 8.5)], ["v_plo2", Vector3(-1373.0, 9.5, -5.5)]]: _neuve("plateau", q[0], q[1], func(c: Chose) -> void: c.forme = "plateau_plomb"; c.plomb = 1; c.etage = Vector2(q[1].y - (4.0 if q[1].y < 6.0 else 4.3), q[1].y))
	jeu._coffre("coffre42", -1361.4, 7.6, -2.4, 45)
	# la salle des Jumeaux : un coussin dans un petit carre, l'autre derriere les aiguilles, avec un long chemin
	for i in 27: var z := -9.0 + i; m.poser("aiguille_plantee", -1447.5, z, i * 1.3, 0.9)
	m.boite(Vector3(-1447.5, 3.0, 4.0), Vector3(0.3, 6.0, 27.0))
	for q: Array in [["v_co1", Vector3(-1442.0, 0.67, 5.6)], ["v_co2", Vector3(-1451.0, 0.67, 9.5)]]: _neuve("caisse", q[0], q[1], func(c: Chose) -> void: c.forme = "caisse_cousue"; c.cousu = true)
	C.v_co1.bornes = Rect2(-1445.4, 2.0, 5.0, 5.0); C.v_co2.bornes = Rect2(-1451.3, 0.2, 0.6, 9.6); C.v_co2.zones = [Rect2(-1456.3, 0.2, 5.6, 0.6)]
	for q: Array in [[-1442.9, 4.5, 6.6, 6.6], [-1451.0, 5.0, 1.9, 11.0], [-1454.4, 0.5, 5.2, 1.9]]: _cadre(q[0], q[1], q[2], q[3])
	R.pan1 = m.poser("dalle", PAN.x, PAN.z, 0.0, 0.8); R.pan2 = m.poser("dalle", PAN2.x, PAN2.z, 0.0, 0.8)
	# la salle des Marges : trois pages, trois bornes, un seul ordre
	for i in 3:
		var a: float = deg_to_rad([95.0, 130.0, 165.0][i]); _neuve("borne", "v_mb%d" % i, MILIEU + Vector3(cos(a) * 13.5, 0, sin(a) * 13.5), func(_c: Chose) -> void: pass)
	for i in 3: _neuve("ile", "v_mg%d" % i, MILIEU + [Vector3(-7, 0, 5.5), Vector3(-1.5, 0, 7.5), Vector3(-6.2, 0, 1.1)][i], func(c: Chose) -> void: c.forme = "marge%d" % (i + 1); c.grand = 3.4; c.plonge = true; c.tient = true; c.buts = {"v_mb0": place(2), "v_mb1": place(0), "v_mb2": place(1)})
	var il := m.poser("ilot_livre", MILIEU.x, MILIEU.z); il.position.y = 0.0; m.boite(MILIEU + Vector3.DOWN * 0.6, Vector3(3.5, 1.2, 3.5))
	# les bobines ; les deux dernieres dorment dans une cage d'epingles
	for i in 3:
		var p: Vector3 = FILS[i]; var b := m.poser(MODELES[i], p.x, p.z); b.position.y = p.y; R["fil%d" % i] = b
		inter.append({"p": p, "r": 2.1, "txt": "Prendre le fil " + NOMS[i], "si": func() -> bool: return not Etat.fait(TAGS[i]) and _libre(i), "f": _prendre.bind(i)})
		inter.append({"p": p, "r": 2.1, "txt": "Se laisser porter jusqu'à la grande salle", "si": func() -> bool: return Etat.fait(TAGS[i]), "f": func() -> void: jeu.sylve._aller(Vector3(-1410, 0, 7.0), 0.0)})
		if i == 0: continue
		var ca := Node3D.new(); ca.position = p; m.noeuds.livre.add_child(ca); R["cage%d" % i] = ca; for k in 9: var e := Modele.creer("epingle"); ca.add_child(e); var a := TAU * k / 9.0; e.position = Vector3(cos(a) * 0.95, 0, sin(a) * 0.95)
		R["mur%d" % i] = m._cyl(p, 1.0, 2.4)
	for q: Array in [["jumeaux", -1438.4, -2.4], ["marges", -1432.2, -29.6]]:
		var n := m.poser("cloche", q[1], q[2]); m._cyl(Vector3(q[1], 0, q[2]), 0.25, 2.4); inter.append({"p": Vector3(q[1], 0, q[2]), "r": 1.9, "txt": "Tirer la cloche : tout remettre en place", "si": func() -> bool: return jeu.arene.is_empty(), "f": _ranger.bind(q[0], n)})
	R.grille = m.poser("grille_livre", GRILLE.x, GRILLE.z); R.grille_col = m.boite(GRILLE + Vector3.UP * 3, Vector3(13, 6, 0.6))
	# la page du fond, et ses oeillets
	R.fente = m.poser("dechirure", SALLE.x, SALLE.z); R.fente.position.y = 0.05; R.fente.visible = false
	for i in 6: var c := _neuve("borne", "v_oe%d" % i, SALLE + Vector3((i % 3 - 1) * 5.2, 0, -2.6 if i < 3 else 2.6), func(_c: Chose) -> void: pass); oeils.append(c)
	if Etat.finesse > 0: for q: Array in [[Vector3(-1410, 5, 0), 20.0, 1.0], [Vector3(-1372, 8, 2), 17.0, 1.1], [Vector3(-1448, 6, 4), 17.0, 1.0], [Vector3(-1444, 7, -38), 18.0, 1.1], [SALLE + Vector3.UP * 7, 24.0, 1.1]]: _lampe(q[0], q[1], q[2])
func _lampe(p: Vector3, r: float, f: float) -> void: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#ffe2b8"); l.shadow_enabled = false; l.position = p; m.noeuds.livre.add_child(l)
func _cadre(x: float, z: float, l: float, p: float) -> void: # un point de couture tout autour
	for k: float in [-1.0, 1.0]:
		for i in roundi(l): m.poser("couture", x - l / 2 + (i + 0.5) * l / roundi(l), z + k * p / 2)
		for i in roundi(p): m.poser("couture", x + k * l / 2, z - p / 2 + (i + 0.5) * p / roundi(p), PI / 2)
func _libre(i: int) -> bool: return i == 0 or Etat.fait(["", "v_jumeaux", "v_marges"][i])
func _prendre(i: int) -> void:
	var id: String = TAGS[i]; if Etat.fait(id): return
	Etat.faire(id); var n := nombre(); Sons.jouer("resolu", FILS[i]); Fx.gerbe(jeu, FILS[i] + Vector3.UP * 0.7, TEINTES[i], 34, 5.0, 0.1, 1.0); Fx.onde(jeu, FILS[i], 3.4, TEINTES[i], 0.7); jeu._xp(200)
	jeu.hud.toast("Le fil %s ! (%d sur 3)" % [NOMS[i], n] if n < 3 else "Les trois fils sont là : la couverture du fond se laisse recoudre, et s'ouvre !"); jeu.fil.vider_choses(); jeu.garder()
func _ranger(s: String, n: Node3D) -> void:
	Sons.jouer("cloche", n.position); jeu.fil.vider_choses()
	if s == "jumeaux":
		for k: String in ["v_co1", "v_co2"]: C[k].revenir()
	elif not Etat.fait("v_marges"): _detacher()
func _detacher() -> void: for i in 3: var c: Chose = C["v_mg%d" % i]; c.amarre = false; c.lieu = ""; c.actif = true
func naitre() -> void:
	if is_instance_valid(chef): chef.ranger(); jeu.ennemis.erase(chef); chef.queue_free()
	chef = null; R.fente.visible = false; for o in oeils: o._presence(false)
	if Etat.fait("v_ciseau"): return
	chef = GrandCiseau.new(); chef.jeu = jeu; chef.process_mode = PROCESS_MODE_PAUSABLE; chef.centre_salle = SALLE; chef.position = SALLE + Vector3(0, 0, -5.0); jeu.add_child(chef); chef.mur(true)
func remettre() -> void:
	naitre(); _portes(1.0); dit = {}; _detacher(); if Etat.fait("v_marges"): _amarrer()
func _amarrer() -> void: for i in 3: var c: Chose = C["v_mg%d" % i]; c.amarre = true; c.actif = false; c.lieu = ["v_mb1", "v_mb2", "v_mb0"][i]; c.position = place(i)
func _portes(k: float) -> void:
	var o := nombre() == 3; if o and k < 1.0 and R.grille.position.y > -0.05: Sons.jouer("porte", R.grille.position); jeu.secouer(0.15)
	R.grille.position.y = lerpf(R.grille.position.y, -6.4 if o else 0.0, k); R.grille_col.disabled = o; for i in 3: R.grille.find_child("tag%d" % i, true, false).visible = Etat.fait(TAGS[i]); R["fil%d" % i].visible = not Etat.fait(TAGS[i])
	for i: int in [1, 2]: var l := _libre(i); R["cage%d" % i].position.y = lerpf(R["cage%d" % i].position.y, -2.2 if l else 0.0, k); R["mur%d" % i].disabled = l
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func _sur(c: Chose, p: Vector3) -> bool: return Vector2(c.position.x - p.x, c.position.z - p.z).length() < 0.85
func _ouvrir(id: String, p: Vector3) -> void: Etat.faire(id); jeu._xp(220); jeu.secouer(0.15); Sons.jouer("resolu", p); Sons.jouer("porte", p); jeu.hud.toast("Les épingles s'enfoncent : la bobine est libre."); jeu.garder()
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return
	t += dt; _portes(1 - exp(-2.4 * dt)); var s := ou(p); for i in 3: R["fil%d" % i].rotation.y = t * 0.8
	for k: String in ["v_nac", "v_plo1", "v_plo2"]: C[k].hors = s != "balances"
	for k: String in ["v_co1", "v_co2"]: C[k].hors = s != "jumeaux"
	for i in 3: C["v_mg%d" % i].hors = s != "marges"; C["v_mb%d" % i].hors = s != "marges"
	if s == "balances" and C.v_nac.position.y > 3.9 and C.v_nac.position.y < 4.4 and C.v_nac.porte_heros(): _indice("bout", "Le contrepoids touche le bas. Il y en a un autre, plus haut...")
	if s == "jumeaux":
		var a := _sur(C.v_co1, PAN); var b := _sur(C.v_co2, PAN2)
		for q: Array in [[R.pan1, a], [R.pan2, b]]: var y := -0.10 if q[1] else 0.0; if absf(q[0].position.y - y) > 0.09 and y < 0.0: Sons.jouer("dalle", q[0].position)
		for q: Array in [[R.pan1, a], [R.pan2, b]]: q[0].position.y = move_toward(q[0].position.y, -0.10 if q[1] else 0.0, dt * 0.5)
		if a and b and not Etat.fait("v_jumeaux"): _ouvrir("v_jumeaux", FILS[1])
	if s == "marges" and not Etat.fait("v_marges"): _marges()
func _marges() -> void:
	var L: Array = range(3).map(func(i: int) -> Chose: return C["v_mg%d" % i])
	for c: Chose in L:
		var o: Chose = jeu.fil.autre(c); if o != null and not c.amarre and L.any(func(x: Chose) -> bool: return x != c and x.amarre and x.lieu == o.id): jeu.fil.vider_choses(); Sons.jouer("non", c.position); jeu.hud.toast("Cette place est déjà prise. Une autre borne ?"); return
	if not L.all(func(c: Chose) -> bool: return c.amarre): return
	if L[0].lieu == "v_mb1" and L[1].lieu == "v_mb2" and L[2].lieu == "v_mb0": _ouvrir("v_marges", MILIEU)
	else: _detacher(); Sons.jouer("non", MILIEU); jeu.secouer(0.12); jeu.hud.toast("Le livre tousse : les pages sont dans le désordre. Du bord vers le milieu : un, deux, trois.")
func refuge() -> Vector3:
	match ou(jeu.heros.global_position):
		"fond": return Vector3(-1410, 0.3, -53.0)
		"couloir": return Vector3(-1410, 0.3, -20.0)
		"balances": return Vector3(-1384, 0.3, 2.0)
		"jumeaux": return Vector3(-1437, 0.3, 3.0)
		"marges": return Vector3(-1433.0, 0.3, -27.0)
	return Vector3(-1410, 0.3, 6) if Etat.fait("v_r_hall") and jeu.heros.global_position.z < 12.0 else Vector3(-1410, 0.3, 34)
func histoire(p: Vector3) -> bool:
	var s := ou(p); if not Etat.fait("v_dedans"): return _dire("v_dedans", [["haru", "Des pages, du sol au plafond. On est DANS le livre."], ["nilwen", "Il se tient tout seul. Enfin, il se tenait."], ["haru", "La couverture du fond est fermée. Trois œillets, et plus de fil dedans."], ["nilwen", "Trois fils coupés. Regarde les bouts : bien droits. C'est presque joli."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6 and (c.id != "v_r_fond" or nombre() == 3): jeu._lancer_combat(c); return true
	if not Etat.fait("v_l1") and s == "balances" and p.x > -1385.0: return _dire("v_l1", [["haru", "Des boutons pendus au plafond. Un vide, en bas. Deux autres, avec un gros plomb dessus."], ["nilwen", "Et la bobine rouge est tout là-haut, évidemment."], ["haru", "Papi pesait ses livres comme ça. Un plateau descend, l'autre monte. Il suffit que les deux tiennent au même fil."]])
	if not Etat.fait("v_l2") and s == "jumeaux" and p.x < -1434.5: return _dire("v_l2", [["nilwen", "Deux coussins jumeaux. L'autre est derrière les aiguilles, et je ne passe pas."], ["haru", "Celui-ci n'a presque pas de place. Et l'autre a tout un chemin à faire."], ["nilwen", "Alors il arrivera au bord avant que l'autre ait fini."], ["haru", "Un fil, ça se noue. Et ça se dénoue, aussi. On n'est pas obligé de tout tirer d'un coup."]])
	if not Etat.fait("v_l3") and s == "marges" and p.z < -25.0: return _dire("v_l3", [["haru", "Trois morceaux de page à la dérive. Un bouton, deux boutons, trois boutons."], ["nilwen", "Et trois bornes au bord. Je parie que chacune tire vers un endroit différent."], ["haru", "Alors il y a un ordre. Un livre, ça se lit du bord vers le milieu."]])
	if not Etat.fait("v_fils") and nombre() == 3 and s in ["hall", "couloir"]: return _dire("v_fils", [["haru", "La couverture s'est ouverte."], ["???", "Qui recoud ?"], ["nilwen", "Euh... des gens très soigneux ?"], ["???", "J'ai coupé droit. J'ai TOUT coupé droit. Qui recoud ?"]])
	if is_instance_valid(chef) and chef.vivant and not Etat.fait("v_ciseau") and Etat.fait("v_r_fond") and p.z < -61.0:
		if not Etat.fait("v_chef"): return _dire("v_chef", [["ciseau", "Pas de fil ici. Ça dépasse."], ["haru", "Vous êtes le Grand Ciseau de Bobine."], ["ciseau", "Le livre s'arrête. Ce qui vient après dépasse. Je coupe ce qui dépasse. C'est mon travail."], ["nilwen", "Il y a des gens, sur ce qui dépasse !"], ["ciseau", "J'ai coupé. Elle n'a rien dit. J'ai recoupé, plus droit. Elle n'a rien dit. C'est que ce n'est pas encore bien."], ["haru", "Nilwen... il attend qu'on lui dise que c'est bien."], ["ciseau", "Vous dépassez."]], func() -> void: jeu.heros.combat = 4.0)
		jeu.combat = {"id": "grand_ciseau"}; jeu.camps.vider(); jeu._clore(SALLE, 15.4); jeu.ennemis.append(chef); chef.reveil(); Sons.musique("gardien_ciseau"); jeu.hud.banniere("LE GRAND CISEAU"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func sceau() -> void:
	Etat.faire("v_ciseau"); Etat.ajouter("coeur", 2); Etat.ajouter("page"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	jeu._xp(1900); jeu.semer_eclats(SALLE + Vector3(0, 1, 6), 40); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique(jeu._air()); await get_tree().create_timer(3.0, false).timeout
	if not jeu.joue or not Etat.fait("v_ciseau"): return
	jeu.ciel.placer(); jeu.hud.dire([["ciseau", "Ça tient ?"], ["haru", "Ça tient. On a laissé un peu de jeu. Sinon, ça craque."], ["ciseau", "Ce n'est pas droit."], ["haru", "Non."], ["ciseau", "...Et ce n'est pas mal coupé ?"], ["haru", "Ce n'est pas coupé du tout."], ["nilwen", "Clic. Il a fait clic. Je crois qu'il pleure."],
		["haru", "Viens. Tous les matins, quelqu'un ouvre sa boîte à couture et passe la main au fond. Elle te cherche."], ["ciseau", "Elle a dit que c'était bien ?"], ["haru", "Ça, c'est à elle de te le dire."]], func() -> void:
			if is_instance_valid(chef): Fx.gerbe(jeu, chef.centre(), Chose.COULEURS.lie, 40, 6.0, 0.12, 1.2); Sons.jouer("souffle", chef.global_position); chef.ranger(); jeu.ennemis.erase(chef); chef.queue_free(); chef = null
			jeu.hud.toast("Le Grand Ciseau est parti devant. Retrouve-le près de Bobine."); jeu.garder())
func objectif() -> String:
	if nombre() < 3: return "Retrouve les trois fils du livre (%d sur 3)" % nombre()
	return "Passe la couverture du fond" if not Etat.fait("v_ciseau") else "Retourne à Ourlebrume : Bobine attend quelqu'un"
func but() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var s := ou(p); var N := ["balances", "jumeaux", "marges"]
	if nombre() < 3:
		for i in 3: if not Etat.fait(TAGS[i]) and (s == N[i] or not s in N): return FILS[i] if s == N[i] else [Vector3(-1398, 0, 1), Vector3(-1422, 0, 1), Vector3(-1419, 0, -8)][i]
		return Vector3(-1410, 0, 2)
	return Vector3(-1410, 0, -66) if not Etat.fait("v_ciseau") else Vector3(-1410, 0, 38)
