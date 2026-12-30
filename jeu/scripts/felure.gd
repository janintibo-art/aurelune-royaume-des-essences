class_name Felure extends Node
# La Bibliotheque de la lune, donjon du chapitre 5. Trois marque-pages ferment la porte du fond. On y resout les enigmes avec un mot sur soi.
const ENTREE := Vector3(-1070, 0, 35.4); const SALLE := Vector3(-1070, 0, -70); const PORTE := Vector3(-1070, 0, -30); const TAGS := ["f_mq1", "f_mq2", "f_mq3"]
const HALL := {"id": "f_hall", "c": Vector3(-1070, 0, 0), "r": 11.6, "niv": 18, "vagues": [["rature", "noctuelle", "rature"], ["reflet", "astre", "rature"]]}
const FOSSE := Vector3(-1029.5, 6, 36); const FELEES := [1, 6, 8, 11, 13]; const COLONNE := Vector3(-1034.0, 0, -31.0); const CAISSE := Vector2(-1103.0, -7.2)
const MARQUES := [Vector3(-1026.6, 0, 33.4), Vector3(-1028.4, 9, -31), Vector3(-1126.0, 11.2, -12.5)]
var jeu; var m: Monde; var C := {}; var R := {}; var dalles: Array[Dictionary] = []; var salle := ""; var dit := {}; var chef: SansNom; var brise := 0.0; var attend := false; var glaces: Array[Chose] = []
static func ici(p: Vector3) -> bool: return p.x < -985.0 and p.x > -1150.0
func ou(p: Vector3) -> String:
	if p.x > -1058.0: return "dalles" if p.z > 20.0 else "vent"
	if p.x < -1083.0: return "lunes"
	return "entree" if p.z > 13.0 else ("hall" if p.z > -13.0 else ("couloir" if p.z > -53.0 else "fond"))
