class_name Abysse extends Node
# Le Temple des Marees, donjon du chapitre 6. Trois cloches ouvrent la grille : la salle des Marees, la salle du Courant, la salle des Vapeurs. Au fond, la Vieille Maree.
const ENTREE := Vector3(-1250, 0, 35.4); const SALLE := Vector3(-1250, 0, -76); const GRILLE := Vector3(-1250, 0, -14.4); const TAGS := ["w_cl1", "w_cl2", "w_cl3"]
const COMBATS := [
	{"id": "w_hall", "c": Vector3(-1250, 0, 0), "r": 11.6, "niv": 22, "vagues": [["bernicle", "voilette"], ["harponneur", "voilette", "harponneur"]]},
	{"id": "w_fond", "c": Vector3(-1250, 0, -37), "r": 8.4, "niv": 23, "vagues": [["voilette", "bernicle", "voilette"], ["harponneur", "brute", "harponneur"]]}]
const CLOCHES := [Vector3(-1204.4, 3, 2.0), Vector3(-1287.5, 0, 4.0), Vector3(-1284, 4.2, -48.6)]; const TONS := [0.8, 1.0, 1.26]; const TEINTES := [Color("#8ff6ff"), Color("#ffd27a"), Color("#ffb0d0")]
const ILE := Vector3(-1288, 0, 4); const HAUTE := 2.3; const BASSE := Monde.EAU; const ARCHE := -1213.5
var jeu; var m: Monde; var C := {}; var R := {}; var dit := {}; var chef: Maree; var maree_t := 0.0; var evts: Array = []; var cloches: Array = []
static func ici(p: Vector3) -> bool: return p.x < -1150.0 and p.x > -1330.0
func ou(p: Vector3) -> String:
	if p.x > -1236.0: return "marees"
	if p.x < -1270.0: return "courant" if p.z > -14.0 else "vapeurs"
	return "entree" if p.z > 14.0 else ("hall" if p.z > -14.0 else ("couloir" if p.z > -56.0 else "fond"))
