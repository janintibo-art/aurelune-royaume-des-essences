class_name Lune extends Node
# Chapitre 5 : la Lune felee. La Grande Lanterne, les Lunins, les mots que l'on pose sur soi, la rive de la Felure.
const DEPART := Vector3(33, 0, 0); const ARRIVEE := Vector3(320, 0, 30); const TOILE := Vector3(-128, 2, 40); const BOURG := Vector3(356, 2, 10); const SEUIL := Vector3(372, 3, -91.5)
const GENS := {"pomme": [Vector3(351.0, 2, 13.6), -0.9], "virgule": [Vector3(356.4, 2, 7.6), 0.0], "tic": [Vector3(361.6, 2, 13.0), -1.2], "toc": [Vector3(362.8, 2, 11.6), -1.4], "brume": [Vector3(331.6, 1, -14.6), -0.6]}
const MIROIRS := {"plaine": [Vector3(396, 4, -5.6), 0.0], "rive": [Vector3(365.6, 3, -43.6), 0.6], "parvis": [Vector3(364.4, 3, -79.0), 1.2], "jardin": [Vector3(320.6, 1, -27.4), 1.0], "crete": [Vector3(404.6, 4, 7.6), -1.9]}
const MAISONS := [["maison_lune2", 346.8, 3.6], ["maison_lune", 353.0, -2.6], ["maison_lune3", 366.6, 0.4], ["maison_lune", 366.4, 18.0], ["maison_lune3", 357.4, 23.0], ["maison_lune2", 348.6, 21.8]]
const LIVRES := [Vector3(-8.4, 0, 61.0), Vector3(-18.6, 0, 9.0), Vector3(-146.5, 0, 8.6), Vector3(-584.0, 0, -18.0), Vector3(134.6, 0, -23.6), Vector3(317.2, 0, -32.2)]; const TITRES := ["« Mille façons de tomber »", "« Le pain, une histoire creuse »", "« Parler aux arbres sans se fâcher »", "« Le feu expliqué aux glaçons »", "« Compter jusqu'à cent, et revenir »", "« Comment descendre d'ici »"]
const PIECES := ["l_toile", "l_braise", "l_filin"]
var jeu; var m: Monde; var C := {}; var R := {}; var dit := {}; var felure: Felure; var fete := false
static func ici(p: Vector3) -> bool: return p.x > 250.0 and p.x < 460.0 or Felure.ici(p)
func nombre() -> int: return PIECES.reduce(func(n: int, t: String) -> int: return n + int(Etat.fait(t)), 0)
func _dire(id: String, L: Array, fin := Callable()) -> bool: return jeu.sylve._dire(id, L, fin)
func _vers(x: float, z: float) -> float: return atan2(BOURG.x - x, BOURG.z - z)
func monter() -> void:
	m = jeu.monde; var inter: Array = jeu.inter
	# la clairiere du depart, a l'est d'Aubeclaire
	R.lanterne = m.poser("grande_lanterne", DEPART.x, DEPART.z, 0.4); R.lanterne_col = _rond(m.au_sol(DEPART), 1.3, 1.0); inter.append({"p": DEPART, "r": 3.4, "txt": "Monter dans la Grande Lanterne", "si": func() -> bool: return Etat.fait("l_lanterne"), "f": _voler})
	for q: Vector2 in [Vector2(28.0, -5.0), Vector2(38.4, -4.2), Vector2(38.0, 5.0)]: m.poser("lanterne", q.x, q.y, q.x); m._cyl(m.au_sol(Vector3(q.x, 0, q.y)), 0.12, 2.2)
	m.poser("pile_livres", 27.6, 5.0, 0.6, 0.6); m.poser("tonneau", 29.0, 6.2); m._cyl(m.au_sol(Vector3(29.0, 0, 6.2)), 0.5, 1.1); m._cyl(m.au_sol(Vector3(27.6, 0, 5.0)), 0.5, 1.0)
	R.toile = m.poser("baluchon", TOILE.x, TOILE.z - 3.0, 0.5, 1.7)
	# la Mer du Silence
	var a := Vector3(314.0, 0, 33.6); R.retour = m.poser("grande_lanterne", a.x, a.z, 2.0); m._cyl(m.au_sol(a), 1.3, 1.0); inter.append({"p": m.au_sol(a), "r": 3.4, "txt": "Redescendre à Aubeclaire", "si": func() -> bool: return Etat.fait("l_vu"), "f": func() -> void: jeu.sylve._aller(Vector3(30.0, 0, 4.0), 0.6)})
	# Croissant, le village des Lunins
	for q: Array in MAISONS: m.poser(q[0], q[1], q[2], _vers(q[1], q[2])); m._cyl(m.au_sol(Vector3(q[1], 0, q[2])), 2.1, 3.4)
	for q: Vector2 in [Vector2(344.6, 12.6), Vector2(351.4, 18.0), Vector2(362.4, 4.0), Vector2(364.0, 14.6), Vector2(357.4, -5.6), Vector2(371.0, 3.6), Vector2(388.6, 8.6), Vector2(362.6, -30.4)]: _lampe(q)
	for q: Array in [["pupitre", 356.4, 9.0, PI], ["pupitre", 360.6, 14.2, 1.4], ["pupitre", 361.8, 10.4, 1.9], ["pile_livres", 353.6, 8.4, 0.4], ["pile_livres", 358.8, 7.4, 1.4], ["pile_livres", 364.2, 8.6, 2.0], ["pile_livres", 349.0, 10.6, 0.9]]:
		m.poser(q[0], q[1], q[2], q[3]); if q[0] == "pupitre": m.boite(m.au_sol(Vector3(q[1], 0, q[2])) + Vector3.UP * 0.5, Vector3(1.5, 1.0, 0.9), q[3])
		else: m._cyl(m.au_sol(Vector3(q[1], 0, q[2])), 0.75, 1.5)
	m.poser("marmite", 349.6, 14.8); m._cyl(m.au_sol(Vector3(349.6, 0, 14.8)), 1.0, 1.4)
	# les miroirs : on y pose un mot, et il revient sur Haru
	for k: String in MIROIRS: C[k] = miroir("l_m_" + k, m.au_sol(MIROIRS[k][0]), MIROIRS[k][1])
	# la porte de la Bibliotheque
	m.poser("porte_lune", SEUIL.x, SEUIL.z - 1.6); for k in [-1, 1]: m.boite(Vector3(SEUIL.x + k * 3.3, 7.0, SEUIL.z - 1.6), Vector3(2.2, 9.0, 2.4))
	m.boite(Vector3(SEUIL.x, 7.0, SEUIL.z - 2.2), Vector3(5.0, 9.0, 0.6)); for q: Vector2 in [Vector2(363.6, -88.6), Vector2(380.4, -88.6), Vector2(363.0, -73.0), Vector2(381.0, -73.0)]: m.poser("etagere_lune", q.x, q.y, q.x); m._cyl(m.au_sol(Vector3(q.x, 0, q.y)), 0.85, 3.8)
	inter.append({"p": SEUIL + Vector3(0, 0, 1.0), "r": 3.0, "txt": "Entrer dans la Bibliothèque", "si": func() -> bool: return Etat.fait("l_parvis"), "f": func() -> void: await jeu.sylve._aller(Felure.ENTREE, 0.0); jeu.hud.banniere("LA BIBLIOTHÈQUE DE LA LUNE")})
	for e: String in GENS:
		var x := Acteur.new(e); x.process_mode = PROCESS_MODE_PAUSABLE; jeu.add_child(x); jeu.pnj[e] = x; x.position = m.au_sol(GENS[e][0]); x.rotation.y = GENS[e][1]
		inter.append({"qui": e, "r": 2.4, "txt": "Parler à " + Hud.QUI[e][0], "si": func() -> bool: return true, "f": _parler.bind(e)})
	for q: Vector2 in [Vector2(322.6, -17.0), Vector2(333.4, -18.4), Vector2(331.6, -29.8), Vector2(324.6, -26.0), Vector2(398.6, -8.8), Vector2(389.0, 8.0), Vector2(343.6, 9.4), Vector2(366.4, -30.0), Vector2(313.6, 29.0), Vector2(376.6, -74.6)]: jeu.recolte(q, "fleur_craie", "craie", "Cueillir la fleur de craie")
	for i in LIVRES.size(): var p := m.au_sol(LIVRES[i]); var n := m.poser("livre", p.x, p.z, i * 1.3, 0.75); n.position.y += 0.5; R["livre%d" % i] = n; inter.append({"p": p, "r": 2.0, "txt": "Ramasser le livre en retard", "si": func() -> bool: return n.visible and absf(jeu.heros.global_position.y - p.y) < 1.6, "f": _livre.bind(i)})
	felure = Felure.new(); felure.jeu = jeu; jeu.add_child(felure); felure.monter()