func nombre() -> int: return TAGS.reduce(func(n: int, t: String) -> int: return n + int(Etat.fait(t)), 0)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func _meuble(nom: String, x: float, z: float, a: float, r: float, h: float) -> Node3D: var n := m.poser(nom, x, z, a); m._cyl(m.au_sol(Vector3(x, 0, z)), r, h); return n
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter; var lune: Lune = jeu.lune
	inter.append({"p": Vector3(-1070, 0, 39.4), "r": 2.4, "txt": "Ressortir au Parvis", "si": func() -> bool: return true, "f": func() -> void: jeu.sylve._aller(Lune.SEUIL + Vector3(0, 0, 3.4), PI)}); m.poser("porte_lune", -1070, 41.4, PI)
	for q: Array in [["pupitre", -1075.2, 31.0, 1.0], ["pupitre", -1064.6, 38.6, -2.2], ["pupitre", -1076.4, 7.4, 0.7], ["pupitre", -1063.6, 7.4, -0.7], ["pupitre", -1092.6, 5.6, -1.4]]: m.poser(q[0], q[1], q[2], q[3]); m.boite(Vector3(q[1], 0.5, q[2]), Vector3(1.5, 1.0, 0.9), q[3])
	for q: Array in [[-1074.6, 37.6], [-1078.6, -6.0], [-1061.0, -5.4], [-1048.6, 7.8], [-1111.0, 3.6], [-1077.6, -60.4], [-1062.4, -60.4]]: _meuble("pile_livres", q[0], q[1], q[0], 0.75, 1.5)
	for q: Array in [[-1075.6, 28.6], [-1064.4, 28.6], [-1079.4, 5.4], [-1060.6, 5.4], [-1075.0, -16.0], [-1065.0, -16.0], [-1075.2, -27.6], [-1064.8, -27.6], [-1046.2, 40.4], [-1035.0, -7.0 + 4.0], [-1106.6, 10.0], [-1081.6, -70.0], [-1058.4, -70.0]]: _meuble("lampe_lune", q[0], q[1], q[0], 0.16, 2.6)
	for k in [-1, 1]: _meuble("etagere_lune", -1070 + k * 4.6, -20.6, 0.0, 0.85, 3.8)
	# la porte du fond : trois fermoirs
	R.porte = m.poser("porte_livre", PORTE.x, PORTE.z); R.porte_col = m.boite(PORTE + Vector3.UP * 3.5, Vector3(13, 7, 0.9))
	# la salle des Dalles : LOURD pour descendre, REBOND pour remonter
	for i in 16:
		var p := FOSSE + Vector3((i % 4 - 1.5) * 3.8, 0, (i / 4 - 1.5) * 3.8); var f: bool = i in FELEES; var n := Modele.creer("dalle_felee" if f else "dalle_lune"); n.position = p + Vector3.UP * 0.03; n.rotation.y = (i % 4) * PI / 2; m.noeuds.felure.add_child(n); dalles.append({"n": n, "p": p, "f": f, "la": true, "c": m.boite(p - Vector3.UP * 0.2, Vector3(3.8, 0.46, 3.8))})
	C.haut = lune.miroir("f_m_haut", Vector3(-1043.4, 6, 40.6), PI - 0.2); C.bas = lune.miroir("f_m_bas", Vector3(-1031.4, 0, 40.6), PI - 0.2)
	# la salle du Vent : LOURD pour remonter, LEGER pour s'envoler
	R.livre = m.poser("livre_vent", -1038, -36.0); m.boite(Vector3(-1038, 1.4, -36.4), Vector3(4.2, 2.8, 0.9)); R.livre2 = m.poser("livre_vent", COLONNE.x, COLONNE.z); R.livre2.rotation = Vector3(-PI / 2, PI / 2, 0); R.livre2.scale = Vector3.ONE * 0.62; R.livre2.position.y = -0.25
	C.vent = lune.miroir("f_m_vent", Vector3(-1045.4, 0, -1.2), 0.7); C.fond = lune.miroir("f_m_fond", Vector3(-1033.4, 0, -35.0), -0.5)
	# la salle des Trois Lunes : une caisse dans l'Avant, trois marches dans l'Encre
	var c := Chose.new(); c.jeu = jeu; c.genre = "vieille"; c.id = "f_vieille"; c.demi = Vector3.ONE * 0.9; c.rayon = 1.6; c.position = Vector3(-1098.5, 0.9, 5.5); c.process_mode = Node.PROCESS_MODE_PAUSABLE; jeu.add_child(c); c.corps.scale = Vector3.ONE * 0.9 / 0.67; c.bornes = Rect2(CAISSE.x, CAISSE.y, 4.5, 12.7); jeu.choses.append(c); C.caisse = c
	for i in 3: jeu.encre.fantome("lun%d" % i, "n_lun", Vector3(-1110.5 - 3.2 * i, 5.5 + 1.8 * i, -12.5), "bloc_oubli", Vector3.ONE)
	jeu.avant._chose_de(jeu.avant._qui("sorel", "sorel_avant", Vector3(-1095.4, 0, -1.6), -1.1), 1); inter.append({"qui": "sorel_avant", "m": 1, "r": 2.6, "txt": "Parler au garçon", "si": func() -> bool: return true, "f": _garcon})
	# les trois marque-pages
	for i in 3: var n := Modele.creer("marque_page"); n.position = MARQUES[i] + Vector3.UP * 0.35; m.noeuds.felure.add_child(n); R["mq%d" % i] = n; inter.append({"p": MARQUES[i], "m": 2 if i == 2 else 0, "r": 2.1, "txt": "Prendre le marque-page", "si": func() -> bool: return not Etat.fait(TAGS[i]) and absf(jeu.heros.global_position.y - MARQUES[i].y) < 1.6, "f": _tag.bind(i)})
	# la salle du fond : trois miroirs, pour le deuxieme temps
	for q: Array in [[-1082.6, -74.4, 1.3], [-1057.4, -74.4, -1.3], [-1070.0, -83.6, 0.0]]: var g: Chose = lune.miroir("f_m_sn%d" % glaces.size(), Vector3(q[0], 0, q[1]), q[2]); glaces.append(g)
	var s: Acteur = jeu.avant._qui("sorel", "sorel", Vector3(-1066.4, 0, 30.4), 2.4); s.visible = false; inter.append({"qui": "sorel", "r": 2.5, "txt": "Parler à Sorel", "si": func() -> bool: return jeu.pnj.sorel.visible, "f": _sorel})
	if Etat.finesse > 0: for q: Array in [[Vector3(-1070, 5, 0), 22.0, 1.5], [Vector3(-1070, 5, 34), 13.0, 1.1], [Vector3(-1040, 5, 3), 14.0, 1.1], [Vector3(-1102, 5, 2), 16.0, 1.2], [Vector3(-1036, 10, 36), 16.0, 1.2], [Vector3(-1070, 7, -70), 26.0, 1.3]]: _lampe(q[0], q[1], q[2])
