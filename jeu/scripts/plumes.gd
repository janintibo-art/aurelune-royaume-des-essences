class_name Plumes extends Node
# L'interieur de l'Encrier renverse, donjon du chapitre 9. Trois plumes : les Caisses, le Vide, la salle Noire. Au fond, la Rature.
const ENTREE := Vector3(-1580, 0, 35.4); const SALLE := Vector3(-1580, 0, -76); const GRILLE := Vector3(-1580, 0, -14.4); const TAGS := ["p_pl1", "p_pl2", "p_pl3"]; const MODELES := ["plume_or", "plume_bleue", "plume_noire"]; const NOMS := ["dorée", "bleue", "noire"]; const TEINTES := [Color("#ffd25a"), Color("#6abcff"), Color("#a58cff")]
const COMBATS := [
	{"id": "p_e_hall", "c": Vector3(-1580, 0, 0), "r": 11.6, "niv": 31, "vagues": [["gomme", "copie", "gomme"], ["compas", "copie", "gomme"]]},
	{"id": "p_e_fond", "c": Vector3(-1580, 0, -37), "r": 8.4, "niv": 32, "vagues": [["compas", "gomme", "compas"], ["copie", "compas", "copie", "chaman"]]}]
const PLUME := [Vector3(-1531.8, 3.4, 2.0), Vector3(-1614, 0, -38), Vector3(-1627.0, 0, 7.4)]
const DALLES := [Vector3(-1547.0, 0, -5.4), Vector3(-1550.4, 0, 7.4), Vector3(-1541.6, 0, 9.6)]; const VIDE := Vector3(-1614, 0, -38)
const PAS := [[0, 0], [1, 0], [1, -1], [1, -2], [2, -2], [3, -2], [4, -2], [4, -1], [4, 0], [5, 0], [6, 0], [6, 1], [7, 1], [7, 2], [1, 1], [1, 2], [2, 2], [3, 2], [5, -2], [6, -2], [7, -2]] # les pas de la salle Noire ; les derniers ne menent nulle part
var jeu; var m: Monde; var R := {}; var C := {}; var dit := {}; var chef: LaRature; var t := 0.0; var pas: Array = []; var geantes: Array = []; var appui := [false, false, false]
static func ici(p: Vector3) -> bool: return p.x < -1490.0 and p.x > -1650.0
static func noire(p: Vector3) -> bool: return ici(p) and p.x < -1606.4 and p.z > -14.0
func ou(p: Vector3) -> String:
	if p.x > -1566.0: return "caisses"
	if p.x < -1594.0: return "noire" if p.z > -14.0 else "vide"
	return "entree" if p.z > 14.0 else ("hall" if p.z > -14.0 else ("couloir" if p.z > -56.0 else "fond"))
