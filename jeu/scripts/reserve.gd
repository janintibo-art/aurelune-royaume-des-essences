class_name Reserve extends Node
# La Grande Reserve, donjon du chapitre 4 : les gobelins y gardent les objets perdus. Trois etiquettes ouvrent la grille du fond.
const COMBATS := [
	{"id": "r_hall", "c": Vector3(-910, 0, 0), "r": 10.6, "niv": 13, "vagues": [["gluau", "chapardeur", "gluau"], ["garde", "chaman", "gobelin"]]},
	{"id": "r_arche", "c": Vector3(-936, 0, -26), "r": 7.8, "niv": 14, "vagues": [["faux_coffre", "gluau"], ["archer", "faux_coffre", "chaman"]]}]
const GRILLE := Vector3(-910, 0, -13); const PLATEAU := Vector2(-875.4, 2.0); const TAGS := ["r_tag1", "r_tag2", "r_tag3"]
var jeu; var m: Monde; var C := {}; var R := {}; var graine_t := 1.0; var leve := 0.0; var pese := 0.0; var salle := ""; var dit := {}; var lots: Array = []; var chef: Commissaire; const SALLE := Vector3(-910, 0, -70)
static func ici(p: Vector3) -> bool: return p.x < -830.0 and p.x > -985.0
func ou(p: Vector3) -> String:
	if p.x > -897.0: return "pesee" if p.z > -9.0 else "cheminee"
	if p.x < -923.0: return "manege" if p.z > -9.0 else "arche"
	return "comptoir" if p.z > 9.0 else ("hall" if p.z > -13.0 else ("trou" if p.z > -52.0 else "fond"))