func nombre() -> int: return TAGS.reduce(func(n: int, t: String) -> int: return n + int(Etat.fait(t)), 0)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func _cercle(r: float, sens: float, a0: float) -> Array:
	var L := []; for i in 28: var a := a0 + sens * TAU * i / 28.0; L.append(Vector3(ILE.x + cos(a) * r, Monde.EAU, ILE.z + sin(a) * r))
	return L
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	inter.append({"p": Vector3(-1250, 0, 38.6), "r": 2.4, "txt": "Remonter au Seuil englouti", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Cote.SEUIL + Vector3(0, 0, 4.6), PI)}); m.poser("porte_mer", -1250, 41.0, PI).scale = Vector3.ONE * 0.7
	# la salle des Marees : l'eau monte et descend toute seule ; l'arche ne laisse passer qu'a maree basse
	R.nappe = MeshInstance3D.new(); var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m._nappe(["maree", -1213.5, 6.0, -14.0, 18.0])); R.nappe.mesh = me; R.nappe.material_override = m.mats_eau.abysse; R.nappe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.noeuds.abysse.add_child(R.nappe)
	var ar := m.poser("arche_maree", ARCHE, 2.0, PI / 2); ar.position.y = 0.0; for k: float in [-1.0, 1.0]: m.boite(Vector3(ARCHE, 3.2, 2.0 + k * 7.4), Vector3(1.0, 12.4, 11.2))
	m.boite(Vector3(ARCHE, 5.8, 2.0), Vector3(1.0, 7.2, 3.8))
	C.barque = jeu._chose("remous", "w_barque", Vector3(-1217.6, Monde.EAU, 2.0)); C.barque.suivre([Vector3(-1217.6, 0, 2.0), Vector3(-1209.4, 0, 2.0)], 1.5); C.barque.arrete = _attend_arche; C.barque.niveau = func() -> float: return m.maree
	# la salle du Courant : deux ronds contraires, deux cheminees brulantes, une cage ouverte a l'ouest
	var la := _cercle(7.2, 1.0, 0.6); var pe := _cercle(3.5, -1.0, 2.2); C.large = jeu._chose("remous", "w_large", la[0]); C.large.suivre(la, 2.0); C.pres = jeu._chose("remous", "w_pres", pe[0]); C.pres.suivre(pe, 1.5)
	var il := m.poser("ile_cloche", ILE.x, ILE.z, -PI / 2); il.position.y = 0.0; var so := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = 1.95; cy.height = 2.8; so.shape = cy; so.position = ILE + Vector3.UP * -1.4; m.murs.abysse.add_child(so)
	for i in 13: var a := PI + (i - 6) * TAU / 18.0 + PI; m.boite(ILE + Vector3(cos(a) * 1.86, 2.2, sin(a) * 1.86), Vector3(0.66, 4.4, 0.24), -a + PI / 2)
	for a: float in [PI - 0.62, PI + 0.62]: var p := ILE + Vector3(cos(a) * 7.2, 0, sin(a) * 7.2); var n := m.poser("event_chaud", p.x, p.z); n.position.y = Monde.EAU + 0.1; n.scale = Vector3(1, 0.9, 1); evts.append(Vector3(p.x, Monde.EAU + 0.6, p.z))
	# la salle des Vapeurs : trois geysers, a figer chacun a la bonne hauteur
	for i in 3: var q: Vector2 = [Vector2(-1280.2, -36.9), Vector2(-1282.0, -39.6), Vector2(-1284.0, -42.4)][i]; var c: Chose = jeu._chose("geyser", "w_gey%d" % i, Vector3(q.x, 0.02, q.y)); c.rythme = [0.70, 0.78, 0.86][i]; c.t = i * 2.1; c.pic = [3.0, 3.4, 4.2][i]; C["gey%d" % i] = c
	# les cloches, et la grille
	for i in 3:
		var b := m.poser("cloche_mer", CLOCHES[i].x, CLOCHES[i].z, [-PI / 2, -PI / 2, 0.0][i], [1.0, 0.72, 0.9][i]); b.position.y = CLOCHES[i].y; R["cl%d" % i] = b
		var pr: Vector3 = CLOCHES[i] + [Vector3(-1.0, 0, 0), Vector3(-0.7, 0, 0), Vector3(0, 0, 1.0)][i]; inter.append({"p": pr, "r": 2.1, "txt": "Sonner la cloche", "si": func() -> bool: return not Etat.fait(TAGS[i]), "f": _sonner.bind(i)})
		inter.append({"p": pr, "r": 2.1, "txt": "Se laisser porter jusqu'à la grande salle", "si": func() -> bool: return Etat.fait(TAGS[i]), "f": func() -> void: jeu.sylve._aller(Vector3(-1250, 0, 7.0), 0.0)})
	R.grille = m.poser("grille_mer", GRILLE.x, GRILLE.z); R.grille_col = m.boite(GRILLE + Vector3.UP * 3, Vector3(13, 6, 0.6))
	# la salle du fond : trois cloches encore, muettes depuis cinquante ans
	for i in 3: var q: Vector3 = SALLE + [Vector3(-12.6, 0, 1.0), Vector3(0, 0, -13.6), Vector3(12.6, 0, 1.0)][i]; var b := m.poser("cloche_mer", q.x, q.z, [PI / 2, 0.0, -PI / 2][i], 1.15); cloches.append(b); m.boite(q + Vector3.UP * 1.6, Vector3(2.8, 3.2, 0.6) if i == 1 else Vector3(0.6, 3.2, 2.8))
	inter.append({"p": SALLE + Vector3(0, 0, 3.4), "r": 4.6, "txt": "Parler à la Vieille Marée", "si": func() -> bool: return Etat.fait("w_maree") and jeu.arene.is_empty(), "f": _causer})
	if Etat.finesse > 0: for q: Array in [[Vector3(-1250, 5, 0), 20.0, 1.3], [Vector3(-1214, 7, 2), 16.0, 1.2], [Vector3(-1288, 5, 4), 16.0, 1.3], [Vector3(-1284, 6, -36), 15.0, 1.2], [SALLE + Vector3.UP * 7, 24.0, 1.3]]: _lampe(q[0], q[1], q[2])