func nombre() -> int: return TAGS.reduce(func(n: int, x: String) -> int: return n + int(Etat.fait(x)), 0)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	inter.append({"p": Vector3(-1580, 0, 38.6), "r": 2.4, "txt": "Ressortir de l'encrier", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Vector3(1004.4, 12, -30.6), 0.7)}); m.poser("derniere_page", -1580, 41.0, PI)
	# la salle des Caisses : trois dalles, une corniche, quatre gouttes
	for i in 3: R["dalle%d" % i] = m.poser("dalle", DALLES[i].x, DALLES[i].z, 0.0, 0.8)
	jeu._coffre("coffre43", -1546.6, 12.4, 2.6, 48)
	# la salle du Vide : une ile, et deux gommes geantes qui tournent autour
	var il := m.poser("ilot_livre", VIDE.x, VIDE.z); il.position.y = 0.0; m.boite(VIDE + Vector3.DOWN * 0.6, Vector3(3.5, 1.2, 3.5))
	for i in 2: var g := m.poser("gomme", VIDE.x, VIDE.z, 0.0, 1.9); geantes.append(g)
	# la salle Noire : des pas qu'une seule lanterne montre a la fois
	var i2 := m.poser("ilot_livre", PLUME[2].x, PLUME[2].z); i2.position.y = 0.0; m.boite(PLUME[2] + Vector3.DOWN * 0.6, Vector3(3.5, 1.2, 3.5))
	var qu := Modele.creer("trait_dalle"); m.noeuds.plumes.add_child(qu); qu.position = Vector3(-1606.8, 0.01, 3.0); m.boite(qu.position + Vector3.DOWN * 0.11, Vector3(2.3, 0.2, 2.3)) # le premier pas, toujours visible
	for q: Array in PAS:
		var p := Vector3(-1609.0 - 2.2 * q[0], 0.0, 3.0 + 2.2 * q[1]); var g := Modele.creer("trait_dalle"); m.noeuds.plumes.add_child(g); g.position = p; g.visible = false; var s := m.boite(p + Vector3.DOWN * 0.1, Vector3(2.3, 0.2, 2.3)); s.disabled = true; pas.append({"n": g, "s": s, "p": p, "o": false, "k": 0.0})
	for i in 3:
		var p: Vector3 = PLUME[i]; var b := m.poser(MODELES[i], p.x, p.z); b.position.y = p.y; R["plume%d" % i] = b
		inter.append({"p": p, "r": 2.1, "txt": "Prendre la plume " + NOMS[i], "si": func() -> bool: return not Etat.fait(TAGS[i]) and _libre(i), "f": _prendre.bind(i)})
		inter.append({"p": p, "r": 2.1, "txt": "Se laisser porter jusqu'à la grande salle", "si": func() -> bool: return Etat.fait(TAGS[i]), "f": func() -> void: jeu.sylve._aller(Vector3(-1580, 0, 7.0), 0.0)})
	var ca := Node3D.new(); ca.position = PLUME[0]; m.noeuds.plumes.add_child(ca); R.cage = ca; R.cage_mur = m._cyl(PLUME[0], 1.0, 2.4)
	for k in 9: var e := Modele.creer("barreau"); ca.add_child(e); var a := TAU * k / 9.0; e.position = Vector3(cos(a) * 0.95, 0, sin(a) * 0.95)
	R.grille = m.poser("grille_encre", GRILLE.x, GRILLE.z); R.grille_col = m.boite(GRILLE + Vector3.UP * 3, Vector3(13, 6, 0.6))
	for q: Array in [["planche", Vector3(-1587, 0, 6)], ["bolet", Vector3(-1573, 0, 6)], ["lanterne", Vector3(-1588, 0, -4)]]: # pour qui serait passe sans les retenir
		var c := ModeleOr.new(); c.jeu = jeu; c.quoi = q[0]; c.modele = q[0]; c.id = "me_" + q[0]; c.position = q[1] + Vector3.UP * float(Echo.L[q[0]].haut); c.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(c); jeu.choses.append(c); C[q[0]] = c
	if Etat.finesse > 0: for q: Array in [[Vector3(-1580, 5, 0), 20.0, 1.0], [Vector3(-1542, 7, 2), 17.0, 1.1], [Vector3(-1614, 6, -38), 18.0, 1.1], [SALLE + Vector3.UP * 7, 24.0, 1.1]]: _lampe(q[0], q[1], q[2])
func _lampe(p: Vector3, r: float, f: float) -> void: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#d8ccff"); l.shadow_enabled = false; l.position = p; m.noeuds.plumes.add_child(l)
func _libre(i: int) -> bool: return i > 0 or not appui.has(false)
func _prendre(i: int) -> void:
	var id: String = TAGS[i]; if Etat.fait(id): return
	Etat.faire(id); var n := nombre(); Sons.jouer("resolu", PLUME[i]); Fx.gerbe(jeu, PLUME[i] + Vector3.UP * 0.9, TEINTES[i], 34, 5.0, 0.1, 1.0); Fx.onde(jeu, PLUME[i], 3.4, TEINTES[i], 0.7); jeu._xp(240)
	jeu.hud.toast("La plume %s ! (%d sur 3)" % [NOMS[i], n] if n < 3 else "Les trois plumes sont là : le grand bouchon se soulève !"); jeu.garder()