func _lampe(p: Vector3, r: float, f: float) -> void: var l := OmniLight3D.new(); l.omni_range = r; l.light_energy = f; l.light_color = Color("#ffe6b4"); l.shadow_enabled = false; l.position = p; m.noeuds.felure.add_child(l)
# ------------------------------------------------------------------ les marque-pages et la porte
func _tag(i: int) -> void:
	var id: String = TAGS[i]; if Etat.fait(id): return
	Etat.faire(id); var n := nombre(); var e: Node3D = R["mq%d" % i]; Fx.gerbe(jeu, e.global_position + Vector3.UP * 0.6, Color("#ffe27a"), 30, 5.0, 0.09, 1.0); Fx.onde(jeu, e.global_position, 3.0, Color("#ffe27a"), 0.6); Sons.jouer("resolu", e.global_position); jeu._xp(110)
	jeu.hud.toast("Marque-page retrouvé ! (%d sur 3)" % n if n < 3 else "Les trois marque-pages sont là : le grand livre du fond s'ouvre !")
	if i == 0: get_tree().create_timer(0.8, false).timeout.connect(func() -> void: if Etat.fait("f_mq1"): for d in dalles: _tomber(d)); get_tree().create_timer(2.4, false).timeout.connect(func() -> void: if salle == "dalles": _indice("remonte", "Le plafond s'est ouvert. REBOND te renverrait en haut."))
	jeu.garder(); if i == 2: await get_tree().create_timer(1.2, false).timeout; if jeu.joue and jeu.avant.monde == 2 and not jeu.voyage: await jeu.avant.basculer(0, "")
func naitre() -> void:
	if is_instance_valid(chef): jeu.ennemis.erase(chef); chef.queue_free()
	chef = SansNom.new(); chef.jeu = jeu; chef.process_mode = Node.PROCESS_MODE_PAUSABLE; chef.centre_salle = SALLE; chef.position = SALLE + Vector3(0, 0, -8.0); jeu.add_child(chef); chef.vivant = not Etat.fait("f_fin"); chef.visible = chef.vivant; chef.mur(chef.vivant)
func remettre() -> void:
	attend = false; naitre(); dit = {}; salle = ""; _portes(1.0); for d in dalles: _dalle(d, not Etat.fait("f_mq1"))
	if Etat.fait("f_caisse"): C.caisse.position = Vector3(CAISSE.x, 0.9, CAISSE.y)
	for k in ["sorel", "sorel_avant"]: jeu.pnj[k].jouer("repos")
	placer()
func placer() -> void: # Sorel, dans l'entree de sa Bibliotheque
	if jeu.lune.fete: return
	var s: Acteur = jeu.pnj.sorel; s.visible = Etat.fait("f_page"); s.position = Vector3(-1066.4, 0, 30.4); s.rotation.y = 2.4