func nombre() -> int: return TAGS.reduce(func(n: int, t: String) -> int: return n + int(Etat.fait(t)), 0)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	inter.append({"p": Vector3(166, 5, -82.6), "r": 2.6, "txt": "Entrer dans la Grande Réserve", "si": func() -> bool: return Etat.fait("b_aveu"), "f": _entrer})
	inter.append({"p": Vector3(-910, 0, 37.6), "r": 2.4, "txt": "Ressortir au Parvis", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Vector3(166, 5, -80.0), PI)}); m.poser("porte", -910, 39.6)
	# le Comptoir : les choses passent, pas les gens
	m.poser("comptoir_reserve", -914.4, 30.6, 0.9); m.boite(Vector3(-914.4, 0.6, 30.6), Vector3(3.4, 1.2, 1.0), 0.9)
	for i in 5: m.poser("rail", -911.6, 24.2 - i * 3.0).position.y = 0.03
	C.wagon = jeu._chose("wagonnet", "r_wagon", Vector3(-911.6, 0.9, 24.4)); C.wagon.but = Vector3(-911.6, 0.9, 11.9)
	C.caisse = jeu._chose("caisse", "r_caisse", Vector3(-909.98, 0.67, 24.4)); C.caisse.prises = [C.wagon]; C.caisse.bornes = Rect2(-911.0, 8.6, 5.4, 4.4)
	var pa := m.poser("panneau_gens", -911.2, 18.0); pa.position.y = 1.5; m.boite(Vector3(-911.2, 3.9, 18.0), Vector3(5.0, 4.2, 0.4)); R.dalle = m.poser("dalle_poids", -909.98, 11.9)
	R.pont = m.poser("passerelle", -907.6, 18.0); R.pont_col = m.boite(Vector3(-907.6, -0.2, 18.0), Vector3(2.6, 0.4, 9.4))
	# la Pesee : une seule caisse tient sur le plateau, et il faut quatre
	C.a = jeu._chose("caisse", "r_a", Vector3(-880.4, 0.67, 2.0)); C.b = jeu._chose("caisse", "r_b", Vector3(-884.6, 0.67, 2.0)); C.a.prises = [C.b]; for k: String in ["a", "b"]: C[k].bornes = Rect2(-887.4, 1.7, 12.0, 0.6)
	R.plateau = m.poser("dalle_poids", PLATEAU.x, PLATEAU.y); R.balance = m.poser("balance_poids", -877.0, -3.4, 0.0); m.boite(Vector3(-877.0, 1.1, -3.4), Vector3(1.3, 2.2, 0.9)); var l := Label3D.new(); l.font_size = 84; l.pixel_size = 0.006; l.modulate = Color("#5a3530"); l.outline_size = 0; l.position = Vector3(0, 2.7, 0.18); R.balance.add_child(l); R.poids = l
	# le Manege : arreter les etageres au bon moment
	C.manege = jeu._chose("manege", "r_manege", Vector3(-938, 0, 2)); C.tourne = jeu._chose("caisse", "r_tourne", Vector3(-935, 0.67, 2)); C.tourne.porteur = C.manege
	R.crachoir = m.poser("crachoir", -935.4, 9.6, PI); m.boite(Vector3(-935.4, 0.6, 9.7), Vector3(1.0, 1.2, 1.6)); m.poser("rayonnage2", -932.7, 0.2, -PI / 2, 0.62); m.boite(Vector3(-932.7, 2.5, 0.2), Vector3(0.6, 5.0, 1.7))
	R.gong = m.poser("gong", -931.4, -4.4, atan2(-6.0, 5.0)); R.gong.find_child("givre", true, false).visible = false; m.boite(Vector3(-931.4, 1.2, -4.8), Vector3(2.0, 2.4, 0.5), atan2(-6.0, 5.0)); jeu.tirs.cloche("r_gong", R.gong, func() -> void: _tag(1))
	# la Cheminee : la vapeur leve la caisse, la glu la garde en haut
	C.source = jeu._chose("source", "r_source", Vector3(-880.4, 0.05, -32.8)); C.source.cage = true; C.monte = jeu._chose("caisse", "r_monte", Vector3(-880.4, 0.70, -32.8)); C.monte.chauffe = func() -> float: return 2.86 if C.source.essence == "brulant" else 0.0
	C.monte.seul = "collant"; C.monte.ambres = [Vector3(-880.4, 4.4, -31.9)]; m.poser("poteau_colle", -880.4, -31.6)
	m.poser("caisse_haute", -878.3, -30.0, 0.6); m.boite(Vector3(-878.3, 0.7, -30.0), Vector3(1.4, 1.4, 1.4), 0.6)
	# les trois etiquettes
	for i in 3: var q: Vector3 = [Vector3(-875.0, 1.2, -1.8), Vector3(-930.4, 0.0, -2.0), Vector3(-884.0, 5.6, -38.6)][i]; var e := Modele.creer("etiquette"); e.position = Vector3(q.x, m.sol(q.x, q.z) + 0.3, q.z); m.noeuds.reserve.add_child(e); R["tag%d" % i] = e
	inter.append({"p": Vector3(-884.0, 5.6, -38.4), "r": 2.4, "txt": "Prendre l'étiquette", "si": func() -> bool: return not Etat.fait("r_tag3"), "f": func() -> void: _tag(2)})
	for q: Vector3 in [Vector3(-915.4, 0, -65.0), Vector3(-904.6, 0, -65.0), Vector3(-910, 0, -76.6)]: var c: Chose = Chose.new(); c.jeu = jeu; c.genre = "estrade"; c.id = "r_lot%d" % lots.size(); c.forme = "estrade"; c.demi = Vector3(1.7, 0.03, 1.7); c.rayon = 1.9; c.position = q + Vector3.UP * 0.03; c.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(c); jeu.choses.append(c); c.boite.disabled = true; lots.append(c)
	for i in 2: C["lot%d" % i] = jeu._chose("caisse", "r_lotc%d" % i, Vector3(-917.0 + 14.0 * i, 0.67, -72.0)); C["lot%d" % i].bornes = Rect2(-919, -79, 18, 18)
	R.grille = m.poser("grille_reserve", GRILLE.x, GRILLE.z); R.grille_col = m.boite(GRILLE + Vector3.UP * 3, Vector3(13, 6, 0.6))
	for q: Array in [["comptoir", -905.4, 29.0], ["pesee", -887.4, 7.6], ["cheminee", -889.6, -22.6]]:
		var n := m.poser("cloche", q[1], q[2]); m._cyl(Vector3(q[1], 0, q[2]), 0.25, 2.4); inter.append({"p": Vector3(q[1], 0, q[2]), "r": 1.9, "txt": "Tirer la cloche : tout remettre en place", "si": func() -> bool: return jeu.arene.is_empty(), "f": _ranger.bind(q[0], n)})
	if Etat.finesse > 0: for q: Array in [[Vector3(-910, 5, 0), 20.0, 1.5], [Vector3(-882, 4.5, 2), 13.0, 1.2], [Vector3(-938, 4.5, 2), 14.0, 1.2], [Vector3(-884, 6, -27), 13.0, 1.1]]: _lampe(q[0], q[1], q[2])