func naitre() -> void:
	if is_instance_valid(chef): chef.ranger(); jeu.ennemis.erase(chef); chef.queue_free()
	chef = null; if Etat.fait("p_rature"): return
	chef = LaRature.new(); chef.jeu = jeu; chef.process_mode = PROCESS_MODE_PAUSABLE; chef.centre_salle = SALLE; chef.position = SALLE + Vector3(0, 0, -5.0); jeu.add_child(chef); chef.mur(true)
func remettre() -> void: naitre(); dit = {}; _portes(1.0)
func _portes(k: float) -> void:
	var o := nombre() == 3; if o and k < 1.0 and R.grille.position.y > -0.05: Sons.jouer("porte", R.grille.position); jeu.secouer(0.15)
	R.grille.position.y = lerpf(R.grille.position.y, -6.4 if o else 0.0, k); R.grille_col.disabled = o; for i in 3: R.grille.find_child("tag%d" % i, true, false).visible = Etat.fait(TAGS[i]); R["plume%d" % i].visible = not Etat.fait(TAGS[i])
	var l := _libre(0) or Etat.fait("p_pl1"); R.cage.position.y = lerpf(R.cage.position.y, PLUME[0].y - (2.3 if l else 0.0), k); R.cage_mur.disabled = l
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func _pese(p: Vector3) -> bool: # un croquis pose dessus, ou Haru
	var h: Vector3 = jeu.heros.global_position; if Vector2(h.x - p.x, h.z - p.z).length() < 0.9 and h.y < p.y + 0.6: return true
	return jeu.croquis.L.any(func(c: Echo) -> bool: return c.quoi != "planche" and Vector2(c.global_position.x - p.x, c.global_position.z - p.z).length() < 1.05 and c.global_position.y < p.y + 1.6)
func lanterne() -> Echo: # la derniere dessinee, seule a eclairer ici
	for i in range(jeu.croquis.L.size() - 1, -1, -1): if jeu.croquis.L[i].quoi == "lanterne": return jeu.croquis.L[i]
	return null
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return
	t += dt; _portes(1 - exp(-2.4 * dt)); var s := ou(p); for i in 3: R["plume%d" % i].rotation.y = t * 0.8
	for k: String in C: C[k].visible = not Etat.croquis.has(k)
	if s == "caisses":
		for i in 3: var a := _pese(DALLES[i]); if a != appui[i]: Sons.jouer("dalle", DALLES[i], 0.8); appui[i] = a
		if not appui.has(false) and not Etat.fait("p_pl1"): _indice("cage", "Les trois dalles tiennent : la cage est ouverte. Il te reste une goutte pour monter.")
	else: appui = [false, false, false]
	for i in 3: R["dalle%d" % i].position.y = move_toward(R["dalle%d" % i].position.y, -0.10 if appui[i] else 0.0, dt * 0.6)
	if s == "vide": _gommes(p)
	if s == "noire": _pas_noirs(dt)
func _gommes(h: Vector3) -> void: # elles passent et repassent : ce qu'elles touchent s'efface
	var calme := Etat.fait("p_pl2")
	for i in 2:
		var a := t * 0.42 + i * PI; var g: Node3D = geantes[i]; g.visible = not calme; if calme: continue
		var q := VIDE + Vector3(cos(a) * 6.4, -0.15 + 0.08 * sin(t * 3.0 + i), sin(a) * 6.4); g.position = q; g.rotation = Vector3(0, -a, 0) + Vector3(t * 3.0, 0, 0); var ce := q + Vector3.UP * 0.9
		for c: Echo in jeu.croquis.L.duplicate():
			var l := c.to_local(ce); var pr := c.to_global(l.clamp(-c.demi, c.demi)); if pr.distance_to(ce) < 1.15: jeu.croquis.retirer(c); Fx.gerbe(jeu, pr, Color("#ffc2d2"), 16, 4.0); _indice("efface", "Les grandes gommes effacent tout sur leur passage. Dessine juste après, et cours !")
		if h.distance_to(ce) < 1.4 and jeu.heros.mode != "ko": jeu.heros.recevoir(12.0, ce, true)