func _portes(k: float) -> void:
	var o := nombre() == 3; if o and k < 1.0 and R.porte.position.y > -0.05: Sons.jouer("porte", R.porte.position); jeu.secouer(0.15)
	R.porte.position.y = lerpf(R.porte.position.y, -7.4 if o else 0.0, k); R.porte_col.disabled = o
	for i in 3: R.porte.find_child("tag%d" % i, true, false).visible = Etat.fait(TAGS[i]); R["mq%d" % i].visible = not Etat.fait(TAGS[i]) and (i < 2 or jeu.avant.monde == 2)
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
# ------------------------------------------------------------------ les salles
func _dalle(d: Dictionary, la: bool) -> void: d.la = la; d.n.visible = la; d.c.set_deferred("disabled", not la)
func _tomber(d: Dictionary) -> void:
	if not d.la: return
	_dalle(d, false); Fx.gerbe(jeu, d.p, Color("#dcd6f4"), 14 if Etat.fait("f_mq1") else 34, 5.0, 0.16, 1.1); Sons.jouer("boum", d.p, 0.5)
func impact(p: Vector3) -> void: # un plongeon, au-dessus de la fosse
	if salle != "dalles" or p.y < 5.0: return
	for d in dalles:
		if not d.la or absf(d.p.x - p.x) > 1.95 or absf(d.p.z - p.z) > 1.95: continue
		if not d.f: _indice("pleine", "Celle-ci est d'un seul bloc. D'autres dalles sont déjà fêlées.")
		elif jeu.heros.mot != "lourd": _indice("legere", "La dalle fêlée a tremblé, sans plus. Il faudrait peser bien plus lourd.")
		else: _tomber(d); jeu.secouer(0.3)
		return
func mecanismes(dt: float) -> void:
	var h: Heros = jeu.heros; var p := h.global_position; h.souffle = Vector3.ZERO
	if not ici(p):
		if salle != "": salle = ""
		return
	_portes(1 - exp(-2.4 * dt)); var s := ou(p)
	if s != salle: # un mot sur soi ne passe pas la porte d'une salle
		if salle != "" and h.mot != "": h.porter_mot("")
		salle = s; if s == "dalles" and not Etat.fait("f_mq1") and p.y > 3.0 or s == "entree" and not Etat.fait("f_mq1"): for d in dalles: _dalle(d, true)
	for k: String in ["haut", "bas", "vent", "fond"]: C[k].hors = salle != ("dalles" if k in ["haut", "bas"] else "vent") or (k == "haut" and p.y < 4.0) or (k == "bas" and p.y > 4.0) or (k == "vent" and p.z < -12.0) or (k == "fond" and p.z > -24.0)
	for g in glaces: g.hors = salle != "fond" or not chef.vivant or chef.phase != 2
	C.caisse.hors = salle != "lunes"
	for i in 3: var n: Node3D = R["mq%d" % i]; if n.visible: n.rotation.y = jeu.t * 1.2; n.position.y = MARQUES[i].y + 0.35 + 0.12 * sin(jeu.t * 2.0)
	if salle == "dalles" and p.y < 4.0 and not Etat.fait("f_mq1") and dalles.all(func(d: Dictionary) -> bool: return d.la): _dalle(dalles[FELEES[2]], false) # une partie reprise au fond : il reste une sortie
	if salle == "vent": _vent(dt, h, p)
	var a: Avant = jeu.avant; if a.monde == 1 and a.ici == "p_lun" and not Etat.fait("f_caisse") and Vector2(C.caisse.position.x, C.caisse.position.z).distance_to(CAISSE) < 0.25:
		Etat.faire("f_caisse"); C.caisse.sceller(""); jeu.posees.erase(C.caisse); C.caisse.position = Vector3(CAISSE.x, C.caisse.position.y, CAISSE.y); Sons.jouer("resolu", p); jeu.hud.toast("La caisse est juste sous la corniche. Elle y sera encore, de ton côté du temps.")