func miroir(id: String, p: Vector3, a: float) -> Chose: var c: Chose = jeu._chose("miroir", id, p + Vector3.UP * 1.4); c.rotation.y = a; return c
func _rond(p: Vector3, r: float, h: float) -> CollisionShape3D: return jeu.avant._rond(p, r, h)
func _lampe(q: Vector2) -> void: m.poser("lampe_lune", q.x, q.y, q.x * 2.0); m._cyl(m.au_sol(Vector3(q.x, 0, q.y)), 0.16, 2.6)
# ------------------------------------------------------------------ l'etat du monde
func remettre() -> void:
	dit = {}; fete = false; placer(); for e: String in GENS: jeu.pnj[e].jouer("repos")
	felure.remettre()
func placer() -> void:
	var o := Etat.fait("l_lanterne"); R.lanterne.visible = o; R.lanterne_col.set_deferred("disabled", not o); R.toile.visible = Etat.fait("l_appel") and not Etat.fait("l_toile")
	if o and not Etat.fait("l_vu"): var d: Acteur = jeu.pnj.dagna; d.position = m.au_sol(Vector3(29.4, 0, -3.4)); d.rotation.y = 0.9
func _livre(i: int) -> void:
	Etat.faire("ret_%d" % i); var n: int = jeu.quetes._compte("ret_"); Fx.gerbe(jeu, R["livre%d" % i].global_position, Color("#ffe9a8"), 18, 4.0, 0.08, 0.9); Sons.jouer("eclat", jeu.heros.global_position); jeu._xp(40); jeu.hud.toast("%s. (%d sur 6)%s" % [TITRES[i], n, " Rapporte-les à Maître Virgule." if n == 6 else ""]); jeu.garder()