func _lampe(p: Vector3, r: float, f: float) -> void: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#ffc26a"); l.shadow_enabled = false; l.position = p; m.noeuds.reserve.add_child(l)
func _entrer() -> void: await jeu.sylve._aller(Vector3(-910, 0, 34.4), 0.0); jeu.hud.banniere("LA GRANDE RÉSERVE")
func _ranger(s: String, n: Node3D) -> void:
	Sons.jouer("cloche", n.position); for k: String in {"comptoir": ["wagon", "caisse"], "pesee": ["a", "b"], "cheminee": ["monte", "source"]}[s]:
		var c: Chose = C[k]; if c.essence != "": c.sceller("")
		c.revenir()
func _tag(i: int) -> void:
	var id: String = TAGS[i]; if Etat.fait(id): return
	Etat.faire(id); var n := nombre(); var e: Node3D = R["tag%d" % i]; Fx.gerbe(jeu, e.global_position + Vector3.UP * 0.6, Color("#ffe27a"), 30, 5.0, 0.09, 1.0); Fx.onde(jeu, e.global_position, 3.0, Color("#ffe27a"), 0.6); Sons.jouer("resolu", e.global_position); jeu._xp(80)
	if i == 1: var f: Node3D = R.gong.find_child("fleur", true, false); Sons.jouer("cloche", R.gong.position); var w := f.create_tween(); for k in 5: w.tween_property(f, "rotation:x", 0.4 * (1 if k % 2 == 0 else -1) / (k + 1.0), 0.16)
	jeu.hud.toast("Étiquette retrouvée ! (%d sur 3)" % n if n < 3 else "Les trois étiquettes sont là : la grille du fond s'ouvre !"); jeu.garder()
func naitre() -> void:
	if is_instance_valid(chef): jeu.ennemis.erase(chef); chef.queue_free()
	chef = Commissaire.new(); chef.jeu = jeu; chef.process_mode = PROCESS_MODE_PAUSABLE; chef.centre_salle = SALLE; chef.position = SALLE + Vector3(0, 0, -9.0); jeu.add_child(chef); chef.vivant = not Etat.fait("r_fin"); chef.visible = chef.vivant; chef.mur(chef.vivant)
func remettre() -> void: naitre(); _portes(1.0); graine_t = 1.0; dit = {}
func _portes(k: float) -> void:
	var o := nombre() == 3; var y := -6.4 if o else 0.0; if o and k < 1.0 and R.grille.position.y > -0.05: Sons.jouer("porte", R.grille.position); jeu.secouer(0.15)
	R.grille.position.y = lerpf(R.grille.position.y, y, k); R.grille_col.disabled = o; for i in 3: R.grille.find_child("tag%d" % i, true, false).visible = Etat.fait(TAGS[i]); R["tag%d" % i].visible = not Etat.fait(TAGS[i])
	var p := Etat.fait("r_pont"); R.pont.position.y = lerpf(R.pont.position.y, 0.0 if p else -3.4, k); R.pont_col.disabled = not p
	if p: m.ponts["r_comptoir"] = [Rect2(-908.9, 13.3, 2.6, 9.4), 0.0]
	else: m.ponts.erase("r_comptoir")
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return
	_portes(1 - exp(-2.4 * dt)); salle = ou(p); for c: Chose in lots: c.hors = salle != "fond" or chef.phase != 1 or not chef.vivant
	for i in 2: C["lot%d" % i].hors = salle != "fond"
	for q: Array in [["comptoir", ["wagon", "caisse"]], ["pesee", ["a", "b"]], ["manege", ["manege", "tourne"]], ["cheminee", ["source", "monte"]]]: for k: String in q[1]: C[k].hors = q[0] != salle
	for i in 3: R["tag%d" % i].rotation.y = jeu.t * 1.2; R["tag%d" % i].scale = Vector3.ONE * (1.0 if i != 0 else 0.9)
	# le Comptoir
	var c: Chose = C.caisse; var sur := Vector2(c.position.x + 909.98, c.position.z - 11.9).length() < 0.65; R.dalle.find_child("plateau", true, false).position.y = lerpf(R.dalle.find_child("plateau", true, false).position.y, -0.06 if sur and not c.tenu() else 0.07, 1 - exp(-10 * dt))
	if sur and not Etat.fait("r_pont"):
		if c.tenu():
			if C.wagon.position.distance_to(C.wagon.but) < 0.1: _indice("tenu", "La caisse est retenue par la glu : elle ne pèse pas sur la dalle. Efface COLLANT.")
		elif absf(c.vy) < 0.1 and c.essence != "leger": Etat.faire("r_pont"); Sons.jouer("dalle", R.dalle.position); Sons.jouer("bati", R.pont.position); jeu.secouer(0.15); Fx.gerbe(jeu, Vector3(-907.6, 0.2, 18), Color("#efe6cf"), 40, 5.0, 0.14, 1.0); jeu._xp(40); jeu.garder()
	# la Pesee
	var n := 0; for k: String in ["a", "b"]: var x: Chose = C[k]; if Vector2(x.position.x, x.position.z).distance_to(PLATEAU) < 0.45 and x.position.y < 1.0: for y: Chose in x.bloc(): n += y.poids()
	pese = lerpf(pese, n, 1 - exp(-8 * dt)); R.poids.text = "%d / 4" % n; R.poids.modulate = Color("#2f8a5a") if n >= 4 else Color("#5a3530"); R.plateau.find_child("plateau", true, false).position.y = 0.07 - 0.03 * pese
	if n >= 4 and not Etat.fait("r_tag1"): _tag(0)
	elif n == 3: _indice("trois", "Trois ! Il manque le poids d'une caisse. Et si l'autre s'accrochait à celle-ci ?")
	# le Manege crache un bouchon toutes les deux secondes
	if salle == "manege" and jeu.arene.is_empty() and not Etat.fait("r_tag2"):
		graine_t -= dt; if graine_t <= 0.0: graine_t = 1.9; jeu.tirs.tirer(Vector3(-935.4, 1.15, 8.3), Vector3(0, 0, -8.5), 9.0); jeu.tirs.L[-1]["bouchon"] = true; Fx.gerbe(jeu, Vector3(-935.4, 1.1, 8.4), Color("#efe6cf"), 6, 2.0)