func _vent(dt: float, h: Heros, p: Vector3) -> void:
	brise -= dt; var dans := absf(p.x + 1038.0) < 2.75 and p.z < -4.4 and p.z > -34.4 and p.y < 5.0; var d := Vector2(p.x - COLONNE.x, p.z - COLONNE.z).length()
	if dans: h.souffle = Vector3(0, 0, 9.4); if h.mot != "lourd" and p.z < -6.0: _indice("vent", "Le livre souffle plus fort que tu ne cours. Il faudrait peser plus lourd.")
	if d < 1.8 and p.y < 10.6:
		if h.mot == "leger" and h.mode != "plonge": h.velocity.y = clampf((10.5 - p.y) * 3.0, -1.0, 6.0); h.air = 0.0
		else: _indice("colonne", "Ce souffle-là monte tout droit. Trop faible pour te porter... tel que tu es.")
	if brise <= 0.0 and jeu.arene.is_empty():
		brise = 0.10 if Etat.finesse == 2 else 0.2; Fx.gerbe(jeu, Vector3(-1038 + randf_range(-2.2, 2.2), randf_range(0.3, 2.6), clampf(p.z - randf_range(2.0, 12.0), -34.0, -5.0)), Color("#efeaff"), 2, 1.0, 0.07, 0.7, 0.0); Fx.gerbe(jeu, COLONNE + Vector3(randf_range(-1, 1), randf_range(0.3, 8.0), randf_range(-1, 1)), Color("#dff2ff"), 2, 1.0, 0.07, 0.8, 5.0)
		if (dans or d < 6.0) and randf() < 0.25: Sons.jouer("souffle", p, 0.25)
func bouche(p: Vector3) -> bool: return nombre() < 3 and absf(p.z - PORTE.z) < 1.2 and absf(p.x - PORTE.x) < 6.6
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if p.z < -50.0: return Vector3(-1070, 0.3, -48.0)
	return Vector3(-1070, 0.3, 6) if Etat.fait("f_hall") and p.z < 12.0 else ENTREE + Vector3.UP * 0.3
# ------------------------------------------------------------------ histoire
func histoire(p: Vector3) -> bool:
	if jeu.avant.monde != 0: return false
	if Etat.fait("f_fin") and not Etat.fait("f_page"): # une partie quittee juste apres le combat
		if not attend: fin()
		return true
	if not Etat.fait("f_vu"): return _dire("f_vu", [["nilwen", "Des livres jusqu'au plafond. Tout ce qui a été dit une fois, en Aurelune."], ["haru", "Ils sont blancs. Tous."], ["nilwen", "Pas tous. Celui-là a une dédicace. « À mon ami, pour qu'il revienne. »"], ["haru", "Revenir d'où ?"], ["???", "De chez toi."]])
	if not Etat.fait("f_hall") and p.distance_to(HALL.c) < 10.4: jeu._lancer_combat(HALL); return true
	if not Etat.fait("f_dit1") and salle == "dalles" and p.x > -1050.0: return _dire("f_dit1", [["haru", "Le plancher est fêlé par endroits. Et il y a du vide, dessous."], ["nilwen", "Quelque chose brille, au fond. Haru, ne saute pas n'importe où."], ["haru", "Justement. Je me demande où sauter."]])
	if not Etat.fait("f_dit2") and salle == "vent" and p.x > -1048.0: return _dire("f_dit2", [["nilwen", "Ce livre-là n'arrête pas de tourner ses pages. Quel vent !"], ["haru", "Il garde le couloir. Et le marque-page est de l'autre côté, forcément."], ["nilwen", "Une feuille s'envolerait. Une enclume, non."]])
	if not Etat.fait("f_dit3") and salle == "lunes" and p.x < -1093.0: return _dire("f_dit3", [["haru", "Une page de pierre, ici ? Et une noire, là-haut, sur la corniche."], ["nilwen", "Alors cette salle existe trois fois. Hier, aujourd'hui, et jamais."], ["haru", "La caisse est collée au sol. Peut-être pas hier."]])
	if not Etat.fait("f_porte") and nombre() == 3 and salle in ["hall", "couloir"]: return _dire("f_porte", [["nilwen", "Le grand livre s'est ouvert. Il y a quelqu'un, derrière. Il tourne en rond."], ["haru", "Trois marque-pages. C'est lui qui les avait mis, pour ne pas perdre la page."], ["???", "...Je ne sais plus laquelle c'était."]])
	if chef.vivant and Etat.fait("f_porte") and p.z < -57.0:
		if not Etat.fait("f_sn"): return _dire("f_sn", [["???", "Tu as rendu leurs noms à tout le monde. À l'arbre. À la forge. Au marchand."], ["???", "Et à moi ?"], ["haru", "Je ne le connais pas. Personne ne le connaît plus."], ["???", "Quelqu'un le connaissait. Il est parti avec. Il a dit : « je reviens »."], ["nilwen", "Haru... il pleure de l'encre."], ["???", "Alors j'ai pris ceux des autres. Ils ne me vont pas. Aucun ne me va."], ["haru", "Rends-les. Et on cherchera le tien."], ["???", "J'ai déjà cherché !"]])
		jeu.combat = {"id": "sorel"}; jeu.camps.vider(); jeu._clore(SALLE, 14.0); jeu.ennemis.append(chef); chef.reveil(); Sons.musique("gardien_sorel"); jeu.hud.banniere("LE SANS-NOM"); jeu.secouer(0.3); jeu.garder(); return true
	return false