func livre_suivant() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; var b: Vector3 = jeu.pnj.virgule.global_position; var d := 1e9
	for i in LIVRES.size(): if not Etat.fait("ret_%d" % i) and p.distance_to(LIVRES[i]) < d: d = p.distance_to(LIVRES[i]); b = m.au_sol(LIVRES[i])
	return b
func _indice(id: String, s: String) -> void: if not dit.has(id): dit[id] = true; jeu.hud.toast(s)
func mecanismes(dt: float) -> void:
	felure.mecanismes(dt); var p: Vector3 = jeu.heros.global_position; var li: bool = jeu.quetes.etat("livres") == 1
	for i in LIVRES.size(): var n: Node3D = R["livre%d" % i]; n.visible = li and not Etat.fait("ret_%d" % i); if n.visible: n.rotation.y = jeu.t * 0.9
	if Etat.equip.charme == "graine_craie" and jeu.arene.is_empty() and jeu.heros.combat <= 0.0 and jeu.heros.mode != "ko" and Etat.vie < Etat.vie_max(): Etat.vie = minf(Etat.vie_max(), Etat.vie + Etat.vie_max() * 0.012 * dt)
	if fete and p.distance_to(Vector3(-4, 0, 4)) > 34.0 and jeu.hud.lignes.is_empty(): fete = false; felure.placer(); jeu.avant.placer(); _dagna_rentre()
	var su: bool = Etat.fait("miroir")
	for k: String in MIROIRS: C[k].hors = not su
	for q: String in ["lanterne", "retour"]: var n: Node3D = R[q]; if n.visible and n.position.distance_to(p) < 60.0: n.rotation.z = 0.025 * sin(jeu.t * 0.8); n.rotation.x = 0.02 * sin(jeu.t * 0.63)
	if p.x > 250.0 and jeu.heros.mot == "leger" and p.z < -49.0 and p.z > -72.0: _indice("plane", "LÉGER : tu planes. Garde le cap jusqu'à l'autre rive.")
func air() -> String: return "bibliotheque" if Felure.ici(jeu.heros.global_position) else "lune"
func impact(p: Vector3) -> void: felure.impact(p)
func bouche(p: Vector3) -> bool: return felure.bouche(p)
func refuge() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if Felure.ici(p): return felure.refuge()
	var b := ARRIVEE; for q: Vector3 in [Vector3(354.0, 0, 15.0), Vector3(372, 0, -33), Vector3(372, 0, -76.0), Vector3(328.0, 0, -9.0), Vector3(384.5, 0, 4.0)]: if Vector2(q.x - p.x, q.z - p.z).length() < Vector2(b.x - p.x, b.z - p.z).length() and (q.z > -70.0 or p.z < -66.0): b = q
	return m.au_sol(b) + Vector3.UP * 0.3