func _pas_noirs(dt: float) -> void:
	var la := lanterne()
	for c: Echo in jeu.croquis.L: if c.quoi == "lanterne" and c.lampe != null: c.lampe.visible = c == la
	for q: Dictionary in pas:
		var o := la != null and la.global_position.distance_to(q.p) < Echo.LUEUR; if o != q.o: q.o = o; q.s.set_deferred("disabled", not o); if o: Sons.jouer("nav", q.p, 0.35)
		q.k = move_toward(q.k, 1.0 if o else 0.0, dt * 4.0); q.n.visible = q.k > 0.01; q.n.scale = Vector3.ONE * maxf(q.k, 0.01)
func refuge() -> Vector3:
	match ou(jeu.heros.global_position):
		"fond": return Vector3(-1580, 0.3, -53.0)
		"couloir": return Vector3(-1580, 0.3, -20.0)
		"caisses": return Vector3(-1554, 0.3, 2.0)
		"vide": return Vector3(-1603.0, 0.3, -27.0)
		"noire": return Vector3(-1605.4, 0.3, 2.8)
	return Vector3(-1580, 0.3, 6) if Etat.fait("p_e_hall") and jeu.heros.global_position.z < 12.0 else Vector3(-1580, 0.3, 34)
func histoire(p: Vector3) -> bool:
	var s := ou(p); if not Etat.fait("p_dedans"): return _dire("p_dedans", [["haru", "On est dans l'encrier. Il est bien plus grand dedans."], ["nilwen", "Regarde les murs. Des dessins. Et tous sont barrés."], ["haru", "Un dragon à deux pattes. Un château sans porte. Une dame... elle, il l'a barrée dix fois."], ["nilwen", "Le bouchon du fond est fermé. Trois encoches, en forme de plume."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6 and (c.id != "p_e_fond" or nombre() == 3): jeu._lancer_combat(c); return true
	if not Etat.fait("p_e1") and s == "caisses" and p.x > -1555.0: return _dire("p_e1", [["haru", "Trois dalles. La cage de la plume s'ouvre si les trois sont tenues en même temps."], ["nilwen", "Et la plume est tout là-haut."], ["haru", "Quatre gouttes d'encre. Trois pour tenir... et une seule pour monter."], ["nilwen", "Alors choisis bien la quatrième."]])
	if not Etat.fait("p_e2") and s == "vide" and p.z < -25.0: return _dire("p_e2", [["nilwen", "Des gommes. Grandes comme des charrettes. Elles tournent en rond."], ["haru", "Elles effacent tout ce qui dépasse. Mais elles ne sont que deux, et le tour est long."], ["nilwen", "Donc on attend qu'elle passe..."], ["haru", "...et on dessine juste derrière elle."]])
	if not Etat.fait("p_e3") and s == "noire" and p.x < -1601.0: return _dire("p_e3", [["nilwen", "Je ne vois pas mes pieds. Haru ? Je ne vois pas non plus les tiens."], ["haru", "Il y a un chemin, dessous. Il faut une lanterne. Et l'encre est si noire ici qu'une seule suffit à peine : la nouvelle éteint l'ancienne."], ["nilwen", "Une lumière à la fois. Bon. Pose-la devant, et je tiens ta manche."]])
	if not Etat.fait("p_plumes") and nombre() == 3 and s in ["hall", "couloir"]: return _dire("p_plumes", [["haru", "Le bouchon s'est levé."], ["???", "Qui dessine ?"], ["nilwen", "Personne ! Enfin... lui."], ["???", "Il ne faut pas. On dessine, et après on raye. C'est toujours comme ça."]])
	if is_instance_valid(chef) and chef.vivant and not Etat.fait("p_rature") and Etat.fait("p_e_fond") and p.z < -61.0:
		if not Etat.fait("p_chef"): return _dire("p_chef", [["rature", "Tu as sa main. Le même trait, un peu trop appuyé."], ["haru", "Vous connaissiez mon grand-père."], ["rature", "Il m'a commencée onze fois. Un trait pour les cheveux. Rayé. Un trait pour le sourire. Rayé. Je suis tout ce qui reste quand on raye."], ["nilwen", "C'est pour ça que vous effacez les autres ?"], ["rature", "Je leur évite d'attendre. Recule, petit trait."]], func() -> void: jeu.heros.combat = 4.0)
		jeu.combat = {"id": "la_rature"}; jeu.camps.vider(); jeu.croquis.vider(); jeu._clore(SALLE, 15.4); jeu.ennemis.append(chef); chef.reveil(); Sons.musique("gardien_rature"); jeu.hud.banniere("LA RATURE"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func sceau() -> void:
	Etat.faire("p_rature"); Etat.ajouter("coeur", 2); Etat.ajouter("page"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	jeu._xp(2300); jeu.semer_eclats(SALLE + Vector3(0, 1, 6), 44); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique(jeu._air()); jeu.blanc.placer(); await get_tree().create_timer(3.0, false).timeout
	if not jeu.joue or not Etat.fait("p_rature"): return
	jeu.hud.dire([["rature", "Il y a... des couleurs. Sur mes mains."], ["haru", "Ce n'est pas parfait. J'ai raté l'oreille gauche."], ["rature", "Pourquoi est-ce qu'il m'a rayée ?"], ["haru", "Il y a un mot, au dos de la page. « Je n'arrive pas à la finir. Elle mérite mieux que moi. Je reviendrai demain. »"], ["rature", "Demain."],
		["haru", "Il n'est pas revenu. Il avait peur de te rater encore."], ["nilwen", "Il ne vous a pas rayée parce que vous étiez une erreur. Il vous a rayée parce qu'il tenait à vous."], ["rature", "Alors, je suis quoi ?"], ["haru", "Un brouillon. Comme moi. Comme tout le monde."], ["rature", "Il avait écrit un nom, tout en bas. Je l'ai barré moi-même. Plume."]], func() -> void:
			if is_instance_valid(chef): Fx.gerbe(jeu, chef.centre(), Chose.COULEURS.encore, 40, 6.0, 0.12, 1.2); Sons.jouer("souffle", chef.global_position); chef.ranger(); jeu.ennemis.erase(chef); chef.queue_free(); chef = null
			jeu.hud.toast("Plume est partie devant. Retrouve-la à Raturville."); jeu.garder())
func objectif() -> String:
	if nombre() < 3: return "Retrouve les trois plumes (%d sur 3)" % nombre()
	if jeu.combat.get("id", "") == "la_rature" and is_instance_valid(chef): return ["", "Donne-lui un dessin à rayer", "Éclaire la vraie Rature", "Redessine ce qui lui manque (%d sur 3)" % chef.points][chef.phase]
	return "Passe le grand bouchon" if not Etat.fait("p_rature") else "Retourne à Raturville : Plume t'y attend"
func but() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var s := ou(p); var N := ["caisses", "vide", "noire"]
	if nombre() < 3:
		for i in 3: if not Etat.fait(TAGS[i]) and (s == N[i] or not s in N): return PLUME[i] if s == N[i] else [Vector3(-1568, 0, 1), Vector3(-1589, 0, -8), Vector3(-1592, 0, 1)][i]
		return Vector3(-1580, 0, 2)
	return Vector3(-1580, 0, -66) if not Etat.fait("p_rature") else Vector3(-1580, 0, 38)