func _garcon() -> void: # dans l'Avant, le petit bibliothecaire. On n'entend plus son nom.
	if Etat.fait("f_garcon"): jeu.hud.dire([["sorel", "Ça commence comme « soleil », et ça finit comme « ciel ». Tu as entendu, cette fois ?"], ["haru", "Le début, et la fin. Je note."]]); return
	_dire("f_garcon", [["sorel", "Oh ! Un autre ! Tu es de son monde, toi aussi ? Tu as les mêmes chaussures !"], ["haru", "Les mêmes que qui ?"], ["sorel", "Mon ami. Il est tombé du plafond, un mardi. On range les livres par couleur. Le vieux Virgule déteste."], ["nilwen", "Comment tu t'appelles ?"], ["sorel", "Moi ? C'est ................"], ["haru", "Je n'ai rien entendu. Comme une page grattée."], ["sorel", "C'est pourtant facile ! Ça commence comme « soleil », et ça finit comme « ciel »."], ["sorel", "Lui, il l'a écrit sur la première page de son carnet. Il dit que c'est un beau nom pour un atelier."], ["haru", "...Un atelier."]], func() -> void: jeu.garder())
func _sorel() -> void:
	if jeu.quetes.parler("sorel"): return
	jeu.hud.dire([["sorel", "J'ai rangé le rayon bleu. Il reste tous les autres. J'ai cinquante ans d'avance sur l'ennui."], ["haru", "Tu veux de l'aide ?"], ["sorel", "Demain. Aujourd'hui, je lis mon nom sur la porte. Il y est toujours."]] if Etat.fait("l_fin") else [["sorel", "Il est vieux, maintenant ? Il a des lunettes ?"], ["haru", "Deux paires. Il cherche toujours l'autre."], ["sorel", "...Rentre. Dis-lui que la porte n'est plus fermée."]])
func sceau() -> void:
	attend = true; Etat.faire("f_fin"); Etat.ajouter("coeur"); Etat.ajouter("page"); jeu.tirs.vider(); for e in jeu.vivants(): if e is Ennemi: e.recevoir(9999, e.global_position, true)
	jeu.heros.porter_mot(""); jeu._xp(1000); jeu.semer_eclats(chef.global_position + Vector3.UP * 1.5, 34); jeu.arene = []; jeu.rideau.visible = false; jeu.combat = {}; Sons.musique("bibliotheque"); await get_tree().create_timer(2.6, false).timeout
	attend = false; if jeu.joue: fin()