# ------------------------------------------------------------------ la Grande Lanterne
func _appel() -> bool: return _dire("l_appel", [["dagna", "Haru. Lève la tête, et dis-moi que je vois mal."], ["haru", "La fêlure... Elle ne se referme plus."], ["pik", "Le registre dit : « adresse, la lune ». C'est loin, la lune ? En sous ?"], ["nilwen", "Dans l'ancien temps, on y montait en lanterne. Une grande lanterne de papier. C'est ce que chantent les berceuses."],
	["dagna", "Les berceuses, et les plans. Mamie me les lisait pour m'endormir. Il faut une toile, une braise de cent ans, et un filin qui ne casse pas."], ["nilwen", "La toile, Elowen l'a rangée au champ des Échos. Là où personne n'irait la chercher."], ["dagna", "Pour la braise, vois avec Mamie, à Braseval."],
	["pik", "Et un filin qui tient même ce qui n'existe pas... J'en ai vendu un, une fois. À moi. Enfin, je crois. C'est flou."], ["haru", "Au Pik de l'Encre !"], ["pik", "Il fait des affaires, lui, au moins ?"]], func() -> void: placer(); jeu.hud.banniere("CHAPITRE 5 : LA LUNE FÊLÉE"))
func dagna() -> bool:
	if not Etat.fait("l_appel") or Etat.fait("l_vu"): return false
	if Etat.fait("l_lanterne"): jeu.hud.dire([["dagna", "Montez, soufflez sur la braise, et ne vous penchez pas. J'ai mis la soupe : vous rentrez dîner."]]); return true
	if nombre() < 3: return false
	_dire("l_plans", [["dagna", "La toile. La braise. Le filin. ...Tu as vraiment tout trouvé."], ["haru", "Tu en doutais ?"], ["dagna", "J'espérais un peu. Si on ne trouvait pas, personne ne partait. Bon. Suivez-moi, il me faut de la place."]], _batir); return true
func _batir() -> void:
	Etat.faire("l_lanterne"); await jeu.sylve._aller(Vector3(31.0, 0, 6.0), 0.35); placer(); jeu.garder(); Sons.jouer("bati", DEPART); Fx.gerbe(jeu, m.au_sol(DEPART) + Vector3.UP * 2.0, Color("#ffe08a"), 40, 6.0, 0.10, 1.2)
	jeu.hud.dire([["nilwen", "Elle est immense. On dirait qu'elle respire."], ["dagna", "Tu souffles sur la braise, elle monte. Tu tires sur le filin, elle redescend. Entre les deux, je ne garantis rien."], ["haru", "Dagna. Merci."], ["dagna", "Merci, merci... Tu ramènes l'elfe, tu te ramènes toi, et tu me ramènes mon filin. Dans cet ordre."]])
func _voler() -> void:
	if jeu.voyage: return
	if Etat.fait("l_vu"): jeu.sylve._aller(ARRIVEE + Vector3(0, 0, 1), -0.6); return
	jeu.hud.fondu(1.0); jeu.heros.bloque = true; await get_tree().create_timer(0.8).timeout; if not jeu.joue: return
	Sons.jouer("ronde", jeu.heros.global_position); jeu.hud.dire([["", "La lanterne monte. Aubeclaire devient une lampe, puis une étincelle."], ["nilwen", "Haru ? Si on ne redescendait pas... je suis contente d'être montée."], ["haru", "On redescendra. Quelqu'un tient l'autre bout."], ["", "En bas, dans un monde où personne n'est jamais venu, une petite main verte serre très fort une corde."]], func() -> void: jeu.sylve._aller(ARRIVEE + Vector3(0, 0, 1), -0.6))
func mamie() -> bool:
	if not Etat.fait("l_appel") or Etat.fait("l_braise"): return false
	if not Etat.fait("l_deux"): _dire("l_mamie", [["haru", "Madame Ambrine, il nous faudrait une braise de cent ans."], ["mamie", "J'en avais une. Je l'ai usée à fondre ma propre glace, sur le conseil d'un garçon sans barbe."], ["haru", "Il n'en reste pas une deuxième ?"], ["mamie", "Il fallait le demander il y a cinquante ans !"], ["nilwen", "...Haru."], ["haru", "Oui. J'y vais."]] if not Etat.fait("l_mamie") else [["mamie", "Tu es encore là ? Cinquante ans, j'ai dit. Va, je ne bouge pas."]]); return true
	_dire("l_braise", [["mamie", "Toi. Viens ici. Mets la main dans cette poche. Non, l'autre."], ["haru", "C'est chaud !"], ["mamie", "J'en portais deux. Cinquante ans que j'en portais deux, et que je me demandais pourquoi."], ["mamie", "Je me disais : ma pauvre Ambrine, tu radotes des poches."], ["nilwen", "Vous n'avez jamais pensé à en jeter une ?"], ["mamie", "On ne jette pas ce qu'on a promis de garder. Même quand on a oublié à qui."]], _piece.bind("La braise de cent ans")); return true