func _lampe(p: Vector3, r: float, f: float) -> void: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#9fe6ff"); l.shadow_enabled = false; l.position = p; m.noeuds.abysse.add_child(l)
func _attend_arche(c: Chose) -> bool: # a chaque bout il attend la mer haute, puis il attend devant l'arche que la mer redescende
	var x := fposmod(maree_t, 17.7); var q: Vector3 = c.route[1 - c.etape]; if absf(c.position.x - q.x) < 0.05: return x < 11.5 or x > 15.0
	var d := ARCHE - c.position.x; return x > 5.4 and absf(d) > 2.38 and absf(d) < 2.46 and signf(d) == signf(c.route[c.etape].x - c.position.x)
func _sous_arche() -> bool: return absf(C.barque.position.x - ARCHE) < 2.35
func _sonner(i: int) -> void:
	var id: String = TAGS[i]; if Etat.fait(id): return
	Etat.faire(id); var n := nombre(); var b: Node3D = R["cl%d" % i]; tinter(b, i); jeu.secouer(0.12); Sons.jouer("resolu", b.global_position); jeu._xp(160)
	jeu.hud.toast("Une cloche ! (%d sur 3) Quelque chose a répondu, tout au fond." % n if n < 3 else "Les trois cloches ont sonné : la grille du fond s'ouvre !"); jeu.garder()
func tinter(b: Node3D, i: int) -> void: # elle balance, elle chante, elle eclaire
	var f: Node3D = b.find_child("cloche", true, false); Sons.jouer("cloche", b.global_position, 1.0, TONS[i]); Fx.onde(jeu, b.global_position + Vector3.UP * 0.2, 4.0, TEINTES[i], 0.8); Fx.gerbe(jeu, b.global_position + Vector3.UP * 1.8, TEINTES[i], 22, 4.0, 0.09, 1.0, -1.0)
	Modele.param(b, "teinte", Color(TEINTES[i], 0.7)); var w := f.create_tween(); for k in 6: w.tween_property(f, "rotation:x", 0.45 * (1 if k % 2 == 0 else -1) / (k + 1.0), 0.15)
	w.tween_callback(func() -> void: f.rotation.x = 0.0; Modele.param(b, "teinte", Color(0, 0, 0, 0)))
func naitre() -> void:
	if is_instance_valid(chef): jeu.ennemis.erase(chef); chef.queue_free()
	chef = Maree.new(); chef.jeu = jeu; chef.process_mode = PROCESS_MODE_PAUSABLE; chef.centre_salle = SALLE; chef.position = SALLE + Vector3(0, 0, -4.0); jeu.add_child(chef); chef.vivant = not Etat.fait("w_maree"); chef.mur(true); if not chef.vivant: chef.apaiser()
func remettre() -> void:
	naitre(); _portes(1.0); dit = {}; maree_t = 0.0; m.maree = BASSE
func _portes(k: float) -> void:
	var o := nombre() == 3; if o and k < 1.0 and R.grille.position.y > -0.05: Sons.jouer("porte", R.grille.position); jeu.secouer(0.15)
	R.grille.position.y = lerpf(R.grille.position.y, -6.4 if o else 0.0, k); R.grille_col.disabled = o; for i in 3: R.grille.find_child("tag%d" % i, true, false).visible = Etat.fait(TAGS[i])
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
const TEMPS := [6.0, 2.6, 6.5, 2.6]   # basse, elle monte, haute, elle descend
func _souffle_mer(dt: float) -> void:
	var avant := maree_t; var x := fposmod(maree_t, 17.7)
	if x < TEMPS[0] and x + dt >= TEMPS[0] and _sous_arche(): return # elle attend que l'on soit sorti
	maree_t += dt; x = fposmod(maree_t, 17.7); var k := 0.0
	if x < 6.0: k = 0.0
	elif x < 8.6: k = smoothstep(0.0, 1.0, (x - 6.0) / 2.6)
	elif x < 15.1: k = 1.0
	else: k = 1.0 - smoothstep(0.0, 1.0, (x - 15.1) / 2.6)
	m.maree = lerpf(BASSE, HAUTE, k); R.nappe.position.y = m.maree - BASSE
	if fposmod(avant, 17.7) < 6.0 and x >= 6.0 or fposmod(avant, 17.7) < 15.1 and x >= 15.1: Sons.jouer("plouf", Vector3(ARCHE, m.maree, 2), 0.6, 0.6)