func devie() -> void: _indice("devie", "Elle tourne trop vite : le bouchon part n'importe où. Il faudrait arrêter le manège.")
func bouche(p: Vector3) -> bool: return nombre() < 3 and absf(p.z - GRILLE.z) < 1.2 and absf(p.x - GRILLE.x) < 6.6
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if p.z < -50.0: return Vector3(-910, 0.3, -51.6)
	return Vector3(-910, 0.3, 5) if Etat.fait("r_hall") and p.z < 10.0 else Vector3(-910, 0.3, 33)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func histoire(p: Vector3) -> bool:
	if not Etat.fait("r_vu"): return _dire("r_vu", [["nilwen", "Des étagères jusqu'au plafond. Tout ce qui s'est perdu en Aurelune finit ici."], ["haru", "Un parapluie. Une couronne. Une seule chaussette. Encore une seule chaussette."], ["nilwen", "Les gobelins ne volent pas, Haru. Ils rangent. Regarde : chaque objet a son étiquette."], ["haru", "Et toutes les étiquettes sont blanches."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6: jeu._lancer_combat(c); return true
	if not Etat.fait("r_dit0") and p.z < 28.0 and p.z > 20.0: return _dire("r_dit0", [["haru", "« Tout passe, sauf les gens. » C'est clair."], ["nilwen", "Le wagonnet passe dessous, lui. Et il y a une dalle, de l'autre côté."], ["haru", "Il lui faudrait un passager, à ce wagonnet."]])
	if not Etat.fait("r_pik") and Etat.fait("r_hall") and p.z < -5.5 and absf(p.x + 910) < 7.0 and nombre() < 3: return _dire("r_pik", [["pik", "N'approchez pas ! C'est ma dette. Je la paie tout seul."], ["haru", "Pik ! Comment tu as traversé la grille ?"], ["pik", "Entre les barreaux. Je suis petit. C'est pratique quand on veut fuir."], ["nilwen", "Et tu veux fuir ?"], ["pik", "...Non. Pas cette fois. Les pages sont au fond. Il y a quelqu'un qui les vend."], ["haru", "J'ai signé, Pik. Ta dette, c'est la mienne aussi. Attends-nous."], ["pik", "Trois crochets, trois étiquettes. À l'est, à l'ouest, et en haut de la cheminée. Je te dois un indice."]])
	if not Etat.fait("r_dit1") and ou(p) == "pesee" and p.x > -890.0: return _dire("r_dit1", [["haru", "Une balance. Elle veut quatre, et il n'y a de la place que pour une caisse."], ["nilwen", "Une caisse pèse un. Avec LOURD, elle en pèse trois."], ["haru", "Trois et un... Il faudrait que la deuxième compte aussi, sans être sur le plateau."]])
	if not Etat.fait("r_dit2") and ou(p) == "manege": return _dire("r_dit2", [["haru", "Un manège d'étagères ! Et ce petit canon n'arrête pas de tirer des bouchons."], ["nilwen", "Il y a un gong, là-bas, derrière le rayonnage. Un bouchon qui rebondirait au bon endroit..."]])
	if not Etat.fait("r_dit3") and ou(p) == "cheminee" and p.z < -19.0: return _dire("r_dit3", [["haru", "La troisième étiquette est tout là-haut."], ["nilwen", "La vieille bouche de vapeur peut lever cette caisse. Mais pas une caisse avec quelqu'un dessus."], ["haru", "Et ce poteau est couvert de glu. La glu de Poisse. Elle est vraiment partout."]])
	if not Etat.fait("r_grille") and nombre() == 3 and ou(p) == "hall": return _dire("r_grille", [["nilwen", "La grille est ouverte."], ["haru", "Pik n'est plus là. Il n'a pas attendu."]])
	if Etat.fait("r_grille") and not Etat.fait("encre") and p.z < -14.6: return _dire("encre", [["nilwen", "Un gouffre d'encre. Il y avait un pont, ici. On voit encore les crochets."], ["haru", "Il y a une page, là. Toute noire."], ["???", "Trois mondes. Le tien, celui d'avant, et celui où tu n'es jamais venu."], ["haru", "Elle m'attire ! Nilwen !"]], func() -> void: jeu.avant.montrer(); jeu.avant.basculer(2, "n_res"))
	if chef.vivant and Etat.fait("r_trou") and p.z < -57.5:
		if not Etat.fait("r_chef"): return _dire("r_chef", [["commissaire", "Approchez, approchez ! Noms d'occasion, souvenirs dépareillés, enfances à peine entamées !"], ["pik", "C'est lui. Le client sans visage. C'est à lui que j'ai vendu les masques."], ["commissaire", "Ah ! Mon fournisseur ! Je vous fais un prix sur votre propre nom ?"], ["haru", "Rien de tout ça n'est à vendre."], ["commissaire", "Tout est à vendre, jeune homme. Une fois !"]])
		jeu.combat = {"id": "commissaire"}; jeu.camps.vider(); jeu._clore(SALLE, 13.4); jeu.ennemis.append(chef); chef.reveil(); Sons.musique("gardien_commissaire"); jeu.hud.banniere("UNE FOIS !"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func sceau() -> void:
	Etat.faire("r_fin"); Etat.ajouter("coeur"); Etat.ajouter("page"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	for c: Chose in lots + [C.lot0, C.lot1]: if c.essence != "": c.sceller(""); jeu.posees.erase(c)
	jeu._xp(700); jeu.semer_eclats(chef.centre(), 28); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique("reserve"); await get_tree().create_timer(3.0, false).timeout
	if not jeu.joue: return
	for i in 6: Fx.gerbe(jeu, SALLE + Vector3(randf_range(-6, 6), randf_range(1, 5), randf_range(-6, 6)), Color("#fff3dc"), 16, 4.0, 0.12, 2.0, -0.5)
	jeu.avant.montrer(); jeu.bazar.placer(); jeu.hud.dire([["pik", "Zita. Z, I, T, A. Il est à elle. Je le lui rapporte moi-même."], ["haru", "Et ta boutique ? Tes deux chaussettes ?"], ["pik", "Il est mort avant d'encaisser. C'est la meilleure affaire de ma vie."], ["nilwen", "Tous ces papiers qui volent... ce sont des noms. Ils rentrent chez eux."], ["haru", "Pas tous. Il en manque. Ils sont restés dans l'Encre."], ["pik", "Alors on les cherchera. Mais d'abord, je dois dire quelque chose à quelqu'un. Devant tout le monde."]], func() -> void: jeu.garder())
func objectif() -> String:
	if not Etat.fait("r_pont"): return "Fais passer la caisse sur la dalle, de l'autre côté"
	if nombre() < 3: return "Retrouve les étiquettes de la Réserve (%d sur 3)" % nombre()
	if not Etat.fait("r_trou"): return "Passe la grille du fond, et retrouve Pik" if not Etat.fait("encre") else "Repasse dans l'Encre, près de la page noire"
	if Etat.fait("b_fin"): return "La Réserve est calme. Fouille les étagères, ou ressors au Parvis"
	return "Arrête la vente, au fond de la Réserve" if not Etat.fait("r_fin") else "Retourne au Bazar : Pik a quelque chose à dire"
func but() -> Vector3:
	if not Etat.fait("r_pont"): return C.wagon.position
	if not Etat.fait("r_tag1"): return Vector3(-882, 0, 2)
	if not Etat.fait("r_tag2"): return Vector3(-931, 0, 2)
	return Vector3(-880.4, 0, -30.4) if not Etat.fait("r_tag3") else (Vector3(-910, 0, -17) if not Etat.fait("r_trou") else (Vector3(-910, 0, -62) if not Etat.fait("r_fin") else Vector3(-910, 0, 37)))