func ambrine() -> bool:
	if not Etat.fait("l_appel") or Etat.fait("l_deux"): return false
	return _dire("l_deux", [["ambrine", "Encore toi ! Ne me dis pas que je dois geler deux fois."], ["haru", "Non. Mais il faudrait garder deux braises. Une dans chaque poche."], ["ambrine", "Deux. Et la deuxième, c'est pour quoi ?"], ["haru", "Pour aller sur la lune."], ["ambrine", "..."], ["ambrine", "Tu sais que je vais vieillir en me demandant si tu étais sérieux ?"], ["haru", "Je suis désolé."], ["ambrine", "Ne le sois pas. Ça occupe."]], func() -> void: jeu.hud.toast("Reviens en Aurelune, et retourne voir Mamie Ambrine."))
func pik_encre() -> bool:
	if not Etat.fait("l_appel") or Etat.fait("l_filin"): return false
	return _dire("l_filin", [["haru", "Pik, tu n'aurais pas un filin ? Un qui ne casse pas."], ["pik_encre", "J'en ai un. C'était pour amarrer la boutique. Au cas où quelqu'un viendrait."], ["pik_encre", "C'est pour aller où ?"], ["haru", "Sur la lune."], ["pik_encre", "Alors prends ce bout-là. Moi, je garde l'autre."], ["nilwen", "Tu vas tenir une corde jusqu'à la lune ?"], ["pik_encre", "J'ai l'habitude d'attendre. Et comme ça, tu redescendras."]], _piece.bind("Le filin de l'autre Pik"))
func _piece(s: String) -> void: placer(); jeu._xp(120); Sons.jouer("resolu", jeu.heros.global_position); jeu.hud.toast("%s ! (%d sur 3)%s" % [s, nombre(), " Retourne voir Dagna." if nombre() == 3 else ""])
func apres(id: String) -> void:
	if id == "l_toile_c": _toile()
	elif id == "l_parvis_c": _parvis()