func fin() -> void: # rejouable : une partie quittee juste avant la reprend
	if Etat.fait("f_page"): return
	jeu.hud.dire([["sorel", "Sorel."], ["sorel", "Sorel. Sorel. C'est moi. Je m'appelle Sorel !"], ["nilwen", "Bonjour, Sorel."], ["haru", "C'est le nom de l'atelier. Mon grand-père l'a peint sur la vitrine, en lettres dorées. Il le repeint tous les printemps."], ["sorel", "Il s'en souvient ?"], ["haru", "Il ne dit jamais pourquoi. Il dit juste : « Un nom, c'est quelqu'un qui s'en souvient. »"], ["sorel", "...Il a arraché la page pour rentrer. Il ne savait pas que j'étais écrit dessus."],
		["haru", "Je l'ai, cette page. Je l'ai toujours eue. C'est celle que je recollais, le soir où je suis tombé."], ["sorel", "Tu as de la colle ?"], ["haru", "Je suis relieur."], ["", "Haru pose la page à sa place. Elle tient."]], func() -> void:
		Etat.faire("f_page"); jeu._lune(); placer(); if is_instance_valid(chef): chef.visible = false
		Sons.jouer("niveau", jeu.heros.global_position); Fx.onde(jeu, SALLE + Vector3.UP * 0.3, 14.0, Color("#fff3cf"), 1.4); for i in 6: Fx.gerbe(jeu, SALLE + Vector3(randf_range(-7, 7), randf_range(1, 5), randf_range(-7, 7)), Color("#fff3dc"), 18, 4.0, 0.12, 2.0, -0.4)
		jeu.hud.banniere("LA LUNE SE REFERME"); jeu.hud.toast("Sorel t'attend dans l'entrée. Aubeclaire aussi, en bas."); jeu.garder())
func objectif() -> String:
	if Etat.fait("f_fin"): return "Rentre à Aubeclaire, avec la Grande Lanterne" if not Etat.fait("l_fin") else "La Bibliothèque est calme. Sorel range."
	if jeu.combat.get("id", "") == "sorel": return ["", "Il porte un mot : pose sur lui son contraire", "Prends un mot dans un miroir, et porte-le-lui d'un coup d'épée", "Ne le frappe pas. Rejoins-le"][chef.phase] if chef.nommer == 0 else "Rends-lui son nom"
	if not Etat.fait("f_hall"): return "Entre dans la grande salle"
	if nombre() < 3: return {"dalles": "Trouve comment descendre sous les dalles" if jeu.heros.global_position.y > 4.0 else "Remonte de la fosse" if Etat.fait("f_mq1") else "Prends le marque-page", "vent": "Remonte le vent, puis envole-toi", "lunes": "Atteins la corniche, dans les trois mondes"}.get(salle if not Etat.fait({"dalles": "f_mq1", "vent": "f_mq2", "lunes": "f_mq3"}.get(salle, "f_vu")) or salle == "dalles" and jeu.heros.global_position.y < 4.0 else "", "Retrouve les marque-pages (%d sur 3)" % nombre())
	return "Passe le grand livre, au fond du couloir"
func but() -> Vector3:
	if Etat.fait("f_fin"): return Vector3(-1070, 0, 39)
	if not Etat.fait("f_hall"): return HALL.c
	var p: Vector3 = jeu.heros.global_position
	if not Etat.fait("f_mq1") and (salle in ["entree", "dalles"] or Etat.fait("f_mq2") and Etat.fait("f_mq3")): return MARQUES[0]
	if not Etat.fait("f_mq2") and (salle != "lunes" or Etat.fait("f_mq3")): return MARQUES[1] if salle == "vent" else Vector3(-1040, 0, 3)
	if not Etat.fait("f_mq3"): return (C.caisse.position if not Etat.fait("f_caisse") else Avant.PAGES.n_lun.page) if jeu.avant.monde != 2 else MARQUES[2]
	return SALLE if nombre() == 3 or p.z > 20.0 else MARQUES[0]