func mecanismes(dt: float) -> void:
	var p: Vector3 = jeu.heros.global_position; if not ici(p): return
	_portes(1 - exp(-2.4 * dt)); var s := ou(p); C.barque.hors = s != "marees"; for k: String in ["large", "pres"]: C[k].hors = s != "courant"
	for i in 3: C["gey%d" % i].hors = s != "vapeurs"
	if s == "marees": _souffle_mer(dt)
	if s == "courant":
		for q: Vector3 in evts:
			if fmod(jeu.t, 0.12) < dt: Fx.gerbe(jeu, q + Vector3.UP * 0.3, Color("#fff0e4"), 4, 2.6, 0.26, 1.2, 1.6)
			var c: Chose = C.large; if c.gele() and Vector2(c.position.x - q.x, c.position.z - q.z).length() < 2.0: jeu.posees.erase(c); c.sceller(""); Sons.jouer("souffle", q); _indice("event", "L'eau bout, ici : la glace n'y tient pas. Il faut changer de courant avant.")
func impact(_p: Vector3) -> void: pass
func refuge() -> Vector3:
	match ou(jeu.heros.global_position):
		"fond": return Vector3(-1250, 0.3, -53.0)
		"couloir": return Vector3(-1250, 0.3, -20.0)
		"marees": return Vector3(-1223.6, 3.3, 2.0)
		"courant": return Vector3(-1276.6, 0.3, 3.0)
		"vapeurs": return Vector3(-1278, 0.3, -29.0)
	return Vector3(-1250, 0.3, 6) if Etat.fait("w_hall") and jeu.heros.global_position.z < 12.0 else Vector3(-1250, 0.3, 34)