func _toile() -> bool: return _dire("l_toile", [["nilwen", "La voilà. Elowen a cousu des étoiles partout, pour qu'on la prenne pour un bout de ciel."], ["haru", "Et les noctuelles l'ont prise pour un nid."], ["nilwen", "Ça veut dire qu'elle est douce."]], _piece.bind("La toile de la lanterne"))
# ------------------------------------------------------------------ histoire
func histoire(p: Vector3) -> bool: # vrai si quelque chose commence
	if not Etat.fait("b_fin") or jeu.avant.monde != 0: return false
	if not ici(p):
		if Etat.fait("f_page") and not Etat.fait("l_fin"): return p.x > -30.0 and p.distance_to(Vector3(-4, 0, 4)) < 13.0 and not jeu.bazar.fete and _retour()
		if not Etat.fait("l_appel"): return p.x > -30.0 and p.distance_to(Vector3(-4, 0, 4)) < 13.0 and not jeu.bazar.fete and _appel()
		if not Etat.fait("l_toile") and Vector2(p.x - TOILE.x, p.z - TOILE.z).length() < 7.5:
			if Etat.fait("l_toile_c"): return _toile()
			jeu._lancer_combat({"id": "l_toile_c", "c": TOILE, "r": 10.4, "niv": 14, "vagues": [["noctuelle", "noctuelle", "noctuelle"], ["noctuelle", "souchard", "noctuelle", "noctuelle"]]}); return true
		return false
	if Felure.ici(p): return felure.histoire(p)
	if not Etat.fait("l_vu"): return _dire("l_vu", [["haru", "On y est. Et là-haut... c'est Aurelune ?"], ["nilwen", "Toute ronde. On pourrait la mettre dans une poche."], ["haru", "Nilwen, regarde : je ne pèse presque rien !"], ["nilwen", "Haru, redescends de là."], ["nilwen", "...Attends-moi, j'essaie aussi."]], func() -> void: placer(); _dagna_rentre(); jeu.hud.banniere("LA LUNE FÊLÉE"); jeu.hud.toast("Ici, tu pèses moitié moins : tu sautes bien plus haut et plus loin."))
	if not Etat.fait("l_village") and Vector2(p.x - BOURG.x, p.z - BOURG.z).length() < 13.5: return _dire("l_village", [["pomme", "Oh ! Des gens ! Avec des ombres et tout ! Vous avez faim, vous avez l'air d'avoir faim, asseyez-vous, non pas là, c'est le pain !"], ["haru", "Bonjour ?"], ["pomme", "Bonjour ! Pomme, boulangère. On n'a pas eu de visite depuis... attendez, je compte... depuis avant."], ["nilwen", "Vous êtes des Lunins. Je croyais que c'était une berceuse."],
		["pomme", "On EST la berceuse ! Chaque nuit, l'Encre efface des mots, et nous, on les recopie. À la main. Elle en efface mille, on en réécrit cent."], ["haru", "Alors, si Aurelune tient encore debout..."], ["pomme", "C'est qu'on se couche tard. Allez voir Maître Virgule, il sait tout ! Enfin, il savait."]], func() -> void: jeu.hud.banniere("CROISSANT, LE VILLAGE DES LUNINS"))
	if not Etat.fait("miroir") and p.distance_to(MIROIRS.plaine[0]) < 7.5: return _miroir()
	if not Etat.fait("l_rive") and p.z < -34.0 and p.z > -50.0 and p.x > 360.0:
		if not Etat.fait("miroir"): return not Etat.fait("l_rive0") and _dire("l_rive0", [["haru", "La fêlure. Vue d'en bas, on aurait dit un trait."], ["nilwen", "Même ici, c'est trop loin pour un saut. Il y a une plaine de miroirs, à l'est du village. Le vieux savant en parlera peut-être."]])
		return _dire("l_rive", [["haru", "La Bibliothèque est juste en face. Trop loin pour sauter."], ["nilwen", "Il y a un miroir, là. Si tu ne pesais plus rien du tout..."], ["haru", "Je planerais. Comme une feuille."], ["nilwen", "Comme une feuille qui regarde où elle va, s'il te plaît."]])
	if not Etat.fait("l_parvis") and p.z < -78.5 and p.x > 360.0:
		if Etat.fait("l_parvis_c"): return _parvis()
		jeu._lancer_combat({"id": "l_parvis_c", "c": Vector3(372, 3, -84), "r": 10.6, "niv": 17, "vagues": [["rature", "rature"], ["astre", "rature", "astre"]]}); return true
	return false
func _retour() -> bool: # toute la vallee attendait
	fete = true; for q: Array in [["sorel", Vector3(-3.0, 0, 1.6)], ["mamie", Vector3(-6.6, 0, 1.4)], ["dagna", Vector3(-5.2, 0, 0.8)]]: var a: Acteur = jeu.pnj[q[0]]; a.visible = true; a.position = m.au_sol(q[1]); a.rotation.y = 0.2; a.jouer("repos")
	for i in 5: Fx.gerbe(jeu, Vector3(randf_range(-9, 1), randf_range(3, 6), randf_range(-2, 7)), [Color("#ffcb52"), Color("#ff7ac0"), Color("#7ff0ff")][i % 3], 18, 4.0, 0.11, 1.8, 2.0)
	jeu.hud.dire([["dagna", "L'elfe. Le petit. Mon filin. ...Et un de plus. Bon. On remettra de l'eau dans la soupe."], ["sorel", "Il y a du vent. Et des gens. Il y a beaucoup de gens."], ["mamie", "Il est tout blanc, celui-là. Donnez-lui à manger avant de lui parler."],
		["pik", "Attends. Le client sans visage, c'est toi ? Tu en as un, finalement !"], ["sorel", "Je te dois cent masques."], ["pik", "Non. C'est moi qui... Oh, on verra ça demain ?"], ["sorel", "Demain. ...D'accord. Demain."],
		["nilwen", "Haru. La lune est refermée. Le livre est recollé. Tu peux rentrer chez toi."], ["haru", "Je sais."], ["nilwen", "Tu ne dis rien ?"], ["haru", "J'ai peur de perdre la page."], ["sorel", "Tiens. C'était le mien. Avec un marque-page, on ne perd rien. On s'arrête, c'est tout."], ["haru", "Dans les deux sens ?"], ["sorel", "C'est à ça que ça sert."],
		["nilwen", "Alors va. Embrasse-le pour nous. Et reviens dîner."], ["haru", "Il y a de la soupe ?"], ["nilwen", "Il y a toujours de la soupe."]], _epilogue); return true
func _epilogue() -> void:
	if not jeu.joue: return
	if jeu.auto: _fini(); return
	jeu.camps.vider(); jeu.joue = false; jeu.heros.bloque = true; jeu.cine = Cinema.new(); jeu.cine.epilogue = true; jeu.cine.jeu = jeu; jeu.cine.fin = _fini.unbind(1); jeu.add_child(jeu.cine); if jeu.vr: jeu.vr.recentrer()
func _fini() -> void:
	Etat.faire("l_fin"); jeu.joue = true; jeu.heros.bloque = false; jeu.heros.relever(); jeu._aller_region(jeu.heros.global_position.x); if jeu.vr: jeu.vr.recentrer()
	jeu._xp(800); Etat.ajouter("eclats", 40); Etat.ajouter("page", 1); Sons.musique(jeu._air()); jeu.garder(); Sons.jouer("niveau", jeu.heros.global_position); jeu.hud.ouvrir("fin5")
func _dagna_rentre() -> void: var d: Acteur = jeu.pnj.dagna; d.position = Vector3(-11.5, 0, -1.5); d.rotation.y = 1.2
func _parvis() -> bool: return _dire("l_parvis", [["nilwen", "Cette porte, c'est deux livres. Et le rideau, entre les deux, c'est une page."], ["haru", "Elle est toute noire. Mais on peut passer au travers."], ["???", "Tu es monté jusqu'ici. Lui, il n'est jamais remonté."], ["haru", "Qui, lui ?"], ["???", "..."]])
func _miroir() -> bool: return _dire("miroir", [["haru", "Je me vois. Mais j'ai quelque chose d'écrit sur le front, à l'envers."], ["nilwen", "Qu'est-ce que ça dit ?"], ["haru", "Rien. C'est un blanc. Comme une ligne qui attend."], ["???", "Ne te regarde pas trop longtemps. On finit par oublier qui regarde."], ["nilwen", "Encore lui ?"], ["haru", "Il a l'air de s'y connaître en miroirs."], ["nilwen", "Pose un mot dedans. S'il marche sur les pierres, il marchera bien sur toi."], ["haru", "Tu me compares à une pierre ?"], ["nilwen", "À une caisse, plutôt."]],
	func() -> void: Sons.jouer("apprendre", jeu.heros.global_position); Fx.onde(jeu, jeu.heros.global_position + Vector3.UP * 0.3, 6.0, Color("#cfeaff"), 1.0); jeu.hud.banniere("COMPÉTENCE : UN MOT SUR SOI"); jeu.hud.toast("Vise un miroir de lune et pose une Essence : c'est toi qui la portes, vingt secondes."))
func _parler(e: String) -> void:
	if e == "virgule" and not Etat.fait("l_virgule"):
		_dire("l_virgule", [["virgule", "Un instant, je cherche quelque chose. Je l'avais noté. J'ai perdu la note."], ["haru", "Qu'est-ce que c'était ?"], ["virgule", "Si je le savais, jeune homme, je ne chercherais pas. C'est tout petit. Ça tient dans la bouche."], ["nilwen", "Un nom ?"], ["virgule", "...Oh. Oui. C'est exactement de cette taille."],
			["virgule", "Il y avait un garçon, ici. Il tenait la Bibliothèque. Il riait fort, pour un endroit où l'on chuchote. Et puis la lune s'est fêlée, et la porte est restée de l'autre côté."], ["haru", "On va y aller. Comment est-ce qu'on traverse ?"], ["virgule", "Comme lui : légèrement. Passez par la Plaine des Miroirs, à l'est. Un miroir de lune ne montre pas votre tête. Il montre votre mot."]]); return
	if jeu.quetes.parler(e) or jeu.royaume.parler(e): return
	var f := Etat.fait("l_fin"); var L: Array = {"pomme": [["pomme", "C'est du pain de lune, il est creux, c'est normal, c'est le trou qui a du goût ! Prenez, prenez, il m'en reste quatre cents !"]] if not f else [["pomme", "On a dormi ! Toute la nuit ! Je ne savais pas que c'était aussi long, une nuit !"]],
		"virgule": [["virgule", "Un garçon, oui. Il rangeait les livres par couleur, je le grondais. Aujourd'hui, je donnerais ma barbe pour qu'il recommence."]] if not f else [["virgule", "Il range de nouveau par couleur. Je ne dis rien. Je mets mes lunettes de travers, et je trouve ça très beau."]],
		"tic": [["tic", "Nous, on recopie les mots qui commencent..."], ["toc", "...et moi, ceux qui finissent."]] if not f else [["tic", "Ce soir, on ne recopie..."], ["toc", "...rien du tout !"]],
		"toc": [["toc", "...et c'est pour ça qu'il ne faut jamais commencer par la fin."], ["tic", "Tu as oublié..."], ["toc", "...le début. Je sais."]],
		"brume": [["brume", "Chut, mes belles. Il y a du monde. Non, je ne lui parlerai pas. ...Dites-lui, vous, qu'il marche sur une racine."]] if not Etat.fait("q_brume") else [["brume", "Elles disent que tu peux rester un peu. Moi aussi, je le dis."]]}[e]
	jeu.hud.dire(L, func() -> void: if e == "pomme": jeu.hud.ouvrir("etabli:pomme"))