func histoire(p: Vector3) -> bool:
	var s := ou(p); if not Etat.fait("w_dedans"): return _dire("w_dedans", [["haru", "On est sous la mer. Et je respire."], ["nilwen", "L'eau reste derrière les murs. On dirait qu'elle écoute aux portes."], ["haru", "Il y a une grille, au fond. Avec trois coquilles éteintes."], ["nilwen", "Trois cloches, disait Sel. Je n'en entends aucune."]])
	for c: Dictionary in COMBATS: if not Etat.fait(c.id) and p.distance_to(c.c) < c.r - 1.6 and (c.id != "w_fond" or nombre() == 3): jeu._lancer_combat(c); return true
	if not Etat.fait("w_d1") and s == "marees" and p.x > -1227.0: return _dire("w_d1", [["haru", "L'eau monte... et elle redescend. Toute seule."], ["nilwen", "La marée ! Elle respire encore, ici."], ["haru", "Il y a une arche, mais quand l'eau est haute, elle est bouchée. Et la cloche est là-haut, de l'autre côté."], ["nilwen", "La glace flotte, Haru. Si l'eau monte, elle monte avec."]])
	if not Etat.fait("w_d2") and s == "courant" and p.x < -1274.5: return _dire("w_d2", [["nilwen", "Deux courants qui tournent, chacun dans son sens."], ["haru", "La cloche est dans une cage. L'ouverture est de l'autre côté."], ["nilwen", "Et les cheminées, là-bas, soufflent le feu. Ta glace n'aimera pas."], ["haru", "Alors il faudra changer de manège en marche."]])
	if not Etat.fait("w_d3") and s == "vapeurs" and p.z < -26.0: return _dire("w_d3", [["haru", "Des geysers ! Ils montent, ils retombent..."], ["nilwen", "La corniche est bien trop haute."], ["haru", "Si je les arrête au bon moment, ça ferait des marches. Un petit, un moyen, un grand."]])
	if not Etat.fait("w_cloches") and nombre() == 3 and s in ["hall", "couloir"]: return _dire("w_cloches", [["haru", "La grille est ouverte."], ["nilwen", "Tu as senti ? Tout le temple a pris une grande inspiration."], ["???", "Qui sonne chez moi ?"]])
	if chef.vivant and Etat.fait("w_fond") and p.z < -61.0:
		if not Etat.fait("w_chef"): return _dire("w_chef", [["maree", "Reculez, petits. Reculez. Il y a un trou sous mon ventre, et si je me lève, la mer s'en va."], ["haru", "Un trou ? Comme la fêlure de la lune ?"], ["maree", "Le même. Le même soir. Je me suis couchée dessus. Je ne savais pas que ce serait si long."], ["nilwen", "Mais la lune est guérie ! Vous pouvez vous lever !"], ["maree", "...Je voudrais. J'ai de l'encre dans le dos. Elle décide pour moi."], ["haru", "Son dos... Nilwen, elle ne nous voit déjà plus."]], func() -> void: jeu.heros.combat = 4.0)
		jeu.combat = {"id": "maree"}; jeu.camps.vider(); jeu._clore(SALLE, 15.4); jeu.ennemis.append(chef); chef.reveil(); Sons.musique("gardien_maree"); jeu.hud.banniere("LA VIEILLE MARÉE"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func sceau() -> void:
	Etat.faire("w_maree"); Etat.ajouter("coeur", 2); Etat.ajouter("page"); Etat.ajouter("bouteille"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	jeu._xp(1500); jeu.semer_eclats(SALLE + Vector3(0, 1, 5), 36); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique("abysse"); await get_tree().create_timer(3.4, false).timeout
	if not jeu.joue: return
	for i in 3: tinter(cloches[i], i)
	jeu.cote.placer(); jeu.hud.dire([["maree", "Oh. Je ne sens plus rien, là-dessous. Le trou s'est refermé. Depuis longtemps, je crois."], ["haru", "Vous pouvez bouger."], ["maree", "Oui. Attendez. J'ai cinquante ans de fourmis dans les pattes."],
		["maree", "Le petit aux moustaches... Bouée. Est-ce qu'il siffle encore ?"], ["nilwen", "Il a sifflé un an. Après, il a jeté le sifflet."], ["maree", "Je sais. Je l'ai reçu sur la tête. Je l'ai gardé. Je l'entendais, vous savez. Tous les soirs. Je ne pouvais pas me lever."], ["haru", "Il croit que vous l'avez oublié."], ["maree", "Alors rendez-le-lui. Dites-lui que la mer ne vole rien. Elle garde. Il suffit de redemander."],
		["maree", "Et ceci. Une bouteille. Quelqu'un d'à peu près ta taille l'avait posée sur l'eau. Elle n'était pas pour moi, alors je ne l'ai pas lue. Enfin... une fois."], ["haru", "« Maman, je rentre bientôt. J'ai un ami. »"], ["haru", "...C'est son écriture. C'est l'écriture de Papi."]], func() -> void: jeu.hud.toast("Tu as le sifflet du Capitaine, et une lettre de cinquante ans."); jeu.garder())
func _causer() -> void: jeu.hud.dire([["maree", "Deux fois par jour, je m'étire. Ça fait des vagues. Les petits, là-haut, ont l'air contents."]] if Etat.fait("w_fin") else [["maree", "Va, petit. Quelqu'un t'attend avec les pieds secs depuis trop longtemps."]])
func objectif() -> String:
	if nombre() < 3: return "Fais sonner les cloches du temple (%d sur 3)" % nombre()
	return "Passe la grille du fond" if not Etat.fait("w_maree") else "Remonte à Port-Brume : quelqu'un attend son sifflet"
func but() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var s := ou(p)
	if nombre() < 3:
		for i in 3: if not Etat.fait(TAGS[i]) and (s == ["marees", "courant", "vapeurs"][i] or not s in ["marees", "courant", "vapeurs"]): return CLOCHES[i] if s == ["marees", "courant", "vapeurs"][i] else [Vector3(-1238, 0, 1), Vector3(-1262, 0, 1), Vector3(-1259, 0, -8)][i]
		return Vector3(-1250, 0, 2)
	return Vector3(-1250, 0, -66) if not Etat.fait("w_maree") else Vector3(-1250, 0, 38)