func objectif() -> String:
	var p: Vector3 = jeu.heros.global_position; if Felure.ici(p): return felure.objectif()
	if Etat.fait("l_fin"): return "Explore Aurelune et la lune. La porte est ouverte dans les deux sens" if jeu.encre.nombre() >= 6 else "Il reste des noms dans l'Encre, près des pages noires (%d sur 6)" % jeu.encre.nombre()
	if not Etat.fait("l_appel"): return "Rentre à Aubeclaire : tout le monde regarde la lune"
	if not Etat.fait("l_lanterne"): return "Grande Lanterne (%d sur 3) : %s" % [nombre(), {"l_toile": "la toile, au champ des Échos", "l_braise": "la braise, chez Mamie Ambrine" if not Etat.fait("l_mamie") or Etat.fait("l_deux") else "demande deux braises à la jeune Ambrine, dans l'Avant", "l_filin": "le filin, chez le Pik de l'Encre, à Aubeclaire"}[_manque()]] if nombre() < 3 else "Porte les trois pièces à Dagna"
	if Etat.fait("f_page") and not ici(p): return "Retrouve les autres sur la place d'Aubeclaire"
	if not Etat.fait("l_vu") or not ici(p): return "Monte dans la Grande Lanterne, à l'est d'Aubeclaire"
	if Etat.fait("f_fin"): return "Rentre à Aubeclaire, avec la Grande Lanterne" if Etat.fait("f_page") else "Rejoins le garçon dans la Bibliothèque"
	if not Etat.fait("l_village"): return "Monte jusqu'au village, à l'est"
	if not Etat.fait("l_virgule") and not Etat.fait("miroir"): return "Parle à Maître Virgule, à son pupitre"
	if not Etat.fait("miroir"): return "Va à la Plaine des Miroirs, à l'est du village"
	if not Etat.fait("l_parvis"): return "Traverse la Fêlure : au bord, pose LÉGER sur toi avec le miroir" if p.z > -69.0 else "Approche de la porte de la Bibliothèque"
	return "Entre dans la Bibliothèque, de l'autre côté de la Fêlure"
func _manque() -> String: # la piece la plus proche
	var p: Vector3 = jeu.heros.global_position; var b := ""; var d := 1e9; for k: String in PIECES: if not Etat.fait(k) and p.distance_to(_ou(k)) < d: d = p.distance_to(_ou(k)); b = k
	return b
func _ou(k: String) -> Vector3: return TOILE if k == "l_toile" else (Avant.PAGES.n_aube.page if k == "l_filin" else (Avant.PAGES.p_four.page if Etat.fait("l_mamie") and not Etat.fait("l_deux") else jeu.pnj.mamie.global_position))
func but() -> Vector3:
	var p: Vector3 = jeu.heros.global_position; if Felure.ici(p): return felure.but()
	if Etat.fait("l_fin"): return jeu.encre.page_suivante()
	if not Etat.fait("l_appel"): return Vector3(-5, 0, 4)
	if not Etat.fait("l_lanterne"): return _ou(_manque()) if nombre() < 3 else jeu.pnj.dagna.global_position
	if Etat.fait("f_page") and not ici(p): return Vector3(-4, 0, 4)
	if not Etat.fait("l_vu") or not ici(p): return DEPART
	if Etat.fait("f_fin"): return Vector3(314, 0, 33.6) if Etat.fait("f_page") else SEUIL
	if not Etat.fait("l_village"): return BOURG
	if not Etat.fait("miroir"): return GENS.virgule[0] if not Etat.fait("l_virgule") else MIROIRS.plaine[0]
	return MIROIRS.rive[0] if p.z > -48.0 and jeu.heros.mot != "leger" else SEUIL
